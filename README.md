# FormalVerilog

FormalVerilog is a collection of Verilog designs with reproducible formal
verification artifacts. Each benchmark states exactly what is proved, which
assumptions are used, how proof tasks depend on one another, and how to rerun
the result.

## Benchmark contract

Every benchmark provides:

- machine-readable provenance and status in `benchmark.yaml`;
- an unmodified design under `rtl/`;
- an unstrengthened verification property under `task/`;
- a completed hand-written solution under `proof/`;
- semantically named property signals;
- a one-command reproduction through `make proof`;
- machine-readable proof status without generated solver output.

Proof-specific invariants are never added to the task property. A completed
proof places each lemma in a separately checkable `lemmaN` directory, and the
final property layer assumes only previously proved lemmas.

## Included collections

| Collection | Benchmarks | Proof style | Status |
|---|---:|---|---|
| `2023FMCAD` | 2 | Cache noninterference with k-induction | PASS |
| `formal-hls` | 6 | HLS contracts and loop invariants with k-induction | PASS |

The formal-hls collection contains array multiply-add, reverse symbols,
creation of multiples of two, iterative binary search, bubble sort, and
exchange sort. The two sorting examples compose independently proved child
loop-module contracts into parent-module proofs.

## Run

The proofs require SymbiYosys, Yosys, and the solvers named by each SBY file on
`PATH`.

```sh
make proof
```

Run an unstrengthened task property from its case directory:

```sh
make -C benchmarks/formal-hls/array-madd task
```

The task property may be `UNKNOWN` when direct k-induction cannot close. The
completed `proof/` preserves the task assumptions and final property while
adding only explicit strengthening assertions or previously proved lemmas.

## Licensing status

No repository-wide license has been selected yet. Imported designs retain
their original provenance and licensing status as recorded per benchmark.
This must be resolved before describing the collection as open source.
