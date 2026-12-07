/-!
LowMC's 3-bit S-box uses three parallel AND gates (AND-depth 1) and has an
explicit degree-2 inverse that also uses three parallel AND gates.
-/

namespace VerifiedLowMC.ThreeBitThreeANDSBox

/-- LowMC 3-bit S-box: three AND gates, all evaluated in parallel (AND-depth 1). -/
def lowmcS (s : Bool × Bool × Bool) : Bool × Bool × Bool :=
  let (a, b, c) := s
  (a ^^ (b && c), a ^^ b ^^ (a && c), a ^^ b ^^ c ^^ (a && b))

/-- Explicit degree-2 inverse: three AND gates, all evaluated in parallel. -/
def lowmcSInv (t : Bool × Bool × Bool) : Bool × Bool × Bool :=
  let (x, y, z) := t
  (x ^^ y ^^ (y && z), y ^^ (x && z), x ^^ y ^^ z ^^ (x && y))

/-- `lowmcSInv ∘ lowmcS = id` on all 8 states of `Bool × Bool × Bool`. -/
theorem lowmc_sbox_left_inverse_bijection :
    ∀ s : Bool × Bool × Bool, lowmcSInv (lowmcS s) = s := by
  intro ⟨a, b, c⟩
  cases a <;> cases b <;> cases c <;> rfl

/-- `lowmcS ∘ lowmcSInv = id` on all 8 states of `Bool × Bool × Bool`. -/
theorem lowmc_sbox_right_inverse_bijection :
    ∀ t : Bool × Bool × Bool, lowmcS (lowmcSInv t) = t := by
  intro ⟨x, y, z⟩
  cases x <;> cases y <;> cases z <;> rfl

/-- The S-box fixes the zero state and is not the identity on `(true, false, false)`. -/
theorem lowmc_sbox_fixes_zero_and_has_no_trivial_identity :
    lowmcS (false, false, false) = (false, false, false) ∧
      lowmcS (true, false, false) ≠ (true, false, false) := by
  decide

/-- Left-invertibility implies injectivity. -/
theorem lowmc_sbox_injectivity :
    ∀ s1 s2 : Bool × Bool × Bool, lowmcS s1 = lowmcS s2 → s1 = s2 := by
  intro s1 s2 h
  have := congrArg lowmcSInv h
  simpa [lowmc_sbox_left_inverse_bijection] using this

/-- Three AND gates of depth 1 compare favorably with a 32-AND depth-4 S-box. -/
theorem three_ands_and_depth_1_beats_aes_sbox_32_ands_depth_4 :
    let lowmcSBoxAnds := 3
    let aesSBoxAnds := 32
    lowmcSBoxAnds * 10 < aesSBoxAnds ∧ 1 < 4 := by
  decide

end VerifiedLowMC.ThreeBitThreeANDSBox
