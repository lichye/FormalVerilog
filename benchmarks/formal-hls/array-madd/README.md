# Array Multiply-Add

This case verifies Vitis HLS-generated RTL with named formal signals. The task
directory contains the final correctness assertion without inductive
strengthening. `proof/trust` states the BRAM and HLS control contracts that are
outside the current proof boundary. `proof/lemma0/property.sv` proves exactly
the three Frama-C loop invariants under those contracts. The final proof uses
the processed-prefix invariant and the trusted completion contract.

Run make proof to reproduce every proof layer.
