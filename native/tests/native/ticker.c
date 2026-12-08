/* A thread of the library's own, which tells the program of what it did
   through a signal (spec/alchem-native.md). */
#include "alchem_nif.h"
#if defined(_WIN32)
#include <windows.h>
typedef CRITICAL_SECTION ticker_lock;
#define LOCK(l) EnterCriticalSection(l)
#define UNLOCK(l) LeaveCriticalSection(l)
#define PAUSE() Sleep(2)
#else
#include <pthread.h>
#include <time.h>
typedef pthread_mutex_t ticker_lock;
#define LOCK(l) pthread_mutex_lock(l)
#define UNLOCK(l) pthread_mutex_unlock(l)
static void PAUSE(void) {
    struct timespec pause = {0, 2000000};
    nanosleep(&pause, NULL);
}
#endif

typedef struct {
    alchem_signal *signal;
    ticker_lock lock;
    int64_t queued[1024];
    int64_t count;
    int64_t ticks;
} ticker_state;

static ticker_state state;

static void ticking(void) {
    for (int64_t i = 1; i <= state.ticks; i++) {
        PAUSE();
        LOCK(&state.lock);
        state.queued[state.count++] = i * i;
        UNLOCK(&state.lock);
        alchem_notify(state.signal);
    }
}

#if defined(_WIN32)
static DWORD WINAPI ticking_thread(LPVOID unused) {
    (void)unused;
    ticking();
    return 0;
}
static int started(void) {
    HANDLE thread;
    InitializeCriticalSection(&state.lock);
    thread = CreateThread(NULL, 0, ticking_thread, NULL, 0, NULL);
    if (!thread) return 0;
    CloseHandle(thread);
    return 1;
}
#else
static void *ticking_thread(void *unused) {
    (void)unused;
    ticking();
    return NULL;
}
static int started(void) {
    pthread_t thread;
    pthread_mutex_init(&state.lock, NULL);
    if (pthread_create(&thread, NULL, ticking_thread, NULL) != 0) return 0;
    pthread_detach(thread);
    return 1;
}
#endif

static void *start(alchem_env *env, int64_t ticks) {
    state.signal = alchem_new_signal(env);
    state.ticks = ticks > 1024 ? 1024 : ticks;
    if (!state.signal || !started()) {
        alchem_raise(env, "no thread");
        return NULL;
    }
    return state.signal;
}

static alchem_list *drain(alchem_env *env, void *signal) {
    alchem_list *out;
    (void)signal;
    LOCK(&state.lock);
    out = alchem_new_list(env, (size_t)state.count);
    for (int64_t i = 0; i < state.count; i++) out->items[i].i = state.queued[i];
    state.count = 0;
    UNLOCK(&state.lock);
    return out;
}

static const alchem_nif_entry entries[] = {{"start", "i:r", start}, {"drain", "r:[i]", drain}};
ALCHEM_NIF_INIT(Elixir.Ticker, entries)
