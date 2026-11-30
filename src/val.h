#ifndef TD_VAL_H
#define TD_VAL_H

#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

/* Zero-copy string slice: either arena-interned bytes or a window into an
 * mmap-backed source file. data == NULL means an absent slice. */
typedef struct {
    const char *data;
    uint32_t len;
} td_slice_t;

typedef enum {
    TD_TYPE_ANY = 0,   /* untyped raw string slice, sigil ' ' */
    TD_TYPE_STR,       /* explicit string, sigil '~' */
    TD_TYPE_INT,       /* int64_t, sigil '#' */
    TD_TYPE_FLOAT,     /* double, sigil '%' */
    TD_TYPE_CURRENCY,  /* double, sigil '$' */
    TD_TYPE_DATE,      /* int64_t UTC epoch seconds, sigil '@' */
    TD_TYPE_NULL,      /* missing value, no sigil */
    TD_TYPE_ERR        /* failed conversion, sigil '!' */
} td_type_t;

/* Compact 16-byte tagged value (LP64): type + slice len + 8-byte payload. */
typedef struct {
    uint8_t type; /* td_type_t */
    uint8_t _pad[3];
    uint32_t len; /* slice length; 0 for non-slice types */
    union {
        const char *data;
        int64_t i;
        double f;
    } as;
} td_val_t;

#define TD_VAL_NULL ((td_val_t){ .type = TD_TYPE_NULL, .len = 0, .as = { .i = 0 } })
#define TD_VAL_ERR                                                         \
    ((td_val_t){ .type = TD_TYPE_ERR, .len = 0, .as = { .data = NULL } })

static inline td_slice_t td_val_as_slice(td_val_t v)
{
    return (td_slice_t){ .data = v.as.data, .len = v.len };
}

static inline void td_val_set_slice(td_val_t *v, td_type_t type, td_slice_t s)
{
    v->type = (uint8_t)type;
    v->_pad[0] = v->_pad[1] = v->_pad[2] = 0;
    v->len = s.len;
    v->as.data = s.data;
}

static inline td_val_t td_val_make_slice(td_type_t type, td_slice_t s)
{
    td_val_t v;

    td_val_set_slice(&v, type, s);
    return v;
}

td_slice_t td_slice_from_cstr(const char *s);
td_slice_t td_slice_trim(td_slice_t s);
bool td_slice_eq(td_slice_t a, td_slice_t b);
int td_slice_cmp(td_slice_t a, td_slice_t b);

const char *td_type_sigil(td_type_t t);
const char *td_type_name(td_type_t t);
bool td_type_is_numeric(td_type_t t);

td_val_t td_val_parse(td_slice_t raw, td_type_t target_type);
size_t td_val_format(td_val_t v, td_type_t col_type, char *buf, size_t cap);
int td_val_cmp(td_val_t a, td_val_t b);

#endif /* TD_VAL_H */
