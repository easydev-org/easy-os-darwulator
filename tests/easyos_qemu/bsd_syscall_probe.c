// P-easyos migration probe: a freestanding Mach-O that issues real Darwin BSD
// syscalls (open/read/close/write/getpid/exit) via the `syscall` instruction,
// so darwinserver's delegated-syscall (fault endpoint) path is exercised.
// Built with clang -target x86_64-apple-macosx26.0 -nostdlib -static (no libc).
typedef unsigned long size_t;

static long sys6(long nr, long a0, long a1, long a2, long a3, long a4, long a5) {
    long r;
    register long r10 __asm__("r10") = a3;
    register long r8 __asm__("r8") = a4;
    register long r9 __asm__("r9") = a5;
    __asm__ volatile("syscall" : "=a"(r) : "a"(nr), "D"(a0), "S"(a1), "d"(a2), "r"(r10), "r"(r8), "r"(r9) : "rcx", "r11", "memory");
    return r;
}
static long sys_write(long fd, const void *b, long n) { return sys6(0x2000004, fd, (long)b, n, 0, 0, 0); }
static long sys_read(long fd, void *b, long n) { return sys6(0x2000003, fd, (long)b, n, 0, 0, 0); }
static long sys_open(const char *p, long fl, long m) { return sys6(0x2000005, (long)p, fl, m, 0, 0, 0); }
static long sys_close(long fd) { return sys6(0x2000006, fd, 0, 0, 0, 0, 0); }
static long sys_getpid(void) { return sys6(0x2000014, 0, 0, 0, 0, 0, 0); }
static long sys_exit(long c) { return sys6(0x2000001, c, 0, 0, 0, 0, 0); }

static void puts_raw(const char *s) { long n = 0; while (s[n]) n++; sys_write(1, s, n); }
static void putn(long v) {
    char b[24]; int n = 0; int neg = 0;
    if (v < 0) { neg = 1; v = -v; }
    if (v == 0) b[n++] = '0';
    while (v > 0) { b[n++] = '0' + (v % 10); v /= 10; }
    if (neg) b[n++] = '-';
    char o[24]; int k = 0;
    while (n > 0) o[k++] = b[--n];
    sys_write(1, o, k);
}

int main(void) {
    puts_raw("bsd=pid="); putn(sys_getpid()); puts_raw("\n");
    long fd = sys_open("/etc/motd", 0, 0);
    puts_raw("bsd=open="); putn(fd); puts_raw("\n");
    if (fd >= 0) {
        char buf[64];
        long n = sys_read(fd, buf, 63);
        puts_raw("bsd=read="); putn(n); puts_raw(" data=");
        if (n > 0) sys_write(1, buf, n);
        sys_close(fd);
    }
    long w = sys_write(1, "BSD_SYSCALL_PROBE_DONE\n", 23);
    puts_raw("bsd=write="); putn(w); puts_raw("\n");
    return 7;
}
