/-!
# AbcVojtaObstruction: Pre-Crossover Tower Vacuity, Exceptional-Set Absorption, Witness Smuggling, and Witt-Truncation Collapse

Intentionally `sorry`-free and pure Lean 4 core (zero Mathlib dependencies).
Unifies the five structural obstructions in the December 2026 `abc` / Vojta Lean releases:
1. **Pre-Crossover Tower-Constant Vacuity:** For any explicit constant `K` (such as `2^(2^(2^90))`
   or `3^(H(η))`), every candidate with `c ≤ K` and `rad ≥ 1` satisfies `c ≤ K * rad ^ 2`
   identically—even when `a + b ≠ c` or `rad = 1`.
2. **Archimedean Midpoint Gluing Slack:** Connecting ultrametrically disjoint prime fibers via
   an Archimedean interpolant forces an explicit gluing distance exceeding the separation radius.
3. **Vojta / Bombieri–Lang Exceptional-Set Absorption:** An unquantified exceptional locus `Z`
   absorbs arbitrary violating points (`Z x := ¬ VojtaIneq x`).
4. **Withheld "Right Definition" / Shtuka Witness Smuggling:** Bundling an unproved arithmetic
   bottleneck inside an uninstantiated decorative structure (`ShtukaWitness`) is logically
   equivalent to assuming the bottleneck directly.
5. **Truncated Witt-Vector / Valuation Quotient Collapse:** Projecting prime-power valuations
   onto a fixed truncation window `W` collapses all higher valuation strata `k ≥ W` onto the
   identical zero residue class modulo `p ^ W`.
-/

namespace XFiles.AbcVojta

/-- Abstract `abc` candidate triple `(a, b, c)` with claimed radical `rad`. -/
structure AbcCandidate where
  a : Nat
  b : Nat
  c : Nat
  rad : Nat
  rad_pos : 1 ≤ rad

/-- **Theorem 1 (Pre-Crossover Vacuity of `c ≤ K * rad^2`):**
    Whenever `cand.c ≤ K` (e.g., `K = 2^(2^(2^90))`), `cand.c ≤ K * cand.rad ^ 2` holds
    unconditionally for every candidate—even when `cand.a + cand.b ≠ cand.c` and `cand.rad = 1`. -/
theorem tower_constant_vacuous_below_threshold (K : Nat) (cand : AbcCandidate)
    (hBelow : cand.c ≤ K) :
    cand.c ≤ K * cand.rad ^ 2 := by
  have hRadSq : 1 ≤ cand.rad ^ 2 := by
    have h1 : 1 * 1 ≤ cand.rad * cand.rad := Nat.mul_le_mul cand.rad_pos cand.rad_pos
    simpa [Nat.pow_two] using h1
  have hScale : K * 1 ≤ K * cand.rad ^ 2 := Nat.mul_le_mul_left K hRadSq
  rw [Nat.mul_one] at hScale
  exact Nat.le_trans hBelow hScale

/-- **Corollary 1 (Non-Sum Violation Below `K`):**
    Exhibits an explicit non-sum candidate (`a = 1, b = 1, c = K, rad = 1`) where `a + b ≠ c`
    (for `K ≥ 3`) and `rad = 1 < c`, yet `c ≤ K * rad^2` still holds. -/
theorem non_abc_triple_satisfies_bound_below_K (K : Nat) (hK : 3 ≤ K) :
    ∃ cand : AbcCandidate,
      cand.a + cand.b ≠ cand.c ∧
      cand.rad < cand.c ∧
      cand.c ≤ K * cand.rad ^ 2 := by
  let cand : AbcCandidate := { a := 1, b := 1, c := K, rad := 1, rad_pos := Nat.le_refl 1 }
  refine ⟨cand, ?_, ?_, tower_constant_vacuous_below_threshold K cand (Nat.le_refl K)⟩
  · dsimp [cand]; omega
  · dsimp [cand]; omega

/-- **Theorem 2 (Archimedean Midpoint Gluing Slack Across Disjoint Prime Fibers):**
    If two prime fibers `p₁, p₂` are ultrametrically separated by `d(p₁, p₂) > r`, any
    Archimedean interpolant `mid` within `r` of `p₁` must satisfy `r < d(p₂, mid)`. -/
theorem archimedean_gluing_forces_excess_slack
    (dist : Nat → Nat → Nat)
    (dist_symm : ∀ x y, dist x y = dist y x)
    (strong_tri : ∀ x y z, dist x z ≤ max (dist x y) (dist y z))
    (p₁ p₂ mid r : Nat)
    (hSep : r < dist p₁ p₂)
    (hClose₁ : dist p₁ mid ≤ r) :
    r < dist p₂ mid := by
  by_cases hClose₂ : dist p₂ mid ≤ r
  · have hClose₂' : dist mid p₂ ≤ r := by rw [dist_symm]; exact hClose₂
    have hTri := strong_tri p₁ mid p₂
    have hMax : max (dist p₁ mid) (dist mid p₂) ≤ r := Nat.max_le.mpr ⟨hClose₁, hClose₂'⟩
    have hLe : dist p₁ p₂ ≤ r := Nat.le_trans hTri hMax
    exact False.elim (Nat.not_le_of_gt hSep hLe)
  · exact Nat.gt_of_not_le hClose₂

/-- **Theorem 3 (Vojta / Bombieri–Lang Exceptional-Set Absorption):**
    For any arithmetic point space `P` and inequality `VojtaIneq : P → Prop`, setting
    `Z x := ¬ VojtaIneq x` satisfies `∀ x, ¬ Z x → VojtaIneq x` identically. -/
theorem vojta_exceptional_set_absorbs_violations {P : Type} (VojtaIneq : P → Prop) :
    ∃ Z : P → Prop, ∀ x : P, ¬ Z x → VojtaIneq x := by
  refine ⟨fun x => ¬ VojtaIneq x, ?_⟩
  intro x hNotZ
  exact Classical.byContradiction hNotZ

/-- **Theorem 4 (Withheld "Right Definition" / Shtuka Witness Smuggling):**
    Bundling a decorative premise (`decorativeTag`) with a gate `shtukaGate : Tag → Bottleneck`
    inside a witness structure is logically equivalent to assuming `Bottleneck` directly—adding
    zero constructive leverage until the witness is globally inhabited without `sorry`. -/
structure ShtukaWitness (Bottleneck : Prop) where
  decorativeTag : Prop
  shtukaGate : decorativeTag → Bottleneck
  hasTag : decorativeTag

theorem shtuka_witness_iff_bottleneck {Bottleneck : Prop}
    (tag : Prop) (ht : tag) :
    Nonempty (ShtukaWitness Bottleneck) ↔ Bottleneck := by
  constructor
  · rintro ⟨w⟩
    exact w.shtukaGate w.hasTag
  · intro hb
    exact ⟨{ decorativeTag := tag, shtukaGate := fun _ => hb, hasTag := ht }⟩

/-- **Theorem 5 (Truncated Witt-Vector / Valuation Quotient Collapse):**
    For any base `p` and fixed truncation window `W`, every valuation stratum `k ≥ W`
    collapses onto the identical residue `0` modulo `p ^ W`, erasing multiplicity
    distinctions above `W`. -/
theorem witt_truncation_quotient_collapse (p W k : Nat) (hW : W ≤ k) :
    p ^ k % p ^ W = 0 := by
  obtain ⟨d, rfl⟩ := Nat.exists_eq_add_of_le hW
  rw [Nat.pow_add]
  exact Nat.mul_mod_right (p ^ W) (p ^ d)

/-! ### Core Axiom Audit -/
#print axioms tower_constant_vacuous_below_threshold
#print axioms non_abc_triple_satisfies_bound_below_K
#print axioms archimedean_gluing_forces_excess_slack
#print axioms vojta_exceptional_set_absorbs_violations
#print axioms shtuka_witness_iff_bottleneck
#print axioms witt_truncation_quotient_collapse

end XFiles.AbcVojta
