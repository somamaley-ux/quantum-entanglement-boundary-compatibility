/- Theorem 1.2 on finite lists of branch amplitudes. The entries are
   Gaussian integers after common rescaling. Each accepted record and
   each discarded output coordinate supplies a separate row. -/
import MaleyLean.Papers.QuantumEntanglementBoundaryCompatibility.Preparation

namespace MaleyLean.Papers.QuantumEntanglementBoundaryCompatibility.HeraldEffect

open Preparation

abbrev G := Int × Int
abbrev Row := Index → G
abbrev Device := List Row

def add (a b : G) : G := (a.1 + b.1, a.2 + b.2)
def neg (a : G) : G := (-a.1, -a.2)
def sq (a : G) : Int := a.1 * a.1 + a.2 * a.2

/-- Conjugate of a times b. -/
def inner (a b : G) : G :=
  (a.1 * b.1 + a.2 * b.2, a.1 * b.2 - a.2 * b.1)

/-- Optical Gram numerator. Bin order EE, EL, LE, LL. -/
def effect : Device → Index → Index → G
  | [], _, _ => (0,0)
  | r :: rs, i, j => add (inner (r i) (r j)) (effect rs i j)

/-- The phase-matched isometry from bins to final spins reverses the index. -/
def opp (i : Index) : Index := ⟨3 - i.val, by omega⟩

theorem source_permutation :
    ∀ i s : Index, productInput2 i s = if i = opp s then 1 else 0 := by
  decide

/-- Spin numerator after removing the common input factor 1/2 in amplitude.
    Each summand is the amplitude at s times the conjugate at t. -/
def spin : Device → Index → Index → G
  | [], _, _ => (0,0)
  | r :: rs, s, t =>
    let a := r (opp s)
    let b := r (opp t)
    add (a.1 * b.1 + a.2 * b.2, a.2 * b.1 - a.1 * b.2) (spin rs s t)

theorem transpose (rs : Device) (s t : Index) :
    spin rs s t = effect rs (opp t) (opp s) := by
  induction rs with
  | nil => rfl
  | cons r rs ih => simp only [spin, effect, inner, ih, Int.mul_comm]

def tr (m : Index → Index → G) : Int := sum4 fun i => (m i i).1

theorem trace_identity (rs : Device) : tr (spin rs) = tr (effect rs) := by
  simp only [tr, sum4, transpose]
  change (effect rs 3 3).1 + (effect rs 2 2).1 + (effect rs 1 1).1 +
      (effect rs 0 0).1 = _
  omega

def coherent (r : Row) : G := add (add (r 0) (r 1)) (add (r 2) (r 3))
def readout (probe : Row → G) : Device → Int
  | [] => 0
  | r :: rs => sq (probe r) + readout probe rs
def basis (i : Index) (r : Row) : G := r i

theorem diagonal (rs : Device) (i : Index) :
    effect rs i i = (readout (basis i) rs, 0) := by
  induction rs with
  | nil => rfl
  | cons r rs ih =>
    simp [effect, readout, sq, basis, add, ih, inner, Int.mul_comm]

private theorem square (x : Int) : 0 ≤ x*x := by
  by_cases hx : 0 ≤ x
  · exact Int.mul_nonneg hx hx
  · have h : 0 ≤ -x := by omega
    simpa [Int.neg_mul, Int.mul_neg] using Int.mul_nonneg h h

private theorem nonneg (u : G) : 0 ≤ sq u := by
  exact Int.add_nonneg (square _) (square _)

private theorem sq_zero (u : G) : sq u = 0 ↔ u = (0,0) := by
  rcases u with ⟨x,y⟩
  constructor
  · intro h
    change x*x + y*y = 0 at h
    have hx := square x
    have hy := square y
    have hx0 : x*x = 0 := by omega
    have hy0 : y*y = 0 := by omega
    simp [Int.mul_eq_zero] at hx0 hy0
    rw [hx0, hy0]
  · rintro h
    rw [h]
    rfl

private theorem readout_nonneg (p : Row → G) (rs : Device) : 0 ≤ readout p rs := by
  induction rs with
  | nil => exact Int.le_refl 0
  | cons r rs ih => exact Int.add_nonneg (nonneg _) ih

private theorem readout_zero (p : Row → G) (rs : Device) :
    readout p rs = 0 ↔ ∀ r ∈ rs, p r = (0,0) := by
  induction rs with
  | nil => simp [readout]
  | cons r rs ih =>
    rw [readout, List.forall_mem_cons, ← ih, ← sq_zero]
    have ht := readout_nonneg p rs
    have hh := nonneg (p r)
    constructor
    · intro h
      exact ⟨by omega, by omega⟩
    · rintro ⟨hp,hr⟩
      rw [hp,hr]
      rfl

def Nulls (rs : Device) : Prop :=
  readout (basis 0) rs = 0 ∧ readout (basis 3) rs = 0 ∧ readout coherent rs = 0

def Dark (r : Row) : Prop := r 0 = (0,0) ∧ r 3 = (0,0) ∧ r 2 = neg (r 1)

private theorem cancel (u v : G) :
    add (add (0,0) u) (add v (0,0)) = (0,0) ↔ v = neg u := by
  rcases u with ⟨x,y⟩
  rcases v with ⟨s,t⟩
  simp only [add, neg, Prod.mk.injEq, Int.zero_add, Int.add_zero]
  constructor
  · rintro ⟨a,b⟩
    exact ⟨by omega, by omega⟩
  · rintro ⟨rfl,rfl⟩
    exact ⟨by omega, by omega⟩

theorem nulls_iff (rs : Device) : Nulls rs ↔ ∀ r ∈ rs, Dark r := by
  simp only [Nulls, readout_zero, basis]
  constructor
  · rintro ⟨h₀,h₃,h⟩ r hr
    refine ⟨h₀ r hr, h₃ r hr, ?_⟩
    have z := h r hr
    rw [coherent, h₀ r hr, h₃ r hr] at z
    exact (cancel _ _).mp z
  · intro h
    refine ⟨fun r hr => (h r hr).1, fun r hr => (h r hr).2.1, ?_⟩
    intro r hr
    obtain ⟨a,b,c⟩ := h r hr
    rw [coherent, a, b]
    exact (cancel _ _).mpr c

/-- A multiple of the unnormalized antisymmetric projector. -/
def block (m : Int) (i j : Index) : G := (m * singlet i * singlet j, 0)

private theorem indices : ∀ i : Index, i = 0 ∨ i = 1 ∨ i = 2 ∨ i = 3 := by decide

private theorem row_gram (r : Row) (h : Dark r) (i j : Index) :
    inner (r i) (r j) = block (sq (r 1)) i j := by
  obtain ⟨a,b,c⟩ := h
  rcases indices i with rfl | rfl | rfl | rfl <;>
    rcases indices j with rfl | rfl | rfl | rfl <;>
    simp [a,b,c,inner,neg,block,singlet,sq,Int.neg_mul,Int.mul_neg,Int.mul_comm] <;> omega

theorem effect_form (rs : Device) (h : Nulls rs) (i j : Index) :
    effect rs i j = block (readout (basis 1) rs) i j := by
  rw [nulls_iff] at h
  induction rs with
  | nil => simp [effect, readout, block]
  | cons r rs ih =>
    rw [List.forall_mem_cons] at h
    rw [effect, row_gram r h.1, ih h.2, readout]
    simp [add, basis, block, Int.add_mul]

private theorem reverse_sign : ∀ i : Index, singlet (opp i) = -singlet i := by decide

theorem spin_form (rs : Device) (h : Nulls rs) (s t : Index) :
    spin rs s t = block (readout (basis 1) rs) s t := by
  rw [transpose, effect_form rs h]
  simp [block, reverse_sign, Int.mul_neg, Int.neg_mul, Int.mul_assoc, Int.mul_comm, Int.mul_left_comm]

theorem rate (rs : Device) (h : Nulls rs) :
    tr (spin rs) = 2 * readout (basis 1) rs := by
  simp only [tr, sum4, spin_form rs h, block]
  change _ * 0 * 0 + _ * 1 * 1 + _ * (-1) * (-1) + _ * 0 * 0 = _
  omega

def twice (z : G) : G := (2*z.1, 2*z.2)

private theorem twice_block (m : Int) (i j : Index) :
    twice (block m i j) = block (2*m) i j := by
  simp [twice, block, Int.mul_assoc]

/-- The ratio identity is meaningful only with a nonzero herald. The
    positive mass and the normalized state are both explicit conclusions. -/
theorem normalized (rs : Device) (h : Nulls rs) (pos : 0 < tr (effect rs)) :
    0 < readout (basis 1) rs ∧
    ∀ s t, twice (spin rs s t) = block (tr (spin rs)) s t := by
  rw [← trace_identity, rate rs h] at pos
  refine ⟨by omega, ?_⟩
  intro s t
  rw [spin_form rs h, rate rs h, twice_block]

/-- At probability denominator den the EL reading is 1/2. This fixes
    the whole optical matrix and the input herald probability 1/4.
    tr(spin) has denominator 4 * den. -/
theorem four_probes (rs : Device) (den : Int) (pos : 0 < den)
    (h : Nulls rs) (el : 2 * readout (basis 1) rs = den) :
    0 < tr (effect rs) ∧ tr (spin rs) = den ∧
    ∀ i j, twice (effect rs i j) = block den i j := by
  rw [← trace_identity, rate rs h, el]
  refine ⟨pos, rfl, ?_⟩
  intro i j
  rw [effect_form rs h, twice_block, el]

/-- The effect calculation can be used with any finite instrument whose
    success and failure matrices sum to den times identity. -/
def Complete (ok fail : Device) (den : Int) : Prop :=
  0 < den ∧ ∀ i j, add (effect ok i j) (effect fail i j) =
    (if i = j then den else 0, 0)

theorem unconditional (ok fail : Device) (den : Int) (h : Complete ok fail den)
    (s t : Index) :
    add (spin ok s t) (spin fail s t) = (if s = t then den else 0, 0) := by
  rw [transpose, transpose, h.2]
  have e : ∀ i j : Index, opp j = opp i ↔ i = j := by decide
  simp [e]

/-- Exact unnormalized success and failure preserve all spin entries when
    the optical effects agree. No statement about further optical use. -/
theorem same_effect (a b : Device) (h : ∀ i j, effect a i j = effect b i j)
    (s t : Index) : spin a s t = spin b s t := by
  rw [transpose, transpose, h]

def row (p : Bool) : Row := fun i => (acceptedRow p i, 0)
def ideal : Device := [row false, row true]
def attenuated : Device := [row false]

theorem ideal_calibration : Nulls ideal ∧ readout (basis 1) ideal = 2 := by
  unfold Nulls
  decide

theorem splitter_contract :
    ∀ s t : Index, spin ideal s t = (accepted16 false s t, 0) := by
  decide

/-- Retaining only the first successful pattern halves the rate. -/
theorem rate_rival :
    Nulls ideal ∧ Nulls attenuated ∧
    tr (spin ideal) = 4 ∧ tr (spin attenuated) = 2 ∧
    readout (basis 1) ideal = 2 ∧ readout (basis 1) attenuated = 1 ∧
    ∀ s t : Index, spin ideal s t = twice (spin attenuated s t) := by
  unfold Nulls
  decide

/-- Give the same normalized integer density as the explicit optical
    calculation, now for *every* list satisfying the three nulls. -/
theorem calibrated_density (rs : Device) (h : Nulls rs) (pos : 0 < tr (effect rs)) :
    0 < tr (spin rs) ∧ ∀ s t : Index,
      twice (spin rs s t) = (tr (spin rs) * density2 false s t, 0) := by
  refine ⟨(trace_identity rs).symm ▸ pos, ?_⟩
  intro s t
  rw [(normalized rs h pos).2]
  simp [block, density2, Int.mul_assoc]

/-- An explicit complementary outcome on the optical input. -/
def reject : Device :=
  let e : Row := fun i => (if i = 0 then 2 else 0,0)
  let l : Row := fun i => (if i = 3 then 2 else 0,0)
  let s : Row := fun i => (if i = 1 ∨ i = 2 then 1 else 0,0)
  [e, l, s, s]

theorem rate_models_complete :
    Complete ideal reject 4 ∧ Complete attenuated (row true :: reject) 4 := by
  unfold Complete
  decide

/-- In this diagnostic complex branch the transpose changes the sign
    of the off-diagonal imaginary entry. -/
theorem complex_control :
    let d : Device := [fun i => if i = 1 then (1,0) else if i = 2 then (0,1) else (0,0)]
    effect d 1 2 = (0,1) ∧ spin d 2 1 = (0,-1) := by
  decide

end MaleyLean.Papers.QuantumEntanglementBoundaryCompatibility.HeraldEffect
