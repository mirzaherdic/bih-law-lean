import BihLaw.Defeasible

/-!
# BIH-2020: new work premises: first inspection for harmful agents after the work process begins, within six months (FBiH rulebook 23/21 on periodic inspections čl. 17 st. 2) vs means of work subject to inspection, premises included, used only with the inspection record (Zakon o zaštiti na radu čl. 14 st. 3, 3 st. 1 tač. e)

Formalized in MH-1443. "ZZNR": Zakon o zaštiti na radu, Službene novine Federacije BiH 79/20, in force 7. 11. 2020. "Rulebook": Pravilnik o načinu, postupku i
rokovima vršenja periodičnih pregleda i ispitivanja iz oblasti zaštite na radu, 23/21, issued under ZZNR čl. 67 st. 3, in force 25. 3. 2021 (čl. 28).

* ZZNR čl. 14 st. 3: 'Sredstva za rad, koja podliježu obavezi periodičnih pregleda i ispitivanja iz oblasti zaštite na radu, mogu se upotrebljavati samo ako posjeduju
  zapisnik, odnosno ispravu iz člana 67. stav (1) ovog zakona kojim se dokazuje da pregledana sredstva za rad udovoljavaju propisima …' Čl. 84 st. 1 t. 2 fines the use without it.
* ZZNR čl. 3 st. 1 tač. e: 'sredstva za rad u smislu ovog zakona su: - objekti namijenjeni za rad sa pripadajućim prostorijama, … te pomoćnim prostorijama …'
* ZZNR čl. 67 st. 1: a record and a document follow the inspections 'iz člana 64. stav (1)', so also those of tač. a, of harmful agents and microclimate in premises.
* Rulebook čl. 16: 'Periodičnim pregledima i ispitivanjima iz člana 14. ovog pravilnika podliježu radne i pomoćne prostorije u kojima: …' (five cases).
* Rulebook čl. 17 st. 2: the inspections 'u novoizgrađenim radnim i pomoćnim prostorijama vrše se odmah nakon početka radnog procesa i kada nastanu uvjeti zbog kojih je
  ispitivanje obavezno, a najdalje u roku od šest mjeseci od dana početka radnog procesa'.
* Rulebook čl. 18 st. 1: they are done 'u uvjetima kada rade svi tehnološki kapaciteti'. Čl. 7 st. 1, by contrast: machines are inspected 'prije puštanja u rad'.

**A clash of duties.** Čl. 17 st. 2 is not only an outer limit: it places the first inspection *after* the work process has begun ('nakon početka'). An inspection before
the start honours the law and not the rulebook; one after it honours the rulebook, while the premises have been used without a record. 'Odmah' is not encoded,
which only makes the rulebook's duty easier to meet.

**The readings of čl. 14 st. 3** (`Reading`; the finding rests on the first).
* *By definition* (taken): premises are means of work, because čl. 3 says so for the whole law, and first of all. Čl. 67 st. 2 has the record of every inspection of čl. 64
  st. 1 say whether the inspected 'sredstva za rad' and protective equipment comply; for tač. a those can only be the premises. Čl. 22 tač. l knows premises that are and are not
  subject to obligatory inspections. The rulebook's čl. 16 has premises 'podliježu' them, and its čl. 24 gives them a use permit that proves they comply, as čl. 14 st. 3 asks.
* *Equipment only*: the law often names the inspection of means of work and that of harmful agents apart (čl. 22 tač. j, k; 35 st. 1 tač. g, h; 64 st. 1 tač. a, b;
  83 st. 1 t. 3, 4), and rulebook čl. 6 lists the means of work subject to inspection without premises. Then čl. 14 st. 3 does not reach halls, and nothing
  collides (`apart_if_equipment_only`).
-/

namespace BihLaw.Findings.Bih2020

open BihLaw

inductive Reading where
  /-- premises are 'sredstva za rad' as čl. 3 st. 1 tač. e defines them; the reading taken -/
  | byDefinition
  /-- čl. 14 st. 3 means machines and other equipment only -/
  | equipmentOnly
  deriving DecidableEq, Repr

inductive Kind where
  /-- work or auxiliary premises -/
  | premises
  /-- a machine, tool or installation -/
  | equipment
  deriving DecidableEq, Repr

/-- Something an employer takes into use for work. -/
structure Item where
  kind : Kind
  /-- newly built -/
  newlyBuilt : Bool
  /-- subject to obligatory periodic inspection (for premises: one of the cases of rulebook čl. 16; for equipment: čl. 6) -/
  subjectToInspection : Bool
  /-- the work process in it, or with it, begins -/
  workBegins : Bool
  deriving DecidableEq, Repr

/-- When the first inspection is done and its record made. -/
inductive FirstInspection where
  | beforeStart
  /-- after the start of the work process, within the given number of months begun -/
  | afterStart (months : Nat)
  | never
  deriving DecidableEq, Repr

/-- ZZNR čl. 14 st. 3 with čl. 3 st. 1 tač. e (quoted above). Conditions: a means of work, on the reading `r`; subject to periodic inspection; used. Compliant: the record
is there before the use begins. -/
def lawRecordFirst (r : Reading) : Norm Item FirstInspection :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti na radu", gazette := "Službene novine Federacije BiH 79/20", article := "čl. 14 st. 3" }
    enacted := 20201107
    scope := fun i => (r = .equipmentOnly → i.kind = .equipment) ∧ i.subjectToInspection = true ∧ i.workBegins = true
    deontic := .duty fun _ t => t = .beforeStart }

/-- Rulebook čl. 17 st. 2 with čl. 16 (quoted above). Conditions: premises, newly built, of a kind subject to inspection; the work process begins. Compliant: the
inspection is done after the start and within six months of it. -/
def rulebookAfterStart : Norm Item FirstInspection :=
  { source := { jurisdiction := .fbih, rank := .bylaw,
                act := "Pravilnik o načinu, postupku i rokovima vršenja periodičnih pregleda i ispitivanja iz oblasti zaštite na radu",
                gazette := "Službene novine Federacije BiH 23/21", article := "čl. 17 st. 2" }
    enacted := 20210325
    scope := fun i => i.kind = .premises ∧ i.newlyBuilt = true ∧ i.subjectToInspection = true ∧ i.workBegins = true
    deontic := .duty fun _ t => ∃ m, t = .afterStart m ∧ m ≤ 6 }

def witness : Item := { kind := .premises, newlyBuilt := true, subjectToInspection := true, workBegins := true }

/-- The witness in words: an employer starts work in a newly built paint shop, where harmful vapours arise (rulebook čl. 16 item 4). The rulebook has the first
measurement made once the work has begun, within six months. The law lets the hall, a means of work by its definition, be used only once it has the record. -/
theorem conflict : GenuineConflict (lawRecordFirst .byDefinition) rulebookAfterStart := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨Reading.noConfusion, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, ?_⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c ⟨h₁, m, h₂, _⟩
  cases h₁.symm.trans h₂

/-- On the other reading the two provisions never govern the same thing. -/
theorem apart_if_equipment_only : ¬ GenuineConflict (lawRecordFirst .equipmentOnly) rulebookAfterStart := by
  intro ⟨i, ⟨ha, hb, _⟩, _⟩
  have h := (ha.1.1 rfl).symm.trans hb.1.1
  cases h

end BihLaw.Findings.Bih2020
