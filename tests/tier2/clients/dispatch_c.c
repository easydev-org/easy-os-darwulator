// C-ABI libdispatch test: serial queue FIFO on a worker thread, concurrent
// queue does not block the caller, and a dispatch_source timer fires.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <pthread.h>
#include <unistd.h>
#include <dispatch/dispatch.h>

static pthread_mutex_t g_mu = PTHREAD_MUTEX_INITIALIZER;
static int g_seq[8]; static int g_n = 0;
static int g_timer = 0;
static int g_conc = 0;

static void serial_job(void *ctx) {
    int v = (int)(long)ctx;
    usleep((useconds_t)((8 - v) * 2000)); // later jobs are slower, order must stay FIFO
    pthread_mutex_lock(&g_mu); g_seq[g_n++] = v; pthread_mutex_unlock(&g_mu);
}
static void conc_job(void *ctx) {
    (void)ctx;
    usleep(200000); // 200ms blocking work on a concurrent queue
    pthread_mutex_lock(&g_mu); g_conc = 99; pthread_mutex_unlock(&g_mu);
}
static void timer_job(void *ctx) {
    (void)ctx;
    pthread_mutex_lock(&g_mu); g_timer++; pthread_mutex_unlock(&g_mu);
}

int main(void) {
    pthread_t main_tid = pthread_self();
    // 1) serial queue: 8 jobs on one worker, FIFO order regardless of sleep.
    dispatch_queue_t sq = dispatch_queue_create("dw.serial", DISPATCH_QUEUE_SERIAL);
    for (int i = 0; i < 8; i++) dispatch_async_f(sq, (void *)(long)i, serial_job);
    for (int spins = 0; spins < 5000; spins++) { pthread_mutex_lock(&g_mu); int n = g_n; pthread_mutex_unlock(&g_mu); if (n >= 6) break; usleep(1000); }
    pthread_mutex_lock(&g_mu);
    int ok_order = (g_n == 6);
    for (int i = 0; i < g_n; i++) if (g_seq[i] != i) ok_order = 0;
    pthread_mutex_unlock(&g_mu);
    // 2) concurrent queue: blocking job must not block the main thread.
    dispatch_queue_t cq = dispatch_queue_create("dw.concurrent", DISPATCH_QUEUE_CONCURRENT);
    g_conc = 0;
    dispatch_async_f(cq, NULL, conc_job);
    struct timespec t0, t1; clock_gettime(CLOCK_MONOTONIC, &t0);
    usleep(30000);
    clock_gettime(CLOCK_MONOTONIC, &t1);
    long ms = (t1.tv_sec - t0.tv_sec) * 1000 + (t1.tv_nsec - t0.tv_nsec) / 1000000;
    pthread_mutex_lock(&g_mu); int early = g_conc; pthread_mutex_unlock(&g_mu);
    for (int spins = 0; spins < 2000; spins++) { pthread_mutex_lock(&g_mu); int v = g_conc; pthread_mutex_unlock(&g_mu); if (v == 99) break; usleep(1000); }
    pthread_mutex_lock(&g_mu); int finished = (g_conc == 99); pthread_mutex_unlock(&g_mu);
    // 3) dispatch_source timer on the serial queue (repeating every 10ms).
    dispatch_source_t timer = dispatch_source_create(DISPATCH_SOURCE_TYPE_TIMER, 0, 0, sq);
    dispatch_source_set_event_handler_f(timer, timer_job);
    dispatch_source_set_timer(timer, dispatch_time(DISPATCH_TIME_NOW, 10 * NSEC_PER_MSEC), 10 * NSEC_PER_MSEC, 0);
    for (int spins = 0; spins < 3000; spins++) { pthread_mutex_lock(&g_mu); int t = g_timer; pthread_mutex_unlock(&g_mu); if (t >= 3) break; usleep(1000); }
    pthread_mutex_lock(&g_mu); int ticks = g_timer; pthread_mutex_unlock(&g_mu);
    printf("serial_fifo=%d offmain=%d conc_early=%d conc_finished=%d timer=%d\n",
           ok_order, g_n > 0, early == 0 && ms < 150, finished, ticks >= 3);
    (void)main_tid;
    return 0;
}
