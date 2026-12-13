/- Finite herald-ledger readback. Lean 4.28, standard library only. -/
import Std

namespace Admission

abbrev Tag := Fin 4

inductive Slot where
  | lost
  | pending (tag : Tag) (bit : Bool)
  | ready (tag : Tag) (bit : Bool)
  deriving DecidableEq, Repr

inductive Reply where
  | lost | waiting | sent | busy | wrongTag | payload (bit : Bool) | verdict (ok : Bool)
  deriving DecidableEq, Repr

inductive Side where | left | right
  deriving DecidableEq, Repr

structure Core where
  left : Slot
  right : Slot
  deriving DecidableEq, Repr

structure History where
  core : Core
  lateLeft : Bool
  lateRight : Bool
  deriving DecidableEq, Repr

inductive Command where
  | send (wing : Side) (lateRoute : Bool)
  | challenge (wing : Side) (expectedTag : Tag)
  | join
  deriving DecidableEq, Repr

def localSend : Slot → Reply × Slot
  | .lost => (.lost, .lost)
  | .pending j b => (.sent, .ready j b)
  | .ready j b => (.busy, .ready j b)

def query (j : Tag) : Slot → Reply
  | .lost => .lost
  | .pending _ _ => .waiting
  | .ready k b => if k = j then .payload b else .wrongTag

def available : Slot → Option Tag
  | .ready j _ => some j
  | _ => none

def pairBit : Option Tag → Option Tag → Bool
  | some i, some j => decide (i = j)
  | _, _ => false

def receipt (c : Core) := pairBit (available c.left) (available c.right)

def coreStep : Core → Command → Reply × Core
  | c, .send .left _ =>
      let (o, u) := localSend c.left
      (o, { c with left := u })
  | c, .send .right _ =>
      let (o, u) := localSend c.right
      (o, { c with right := u })
  | c, .challenge .left j => (query j c.left, c)
  | c, .challenge .right j => (query j c.right, c)
  | c, .join => (.verdict (receipt c), c)

/-- A delayed path is chosen for a new delivery only. Refusal preserves its predecessor. -/
def step (h : History) (a : Command) : Reply × History :=
  let (o,c) := coreStep h.core a
  let k : History := { h with core := c }
  match a, o with
  | .send .left  d, .sent => (o, { k with lateLeft := d })
  | .send .right d, .sent => (o, { k with lateRight := d })
  | _, _ => (o,k)

theorem step_projects (h : History) (a : Command) :
    ((step h a).1, (step h a).2.core) = coreStep h.core a := by
  unfold step
  cases he : coreStep h.core a with
  | mk o c =>
    cases a with
    | send wing d => cases wing <;> cases o <;> rfl
    | challenge wing j => rfl
    | join => rfl

def replay {S : Type} (next : S → Command → Reply × S) (s : S) :
    List Command → List Reply × S
  | [] => ([],s)
  | a :: w =>
    let z := next s a
    let v := replay next z.2 w
    (z.1 :: v.1,v.2)

theorem words_project (h : History) (w : List Command) :
    ((replay step h w).1, (replay step h w).2.core) = replay coreStep h.core w := by
  induction w generalizing h with
  | nil => rfl
  | cons a w ih =>
    have hs := step_projects h a
    have h₁ := congrArg Prod.fst hs
    have h₂ := congrArg Prod.snd hs
    change (step h a).1 = (coreStep h.core a).1 at h₁
    change (step h a).2.core = (coreStep h.core a).2 at h₂
    have hr := ih (step h a).2
    rw [h₂] at hr
    have r₁ := congrArg Prod.fst hr
    have r₂ := congrArg Prod.snd hr
    simp only [replay] at r₁ r₂ ⊢
    rw [h₁, r₁, r₂]

/-- The send status and a tag challenge after sending characterize an entire slot. -/
theorem slot_identified (u v : Slot)
    (hp : (localSend u).1 = (localSend v).1)
    (hq : ∀ j, query j (localSend u).2 = query j (localSend v).2) : u = v := by
  cases u <;> cases v <;> simp_all [localSend, query]
  all_goals
    rename_i i x j y
    specialize hq i
    by_cases e : j = i
    · subst j
      simp_all
    · simp_all

theorem core_identified (u v : Core)
    (h : ∀ w, (replay coreStep u w).1 = (replay coreStep v w).1) : u = v := by
  have hl : u.left = v.left := by
    apply slot_identified
    · simpa [replay, coreStep] using h [.send .left false]
    · intro j
      have hw := h [.send .left false, .challenge .left j]
      simpa [replay, coreStep] using (List.cons.inj hw).2
  have hr : u.right = v.right := by
    apply slot_identified
    · simpa [replay, coreStep] using h [.send .right false]
    · intro j
      have hw := h [.send .right false, .challenge .right j]
      simpa [replay, coreStep] using (List.cons.inj hw).2
  cases u; cases v; simp_all

theorem metric_erasure_exact (h k : History) :
    (∀ w, (replay step h w).1 = (replay step k w).1) ↔ h.core = k.core := by
  have project (s : History) (w : List Command) :
      (replay step s w).1 = (replay coreStep s.core w).1 :=
    congrArg Prod.fst (words_project s w)
  constructor
  · intro eqw
    apply core_identified
    intro w
    rw [← project h w, ← project k w, eqw w]
  · intro hc w
    rw [project h w, project k w, hc]

theorem rows_separate (i j : Option Tag)
    (hyp : ∀ k, pairBit i k = pairBit j k) : i = j := by
  cases i with
  | none =>
    cases j with
    | none => rfl
    | some b => simpa [pairBit] using hyp (some b)
  | some a =>
    cases j with
    | none => simpa [pairBit] using hyp (some a)
    | some b =>
      have eqb := hyp (some a)
      by_cases e : b = a
      · simp [e]
      · simp [pairBit,e] at eqb

theorem pairBit_symm (i j : Option Tag) : pairBit i j = pairBit j i := by
  cases i <;> cases j <;> simp [pairBit, eq_comm]

/-- The message on each side distinguishes all four available IDs and no-return. -/
theorem exact_simultaneous_messages {L R : Type} (left : Option Tag → L)
    (right : Option Tag → R) (decode : L → R → Bool)
    (honest : ∀ i j, decode (left i) (right j) = pairBit i j) :
    (∀ i j, left i = left j → i = j) ∧
      (∀ i j, right i = right j → i = j) := by
  constructor
  · intro i j e
    apply rows_separate
    intro k
    rw [← honest, ← honest, e]
  · intro i j e
    apply rows_separate
    intro k
    rw [pairBit_symm i k, pairBit_symm j k, ← honest, ← honest, e]

/-- A conjunction of autonomous acceptance predicates has rectangular support. -/
theorem not_one_rectangle :
    ¬ ∃ f g : Option Tag → Bool, ∀ i j, (f i && g j) = pairBit i j := by
  rintro ⟨f,g,h⟩
  have aa := h (some 0) (some 0)
  have bb := h (some 1) (some 1)
  have ab := h (some 0) (some 1)
  simp [pairBit] at aa bb ab
  simp_all

def initial (l r : Tag) (x y : Bool) : History :=
  ⟨⟨.pending l x, .pending r y⟩, false, false⟩

def delivered (l r : Tag) (x y dl dr : Bool) : History :=
  (replay step (initial l r x y) [.send .left dl, .send .right dr]).2

theorem two_routes_execute (l r : Tag) (x y dl dr : Bool) :
    replay step (initial l r x y) [.send .left dl, .send .right dr] =
      ([.sent,.sent], ⟨⟨.ready l x, .ready r y⟩, dl, dr⟩) := rfl

def cutoff (h : History) :=
  receipt h.core && decide (h.lateLeft = h.lateRight)

theorem crossed_routes_separate (j : Tag) (x y : Bool) :
    receipt (delivered j j x y false true).core = true ∧
    cutoff (delivered j j x y false true) = false ∧
    cutoff (delivered j j x y false false) = true := by
  simp [delivered,initial,replay,step,coreStep,localSend,receipt,available,pairBit,cutoff]

end Admission
