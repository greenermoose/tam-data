# tam-data - terminal spreadsheet multitool
#
# Phase 0: strict C11 build linking libtam statically, plus an ASan/UBSan
# unit-test harness. libtam 0.10.0 or later is discovered with
# `pkg-config libtam`; set LIBTAM_PREFIX (or LIBTAM_CFLAGS/LIBTAM_LIBS) for a
# prefix outside pkg-config's default search path.

CC       ?= cc
CFLAGS   ?= -O2 -Wall -Wextra -Wpedantic -Werror -std=c11
CPPFLAGS += -D_POSIX_C_SOURCE=200809L -D_GNU_SOURCE -Isrc

# When Nix is detected (e.g. Tamlinux with Home Manager, where ~/.local/bin is
# store-linked and /usr/local is retired), default user installs go to
# $(HOME)/.local rather than root-owned /usr/local.
ifndef PREFIX
  ifneq ($(or $(NIX_PROFILES),$(wildcard $(HOME)/.nix-profile)),)
    PREFIX := $(HOME)/.local
  else
    PREFIX := /usr/local
  endif
endif
BINDIR   ?= $(PREFIX)/bin

PKG_CONFIG ?= pkg-config
ifndef LIBTAM_PREFIX
  ifeq ($(origin LIBTAM_LIBS),undefined)
    ifneq ($(wildcard $(PREFIX)/include/tam.h),)
      LIBTAM_PREFIX := $(PREFIX)
    else ifneq ($(wildcard $(HOME)/.local/include/tam.h),)
      LIBTAM_PREFIX := $(HOME)/.local
    else ifneq ($(wildcard $(HOME)/.local/dev/include/tam.h),)
      LIBTAM_PREFIX := $(HOME)/.local/dev
    endif
  endif
endif
ifdef LIBTAM_PREFIX
LIBTAM_CFLAGS ?= -I$(LIBTAM_PREFIX)/include
LIBTAM_LIBS   ?= -L$(LIBTAM_PREFIX)/lib -ltam
LIBTAM_ERROR  := $(if $(shell grep -s -l tam_fd_read_all $(LIBTAM_PREFIX)/include/tam.h),,LIBTAM_PREFIX=$(LIBTAM_PREFIX) has no libtam 0.10.0 or later include/tam.h)
else ifeq ($(origin LIBTAM_LIBS),undefined)
LIBTAM_FOUND  := $(shell $(PKG_CONFIG) --atleast-version=0.10.0 libtam 2>/dev/null && echo yes)
LIBTAM_CFLAGS := $(if $(LIBTAM_FOUND),$(shell $(PKG_CONFIG) --cflags libtam))
LIBTAM_LIBS   := $(if $(LIBTAM_FOUND),$(shell $(PKG_CONFIG) --libs libtam))
LIBTAM_ERROR  := $(if $(LIBTAM_FOUND),,$(PKG_CONFIG) cannot find libtam 0.10.0 or later)
endif

LDFLAGS  ?=
LDLIBS   ?= -lm

TD_BUILD_ID := $(shell git -C $(CURDIR) describe --always --dirty 2>/dev/null)
CPPFLAGS += -DTD_BUILD_ID=\"$(TD_BUILD_ID)\"

BUILD    := build
BIN       := $(BUILD)/tam-data
TEST_BIN  := $(BUILD)/test_tam-data
BENCH_BIN := $(BUILD)/bench_tam-data

SRC := src/arena.c src/val.c src/expr.c src/sheet.c src/csv.c src/json.c \
       src/formats.c src/options.c src/metasheets.c src/plot.c src/term.c \
       src/input.c src/clipboard.c src/cmdlog.c src/agg.c src/tam-data.c
DEPS := src/version.h src/utf8.h src/arena.h src/val.h src/expr.h src/sheet.h \
        src/csv.h src/json.h src/formats.h src/options.h src/metasheets.h \
        src/plot.h src/term.h src/input.h src/clipboard.h src/cmdlog.h \
        src/agg.h src/tam-data.h

VERSION_FILE := VERSION
TD_VERSION := $(shell tr -d '[:space:]' < $(VERSION_FILE))
TD_VERSION_MAJOR := $(shell echo $(TD_VERSION) | cut -d. -f1)
TD_VERSION_MINOR := $(shell echo $(TD_VERSION) | cut -d. -f2)
TD_VERSION_PATCH := $(shell echo $(TD_VERSION) | cut -d. -f3)

src/version.h: $(VERSION_FILE)
	@{ \
	  echo '#ifndef TD_VERSION_H'; \
	  echo '#define TD_VERSION_H'; \
	  echo ''; \
	  echo '#define TD_VERSION_MAJOR $(TD_VERSION_MAJOR)'; \
	  echo '#define TD_VERSION_MINOR $(TD_VERSION_MINOR)'; \
	  echo '#define TD_VERSION_PATCH $(TD_VERSION_PATCH)'; \
	  echo '#define TD_VERSION_STRING "$(TD_VERSION)"'; \
	  echo ''; \
	  echo '#ifndef TD_BUILD_ID'; \
	  echo '#define TD_BUILD_ID ""'; \
	  echo '#endif'; \
	  echo ''; \
	  echo 'static inline const char *td_version(void)'; \
	  echo '{'; \
	  echo '    return TD_VERSION_STRING;'; \
	  echo '}'; \
	  echo ''; \
	  echo 'static inline const char *td_build_id(void)'; \
	  echo '{'; \
	  echo '    return TD_BUILD_ID;'; \
	  echo '}'; \
	  echo ''; \
	  echo '#endif /* TD_VERSION_H */'; \
	} > $@

OBJS      := $(SRC:src/%.c=$(BUILD)/obj/%.o)
TEST_SRCS := tests/test_main.c tests/test_arena.c tests/test_val.c \
             tests/test_expr.c tests/test_sheet.c tests/test_csv.c \
             tests/test_term.c tests/test_input.c tests/test_clipboard.c \
             tests/test_cmdlog.c tests/test_agg.c tests/test_metasheets.c \
             tests/test_plot.c tests/test_formats.c
TEST_OBJS := $(TEST_SRCS:tests/%.c=$(BUILD)/test/%.o) \
             $(SRC:src/%.c=$(BUILD)/test/src/%.o)
BENCH_OBJS := $(filter-out $(BUILD)/obj/tam-data.o,$(OBJS)) \
              $(BUILD)/bench_obj/bench_tam_data.o

TEST_CFLAGS  ?= -O1 -g -fsanitize=address,undefined -fno-omit-frame-pointer
TEST_LDFLAGS ?= -fsanitize=address,undefined

CONFIG := $(CC)|$(CPPFLAGS)|$(CFLAGS)|$(TEST_CFLAGS)|$(TEST_LDFLAGS)|$(LDFLAGS)|$(LDLIBS)|$(LIBTAM_CFLAGS)|$(LIBTAM_LIBS)|$(PREFIX)

.PHONY: all command test smoke bench bench-quick install uninstall clean libtam-check FORCE
.DEFAULT_GOAL := all

all: command
command: $(BIN)

$(BUILD):
	mkdir -p $(BUILD)/obj $(BUILD)/test/src $(BUILD)/bench_obj

# Rebuild everything when the compiler, flags or install prefix change, but
# leave timestamps alone when the configuration is identical.
$(BUILD)/.flags: FORCE | $(BUILD)
	@printf '%s\n' '$(CONFIG)' | cmp -s - $@ || printf '%s\n' '$(CONFIG)' > $@

libtam-check:
ifneq ($(LIBTAM_ERROR),)
	@printf '%s\n' 'tam-data: cannot build: $(LIBTAM_ERROR).' \
		'  Install libtam 0.10.0 or later first:   make -C <libtam checkout> install PREFIX=<prefix>' \
		'  then let pkg-config see it:   export PKG_CONFIG_PATH=<prefix>/lib/pkgconfig' \
		'  or name the prefix:   make LIBTAM_PREFIX=<prefix>' >&2
	@exit 1
endif

$(BUILD)/obj/%.o: src/%.c $(DEPS) $(BUILD)/.flags | $(BUILD) libtam-check
	$(CC) $(CPPFLAGS) $(CFLAGS) $(LIBTAM_CFLAGS) -c $< -o $@

$(BIN): $(OBJS) | $(BUILD)
	$(CC) $(OBJS) $(LDFLAGS) $(LIBTAM_LIBS) $(LDLIBS) -o $@

$(BUILD)/test/src/%.o: src/%.c $(DEPS) $(BUILD)/.flags | $(BUILD) libtam-check
	$(CC) $(CPPFLAGS) $(CFLAGS) $(TEST_CFLAGS) $(LIBTAM_CFLAGS) \
		-DTD_TAM_DATA_NO_MAIN -c $< -o $@

$(BUILD)/test/%.o: tests/%.c tests/test.h $(DEPS) $(BUILD)/.flags | $(BUILD) libtam-check
	$(CC) $(CPPFLAGS) $(CFLAGS) $(TEST_CFLAGS) $(LIBTAM_CFLAGS) -c $< -o $@

$(TEST_BIN): $(TEST_OBJS) | $(BUILD)
	$(CC) $(TEST_CFLAGS) $(TEST_LDFLAGS) $(TEST_OBJS) $(LDFLAGS) \
		$(LIBTAM_LIBS) $(LDLIBS) -o $@

test: $(TEST_BIN)
	ASAN_OPTIONS=detect_leaks=1:abort_on_error=1 \
	UBSAN_OPTIONS=halt_on_error=1:print_stacktrace=1 \
	./$(TEST_BIN)

smoke: $(BIN)
	sh tests/smoke.sh $(BIN)

$(BUILD)/bench_obj/%.o: bench/%.c $(DEPS) $(BUILD)/.flags | $(BUILD) libtam-check
	@mkdir -p $(BUILD)/bench_obj
	$(CC) $(CPPFLAGS) $(CFLAGS) $(LIBTAM_CFLAGS) -c $< -o $@

$(BENCH_BIN): $(BENCH_OBJS) | $(BUILD)
	$(CC) $(BENCH_OBJS) $(LDFLAGS) $(LIBTAM_LIBS) $(LDLIBS) -o $@

bench-quick: $(BIN) $(BENCH_BIN)
	./$(BENCH_BIN) --quick

bench: $(BIN) $(BENCH_BIN)
	./$(BENCH_BIN) --full

install: $(BIN)
	install -d $(DESTDIR)$(BINDIR)
	install -m 755 $(BIN) $(DESTDIR)$(BINDIR)/tam-data

uninstall:
	rm -f $(DESTDIR)$(BINDIR)/tam-data

clean:
	rm -rf $(BUILD)

FORCE:
