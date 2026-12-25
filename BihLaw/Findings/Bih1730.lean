import BihLaw.Defeasible

/-!
# BIH-1730: crossing the border with an invalid travel document, 100–400 KM (travel documents law čl. 25a st. 1 tač. 1) vs 100–500 KM (border control law čl. 80 st. 3)

* State Zakon o putnim ispravama Bosne i Hercegovine (Službeni glasnik BiH 4/97 to 60/13) čl. 25a st. 1 tač. 1: "Novčanom kaznom u iznosu od
  100 KM do 400 KM kaznit će se za prekršaj. … Ko pređe ili pokuša da pređe preko granice Bosne i Hercegovine s nevažećom putnom ispravom."
* State Zakon o graničnoj kontroli (Službeni glasnik BiH 7/25) čl. 80 st. 3: "Novčanom kaznom u iznosu od 100,00 KM do 500,00 KM kaznit će se za
  prekršaj fizičko lice ako pređe ili pokuša preći državnu granicu bez važeće putne isprave izdate na njegovo ime (član 9. stav (2))."

Formalized in MH-1270.

**One misdemeanour.** The travel documents law has no other article that says with which document the border is crossed, and its item cites none: what
it punishes is the crossing without a valid document, which čl. 9 st. 2 of the border control law forbids ("Državna granica može se prelaziti samo …
s važećim putnim ispravama"). The same act of the same person against the same rule, described twice (docs/method/conflicts.md, "Two fine ranges for
one act"). Both laws are the State's, so nothing separates them by the body that enacted them. If they were two misdemeanours, state Zakon o
prekršajima čl. 21 would have a fine fixed for each (`no_collision_if_two`).

**Priority.** *Specialis* points to the travel documents law: whoever crosses on an invalid document crosses without a valid one, while čl. 80 st. 3
also covers a person with no document and one with another person's. *Posterior* points to the border control law: item 1 is of 33/08 (čl. 16;
published 22. 4. 2008, in force 30. 4. 2008), the other of 7/25 (published 14. 2. 2025, in force 22. 2. 2025). Čl. 83 of 7/25 repeals only the earlier
border control law; neither law has a clause on the other.

**Modelling choices.**
* The document is the one the person relies on to cross. A person who shows an expired passport and carries another valid document is not counted as
  crossing 'with an invalid document'. If they were, the conditions would cross and the later law would prevail (`settled_if_other_document`).
* A range bounds the court or the officer and leaves them the amounts within it (BIH-0096, BIH-1688): the clash is between the leave to go to
  500 KM and the ceiling of 400 KM. A fine of 100 to 400 KM meets both (`overlap`). The amount used is above a ceiling, so mitigation does not reach it.
* Border control law čl. 9 st. 6 (approvals to cross 'izvan utvrđenog načina prelaska') and čl. 2 st. 2 (no sanction for illegal entry of persons
  seeking asylum and refugees) are exceptions to čl. 80 st. 3. Čl. 9 st. 4 (force majeure: 'bilo kad i na bilo kojem mjestu') lifts the time and
  the place, not the document.
-/

namespace BihLaw.Findings.Bih1730

open BihLaw

/-- The travel document on which a person relies to cross. -/
inductive Document where
  | none
  /-- a travel document of Bosnia and Herzegovina issued in their name, but expired or declared invalid -/
  | ownInvalid
  /-- an invalid document that the travel documents law does not regulate, such as an expired foreign passport -/
  | foreignInvalid
  | ownValid
  | othersPerson
  deriving DecidableEq, Repr

/-- A natural person at the state border. -/
structure Crossing where
  crossesOrAttempts : Bool
  document : Document
  /-- carries, unshown, another document that is valid and in their name -/
  otherValid : Bool
  /-- has an approval under the border control law (čl. 9 st. 6) -/
  approval : Bool
  /-- seeks asylum or is a refugee (border control law čl. 2 st. 2) -/
  asylum : Bool
  deriving DecidableEq, Repr

def borderSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o graničnoj kontroli", gazette := "Službeni glasnik BiH 7/25", article }

/-- Border control law čl. 80 st. 3 (quoted above). Conditions encoded: crosses or attempts to cross; not on a valid document in their own name.
Exceptions: čl. 9 st. 6 and čl. 2 st. 2. Allowed: a fine of 100 to 500 KM. -/
def borderFine : Norm Crossing Nat :=
  { source := borderSrc "čl. 80 st. 3"
    enacted := 20250222
    scope := fun s => s.crossesOrAttempts = true ∧ s.document ≠ .ownValid
    exceptions :=
      [{ source := borderSrc "čl. 9 st. 6", holds := fun s => s.approval = true },
       { source := borderSrc "čl. 2 st. 2", holds := fun s => s.asylum = true }]
    deontic := .permission fun _ c => 100 ≤ c ∧ c ≤ 500 }

/-- Travel documents law čl. 25a st. 1 tač. 1 (quoted above). Conditions encoded: crosses or attempts to cross; on an invalid travel document,
which is one of those the law regulates (čl. 1: "vrste i oblik putnih isprava Bosne i Hercegovine"; čl. 4; added in the cross-check, MH-1533).
Compliant: a fine of 100 to 400 KM. -/
def travelFine : Norm Crossing Nat :=
  { source :=
      { jurisdiction := .state, rank := .law, act := "Zakon o putnim ispravama Bosne i Hercegovine",
        gazette := "Službeni glasnik BiH 4/97, 1/99, 9/99, 27/00, 32/00, 19/01, 47/04, 53/07, 15/08, 33/08, 39/08, 60/13",
        article := "čl. 25a st. 1 tač. 1" }
    enacted := 20080430
    scope := fun s => s.crossesOrAttempts = true ∧ s.document = .ownInvalid
    deontic := .duty fun _ c => 100 ≤ c ∧ c ≤ 400 }

/-- A traveller shows an expired passport at a border crossing. -/
def expired : Crossing :=
  { crossesOrAttempts := true, document := .ownInvalid, otherValid := false, approval := false, asylum := false }

theorem border_applies : borderFine.applies expired := by
  refine ⟨⟨rfl, by decide⟩, ?_⟩
  intro e he
  simp only [borderFine, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl <;> exact Bool.noConfusion

theorem collide : Collide borderFine travelFine expired :=
  ⟨border_applies, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, 450, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩

/-- *Lex specialis* points to the travel documents law; a person with no document is under the other alone. -/
theorem travel_special : PrevailsBy .specialis travelFine borderFine :=
  ⟨rfl, rfl, fun t h => ⟨h.1, by rw [h.2]; decide⟩, { expired with document := .none }, ⟨rfl, by decide⟩, fun h => nomatch h.2⟩

/-- *Lex posterior* points to the border control law. -/
theorem border_later : PrevailsBy .posterior borderFine travelFine :=
  ⟨rfl, rfl, by simp [borderFine, borderSrc, travelFine], show 0 < 20080430 by decide, show 20080430 < 20250222 by decide⟩

/-- **BIH-1730.** The witness in words: a traveller tries to cross on an expired passport. They cross without a valid document (čl. 80 st. 3) and
with an invalid one (čl. 25a). A fine of 450 KM is within the first range and above the ceiling of the second. The earlier law is the special one and
the later the general one, so nothing settles the pair. -/
theorem conflict : GenuineConflict borderFine travelFine :=
  have h := unsettled_specialis_posterior travel_special border_later
  ⟨expired, collide, h.2, h.1⟩

/-- Read as duties only, both ranges are met by a fine in the overlap. -/
theorem overlap : (100 ≤ 300 ∧ 300 ≤ 500) ∧ (100 ≤ 300 ∧ 300 ≤ 400) := by decide

/-! ## Readings not taken -/

/-- Čl. 80 st. 3, if a valid document in the pocket were enough to escape it. -/
def borderFineCarried : Norm Crossing Nat :=
  { borderFine with scope := fun s => borderFine.scope s ∧ s.otherValid = false }

/-- Then the conditions cross, and the later law alone decides: no defect. -/
theorem settled_if_other_document : Settled borderFineCarried travelFine := by
  refine ⟨⟨.posterior, rfl, border_later⟩, ?_⟩
  intro β hp
  cases β with
  | specialis =>
    have h := (hp.2.2.1 { expired with otherValid := true } ⟨rfl, rfl⟩).2
    exact Bool.noConfusion h
  | posterior => exact absurd hp.2.2.2.2 (show ¬ 20250222 < 20080430 by decide)
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨_, h, _⟩ | h
    · exact absurd h (by simp [Rank.Above, borderFineCarried, borderFine, borderSrc, travelFine])
    · cases h
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

/-- A fine fixed for one of two misdemeanours: `border` tells under which law it is fixed. -/
structure Fixing where
  border : Bool
  amount : Nat

def borderIfTwo : Norm Crossing Fixing :=
  { source := borderFine.source
    enacted := borderFine.enacted
    scope := borderFine.scope
    exceptions := borderFine.exceptions
    deontic := .permission fun _ f => f.border = true ∧ 100 ≤ f.amount ∧ f.amount ≤ 500 }

def travelIfTwo : Norm Crossing Fixing :=
  { source := travelFine.source
    enacted := travelFine.enacted
    scope := travelFine.scope
    deontic := .duty fun _ f => f.border = false → 100 ≤ f.amount ∧ f.amount ≤ 400 }

/-- Were they two misdemeanours, each range would bound its own fine and nothing would collide. -/
theorem no_collision_if_two (s : Crossing) : ¬ Collide borderIfTwo travelIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih1730
