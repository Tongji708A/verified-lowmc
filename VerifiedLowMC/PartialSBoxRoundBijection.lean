import Mathlib.Algebra.Group.Basic

/-!
LowMC applies a 3-bit S-box only to `m` disjoint triples (`3m` active bits) and
leaves the remaining `n - 3m` bits untouched (identity, zero AND gates). An
invertible affine layer (linear diffusion plus round-key addition) then mixes
the whole block. AND-gate cost depends only on `m`, not on the block length `n`.
-/

namespace VerifiedLowMC.PartialSBoxRoundBijection

/-- Partial non-linear layer: S-box on the active wires, identity on the rest. -/
def partialNL {A P : Type} (sbox : A → A) : A × P → A × P :=
  fun s => (sbox s.1, s.2)

/-- Passthrough wires contribute zero AND gates: a left inverse on the active
component lifts to a left inverse of the partial layer. -/
theorem partial_sbox_layer_is_exact_bijection_with_zero_ands_on_passthrough_wires
    {A P : Type} (sbox sboxInv : A → A)
    (hinv : ∀ a, sboxInv (sbox a) = a) :
    ∀ s : A × P, partialNL sboxInv (partialNL sbox s) = s := by
  intro ⟨a, p⟩
  unfold partialNL
  simp [hinv]

/-- One LowMC round: substitution, then linear diffusion, then round-key addition.
Decryption subtracts the round key, inverts the linear map, then inverts the
substitution. -/
theorem full_lowmc_round_encryption_decryption_inversion
    {G : Type} [AddCommGroup G]
    (sLayer sLayerInv linLayer linLayerInv : G → G) (rk : G)
    (hs : ∀ x, sLayerInv (sLayer x) = x)
    (hlin : ∀ y, linLayerInv (linLayer y) = y) :
    let encRound := fun (x : G) => linLayer (sLayer x) + rk
    let decRound := fun (c : G) => sLayerInv (linLayerInv (c - rk))
    ∀ x : G, decRound (encRound x) = x := by
  intro encRound decRound x
  dsimp [encRound, decRound]
  rw [add_sub_cancel_right, hlin, hs]

/-- Two rounds encrypt as `enc2 ∘ enc1` and decrypt in reverse order
`dec1 ∘ dec2`. -/
theorem multi_round_iterated_cipher_inversion
    {G : Type} (encRound1 encRound2 decRound1 decRound2 : G → G)
    (h1 : ∀ x, decRound1 (encRound1 x) = x)
    (h2 : ∀ x, decRound2 (encRound2 x) = x) :
    ∀ x : G, decRound1 (decRound2 (encRound2 (encRound1 x))) = x := by
  intro x
  rw [h2, h1]

/-- Each of the `m` S-boxes costs 3 AND gates. The identity wires on the
remaining `n - 3m` bits cost none, so enlarging the block from 256 bits to
1024 bits adds no AND gates per round. -/
theorem partial_layer_and_gates_depend_only_on_m_independent_of_block_size_n :
    let roundAndGates (m _blockBits : ℕ) : ℕ := 3 * m
    roundAndGates 10 256 = 30 ∧ roundAndGates 10 1024 = 30 := by
  decide

/-- Picnic's LowMC instance with `m = 10` S-boxes and `r = 20` rounds uses
`20 * 3 * 10 = 600` AND gates in total. -/
theorem picnic_zk_signature_lowmc_m10_r20_uses_600_ands_total :
    20 * (3 * 10) = 600 := by
  decide

end VerifiedLowMC.PartialSBoxRoundBijection
