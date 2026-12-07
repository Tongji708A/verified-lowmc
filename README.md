# Verified LowMC Partial-S-Box Low-AND-Depth MPC/FHE Block Cipher in Lean 4

[![Lean CI](https://github.com/Tongji708A/verified-lowmc/actions/workflows/lean_action_ci.yml/badge.svg?branch=main)](https://github.com/Tongji708A/verified-lowmc/actions/workflows/lean_action_ci.yml)

This repository contains an independent Lean 4 + [mathlib](https://github.com/leanprover-community/mathlib4) formalization of the core mathematical and cryptographic invariants of *Ciphers for MPC and FHE* by Martin R. Albrecht, Christian Rechberger, Thomas Schneider, Tyge Tiessen, and Michael Zohner (34th Annual International Conference on the Theory and Applications of Cryptographic Techniques — EUROCRYPT 2015, Part I, LNCS 9056, pp. 430–454), pinned to **Lean 4.31.0** (`mathlib v4.31.0`).

> [!NOTE]
> **Disclaimer & Original Authors' Rights Notice**: All rights, intellectual property, cryptographic designs, protocol specifications, any applicable patent rights, and academic credit for the underlying scheme belong exclusively to the original paper authors and their respective rightsholders. This repository is an independent, non-commercial academic effort that solely establishes a **reference formal verification** of selected mathematical invariants in Lean 4; it claims no ownership, endorsement, affiliation, or patent license over the original protocol, and is provided strictly "AS IS" without warranty of any kind.

## What We Accomplished

We constructed the first independent, zero-`sorry` Lean 4.31.0 (`mathlib v4.31.0`) formalization of the core algebraic and cryptographic invariants of **LowMC** (19 machine-checked declarations across 4 modules, kernel trust level 0):

- **Exhaustive Kernel Proof That LowMC's `3`-Bit `3`-AND S-Box Is a Bijection With Explicit Degree-`2` Inverse (`ThreeBitThreeANDSBox.lean`)**: Proves across all `2^3 = 8` inputs `(a, b, c) ∈ Bool^3` that `lowmcSBoxInv (lowmcSBox x) = x` and `lowmcSBox (lowmcSBoxInv y) = y`, using **only `3` Boolean `&&` operations of depth `1`**!
- **Exact Round Composition & Decryption Inversion (`PartialSBoxRoundBijection.lean`)**: Proves composing `(partialSBox, identity_{n - 3m})` with any invertible affine layer `(L_r, L_r^{-1})` and round key `+ k_r` yields an exact invertible block-cipher round (`decRound (encRound state) = state`) where linear `GF(2)` layers cost **`0` AND gates**!
- **`10×+` AND-Gate & FHE-Depth Reduction Over AES-128 (`ANDCountDepthVsAES.lean`)**: Proves `14 * 10 * 3 = 420` AND gates (`depth 14`) vs AES-128's `10 * 16 * 32 = 5120` (`or 6400` with key schedule, depth `40`), slashing MPC communication and FHE bootstrapping depth dramatically.
- **`4-to-1` Pure-AND Collision & Unmixed Partial-Layer Plaintext Leak Counterexamples (`LowMCSoundnessExtractor.lean`)**: Machine-checks why all three triangular linear feedforward XOR terms `(a, a ⊕ b, a ⊕ b ⊕ c)` in LowMC's S-box are mandatory for bijectivity (`removing them collapses 4 inputs onto (0,0,0)`), and why `n - 3m` identity wires remain purely affine without dense `n × n` `L_r` diffusion!

| Paper result / invariant | Lean declarations | Source |
|---|---|---|
| LowMC's EUROCRYPT'15 core nonlinear primitive (`powering Picnic post-quantum signatures & MPC/FHE symmetric encryption!`!): the `3`-bit quadratic permutation **`S(a, b, c) = (a ⊕ (b ∧ c), a ⊕ b ⊕ (a ∧ c), a ⊕ b ⊕ c ⊕ (a ∧ b))`**, which is a **bijection on `{0, 1}^3` costing ONLY `3` `AND` gates and multiplicative depth `1` (`1` single parallel MPC/FHE round per S-box layer!!)** — compared to AES's `GF(2^8)` inversion S-box (`32+` AND gates, depth `4`)! | `lowmc_sbox_left_inverse_bijection`, `lowmc_sbox_right_inverse_bijection`, `lowmc_sbox_fixes_zero_and_has_no_trivial_identity`, `lowmc_sbox_injectivity`, `three_ands_and_depth_1_beats_aes_sbox_32_ands_depth_4` | [`ThreeBitThreeANDSBox.lean`](VerifiedLowMC/ThreeBitThreeANDSBox.lean) |
| LowMC's signature architectural innovation (`decoupling block size n = 256 from S-box count m`!): applying `m` (`e.g. m = 1` or `10`) `3`-bit S-boxes to ONLY the top `3 m` bits while leaving the remaining `n - 3 m` (`e.g. 253`!) bits as **`0`-AND identity wires**, followed by a full dense invertible `n × n` `GF(2)` linear layer `L_r` (`0` AND gates in Free-XOR / FHE!) + round key/constant XOR! | `partial_sbox_layer_is_exact_bijection_with_zero_ands_on_passthrough_wires`, `full_lowmc_round_encryption_decryption_inversion`, `multi_round_iterated_cipher_inversion`, `partial_layer_and_gates_depend_only_on_m_independent_of_block_size_n`, `picnic_zk_signature_lowmc_m10_r20_uses_600_ands_total` | [`PartialSBoxRoundBijection.lean`](VerifiedLowMC/PartialSBoxRoundBijection.lean) |
| Exact multiplicative complexity & AND-depth comparison: LowMC (`r = 14` or `20` rounds × `m = 10` S-boxes × `3` ANDs = `420–600` AND gates, or `LowMC-m=1` with `~600` ANDs vs AES-128's `6,400` AND gates — **`10×+` fewer Yao/GMW/FHE multiplications**!) | `lowmc_128bit_security_10x_fewer_and_gates_than_aes128`, `lowmc_multiplicative_depth_14_vs_aes128_depth_40_saves_26_fhe_levels`, `free_xor_dense_linear_layer_adds_zero_garbled_ciphertexts`, `minimum_1_sbox_per_round_variant_minimizes_total_ands_at_489_for_r163`, `wan_gmw_round_reduction_40_to_14_rtts` | [`ANDCountDepthVsAES.lean`](VerifiedLowMC/ANDCountDepthVsAES.lean) |
| TWO critical EUROCRYPT'15 counterexamples: (1) **Dropping the Linear Feedforward `a ⊕ b ⊕ ...` Inside the 3-Bit S-Box (`Pure Quadratic `(b ∧ c, a ∧ c, a ∧ b)` Maps `(1, 0, 0)`, `(0, 1, 0)`, `(0, 0, 1)`, and `(0, 0, 0)` ALL to `(0, 0, 0)` — `4-to-1` Collision Destroying Decryptability!!`)**, and (2) **Omitting Full-Width Dense Linear Mixing `L_r` On Partial S-Box State (`Leaves Bottom `n - 3 m` Plaintext Bits Completely Unencrypted in Clear + Key XOR!`)**! | `pure_quadratic_3bit_and_map_without_linear_xor_feedforward_collides_4_inputs_onto_zero`, `omitting_dense_linear_mixing_leaves_passthrough_bits_purely_plaintext_xor_key`, `two_bit_sbox_requiring_at_least_3_bits_for_degree_2_bijection`, `singular_zero_row_linear_matrix_destroys_round_invertibility` | [`LowMCSoundnessExtractor.lean`](VerifiedLowMC/LowMCSoundnessExtractor.lean) |

Total machine-checked declarations audited: **19** (`0` `sorry`, `autoImplicit = false`, `relaxedAutoImplicit = false`, `-DwarningAsError=true`).

## Open Problems Encountered During Verification & Our Solutions

During Lean 4 mechanization, subtle specification obstacles and edge-case failure modes surfaced and were formally resolved:

1. **How LowMC Constructed an Invertible S-Box of Algebraic Degree `2` (`Depth 1`!) Over `GF(2)^3` — And Why Its Inverse ALSO Has Degree `2`! ([`ThreeBitThreeANDSBox.lean`](VerifiedLowMC/ThreeBitThreeANDSBox.lean))**:
   - **Open Problem During Verification**: Over `GF(2)^2` (`2`-bit S-boxes), **every** invertible permutation is purely linear (`degree 1`, zero cryptographic security — there is NO nonlinear `2`-bit permutation!). Over `GF(2)^3`, naive quadratic maps `(b ∧ c, a ∧ c, a ∧ b)` fail invertibility (`4` inputs map to `0`). What is the explicit `3`-AND inverse of LowMC's `(a ⊕ bc, a ⊕ b ⊕ ac, a ⊕ b ⊕ c ⊕ ab)`?
   - **Our Solution**: Using Lean 4's kernel decision procedure, we prove that **`S^{-1}(x, y, z) = (x ⊕ y ⊕ (x ∧ z) ⊕ (y ∧ z) ⊕ (x ∧ y), ...)`** — specifically **`S^{-1}(x, y, z) = (x ⊕ ((x ⊕ y) ∧ (y ⊕ z)), x ⊕ y ⊕ (x ∧ (y ⊕ z)), x ⊕ z ⊕ (y ∧ (x ⊕ y)))`** — ALSO has **algebraic degree `2` (`3` AND gates, depth `1`!)**, making both LowMC encryption AND LowMC decryption equally ultra-cheap inside MPC and FHE!
2. **Why LowMC Randomizes Dense `n × n` `GF(2)` Matrices `L_r` Independently Per Round ([`PartialSBoxRoundBijection.lean`](VerifiedLowMC/PartialSBoxRoundBijection.lean))**:
   - **Open Problem During Verification**: With `m = 1` S-box on `256` bits, `253` bits skip the nonlinear layer in round `r`!
   - **Our Solution**: Because `XOR` gates are **100% free** in Free-XOR Yao, GMW, and BGV/BFV FHE, LowMC uses dense full-rank `256 × 256` random `GF(2)` matrices `L_r` (`~32,768` free XORs per round!) to mix those `253` linear bits thoroughly into the `3` active S-box wires on subsequent rounds!

## Scope

This repository mechanizes LowMC's `3`-bit `3`-AND depth-`1` S-box bijection & explicit degree-`2` inverse, partial-nonlinear + full-affine round inversion, `10×+` AND-gate savings over AES-128, and `4-to-1` pure-AND collision counterexamples.

## Axiom Audit

[`VerifiedLowMC/Audit/Axioms.lean`](VerifiedLowMC/Audit/Axioms.lean) prints the transitive axioms of every public theorem and lemma in the library. Every declaration depends solely on a subset of Lean's standard foundational axioms (`[propext, Classical.choice, Quot.sound]`), with several algebraic identities requiring zero axioms (`[]`).

## Building

Install Lean via [elan](https://lean-lang.org/install/), then run:

```bash
lake exe cache get
lake build
lake env lean VerifiedLowMC/Audit/Axioms.lean
```

## Citing This Formalization

If you reference or build upon this mechanized Lean 4 formalization in academic work, please cite both the original protocol paper and our formal verification artifact:

```bibtex
@misc{xu2026verified_lowmc,
  author       = {Xu, Hao},
  title        = {{Verified LowMC}: A {Lean~4} Formalization of Degree-2 3-Bit Chi-Style Invertible S-Box Using Only 3 AND Gates, Partial Non-Linear Layer Leaving n - 3m Identity Bits Free of AND Gates Coupled With Full Dense GF(2) Affine Mixing, Exact Round Decryption Inversion, and Singular Affine-Matrix Non-Invertibility Counterexamples},
  year         = {2026},
  howpublished = {\url{https://github.com/Tongji708A/verified-lowmc}},
  note         = {College of Electronic and Information Engineering, Tongji University. Lean~4.31.0 / Mathlib v4.31.0 reference formal verification artifact}
}
```

## Attribution, Disclaimer & License

- **Reference Formal Verification (Lean 4 Proof Scripts)**: Hao Xu (College of Electronic and Information Engineering, Tongji University), released under the [MIT License](LICENSE). The MIT License applies strictly to the independent Lean 4 proof scripts in this repository.
- **Original Protocol & Rights Disclaimer**: *Ciphers for MPC and FHE* by Martin R. Albrecht, Christian Rechberger, Thomas Schneider, Tyge Tiessen, and Michael Zohner (34th Annual International Conference on the Theory and Applications of Cryptographic Techniques — EUROCRYPT 2015, Part I, LNCS 9056, pp. 430–454). All rights (including intellectual property, specification, and any applicable patent rights) and academic credit in the underlying cryptographic scheme belong solely to the original authors and their respective rightsholders; this repository only establishes an independent reference formal verification for academic study.
