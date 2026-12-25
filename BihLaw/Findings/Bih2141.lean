import BihLaw.Defeasible

/-!
# BIH-2141: the statement of a relative who was warned and gave up the right to refuse (rejected)

FBiH Zakon o krivičnom postupku.

* čl. 97 st. 4: 'Ako je kao svjedok saslušana osoba koja može odbiti svjedočenje ili je saslušana osoba koja nije upozorena da može odbiti svjedočenje ili to
  upozorenje nije uneseno u zapisnik, na takvom iskazu se ne može zasnivati sudska odluka.'
* čl. 96 st. 2 (inserted by 9/09 čl. 30): 'Ako je kao svjedok saslušana osoba koja može odbiti svjedočenje, a nije na to upozorena ili se nije izričito odrekla
  tog prava ili to upozorenje i odricanje nije uneseno u zapisnik, na takvom iskazu se ne može zasnivati sudska odluka.'

**Can the first 'ili' of čl. 97 st. 4 be a separate case?** By grammar yes; read with the rest of the article, no:

* The person of the first member is the person of the other two: only someone who may refuse can be 'not warned that they may refuse'. As a separate case the
  first member would swallow both others (`literal_swallows`).
* St. 1 gives the spouse, parent or child a choice ('Svjedočenje mogu odbiti'), and st. 2 orders a warning before the hearing and the entry of 'upozorenje i
  odgovor' in the record. If no such statement could ever be used, the choice to testify, the warning and the record would serve nothing.
* čl. 96 st. 2, the later text, states the same bar for the same persons with 'a' in the place of that 'ili', and the paragraphs are two
  statements of one rule.

So the first member names the person and the other two the fault: `bar97`. It never governs the statement čl. 96 st. 2 lets through (`not_genuine`).

**The literal reading would not save the finding.** The permission is only read by contrast from čl. 96 st. 2. Its case (warned, right expressly given up, both
recorded) is strictly narrower than a bar for every statement of such a person, in the same act, so *lex specialis* settles it (`settled_if_literal`).
-/

namespace BihLaw.Findings.Bih2141

open BihLaw

/-- A witness's statement in criminal proceedings. -/
structure Statement where
  /-- 'osoba koja može odbiti svjedočenje': spouse or partner, parent, child, adoptive parent or child of the suspect or accused (čl. 97 st. 1). -/
  mayRefuse : Bool
  /-- Warned before the hearing that they may refuse (čl. 97 st. 2). -/
  warned : Bool
  /-- The right was expressly given up (čl. 96 st. 2). -/
  waived : Bool
  warningRecorded : Bool
  waiverRecorded : Bool
  deriving Repr

inductive Use where
  | restJudgmentOnIt
  | leaveOut
  deriving DecidableEq, Repr

/-- The law of 35/03 as amended to 74/20 (amendments applied in `corpus/`, no official consolidated text). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20",
    article }

/-- čl. 96 st. 2 by contrast: with the warning, the express waiver and both entries in the record, the statement may be used. -/
def usable : Norm Statement Use :=
  { source := src "čl. 96 st. 2", enacted := 20030801
    scope := fun s => s.mayRefuse = true ∧ s.warned = true ∧ s.waived = true ∧ s.warningRecorded = true ∧ s.waiverRecorded = true
    deontic := .permission fun _ _ => True }

/-- čl. 97 st. 4 (quoted above) as read here: the person may refuse, and was not warned or the warning is not in the record. -/
def bar97 : Norm Statement Use :=
  { source := src "čl. 97 st. 4", enacted := 20030801
    scope := fun s => s.mayRefuse = true ∧ (s.warned = false ∨ s.warningRecorded = false)
    deontic := .duty fun _ u => u = .leaveOut }

/-- čl. 97 st. 4 with its first 'ili' as a separate case. -/
def bar97Literal : Norm Statement Use :=
  { bar97 with scope := fun s => s.mayRefuse = true ∨ (s.mayRefuse = true ∧ s.warned = false) ∨ (s.mayRefuse = true ∧ s.warningRecorded = false) }

/-- The two paragraphs never govern one statement. -/
theorem not_genuine : ¬ GenuineConflict usable bar97 := by
  intro ⟨s, ⟨⟨⟨_, hw, _, hr, _⟩, _⟩, ⟨⟨_, h⟩, _⟩, _⟩, _⟩
  cases h with
  | inl h => rw [hw] at h; exact Bool.noConfusion h
  | inr h => rw [hr] at h; exact Bool.noConfusion h

/-- With the first member as a separate case the two others add nothing. -/
theorem literal_swallows (s : Statement) : bar97Literal.scope s ↔ s.mayRefuse = true := by
  constructor
  · intro h
    rcases h with h | h | h
    · exact h
    · exact h.1
    · exact h.1
  · exact Or.inl

/-- The spouse was heard without a warning. -/
def unwarned : Statement :=
  { mayRefuse := true, warned := false, waived := false, warningRecorded := false, waiverRecorded := false }

/-- Control, the reading not taken: even then čl. 96 st. 2, by contrast, is the special rule and settles the pair. -/
theorem settled_if_literal : Settled usable bar97Literal :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => Or.inl h.1, unwarned, Or.inl rfl, fun h => Bool.noConfusion h.2.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih2141
