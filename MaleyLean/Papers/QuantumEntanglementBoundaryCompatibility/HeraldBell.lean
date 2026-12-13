/- Evaluate the signed axes of Section 2 on the source of Section 1.
   Coefficients of 1 and sqrt(14) are kept separately, including both
   imaginary coordinates. No decimal angles or fitted probabilities. -/
import MaleyLean.Papers.QuantumEntanglementBoundaryCompatibility.HeraldEffect
import MaleyLean.Papers.QuantumEntanglementBoundaryCompatibility.Mixture

namespace MaleyLean.Papers.QuantumEntanglementBoundaryCompatibility.HeraldBell

open Preparation HeraldEffect

def minusBit : BellOutcome → Bool
  | .plus => false
  | .minus => true

def alice : BellSetting → Axis
  | .s0 => .X
  | .s1 => .Y

def yCoeff : BellSetting → Int
  | .s0 => -5
  | .s1 => 5

theorem lengths (y : BellSetting) :
    (-5 : Int)*(-5) + yCoeff y * yCoeff y + 14 = 8*8 := by
  cases y <;> decide

/-- Coefficients of 16 Q_b for (-5, yCoeff y, sqrt(14)) / 8.
    rad=true retrieves the coefficient of sqrt(14). -/
def bob16 (rad : Bool) (y : BellSetting) (b : BellOutcome) (i j : Bool) : G :=
  let e := outcomeSign b
  if rad then (if i = j then e * sign i else 0, 0)
  else if i = j then (8,0)
  else (-5 * e, e * yCoeff y * sign j)

/-- Product of the two local effect entries at (t,s), scaled by 32. -/
def local32 (rad : Bool) (x y : BellSetting) (a b : BellOutcome) (s t : Index) : G :=
  let u := effectRe2 (alice x) (minusBit a) (siteA t) (siteA s)
  let v := effectIm2 (alice x) (minusBit a) (siteA t) (siteA s)
  let e := bob16 rad y b (siteB t) (siteB s)
  (u * e.1 - v * e.2, u * e.2 + v * e.1)

/-- Trace against the two local effects, on any complex spin numerator. -/
def contract (m : Index → Index → G) (k : Index → Index → G) : G :=
  (sum4 fun s => sum4 fun t =>
      (m s t).1 * (k s t).1 - (m s t).2 * (k s t).2,
   sum4 fun s => sum4 fun t =>
      (m s t).1 * (k s t).2 + (m s t).2 * (k s t).1)

def pure2 (s t : Index) : G := (density2 false s t, 0)
def scaled (n : Int) (z : G) : G := (n*z.1, n*z.2)

theorem linear (n : Int) (m k : Index → Index → G) :
    contract (fun i j => scaled n (m i j)) k = scaled n (contract m k) := by
  simp only [contract, sum4, scaled, Int.mul_add, Int.mul_sub, Int.mul_assoc]

/-- Density denominator two, measurement denominator 32. The full
    16-cell table has zero imaginary and radical coefficients. -/
theorem exact_cells (rad : Bool) (x y : BellSetting) (a b : BellOutcome) :
    contract pure2 (local32 rad x y a b) =
      (if rad then 0 else 2 * vectorBornWeight32 x y a b, 0) := by
  cases rad <;> cases x <;> cases y <;> cases a <;> cases b <;> decide

/-- Trace gives the success mass. Conditional equality is expressed by
    clearing that positive mass, with no division in Int. -/
theorem conditioned_cells (rs : Device) (h : Nulls rs) (pos : 0 < tr (effect rs))
    (rad : Bool) (x y : BellSetting) (a b : BellOutcome) :
    contract (spin rs) (local32 rad x y a b) =
      (if rad then 0 else tr (spin rs) * vectorBornWeight32 x y a b, 0) := by
  have e : (fun i j => scaled 2 (spin rs i j)) =
      (fun i j => scaled (tr (spin rs)) (pure2 i j)) := by
    funext i j
    simpa [scaled, pure2, twice] using (calibrated_density rs h pos).2 i j
  have H := congrArg (fun m => contract m (local32 rad x y a b)) e
  dsimp only at H
  rw [linear, linear, exact_cells] at H
  have mul : ∀ u v : Int, u * (2 * v) = 2 * (u * v) := by
    intro u v
    rw [Int.mul_left_comm]
  cases rad <;> apply Prod.ext <;> simp [scaled, mul, Prod.mk.injEq] at H ⊢ <;> omega

/-- The unnormalized scalar cells. Both the imaginary and sqrt(14)
    parts vanish by conditioned_cells. -/
def raw (rs : Device) : IntBellTable32 where
  weight x y a b := (contract (spin rs) (local32 false x y a b)).1

theorem raw_weight (rs : Device) (h : Nulls rs) (pos : 0 < tr (effect rs))
    (x y : BellSetting) (a b : BellOutcome) :
    (raw rs).weight x y a b = tr (spin rs) * vectorBornWeight32 x y a b :=
  congrArg Prod.fst (conditioned_cells rs h pos false x y a b)

theorem raw_chsh (rs : Device) (h : Nulls rs) (pos : 0 < tr (effect rs)) :
    tableCHSHNumerator32 (raw rs) = tr (spin rs) * 80 := by
  rw [← vectorTableCHSH_value32]
  have hs : ∀ x y a b, tableSignedWeight32 (raw rs) x y a b =
      tr (spin rs) * tableSignedWeight32 vectorIntBellTable32 x y a b := by
    intro x y a b
    rw [tableSignedWeight32, tableSignedWeight32, raw_weight rs h pos, Int.mul_left_comm]
    rfl
  simp only [tableCHSHNumerator32, tableCorrelatorNumerator32, hs, Int.mul_add, Int.mul_sub]

/-- One list with positive natural mass cannot fit the conditional cells. -/
theorem no_local_list (rs : Device) (h : Nulls rs) (pos : 0 < tr (effect rs))
    (q : Mixture.Source) (hq : 0 < Mixture.mass q) :
    ¬ ∀ x y a b, tr (spin rs) * (32 * Mixture.cell q x y a b) =
      Mixture.mass q * (raw rs).weight x y a b := by
  intro hfit
  apply Mixture.no_exact_fit q hq
  intro x y a b
  have w := hfit x y a b
  rw [raw_weight rs h pos, Int.mul_left_comm (Mixture.mass q)] at w
  have ht := (calibrated_density rs h pos).1
  exact Int.eq_of_mul_eq_mul_left (by omega : tr (spin rs) ≠ 0) w

theorem splitter_chsh :
    tableCHSHNumerator32 (raw ideal) = 4 * 80 ∧
    tableCHSHNumerator32 (raw attenuated) = 2 * 80 := by
  have h := rate_rival
  have p : 0 < tr (effect ideal) := by rw [← trace_identity, h.2.2.1]; decide
  have q : 0 < tr (effect attenuated) := by rw [← trace_identity, h.2.2.2.1]; decide
  rw [raw_chsh _ h.1 p, raw_chsh _ h.2.1 q, h.2.2.1, h.2.2.2.1]
  exact ⟨rfl,rfl⟩

end MaleyLean.Papers.QuantumEntanglementBoundaryCompatibility.HeraldBell
