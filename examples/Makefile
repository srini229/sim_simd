# make        runs the small examples in both input formats and checks each result
# make big    runs the two miters of 2^32 assignments, a 16-bit adder and a 16-bit multiplier, with and without the cache,
#             and the multiplier once more on four threads
# make log2   runs a pair of logarithm circuits with 61 000 nodes (2^32 assignments, about a minute on one thread)
# make mult20 runs a pair of 20-bit multipliers (2^40 assignments, tens of minutes on one thread)
# make long   both; SIM_THREADS=<t> in front, as in SIM_THREADS=8 make long, shortens them
# make gpu    runs the 16-bit multiplier on one NVIDIA GPU and the 20-bit ones on two (SIM_GPU; a few seconds)
# make jit    builds and runs jit_min.c, a just-in-time compiler for the three gates of orand (x86-64 with AVX2 only)
# make regen  writes add3.v and add16.v again with loa.py (needs python3)
SIM = ../sim
LIB = gates.genlib

# the counts of each example; ../README.md works them out by hand
ORAND = nonzero 9 sum_abs 9 sum_sq 9 wce_count 9
FA    = nonzero 7 sum_abs 10 sum_sq 16 wce_count 3
ADD3  = nonzero 28 sum_abs 40 sum_sq 64 wce_count 12
ADD16 = nonzero 3864985600 sum_abs 205621559296 sum_sq 17592186044416 wce_count 143327232
MULT16 = nonzero 426947693 sum_abs 6789934943830016 sum_sq 1813575601069384043331584 wce_count 1
LOG2 = nonzero 33555127 sum_abs 15286626425575103 sum_sq 9974108282759363064244933 wce_count 1
MULT20 = nonzero 104673212025 sum_abs 4960790353893392384 sum_sq 20768489079987855851140415488 wce_count 2451

# $(call run,<environment>,<arguments of sim>,<the counts expected>)
define run
	@echo; echo '$$ $(1)sim $(2)'
	@out=$$($(1)$(SIM) $(2)) || exit 1; echo "$$out"; \
	got=$$(echo "$$out" | grep '^counts:' | tr -s ' '); \
	[ "$$got" = "counts: $(3)" ] || { echo "UNEXPECTED: the counts should be $(3)"; exit 1; }
endef

small: $(SIM)
	$(call run,,orand.cnf,$(ORAND))
	$(call run,,orand.v $(LIB),$(ORAND))
	$(call run,,fa.cnf,$(FA))
	$(call run,,fa.v $(LIB),$(FA))
	$(call run,,fa5.v $(LIB),$(FA))
	$(call run,,add3.cnf,$(ADD3))
	$(call run,,add3.v $(LIB),$(ADD3))
	@echo; echo 'all seven results are as expected'

big: $(SIM)
	$(call run,SIM_CACHE_SCHEDULE=1 ,add16.v $(LIB),$(ADD16))
	$(call run,SIM_CACHE=0 ,add16.v $(LIB),$(ADD16))
	$(call run,,mult16.cnf,$(MULT16))
	$(call run,SIM_CACHE=0 ,mult16.cnf,$(MULT16))
	$(call run,SIM_THREADS=4 ,mult16.cnf,$(MULT16))
	@echo; echo 'all five results are as expected'

log2: $(SIM)
	$(call run,,log2.cnf,$(LOG2))

mult20: $(SIM)
	$(call run,,mult20.cnf,$(MULT20))

long: log2 mult20

# mult20 is long enough for the kernel that the compiler optimises to take over during the run. For that the
# compiler must run, so the driver's store of compiled kernels is off.
gpu: $(SIM)
	$(call run,CUDA_CACHE_DISABLE=1 SIM_GPU=1 ,mult16.cnf,$(MULT16))
	$(call run,CUDA_CACHE_DISABLE=1 SIM_GPU=2 ,mult20.cnf,$(MULT20))
	@echo; echo 'both results are as expected'

# jit_min.c is a program of its own, not an input of sim. Its slot 4 is f of orand: the word eee0 has nine ones
jit:
	@case $$(uname -m) in x86_64 | amd64) ;; *) echo "jit_min.c generates x86-64 instructions, and this machine is $$(uname -m)"; exit 1 ;; esac
	$(CC) -O2 -o jit_min jit_min.c
	@echo; echo '$$ ./jit_min'
	@out=$$(./jit_min) || exit 1; echo "$$out"; \
	echo "$$out" | grep -q '^slot 4 word 0: eee0eee0eee0eee0$$' || { echo "UNEXPECTED: slot 4 should be eee0eee0eee0eee0"; exit 1; }

regen:
	python3 loa.py 3 2 > add3.v
	python3 loa.py 16 8 > add16.v

$(SIM): ../sim.cc
	$(MAKE) --no-print-directory -C .. sim

.PHONY: small big log2 mult20 long gpu jit regen
