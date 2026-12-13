/- Read-only timing interrogation of the finite keyed receiver.
   The old 13 commands, slots, sends, challenges and histories are unchanged.
   false and true stand for the fast and slow routes respectively. -/
import MaleyLean.Papers.QuantumEntanglementBoundaryCompatibility.Admission

open Admission
namespace Cut

abbrev Mask := Bool → Bool → Bool

def readBit (A : Mask) (h : History) : Bool :=
  receipt h.core && A h.lateLeft h.lateRight

/-- Fill a route only where a later send can succeed. -/
def route : Slot → Bool → Bool → Bool
  | .pending .., _, future => future
  | _, stored, _ => stored

/-- A lost slot or incompatible keys kill the whole matrix. For compatible
    keys the matrix is A, a repeated row, a repeated column, or a constant,
    according to which slots are still pending. -/
def residual (A : Mask) (h : History) (u v : Bool) : Bool :=
  pairBit (available (localSend h.core.left).2)
          (available (localSend h.core.right).2) &&
  A (route h.core.left h.lateLeft u) (route h.core.right h.lateRight v)

def same (A : Mask) (h k : History) : Prop :=
  h.core = k.core ∧ ∀ u v, residual A h u v = residual A k u v

/-- A direct implementation of each matrix entry. A repeated send is
    permitted and reports busy. A failed send to a lost slot reports loss. -/
theorem realizes (A : Mask) (h : History) (u v : Bool) :
    readBit A (replay step h [.send .left u, .send .right v]).2 = residual A h u v := by
  rcases h with ⟨⟨l,r⟩,x,y⟩
  cases l <;> cases r <;> rfl

theorem reads_now (A : Mask) (h : History) :
    readBit A h = (receipt h.core && residual A h false false) := by
  rcases h with ⟨⟨l,r⟩,x,y⟩
  cases l <;> cases r <;>
    simp [readBit,receipt,residual,pairBit,available,localSend,route]

/-- A send substitutes the selected value into one port. A refusal has
    no effect because that port was already immaterial. -/
theorem substitute (A : Mask) (h : History) (a : Command) (u v : Bool) :
    residual A (step h a).2 u v =
      match a with
      | .send .left d => residual A h d v
      | .send .right d => residual A h u d
      | _ => residual A h u v := by
  rcases h with ⟨⟨l,r⟩,x,y⟩
  cases a with
  | send i d => cases i <;> cases l <;> cases r <;> rfl
  | challenge i j => cases i <;> rfl
  | join => rfl

theorem step_preserves (A : Mask) (h k : History) (hk : same A h k) (a : Command) :
    (step h a).1 = (step k a).1 ∧ same A (step h a).2 (step k a).2 := by
  have hp : ((step h a).1,(step h a).2.core) = ((step k a).1,(step k a).2.core) := by
    rw [step_projects,step_projects,hk.1]
  have h1 := congrArg Prod.fst hp
  have h2 := congrArg Prod.snd hp
  refine ⟨h1, h2, ?_⟩
  intro u v
  rw [substitute,substitute]
  cases a with
  | send i d => cases i <;> exact hk.2 _ _
  | challenge i j => exact hk.2 _ _
  | join => exact hk.2 _ _

/-- none issues the additional, nonmutating mask read. -/
def trace (A : Mask) (h : History) : List (Option Command) → List Reply
  | [] => []
  | none :: w => .verdict (readBit A h) :: trace A h w
  | some a :: w => (step h a).1 :: trace A (step h a).2 w

theorem words_preserved (A : Mask) (h k : History) (hk : same A h k)
    (w : List (Option Command)) : trace A h w = trace A k w := by
  induction w generalizing h k with
  | nil => rfl
  | cons a w ih =>
    cases a with
    | none =>
      rw [trace,trace,reads_now,reads_now,hk.1,hk.2,ih h k hk]
    | some a =>
      obtain ⟨ho,hs⟩ := step_preserves A h k hk a
      rw [trace,trace,ho,ih _ _ hs]

private theorem old_trace (A : Mask) (h : History) (w : List Command) :
    trace A h (w.map some) = (replay step h w).1 := by
  induction w generalizing h with
  | nil => rfl
  | cons a w ih => simp only [List.map,trace,replay,ih]

theorem exact (A : Mask) (h k : History) :
    (∀ w, trace A h w = trace A k w) ↔ same A h k := by
  constructor
  · intro t
    constructor
    · apply (metric_erasure_exact h k).mp
      intro w
      rw [← old_trace A,← old_trace A,t]
    · intro u v
      rw [← realizes, ← realizes]
      have hw := t [some (.send .left u),some (.send .right v),none]
      exact Reply.verdict.inj (List.cons.inj (List.cons.inj (List.cons.inj hw).2).2).1
  · exact fun hs => words_preserved A h k hs

def diagonal : Mask := fun x y => decide (x = y)

theorem native_clock (h : History) : readBit diagonal h = cutoff h := rfl

def half (d : Bool) : History :=
  (step (initial 0 0 true false) (.send .left d)).2

theorem pending_separator :
    (half false).core = (half true).core ∧
    cutoff (half false) = cutoff (half true) ∧
    trace diagonal (half false) [some (.send .right false), none] = [.sent,.verdict true] ∧
    trace diagonal (half true) [some (.send .right false), none] = [.sent,.verdict false] := by
  exact ⟨rfl,rfl,rfl,rfl⟩

theorem completed_control :
    ∀ w, trace diagonal (delivered 0 0 true false false false) w =
      trace diagonal (delivered 0 0 true false true true) w := by
  apply (Cut.exact _ _ _).mpr
  exact ⟨rfl, fun _ _ => rfl⟩


end Cut
