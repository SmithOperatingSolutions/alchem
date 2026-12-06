#include "alchem_nif.h"
#include <math.h>
#include <stdio.h>

static int64_t add(alchem_env *env, int64_t a, int64_t b) { return a + b; }
static int64_t five(alchem_env *env, int64_t a, int64_t b, int64_t c, int64_t d, int64_t e) { return a + 10 * b + 100 * c + 1000 * d + 10000 * e; }
static int64_t answer(alchem_env *env) { char deep[300000]; snprintf(deep, sizeof deep, "%d", 42); return deep[0] - '0' + 38; }
static double half(alchem_env *env, double x) { return x / 2; }
static double mix(alchem_env *env, int64_t a, double x, int64_t b, double y) { return a * x + b * y; }
static double eight(alchem_env *env, double a, double b, double c, double d, double e, double f, double g, double h) { return a + 2 * b + 3 * c + 4 * d + 5 * e + 6 * f + 7 * g + 8 * h; }
static double root(alchem_env *env, double x) { return sqrt(x); }
static int64_t rounded(alchem_env *env, double x) { return (int64_t)llround(x); }
static bool negate(alchem_env *env, bool x) { return !x; }
static bool positive(alchem_env *env, int64_t x) { return x > 0; }
static int64_t size(alchem_env *env, const alchem_binary *text) { return text->size; }
static alchem_binary *reversed(alchem_env *env, const alchem_binary *text) {
    alchem_binary *out = alchem_new_binary(env, (size_t)text->size);
    for (int64_t i = 0; i < text->size; i++) ((char *)out->data)[i] = text->data[text->size - 1 - i];
    return out;
}
static alchem_binary *joined(alchem_env *env, const alchem_binary *a, const alchem_binary *b, int64_t times) {
    size_t each = (size_t)(a->size + b->size);
    alchem_binary *out = alchem_new_binary(env, each * (size_t)times);
    for (int64_t i = 0; i < times; i++) {
        memcpy((char *)out->data + each * i, a->data, (size_t)a->size);
        memcpy((char *)out->data + each * i + a->size, b->data, (size_t)b->size);
    }
    return out;
}
static alchem_binary *filled(alchem_env *env, int64_t count) {
    alchem_binary *out = alchem_new_binary(env, (size_t)count);
    memset((char *)out->data, 'x', (size_t)count);
    return out;
}
static alchem_binary *shown(alchem_env *env, double x) {
    char text[64];
    int n = snprintf(text, sizeof text, "%.3f", x);
    return alchem_make_binary(env, text, (size_t)n);
}
static void quiet(alchem_env *env, int64_t x) { (void)x; }
static int64_t checked(alchem_env *env, int64_t x) {
    if (x < 0) { alchem_raise(env, "negative"); return 0; }
    return x * 2;
}

static const alchem_nif_entry entries[] = {
    {"add", "ii:i", add}, {"five", "iiiii:i", five}, {"answer", ":i", answer},
    {"half", "f:f", half}, {"mix", "ifif:f", mix}, {"eight", "ffffffff:f", eight},
    {"root", "f:f", root}, {"rounded", "f:i", rounded},
    {"negate", "b:b", negate}, {"positive?", "i:b", positive},
    {"size", "s:i", size}, {"reversed", "s:s", reversed}, {"joined", "ssi:s", joined},
    {"filled", "i:s", filled}, {"shown", "f:s", shown}, {"quiet", "i:v", quiet}, {"checked", "i:i", checked},
};
ALCHEM_NIF_INIT(Elixir.Conform, entries)
