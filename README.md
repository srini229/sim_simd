# sim_simd: exhaustive bit-parallel simulation with SIMD extensions

`sim.cc` computes the exact error metrics of an approximate circuit. It
simulates the error miter of an exact and an approximate circuit on every
input assignment. Each SIMD register holds 256 or 512 assignments, and each
gate is one instruction on that register. The program is one C++ file with
no dependencies.

It is the simulator of the tutorial *Exhaustive Bit-Parallel Simulation
Using SIMD Extensions* ([arXiv:2612.07223](https://arxiv.org/abs/2612.07223)).
[`doc/tutorial.pdf`](doc/tutorial.pdf) is a later, extended version of that
text, and release v1.0 is the program of the arXiv version. The tutorial
builds the simulator one piece at a time:

- The circuit is read as a gate-level Verilog netlist or as clauses (CNF).
  It becomes an and-inverter graph (AIG).
- The graph is covered with cuts, each of which is one instruction of the
  target: AVX2, AVX-512 or NEON.
- The instructions are written as machine code into executable memory. The
  code is called once per block of assignments.
- The error is computed on bit-slices. The five metrics are exact.
- The instructions are grouped by the inputs that they depend on. A group
  runs only in the blocks where one of those inputs changes (Section 4).

On one core of an AMD Ryzen 9 7900X, the `2^32` assignments of a pair of
16-bit multipliers take 0.9 s with AVX-512. The `2^40` assignments of a
pair of 20-bit multipliers take 17 s on its 24 threads, and 3.3 s on two
NVIDIA RTX A5000 GPUs (`SIM_GPU`, Section 4).

Contents of this page:

1. [Compile](#1-compile)
2. [Run](#2-run)
3. [Input formats](#3-input-formats)
4. [The cache, threads and GPUs](#4-the-cache-threads-and-gpus)
5. [Examples](#5-examples)
6. [A miter from two circuits](#6-a-miter-from-two-circuits)
7. [The VACSEM benchmark suite](#7-the-vacsem-benchmark-suite)
8. [EvoApproxLib](#8-evoapproxlib)
9. [Tests](#9-tests)
10. [Limits](#10-limits)

## 1. Compile

```sh
make                                   # the same as the next line
g++ -std=c++17 -O3 -march=native -pthread -o sim sim.cc
```

It needs Linux or macOS, GCC or Clang, and either an x86-64 processor with
AVX2 or AVX-512 or an AArch64 one. On AArch64 the flag is `-mcpu=native`,
which the Makefile chooses by itself. `-DNO_AVX512` keeps to AVX2 on a
machine that has both.

```sh
make check      # runs the seven small examples and checks their results
make test       # runs the unit tests (Section 9)
make big        # two miters of 2^32 assignments, with and without the cache
make long       # a large miter, and one of 2^40 assignments (minutes)
```

## 2. Run

```sh
./sim miter.cnf                 # a CNF with the gates as clauses
./sim miter.v gates.genlib      # a Verilog netlist and its cell library
```

For example, a full adder whose two outputs are read as the error:

```
$ ./sim examples/fa.v examples/gates.genlib
inputs 3 (3 enumerated), error bits 2, ANDs 11
AVX2: 7 instructions for the gates, 4 loads, stores and copies, 59 bytes of code, 256 assignments at a time
one block holds every assignment: each instruction runs once; setup 0.000 s
simulated in 0.000 s, 34% of it in the gates
wce 2  pwce 0.375  pe 0.875  mae 1.25  mse 2
counts: nonzero 7  sum_abs 10  sum_sq 16  wce_count 3
```

The lines are, in order:

1. The inputs of the circuit, how many of them the error depends on, the
   bits of the error and the AND nodes of the graph. An input that the error
   does not depend on is not enumerated. It doubles every count instead.
2. The target and the code that was generated for it.
3. What the cache does (Section 4).
4. The time of the enumeration and the share of it spent in the gates. The
   rest goes to the metrics.
5. The metrics as ratios.
6. The same as exact integers over all `2^n` assignments.

A long run prints one more line, after the first: the inputs that it put
inside a register (Section 4).

The outputs of the miter are the bits of the error `e`, least significant
first. For an exact circuit `C` and an approximate one `C'`, the error is
`e = C - C'`. It is a two's complement number, and its last bit is the
sign. The five metrics are those of the tutorial:

| Printed | Metric | Count behind it |
|---|---|---|
| `pe` | error rate (ER): the share of assignments with `e != 0` | `nonzero` |
| `mae` | mean error distance (MED): the mean of `\|e\|` | `sum_abs` |
| `mse` | mean squared error (MSE): the mean of `e^2` | `sum_sq` |
| `wce` | worst-case error (WCE): the largest `\|e\|` | |
| `pwce` | probability of the WCE (PWCE) | `wce_count` |

Each ratio is its count divided by `2^n`, where `n` is the number of
inputs. The counts are exact, however many bits they need.

### The code as an assembly file

`sim` writes machine code straight into memory. With `--asm <file>` it also
writes that code as an assembly file, so that it can be checked against the
circuit by hand. The run itself is the same.

```sh
./sim --asm fa.s examples/fa.cnf
```

The five gates of the full adder become these lines of `fa.s` (AVX2):

```
group0:
	{disp8} vmovdqa     0(%rdi), %ymm0              # c5 fd 6f 47 00              load x1 (slot 0)
	vpxor       32(%rdi), %ymm0, %ymm1              # c5 fd ef 4f 20              x4 = x1 ^ x2                    fa.cnf:8-11 x4
	vpxor       64(%rdi), %ymm1, %ymm2              # c5 f5 ef 57 40              x5 = x3 ^ x4                    fa.cnf:12-15 x5
	vpand       32(%rdi), %ymm0, %ymm0              # c5 fd db 47 20              x6 = x2 & x1                    fa.cnf:16-18 x6
	vpand       64(%rdi), %ymm1, %ymm1              # c5 f5 db 4f 40              x7 = x4 & x3                    fa.cnf:19-21 x7
	vpor        %ymm1, %ymm0, %ymm0                 # c5 fd eb c1                 x8 = x6 | x7                    fa.cnf:22-24 x8
	vmovdqa     %ymm2, 96(%rdi)                     # c5 fd 7f 57 60              store x5 in slot 3: error bit 0
	vmovdqa     %ymm0, 128(%rdi)                    # c5 fd 7f 87 80 00 00 00     store x8 in slot 4: error bit 1
	vzeroupper                                      # c5 f8 77
	ret                                             # c3
```

After each instruction come three things:

1. Its bytes, as `sim` wrote them to memory.
2. What it computes. In a CNF, `x5` is variable 5. In a netlist, a value is
   called by the name of its net. `v<i>` is a value that no signal of the
   file names. `~` is not, `&` and, `|` or, `^` xor, `s ? a : b` a choice
   and `maj` the majority of three.
3. The gates of the file that it stands for, each with its lines. Here
   `fa.cnf:8-11 x4` is the gate of variable 4, whose clauses are lines 8 to
   11. For a netlist it reads `fa.v:5 xor3 u1`: the line, the cell and the
   instance.

One instruction may stand for several gates: with AVX-512, a single
`vpternlogq` is the whole sum `a ^ b ^ c`. One gate may also take several
instructions. An inverter takes none, because its input is read inverted,
and it is named with the gate before it. Where two gates have a part in
common, that part is counted with the first of them.

The head of the file says which slot of memory holds each input and each
bit of the error, and how the operands of the instructions are ordered. The
code depends on the target and on the cache: with `SIM_CACHE=0` there is one
group that holds every instruction.

The file is also a program. The GNU assembler makes of it exactly the bytes
in the comments, so the text and the machine code are the same thing:

```sh
as -o fa.o fa.s && objdump -d fa.o
```

`make listing` checks all of this on the circuits of the unit tests
(Section 9).

## 3. Input formats

**CNF.** A DIMACS file in which every variable that is not an input is the
output of a gate, given by the clauses of that gate (the Tseitin encoding).
Two kinds of comment lines name the inputs and the error bits:

```
c input_x 1 2 3        the input variables, in order
c 5 e0                 variable 5 is bit 0 of the error
c 8 e1                 variable 8 is bit 1, here the last bit and so the sign
```

A gate may have up to six inputs, and the file may hold no clauses other
than those of the gates. `c n_inputs <n>` gives the number of inputs of the
circuits when the file lists fewer. `c n_outputs <w>` gives the width of
`e`, and the sign is then the bit named `e<w-1>`.

**Verilog with a genlib library.** One module of cell instances with named
connections. `input`, `output` and `wire` declarations may be scalars or
vectors, and `assign` may connect nets and constants. The outputs are the
bits of `e` in the order they are declared, with a vector taken from its
least significant bit. The library gives the function of each cell:

```
GATE xor3 1 O=a^b^c;
GATE maj3 1 O=a*b+a*c+b*c;
```

`!` or a trailing `'` is not, `*` or `&` is and, `+` or `|` is or, and `^`
is xor. A cell may have up to six inputs.

## 4. The cache, threads and GPUs

The blocks are visited in order, so the inputs that select a block change
like the bits of a counter. The low ones change often, and the high ones
rarely. An instruction needs to run again only when an input that it
depends on has changed. The instructions are therefore split into groups by
the inputs that they depend on. A group runs only in the blocks where one of
those inputs changed. This is the cache. On the 16-bit multiplier pair, a
block runs about a third of the instructions.

| Variable | Effect |
|---|---|
| `SIM_CACHE=0` | switches the cache off: every instruction runs on every block |
| `SIM_CACHE_SCHEDULE=1` | prints the schedule: the order of the inputs and the groups (`2`: every instruction too) |
| `SIM_CACHE_MB=<m>` | the memory that tables of kept values may take (default 1024, `0` for none) |
| `SIM_THREADS=<t>` | splits the blocks over `t` threads (default 1) |
| `SIM_PAIRS=1` | takes the sums of `|e|` and `e^2` from the counts of pairs of error bits also on a processor with GFNI, where they come from digits of seven bits, or from the pairs in the blocks where few bits of the error are set (`0`: from the digits in every block; `2`: from the pairs in every block) |
| `SIM_INSIDE=<w>` | the inputs inside a register are input `w` and those after it (`0`: the first ones of the file; a negative `w`: always chosen by a trial) |

The counts are the same with and without the cache, and for any number of
threads.

**The sums of the metrics.** On a processor with GFNI, the sums of `|e|`
and `e^2` of a block come from digits of seven bits of `|e|`. Two things
shorten this work, and neither changes a count. An error bit that is the
constant 0 in the miter is not read in a block without a negative error,
since `|e|` is `e` there. And in a block where few bits of `|e|` are set
at all, the ones of these bits and of their pairs are counted in place of
the digits, with `vpopcntq` on whole registers with AVX-512 (it needs
VPOPCNTDQ) and with `popcnt` on words with AVX2. Each block takes the
cheaper of the two by an estimate. On `mult16`, 23 of the 33 error bits are
the constant 0, and about two bits are set in a block with an error.

**The inputs inside a register.** Eight or nine of the inputs take all their
values inside one register, and the others select the block. Which ones are
inside changes no count, but it changes the time: a block without an error
is skipped, and a digit of `|e|` that is 0 on a whole block costs nothing.
Where the run is long enough to pay for it, `sim` first tries every run of
consecutive inputs of the file on a sample of 512 blocks, estimates what a
block would cost with each, and takes the cheapest. It then prints the
choice:

```
inside a register: inputs 13 to 21, the cheapest of 32 choices in a trial of 512 blocks each (the first 9 inputs: 1.21 times the cost)
```

The estimate is rough, so the first inputs of the file stay unless another
choice is cheaper by 3%. A short run has no trial: the inputs inside are
then the first ones of the file, as with `SIM_INSIDE=0`. What the trial
gains depends on the miter. These are the examples of Section 5 with
AVX-512 on a Ryzen 9 7900X, where the trial itself takes 11 ms on `mult20`:

| Run | First inputs of the file (`SIM_INSIDE=0`) | Chosen by the trial |
|---|---|---|
| `add16`, one thread | 0.52 s | 0.39 s |
| `mult16`, one thread | 0.88 s | 0.88 s |
| `log2`, one thread | 39.7 s | 38.0 s |
| `mult20`, one thread | 256 s | 222 s |
| `mult20`, 24 threads | 18.8 s | 16.8 s |

```sh
SIM_THREADS=8 ./sim examples/mult16.cnf
```

The blocks are independent of each other. Thread `k` of `t` takes the
`k`-th share of them. Each thread has its own values and its own totals, and
the totals are added at the end. A run that fits in one block uses one
thread.

### On NVIDIA GPUs

```sh
SIM_GPU=2 ./sim examples/mult20.cnf     # on up to two GPUs
```

With `SIM_GPU=<g>` the enumeration runs on up to `g` NVIDIA GPUs and not on
the processor. `sim` writes the gates and the metrics as one kernel in PTX,
the assembly language of these GPUs, and the CUDA driver compiles it. The
driver's library `libcuda.so.1` is opened when the run starts, so `sim` is
built as before and needs no CUDA toolkit.

- A gate instruction is `lop3`, any function of three words of 32 bits. The
  cover is therefore that of AVX-512, and a word holds 32 assignments.
- Each thread of a GPU counts through 16 words in a loop. The groups of the
  cache apply inside this loop, and the values stay in registers from word
  to word. There are no tables.
- The words are split evenly between the GPUs.
- The counts are those of the processor. At most 64 error bits are counted.
- `SIM_THREADS`, `SIM_CACHE`, `SIM_INSIDE` and `--asm` are for the
  processor only.

```
$ SIM_GPU=2 ./sim examples/mult20.cnf
inputs 40 (40 enumerated), error bits 41, ANDs 3011
GPU: 2 x NVIDIA RTX A5000: 1816 lop3 for the gates, 32 assignments a word, 16 words a thread; 22% of the instructions a word by the schedule
setup 0.760 s, of it compiling 0.749 s; simulated in 2.3622 s, the kernel compiled at level 0 for 2% of it, then level 4
wce 4295016712  pwce 2.229171514e-09  pe 0.09519973175  mae 4511812.543  mse 1.888883078e+16
counts: nonzero 104673212025  sum_abs 4960790353893392384  sum_sq 20768489079987855851140415488  wce_count 2451
```

**The compiler.** In CUDA 13.3 (driver 610.57), the driver's compiler has
two faults at its optimisation levels above 0: it miscompiles some `lop3`
and it can crash. NVIDIA has confirmed both and reports them fixed in CUDA
13.6. The `ptxas` of the CUDA 13.5 toolkit already compiles the first case
right, and still crashes on the second. `sim` uses the compiler of the
driver, not that of a toolkit, and the runs of this page are with the driver
of CUDA 13.3. On a large circuit the compiler also takes longer than the
run. So the kernel compiled at level 0 starts the run at once, and a second
process compiles it at level 4 meanwhile. When that kernel is ready, both
run a sample of `2^21` assignments. If their counts agree, the kernel of
level 4 runs what is left; if not, `sim` says so and stays with level 0. The
third line of the output says which kernel ran. With CUDA 13.3 the
comparison is needed: on the unit test `sign_only` and on three adders of
EvoApproxLib (Section 8), the kernel of level 4 gives 0 for the sums of
`|e|` and `e^2`. It is the first fault: the `ptxas` of CUDA 13.5 compiles
these four kernels right.

| Variable | Effect |
|---|---|
| `SIM_GPU=<g>` | runs on up to `g` GPUs |
| `SIM_GPU_OPT=<l>` | the level of the second compilation (default 4; `0`: level 0 only) |
| `SIM_GPU_WAIT=1` | waits for the second compilation before the run starts |
| `SIM_GPU_CHECK=0` | leaves out the comparison of the two kernels |
| `SIM_GPU_LOOP=<q>` | `2^q` words a thread (default 4) |
| `SIM_GPU_PTX=<file>` | also writes the kernel to a file |

**Times.** These are the examples of Section 5 on NVIDIA RTX A5000 GPUs
and on one NVIDIA GeForce RTX 4080, as whole runs and, in brackets, the
enumeration alone. The driver's cache of compiled kernels was off
(`CUDA_CACHE_DISABLE=1`).

| Run | One A5000 | Two A5000 | One RTX 4080 | 24 threads of a Ryzen 9 7900X, AVX-512 |
|---|---|---|---|---|
| `add16` | 0.7 s (0.04 s) | 0.7 s (0.007 s) | 0.3 to 1.0 s (0.03 s) | 0.04 s |
| `mult16` | 0.9 s (0.11 s) | 0.9 s (0.012 s) | 0.4 to 1.0 s (0.07 s) | 0.08 s |
| `log2` | 18 s (7.6 s) | 14 s (3.8 s) | 12 s (5.5 s) | 4.1 s |
| `mult20` | 5.6 s (4.7 s) | 3.3 s (2.4 s) | 3.1 to 3.8 s (2.6 s) | 17 s |

The A5000 are in a machine with a Xeon Silver 4514Y, which compiles the
kernels. On `add16` and `mult16` nearly all of the run is this compiling,
0.6 s or more. On `mult20` two GPUs are five times as fast as the 24
threads. On `log2` they lose: its kernel has 36 000 `lop3` and takes 9.6 s
to compile at level 0 and 28 s at level 4, so the whole run is at level 0.
With `SIM_GPU_WAIT=1` the enumeration of `log2` takes 2.0 s, but the run
31 s.

The RTX 4080 is in a machine with a Core i7-12700 and a later driver
(620.70 against 610.57). Its enumeration of `mult20` takes 2.6 s, against
4.7 s on one A5000, so one RTX 4080 is nearly as fast as the two A5000
together. The compiling was less steady there: for `mult16` it took 0.3 s
in one session and 0.6 to 0.9 s in others, and the table gives the whole
runs as a range for that reason. The machine also serves as a desktop.

## 5. Examples

`examples/` holds small circuits in both formats, with results that can be
worked out by hand, and four miters of full size. All Verilog examples use
the cells of `examples/gates.genlib`.

| Example | Formats | What it is | Assignments |
|---|---|---|---|
| `orand` | CNF, Verilog | `f = (a \| b) & (c \| d)` | 16 |
| `fa` | CNF, Verilog | a full adder | 8 |
| `add3` | CNF, Verilog | a 3-bit adder against an approximation of it | 64 |
| `add16` | Verilog | the same for 16 bits | `2^32` |
| `mult16` | CNF | two 16-bit multipliers | `2^32` |
| `log2` | CNF | two logarithm circuits, 61 000 nodes | `2^32` |
| `mult20` | CNF | two 20-bit multipliers | `2^40` |

`make check` runs the first three in both formats and the full adder once
more as `fa5.v`, seven runs, and stops with `UNEXPECTED` if a run does not
print the counts worked out below. `make big`
runs `add16` and `mult16`, each with and without the cache, and the
multiplier once more on four threads. `make long` runs `log2` and `mult20`,
or `make log2` and `make mult20` run one of them. Every run is checked
against its counts. `jit_min.c` is not an input of `sim` but a C program of
its own, at the end of this section.

| Run | One thread, AVX2 | One thread, AVX-512 | 24 threads, AVX-512 | Two GPUs |
|---|---|---|---|---|
| `add16` | 0.7 s | 0.4 s | 0.04 s | 0.7 s |
| `mult16` | 1.1 s | 0.9 s | 0.08 s | 0.9 s |
| `log2` | 61 s | 38 s | 4.1 s | 14 s |
| `mult20` | 4.2 minutes | 3.7 minutes | 17 s | 3.3 s |

The times on the processor are from an AMD Ryzen 9 7900X, which has 12
cores and 24 threads. The AVX2 times and the outputs shown below are from a
build with `-DNO_AVX512` (Section 1). `SIM_THREADS=<t>` in front of `make`
shortens the runs, as in `SIM_THREADS=8 make long`.

The times on GPUs are whole runs with `SIM_GPU=2` on two NVIDIA RTX A5000
(Section 4). Most of such a run is the compiling of the kernel: the
enumeration alone takes 0.007 s, 0.012 s, 3.8 s and 2.4 s. Against the 24
threads, the GPUs gain only on `mult20`.

### orand: f = (a | b) & (c | d)

```sh
./sim examples/orand.cnf
./sim examples/orand.v examples/gates.genlib
```

`orand.cnf` gives the three gates as nine clauses, and `orand.v` gives them
as three cells.

By hand: `a | b` is 0 only for `a = b = 0`, so it is 1 on 3 of the 4
patterns of `a` and `b`. The same holds for `c | d`. So `f` is 1 on
3 x 3 = 9 of the 16 patterns.

In the simulator, each input is one word, and bit `r` of the word is the
value of the input in pattern `r`:

```
a       = aaaa
b       = cccc
c       = f0f0
d       = ff00
a | b   = eeee
c | d   = fff0
f       = eee0      nine ones
```

Two `or` instructions and one `and` evaluate all 16 patterns at once. The
circuit has one output, so that bit is the sign of `e`. Then `|e|` is 1
where `f` is 1:

```
counts: nonzero 9  sum_abs 9  sum_sq 9  wce_count 9
```

### fa: a full adder

```sh
./sim examples/fa.cnf
./sim examples/fa.v examples/gates.genlib
./sim examples/fa5.v examples/gates.genlib
```

`fa.cnf` has five two-input gates. `fa.v` has an `xor3` and a `maj3` cell.
`fa5.v` has the five gates of `fa.cnf` as cells, and is the full adder that
the tutorial works through. The outputs are the sum `s` (bit 0) and the
carry `co` (bit 1, the sign), so `e = s - 2 co`:

| `a + b + c` | Patterns | `s` | `co` | `e` |
|---|---|---|---|---|
| 0 | 1 | 0 | 0 | 0 |
| 1 | 3 | 1 | 0 | 1 |
| 2 | 3 | 0 | 1 | -2 |
| 3 | 1 | 1 | 1 | -1 |

- `nonzero` = 3 + 3 + 1 = 7
- `sum_abs` = 3 x 1 + 3 x 2 + 1 x 1 = 10
- `sum_sq` = 3 x 1 + 3 x 4 + 1 x 1 = 16
- the worst case is 2, on 3 patterns

```
wce 2  pwce 0.375  pe 0.875  mae 1.25  mse 2
counts: nonzero 7  sum_abs 10  sum_sq 16  wce_count 3
```

`fa.cnf` and `fa.v` give different graphs (9 and 11 AND nodes) and the same
counts. `fa5.v` gives the graph of `fa.cnf`, and the same 46 bytes of code.

### add3: a 3-bit adder and its lower-part OR adder

```sh
./sim examples/add3.cnf
./sim examples/add3.v examples/gates.genlib
```

The approximate adder replaces the two low bits of the sum by
`a[i] | b[i]`, and takes `a[1] & b[1]` as the carry into bit 2. Since
`x + y = (x | y) + (x & y)`, the error is

```
e = (a[0] & b[0]) - 2 (a[1] & b[1])
```

Each AND is 1 on one of the four patterns of its two inputs. Over the 16
patterns of the four low inputs:

| `a[0] & b[0]` | `a[1] & b[1]` | Patterns | `e` |
|---|---|---|---|
| 0 | 0 | 9 | 0 |
| 1 | 0 | 3 | 1 |
| 0 | 1 | 3 | -2 |
| 1 | 1 | 1 | -1 |

The inputs `a[2]` and `b[2]` do not change `e`, so every count is
multiplied by 4: 28 errors, a sum of `|e|` of 40, a sum of `e^2` of 64,
and the worst case 2 on 12 assignments.

```
counts: nonzero 28  sum_abs 40  sum_sq 64  wce_count 12
```

- `add3.v` is the plain netlist: both adders and a subtractor, 24 cells.
  All six inputs are enumerated.
- `add3.cnf` is the same miter after logic synthesis, written by `miter.py`
  (Section 6). Synthesis removed `a[2]` and `b[2]` from the error, so `sim`
  enumerates four inputs and multiplies the counts by 4. It prints
  `inputs 6 (4 enumerated)`.

### add16: a 16-bit adder, 2^32 assignments

```sh
./sim examples/add16.v examples/gates.genlib
SIM_CACHE_SCHEDULE=1 ./sim examples/add16.v examples/gates.genlib    # with the schedule
SIM_CACHE=0 ./sim examples/add16.v examples/gates.genlib         # without the cache
```

`add16.v` is the construction of `add3` for 16 bits, with eight approximate
bits. The error is

```
e = (a[0] & b[0]) + 2 (a[1] & b[1]) + ... + 64 (a[6] & b[6])
    - 128 (a[7] & b[7])
```

so the result can still be checked by hand:

- `e = 0` needs all eight ANDs at 0, a share of `(3/4)^8`. The error rate
  is `1 - (3/4)^8 = 0.89989`.
- The worst case is 128: the last AND at 1 and the other seven at 0. Its
  share is `(1/4) (3/4)^7 = 0.03337`.

```
wce 128  pwce 0.03337097168  pe 0.899887085  mae 47.875  mse 4096
counts: nonzero 3864985600  sum_abs 205621559296  sum_sq 17592186044416  wce_count 143327232
```

The netlist is not synthesised, so all 32 inputs are enumerated. This miter
is small, and most of the time goes to the metrics. The cache therefore
gains little here: with AVX2 the run takes 0.66 s with the cache and
0.69 s without it, and with AVX-512 0.39 s and 0.45 s. The inputs inside a
register (Section 4) matter more. With the first inputs of the file there,
as `SIM_INSIDE=0` has it, the run takes 0.99 s and 0.52 s.

`examples/loa.py <n> <k>` writes such a miter for an `n`-bit adder with `k`
approximate bits. `add3.v` is `loa.py 3 2`, and `add16.v` is `loa.py 16 8`.

### mult16: two 16-bit multipliers, 2^32 assignments

```sh
./sim examples/mult16.cnf
SIM_CACHE=0 ./sim examples/mult16.cnf     # without the cache
```

`mult16.cnf` is the miter of an exact 16-bit multiplier and an approximate
one. It is the pair that the tutorial uses for its run of full size. The
miter has 32 inputs, 33 error bits and 1935 AND nodes:

```
$ ./sim examples/mult16.cnf
inputs 32 (32 enumerated), error bits 33, ANDs 1935
inside a register: inputs 24 to 31, the cheapest of 25 choices in a trial of 512 blocks each (the first 8 inputs: 1.18 times the cost)
AVX2: 1498 instructions for the gates, 746 loads, stores and copies, 16722 bytes of code, 256 assignments at a time
22 groups, 0 of them with tables (0.0 MB); 31% of the instructions a block by the schedule; setup 0.006 s
simulated in 1.115 s, 51% of it in the gates
wce 269521160  pwce 2.328306437e-10  pe 0.09940650617  mae 1580904.923  mse 4.222559745e+14
counts: nonzero 426947693  sum_abs 6789934943830016  sum_sq 1813575601069384043331584  wce_count 1
```

One input in `2^32` reaches the worst case. Here the gates take more than
two thirds of the run without the cache, and the cache saves two fifths of
the time: 1.1 s against 1.9 s. With AVX-512 it saves half: 0.9 s against
1.8 s.

The two circuits are from the benchmarks of
[VACSEM](https://github.com/changmg/VACSEM) (MIT licence, copyright 2022
Chang Meng): folder `Circuit2Cnf/input/mult16-new`, the exact circuit and
approximate circuit 24. Section 7 builds this miter again.

### log2: a large miter, 2^32 assignments

```sh
./sim examples/log2.cnf
SIM_THREADS=8 ./sim examples/log2.cnf
```

`log2.cnf` is the miter of an exact and an approximate logarithm circuit of
32 inputs. It has 61 056 AND nodes, thirty times as many as `mult16.cnf`:

```
$ ./sim examples/log2.cnf
inputs 32 (32 enumerated), error bits 33, ANDs 61056
inside a register: inputs 15 to 22, the cheapest of 25 choices in a trial of 512 blocks each (the first 8 inputs: 1.04 times the cost)
AVX2: 54687 instructions for the gates, 23879 loads, stores and copies, 520179 bytes of code, 256 assignments at a time
23 groups, 0 of them with tables (0.0 MB); 65% of the instructions a block by the schedule; setup 0.198 s
simulated in 61.065 s, 99% of it in the gates
wce 945708606  pwce 2.328306437e-10  pe 0.007812661817  mae 3559195.07  mse 2.322278051e+15
counts: nonzero 33555127  sum_abs 15286626425575103  sum_sq 9974108282759363064244933  wce_count 1
```

Here the gates are nearly all of the run. The generated code is 520 kB,
which no longer fits the first-level cache of the processor, and the values
no longer fit the registers. The cache of Section 4 helps less than on the
multipliers: a block still runs two thirds of the instructions, because
every input outside the register reaches more than half of them.

The two circuits are from the benchmarks of VACSEM again: folder
`Circuit2Cnf/input/log2`, the exact circuit and approximate circuit 9.
Within its limits of 300 s per count and 600 s per metric, VACSEM finishes
neither the error rate nor the mean error distance of this pair.

### mult20: two 20-bit multipliers, 2^40 assignments

```sh
./sim examples/mult20.cnf                   # about 4 minutes
SIM_THREADS=8 ./sim examples/mult20.cnf
```

`mult20.cnf` has 40 inputs (`sim` enumerates up to 48). Its `2^40`
assignments are 256 times those of `mult16`:

```
$ ./sim examples/mult20.cnf
inputs 40 (40 enumerated), error bits 41, ANDs 3011
inside a register: inputs 12 to 19, the cheapest of 33 choices in a trial of 512 blocks each (the first 8 inputs: 1.31 times the cost)
AVX2: 2316 instructions for the gates, 1031 loads, stores and copies, 24515 bytes of code, 256 assignments at a time
28 groups, 0 of them with tables (0.0 MB); 20% of the instructions a block by the schedule; setup 0.013 s
simulated in 252.851 s, 50% of it in the gates
wce 4295016712  pwce 2.229171514e-09  pe 0.09519973175  mae 4511812.543  mse 1.888883078e+16
counts: nonzero 104673212025  sum_abs 4960790353893392384  sum_sq 20768489079987855851140415488  wce_count 2451
```

Of the `1 099 511 627 776` assignments, 2451 reach the worst case.

The two circuits are from VACSEM's folder `Circuit2Cnf/input/mult20`: the
exact circuit and approximate circuit 27, the one with the largest error
rate.

### jit_min: three gates, compiled while the program runs

```sh
make jit        # builds it, runs it and checks the word of f
gcc -O2 -o jit_min examples/jit_min.c && ./jit_min     # the same by hand
```

`jit_min.c` is a C program of about 65 lines, and it does not use `sim`. It
shows in the smallest form how `sim` comes to its code. It writes the bytes
of machine instructions into memory, makes that memory executable and calls
it. The tutorial explains it. It needs Linux and an x86-64 processor with
AVX2.

The circuit is that of `orand`, `f = (a | b) & (c | d)`. The program holds
the three gates as data. The inputs are in slots 0 to 3 of the memory. The
result of gate `g` stays in register `ymm<g>`, and only `f` is stored, to
slot 4. An input that is the first operand of a gate is loaded. One that is
the second operand is read from its slot by the gate's own instruction.
That gives six instructions and, with the four bytes that end the function,
36 bytes:

```
$ ./jit_min
36 bytes of code:
c5 fd 6f 47 00
c5 fd eb 47 20
c5 fd 6f 4f 40
c5 f5 eb 4f 60
c5 fd db d1
c5 fd 7f 97 80 00 00 00
c5 f8 77 c3
slot 0 word 0: aaaaaaaaaaaaaaaa
slot 1 word 0: cccccccccccccccc
slot 2 word 0: f0f0f0f0f0f0f0f0
slot 3 word 0: ff00ff00ff00ff00
slot 4 word 0: eee0eee0eee0eee0
```

Slots 0 to 3 are the inputs and slot 4 is `f`. They are the words of `orand`
above, four times in each 64-bit word. The third byte of an instruction is
its opcode: `6f` loads, `eb` is OR, `db` is AND and `7f` stores. The lines
are a load of `a`, `a | b` with `b` from its slot, a load of `c`, `c | d`,
the AND of the two registers, and the store of `f`.

`sim` generates the same six instructions for `orand.v`, also in 36 bytes.
Only the AND and the store differ. `sim` puts `f` in `ymm0`, which is free
once the AND has read `a | b`, where this program takes a third register.

## 6. A miter from two circuits

`sim` reads an error miter. `miter.py` builds one from an exact and an
approximate circuit in BLIF format with the same input and output names:

```sh
python3 miter.py exact.blif approx.blif miter.cnf
./sim miter.cnf
```

The name of the output file chooses its format. `miter.v` gives a
gate-level Verilog netlist instead, which `sim` reads with
`examples/gates.genlib`. The format does not matter to `sim`, which turns
every input into an AIG.

It needs Python 3 and ABC, as the `yosys-abc` that comes with
[yosys](https://github.com/YosysHQ/yosys). `ABC=<command>` names another
ABC binary.

- The outputs are read as unsigned numbers, and `e = exact - approx` has
  one bit more than the circuits have outputs.
- `-s` reads the outputs as two's complement numbers.
- `-m` takes the difference modulo `2^W` for `W` outputs.
- ABC merges the logic that the two circuits share and then rewrites the
  miter, so that fewer gates are left to simulate. `-f` stops after the
  merging, and `-n` does no synthesis at all.

## 7. The VACSEM benchmark suite

[VACSEM](https://github.com/changmg/VACSEM) comes with 675 pairs of an
exact and an approximate circuit. In 274 of them, the miter keeps at most
32 inputs. `suites/vacsem.py` builds the miter of each pair and runs `sim`
on it.

```sh
make                                          # builds sim
git clone https://github.com/changmg/VACSEM
python3 suites/vacsem.py VACSEM               # the 274 pairs
python3 suites/vacsem.py VACSEM mult8 add16   # or chosen benchmarks
```

- Without benchmark names, it runs the 18 folders that have such pairs:
  `ctrl`, `dec`, `cavlc`, `int2float`, `mac`, `absdiff`, `add8`, `binsqrd`,
  `mult8`, `i2c`, `mult10`, `mult12`, `sin`, `mult15`, `add16`, `buttfly`,
  `log2` and `mult16-new`.
- It prints one line per pair and writes one row per pair to `vacsem.csv`:
  the inputs, the AND nodes, the two times, the five metrics and the four
  counts. A pair that is already in the file is not run again.
- A pair whose miter keeps more than 32 inputs is listed as skipped. The
  18 folders hold 284 pairs, and ten pairs of `i2c` are skipped.
  `MAX_INPUTS=<n>` changes the limit; `sim` itself stops at 48.
- The settings of Section 4 apply, for example
  `SIM_THREADS=8 python3 suites/vacsem.py VACSEM`.
- The miters are kept in `work/vacsem/<benchmark>/`.

The same for one pair by hand, here the pair of `examples/mult16.cnf`:

```sh
B=VACSEM/Circuit2Cnf/input/mult16-new
python3 miter.py $B/mult16-new.blif \
    $B/24_mult16_err_0.0991974_size_1942_depth_39.blif mult16.cnf
./sim mult16.cnf
```

On one core of an AMD Ryzen 9 7900X, the 274 miters take about four minutes
to build. The enumeration then takes 603 s with AVX2 and 389 s with AVX-512
on one thread. Most of it, 540 s and 340 s, goes to the ten pairs of `log2`,
whose miters have up to 61 000 AND nodes.

**On GPUs.** `SIM_GPU=2` in front runs the pairs on two GPUs (Section 4).
On two RTX A5000, 244 of the 274 pairs give the counts of the processor.
The other 30, the 25 of `dec` and five of `i2c`, have an error of more than
64 bits, and their rows say that they failed. The 244 runs take 309 s, but
only 34 s of that is the enumeration: each run first compiles its kernel,
which takes 0.6 s for a small miter and 8 s for one of `log2`. So only the
ten pairs of `log2` gain, at 122 s in place of 340 s. The other 234 pairs
take 187 s, against 50 s on one core with AVX-512. On one RTX 4080 the 244
runs take 284 s, and 53 s of that is the enumeration; on one A5000 they
take 332 s and 73 s.

**VACSEM itself.** To compare with VACSEM's own results, build and run it
as its README describes. It computes the error rate and the mean error
distance by model counting. Its count for the error rate is the `nonzero`
of `sim`, and its sum for the mean error distance is `sum_abs`. With GCC 13
or later, VACSEM compiles only with `CXXFLAGS="-include cstdint"` given to
`cmake`.

On the same Ryzen 9 7900X, one pair at a time on one thread and within
limits of 300 s per count and 600 s per metric, VACSEM finishes the error
rate on 264 of the 274 pairs and the mean error distance on 243. Its counts
equal those of `sim` on every one of them. It finishes both metrics on 241
pairs. The table gives its time for these and ours, which is the time to
build the miter and to run `sim` with AVX-512 for all five metrics.

| Benchmark | Pairs | VACSEM | Miter and `sim` | Ratio |
|---|---:|---:|---:|---:|
| `mult16-new` | 11 | 4699.8 s | 12.3 s | 383× |
| `mult15` | 22 | 760.4 s | 11.6 s | 65.3× |
| `buttfly` | 34 | 63.0 s | 29.7 s | 2.1× |
| the other 13 | 174 | 144.5 s | 27.3 s | 5.3× |
| All | 241 | 5667.6 s | 81.0 s | 70.0× |

`sim` is faster on 214 of the 241 pairs. VACSEM is faster on 18 of the 34
pairs of `buttfly`, and on nine others by at most 0.23 s. The 33 pairs on
which it does not finish both metrics are the ten of `sin`, the ten of
`log2` and 13 of `mult16-new`.

## 8. EvoApproxLib

[EvoApproxLib](https://github.com/ehw-fit/evoapproxlib) is a library of
approximate adders and multipliers in Verilog. Its 2022 release has 552
distinct circuits of 10 to 32 inputs. `suites/evoapprox.py` writes the
exact adder or multiplier for each one, builds the miter and runs `sim`.

```sh
make                                              # builds sim
git clone -b v2022 https://github.com/ehw-fit/evoapproxlib
python3 suites/evoapprox.py evoapproxlib          # all 552 circuits
python3 suites/evoapprox.py evoapproxlib mul8u    # or the names that contain mul8u
```

It needs `yosys` in addition, to turn the Verilog into BLIF.

- It prints one line per circuit and writes one row per circuit to
  `evoapprox.csv`. A circuit that is already in the file is not run again.
- The folders named `signed` hold circuits with two's complement outputs,
  and their miters are built with `miter.py -s`.
- In `adders/8_signed` the sum wraps. Its error is taken modulo `2^8`
  (`miter.py -m`), as the library scores these adders.
- The miters are kept in `work/evoapprox/<name>/`.

The same for one circuit by hand, here an unsigned 8-bit multiplier:

```sh
V=evoapproxlib/multiplers/8x8_unsigned/pareto_pwr_mae/mul8u_17MJ.v
cat > exact.v <<'EOF'
module exact(A, B, O);
  input [7:0] A, B;
  output [15:0] O;
  assign O = A * B;
endmodule
EOF
yosys -q -p "read_verilog exact.v; synth -flatten -top exact; aigmap; write_blif exact.blif"
yosys -q -p "read_verilog $V; synth -flatten -top mul8u_17MJ; aigmap; write_blif approx.blif"
python3 miter.py exact.blif approx.blif miter.cnf
./sim miter.cnf
```

It ends with

```
counts: nonzero 65021  sum_abs 280255426  sum_sq 1921544765440  wce_count 1
```

and the C model that the library ships for this circuit gives the same
four counts when it is run on all `2^16` inputs.

On one core of the same machine, the 552 miters take about three minutes to
build, and the enumeration takes 83 s with AVX2 and 75 s with AVX-512 on
one thread. Nearly all of it goes to the 89 circuits of 32 inputs.

On two RTX A5000 (`SIM_GPU=2`), all 552 circuits give the same counts, but
the runs take 410 s. The enumeration is 4 s of that, and the rest is the
0.6 s that each run needs to compile its kernel. For miters of this size a
GPU is a loss. One RTX 4080 takes 389 s, with 5 s for the enumeration.

## 9. Tests

```sh
make check      # the seven small examples of Section 5
make test       # 58 circuits under twelve settings, and 37 bad inputs
make test-all   # the same, and once more on three other builds of sim.cc
make listing    # the assembly file of --asm, on the same circuits (needs python3)
make fuzz       # 300 random circuits against a reference (needs python3)
make test-gpu   # the 58 circuits on NVIDIA GPUs under six settings (needs a GPU)
```

`tests/` holds the unit tests. `make test` needs only `sim` and a shell, and
takes a few seconds. It ends with one line, or with a `FAIL` for each run
that went wrong:

```
696 runs of 58 cases and 37 bad inputs, all as expected (AVX2)
```

**Where the expected results come from.** Not from `sim`. `tests/gen.py`
holds each circuit as a list of gates and evaluates it on all `2^n`
assignments with Python integers of `2^n` bits. It counts the metrics from
their definition. Up to 12 inputs it counts them a second time, one
assignment at a time, and stops if the two counts differ. Then it writes the
circuit as a CNF or as Verilog with a genlib library, in the many spellings
that `sim` reads. The files are in `tests/cases/` and the results in
`tests/expected`. `make -C tests regen` writes the same files again.

**The cases.** There are 35 in CNF and 23 in Verilog.

| Cases | What they test |
|---|---|
| `small01` to `small11` | 1 to 11 inputs in both formats: fewer assignments than a register holds, exactly as many, and several blocks |
| `every2`, `every3` | every function of two inputs and of three, so every kind of instruction; an error of 256 bits |
| `wide_gates` | CNF gates of four to six inputs, some of which ignore an input |
| `every_cell`, `random_cells` | each cell of a library of 31; cells with random functions |
| `adder8`, `adder10`, `mult6`, `mult7`, `mult8` | adders and multipliers against approximations, with errors of both signs |
| `error70`, `error130` | errors wider than 64 bits and than 128 bits |
| `cones`, `cones_no_inside`, `cones_shared` | the tables of the cache, also two tables that overlap |
| `levels`, `chain` | many levels of the cache; a chain of 500 gates |
| `spill` | more live values than there are registers |
| `free_listed`, `free_counted`, `free_inputs` | inputs that the error does not depend on, up to 70 of them |
| `input_bits`, `inputs_only` | error bits that are an input, an inverted input, or one node twice |
| `constant`, `always_zero` | an error that is a constant; one that is 0 on every assignment |
| `sign_only`, `most_negative` | an error of one bit; the value `-2^(K-1)` |
| `zero_slices`, `zero_slices_wide` | error bits that are the constant 0, with blocks of negative errors and blocks without; the largest `|e|` has bits where `e` has the constant 0 |
| `sign_gap`, `unsigned`, `holes` | `c n_outputs`, with and without a sign, and bits without a variable |
| `syntax` | every form of Verilog and of genlib that `sim` reads, written by hand |

**The settings.** `tests/run.sh` runs each case twelve times: as it is, with
`SIM_CACHE=0`, with `SIM_CACHE_MB=0` and `0.01`, on 2 and on 64 threads, on
3 threads without the cache, with `SIM_CACHE_SCHEDULE=2`, with the trial of
the inputs inside a register (`SIM_INSIDE=-1`), with those inputs from
input 3 on 2 threads, with the sums from the digits in every block
(`SIM_PAIRS=0`), and with the sums from the pairs in every block on 2
threads (`SIM_PAIRS=2`). Every run must print the expected worst-case error
and the four expected counts. Five more lines check that a table was used,
that three threads ran, that free inputs were left out, that the trial ran,
and that `SIM_INSIDE=3` took the inputs from input 3.

**Bad inputs.** `tests/bad/` holds files that `sim` must refuse: a CNF
that does not name its inputs, a gate of seven inputs, a Verilog file that
ends too early, a combinational loop, a genlib expression that cannot be
read, and so on.
`tests/bad/expected` lists the 37 runs. Each must end with exit status 1
and its message, never with a crash.

**Other builds.** `make test-all` builds `sim.cc` three more times into
`tests/build/` and runs everything on each:

| Build | Flags | What it adds |
|---|---|---|
| `sim-plain` | `-DNO_AVX512 -DNO_SHA3` | AVX2 on a machine with AVX-512; NEON without `eor3` and `bcax` |
| `sim-tables` | `-DSCHEDULE_COSTS=0,0,0,0,-1e30` | a schedule that takes every table it can |
| `sim-checked` | `-fsanitize=address,undefined` | stops at a read out of bounds or at undefined behaviour |

It then runs everything once more on `sim` itself with `SIM_PAIRS=1`. On an
x86-64 processor with GFNI, the sums of `|e|` and `e^2` come from digits of
seven bits or from pairs counted beside them, and this run checks the
counts of pairs that every other processor uses.

**The assembly file.** `make listing` runs `sim --asm` on every case, as it
is, with `SIM_CACHE=0` and with `SIM_CACHE_MB=0.01`. `tests/listing.py`
trusts no comment of the file. It carries out each instruction, read as
text, on truth tables over all the inputs, and checks five things:

1. Each instruction leaves what its comment says it computes.
2. The error bits that the code stores give the counts of `tests/expected`.
3. For a CNF, every clause holds on the values that the file names.
4. Each gate is at the lines of the input file that the comment gives.
5. The GNU assembler makes of the file the bytes in its comments. Without
   that assembler, as on macOS, this one check is left out.

It ends with one line:

```
165 listings: 72645 instructions each leave what their comment says, the error bits give the expected counts, 87186 clauses hold, the gates are at their lines, their bytes are those the GNU assembler makes; 0 left out for their size (AVX2)
```

`make -C tests listing SIM=build/sim-tables` checks another build.

**Random circuits.** `make fuzz` makes 300 random circuits in both formats,
runs `sim` on each under a random setting, and compares with the reference
of `gen.py`. `make fuzz N=2000 SEED=7` sets how many and which. A circuit
that fails is kept in `tests/failed/`.

**Coverage.** Measured with `gcov`, `make test` and `make listing` together
run every line of `sim.cc` on an AVX2 machine except the code for AVX-512
and for NEON, and the formulas of three values that only those targets
print in the assembly file. On an AVX-512 machine they run the code for
AVX-512, so the two machines together leave out only the code for NEON. The
same tests run that code on an AArch64 machine.

**GPUs.** `make test-gpu` needs an NVIDIA GPU and its driver, and fails
where there is none. GitHub has no GPU, so no job runs it. It runs
`tests/gpu.sh` and then two examples. `gpu.sh` runs the 58 cases under six
settings of `SIM_GPU`, `SIM_GPU_WAIT`, `SIM_GPU_OPT` and `SIM_GPU_LOOP`,
which is 348 runs, each compiling its own kernel (`CUDA_CACHE_DISABLE=1`).
The 54 cases with at most 64 error bits must give the expected counts, and
the other four must be refused. It then checks that the settings reached
what they are for, that `SIM_GPU_PTX` writes the kernel, and that `--asm`
is refused. On two RTX A5000 it takes three minutes and ends with

```
348 runs of 58 cases, 4 of them refused for more than 64 error bits, all as expected (2 x NVIDIA RTX A5000)
ptxas: in 4 runs sim left the kernel of the level asked for, and ran that of level 0:
      SIM_GPU=2 sim cases/sign_only.cnf: the kernel compiled at level 4 disagrees with level 0 on a sample: ptxas miscompiled it
      ...
```

The last lines are not failures. In those runs `sim` found the kernel of
the compiler wrong, ran the kernel of level 0, and gave the right counts
(Section 4). They list what the compiler of this driver gets wrong. The two
examples are `mult16` on one GPU and `mult20` on two, where the kernel of
level 4 takes over during the run. On one RTX 4080 with driver 620.70 the
330 runs take a minute and a half, and none of them leaves its kernel.
Beyond these, the 796 miters of Sections 7 and 8 with at most 64 error bits
were run by hand: they give the counts of the processor on one GPU and on
two.

**On GitHub.** `.github/workflows/check.yml` runs on each push to `main`
and on each pull request, unless only `.md` files changed. It has four
jobs:

| Job | Runs |
|---|---|
| Linux x86-64, GCC | `make check`, `make jit`, `make test-all`, `make listing`, `make fuzz`, `make big`, `make log2` |
| Linux x86-64, Clang | `make check`, `make jit`, `make test-all`, `make listing`, `make fuzz` |
| Linux AArch64, GCC | `make check`, `make test-all`, `make listing`, `make fuzz`, `make big`, `make log2` |
| macOS on Apple silicon, Clang | `make check`, `make test`, `make listing`, `make fuzz` |

An x86-64 runner has AVX2 or AVX-512, whichever machine the job gets. The
`sim-plain` build covers AVX2 in both cases; AVX-512 is covered only when
the machine has it.

## 10. Limits

- At most 48 inputs are enumerated. A run of 32 inputs takes seconds, and
  each further input doubles it. Up to 40 inputs remain practical, at
  minutes on one core.
- All five metrics are computed on every run.
- On a GPU the error has at most 64 bits. Each run first compiles its
  kernel, which takes 0.6 s or more, so a GPU gains only on a run that is
  longer than that on the processor.
- The miters are built on one thread, whatever `SIM_THREADS` is.
- macOS on x86-64 has not been run. Linux on x86-64, Linux on AArch64 and
  macOS on Apple silicon are run on GitHub (section 9).

## Citing

To cite the tutorial or the program:

```bibtex
@misc{ramprasath2026simd,
  author        = {S. Ramprasath},
  title         = {Exhaustive Bit-Parallel Simulation Using {SIMD} Extensions},
  year          = {2026},
  eprint        = {2612.07223},
  archivePrefix = {arXiv},
  primaryClass  = {cs.LO}
}
```

## Licence

The files of this repository are distributed under the Boost Software
License, Version 1.0; see [`LICENSE`](LICENSE). The three large examples
`mult16.cnf`, `log2.cnf` and `mult20.cnf` are miters built from circuits of
the benchmarks of VACSEM, which are under the MIT licence; see
[`examples/VACSEM-LICENSE.txt`](examples/VACSEM-LICENSE.txt).
