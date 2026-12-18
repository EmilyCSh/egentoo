CC      ?= clang
AR      ?= llvm-ar
NM      ?= llvm-nm
OBJCOPY ?= llvm-objcopy
PREFIX  ?= /usr
LIBDIR  ?= $(PREFIX)/lib/gcompat
DESTDIR ?=

CFLAGS  ?= -O2 -pipe
LDFLAGS ?=

LIBCC_FILE ?= $(shell $(CC) -print-libgcc-file-name)

all: libatomic.so.1 libgcc_s.so.1

rt-objs.stamp: $(LIBCC_FILE)
	rm -rf rt-objs
	mkdir -p rt-objs
	cd rt-objs && $(AR) x "$(LIBCC_FILE)"
	@if [ ! -f rt-objs/atomic.c.o ]; then \
		echo "error: $(LIBCC_FILE) does not contain atomic.c.o (requires Clang compiler-rt builtins)" >&2; \
		exit 1; \
	fi
	for f in rt-objs/*.o; do \
		$(NM) --defined-only --extern-only --format=just-symbols "$$f" > "$$f.syms"; \
		if [ -s "$$f.syms" ]; then \
			$(OBJCOPY) --set-symbols-visibility="$$f.syms=default" "$$f"; \
		fi; \
	done
	touch $@

libatomic.so.1: rt-objs.stamp
	$(CC) $(CFLAGS) $(LDFLAGS) -shared -Wl,-soname,libatomic.so.1 -Wl,-z,noexecstack \
		-o $@ rt-objs/atomic.c.o

libgcc_s.so.1: rt-objs.stamp
	$(CC) $(CFLAGS) $(LDFLAGS) -shared -Wl,-soname,libgcc_s.so.1 -Wl,-Bsymbolic -Wl,-z,noexecstack \
		-o $@ $$(ls rt-objs/*.o | grep -v '/atomic\.c\.o$$') -Wl,--no-as-needed -lunwind

install: all
	install -D -m 755 libatomic.so.1 "$(DESTDIR)$(LIBDIR)/libatomic.so.1"
	install -D -m 755 libgcc_s.so.1 "$(DESTDIR)$(LIBDIR)/libgcc_s.so.1"

clean:
	rm -rf rt-objs rt-objs.stamp libatomic.so.1 libgcc_s.so.1

.PHONY: all install clean
