import BihLaw.Defeasible

/-!
# BIH-2019 (rejected): the document for equipment that failed the periodic inspection (FBiH Zakon o zaštiti na radu čl. 67 st. 1, 2) vs the use permit stating that it complies (rulebook 23/21 on periodic inspections čl. 12)

Formalized in MH-1443. "ZZNR": Zakon o zaštiti na radu, Službene novine Federacije BiH 79/20, in force 7. 11. 2020. "Rulebook": Pravilnik o načinu, postupku i
rokovima vršenja periodičnih pregleda i ispitivanja iz oblasti zaštite na radu, 23/21, issued under ZZNR čl. 67 st. 3, in force 25. 3. 2021 (čl. 28).

* ZZNR čl. 67 st. 1: the organisation 'sačinjava zapisnik o stručnom nalazu, na osnovu kojeg izdaje ispravu'. St. 2: record and document contain 'rezultat pregleda i
  ispitivanja i konstataciju da li pregledana sredstva … udovoljavaju propisima'.
* Rulebook čl. 12 st. 1: 'Po sačinjavanju zapisnika iz čl. 9. i 11. ovog pravilnika ovlaštena organizacija sačinjava ispravu - upotrebnu dozvolu, kojom se dokazuje da
  pregledana i ispitana sredstva … udovoljavaju zahtjevima'. St. 2 item 8: the permit states 'da' they comply. Čl. 24 says the same for premises.
* Rulebook čl. 9 st. 2 items 23, 24 (čl. 11 st. 3 items 15, 16): the record states 'da li' the equipment complies and, where it does not, the reasons.

**The two readings of čl. 12.**
* *Literal*: a use permit after every record. Then the organisation would have to certify that a failed press complies, and the pair collides (`literal_genuine`).
* *Followed*: the use permit is for equipment whose record finds that it complies. The article describes the permit as the paper 'kojom se dokazuje da … udovoljavaju';
  what is not so cannot be proved. The rulebook sends the finding of a failure, with its reasons, to the record, and stops the inspection until defects are removed
  (čl. 8 st. 5). The permit has a term (item 9) during which the equipment is used, and ZZNR čl. 14 st. 3 forbids the use without a paper that proves compliance. An
  order to certify what the record denies would defeat the inspections' purpose (čl. 4).

On the reading followed čl. 12 is silent on failed equipment. It does not forbid the document ZZNR čl. 67 asks for there, one that says the equipment does not
comply; ZZNR čl. 67 st. 2 itself fixes what it says. What is left is that the rulebook prescribes no form for it: an omission, not two duties that collide.
-/

namespace BihLaw.Findings.Bih2019

open BihLaw

/-- Equipment after a periodic inspection. -/
structure Inspected where
  /-- the inspection is finished and the record made -/
  recordMade : Bool
  /-- the record finds that the equipment complies -/
  complies : Bool
  deriving DecidableEq, Repr

/-- What the organisation issues beside the record. -/
inductive Paper where
  | none
  /-- a document that states whether the equipment complies -/
  | document (statesCompliance : Bool)
  deriving DecidableEq, Repr

inductive Reading where
  /-- a use permit after every record -/
  | literal
  /-- a use permit for equipment that passed; the reading followed -/
  | passedOnly
  deriving DecidableEq, Repr

/-- ZZNR čl. 67 st. 1, 2 (quoted above). Condition: the record is made. Compliant: a document is issued that states what the record found. -/
def lawDocument : Norm Inspected Paper :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti na radu", gazette := "Službene novine Federacije BiH 79/20", article := "čl. 67 st. 1, 2" }
    enacted := 20201107
    scope := fun i => i.recordMade = true
    deontic := .duty fun i p => p = .document i.complies }

/-- Rulebook čl. 12 (quoted above). Conditions: the record is made; on the reading followed also: it finds that the equipment complies. Compliant: a use permit is
issued, stating that the equipment complies. -/
def usePermit (r : Reading) : Norm Inspected Paper :=
  { source := { jurisdiction := .fbih, rank := .bylaw,
                act := "Pravilnik o načinu, postupku i rokovima vršenja periodičnih pregleda i ispitivanja iz oblasti zaštite na radu",
                gazette := "Službene novine Federacije BiH 23/21", article := "čl. 12" }
    enacted := 20210325
    scope := fun i => i.recordMade = true ∧ (r = .passedOnly → i.complies = true)
    deontic := .duty fun _ p => p = .document true }

/-- The candidate's reading, recorded: for a press whose guard fails the literal rulebook asks for a permit that says the opposite of the record. -/
theorem literal_genuine : GenuineConflict lawDocument (usePermit .literal) := by
  refine ⟨⟨true, false⟩, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, Reading.noConfusion⟩, ?_⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c ⟨h₁, h₂⟩
  cases h₁.symm.trans h₂

/-- On the reading followed one document meets both provisions wherever both apply. -/
theorem no_collision (i : Inspected) : ¬ Collide lawDocument (usePermit .passedOnly) i := by
  intro ⟨_, hr, hc⟩
  exact hc (.document true) ⟨by show Paper.document true = .document i.complies; rw [hr.1.2 rfl], rfl⟩

theorem not_genuine : ¬ GenuineConflict lawDocument (usePermit .passedOnly) :=
  fun ⟨i, h⟩ => no_collision i h.1

end BihLaw.Findings.Bih2019
