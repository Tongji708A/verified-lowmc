/-!
EUROCRYPT 2015 LowMC design constraints, extracted as concrete collisions.

Dropping the linear XOR feedforward from the 3-bit S-box collapses four inputs
onto zero. A 2-bit quadratic map of the same shape is not bijective, and a
linear layer with a zero row identifies distinct states. On passthrough bits
with the identity mixer, ciphertext XOR under one key is plaintext XOR.
-/

namespace VerifiedLowMC.LowMCSoundnessExtractor

/-- Three AND gates with the linear feedforward `(a, a ⊕ b, a ⊕ b ⊕ c)` removed. -/
def badPureAnd (s : Bool × Bool × Bool) : Bool × Bool × Bool :=
  let (a, b, c) := s
  (b && c, a && c, a && b)

/-- Four distinct inputs of the pure-AND map all land on `(false, false, false)`. -/
theorem pure_quadratic_3bit_and_map_without_linear_xor_feedforward_collides_4_inputs_onto_zero :
    badPureAnd (false, false, false) = (false, false, false) ∧
      badPureAnd (true, false, false) = (false, false, false) ∧
        badPureAnd (false, true, false) = (false, false, false) ∧
          badPureAnd (false, false, true) = (false, false, false) := by
  decide

/-- Identity mixing on a passthrough bit: two ciphertexts under one key reveal plaintext XOR. -/
theorem omitting_dense_linear_mixing_leaves_passthrough_bits_purely_plaintext_xor_key
    (p1 p2 k : Bool) : (p1 ^^ k) ^^ (p2 ^^ k) = p1 ^^ p2 := by
  cases p1 <;> cases p2 <;> cases k <;> rfl

/-- A degree-2 map on two bits collides `(false, true)` with `(true, true)`. -/
theorem two_bit_sbox_requiring_at_least_3_bits_for_degree_2_bijection :
    let bad2 (a b : Bool) := (a ^^ (a && b), b)
    bad2 false true = bad2 true true := by
  rfl

/-- A linear map with a zero output coordinate identifies two distinct inputs. -/
theorem singular_zero_row_linear_matrix_destroys_round_invertibility :
    let badLin (_b0 b1 : Bool) := (false, b1)
    badLin false true = badLin true true := by
  rfl

end VerifiedLowMC.LowMCSoundnessExtractor
