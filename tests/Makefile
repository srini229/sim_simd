# make           runs every case and every bad input on ../sim (see run.sh)
# make variants  builds sim.cc in three other ways into build/ and runs the same on each:
#                  plain    -DNO_AVX512 -DNO_SHA3: AVX2, or NEON without the SHA3 instructions
#                  tables   a schedule that takes every table it can
#                  checked  with the address and undefined-behaviour sanitizers
#                and runs it once more on ../sim with SIM_PAIRS=1: the sums from the counts of pairs, where
#                the processor has GFNI and they come from digits by default
# make listing   checks the assembly file that sim --asm writes for every case (see listing.py; needs
#                python3, and the GNU assembler to compare the bytes); SIM=<path> checks another build
# make fuzz      random circuits against the reference of gen.py (needs python3);
#                N=<count> and SEED=<seed> choose how many and which
# make gpu       runs every case on NVIDIA GPUs with SIM_GPU, under six settings (see gpu.sh; needs a GPU
#                and its driver)
# make regen     writes cases/ and expected again with gen.py (needs python3)
SIM = ../sim
CXX ?= g++
CXXFLAGS ?= -O3
NATIVE = $(if $(filter aarch64 arm64,$(shell uname -m)),-mcpu=native,-march=native)
N ?= 300

test: $(SIM)
	@sh run.sh $(SIM)

FLAGS_plain = $(CXXFLAGS) -DNO_AVX512 -DNO_SHA3
FLAGS_tables = $(CXXFLAGS) -DSCHEDULE_COSTS=0,0,0,0,-1e30
# Clang's check of a called function's type reads the eight bytes before the function. Before the code
# that sim generates there is no memory, so that one check is off. GCC has no such check and no such flag.
CLANG = $(findstring clang,$(shell $(CXX) --version 2>/dev/null))
FLAGS_checked = -O1 -g -fsanitize=address,undefined $(if $(CLANG),-fno-sanitize=function) -fno-sanitize-recover=all -D_GLIBCXX_ASSERTIONS

build/sim-%: ../sim.cc
	@mkdir -p build
	$(CXX) -std=c++17 $(FLAGS_$*) $(NATIVE) -pthread -o $@ ../sim.cc

# sim leaves its tables and its code to the end of the process, which the sanitizer would report as leaks
variants: build/sim-plain build/sim-tables build/sim-checked
	@for v in plain tables checked; do \
		printf '%s: ' $$v; ASAN_OPTIONS=detect_leaks=0 sh run.sh build/sim-$$v || exit 1; \
	done
	@printf 'pairs: '; SIM_PAIRS=1 sh run.sh $(SIM)

listing: $(SIM)
	@python3 listing.py $(SIM)

fuzz: $(SIM)
	python3 gen.py --fuzz $(N) $(if $(SEED),--seed $(SEED)) --sim $(SIM)

gpu: $(SIM)
	@sh gpu.sh $(SIM)

regen:
	python3 gen.py

$(SIM): ../sim.cc
	$(MAKE) --no-print-directory -C .. sim

.PHONY: test variants listing fuzz gpu regen
