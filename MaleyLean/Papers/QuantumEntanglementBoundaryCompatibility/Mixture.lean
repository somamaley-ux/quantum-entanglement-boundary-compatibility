/- Rational local mixtures and the exact distance to the signed witness.
   Uses the original signed weights under Lean 4.28.0. -/
import Std
import MaleyLean.Papers.QuantumEntanglementBoundaryCompatibility.DerivedDynamics

open MaleyLean.Papers.QuantumEntanglementBoundaryCompatibility
namespace Mixture

/-- One list is used in every context. A local deterministic assignment
    carries a nonnegative integer mass. Zero mass and repetitions are allowed. -/
abbrev Source := List (DeterministicLocalAssignment × Nat)

def mass : Source → Int
  | [] => 0
  | (_, n) :: tail => (n : Int) + mass tail

def atom (u v : BellOutcome) (n : Nat) (a b : BellOutcome) : Int :=
  if u = a ∧ v = b then n else 0

def cell : Source → BellSetting → BellSetting → BellOutcome → BellOutcome → Int
  | [], _, _, _, _ => 0
  | (L,n) :: tail, x, y, a, b =>
      atom (aliceValue L x) (bobValue L y) n a b + cell tail x y a b

def corr (s : Source) (x y : BellSetting) : Int :=
  cell s x y .plus .plus - cell s x y .plus .minus -
  cell s x y .minus .plus + cell s x y .minus .minus

def score (s : Source) : Int :=
  corr s .s0 .s0 + corr s .s0 .s1 + corr s .s1 .s0 - corr s .s1 .s1

theorem nonnegative (s : Source) (x y : BellSetting) (a b : BellOutcome) :
    0 ≤ cell s x y a b := by
  induction s with
  | nil => exact Int.le_refl _
  | cons head tail ih =>
    rcases head with ⟨L,n⟩
    rw [cell]
    apply Int.add_nonneg _ ih
    unfold atom
    split
    · exact Int.natCast_nonneg _
    · exact Int.le_refl _

theorem normalized (s : Source) (x y : BellSetting) :
    cell s x y .plus .plus + cell s x y .plus .minus +
    cell s x y .minus .plus + cell s x y .minus .minus = mass s := by
  induction s with
  | nil => rfl
  | cons head tail ih =>
    rcases head with ⟨L,n⟩
    simp only [cell,mass]
    cases aliceValue L x <;> cases bobValue L y <;> simp [atom] <;> omega

private theorem corr_cons (L : DeterministicLocalAssignment) (n : Nat) (tail : Source)
    (x y : BellSetting) :
    corr ((L,n) :: tail) x y =
      (n : Int) * deterministicCorrelator L x y + corr tail x y := by
  simp only [corr, cell, deterministicCorrelator]
  cases aliceValue L x <;> cases bobValue L y <;>
    simp [atom,outcomeSign] <;> omega

theorem score_cons (L : DeterministicLocalAssignment) (n : Nat) (tail : Source) :
    score ((L,n) :: tail) = (n : Int) * deterministicCHSHRaw L + score tail := by
  simp only [score, corr_cons, deterministicCHSHRaw, Int.mul_add, Int.mul_sub]
  omega

theorem signed_bounds (s : Source) :
    -2 * mass s ≤ score s ∧ score s ≤ 2 * mass s := by
  induction s with
  | nil => decide
  | cons head tail ih =>
    rcases head with ⟨L,n⟩
    rw [score_cons, mass]
    rcases deterministicCHSHRaw_is_plus_or_minus_two L with h | h <;>
      rw [h] <;> constructor <;> omega

/-- Signed excess of a target cell, with both measures put over 32 M. -/
def gap (s : Source) (x y : BellSetting) (a b : BellOutcome) : Int :=
  mass s * vectorBornWeight32 x y a b - 32 * cell s x y a b

def block (s : Source) (x y : BellSetting) : Int :=
  (gap s x y .plus .plus).natAbs + (gap s x y .plus .minus).natAbs +
  (gap s x y .minus .plus).natAbs + (gap s x y .minus .minus).natAbs

def errorSum (s : Source) : Int :=
  block s .s0 .s0 + block s .s0 .s1 + block s .s1 .s0 + block s .s1 .s1

private theorem signed_gap (s : Source) (x y : BellSetting) :
    gap s x y .plus .plus - gap s x y .plus .minus -
    gap s x y .minus .plus + gap s x y .minus .minus =
    mass s * tableCorrelatorNumerator32 vectorIntBellTable32 x y - 32 * corr s x y := by
  simp only [gap,corr,tableCorrelatorNumerator32,tableSignedWeight32,vectorIntBellTable32,
    outcomeSign,Int.one_mul,Int.neg_mul,Int.mul_neg,Int.mul_add,Int.mul_sub]
  omega

private theorem block_bound (s : Source) (x y : BellSetting) :
    let e := mass s * tableCorrelatorNumerator32 vectorIntBellTable32 x y - 32 * corr s x y
    (-block s x y ≤ e) ∧ e ≤ block s x y := by
  dsimp only
  rw [← signed_gap]
  unfold block
  constructor <;> omega

/-- The average over four contexts of the total variation distance is
    errorSum / (256 * mass), for positive mass. Keeping integers throughout
    gives the sharp lower bound 1/16 without division. -/
theorem distance_lower (s : Source) : 16 * mass s ≤ errorSum s := by
  have a := (block_bound s .s0 .s0).2
  have b := (block_bound s .s0 .s1).2
  have c := (block_bound s .s1 .s0).2
  have d := (block_bound s .s1 .s1).1
  have e := (signed_bounds s).2
  unfold score at e
  have h : mass s * tableCHSHNumerator32 vectorIntBellTable32 = mass s * 80 :=
    congrArg (fun n => mass s * n) vectorTableCHSH_value32
  simp only [tableCHSHNumerator32,Int.mul_add,Int.mul_sub] at h
  unfold errorSum
  omega

theorem no_exact_fit (s : Source) (positive : 0 < mass s) :
    ¬ ∀ x y a b, 32 * cell s x y a b = mass s * vectorBornWeight32 x y a b := by
  intro h
  have bound := distance_lower s
  simp only [errorSum,block,gap,h,Int.sub_self] at bound
  omega

/-- In order (A0,A1,B0,B1), the eight assignments of CHSH value +2. -/
def optimal : Source :=
  [(⟨.minus,.minus,.minus,.minus⟩,1), (⟨.minus,.minus,.minus,.plus⟩,1),
   (⟨.minus,.plus,.minus,.minus⟩,1), (⟨.minus,.plus,.plus,.minus⟩,1),
   (⟨.plus,.minus,.minus,.plus⟩,1), (⟨.plus,.minus,.plus,.plus⟩,1),
   (⟨.plus,.plus,.plus,.minus⟩,1), (⟨.plus,.plus,.plus,.plus⟩,1)]

theorem attained : mass optimal = 8 ∧ score optimal = 16 ∧
    errorSum optimal = 16 * mass optimal := by
  decide


end Mixture
