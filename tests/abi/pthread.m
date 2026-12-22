#import <Foundation/Foundation.h>
#include <pthread.h>
#include <stdio.h>

static pthread_mutex_t g_mtx = PTHREAD_MUTEX_INITIALIZER;
static pthread_cond_t g_cond = PTHREAD_COND_INITIALIZER;
static int g_counter = 0;
static int g_ready = 0;

static void *worker(void *arg) {
    int id = (int)(long)arg;
    pthread_mutex_lock(&g_mtx);
    g_counter += id;
    g_ready = 1;
    pthread_cond_signal(&g_cond);
    pthread_mutex_unlock(&g_mtx);
    return (void *)(long)(id * 10);
}

int main(void) {
    pthread_t t;
    void *ret = NULL;
    int rc = pthread_create(&t, NULL, worker, (void *)7);
    pthread_mutex_lock(&g_mtx);
    while (!g_ready) pthread_cond_wait(&g_cond, &g_mtx);
    pthread_mutex_unlock(&g_mtx);
    pthread_join(t, &ret);
    printf("rc=%d counter=%d ret=%ld\n", rc, g_counter, (long)ret);
    return 0;
}
