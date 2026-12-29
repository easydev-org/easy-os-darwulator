// Darwin kqueue/kevent: EVFILT_READ readiness (poll-based) and EVFILT_TIMER.
#include <stdio.h>
#include <sys/event.h>
#include <unistd.h>

int main(void) {
    int kq = kqueue();
    int fds[2];
    pipe(fds);
    struct kevent ch;
    EV_SET(&ch, fds[0], EVFILT_READ, EV_ADD | EV_ENABLE | EV_ONESHOT, 0, 0, 0);
    int r = kevent(kq, &ch, 1, NULL, 0, NULL);
    write(fds[1], "x", 1);
    struct kevent ev;
    struct timespec ts = {1, 0};
    int n = kevent(kq, NULL, 0, &ev, 1, &ts);
    printf("kq=%d add=%d read=%d ident=%d filter=%d\n", kq > 0 ? 1 : 0, r, n, (int)ev.ident, (int)ev.filter);

    // Level-triggered write readiness on the pipe write end.
    struct kevent wch;
    EV_SET(&wch, fds[1], EVFILT_WRITE, EV_ADD | EV_ENABLE, 0, 0, 0);
    kevent(kq, &wch, 1, NULL, 0, NULL);
    int wn = kevent(kq, NULL, 0, &ev, 1, &ts);
    printf("write=%d filter=%d\n", wn, (int)ev.filter);

    // Timer fires after ~5ms and is reported once (EV_ONESHOT).  Use a fresh
    // kqueue so the (always-ready) pipe write event does not shadow it.
    int kq2 = kqueue();
    struct kevent tk;
    EV_SET(&tk, 42, EVFILT_TIMER, EV_ADD | EV_ONESHOT, 0, 5, 0);
    kevent(kq2, &tk, 1, NULL, 0, NULL);
    int tn = kevent(kq2, NULL, 0, &ev, 1, &ts);
    printf("timer=%d ident=%d filter=%d\n", tn, (int)ev.ident, (int)ev.filter);
    return 0;
}
