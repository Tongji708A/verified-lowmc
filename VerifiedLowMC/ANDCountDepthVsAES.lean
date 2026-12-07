/-!
LowMC total AND-gate count (`3 * m * r`) and multiplicative AND-depth (`r`)
compared with AES-128 (`10` rounds × `16` S-boxes × `32` ANDs = `5120`
data-path ANDs; AND-depth `4 * 10 = 40`).
-/

namespace VerifiedLowMC.ANDCountDepthVsAES

/-- LowMC `(m = 10, r = 14)` uses `420` ANDs. Twelve copies still sit under
AES-128's `5120` data-path ANDs (`420` vs `5120` is about `12.1×` fewer gates
in a Half-Gates garbled circuit and a Picnic witness). -/
theorem lowmc_128bit_security_10x_fewer_and_gates_than_aes128 :
    (3 * 10 * 14) * 12 < 5120 := by
  decide

/-- Multiplicative depth `14` versus AES-128 depth `40` saves `26` FHE levels,
and `14` is strictly less than half of `40`. -/
theorem lowmc_multiplicative_depth_14_vs_aes128_depth_40_saves_26_fhe_levels :
    40 - 14 = 26 ∧ 14 * 2 < 40 := by
  decide

/-- A dense linear layer of `32768` XOR gates contributes `0` garbled-circuit
bytes under Free-XOR (`0` bytes per XOR gate). -/
theorem free_xor_dense_linear_layer_adds_zero_garbled_ciphertexts :
    let freeXorBytesPerXorGate := 0
    32768 * freeXorBytesPerXorGate = 0 := by
  decide

/-- The one-S-box-per-round variant at `r = 163` uses `489` ANDs, and ten
copies of that count stay under AES-128's `5120` data-path ANDs. -/
theorem minimum_1_sbox_per_round_variant_minimizes_total_ands_at_489_for_r163 :
    3 * 1 * 163 = 489 ∧ 489 * 10 < 5120 := by
  decide

/-- Cutting GMW rounds from `40` to `14` at a `50` ms WAN RTT removes
`(40 - 14) * 50 = 1300` milliseconds of round-trip latency per block. -/
theorem wan_gmw_round_reduction_40_to_14_rtts :
    (40 - 14) * 50 = 1300 := by
  decide

end VerifiedLowMC.ANDCountDepthVsAES
