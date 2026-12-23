#!/usr/bin/env python3
"""Host-side client for the reverse `easyvm-agent` (protocol v2) embedded in the
`easyvm-macos` published disks (`macos15-slim`, `macos14diag`, ...).

The guest's LaunchDaemon `org.easyvm.agent` runs
`/usr/local/bin/easyvm-agent -connect 172.30.0.1:47590` at boot.  The agent DIALS OUT to
the host, so the host only has to listen on 0.0.0.0:47590 (or accept the connection on a
QEMU user-net address such as 10.0.2.2:47590 when the agent is started with
`-connect 10.0.2.2:47590`).  No UI / QMP / SSH / HTTP file drop is needed.

Wire format: uvarint length + protobuf `Frame{id, req|reply|chunk}`.

Usage (server mode; runs in the background, one accepted connection at a time):
    agent.py serve --listen 0.0.0.0:47590 --api 127.0.0.1:47591

Then from the shell / tests:
    curl -s -X POST 127.0.0.1:47591/exec -d '{"shell":"sw_vers"}'
    curl -s -X POST 127.0.0.1:47591/put  -d '{"path":"/tmp/x","data_b64":"..."}'
    curl -s -X POST 127.0.0.1:47591/get  -d '{"path":"/tmp/x"}'
    curl -s 127.0.0.1:47591/info
    curl -s -X POST 127.0.0.1:47591/shutdown -d '{"mode":"powerdown"}'

Or import `AgentConn` directly (tests/macos_vm/agent.py is also a library).
"""
from __future__ import annotations

import argparse
import base64
import http.server
import json
import socket
import struct
import sys
import threading
import time

AGENT_PROTO_VERSION = 2
MAX_FRAME = 16 << 20


# ---- minimal protobuf wire codec ----------------------------------------------------

def _uvarint(n: int) -> bytes:
    if n < 0:
        n &= (1 << 64) - 1
    out = bytearray()
    while True:
        b = n & 0x7F
        n >>= 7
        if n:
            out.append(b | 0x80)
        else:
            out.append(b)
            return bytes(out)


def _tag(field: int, wire: int) -> bytes:
    return _uvarint((field << 3) | wire)


def _varint(field: int, value: int) -> bytes:
    return _tag(field, 0) + _uvarint(value)


def _bytes(field: int, value: bytes) -> bytes:
    return _tag(field, 2) + _uvarint(len(value)) + value


def _str(field: int, value: str) -> bytes:
    return _bytes(field, value.encode("utf-8"))


def _msg(field: int, body: bytes) -> bytes:
    return _bytes(field, body)


def _read_uvarint(buf: bytes, pos: int) -> tuple[int, int]:
    shift = 0
    val = 0
    while True:
        b = buf[pos]
        pos += 1
        val |= (b & 0x7F) << shift
        if not (b & 0x80):
            return val, pos
        shift += 7


def _parse(buf: bytes) -> dict[int, list]:
    """Decode a protobuf message into {field_number: [values]} (varint=int, bytes=bytes)."""
    out: dict[int, list] = {}
    pos = 0
    n = len(buf)
    while pos < n:
        key, pos = _read_uvarint(buf, pos)
        field, wire = key >> 3, key & 7
        if wire == 0:
            val, pos = _read_uvarint(buf, pos)
        elif wire == 1:
            val = buf[pos:pos + 8]
            pos += 8
        elif wire == 2:
            ln, pos = _read_uvarint(buf, pos)
            val = buf[pos:pos + ln]
            pos += ln
        elif wire == 5:
            val = buf[pos:pos + 4]
            pos += 4
        else:
            raise ValueError("unsupported protobuf wire type %d" % wire)
        out.setdefault(field, []).append(val)
    return out


def _first(parsed: dict[int, list], field: int, default=None):
    vals = parsed.get(field)
    return vals[0] if vals else default


def _text(parsed: dict[int, list], field: int, default: str = "") -> str:
    v = _first(parsed, field)
    return v.decode("utf-8", "replace") if isinstance(v, (bytes, bytearray)) else default


def _varint_first(parsed: dict[int, list], field: int, default: int = 0) -> int:
    v = _first(parsed, field)
    return v if isinstance(v, int) else default


# ---- request bodies -----------------------------------------------------------------

def req_ping() -> bytes:
    return _msg(10, b"")


def req_info() -> bytes:
    return _msg(11, b"")


def req_exec(shell: str | None = None, argv: list[str] | None = None,
             cwd: str = "", env: list[str] | None = None,
             timeout_sec: int = 0, capture_output: bool = True) -> bytes:
    body = b""
    if shell is not None:
        body += _str(1, shell)
    for a in argv or []:
        body += _str(2, a)
    if cwd:
        body += _str(3, cwd)
    for e in env or []:
        body += _str(4, e)
    if timeout_sec:
        body += _varint(5, timeout_sec)
    if not capture_output:
        body += _varint(6, 0)
    return _msg(12, body)


def req_job(pid: int, wait: bool = True) -> bytes:
    body = _varint(1, pid)
    if wait:
        body += _varint(2, 1)
    return _msg(14, body)


def req_kill(pid: int) -> bytes:
    return _msg(15, _varint(1, pid))


def req_file_put(path: str, data: bytes, mode: int = 0o755, append: bool = False) -> bytes:
    body = _str(1, path) + _bytes(2, data)
    if mode:
        body += _varint(3, mode)
    if append:
        body += _varint(4, 1)
    return _msg(17, body)


def req_file_get(path: str, offset: int = 0, count: int = 0) -> bytes:
    body = _str(1, path)
    if offset:
        body += _varint(2, offset)
    if count:
        body += _varint(3, count)
    return _msg(16, body)


def req_file_stat(path: str) -> bytes:
    return _msg(18, _str(1, path))


def req_file_list(path: str) -> bytes:
    return _msg(19, _str(1, path))


def req_file_open(path: str, mode: int = 0) -> bytes:
    return _msg(20, _str(1, path) + _varint(2, mode))


def req_file_write_start(stream: int, offset: int, eof: bool = False) -> bytes:
    body = _varint(1, stream) + _varint(2, offset) + (_varint(3, 1) if eof else b"")
    return _msg(22, body)


def req_file_close(stream: int) -> bytes:
    return _msg(23, _varint(1, stream))


def req_shutdown(mode: str = "powerdown") -> bytes:
    enum = {"powerdown": 0, "halt": 1, "reboot": 2}.get(mode, 0)
    return _msg(24, _varint(1, enum))


class AgentError(Exception):
    def __init__(self, code: str, message: str):
        super().__init__("%s: %s" % (code, message))
        self.code = code
        self.message = message


# ---- connection ---------------------------------------------------------------------

class AgentConn:
    """One accepted reverse connection from a guest easyvm-agent."""

    def __init__(self, sock: socket.socket, auth: str = ""):
        self.sock = sock
        self.auth = auth
        self._next_id = 0
        self._lock = threading.Lock()

    # frame I/O
    def _send_frame(self, frame_id: int, msg_field: int, msg_body: bytes) -> None:
        frame = _varint(1, frame_id) + _msg(msg_field, msg_body)
        self.sock.sendall(_uvarint(len(frame)) + frame)

    def _recv_exact(self, n: int) -> bytes:
        buf = bytearray()
        while len(buf) < n:
            chunk = self.sock.recv(n - len(buf))
            if not chunk:
                raise ConnectionError("agent connection closed")
            buf += chunk
        return bytes(buf)

    def _read_varint_sock(self) -> int:
        shift = 0
        val = 0
        while True:
            b = self._recv_exact(1)[0]
            val |= (b & 0x7F) << shift
            if not (b & 0x80):
                return val
            shift += 7

    def read_frame(self) -> dict:
        n = self._read_varint_sock()
        if n == 0 or n > MAX_FRAME:
            raise ConnectionError("bad frame length %d" % n)
        body = self._recv_exact(n)
        parsed = _parse(body)
        frame = {
            "id": _varint_first(parsed, 1),
            "req": _first(parsed, 2),
            "reply": _first(parsed, 3),
            "chunk": _first(parsed, 4),
        }
        return frame

    def request(self, op_body: bytes, timeout: float = 30.0) -> dict:
        """Send one Request, wait for the matching Reply. Returns decoded Reply dict."""
        with self._lock:
            self._next_id += 1
            fid = self._next_id
            req_body = (_str(1, self.auth) if self.auth else b"") + op_body
            self._send_frame(fid, 2, req_body)
            deadline = time.time() + timeout
            old_to = self.sock.gettimeout()
            try:
                while True:
                    remaining = deadline - time.time()
                    if remaining <= 0:
                        raise TimeoutError("no reply for request id %d" % fid)
                    self.sock.settimeout(max(0.05, remaining))
                    f = self.read_frame()
                    if f["id"] != fid or f["reply"] is None:
                        continue
                    return self._decode_reply(f["reply"])
            finally:
                self.sock.settimeout(old_to)

    @staticmethod
    def _decode_reply(body: bytes) -> dict:
        parsed = _parse(body)
        ok = bool(_varint_first(parsed, 1))
        rep: dict = {"ok": ok}
        if not ok:
            err = _first(parsed, 2)
            ep = _parse(err) if err else {}
            rep["error"] = {"code": _text(ep, 1), "message": _text(ep, 2)}
            return rep
        # body oneof: inspect present fields 10..22
        if 10 in parsed:
            rep["ping"] = {"pong": bool(_varint_first(_parse(_first(parsed, 10)), 1))}
        if 11 in parsed:
            ip = _parse(_first(parsed, 11))
            rep["info"] = {
                "version": _text(ip, 1),
                "protocol": _varint_first(ip, 2),
                "os": _text(ip, 3),
                "arch": _text(ip, 4),
                "privileged": bool(_varint_first(ip, 5)),
                "ops": [v.decode() for v in ip.get(6, [])],
            }
        if 12 in parsed:
            rep["exec"] = {"pid": _varint_first(_parse(_first(parsed, 12)), 1)}
        if 13 in parsed:
            sp = _parse(_first(parsed, 13))
            rep["exec_status"] = {
                "exited": bool(_varint_first(sp, 1)),
                "exitcode": _varint_first(sp, 2),
                "signal": _varint_first(sp, 3),
                "out_data": _first(sp, 4, b""),
                "err_data": _first(sp, 5, b""),
                "out_truncated": bool(_varint_first(sp, 6)),
                "err_truncated": bool(_varint_first(sp, 7)),
            }
        if 14 in parsed:
            jp = _parse(_first(parsed, 14))
            rep["job"] = {
                "state": _text(jp, 1),
                "code": _varint_first(jp, 2),
                "stdout": _first(jp, 3, b""),
                "stderr": _first(jp, 4, b""),
            }
        if 15 in parsed:
            gp = _parse(_first(parsed, 15))
            rep["file_get"] = {
                "data": _first(gp, 1, b""),
                "eof": bool(_varint_first(gp, 2)),
            }
        if 16 in parsed:
            rep["file_put"] = {"wrote": _varint_first(_parse(_first(parsed, 16)), 1)}
        if 17 in parsed:
            stp = _parse(_first(parsed, 17))
            rep["file_stat"] = {
                "size": _varint_first(stp, 1),
                "mode": _varint_first(stp, 2),
                "mtime_unix": _varint_first(stp, 3),
                "is_dir": bool(_varint_first(stp, 4)),
                "symlink": bool(_varint_first(stp, 5)),
            }
        if 18 in parsed:
            lp = _parse(_first(parsed, 18))
            entries = []
            for e in lp.get(1, []):
                ep = _parse(e)
                entries.append({
                    "name": _text(ep, 1),
                    "size": _varint_first(ep, 2),
                    "mode": _varint_first(ep, 3),
                    "is_dir": bool(_varint_first(ep, 4)),
                    "symlink": bool(_varint_first(ep, 5)),
                })
            rep["file_list"] = {"entries": entries}
        if 19 in parsed:
            op = _parse(_first(parsed, 19))
            rep["file_open"] = {
                "stream": _varint_first(op, 1),
                "size": _varint_first(op, 2),
            }
        if 20 in parsed:
            cp = _parse(_first(parsed, 20))
            rep["file_close"] = {
                "bytes": _varint_first(cp, 1),
                "sha256": _first(cp, 2, b""),
            }
        if 21 in parsed:
            rep["shutdown"] = {}
        if 22 in parsed:
            rep["net_ifaces"] = {}
        return rep

    # high-level operations
    def ping(self, timeout: float = 15.0) -> bool:
        r = self.request(req_ping(), timeout)
        return bool(r.get("ping", {}).get("pong"))

    def info(self, timeout: float = 15.0) -> dict:
        return self.request(req_info(), timeout)["info"]

    def exec(self, shell: str | None = None, argv: list[str] | None = None,
             cwd: str = "", env: list[str] | None = None,
             timeout: float = 60.0) -> tuple[int, bytes, bytes]:
        r = self.request(req_exec(shell=shell, argv=argv, cwd=cwd, env=env,
                                  timeout_sec=int(timeout)), timeout + 5)
        pid = r["exec"]["pid"]
        if not pid:
            raise AgentError("no_pid", "exec returned pid 0")
        jr = self.request(req_job(pid, wait=True), timeout + 5)
        job = jr["job"]
        if job["state"] != "exited":
            raise AgentError("running", "job still %s after wait" % job["state"])
        return job["code"], job["stdout"], job["stderr"]

    def put_file(self, path: str, data: bytes, mode: int = 0o755) -> int:
        # small files in one file_put; large files appended in 1 MiB slices (safe under the
        # agent's frame/body limits and the 16 MiB frame cap).
        chunk = 1 << 20
        total = 0
        if not data:
            r = self.request(req_file_put(path, b"", mode=mode))
            return r["file_put"]["wrote"]
        for off in range(0, len(data), chunk):
            piece = data[off:off + chunk]
            r = self.request(req_file_put(path, piece, mode=mode, append=(off > 0)),
                             timeout=max(30.0, len(piece) / 65536))
            total += r["file_put"]["wrote"]
        return total

    def get_file(self, path: str) -> bytes:
        out = bytearray()
        while True:
            r = self.request(req_file_get(path, offset=len(out), count=4 << 20), timeout=60)
            fg = r["file_get"]
            out += fg["data"]
            if fg["eof"] or not fg["data"]:
                return bytes(out)

    def shutdown(self, mode: str = "powerdown", timeout: float = 15.0) -> None:
        self.request(req_shutdown(mode), timeout)


# ---- reverse listener / HTTP bridge -------------------------------------------------

class ReverseListener(threading.Thread):
    """Listens for the guest agent's outbound connection; adopts one live connection."""

    def __init__(self, listen: str = "0.0.0.0:47590", auth: str = ""):
        super().__init__(daemon=True)
        host, port = listen.rsplit(":", 1)
        self._srv = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
        self._srv.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
        self._srv.bind((host, int(port)))
        self._srv.listen(4)
        self.auth = auth
        self._conn: AgentConn | None = None
        self._lock = threading.Lock()

    def run(self) -> None:
        while True:
            try:
                sock, addr = self._srv.accept()
            except OSError:
                return
            threading.Thread(target=self._adopt, args=(sock, addr), daemon=True).start()

    def _adopt(self, sock: socket.socket, addr) -> None:
        conn = AgentConn(sock, self.auth)
        try:
            if not conn.ping(15):
                sock.close()
                return
        except Exception:
            try:
                sock.close()
            except Exception:
                pass
            return
        with self._lock:
            old = self._conn
            self._conn = conn
        print("agent: connected from %s:%s" % addr, flush=True)
        if old is not None:
            try:
                old.sock.close()
            except Exception:
                pass

    def conn(self) -> AgentConn | None:
        with self._lock:
            return self._conn

    def wait(self, timeout: float = 300.0) -> AgentConn:
        deadline = time.time() + timeout
        while time.time() < deadline:
            c = self.conn()
            if c is not None:
                return c
            time.sleep(0.25)
        raise TimeoutError("guest easyvm-agent did not connect within %ss" % timeout)


def make_api_handler(listener: ReverseListener):
    class H(http.server.BaseHTTPRequestHandler):
        def log_message(self, *a):
            pass

        def _json(self, code: int, obj) -> None:
            data = json.dumps(obj, default=lambda b: base64.b64encode(b).decode()
                              if isinstance(b, (bytes, bytearray)) else str(b)).encode()
            self.send_response(code)
            self.send_header("Content-Type", "application/json")
            self.send_header("Content-Length", str(len(data)))
            self.end_headers()
            self.wfile.write(data)

        def _body(self) -> dict:
            n = int(self.headers.get("Content-Length", "0") or 0)
            raw = self.rfile.read(n) if n else b"{}"
            try:
                return json.loads(raw.decode() or "{}")
            except Exception:
                return {}

        def _conn(self) -> AgentConn | None:
            return listener.conn()

        def do_GET(self):
            c = self._conn()
            if self.path == "/healthz":
                if c is None:
                    self._json(503, {"ok": False, "error": "agent not connected"})
                    return
                try:
                    self._json(200, {"ok": True, "pong": c.ping()})
                except Exception as e:
                    self._json(502, {"ok": False, "error": str(e)})
                return
            if c is None:
                self._json(503, {"ok": False, "error": "agent not connected"})
                return
            try:
                if self.path == "/info":
                    self._json(200, {"ok": True, "info": c.info()})
                elif self.path.startswith("/get"):
                    from urllib.parse import urlparse, parse_qs
                    q = parse_qs(urlparse(self.path).query)
                    path = q.get("path", [""])[0]
                    data = c.get_file(path)
                    self._json(200, {"ok": True, "size": len(data),
                                     "data_b64": base64.b64encode(data).decode()})
                else:
                    self._json(404, {"ok": False, "error": "not found"})
            except Exception as e:
                self._json(500, {"ok": False, "error": str(e)})

        def do_POST(self):
            c = self._conn()
            body = self._body()
            if self.path == "/shutdown":
                if c is not None:
                    try:
                        c.shutdown(body.get("mode", "powerdown"))
                    except Exception:
                        pass
                self._json(200, {"ok": True})
                return
            if c is None:
                self._json(503, {"ok": False, "error": "agent not connected"})
                return
            try:
                if self.path == "/exec":
                    t = float(body.get("timeout", 60))
                    code, out, err = c.exec(shell=body.get("shell"), argv=body.get("argv"),
                                            cwd=body.get("cwd", ""), env=body.get("env"),
                                            timeout=t)
                    self._json(200, {"ok": True, "code": code,
                                     "stdout": out.decode("utf-8", "replace"),
                                     "stderr": err.decode("utf-8", "replace")})
                elif self.path == "/put":
                    data = base64.b64decode(body["data_b64"])
                    path = body["path"]
                    mode = int(body.get("mode", 0o755))
                    if body.get("mkdirs"):
                        c.exec(shell="mkdir -p %s" % _shq(path.rsplit("/", 1)[0]))
                    wrote = c.put_file(path, data, mode=mode)
                    self._json(200, {"ok": True, "wrote": wrote})
                elif self.path == "/stat":
                    self._json(200, {"ok": True,
                                     "stat": c.request(req_file_stat(body["path"]))["file_stat"]})
                elif self.path == "/list":
                    self._json(200, {"ok": True,
                                     "list": c.request(req_file_list(body["path"]))["file_list"]})
                else:
                    self._json(404, {"ok": False, "error": "not found"})
            except AgentError as e:
                self._json(400, {"ok": False, "code": e.code, "error": e.message})
            except Exception as e:
                self._json(500, {"ok": False, "error": str(e)})

    return H


def _shq(s: str) -> str:
    return "'" + s.replace("'", "'\"'\"'") + "'"


def _api_call(api: str, path: str, body: dict | None = None, timeout: float = 300.0) -> dict:
    import urllib.request
    data = None if body is None else json.dumps(body).encode()
    req = urllib.request.Request("http://%s%s" % (api, path), data=data,
                                 headers={"Content-Type": "application/json"},
                                 method="GET" if body is None else "POST")
    with urllib.request.urlopen(req, timeout=timeout) as r:
        return json.loads(r.read().decode())


def _cli_client(cmd: str, rest: list[str], api: str) -> int:
    """Thin CLI over the HTTP API (for shell/tests)."""
    if cmd == "info":
        r = _api_call(api, "/info")
        print(json.dumps(r.get("info", r), indent=2))
        return 0 if r.get("ok") else 1
    if cmd == "exec":
        # exec [--timeout N] <shell command...>
        timeout = 60
        while rest and rest[0] == "--timeout":
            timeout = int(rest[1])
            rest = rest[2:]
        shell = " ".join(rest)
        r = _api_call(api, "/exec", {"shell": shell, "timeout": timeout},
                      timeout=timeout + 30)
        if r.get("stdout"):
            sys.stdout.write(r["stdout"])
        if r.get("stderr"):
            sys.stderr.write(r["stderr"])
        return int(r.get("code", 1)) if r.get("ok") else 1
    if cmd == "put":
        # put <local> <remote> [mode]
        local, remote = rest[0], rest[1]
        mode = int(rest[2], 8) if len(rest) > 2 else 0o755
        data = sys.stdin.buffer.read() if local == "-" else open(local, "rb").read()
        r = _api_call(api, "/put", {"path": remote,
                                    "data_b64": base64.b64encode(data).decode(),
                                    "mode": mode})
        if not r.get("ok"):
            print("put failed: %s" % r, file=sys.stderr)
            return 1
        return 0
    if cmd == "get":
        r = _api_call(api, "/get?path=%s" % rest[0])
        if not r.get("ok"):
            print("get failed: %s" % r, file=sys.stderr)
            return 1
        data = base64.b64decode(r["data_b64"])
        if len(rest) > 1:
            open(rest[1], "wb").write(data)
        else:
            sys.stdout.buffer.write(data)
        return 0
    if cmd == "shutdown":
        mode = rest[0] if rest else "powerdown"
        _api_call(api, "/shutdown", {"mode": mode})
        return 0
    print("unknown command %s" % cmd, file=sys.stderr)
    return 2


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("cmd", choices=["serve", "info", "exec", "put", "get", "shutdown"],
                    nargs="?", default="serve")
    ap.add_argument("args", nargs=argparse.REMAINDER)
    ap.add_argument("--listen", default="0.0.0.0:47590")
    ap.add_argument("--api", default="127.0.0.1:47591")
    ap.add_argument("--auth", default="")
    args = ap.parse_args()
    if args.cmd != "serve":
        return _cli_client(args.cmd, args.args, args.api)

    listener = ReverseListener(args.listen, args.auth)
    listener.start()
    host, port = args.api.rsplit(":", 1)
    socketserver = http.server.ThreadingHTTPServer((host, int(port)),
                                                    make_api_handler(listener))
    print("agent: listening for guest on %s, HTTP API on %s" % (args.listen, args.api),
          flush=True)
    try:
        socketserver.serve_forever()
    except KeyboardInterrupt:
        pass
    return 0


if __name__ == "__main__":
    sys.exit(main())
