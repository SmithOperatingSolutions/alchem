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
/* Twelve integers: all past the registers' five or seven go on the stack. */
static int64_t spread(alchem_env *env, int64_t a, int64_t b, int64_t c, int64_t d, int64_t e, int64_t f,
                      int64_t g, int64_t h, int64_t i, int64_t j, int64_t k, int64_t l) {
    return a + 2 * b + 3 * c + 4 * d + 5 * e + 6 * f + 7 * g + 8 * h + 9 * i + 10 * j + 11 * k + 12 * l;
}
/* Twelve of every kind in turn: integers, floats, binaries and a boolean. */
static double many(alchem_env *env, int64_t a, double x, const alchem_binary *s, int64_t b, bool f, double y,
                   int64_t c, int64_t d, int64_t e, int64_t g, const alchem_binary *t, int64_t h) {
    return a + 10 * b + 100 * c + 1000 * d + 10000 * e + 100000 * g + 1000000 * h
        + s->size * 0.5 + t->size * 0.25 + x * y + (f ? 7 : 0);
}
/* Seven integers fill the registers after the alchem_env on ARM64; the
   booleans and the integer after them are on the stack, which Apple's
   convention packs. */
static int64_t packed(alchem_env *env, int64_t a, int64_t b, int64_t c, int64_t d, int64_t e, int64_t f, int64_t g,
                      bool p, int64_t h, bool q, bool r) {
    return (a + b + c + d + e + f + g) * 10000 + h * 10 + (p ? 1 : 0) + (q ? 2 : 0) + (r ? 4 : 0);
}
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

static int64_t total(alchem_env *env, const alchem_list *items) {
    int64_t sum = 0;
    for (int64_t i = 0; i < items->count; i++) sum += items->items[i].i;
    return sum;
}
static alchem_list *scaled(alchem_env *env, const alchem_list *items, double by) {
    alchem_list *out = alchem_new_list(env, (size_t)items->count);
    for (int64_t i = 0; i < items->count; i++) out->items[i].f = items->items[i].f * by;
    return out;
}
static alchem_list *words(alchem_env *env, const alchem_binary *text) {
    int64_t count = 0, i, start = 0, n = 0;
    for (i = 0; i <= text->size; i++)
        if (i == text->size || text->data[i] == ' ') { if (i > start) count++; start = i + 1; }
    alchem_list *out = alchem_new_list(env, (size_t)count);
    for (i = 0, start = 0; i <= text->size; i++)
        if (i == text->size || text->data[i] == ' ') {
            if (i > start) out->items[n++].s = alchem_make_binary(env, text->data + start, (size_t)(i - start));
            start = i + 1;
        }
    return out;
}
static alchem_list *swapped(alchem_env *env, const alchem_list *pair) {
    alchem_list *out = alchem_new_list(env, 2);
    out->items[0].s = pair->items[1].s;
    out->items[1].i = pair->items[0].i;
    return out;
}
static int64_t weight(alchem_env *env, const alchem_map *counts) {
    int64_t sum = 0;
    for (int64_t i = 0; i < counts->count; i++) sum += counts->values[i].i * counts->keys[i].s->size;
    return sum;
}
static alchem_map *inverted(alchem_env *env, const alchem_map *map) {
    alchem_map *out = alchem_new_map(env, (size_t)map->count);
    for (int64_t i = 0; i < map->count; i++) { out->keys[i] = map->values[i]; out->values[i] = map->keys[i]; }
    return out;
}
static alchem_binary *named(alchem_env *env, const alchem_binary *atom) {
    char text[128];
    int n = snprintf(text, sizeof text, "<%.*s>", (int)atom->size, atom->data);
    return alchem_make_binary(env, text, (size_t)n);
}
static alchem_binary *sized(alchem_env *env, int64_t n) {
    return alchem_make_string(env, n > 100 ? "big" : "small");
}
static int64_t deep(alchem_env *env, const alchem_list *entries) {
    int64_t sum = 0;
    for (int64_t i = 0; i < entries->count; i++) {
        const alchem_list *entry = entries->items[i].l;
        const alchem_list *numbers = entry->items[1].l;
        for (int64_t j = 0; j < numbers->count; j++) sum += numbers->items[j].i * entry->items[0].s->size;
    }
    return sum;
}
static int64_t trues(alchem_env *env, const alchem_list *flags) {
    int64_t n = 0;
    for (int64_t i = 0; i < flags->count; i++) n += flags->items[i].i != 0;
    return n;
}
static alchem_list *bits(alchem_env *env, int64_t n) {
    alchem_list *out = alchem_new_list(env, 4);
    for (int i = 0; i < 4; i++) out->items[i].i = (n >> i) & 1;
    return out;
}
static alchem_list *counted(alchem_env *env, int64_t n) {
    alchem_list *out = alchem_new_list(env, (size_t)n);
    for (int64_t i = 0; i < n; i++) out->items[i].i = i;
    return out;
}
static alchem_list *grouped(alchem_env *env, const alchem_list *numbers) {
    alchem_list *out = alchem_new_list(env, 2);
    int64_t evens = 0, odds = 0, i;
    for (i = 0; i < numbers->count; i++) { if (numbers->items[i].i % 2) odds++; else evens++; }
    alchem_list *even = alchem_new_list(env, (size_t)evens), *odd = alchem_new_list(env, (size_t)odds);
    evens = odds = 0;
    for (i = 0; i < numbers->count; i++) {
        if (numbers->items[i].i % 2) odd->items[odds++] = numbers->items[i];
        else even->items[evens++] = numbers->items[i];
    }
    out->items[0].l = even;
    out->items[1].l = odd;
    return out;
}

static int64_t destroyed_count = 0;
static void counter_gone(void *data) { (void)data; destroyed_count++; }
static const alchem_resource_type counter_type = {"counter", counter_gone};
static void *counter(alchem_env *env, int64_t start) {
    int64_t *value = (int64_t *)alchem_new_resource(env, &counter_type, sizeof(int64_t));
    *value = start;
    return value;
}
static int64_t bump(alchem_env *env, void *data, int64_t by) {
    int64_t *value = (int64_t *)alchem_resource_of(data, &counter_type);
    if (!value) { alchem_raise(env, "not a counter"); return 0; }
    return *value += by;
}
static alchem_list *counters(alchem_env *env, int64_t n) {
    alchem_list *out = alchem_new_list(env, (size_t)n);
    for (int64_t i = 0; i < n; i++) out->items[i].r = counter(env, i);
    return out;
}
static void *same(alchem_env *env, void *data) { return data; }
static int64_t destroyed(alchem_env *env) { return destroyed_count; }

static const alchem_nif_entry entries[] = {
    {"add", "ii:i", add}, {"five", "iiiii:i", five}, {"answer", ":i", answer},
    {"half", "f:f", half}, {"mix", "ifif:f", mix}, {"eight", "ffffffff:f", eight},
    {"spread", "iiiiiiiiiiii:i", spread}, {"many", "ifsibfiiiisi:f", many}, {"packed", "iiiiiiibibb:i", packed},
    {"root", "f:f", root}, {"rounded", "f:i", rounded},
    {"negate", "b:b", negate}, {"positive?", "i:b", positive},
    {"size", "s:i", size}, {"reversed", "s:s", reversed}, {"joined", "ssi:s", joined},
    {"filled", "i:s", filled}, {"shown", "f:s", shown}, {"quiet", "i:v", quiet}, {"checked", "i:i", checked},
    {"total", "[i]:i", total}, {"scaled", "[f]f:[f]", scaled}, {"words", "s:[s]", words},
    {"swapped", "{is}:{si}", swapped}, {"weight", "%{si}:i", weight}, {"inverted", "%{ii}:%{ii}", inverted},
    {"named", "a:s", named}, {"sized", "i:a", sized}, {"deep", "[{a[i]}]:i", deep},
    {"trues", "[b]:i", trues}, {"bits", "i:[b]", bits}, {"counted", "i:[i]", counted}, {"grouped", "[i]:{[i][i]}", grouped},
    {"counter", "i:r", counter}, {"bump", "ri:i", bump}, {"counters", "i:[r]", counters}, {"same", "r:r", same}, {"destroyed", ":i", destroyed},
};
ALCHEM_NIF_INIT(Elixir.Conform, entries)
