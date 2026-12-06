/* The interface between an Alchem program and a library of native
   functions. A library includes this file, writes its functions and names
   them with ALCHEM_NIF_INIT:

       static int64_t add(alchem_env *env, int64_t a, int64_t b) { return a + b; }

       static const alchem_nif_entry entries[] = {{"add", "ii:i", add}};
       ALCHEM_NIF_INIT(Elixir.Adder, entries)

   The program declares each with a @spec and loads the library with
   :erlang.load_nif, as an Elixir program does. */
#ifndef ALCHEM_NIF_H
#define ALCHEM_NIF_H
#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>

#define ALCHEM_NIF_VERSION 1

/* What a call may use: room for its result that lasts until the program
   has taken it, and a failure to end with. Its fields are the interface's. */
typedef struct alchem_env {
    int64_t version;
    char *free;
    char *limit;
    const char *error;
    void *owned;
    void (*release)(struct alchem_env *);
} alchem_env;

/* A string or a binary: bytes and how many. An argument's bytes are the
   program's and must not be written or kept. */
typedef struct {
    const char *data;
    int64_t size;
} alchem_binary;

/* One native function: its name in the module, its types, and the
   function. The types are a letter for each argument, a colon and one for
   the result:

       i  integer            int64_t
       f  float              double
       b  boolean            bool
       s  String.t, binary   const alchem_binary * (the result: alchem_binary *)
       v  :ok (result only)  void

   Every function takes the alchem_env * first. */
typedef struct {
    const char *name;
    const char *types;
    void *function;
} alchem_nif_entry;

typedef struct {
    int64_t version;
    const char *module;
    int64_t count;
    const alchem_nif_entry *entries;
} alchem_nif_library;

static void alchem_release(alchem_env *env) {
    while (env->owned) {
        void *next = *(void **)env->owned;
        free(env->owned);
        env->owned = next;
    }
}

/* Room for size bytes, aligned for any value, that lasts until the program
   has taken the call's result; NULL when there is none. */
static inline void *alchem_alloc(alchem_env *env, size_t size) {
    size_t rounded = (size + 15) & ~(size_t)15;
    if (rounded >= size && (size_t)(env->limit - env->free) >= rounded) {
        void *room = env->free;
        env->free += rounded;
        return room;
    }
    if (rounded < size || rounded + 16 < rounded) return NULL;
    void **block = (void **)malloc(rounded + 16);
    if (!block) return NULL;
    *block = env->owned;
    env->owned = block;
    env->release = alchem_release;
    return (char *)block + 16;
}

/* A binary of size bytes to fill and return, NULL when there is no room. */
static inline alchem_binary *alchem_new_binary(alchem_env *env, size_t size) {
    alchem_binary *binary = (alchem_binary *)alchem_alloc(env, sizeof(alchem_binary));
    char *data = (char *)alchem_alloc(env, size ? size : 1);
    if (!binary || !data) return NULL;
    binary->data = data;
    binary->size = (int64_t)size;
    return binary;
}

/* A binary that holds a copy of size bytes. */
static inline alchem_binary *alchem_make_binary(alchem_env *env, const char *data, size_t size) {
    alchem_binary *binary = alchem_new_binary(env, size);
    if (binary) memcpy((char *)binary->data, data, size);
    return binary;
}

/* The call fails in the program with the message, as a NIF of the BEAM
   that raises an exception does. The function then returns any value. */
static inline void alchem_raise(alchem_env *env, const char *message) {
    size_t size = strlen(message) + 1;
    char *kept = (char *)alchem_alloc(env, size);
    if (kept) memcpy(kept, message, size);
    env->error = kept ? kept : "a native function failed";
}

#ifdef ALCHEM_NIF_BEAM
/* Built with ALCHEM_NIF_BEAM defined, the same source is a NIF library of
   the BEAM, which an Elixir program loads with the same :erlang.load_nif:
   each function is called through one that reads its arguments from the
   BEAM's terms by the function's types and makes a term of what it gives.
   For the systems whose calling convention passes integers and floats in
   registers of their own (Linux and macOS on x86-64 and ARM64); at most 64
   functions. */
#include <erl_nif.h>

static const alchem_nif_entry *alchem_beam_entries;

typedef int64_t alchem_word;
#define ALCHEM_BEAM_TYPES alchem_env *, alchem_word, alchem_word, alchem_word, alchem_word, alchem_word, \
    double, double, double, double, double, double, double, double
#define ALCHEM_BEAM_GIVEN &env, w[0], w[1], w[2], w[3], w[4], d[0], d[1], d[2], d[3], d[4], d[5], d[6], d[7]

static ERL_NIF_TERM alchem_beam_call(ErlNifEnv *beam, int argc, const ERL_NIF_TERM argv[], int k) {
    const alchem_nif_entry *entry = &alchem_beam_entries[k];
    alchem_env env = {ALCHEM_NIF_VERSION, NULL, NULL, NULL, NULL, NULL};
    alchem_word w[5] = {0, 0, 0, 0, 0};
    double d[8] = {0, 0, 0, 0, 0, 0, 0, 0};
    alchem_binary binaries[5];
    int words = 0, floats = 0, i = 0;
    const char *types = entry->types;
    ERL_NIF_TERM result;
    (void)argc;
    for (; types[i] != ':'; i++) {
        if (types[i] == 'f') {
            if (floats == 8 || !enif_get_double(beam, argv[i], &d[floats++])) return enif_make_badarg(beam);
            continue;
        }
        if (words == 5) return enif_make_badarg(beam);
        if (types[i] == 'i') {
            ErlNifSInt64 value;
            if (!enif_get_int64(beam, argv[i], &value)) return enif_make_badarg(beam);
            w[words++] = value;
        } else if (types[i] == 'b') {
            char name[8];
            if (!enif_get_atom(beam, argv[i], name, sizeof name, ERL_NIF_LATIN1)) return enif_make_badarg(beam);
            if (strcmp(name, "true") && strcmp(name, "false")) return enif_make_badarg(beam);
            w[words++] = name[0] == 't';
        } else {
            ErlNifBinary given;
            if (!enif_inspect_binary(beam, argv[i], &given)) return enif_make_badarg(beam);
            binaries[words].data = (const char *)given.data;
            binaries[words].size = (int64_t)given.size;
            w[words] = (alchem_word)(intptr_t)&binaries[words];
            words++;
        }
    }
    switch (types[i + 1]) {
    case 'f':
        result = enif_make_double(beam, ((double (*)(ALCHEM_BEAM_TYPES))entry->function)(ALCHEM_BEAM_GIVEN));
        break;
    case 'b':
        result = enif_make_atom(beam, ((bool (*)(ALCHEM_BEAM_TYPES))entry->function)(ALCHEM_BEAM_GIVEN) ? "true" : "false");
        break;
    case 's': {
        alchem_binary *made = ((alchem_binary *(*)(ALCHEM_BEAM_TYPES))entry->function)(ALCHEM_BEAM_GIVEN);
        if (made) {
            unsigned char *bytes = enif_make_new_binary(beam, (size_t)made->size, &result);
            memcpy(bytes, made->data, (size_t)made->size);
        } else {
            result = enif_make_badarg(beam);
        }
        break;
    }
    case 'v':
        ((void (*)(ALCHEM_BEAM_TYPES))entry->function)(ALCHEM_BEAM_GIVEN);
        result = enif_make_atom(beam, "ok");
        break;
    default:
        result = enif_make_int64(beam, ((int64_t (*)(ALCHEM_BEAM_TYPES))entry->function)(ALCHEM_BEAM_GIVEN));
    }
    if (env.error) {
        ERL_NIF_TERM message;
        size_t size = strlen(env.error);
        memcpy(enif_make_new_binary(beam, size, &message), env.error, size);
        result = enif_raise_exception(beam, message);
    }
    alchem_release(&env);
    return result;
}

#define ALCHEM_BEAM_ONE(K) \
    static ERL_NIF_TERM alchem_beam_##K(ErlNifEnv *beam, int argc, const ERL_NIF_TERM argv[]) { \
        return alchem_beam_call(beam, argc, argv, K); \
    }
ALCHEM_BEAM_ONE(0) ALCHEM_BEAM_ONE(1) ALCHEM_BEAM_ONE(2) ALCHEM_BEAM_ONE(3) ALCHEM_BEAM_ONE(4) ALCHEM_BEAM_ONE(5) ALCHEM_BEAM_ONE(6) ALCHEM_BEAM_ONE(7) ALCHEM_BEAM_ONE(8) ALCHEM_BEAM_ONE(9) ALCHEM_BEAM_ONE(10) ALCHEM_BEAM_ONE(11) ALCHEM_BEAM_ONE(12) ALCHEM_BEAM_ONE(13) ALCHEM_BEAM_ONE(14) ALCHEM_BEAM_ONE(15) ALCHEM_BEAM_ONE(16) ALCHEM_BEAM_ONE(17) ALCHEM_BEAM_ONE(18) ALCHEM_BEAM_ONE(19) ALCHEM_BEAM_ONE(20) ALCHEM_BEAM_ONE(21) ALCHEM_BEAM_ONE(22) ALCHEM_BEAM_ONE(23) ALCHEM_BEAM_ONE(24) ALCHEM_BEAM_ONE(25) ALCHEM_BEAM_ONE(26) ALCHEM_BEAM_ONE(27) ALCHEM_BEAM_ONE(28) ALCHEM_BEAM_ONE(29) ALCHEM_BEAM_ONE(30) ALCHEM_BEAM_ONE(31) ALCHEM_BEAM_ONE(32) ALCHEM_BEAM_ONE(33) ALCHEM_BEAM_ONE(34) ALCHEM_BEAM_ONE(35) ALCHEM_BEAM_ONE(36) ALCHEM_BEAM_ONE(37) ALCHEM_BEAM_ONE(38) ALCHEM_BEAM_ONE(39) ALCHEM_BEAM_ONE(40) ALCHEM_BEAM_ONE(41) ALCHEM_BEAM_ONE(42) ALCHEM_BEAM_ONE(43) ALCHEM_BEAM_ONE(44) ALCHEM_BEAM_ONE(45) ALCHEM_BEAM_ONE(46) ALCHEM_BEAM_ONE(47) ALCHEM_BEAM_ONE(48) ALCHEM_BEAM_ONE(49) ALCHEM_BEAM_ONE(50) ALCHEM_BEAM_ONE(51) ALCHEM_BEAM_ONE(52) ALCHEM_BEAM_ONE(53) ALCHEM_BEAM_ONE(54) ALCHEM_BEAM_ONE(55) ALCHEM_BEAM_ONE(56) ALCHEM_BEAM_ONE(57) ALCHEM_BEAM_ONE(58) ALCHEM_BEAM_ONE(59) ALCHEM_BEAM_ONE(60) ALCHEM_BEAM_ONE(61) ALCHEM_BEAM_ONE(62) ALCHEM_BEAM_ONE(63)
typedef ERL_NIF_TERM (*alchem_beam_function)(ErlNifEnv *, int, const ERL_NIF_TERM[]);
static const alchem_beam_function alchem_beam_table[64] = {alchem_beam_0, alchem_beam_1, alchem_beam_2, alchem_beam_3, alchem_beam_4, alchem_beam_5, alchem_beam_6, alchem_beam_7, alchem_beam_8, alchem_beam_9, alchem_beam_10, alchem_beam_11, alchem_beam_12, alchem_beam_13, alchem_beam_14, alchem_beam_15, alchem_beam_16, alchem_beam_17, alchem_beam_18, alchem_beam_19, alchem_beam_20, alchem_beam_21, alchem_beam_22, alchem_beam_23, alchem_beam_24, alchem_beam_25, alchem_beam_26, alchem_beam_27, alchem_beam_28, alchem_beam_29, alchem_beam_30, alchem_beam_31, alchem_beam_32, alchem_beam_33, alchem_beam_34, alchem_beam_35, alchem_beam_36, alchem_beam_37, alchem_beam_38, alchem_beam_39, alchem_beam_40, alchem_beam_41, alchem_beam_42, alchem_beam_43, alchem_beam_44, alchem_beam_45, alchem_beam_46, alchem_beam_47, alchem_beam_48, alchem_beam_49, alchem_beam_50, alchem_beam_51, alchem_beam_52, alchem_beam_53, alchem_beam_54, alchem_beam_55, alchem_beam_56, alchem_beam_57, alchem_beam_58, alchem_beam_59, alchem_beam_60, alchem_beam_61, alchem_beam_62, alchem_beam_63};

#define ALCHEM_NIF_INIT(MODULE, ENTRIES) \
    ERL_NIF_INIT_PROLOGUE \
    ERL_NIF_INIT_GLOB \
    ERL_NIF_INIT_DECL(MODULE); \
    ERL_NIF_INIT_DECL(MODULE) { \
        static ErlNifFunc functions[64]; \
        static ErlNifEntry entry = { \
            ERL_NIF_MAJOR_VERSION, ERL_NIF_MINOR_VERSION, #MODULE, 0, functions, NULL, NULL, NULL, NULL, \
            ERL_NIF_VM_VARIANT, 1, sizeof(ErlNifResourceTypeInit), ERL_NIF_MIN_ERTS_VERSION}; \
        int count = (int)(sizeof(ENTRIES) / sizeof((ENTRIES)[0])), i; \
        ERL_NIF_INIT_BODY; \
        if (count > 64) return NULL; \
        alchem_beam_entries = ENTRIES; \
        for (i = 0; i < count; i++) { \
            functions[i].name = (ENTRIES)[i].name; \
            functions[i].arity = (unsigned)(strchr((ENTRIES)[i].types, ':') - (ENTRIES)[i].types); \
            functions[i].fptr = alchem_beam_table[i]; \
            functions[i].flags = 0; \
        } \
        entry.num_of_funcs = count; \
        return &entry; \
    } \
    ERL_NIF_INIT_EPILOGUE

#else

#if defined(_WIN32)
#define ALCHEM_NIF_EXPORT __declspec(dllexport)
#else
#define ALCHEM_NIF_EXPORT __attribute__((visibility("default")))
#endif

/* ALCHEM_NIF_INIT(Elixir.Module, entries) names the library's functions,
   as ERL_NIF_INIT does for a library of the BEAM. */
#define ALCHEM_NIF_INIT(MODULE, ENTRIES) \
    ALCHEM_NIF_EXPORT const alchem_nif_library *alchem_nif_init(void) { \
        static const alchem_nif_library library = { \
            ALCHEM_NIF_VERSION, #MODULE, sizeof(ENTRIES) / sizeof((ENTRIES)[0]), ENTRIES}; \
        return &library; \
    }

#endif
#endif
