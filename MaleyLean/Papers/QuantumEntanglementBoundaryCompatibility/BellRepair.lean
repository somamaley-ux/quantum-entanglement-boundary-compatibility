/- Bell continuation and record tests. Lean 4.28.0, standard library only.
   Independent supplement; does not import an AASC axiom or the July Bell package.
   All actions, tests, and permissions are specified before a presentation is tested.
   The model of labelled steps below is deterministic on fully specified histories.
   Traced refusals terminate; a rejected branch admitting future tests should instead
   be encoded as a returned labelled successor. -/
import Std

namespace BellRepair

universe u v w x y z

/-- A test records refusals, every accepted step label, and a terminal observation.
    A label may itself encode a measured outcome, an erasure or an entire record. -/
inductive Trace (Failure : Type u) (Label : Type v) (Value : Type w) where
  | refused (reason : Failure)
  | terminal (value : Option Value)
  | result (label : Label) (later : Trace Failure Label Value)

structure Practice (State : Type u) (Action : Type v) (Test : Type w)
    (Failure : Type x) (Label : Type y) (Value : Type z) where
  step : Action → State → Except Failure (Label × State)
  read : Test → State → Value

namespace Practice

variable {S A T E L V : Type} (p : Practice S A T E L V)

/-- With no terminal test, termination itself is recorded. -/
def observe : List A → Option T → S → Trace E L V
  | [], test, s => .terminal (test.map (fun t => p.read t s))
  | a :: rest, test, s =>
    match p.step a s with
    | .error e => .refused e
    | .ok (b, s') => .result b (observe rest test s')

/-- The declared test family can retain fewer than all named action words. -/
abbrev Family (A T : Type) := List A → Option T → Prop

def same (W : Family A T) (s t : S) : Prop :=
  ∀ word probe, W word probe → p.observe word probe s = p.observe word probe t

def tests (W : Family A T) : Setoid S where
  r := p.same W
  iseqv := ⟨fun _ _ _ _ => rfl,
    fun h word probe admitted => (h word probe admitted).symm,
    fun h k word probe admitted => (h word probe admitted).trans (k word probe admitted)⟩

def queryClass (W : Family A T) (s : S) : Quotient (p.tests W) :=
  Quotient.mk _ s

/-- The licence applies to this one named action. Its bare attempt is tested
    and each already-admitted future probe remains a test after prefixing it. -/
structure PrefixLicensed (W : Family A T) (a : A) : Prop where
  attempt : W [a] none
  future : ∀ w t, W w t → W (a :: w) t

def lowered (W : Family A T) (a : A) (s : S) : Except E (L × Quotient (p.tests W)) :=
  match p.step a s with
  | .error e => .error e
  | .ok (b, s') => .ok (b, p.queryClass W s')

/-- Congruence is proved from transcript agreement by prefixing; equality of
    nominal readouts or of the unlabelled successor does not suffice. -/
theorem prefix_preserves (W : Family A T) (a : A) (permit : PrefixLicensed W a)
    {s t : S} (h : p.same W s t) : p.lowered W a s = p.lowered W a t := by
  have first := h [a] none permit.attempt
  cases hs : p.step a s with
  | error es =>
    cases ht : p.step a t with
    | error et =>
      have eq : es = et := by simpa [observe, hs, ht] using first
      simp [lowered, hs, ht, eq]
    | ok rt => rcases rt with ⟨rt, t'⟩; simp [observe, hs, ht] at first
  | ok rs =>
    rcases rs with ⟨ls,s'⟩
    cases ht : p.step a t with
    | error et => simp [observe, hs, ht] at first
    | ok rt =>
      rcases rt with ⟨lt,t'⟩
      have labels : ls = lt := by simpa [observe, hs, ht] using first
      have later : p.same W s' t' := by
        intro w o hw
        have e := h (a :: w) o (permit.future w o hw)
        simp [observe, hs, ht, labels] at e
        exact e
      have eq : p.queryClass W s' = p.queryClass W t' := Quotient.sound later
      simp [lowered, hs, ht, labels, eq]

/-- The induced partial labelled step is an actual function on the quotient. -/
def stepOnClasses (W : Family A T) (a : A) (permit : PrefixLicensed W a) :
    Quotient (p.tests W) → Except E (L × Quotient (p.tests W)) :=
  Quotient.lift (p.lowered W a) (fun _ _ h => p.prefix_preserves W a permit h)

theorem stepOnClasses_spec (W : Family A T) (a : A) (permit : PrefixLicensed W a)
    (s : S) : p.stepOnClasses W a permit (p.queryClass W s) = p.lowered W a s := rfl

/-- An expanded test family projects onto the original reachable classes. -/
def forgetTests {W W' : Family A T} (extension : ∀ w o, W w o → W' w o) :
    Quotient (p.tests W') → Quotient (p.tests W) :=
  Quotient.lift (p.queryClass W) (fun _ _ h =>
    Quotient.sound (fun w o pre => h w o (extension w o pre)))

theorem forgetTests_onto {W W' : Family A T} (e : ∀ w o, W w o → W' w o) :
    ∀ c, ∃ c', p.forgetTests e c' = c := by
  intro c
  exact Quotient.inductionOn c (fun s => ⟨p.queryClass W' s, rfl⟩)

/-- A conservative extension introduces no distinctions exactly when every
    enlarged-family test is already constant on each old class. -/
theorem forgetTests_injective_iff {W W' : Family A T} (e : ∀ w o, W w o → W' w o) :
    (∀ c d, p.forgetTests e c = p.forgetTests e d → c = d) ↔
    (∀ s t, p.same W s t → p.same W' s t) := by
  constructor
  · intro hin s t h
    have a : p.queryClass W s = p.queryClass W t := Quotient.sound h
    have b := hin (p.queryClass W' s) (p.queryClass W' t) a
    exact Quotient.exact b
  · intro h c d
    refine Quotient.inductionOn₂ c d ?_
    intro s t heq
    apply Quotient.sound
    apply h
    exact Quotient.exact (show p.queryClass W s = p.queryClass W t from heq)

end Practice

/-- Exact joint domain and output descent. Here an input can be a *pair*
    of independently represented local records plus a proposed correspondence. -/
theorem partial_descends_iff {X Y : Type} (r : Setoid X) (F : X → Option Y) :
    (∃ g : Quotient r → Option Y, ∀ s, g (Quotient.mk r s) = F s) ↔
    (∀ s t, r.r s t → ((F s).isSome = (F t).isSome ∧
      ∀ y z, F s = some y → F t = some z → y = z)) := by
  constructor
  · rintro ⟨g,hg⟩ s t hst
    have h : F s = F t := (hg s).symm.trans
      ((congrArg g (Quotient.sound hst)).trans (hg t))
    refine ⟨congrArg Option.isSome h, ?_⟩
    intro y z hy hz
    exact Option.some.inj (hy.symm.trans (h.trans hz))
  · intro h
    have respected : ∀ s t, r.r s t → F s = F t := by
      intro s t hst
      have hd := (h s t hst).1
      have hv := (h s t hst).2
      cases hs : F s with
      | none =>
        cases ht : F t with
        | none => rfl
        | some _ => simp [hs,ht] at hd
      | some y =>
        cases ht : F t with
        | none => simp [hs,ht] at hd
        | some z => exact congrArg some (hv y z hs ht)
    exact ⟨Quotient.lift F respected, fun _ => rfl⟩

inductive Reach {S : Type} (r : S → S → Prop) : S → S → Prop where
  | refl (s) : Reach r s s
  | step {a b c} : Reach r a b → r b c → Reach r a c

namespace Reach
theorem trans {S : Type} {r : S → S → Prop} {x y z : S}
    (h : Reach r x y) (k : Reach r y z) : Reach r x z := by
  induction k with
  | refl => exact h
  | step _ edge ih => exact .step ih edge

theorem liftPath {S : Type} {r k : S → S → Prop}
    (sound : ∀ x y, r x y → Reach k x y) {x y : S}
    (h : Reach r x y) : Reach k x y := by
  induction h with
  | refl => exact .refl _
  | step _ edge ih => exact ih.trans (sound _ _ edge)
end Reach

/-- Given the mandatory lower inclusion, the exact extra proof obligation is
    a reference execution certificate for every admitted candidate edge. -/
theorem exact_reach_iff_edge_replay {S : Type} (m r : S → S → Prop)
    (includes : ∀ x y, m x y → r x y) :
    (∀ x y, Reach r x y ↔ Reach m x y) ↔
    (∀ x y, r x y → Reach m x y) := by
  constructor
  · exact fun h x y edge => (h x y).mp (.step (.refl _) edge)
  · intro replay x y
    exact ⟨Reach.liftPath replay,
      Reach.liftPath (fun a b edge => .step (.refl a) (includes a b edge))⟩

/-- Tests alone give no upper bound on raw reach. Each licensed mandatory use
    has a mandatory support edge, hence a one-step witness for any extension. -/
def Use {S Q : Type} (m : S → S → Prop) (support : Q → S → S → Prop)
    (r : S → S → Prop) (q : Q) := ∃ a b, m a b ∧ support q a b ∧ Reach r a b

theorem every_mandatory_use_survives {S Q : Type} (m : S → S → Prop)
    (support : Q → S → S → Prop) (inh : ∀ q, ∃ a b, m a b ∧ support q a b)
    (r : S → S → Prop) (includes : ∀ a b, m a b → r a b) :
    ∀ q, Use m support r q := by
  intro q
  obtain ⟨a,b,hm,hs⟩ := inh q
  exact ⟨a,b,hm,hs,.step (.refl a) (includes a b hm)⟩


namespace FreshProbe

/-- A trusted read gives the first bit. A newly warranted action reveals the
    second bit. This is an extension of the observational vocabulary. -/
def port : Practice (Bool × Bool) Unit Unit Unit Unit Bool where
  step := fun _ s => .ok ((), (s.2,s.2))
  read := fun _ s => s.1

def before : Practice.Family Unit Unit := fun word _ => word = []
def after : Practice.Family Unit Unit := fun _ _ => True

theorem new_test_strictly_refines :
    port.same before (false,false) (false,true) ∧
    ¬ port.same after (false,false) (false,true) := by
  constructor
  · intro w pr allowed
    change w = [] at allowed
    subst w
    cases pr <;> rfl
  · intro h
    have bad := h [()] (some ()) True.intro
    cases bad

end FreshProbe

namespace Dictionary

/-- The reference executor and its primitive names are fixed independently of
    the candidate to be checked. Only actual executions generate edges. -/
def exec {A S : Type} (step : A → S → Option S) : List A → S → Option S
  | [], s => some s
  | a :: as, s => (step a s).bind (exec step as)

def edge {A S : Type} (step : A → S → Option S) (s t : S) : Prop :=
  ∃ a, step a s = some t

theorem successful_word_has_reference_path {A S : Type}
    (step : A → S → Option S) (w : List A) {s t : S}
    (ok : exec step w s = some t) : Reach (edge step) s t := by
  induction w generalizing s with
  | nil =>
    have eq : s = t := Option.some.inj ok
    cases eq
    exact .refl _
  | cons a rest ih =>
    cases h : step a s with
    | none => simp [exec, h] at ok
    | some u =>
      have tail : exec step rest u = some t := by simpa [exec,h] using ok
      exact (Reach.step (Reach.refl _) (show edge step s u from ⟨a,h⟩)).trans (ih tail)

/-- A successful candidate step can have a new *name*. If a predeclared
    translator exhibits the same endpoints by means of a reference word,
    it adds no raw reach. The canonical generator is assumed available. -/
theorem verified_dictionary_exact {S A C : Type}
    (reference : A → S → Option S) (candidate : C → S → Option S)
    (translate : C → List A)
    (replays : ∀ c s t, candidate c s = some t → exec reference (translate c) s = some t)
    (includes : ∀ s t, edge reference s t → edge candidate s t) :
    ∀ s t, Reach (edge candidate) s t ↔ Reach (edge reference) s t := by
  apply (exact_reach_iff_edge_replay (edge reference) (edge candidate) includes).mpr
  rintro s t ⟨c,h⟩
  exact successful_word_has_reference_path _ _ (replays c s t h)

/-- A concrete forward-only protocol. The extra named shortcut is verified
    by its two-command implementation; reverse progress has no such trace. -/
inductive Stage where | initial | middle | final deriving DecidableEq
inductive Cmd where | first | second | both deriving DecidableEq

def reference : Bool → Stage → Option Stage
  | false, .initial => some .middle
  | true, .middle => some .final
  | _, _ => none

def upgraded : Cmd → Stage → Option Stage
  | .first, s => reference false s
  | .second, s => reference true s
  | .both, .initial => some .final
  | .both, _ => none

def translate : Cmd → List Bool
  | .first => [false]
  | .second => [true]
  | .both => [false,true]

theorem verified_shortcut :
    ∀ s t, Reach (edge upgraded) s t ↔ Reach (edge reference) s t := by
  apply verified_dictionary_exact reference upgraded translate
  · intro c s t h
    cases c <;> cases s <;> cases t <;> first | rfl | contradiction
  · rintro s t ⟨a,h⟩
    cases a with
    | false => exact ⟨.first,h⟩
    | true => exact ⟨.second,h⟩

theorem no_reverse_word (word : List Bool) :
    exec reference word .final ≠ some .initial := by
  cases word with
  | nil => decide
  | cons a as => cases a <;> simp [exec,reference]

end Dictionary

namespace TwoState

def onlyLoop (a b : Bool) : Prop := a = b
def anyStep (_ _ : Bool) : Prop := True

inductive Query where
  | report | reuseFirst | reuseSecond

def endpoint : Query → Bool
  | .report | .reuseFirst => false
  | .reuseSecond => true

def support (q : Query) (a b : Bool) : Prop := a = endpoint q ∧ b = endpoint q

private theorem inhab (q : Query) : ∃ a b, onlyLoop a b ∧ support q a b :=
  ⟨endpoint q, endpoint q, rfl, rfl, rfl⟩

theorem loopReach {a b : Bool} (h : Reach onlyLoop a b) : a = b := by
  induction h with
  | refl => rfl
  | step _ edge ih => exact ih.trans edge

/-- The active states themselves are queried; the separating cross-edge is
    invisible to all mandatory positive uses, but visible to raw reach. -/
theorem finite_gap :
    (∀ a, anyStep a a) ∧ (∀ a b c, anyStep a b → anyStep b c → anyStep a c) ∧
    (∀ a b, onlyLoop a b → anyStep a b) ∧
    (∀ q, Use onlyLoop support onlyLoop q ∧ Use onlyLoop support anyStep q) ∧
    (¬ Reach onlyLoop false true) ∧ Reach anyStep false true := by
  refine ⟨fun _ => True.intro, fun _ _ _ _ _ => True.intro,
    fun _ _ _ => True.intro, ?_, ?_, .step (.refl false) True.intro⟩
  · intro q
    exact ⟨every_mandatory_use_survives _ _ inhab _ (fun _ _ h => h) q,
      every_mandatory_use_survives _ _ inhab _ (fun _ _ _ => True.intro) q⟩
  · intro h
    cases loopReach h

end TwoState

/-- A finite complete local instrument with rational weights written over a
    common positive denominator. Its input is the local history only. Output
    histories encode all branches, including rejection and failure. -/
structure LocalInstrument (H H' : Type) where
  denominator : Nat
  positive : 0 < denominator
  branches : H → List (H' × Nat)
  complete : ∀ h, ((branches h).map Prod.snd).sum = denominator

/-- Each row carries local history, remote history, and unnormalized mass. -/
structure Row (H B : Type) where
  localHistory : H
  remoteHistory : B
  mass : Nat

def expandRow {H H' B : Type} (op : LocalInstrument H H') (r : Row H B) :
    List (Row H' B) :=
  (op.branches r.localHistory).map
    (fun ⟨h', n⟩ => ⟨h',r.remoteHistory,r.mass * n⟩)

def applyLocal {H H' B : Type} (op : LocalInstrument H H') (rows : List (Row H B)) :
    List (Row H' B) := rows.flatMap (expandRow op)

def remoteScore {H B : Type} (test : B → Nat) (rows : List (Row H B)) : Nat :=
  (rows.map (fun r => r.mass * test r.remoteHistory)).sum

private theorem weighted_branches {U : Type} (xs : List (U × Nat)) (x y : Nat) :
    (xs.map (fun k => (x * k.2) * y)).sum = x * (xs.map Prod.snd).sum * y := by
  induction xs with
  | nil => simp
  | cons a rest ih => simp [ih, Nat.mul_add, Nat.add_mul]

theorem expandRow_score {H H' B : Type} (op : LocalInstrument H H') (test : B → Nat)
    (r : Row H B) : remoteScore test (expandRow op r) =
        op.denominator * (r.mass * test r.remoteHistory) := by
  simp only [expandRow, remoteScore, List.map_map]
  change ((op.branches r.localHistory).map (fun k => (r.mass * k.2) * test r.remoteHistory)).sum = _
  rw [weighted_branches, op.complete]
  ac_rfl

/-- For every remote test (in particular every indicator) the complete local
    operation multiplies scores and total by the same positive denominator.
    The empirical normalized remote law is therefore preserved. -/
theorem complete_named_local_step {H H' B : Type} (op : LocalInstrument H H')
    (test : B → Nat) (rows : List (Row H B)) :
    remoteScore test (applyLocal op rows) = op.denominator * remoteScore test rows := by
  induction rows with
  | nil => simp [applyLocal, remoteScore]
  | cons r rest ih =>
    have add : ∀ (l m : List (Row H' B)),
        remoteScore test (l ++ m) = remoteScore test l + remoteScore test m := by
      intro _ _
      simp [remoteScore]
    change remoteScore test (expandRow op r ++ applyLocal op rest) = _
    rw [add, expandRow_score, ih]
    simp [remoteScore, Nat.mul_add]

/-- A named, finite protocol. Histories may contain all earlier local outcomes
    and each later kernel can depend on those histories. No discarded branch. -/
inductive LocalProtocol : Type → Type → Type 1 where
  | done {H} : LocalProtocol H H
  | thenDo {H M K} (first : LocalInstrument H M) (later : LocalProtocol M K) :
      LocalProtocol H K

namespace LocalProtocol

def factor {H K : Type} : LocalProtocol H K → Nat
  | .done => 1
  | .thenDo first later => later.factor * first.denominator

theorem factor_pos {H K : Type} (p : LocalProtocol H K) : 0 < p.factor := by
  induction p with
  | done => simp [factor]
  | thenDo first _ ih => exact Nat.mul_pos ih first.positive

def run {H K B : Type} : LocalProtocol H K → List (Row H B) → List (Row K B)
  | .done, rows => rows
  | .thenDo first later, rows => later.run (applyLocal first rows)

/-- A protocol of independently specified complete local operations preserves
    each normalized remote record on a genuinely fixed trial population. -/
theorem preserves_named_remote_record {H K B : Type} (p : LocalProtocol H K)
    (f : B → Nat) (rows : List (Row H B)) :
    remoteScore f (p.run rows) = p.factor * remoteScore f rows := by
  induction p with
  | done => simp [run,factor]
  | thenDo first later ih =>
    change remoteScore f (later.run _) = (later.factor * first.denominator) * _
    rw [ih, complete_named_local_step]
    exact (Nat.mul_assoc _ _ _).symm

/-- Cross-products avoid division; for positive input mass this is the equality
    of the normalized scores (and thus of each remote event probability). -/
theorem normalized_score_eq {H K B : Type} (p : LocalProtocol H K)
    (f : B → Nat) (rows : List (Row H B)) :
    remoteScore f (p.run rows) * remoteScore (fun _ => 1) rows =
      remoteScore f rows * remoteScore (fun _ => 1) (p.run rows) := by
  rw [preserves_named_remote_record, preserves_named_remote_record]
  ac_rfl

end LocalProtocol

/-- Same fixed fair common bit at both wings. Conditioning on the local
    success branch changes the distant *conditional* frequency. -/
private def sameSharedBitRows : List (Row Bool Bool) :=
  [⟨false,false,1⟩, ⟨true,true,1⟩]

theorem conditioning_changes_remote_subensemble :
    remoteScore (fun b : Bool => if b then 1 else 0) sameSharedBitRows = 1 ∧
    remoteScore (fun _ => 1) sameSharedBitRows = 2 ∧
    remoteScore (fun b : Bool => if b then 1 else 0)
      (sameSharedBitRows.filter Row.localHistory) = 1 ∧
    remoteScore (fun _ => 1) (sameSharedBitRows.filter Row.localHistory) = 1 := by decide

end BellRepair
