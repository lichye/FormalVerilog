# Bubble Sort

This case verifies Vitis HLS-generated RTL with a layered k-induction proof.
Frama-C loop invariants are checked in isolation, the pipelined inner loop is
proved as a child-module contract, and that contract is consumed only at the
parent handoff. Run `make -C proof proof` to reproduce the complete chain.
