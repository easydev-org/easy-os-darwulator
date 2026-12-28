#include <unistd.h>
#include <fcntl.h>
#include <sys/stat.h>

int dw_probe_mkdir(const char *p) { return mkdir(p, 0755); }
int dw_probe_write(const char *p, const void *buf, long len) {
    int fd = open(p, O_WRONLY | O_CREAT | O_TRUNC, 0644);
    if (fd < 0) return -1;
    const char *b = (const char *)buf;
    long off = 0;
    while (off < len) {
        long n = write(fd, b + off, (unsigned long)(len - off));
        if (n <= 0) break;
        off += n;
    }
    close(fd);
    return off == len ? 0 : -1;
}
