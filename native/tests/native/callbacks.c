/* Plain C that calls the program back (spec/alchem-native.md, "Callbacks"). */
#include <stdint.h>
#if defined(_WIN32)
#include <windows.h>
#define EXPORT __declspec(dllexport)
#else
#include <pthread.h>
#include <time.h>
#define EXPORT __attribute__((visibility("default")))
#endif

static int64_t recorded_sum, recorded_count;
EXPORT void record(int64_t x) { recorded_sum += x; recorded_count++; }
EXPORT int64_t recorded(void) { return recorded_count; }
EXPORT int64_t recorded_total(void) { return recorded_sum; }

typedef int64_t (*one)(int64_t);
typedef double (*mix)(int32_t, double, int64_t, float);
typedef void (*tick)(int64_t);

EXPORT int64_t apply(one f, int64_t x) { return f(x) + 1; }
EXPORT int64_t apply_each(one f, int64_t n) {
    int64_t sum = 0;
    for (int64_t i = 0; i < n; i++) sum += f(i);
    return sum;
}
EXPORT double mixed(mix f) { return f(2, 0.5, 3, 1.5f) + f(-1, 2.0, 10, 0.25f); }

static tick ticker;
static int64_t ticks;
#if defined(_WIN32)
static DWORD WINAPI ticking(LPVOID unused) {
    (void)unused;
    for (int64_t i = 1; i <= ticks; i++) { Sleep(2); ticker(i); }
    return 0;
}
EXPORT void start(tick f, int64_t n) {
    ticker = f;
    ticks = n;
    CloseHandle(CreateThread(NULL, 0, ticking, NULL, 0, NULL));
}
#else
static void *ticking(void *unused) {
    (void)unused;
    for (int64_t i = 1; i <= ticks; i++) {
        struct timespec pause = {0, 2000000};
        nanosleep(&pause, NULL);
        ticker(i);
    }
    return NULL;
}
EXPORT void start(tick f, int64_t n) {
    pthread_t thread;
    ticker = f;
    ticks = n;
    pthread_create(&thread, NULL, ticking, NULL);
    pthread_detach(thread);
}
#endif
