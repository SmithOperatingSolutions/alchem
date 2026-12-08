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

#ifdef ALCHEM_NIF_BEAM
#include <erl_nif.h>
static ErlNifResourceType *alchem_beam_resources;
#endif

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

/* A value inside a list, a tuple or a map: one word, read as the item's
   type says. A boolean is 0 or 1 in i. */
struct alchem_list;
struct alchem_map;
typedef union {
    int64_t i;
    double f;
    const alchem_binary *s;
    struct alchem_list *l;
    struct alchem_map *m;
    void *r;
} alchem_item;

/* A kind of resource: its name, and what is done with one the program no
   longer holds, before its memory is given back (NULL: nothing). */
typedef struct {
    const char *name;
    void (*destroy)(void *data);
} alchem_resource_type;

/* What stands before a resource's data. */
#define ALCHEM_RESOURCE_MARK 0x4e3fbe9dc03aad55LL
typedef struct alchem_resource {
    int64_t mark;
    const alchem_resource_type *type;
    void (*release)(struct alchem_resource *);
    int64_t held;
} alchem_resource;

/* A list or a tuple: how many items, and the items. */
typedef struct alchem_list {
    int64_t count;
    alchem_item *items;
} alchem_list;

/* A map: how many entries, their keys and their values, in the same order. */
typedef struct alchem_map {
    int64_t count;
    alchem_item *keys;
    alchem_item *values;
} alchem_map;

/* One native function: its name in the module, its types, and the
   function. The types are one for each argument, a colon and one for the
   result:

       i      integer            int64_t
       f      float              double
       b      boolean            bool
       s      String.t, binary   const alchem_binary * (the result: alchem_binary *)
       a      atom               const alchem_binary *, the atom's name
       [t]    list(t), [t]       const alchem_list * (the result: alchem_list *)
       {tu}   {t, u}             const alchem_list *, an item for each element
       %{kv}  %{k => v}          const alchem_map * (the result: alchem_map *)
       r      reference()        void *, a resource's data (alchem_new_resource)
       v      :ok (result only)  void

   so that {"lookup", "%{si}s:{ai}", lookup} takes a map of strings to
   integers and a string, and gives a tuple of an atom and an integer.
   Every function takes the alchem_env * first. An argument and everything
   it holds are the program's, and must not be written or kept. */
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

/* A list or a tuple of count items to fill and return, NULL when there is
   no room. */
static inline alchem_list *alchem_new_list(alchem_env *env, size_t count) {
    alchem_list *list = (alchem_list *)alchem_alloc(env, sizeof(alchem_list));
    alchem_item *items = (alchem_item *)alchem_alloc(env, (count ? count : 1) * sizeof(alchem_item));
    if (!list || !items || count > SIZE_MAX / sizeof(alchem_item)) return NULL;
    list->count = (int64_t)count;
    list->items = items;
    return list;
}

/* A map of count entries to fill and return, NULL when there is no room.
   Each key is given once. */
static inline alchem_map *alchem_new_map(alchem_env *env, size_t count) {
    alchem_map *map = (alchem_map *)alchem_alloc(env, sizeof(alchem_map));
    alchem_item *keys = (alchem_item *)alchem_alloc(env, (count ? count : 1) * sizeof(alchem_item));
    alchem_item *values = (alchem_item *)alchem_alloc(env, (count ? count : 1) * sizeof(alchem_item));
    if (!map || !keys || !values || count > SIZE_MAX / sizeof(alchem_item)) return NULL;
    map->count = (int64_t)count;
    map->keys = keys;
    map->values = values;
    return map;
}

/* A binary or an atom of a C string. */
static inline alchem_binary *alchem_make_string(alchem_env *env, const char *text) {
    return alchem_make_binary(env, text, strlen(text));
}

/* A resource's handle has gone: the destructor once no handle is left. */
static void alchem_resource_release(alchem_resource *resource) {
    if (--resource->held > 0) return;
    if (resource->type->destroy) resource->type->destroy(resource + 1);
    resource->mark = 0;
#ifndef ALCHEM_NIF_BEAM
    free(resource);
#endif
}

/* A resource of size bytes of a type, zero, to fill and return: the
   program holds it until no value of its has it, then the type's destroy
   runs and the memory is given back. NULL when there is no room. A
   resource made is returned, or it is never given back. */
static inline void *alchem_new_resource(alchem_env *env, const alchem_resource_type *type, size_t size) {
    alchem_resource *resource;
    (void)env;
    if (size > SIZE_MAX - sizeof(alchem_resource)) return NULL;
#ifdef ALCHEM_NIF_BEAM
    resource = (alchem_resource *)enif_alloc_resource(alchem_beam_resources, sizeof(alchem_resource) + size);
    if (resource) memset(resource, 0, sizeof(alchem_resource) + size);
#else
    resource = (alchem_resource *)calloc(1, sizeof(alchem_resource) + size);
#endif
    if (!resource) return NULL;
    resource->mark = ALCHEM_RESOURCE_MARK;
    resource->type = type;
    resource->release = alchem_resource_release;
    return resource + 1;
}

/* A resource's data where it is of the type, NULL where it is not. */
static inline void *alchem_resource_of(void *data, const alchem_resource_type *type) {
    alchem_resource *resource = (alchem_resource *)data - 1;
    return data && resource->mark == ALCHEM_RESOURCE_MARK && resource->type == type ? data : NULL;
}

/* A signal: a resource another thread wakes the program with. The library
   keeps its own queue of what happened (with a lock of its own), and any
   thread calls alchem_notify after it adds to it; NIF.wait(signal) in the
   program waits, without holding up the other processes, until a notify
   has come since it last waited. Several notifies before a wait are one. */
#define ALCHEM_SIGNAL_MARK 0x7369676e616c2121LL
typedef struct {
    int64_t mark;
    int64_t readable;
    int64_t writable;
    /* On Windows the program's own descriptor of the reading end, once the
       program has waited (-1 before), and how the program closes it. */
    int64_t adopted;
    int64_t (*close)(int64_t);
} alchem_signal;

#if !defined(_WIN32)
#include <fcntl.h>
#include <unistd.h>

static void alchem_signal_closed(void *data) {
    alchem_signal *signal = (alchem_signal *)data;
    close((int)signal->readable);
    close((int)signal->writable);
}
static const alchem_resource_type alchem_signal_type = {"alchem_signal", alchem_signal_closed};

/* A new signal, returned as a resource (r), NULL where the system gives no
   pipe for it. */
static inline alchem_signal *alchem_new_signal(alchem_env *env) {
    int ends[2];
    alchem_signal *signal;
    if (pipe(ends) != 0) return NULL;
    fcntl(ends[0], F_SETFL, fcntl(ends[0], F_GETFL) | O_NONBLOCK);
    fcntl(ends[1], F_SETFL, fcntl(ends[1], F_GETFL) | O_NONBLOCK);
    fcntl(ends[0], F_SETFD, FD_CLOEXEC);
    fcntl(ends[1], F_SETFD, FD_CLOEXEC);
    signal = (alchem_signal *)alchem_new_resource(env, &alchem_signal_type, sizeof(alchem_signal));
    if (!signal) {
        close(ends[0]);
        close(ends[1]);
        return NULL;
    }
    signal->mark = ALCHEM_SIGNAL_MARK;
    signal->readable = ends[0];
    signal->writable = ends[1];
    signal->adopted = -1;
    signal->close = NULL;
    return signal;
}

/* Wakes the program's NIF.wait of the signal; from any thread. */
static inline void alchem_notify(alchem_signal *signal) {
    char one = 1;
    ssize_t written = write((int)signal->writable, &one, 1);
    (void)written;
}
#else
#include <windows.h>

/* On Windows the pipe is one of Windows' own. The program takes its
   reading end as a descriptor of its own the first time it waits
   (NIF.wait), and closes it, the handle with it, when the signal goes. */
static void alchem_signal_closed(void *data) {
    alchem_signal *signal = (alchem_signal *)data;
    if (signal->adopted >= 0 && signal->close) signal->close(signal->adopted);
    else CloseHandle((HANDLE)(intptr_t)signal->readable);
    CloseHandle((HANDLE)(intptr_t)signal->writable);
}
static const alchem_resource_type alchem_signal_type = {"alchem_signal", alchem_signal_closed};

/* A new signal, returned as a resource (r), NULL where the system gives no
   pipe for it. */
static inline alchem_signal *alchem_new_signal(alchem_env *env) {
    HANDLE readable, writable;
    alchem_signal *signal;
    if (!CreatePipe(&readable, &writable, NULL, 1 << 16)) return NULL;
    signal = (alchem_signal *)alchem_new_resource(env, &alchem_signal_type, sizeof(alchem_signal));
    if (!signal) {
        CloseHandle(readable);
        CloseHandle(writable);
        return NULL;
    }
    signal->mark = ALCHEM_SIGNAL_MARK;
    signal->readable = (int64_t)(intptr_t)readable;
    signal->writable = (int64_t)(intptr_t)writable;
    signal->adopted = -1;
    signal->close = NULL;
    return signal;
}

/* Wakes the program's NIF.wait of the signal; from any thread. */
static inline void alchem_notify(alchem_signal *signal) {
    char one = 1;
    DWORD written = 0;
    WriteFile((HANDLE)(intptr_t)signal->writable, &one, 1, &written, NULL);
}
#endif

/* Where the type whose letters start at types ends. */
static inline const char *alchem_type_end(const char *types) {
    int depth = 0;
    if (*types == '%') types++;
    do {
        if (*types == '[' || *types == '{') depth++;
        else if (*types == ']' || *types == '}') depth--;
        else if (*types == 0) return types;
        types++;
    } while (depth > 0);
    return types;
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
static const alchem_nif_entry *alchem_beam_entries;

static void alchem_beam_destroy(ErlNifEnv *beam, void *object) {
    alchem_resource *resource = (alchem_resource *)object;
    (void)beam;
    if (resource->mark == ALCHEM_RESOURCE_MARK && resource->type->destroy) resource->type->destroy(resource + 1);
}

/* The one kind of resource of the BEAM's that the library's are. */
static int alchem_beam_load(ErlNifEnv *beam, void **data, ERL_NIF_TERM info) {
    (void)data;
    (void)info;
    alchem_beam_resources = enif_open_resource_type(beam, NULL, "alchem_resource", alchem_beam_destroy, ERL_NIF_RT_CREATE, NULL);
    return alchem_beam_resources == NULL;
}

typedef int64_t alchem_word;
/* Every function is called as one of 31 words and 8 floats: the words past
   the registers go on the stack in their order, as a function of fewer
   takes them, and the floats stay in their registers, so each function
   gets its own arguments (eight floats at most). */
#define ALCHEM_BEAM_WORDS 31
#define ALCHEM_BEAM_TYPES alchem_env *, alchem_word, alchem_word, alchem_word, alchem_word, alchem_word, alchem_word, alchem_word, alchem_word, alchem_word, alchem_word, alchem_word, alchem_word, alchem_word, alchem_word, alchem_word, alchem_word, alchem_word, alchem_word, alchem_word, alchem_word, alchem_word, alchem_word, alchem_word, alchem_word, alchem_word, alchem_word, alchem_word, alchem_word, alchem_word, alchem_word, alchem_word, \
    double, double, double, double, double, double, double, double
#define ALCHEM_BEAM_GIVEN &env, w[0], w[1], w[2], w[3], w[4], w[5], w[6], w[7], w[8], w[9], w[10], w[11], w[12], w[13], w[14], w[15], w[16], w[17], w[18], w[19], w[20], w[21], w[22], w[23], w[24], w[25], w[26], w[27], w[28], w[29], w[30], \
    d[0], d[1], d[2], d[3], d[4], d[5], d[6], d[7]

/* A term as an item of the type at *types, which is passed over. */
static int alchem_beam_in(ErlNifEnv *beam, alchem_env *env, ERL_NIF_TERM term, const char **types, alchem_item *out) {
    const char *t = *types;
    *types = alchem_type_end(t);
    switch (*t) {
    case 'i': {
        ErlNifSInt64 value;
        if (!enif_get_int64(beam, term, &value)) return 0;
        out->i = value;
        return 1;
    }
    case 'f':
        return enif_get_double(beam, term, &out->f);
    case 'b': {
        char name[8];
        if (!enif_get_atom(beam, term, name, sizeof name, ERL_NIF_LATIN1)) return 0;
        if (strcmp(name, "true") && strcmp(name, "false")) return 0;
        out->i = name[0] == 't';
        return 1;
    }
    case 's': {
        ErlNifBinary given;
        alchem_binary *binary = (alchem_binary *)alchem_alloc(env, sizeof(alchem_binary));
        if (!binary || !enif_inspect_binary(beam, term, &given)) return 0;
        binary->data = (const char *)given.data;
        binary->size = (int64_t)given.size;
        out->s = binary;
        return 1;
    }
    case 'a': {
        unsigned size;
        char *name;
        if (!enif_get_atom_length(beam, term, &size, ERL_NIF_UTF8)) return 0;
        name = (char *)alchem_alloc(env, size + 1);
        if (!name || !enif_get_atom(beam, term, name, size + 1, ERL_NIF_UTF8)) return 0;
        out->s = alchem_make_binary(env, name, size);
        return out->s != NULL;
    }
    case 'r': {
        void *object;
        if (!enif_get_resource(beam, term, alchem_beam_resources, &object)) return 0;
        out->r = (alchem_resource *)object + 1;
        return 1;
    }
    case '[': {
        unsigned count, i;
        ERL_NIF_TERM head, tail = term;
        if (!enif_get_list_length(beam, term, &count)) return 0;
        out->l = alchem_new_list(env, count);
        if (!out->l) return 0;
        for (i = 0; i < count; i++) {
            const char *element = t + 1;
            if (!enif_get_list_cell(beam, tail, &head, &tail)) return 0;
            if (!alchem_beam_in(beam, env, head, &element, &out->l->items[i])) return 0;
        }
        return 1;
    }
    case '{': {
        int arity, i;
        const ERL_NIF_TERM *elements;
        const char *element = t + 1;
        if (!enif_get_tuple(beam, term, &arity, &elements)) return 0;
        out->l = alchem_new_list(env, (size_t)arity);
        if (!out->l) return 0;
        for (i = 0; i < arity; i++) {
            if (*element == '}') return 0;
            if (!alchem_beam_in(beam, env, elements[i], &element, &out->l->items[i])) return 0;
        }
        return *element == '}';
    }
    case '%': {
        size_t count, i = 0;
        ErlNifMapIterator entries;
        ERL_NIF_TERM key, value;
        if (!enif_get_map_size(beam, term, &count)) return 0;
        out->m = alchem_new_map(env, count);
        if (!out->m || !enif_map_iterator_create(beam, term, &entries, ERL_NIF_MAP_ITERATOR_FIRST)) return 0;
        while (enif_map_iterator_get_pair(beam, &entries, &key, &value)) {
            const char *k = t + 2, *v = alchem_type_end(t + 2);
            if (!alchem_beam_in(beam, env, key, &k, &out->m->keys[i]) || !alchem_beam_in(beam, env, value, &v, &out->m->values[i])) {
                enif_map_iterator_destroy(beam, &entries);
                return 0;
            }
            i++;
            enif_map_iterator_next(beam, &entries);
        }
        enif_map_iterator_destroy(beam, &entries);
        return 1;
    }
    }
    return 0;
}

/* An item of the type at types as a term. */
static int alchem_beam_out(ErlNifEnv *beam, const char *t, alchem_item item, ERL_NIF_TERM *out) {
    switch (*t) {
    case 'i':
        *out = enif_make_int64(beam, item.i);
        return 1;
    case 'f':
        *out = enif_make_double(beam, item.f);
        return 1;
    case 'b':
        *out = enif_make_atom(beam, item.i ? "true" : "false");
        return 1;
    case 's':
        if (!item.s) return 0;
        memcpy(enif_make_new_binary(beam, (size_t)item.s->size, out), item.s->data, (size_t)item.s->size);
        return 1;
    case 'a':
        return item.s && enif_make_new_atom_len(beam, item.s->data, (size_t)item.s->size, out, ERL_NIF_UTF8);
    case 'r': {
        alchem_resource *resource = (alchem_resource *)item.r - 1;
        if (!item.r || resource->mark != ALCHEM_RESOURCE_MARK) return 0;
        *out = enif_make_resource(beam, resource);
        /* The reference it was made with goes once a term holds it. */
        if (!resource->held) {
            resource->held = 1;
            enif_release_resource(resource);
        }
        return 1;
    }
    case '[': {
        ERL_NIF_TERM list = enif_make_list(beam, 0), element;
        int64_t i;
        if (!item.l) return 0;
        for (i = item.l->count - 1; i >= 0; i--) {
            if (!alchem_beam_out(beam, t + 1, item.l->items[i], &element)) return 0;
            list = enif_make_list_cell(beam, element, list);
        }
        *out = list;
        return 1;
    }
    case '{': {
        ERL_NIF_TERM elements[64];
        const char *element = t + 1;
        int64_t i;
        if (!item.l || item.l->count > 64) return 0;
        for (i = 0; i < item.l->count; i++) {
            if (*element == '}' || !alchem_beam_out(beam, element, item.l->items[i], &elements[i])) return 0;
            element = alchem_type_end(element);
        }
        if (*element != '}') return 0;
        *out = enif_make_tuple_from_array(beam, elements, (unsigned)item.l->count);
        return 1;
    }
    case '%': {
        ERL_NIF_TERM map = enif_make_new_map(beam), key, value;
        const char *k = t + 2, *v = alchem_type_end(t + 2);
        int64_t i;
        if (!item.m) return 0;
        for (i = 0; i < item.m->count; i++) {
            if (!alchem_beam_out(beam, k, item.m->keys[i], &key) || !alchem_beam_out(beam, v, item.m->values[i], &value)) return 0;
            if (!enif_make_map_put(beam, map, key, value, &map)) return 0;
        }
        *out = map;
        return 1;
    }
    }
    return 0;
}

static ERL_NIF_TERM alchem_beam_call(ErlNifEnv *beam, int argc, const ERL_NIF_TERM argv[], int k) {
    const alchem_nif_entry *entry = &alchem_beam_entries[k];
    alchem_env env = {ALCHEM_NIF_VERSION, NULL, NULL, NULL, NULL, NULL};
    alchem_word w[ALCHEM_BEAM_WORDS] = {0};
    double d[8] = {0, 0, 0, 0, 0, 0, 0, 0};
    int words = 0, floats = 0, i = 0;
    const char *types = entry->types;
    ERL_NIF_TERM result;
    alchem_item item;
    (void)argc;
    for (; *types != ':'; i++) {
        if (*types == 'f') {
            if (floats == 8 || !alchem_beam_in(beam, &env, argv[i], &types, &item)) goto badarg;
            d[floats++] = item.f;
        } else {
            if (words == ALCHEM_BEAM_WORDS || !alchem_beam_in(beam, &env, argv[i], &types, &item)) goto badarg;
            w[words++] = item.i;
        }
    }
    types++;
    switch (*types) {
    case 'f':
        item.f = ((double (*)(ALCHEM_BEAM_TYPES))entry->function)(ALCHEM_BEAM_GIVEN);
        break;
    case 'b':
        item.i = ((bool (*)(ALCHEM_BEAM_TYPES))entry->function)(ALCHEM_BEAM_GIVEN);
        break;
    case 'v':
        ((void (*)(ALCHEM_BEAM_TYPES))entry->function)(ALCHEM_BEAM_GIVEN);
        item.i = 0;
        break;
    default:
        item.i = ((int64_t (*)(ALCHEM_BEAM_TYPES))entry->function)(ALCHEM_BEAM_GIVEN);
    }
    if (env.error) {
        ERL_NIF_TERM message;
        size_t size = strlen(env.error);
        memcpy(enif_make_new_binary(beam, size, &message), env.error, size);
        result = enif_raise_exception(beam, message);
    } else if (*types == 'v') {
        result = enif_make_atom(beam, "ok");
    } else if (!alchem_beam_out(beam, types, item, &result)) {
        result = enif_make_badarg(beam);
    }
    alchem_release(&env);
    return result;
badarg:
    alchem_release(&env);
    return enif_make_badarg(beam);
}

/* How many arguments a function's types have. */
static unsigned alchem_beam_arity(const char *types) {
    unsigned count = 0;
    while (*types && *types != ':') {
        types = alchem_type_end(types);
        count++;
    }
    return count;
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
            ERL_NIF_MAJOR_VERSION, ERL_NIF_MINOR_VERSION, #MODULE, 0, functions, alchem_beam_load, NULL, NULL, NULL, \
            ERL_NIF_VM_VARIANT, 1, sizeof(ErlNifResourceTypeInit), ERL_NIF_MIN_ERTS_VERSION}; \
        int count = (int)(sizeof(ENTRIES) / sizeof((ENTRIES)[0])), i; \
        ERL_NIF_INIT_BODY; \
        if (count > 64) return NULL; \
        alchem_beam_entries = ENTRIES; \
        for (i = 0; i < count; i++) { \
            functions[i].name = (ENTRIES)[i].name; \
            functions[i].arity = alchem_beam_arity((ENTRIES)[i].types); \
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
