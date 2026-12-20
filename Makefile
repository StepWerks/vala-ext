# make           build vala-ext in build/
# make install   build it, then install it (with sudo)
# make test      run the tests
# make clean     remove build/

# Debian and Ubuntu name muon's command muon-meson.
MUON := $(shell command -v muon 2>/dev/null || command -v muon-meson 2>/dev/null)
NINJA ?= ninja
SUDO ?= sudo
# The Vala release to build on.
VALA_VERSION ?= latest

all: build/build.ninja
	$(NINJA) -C build

build/build.ninja:
	@test -n "$(MUON)" || { echo "muon not found: see Prerequisites in README.md"; exit 1; }
	$(MUON) setup -Dvala_version=$(VALA_VERSION) build

install: all
	$(SUDO) $(MAKE) -C build/vala/src install
	@command -v valac >/dev/null || echo "valac was installed in the prefix's bin, which is not on PATH"

test: all
	$(MUON) -C build test

clean:
	rm -rf build

.PHONY: all install test clean
