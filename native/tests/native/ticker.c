/* A thread of the library's own, which tells the program of what it did
   through a signal (spec/alchem-native.md). */
#include "alchem_nif.h"
#include <pthread.h>
#include <time.h>

typedef struct {
    alchem_signal *signal;
    pthread_mutex_t lock;
    int64_t queued[1024];
    int64_t count;
    int64_t ticks;
} ticker_state;

static ticker_state state = {NULL, PTHREAD_MUTEX_INITIALIZER, {0}, 0, 0};

static void *ticking(void *unused) {
    (void)unused;
    for (int64_t i = 1; i <= state.ticks; i++) {
        struct timespec pause = {0, 2000000};
        nanosleep(&pause, NULL);
        pthread_mutex_lock(&state.lock);
        state.queued[state.count++] = i * i;
        pthread_mutex_unlock(&state.lock);
        alchem_notify(state.signal);
    }
    return NULL;
}

static void *start(alchem_env *env, int64_t ticks) {
    pthread_t thread;
    state.signal = alchem_new_signal(env);
    state.ticks = ticks > 1024 ? 1024 : ticks;
    if (!state.signal || pthread_create(&thread, NULL, ticking, NULL) != 0) {
        alchem_raise(env, "no thread");
        return NULL;
    }
    pthread_detach(thread);
    return state.signal;
}

static alchem_list *drain(alchem_env *env, void *signal) {
    alchem_list *out;
    (void)signal;
    pthread_mutex_lock(&state.lock);
    out = alchem_new_list(env, (size_t)state.count);
    for (int64_t i = 0; i < state.count; i++) out->items[i].i = state.queued[i];
    state.count = 0;
    pthread_mutex_unlock(&state.lock);
    return out;
}

static const alchem_nif_entry entries[] = {{"start", "i:r", start}, {"drain", "r:[i]", drain}};
ALCHEM_NIF_INIT(Elixir.Ticker, entries)
