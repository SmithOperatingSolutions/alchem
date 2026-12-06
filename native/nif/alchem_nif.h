/* The interface between an Alchem program and a library of native functions. */
#ifndef ALCHEM_NIF_H
#define ALCHEM_NIF_H
#include <stdint.h>

#define ALCHEM_NIF_VERSION 1

/* One native function: its name in the module, its types (one letter for
   each argument, a colon, one for the result: i a 64-bit integer), and the
   function. */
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

#if defined(_WIN32)
#define ALCHEM_NIF_EXPORT __declspec(dllexport)
#else
#define ALCHEM_NIF_EXPORT __attribute__((visibility("default")))
#endif

/* ALCHEM_NIF_INIT(Elixir.Module, entries) declares the library's functions,
   as ERL_NIF_INIT does for a library of the BEAM. */
#define ALCHEM_NIF_INIT(MODULE, ENTRIES) \
    ALCHEM_NIF_EXPORT const alchem_nif_library *alchem_nif_init(void) { \
        static const alchem_nif_library library = { \
            ALCHEM_NIF_VERSION, #MODULE, sizeof(ENTRIES) / sizeof((ENTRIES)[0]), ENTRIES}; \
        return &library; \
    }
#endif
