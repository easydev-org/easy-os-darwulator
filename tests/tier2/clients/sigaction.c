// Darwin sigaction/sigaltstack with Darwin signal numbers: installing a
// handler for SIGUSR1 (30 on Darwin, 10 on Linux) and raising it must run
// the handler and return.  Also exercises pthread_sigmask's how translation.
#include <stdio.h>
#include <signal.h>
#include <pthread.h>

static int g_hit = 0;
static void on_usr1(int s) { if (s == SIGUSR1) g_hit = 1; }

int main(void) {
    struct sigaction sa, old;
    sa.sa_handler = on_usr1;
    sigemptyset(&sa.sa_mask);
    sa.sa_flags = 0;
    int r1 = sigaction(SIGUSR1, &sa, &old);
    raise(SIGUSR1);
    printf("sigaction=%d handled=%d\n", r1, g_hit);

    // sigaltstack round-trip (Darwin stack_t layout differs from Linux).
    static char alt[65536];
    stack_t ss;
    ss.ss_sp = alt; ss.ss_size = sizeof alt; ss.ss_flags = 0;
    stack_t oldss;
    int r2 = sigaltstack(&ss, &oldss);
    stack_t got;
    int r3 = sigaltstack(NULL, &got);
    printf("altstack=%d,%d sp_ok=%d size_ok=%d\n", r2, r3,
           got.ss_sp == alt ? 1 : 0, got.ss_size == sizeof alt ? 1 : 0);

    // pthread_sigmask with Darwin SIG_BLOCK=1 / SIG_UNBLOCK=2 / SIG_SETMASK=3.
    sigset_t set, prev;
    sigemptyset(&set); sigaddset(&set, SIGUSR1);
    int b = pthread_sigmask(SIG_BLOCK, &set, &prev);
    int u = pthread_sigmask(SIG_UNBLOCK, &set, NULL);
    int s = pthread_sigmask(SIG_SETMASK, &prev, NULL);
    printf("mask=%d,%d,%d\n", b, u, s);
    return 0;
}
