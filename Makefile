# ArabicLib build
#   make test     PC: unit tests + headless UI test with a fake GTK (no GTK needed)
#   make kindle   build/arabiclib for the Kindle. Run it ON an armhf system with
#                 libgtk2.0-dev (the GitHub workflow / build_docker.sh do that).
CC      ?= gcc
CFLAGS  ?= -Os
WARN    = -std=gnu99 -Wall -Wextra
SRC     = src/ui.c src/core.c src/net.c

kindle: build/arabiclib
build/arabiclib: $(SRC) src/core.h src/net.h
	@mkdir -p build
	$(CC) $(CFLAGS) $(WARN) -o $@ $(SRC) $$(pkg-config --cflags --libs gtk+-2.0) -Wl,--as-needed
	-strip $@
	@echo "--- needs GLIBC up to:"; objdump -T $@ | grep -o 'GLIBC_[0-9.]*' | sort -uV | tail -1
	@echo "--- shared libraries:"; readelf -d $@ | grep NEEDED

test:
	$(CC) $(WARN) -g -fsanitize=address,undefined -o /tmp/al_test_core tests/test_core.c src/core.c src/net.c
	/tmp/al_test_core
	$(CC) $(WARN) -g -fsanitize=address,undefined -Igtk_stub -o /tmp/al_test_ui tests/test_ui.c tests/gtk_fake.c src/core.c src/net.c
	ASAN_OPTIONS=detect_leaks=0 /tmp/al_test_ui

check:
	$(CC) $(WARN) -fsyntax-only -Igtk_stub src/ui.c

clean:
	rm -rf build
.PHONY: kindle test check clean
