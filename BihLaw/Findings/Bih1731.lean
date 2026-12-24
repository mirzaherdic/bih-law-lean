import BihLaw.Defeasible

/-!
# BIH-1731 (rejected): using another person's travel document at the border, 300–500 KM (travel documents law čl. 25b st. 1 tač. 1) vs 100–500 KM (border control law čl. 80 st. 3)

* State Zakon o putnim ispravama Bosne i Hercegovine (Službeni glasnik BiH 4/97 to 60/13) čl. 25b st. 1 tač. 1: "Novčanom kaznom od 300 KM do
  500 KM kaznit će se za prekršaj: … Ko svoju putnu ispravu da drugome da se njome posluži ili se tuđom putnom ispravom posluži kao svojom
  (član 23.);"
* State Zakon o graničnoj kontroli (Službeni glasnik BiH 7/25) čl. 80 st. 3: "Novčanom kaznom u iznosu od 100,00 KM do 500,00 KM kaznit će se za
  prekršaj fizičko lice ako pređe ili pokuša preći državnu granicu bez važeće putne isprave izdate na njegovo ime (član 9. stav (2))."

Formalized in MH-1270.

**Why the finding is rejected.** The two articles punish breaches of different rules. The travel documents law protects the document: "Putnu ispravu
smije upotrebljavati samo lice na čije ime je izdata" (čl. 8 st. 1), wherever it is used. The border control law protects the border: it "može se
prelaziti samo … s važećim putnim ispravama" (čl. 9 st. 2), whatever the person does instead. Each can be broken without the other: at a bank counter
with a brother's passport (`elsewhere`), or at the border with none (`noDocument`). Who crosses on a relative's passport breaks both: two misdemeanours
by one act (docs/method/conflicts.md, "Two points that punish breaches of different rules"). State Zakon o prekršajima (41/07 to 65/20) čl. 21 st. 1:
"Ukoliko okrivljeni, jednom ili sa više radnji, počini više prekršaja, novčana kazna bit će utvrđena za svaki pojedini prekršaj, a onda će se izreći
jedinstvena novčana kazna …"; st. 2: it "mora biti veća od svake pojedine utvrđene novčane kazne, ali ne smije preći zbir utvrđenih novčanih kazni".
Each range bounds its own fine (`not_genuine`, `honours_all`).

**If a court held them to be one misdemeanour**, 150 KM would be allowed by one and below the floor of the other. But the conditions cross, so
*specialis* is silent, and the later border control law prevails (`settled_if_one`, `not_genuine_if_one`): no defect on that reading either. BIH-1730
differs in both respects: the travel documents law has no rule of its own there, and its item is strictly narrower.

The limb 'da drugome' concerns the holder, not the person who crosses, and is left out. The exceptions of the border control law (čl. 2 st. 2, čl. 9
st. 6) only take cases out of it and are left out: the theorems say that nothing collides, or that the pair is settled, without them.
-/

namespace BihLaw.Findings.Bih1731

open BihLaw

/-- What a person does. -/
structure Case where
  crossesOrAttempts : Bool
  /-- has a valid travel document in their own name for the crossing -/
  ownValidDocument : Bool
  /-- uses another person's travel document as their own -/
  usesOthers : Bool
  deriving DecidableEq, Repr

/-- The court's decision, in KM. -/
structure Decision where
  /-- fixed for the misdemeanour of the travel documents law -/
  travel : Nat
  /-- fixed for the misdemeanour of the border control law -/
  border : Nat
  /-- the single fine imposed (state Zakon o prekršajima čl. 21) -/
  single : Nat
  deriving DecidableEq, Repr

def travelSrc : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o putnim ispravama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 4/97, 1/99, 9/99, 27/00, 32/00, 19/01, 47/04, 53/07, 15/08, 33/08, 39/08, 60/13",
    article := "čl. 25b st. 1 tač. 1" }

def borderSrc : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o graničnoj kontroli", gazette := "Službeni glasnik BiH 7/25", article := "čl. 80 st. 3" }

/-- Travel documents law čl. 25b st. 1 tač. 1 (quoted above; inserted by 47/04 čl. 13, published 27. 10. 2004). Condition: uses another's document as their own. Compliant: the fine fixed for this misdemeanour is 300 to 500 KM. -/
def travelFine : Norm Case Decision :=
  { source := travelSrc
    enacted := 20041104
    scope := fun s => s.usesOthers = true
    deontic := .duty fun _ d => 300 ≤ d.travel ∧ d.travel ≤ 500 }

/-- Border control law čl. 80 st. 3 (quoted above). Conditions: crosses or attempts to cross, without a valid document in their own name.
Compliant: the fine fixed for this misdemeanour is 100 to 500 KM. The leave to fix any amount in the range is `every_pair_joins`. -/
def borderFine : Norm Case Decision :=
  { source := borderSrc
    enacted := 20250222
    scope := fun s => s.crossesOrAttempts = true ∧ s.ownValidDocument = false
    deontic := .duty fun _ d => 100 ≤ d.border ∧ d.border ≤ 500 }

/-- čl. 21 st. 2: the single fine is higher than each fine fixed and not above their sum. -/
def Decision.concurrence (d : Decision) : Prop :=
  d.travel < d.single ∧ d.border < d.single ∧ d.single ≤ d.travel + d.border

/-- 300 KM for the use of the document, 150 KM for the crossing, 400 KM imposed. -/
def lawful : Decision := { travel := 300, border := 150, single := 400 }

theorem honours_all :
    (300 ≤ lawful.travel ∧ lawful.travel ≤ 500) ∧ (100 ≤ lawful.border ∧ lawful.border ≤ 500) ∧ lawful.concurrence := by
  simp [lawful, Decision.concurrence]

/-- Whatever fine each range allows for its own misdemeanour, a single fine meets the rule on concurrence. -/
theorem every_pair_joins (t b : Nat) (ht : 300 ≤ t) (hb : 100 ≤ b) :
    ∃ d : Decision, d.travel = t ∧ d.border = b ∧ d.concurrence :=
  ⟨⟨t, b, t + b⟩, rfl, rfl, show t < t + b by omega, show b < t + b by omega, Nat.le_refl _⟩

theorem no_collision (s : Case) : ¬ Collide travelFine borderFine s :=
  fun ⟨_, _, h⟩ => h lawful ⟨honours_all.1, honours_all.2.1⟩

/-- **The rejection**: two misdemeanours by one act, a fine for each in its own range. -/
theorem not_genuine : ¬ GenuineConflict travelFine borderFine :=
  fun ⟨s, h, _⟩ => no_collision s h

/-! ## The two rules are different -/

/-- A brother's passport shown at a bank counter. -/
def elsewhere : Case := { crossesOrAttempts := false, ownValidDocument := true, usesOthers := true }

/-- At the border with no document at all. -/
def noDocument : Case := { crossesOrAttempts := true, ownValidDocument := false, usesOthers := false }

theorem each_without_the_other :
    (travelFine.scope elsewhere ∧ ¬ borderFine.scope elsewhere) ∧ (borderFine.scope noDocument ∧ ¬ travelFine.scope noDocument) :=
  ⟨⟨rfl, fun h => Bool.noConfusion h.1⟩, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h⟩

/-! ## Were they one misdemeanour -/

/-- One amount bound by the range of the travel documents law. -/
def travelIfOne : Norm Case Nat :=
  { source := travelSrc
    enacted := 20041104
    scope := travelFine.scope
    deontic := .duty fun _ c => 300 ≤ c ∧ c ≤ 500 }

/-- The border control law, leaving the court every amount in its range. -/
def borderIfOne : Norm Case Nat :=
  { source := borderSrc
    enacted := 20250222
    scope := borderFine.scope
    deontic := .permission fun _ c => 100 ≤ c ∧ c ≤ 500 }

/-- Crossing on a relative's passport. -/
def relative : Case := { crossesOrAttempts := true, ownValidDocument := false, usesOthers := true }

/-- 150 KM would then divide them. -/
theorem collide_if_one : Collide borderIfOne travelIfOne relative :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl, 150, ⟨by decide, by decide⟩,
    fun h => absurd h.1 (by decide)⟩

/-- But the conditions cross, and the later law prevails. -/
theorem settled_if_one : Settled borderIfOne travelIfOne := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by simp [borderIfOne, borderSrc, travelIfOne, travelSrc], show 0 < 20041104 by decide,
    show 20041104 < 20250222 by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact each_without_the_other.1.2 (hp.2.2.1 elsewhere rfl)
  | posterior => exact absurd hp.2.2.2.2 (show ¬ 20250222 < 20041104 by decide)
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨_, h, _⟩ | h
    · exact absurd h (by simp [Rank.Above, borderIfOne, borderSrc, travelIfOne, travelSrc])
    · cases h
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

/-- No genuine conflict on that reading either. -/
theorem not_genuine_if_one : ¬ GenuineConflict borderIfOne travelIfOne :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled_if_one) h

end BihLaw.Findings.Bih1731
