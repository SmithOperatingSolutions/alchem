/* Functions a program calls dirty (spec/alchem-native.md, "Dirty calls"):
   plain C, as a system's library is, with no alchem_nif.h. Each runs on a
   thread of its own while the program's processes go on. */
#include <stdint.h>
#include <string.h>
#ifdef _WIN32
#include <windows.h>
#define EXPORT __declspec(dllexport)
static void nap(int64_t ms) { Sleep((DWORD)ms); }
static uint64_t thread_id(void) { return (uint64_t)GetCurrentThreadId(); }
#else
#include <pthread.h>
#include <time.h>
#ifndef __APPLE__
#include <sys/syscall.h>
#include <unistd.h>
#endif
#define EXPORT
static void nap(int64_t ms) {
  struct timespec t = {ms / 1000, (ms % 1000) * 1000000};
  while (nanosleep(&t, &t) != 0) {}
}
static uint64_t thread_id(void) { return (uint64_t)(uintptr_t)pthread_self(); }
#endif

static uint64_t program_thread;

/* Called as any native function is, on the program's own thread. */
EXPORT int64_t dirty_note(void) {
  program_thread = thread_id();
  return 1;
}

/* Called dirty: whether it runs on another thread than the program's. */
EXPORT int64_t dirty_elsewhere(void) { return thread_id() != program_thread; }

/* Called dirty: the system's number for the thread it runs on, which a
   new thread does not share with one that has ended. */
EXPORT uint64_t dirty_thread(void) {
#if defined(_WIN32)
  return (uint64_t)GetCurrentThreadId();
#elif defined(__APPLE__)
  uint64_t id = 0;
  pthread_threadid_np(NULL, &id);
  return id;
#else
  return (uint64_t)syscall(SYS_gettid);
#endif
}

/* Sleeps ms, then gives v doubled. */
EXPORT int64_t dirty_slow(int64_t ms, int64_t v) {
  nap(ms);
  return 2 * v;
}

/* Twelve arguments, some past the registers, of mixed types. */
EXPORT double dirty_mixed(int32_t a, double b, int64_t c, float d, uint8_t e, double f, int16_t g,
                          double h, int64_t i, double j, int64_t k, double l, double m, double n,
                          double o) {
  return a + b + c + d + e + f + g + h + i + j + k + l + m + n + o;
}

EXPORT float dirty_half32(float x) { return x / 2; }
EXPORT int8_t dirty_minus_one(void) { return -1; }
EXPORT uint32_t dirty_big(void) { return 4000000000u; }
EXPORT _Bool dirty_even(int64_t x) { return x % 2 == 0; }

/* A C string given, its length after sleeping: the bytes must be the
   program's still. */
EXPORT uint64_t dirty_length(const char *s, int64_t ms) {
  nap(ms);
  return strlen(s);
}

/* Writes text into the buffer after sleeping, as many bytes as fit. */
EXPORT int64_t dirty_fill(uint8_t *buffer, int64_t size, const char *text, int64_t ms) {
  nap(ms);
  int64_t n = (int64_t)strlen(text);
  if (n > size) n = size;
  memcpy(buffer, text, (size_t)n);
  return n;
}

/* A C string given back: read by the program when the call is over. */
EXPORT const char *dirty_word(int64_t which) { return which ? "dirty" : "clean"; }

/* A struct read: the sum of the four 32-bit integers it holds. */
EXPORT int64_t dirty_struct_sum(const int32_t *s, int64_t ms) {
  nap(ms);
  return (int64_t)s[0] + s[1] + s[2] + s[3];
}

EXPORT void dirty_nothing(int64_t ms) { nap(ms); }

/* A thread of the library's own that sleeps ms; the call gives 1 at once
   (0 if no thread could be made). The program's end does not wait for it
   (tests/native/ending.exs). */
#ifdef _WIN32
static DWORD WINAPI lingering(LPVOID ms) {
  nap((int64_t)(intptr_t)ms);
  return 0;
}
EXPORT int64_t dirty_lingers(int64_t ms) {
  HANDLE thread = CreateThread(NULL, 0, lingering, (LPVOID)(intptr_t)ms, 0, NULL);
  if (!thread) return 0;
  CloseHandle(thread);
  return 1;
}
#else
static void *lingering(void *ms) {
  nap((int64_t)(intptr_t)ms);
  return NULL;
}
EXPORT int64_t dirty_lingers(int64_t ms) {
  pthread_t thread;
  if (pthread_create(&thread, NULL, lingering, (void *)(intptr_t)ms) != 0) return 0;
  pthread_detach(thread);
  return 1;
}
#endif
