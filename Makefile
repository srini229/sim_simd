# make          builds sim
# make check    runs the small examples and checks their results
# make test     runs the unit tests of tests/: 55 circuits under each setting, and inputs that sim must refuse
# make test-all the same, and once more on three other builds of sim.cc (see tests/Makefile)
# make listing  checks the assembly file that sim --asm writes, on the circuits of the unit tests (needs python3)
# make fuzz     random circuits against a reference (needs python3)
# make big      runs the two miters of 2^32 assignments, with and without the cache
# make long     runs the two long examples: log2 (about a minute) and mult20 (tens of minutes); SIM_THREADS=<t> shortens them
# make test-gpu the unit tests on NVIDIA GPUs (SIM_GPU), then mult16 and mult20 on them (needs a GPU and its driver)
# make jit      builds and runs examples/jit_min.c, a just-in-time compiler for three gates (x86-64 with AVX2 only)
CXX ?= g++
CXXFLAGS ?= -O3
NATIVE = $(if $(filter aarch64 arm64,$(shell uname -m)),-mcpu=native,-march=native)

sim: sim.cc
	$(CXX) -std=c++17 $(CXXFLAGS) $(NATIVE) -pthread -o $@ sim.cc

check: sim
	$(MAKE) --no-print-directory -C examples

test: sim
	$(MAKE) --no-print-directory -C tests

test-all: test
	$(MAKE) --no-print-directory -C tests variants

listing: sim
	$(MAKE) --no-print-directory -C tests listing

fuzz: sim
	$(MAKE) --no-print-directory -C tests fuzz

big: sim
	$(MAKE) --no-print-directory -C examples big

log2 mult20 long: sim
	$(MAKE) --no-print-directory -C examples $@

test-gpu: sim
	$(MAKE) --no-print-directory -C tests gpu
	$(MAKE) --no-print-directory -C examples gpu

jit:
	$(MAKE) --no-print-directory -C examples jit

clean:
	$(RM) sim examples/jit_min
	$(RM) -r tests/build tests/failed

.PHONY: check test test-all test-gpu listing fuzz big log2 mult20 long jit clean
