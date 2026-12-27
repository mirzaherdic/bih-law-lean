import BihLaw.Defeasible

/-!
# BIH-3732 (rejected): Brčko injury at work: data only with the worker's written consent (Zakon o sigurnosti i zaštiti zdravlja radnika na radu čl. 42 st. 3) vs the employer's report to the inspection, the police, the health institution and the family doctor (čl. 21 st. 1, 2)

Rejected in MH-2471: settled by *lex specialis*.

* Čl. 42 st. 2: 'Podaci o povredama na radu, profesionalnim oboljenjima i bolestima u vezi s radom dostavljaju se nadležnim fondovima penzijskog i invalidskog osiguranja u skladu sa
  zakonom.' St. 3: 'Podaci iz stava 2 ovog člana mogu se dostavljati drugim licima, samo uz pismenu saglasnost radnika.'
* Čl. 21 st. 1: 'Poslodavac je dužan odmah, a najkasnije u roku od 24 sata od nastanka, usmeno ili pismeno prijaviti Inspekciji rada i Policiji Brčko distrikta Bosne i Hercegovine, svaku
  smrtnu, kolektivnu ili tešku povredu na radu, …' St. 2: 'Obrazac o prijavi povrede na radu, profesionalnog oboljenja i oboljenja u vezi s radom koji se dogode na radnom mjestu, poslodavac
  dostavlja radniku …, i ovlaštenoj zdravstvenoj ustanovi i porodičnom ljekaru.'

**Reading taken.** Čl. 42 st. 3 is a general limit on passing injury data on: it binds whoever holds them (the passive 'dostavljaju se'; the article stands in the section on the authorised health
institution) for every injury and illness. Consent is part of what it asks, not a condition of its application. Čl. 21 tells one holder, the employer, to send named data to
named bodies in the cases it lists. It is strictly narrower and prevails (`settled_report`, `settled_form`). This is an inference from the act's words; the text supports it: čl. 21
st. 1 covers 'svaku smrtnu' injury, where no worker can consent, and čl. 67 st. 1 tač. p fines a report not made, with no word on consent.

**The other reading**: with the missing consent as a condition of the ban, the conditions cross and the conflict would be genuine (`genuine_if_consent_is_condition`). A dangerous
event without an injury (čl. 21 st. 1, end) has no injury data and is left out.
-/

namespace BihLaw.Findings.Bih3732

inductive Harm where
  | minorInjury
  | severeInjury
  | collectiveInjury
  | death
  /-- An occupational disease or one connected with work. -/
  | illness
  deriving Repr, DecidableEq

/-- An injury or illness of a worker, and who holds the data on it. -/
structure Case where
  harm : Harm
  /-- The holder is the employer (otherwise, for example, the health institution). -/
  employerHolds : Bool
  /-- It happened at the workplace. -/
  atWorkplace : Bool
  /-- The worker gave written consent. -/
  consent : Bool
  deriving Repr, DecidableEq

/-- To whom, besides the worker and the insurance funds, the holder sends the data. -/
structure Sent where
  inspectionAndPolice : Bool
  institutionAndDoctor : Bool
  deriving Repr, DecidableEq

def Sent.any (c : Sent) : Prop := c.inspectionAndPolice = true ∨ c.institutionAndDoctor = true

def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o sigurnosti i zaštiti zdravlja radnika na radu",
    gazette := "Službeni glasnik Brčko distrikta BiH 20/13, 7/21", article }

/-- Čl. 42 st. 3 with st. 2 (quoted above). Every injury or illness, every holder. Compliant: nothing goes to others without consent. -/
def onlyWithConsent : Norm Case Sent :=
  { source := src "čl. 42 st. 3"
    scope := fun _ => True
    deontic := .duty fun s c => c.any → s.consent = true }

/-- Čl. 21 st. 1 (quoted above). Conditions: the employer; a fatal, collective or severe injury. Compliant: reported to the inspection and the police. -/
def report : Norm Case Sent :=
  { source := src "čl. 21 st. 1"
    scope := fun s => s.employerHolds = true ∧ (s.harm = .death ∨ s.harm = .collectiveInjury ∨ s.harm = .severeInjury)
    deontic := .duty fun _ c => c.inspectionAndPolice = true }

/-- Čl. 21 st. 2 (quoted above). Conditions: the employer; an injury or illness at the workplace. Compliant: the form goes to the institution and the doctor. -/
def form : Norm Case Sent :=
  { source := src "čl. 21 st. 2"
    scope := fun s => s.employerHolds = true ∧ s.atWorkplace = true
    deontic := .duty fun _ c => c.institutionAndDoctor = true }

/-- A worker is badly hurt at the workplace and unconscious. -/
def witness : Case := { harm := .severeInjury, employerHolds := true, atWorkplace := true, consent := false }

theorem collide_report : Collide report onlyWithConsent witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, .inr (.inr rfl)⟩, Norm.applies_of_no_exceptions rfl trivial,
   fun _ h => Bool.noConfusion (h.2 (.inl h.1))⟩

theorem collide_form : Collide form onlyWithConsent witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl trivial,
   fun _ h => Bool.noConfusion (h.2 (.inr h.1))⟩

/-- Data held by the health institution: only the general limit governs. -/
def institutionHolds : Case := { witness with employerHolds := false }

theorem settled_report : Settled report onlyWithConsent :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, institutionHolds, trivial, fun h => Bool.noConfusion h.1⟩ (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem settled_form : Settled form onlyWithConsent :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, institutionHolds, trivial, fun h => Bool.noConfusion h.1⟩ (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine : ¬ GenuineConflict report onlyWithConsent ∧ ¬ GenuineConflict form onlyWithConsent :=
  ⟨fun ⟨_, h⟩ => not_genuine_of_settled (.inl settled_report) h, fun ⟨_, h⟩ => not_genuine_of_settled (.inl settled_form) h⟩

/-- The reading not taken: the ban is a rule for cases without consent. -/
def bannedWithoutConsent : Norm Case Sent :=
  { onlyWithConsent with scope := fun s => s.consent = false, deontic := .duty fun _ c => ¬ c.any }

theorem genuine_if_consent_is_condition : GenuineConflict report bannedWithoutConsent :=
  ⟨witness,
   ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, .inr (.inr rfl)⟩, Norm.applies_of_no_exceptions rfl rfl, fun _ h => h.2 (.inl h.1)⟩,
   unsettled_within_act_of_incomparable rfl
     (not_moreSpecific_of (t := { witness with consent := true }) ⟨rfl, .inr (.inr rfl)⟩ (fun h => Bool.noConfusion h))
     (not_moreSpecific_of (t := institutionHolds) rfl (fun h => Bool.noConfusion h.1))
     (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih3732
