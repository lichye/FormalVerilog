# FMCAD 2023: Security-Oriented Resource Partitioning

This directory contains Verilog proof benchmarks associated with:

> Adwait Godbole, Leiqi Ye, Yatin A. Manerkar, and Sanjit A. Seshia.
> “Modelling and Verification of Security-Oriented Resource Partitioning
> Schemes.” FMCAD 2023, pp. 268–273.

DOI: [10.34727/2023/isbn.978-3-85448-060-0_35](https://doi.org/10.34727/2023/isbn.978-3-85448-060-0_35)

Original artifact:
[`lichye/sec_resource_partitioning`](https://github.com/lichye/sec_resource_partitioning)

## Verilog benchmarks

| Benchmark | Policy | Final property | Result |
|---|---|---|---|
| [`dawg-cache-partitioning-plru`](dawg-cache-partitioning-plru/) | Partition-aware PLRU | Attacker hit observations are noninterfering | PASS |
| [`dawg-cache-partitioning-nru`](dawg-cache-partitioning-nru/) | Partition-aware NRU | Attacker hit observations are noninterfering | PASS |

The original artifact also contains a UCLID5 model of COLORIS. FormalVerilog
currently indexes Verilog designs only, so that model is not included in this
demo.
