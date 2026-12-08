/* Plain C with no alchem_nif.h: a program calls these as functions of a
   system's library, declared with use NIF and @native
   (spec/alchem-native.md). */
#include <stdbool.h>
#include <stdint.h>
#include <string.h>

#if defined(_WIN32)
#define EXPORT __declspec(dllexport)
#else
#define EXPORT __attribute__((visibility("default")))
#endif

EXPORT int64_t sum12(int64_t a, int64_t b, int64_t c, int64_t d, int64_t e, int64_t f, int64_t g, int64_t h, int64_t i, int64_t j, int64_t k, int64_t l) {
    return a + 2 * b + 3 * c + 4 * d + 5 * e + 6 * f + 7 * g + 8 * h + 9 * i + 10 * j + 11 * k + 12 * l;
}
EXPORT double mixed(int32_t a, double b, int64_t c, float d, uint8_t e, double f, int16_t g, double h, int64_t i, double j, int64_t k, double l, double m, double n, double o) {
    return a + b * 2 + c * 3 + d * 4 + e * 5 + f * 6 + g * 7 + h * 8 + i * 9 + j * 10 + k * 11 + l * 12 + m * 13 + n * 14 + o * 15;
}
EXPORT int8_t minus_one(void) { return -1; }
EXPORT uint8_t two_hundred(void) { return 200; }
EXPORT int16_t small_negative(int16_t x) { return (int16_t)(x - 1000); }
EXPORT uint32_t big_unsigned(void) { return 4000000000u; }
EXPORT int32_t negate32(int32_t x) { return -x; }
EXPORT float half32(float x) { return x / 2; }
EXPORT double half64(double x) { return x / 2; }
EXPORT _Bool is_even(int64_t x) { return x % 2 == 0; }
EXPORT size_t c_length(const char *s) { return strlen(s); }
EXPORT const char *greeting(void) { return "hello from C"; }
EXPORT const char *nothing(void) { return 0; }
EXPORT int64_t units(const uint16_t *s) { int64_t n = 0; while (s[n]) n++; return n; }
EXPORT const uint16_t *wide_word(void) {
    static const uint16_t word[] = {0x0068, 0x00e9, 0x006c, 0x006c, 0xd83d, 0xde00, 0};
    return word;
}
EXPORT const void *echo(const void *p) { return p; }
EXPORT int64_t first_word(const void *bytes) { int64_t v; memcpy(&v, bytes, 8); return v; }
struct point { int32_t x, y; double weight; };
EXPORT void fill_point(struct point *p, int32_t x, int32_t y) { p->x = x; p->y = y; p->weight = x * 0.5 + y; }
EXPORT int32_t point_sum(const struct point *p) { return p->x + p->y; }
static int64_t counted;
EXPORT void count_up(int64_t by) { counted += by; }
EXPORT int64_t count(void) { return counted; }
/* Past the registers: eight integers fill ARM64's (and more than fill
   x86-64's), so what follows is on the stack, where Apple's convention packs
   an argument of fewer bytes than eight at a place of its size. Each writes
   what it was given into out, as the program reads it back. */
EXPORT void packed(int64_t a1, int64_t a2, int64_t a3, int64_t a4, int64_t a5, int64_t a6, int64_t a7, int64_t a8,
                   bool b, int8_t c, int16_t d, int32_t e, uint8_t f, int64_t g, uint16_t h, int32_t i, int64_t *out) {
    int64_t got[] = {a1 + a2 + a3 + a4 + a5 + a6 + a7 + a8, b, c, d, e, f, g, h, i};
    memcpy(out, got, sizeof got);
}
/* Eight doubles fill the float registers; two floats of 32 bits and a
   double follow on the stack. */
EXPORT void packedf(double x1, double x2, double x3, double x4, double x5, double x6, double x7, double x8,
                    float y, float w, double z, int8_t k, double *out) {
    double got[] = {x1 + x2 + x3 + x4 + x5 + x6 + x7 + x8, y, w, z, k};
    memcpy(out, got, sizeof got);
}
