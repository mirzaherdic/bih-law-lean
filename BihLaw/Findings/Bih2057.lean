import BihLaw.Defeasible

/-!
# BIH-2057: the year of work of a health associate before a specialisation: before or after the professional examination (FBiH Pravilnik o specijalizacijama 75/20 čl. 12 st. 2) vs after it (FBiH Zakon o zdravstvenoj zaštiti čl. 154 st. 1)

* Rulebook (75/20, 99/21, 53/26, 84/26) čl. 12 st. 2: 'Specijalizacija se može odobriti zdravstvenom saradniku koji ima najmanje godinu dana radnog iskustva u
  struci, u zdravstvenoj ustanovi, odnosno privatnoj praksi i položen stručni ispit, koji organizira zdravstvena ustanova.' St. 1, on health workers:
  'najmanje godinu dana radnog iskustva u struci nakon položenog stručnog ispita'.
* Law (46/10, 75/13) čl. 154 st. 1: 'Specijalizacija se može odobriti zdravstvenom radniku i zdravstvenom saradniku koji ima izdato odobrenje za samostalan
  rad, te koji je u radnom odnosu u zdravstvenoj ustanovi koja dodjeljuje specijalizaciju ili ima privatnu praksu ili radi kod zdravstvenog radnika …
  privatne prakse koji dodjeljuje specijalizaciju i koji ima najmanje godinu dana radnog iskustva u struci nakon položenog stručnog ispita.'

Formalized in MH-1487.

**The law's conditions as a bar.** 'Može se odobriti … koji ima' states who may be granted a specialisation; whoever lacks a condition may not. The
year after the examination is one of them, for associates by name. Only that condition is compared.

**The rulebook's list as the conditions for associates.** St. 2 regulates the same condition, year and examination, in full and leaves out the order,
which st. 1, on health workers, states in the law's words. The papers to be filed follow it: a certificate of a year of work 'u skladu sa st. (1) i (2)
člana 12.' (čl. 14 st. 3 tač. g). If st. 2 were read as silent on the order, so that the law's condition is added to it, nothing would
collide (`no_collision_cumulative`). The rulebook's silence on the licence ('odobrenje za samostalan rad') is of that second kind and is not part of the claim.

**Outside the claim.** A citizen who asks for a specialisation at own cost (law čl. 160 st. 2: a year of work, no order stated) has another basis, with a
rulebook of its own (st. 3); so has an applicant not employed in health care (law čl. 154 st. 2). The witness is employed by the institution that applies.

**Text.** Čl. 1 of the amendment 99/21 has not been found (MH-1186); whether it changes čl. 12 is not known.

**Priority.** A bylaw against its law: the law prevails, which does not settle the pair.
-/

namespace BihLaw.Findings.Bih2057

open BihLaw

/-- An application of a health institution or private practice for a specialisation of a person it employs (law čl. 154 st. 1), within the annual plan. -/
structure Application where
  /-- a health associate (law čl. 141 st. 1, rulebook čl. 1 st. 3); otherwise a health worker -/
  associate : Bool
  /-- passed the professional examination; for associates one organised by a health institution -/
  examPassed : Bool
  /-- months of work in the profession, in a health institution or private practice, before the examination -/
  monthsBefore : Nat
  /-- the same after the examination -/
  monthsAfter : Nat
  deriving Repr

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Pravilnik o specijalizacijama i subspecijalizacijama zdravstvenih radnika i zdravstvenih saradnika"
    gazette := "Službene novine Federacije BiH 75/20, 99/21, 53/26, 84/26", article }

/-- Rulebook čl. 12 st. 2. Conditions: a health associate; a year of work in the profession in an institution or practice, before or after the examination; the
examination passed. Allowed: approval. -/
def associateMayBeApproved : Norm Application Bool :=
  { source := rulebookSrc "čl. 12 st. 2"
    enacted := 20201027
    scope := fun a => a.associate = true ∧ a.examPassed = true ∧ 12 ≤ a.monthsBefore + a.monthsAfter
    deontic := .permission fun _ approved => approved = true }

/-- Law čl. 154 st. 1, for health workers and associates alike. Compliant: approval only with the examination passed and a year of work after it. -/
def yearAfterExam : Norm Application Bool :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti", gazette := "Službene novine Federacije BiH 46/10, 75/13"
        article := "čl. 154 st. 1" }
    enacted := 20100810
    scope := fun _ => True
    deontic := .duty fun a approved => approved = true → a.examPassed = true ∧ 12 ≤ a.monthsAfter }

/-- A psychologist with fourteen months in a hospital before the examination and one month after it. -/
def witness : Application := { associate := true, examPassed := true, monthsBefore := 14, monthsAfter := 1 }

/-- Every associate with a year of work in all, but not a year after the examination. -/
theorem collide (a : Application) (h1 : a.associate = true) (h2 : a.examPassed = true) (h3 : 12 ≤ a.monthsBefore + a.monthsAfter)
    (h4 : a.monthsAfter < 12) : Collide associateMayBeApproved yearAfterExam a :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨h1, h2, h3⟩, Norm.applies_of_no_exceptions rfl trivial, true, rfl,
    fun h => Nat.not_le_of_lt h4 (h rfl).2⟩

/-- **BIH-2057.** A hospital applies for a specialisation in clinical psychology for a psychologist who worked there fourteen months, then passed the
examination, and has worked one month since. The rulebook allows approval; the law allows it only after a year of work following the examination. -/
theorem conflict : GenuineConflict associateMayBeApproved yearAfterExam :=
  ⟨witness, collide witness rfl rfl (by decide) (by decide), unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The law is the norm to apply there. -/
theorem law_prevails : Prevails yearAfterExam associateMayBeApproved witness :=
  (superior_beats_posterior (a := yearAfterExam) (b := associateMayBeApproved) rfl (by decide) (fun h => h) (fun h => h)
    (Norm.applies_of_no_exceptions rfl trivial) (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩)).2

/-- Rulebook čl. 12 st. 1, the rule for health workers, in the law's words. -/
def workerMayBeApproved : Norm Application Bool :=
  { source := rulebookSrc "čl. 12 st. 1"
    enacted := 20201027
    scope := fun a => a.associate = false ∧ a.examPassed = true ∧ 12 ≤ a.monthsAfter
    deontic := .permission fun _ approved => approved = true }

/-- Control: for health workers rulebook and law agree. -/
theorem no_collision_workers (a : Application) : ¬ Collide workerMayBeApproved yearAfterExam a :=
  fun ⟨ha, _, _, _, hn⟩ => hn fun _ => ⟨ha.1.2.1, ha.1.2.2⟩

/-- Čl. 12 st. 2 read as silent on the order, with the law's condition added. -/
def cumulative : Norm Application Bool :=
  { associateMayBeApproved with
    deontic := .permission fun a approved => approved = true ∧ 12 ≤ a.monthsAfter }

/-- Control: on that reading nothing collides. -/
theorem no_collision_cumulative (a : Application) : ¬ Collide cumulative yearAfterExam a :=
  fun ⟨ha, _, _, hp, hn⟩ => hn fun _ => ⟨ha.1.2.1, hp.2⟩

end BihLaw.Findings.Bih2057
