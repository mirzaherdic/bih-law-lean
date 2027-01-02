import BihLaw.Defeasible

/-!
# BIH-4240 (rejected): a prisoner must take the prescribed therapy (house rules of the prison in Sarajevo čl. 31 st. 1) vs the right to refuse a medical measure (FBiH law on the execution of criminal sanctions čl. 50; FBiH law on patients' rights čl. 19 st. 1)

Decided in MH-3684.

House rules of 4. 10. 2024, čl. 31 st. 1: 'Osuđene osobe se dužne da se pridržavaju uputa ljekara i radnika za zdravstvenu zaštitu i da uzimaju propisanu
terapiju.'

Law on patients' rights (40/10):
* čl. 19 st. 1: 'Pacijent ima pravo da predloženu medicinsku mjeru odbije, izuzev u slučaju kada se njome spašava ili održava njegov život ili bi se
  nepreduzimanjem iste ugrozio život ili zdravlje drugih ljudi.'
* **čl. 49 st. 2: 'Pacijent je obavezan pri ostvarivanju zdravstvene zaštite pridržavati se uputstava i preduzetih mjera propisane terapije od strane nadležnog
  zdravstvenog radnika.'**
* čl. 50 st. 1: a patient who 'zahtijeva prekid liječenja i pored upozorenja' gives a written statement; no consequence but the risk.

Law on execution čl. 50: 'Medicinska intervencija nad osuđenom osobom, kad za to postoje medicinske indikacije neće se primjenjivati bez njegova pristanka, osim u
slučajevima predviđenim propisima iz oblasti zdravstva.'

**Why it is no conflict.** The patients' law puts the same duty on every patient in nearly the same words (čl. 49 st. 2), beside the right to refuse (čl. 19) and to
stop the treatment (čl. 50). Within that law the duty can only mean a therapy the patient has accepted and not stopped; otherwise the law would contradict itself
(`same_reading_would_break_the_law`). The house rule repeats that duty for prisoners, so it is read the same way: it has the limit that the law it repeats has. The law on
execution čl. 50 speaks to the medical staff and is kept in any case, as the house rule orders nobody to treat by force (`consent_rule_is_kept`).

This is an inference: no clause of the house rules names the limit. On the letter alone the pair would be a genuine conflict (`conflict_on_the_letter`). A prison that
punishes a prisoner for declining a medicine applies the rule against the patients' law; that is its application, not its text.
-/

namespace BihLaw.Findings.Bih4240

open BihLaw

/-- A prisoner, or any patient, to whom a therapy was prescribed. -/
structure Patient where
  prisoner : Bool
  /-- refuses the therapy, or has asked to stop it -/
  declines : Bool
  /-- patients' law čl. 19 st. 1: it saves or keeps the patient's life -/
  lifeSaving : Bool
  /-- patients' law čl. 19 st. 1: without it the life or health of others is in danger -/
  protectsOthers : Bool
  deriving DecidableEq, Repr

structure Conduct where
  /-- the patient takes the therapy -/
  takes : Bool
  /-- the staff gives it by force -/
  forced : Bool
  deriving DecidableEq, Repr

def houseRules (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o kućnom redu Kazneno popravnog zavoda poluotvorenog tipa Sarajevo"
    gazette := "not in the gazette: website of the prison in Sarajevo, broj 01-02-275-3/24 of 4. 10. 2024", article }

def patientsLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o pravima, obavezama i odgovornostima pacijenata"
    gazette := "Službene novine Federacije BiH 40/10", article }

def executionLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o izvršenju krivičnih sankcija u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 44/98, 42/99 (ispr.), 12/09, 42/11, 39/24", article }

/-- Patients' law čl. 19 st. 1: declined, and neither of the two cases in which a refusal does not count. -/
def MayRefuse (p : Patient) : Prop := p.declines = true ∧ p.lifeSaving = false ∧ p.protectsOthers = false

/-- The limit of the duty to follow a therapy: a lawful refusal (patients' law čl. 19 st. 1, čl. 50 st. 1). -/
def refused : Exception Patient := { source := patientsLaw "čl. 19 st. 1, čl. 50 st. 1", holds := MayRefuse }

/-- House rules čl. 31 st. 1 on the letter. -/
def takeTherapyLetter : Norm Patient Conduct :=
  { source := houseRules "čl. 31 st. 1", enacted := 20241004, scope := fun p => p.prisoner = true
    deontic := .duty fun _ c => c.takes = true }

/-- House rules čl. 31 st. 1 with the limit the same duty has in the law. -/
def takeTherapy : Norm Patient Conduct := { takeTherapyLetter with exceptions := [refused] }

/-- Patients' law čl. 49 st. 2 on the letter. -/
def followTherapyLetter : Norm Patient Conduct :=
  { source := patientsLaw "čl. 49 st. 2", enacted := 20100722, scope := fun _ => True
    deontic := .duty fun _ c => c.takes = true }

/-- Patients' law čl. 19 st. 1: every patient may refuse, save the two cases. -/
def refuse : Norm Patient Conduct :=
  { source := patientsLaw "čl. 19 st. 1", enacted := 20100722, scope := fun _ => True
    deontic := .permission fun p c => MayRefuse p ∧ c.takes = false }

/-- Law on execution čl. 50: no treatment without consent. The exceptions in the health rules are left out, which makes the ban stricter. -/
def consent : Norm Patient Conduct :=
  { source := executionLaw "čl. 50", enacted := 19981201, scope := fun p => p.prisoner = true
    deontic := .duty fun p c => p.declines = true → c.forced = false }

/-- The rejection: where the refusal is allowed, the duty of the house rules does not run. -/
theorem not_genuine : ¬ GenuineConflict takeTherapy refuse :=
  fun ⟨_, ⟨⟨_, he⟩, _, _, hr, _⟩, _⟩ => he refused (List.mem_singleton.2 rfl) hr.1

/-- Law on execution čl. 50 is kept even with the letter of the house rule: nobody is ordered to treat by force. -/
theorem consent_rule_is_kept : ¬ GenuineConflict takeTherapyLetter consent :=
  fun ⟨_, ⟨_, _, h⟩, _⟩ => h { takes := true, forced := false } ⟨rfl, fun _ => rfl⟩

/-! ## Controls -/

/-- Tablets for a chronic illness that endangers neither the prisoner's life nor others; the prisoner declines them. -/
def declining : Patient := { prisoner := true, declines := true, lifeSaving := false, protectsOthers := false }

/-- The letter alone: a bylaw that orders what the law lets the patient refuse. -/
theorem conflict_on_the_letter : GenuineConflict takeTherapyLetter refuse :=
  ⟨declining, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial,
    { takes := false, forced := false }, ⟨⟨rfl, rfl, rfl⟩, rfl⟩, Bool.noConfusion⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- On the letter the patients' law would collide with itself in the same case. So its duty has the limit too. -/
theorem same_reading_would_break_the_law : Collide followTherapyLetter refuse declining :=
  ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial,
    { takes := false, forced := false }, ⟨⟨rfl, rfl, rfl⟩, rfl⟩, Bool.noConfusion⟩

/-- The house rule keeps a field: who has accepted the therapy must follow it. -/
theorem duty_keeps_a_field : takeTherapy.applies { declining with declines := false } :=
  ⟨rfl, fun e he h => by
    rw [List.mem_singleton.1 he] at h
    exact Bool.noConfusion h.1⟩

end BihLaw.Findings.Bih4240
