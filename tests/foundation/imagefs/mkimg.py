import struct, sys

def make_image(entries, out):
    # entries: list of (path, kind, mode, data_bytes or None)
    # layout: header(32) | entry table(n*24) | blob(path strings + data)
    n = len(entries)
    tbl_off = 32
    blob_off = tbl_off + n * 24
    blob = bytearray()
    meta = []
    for path, kind, mode, data in entries:
        pb = path.encode()
        po = blob_off + len(blob)
        blob += pb
        if data is None:
            data_off = 0
            size = 0
        else:
            # align to 8
            while (blob_off + len(blob)) % 8: blob += b'\0'
            data_off = blob_off + len(blob)
            size = len(data)
            blob += data
        meta.append((po, len(pb), kind, mode, size, data_off))
    hdr = b'CUBEIMG1' + struct.pack('<III', n, tbl_off, blob_off) + b'\0' * 12
    # pad header to 32 bytes
    hdr = (b'CUBEIMG1' + struct.pack('<III', n, tbl_off, blob_off)).ljust(32, b'\0')
    table = b''.join(struct.pack('<IIB3xIII', *m) for m in meta)
    img = hdr + table + bytes(blob)
    open(out, 'wb').write(img)
    print(f"wrote {out}: {len(img)} bytes, {n} entries")

if __name__ == '__main__':
    make_image([
        ('/', 1, 0o40755, None),
        ('/etc', 1, 0o40755, None),
        ('/etc/hostname', 0, 0o100644, b'darwulator-easyos\n'),
        ('/etc/motd', 0, 0o100644, b'hello from CUBEIMG1'),
        ('/usr', 1, 0o40755, None),
        ('/usr/lib', 1, 0o40755, None),
        ('/usr/lib/data.bin', 0, 0o100644, bytes([1, 2, 3, 4, 250])),
    ], sys.argv[1])
