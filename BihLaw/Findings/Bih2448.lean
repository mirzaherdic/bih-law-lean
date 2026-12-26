import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2448: list of surplus police officers in BPK when the unions refuse: only with their consent (KU čl. 10 st. 2) vs by the commissioner after obtaining the union's opinion (ZPS čl. 75 st. 2)

Formalized in MH-1839.

Kolektivni ugovor za uposlenike u Ministarstvu za unutrašnje poslove Bosansko-podrinjskog kantona Goražde (Službene novine Bosansko-podrinjskog kantona
Goražde 2/26; "KU"), in force from 4. 2. 2026, applied from 1. 2. 2026 to 31. 12. 2026 and at most 90 days more (čl. 71, 73), čl. 10:
* st. 1: 'Uposlenik za čijim radom je prestala potreba, zbog smanjenja obima posla ili ukidanja organa, raspoređuje se na druge poslove … prema redosljedu koji se utvrdi listom
  prekobrojnih …'
* st. 2: 'Listu prekobrojnih utvrđuje ministar … i policijski komesar u Upravi policije … svako iz svoje nadležnosti, uz saglasnost sindikata, prije donošenja rješenja o
  prekobrojnosti, polazeći od stručne spreme, ocjene rada, dužine staža osiguranja, zdravstvenog stanja, socijalne situacije i invalidnosti …'

Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde (Službene novine Bosansko-podrinjskog kantona Goražde 13/19, 7/20 – ispravka,
2/21 – ispravka, 11/21; amendments applied in `corpus/`, not an official consolidation; "ZPS"), čl. 75:
* st. 1: 'Prekobrojnost policijskih službenika može se pojaviti u slučajevima: a) reorganizacije Uprave policije, b) smanjenja obima poslova Uprave policije, c) kada je konačnom odlukom
  nadležnog organa utvrđeno postojanje sigurnosne smetnje …'
* st. 2: 'Listu prekobrojnosti utvrđuje policijski komesar uz prethodno pribavljeno mišljenje Sindikata, prije donošenja rješenja o stavljanu policijskog službenika na raspolaganje,
  polazeći od stručne spreme, ocjene rada, dužine staža osiguranja, zdravstvenog stanja, socijalne situacije i invalidnosti.'

Readings.
* One list: the same author, the same purpose and the same six criteria in both texts. KU's 'rješenje o prekobrojnosti' and the law's 'rješenje o stavljanju na raspolaganje' are two
  decisions of one procedure (ZPS čl. 75 st. 3, 6), and the list precedes both.
* The common ground is **less work**. KU čl. 10 st. 1 names it and the abolition of the body, not a reorganisation; the list of st. 2 is the list of st. 1.
* An opinion binds nobody; a consent does. The law gives the commissioner the power once the opinion is obtained, whatever it says. That the employer could bind itself by contract does
  not remove the clash: the lower act takes away a power the law gives.

Modelling choices.
* Situation: the ground of the surplus; whether the union's opinion was obtained; whether the unions consent.
* Conduct: whether the commissioner sets the list.

Priority (`docs/method/conflicts.md`, "A collective agreement against a law").
* An agreement regulates rights 'u skladu sa zakonom i drugim propisima' (FBiH Zakon o radu čl. 141 st. 1): it stands below the law.
* ZPS čl. 108: 'Zakon o radu Federacije, ostali zakoni, drug propisi i kolektivni ugovori … primjenjuju se na policijskog službenika ukoliko nije drugačije
  određeno ovim Zakonom.' It names the law's rule as the one to apply and leaves the lower rule in the text as one that collides. Read as an exception that takes the
  case out of the agreement, nothing collides (`not_genuine_if_excluded`).
* KU čl. 3 st. 2 (the most favourable right) stands in the lower act and settles nothing against a law.
-/

namespace BihLaw.Findings.Bih2448

open BihLaw

/-- The Police Administration has more police officers than posts. -/
structure Case where
  /-- 'smanjenje obima posla' -/
  lessWork : Bool
  /-- 'reorganizacija Uprave policije' -/
  reorganisation : Bool
  /-- a final decision on a security obstacle -/
  securityObstacle : Bool
  /-- 'ukidanje organa' -/
  bodyAbolished : Bool
  /-- 'prethodno pribavljeno mišljenje Sindikata' -/
  opinionObtained : Bool
  /-- 'saglasnost sindikata' -/
  consentGiven : Bool
  deriving DecidableEq, Repr

/-- What the police commissioner does. -/
structure Act where
  setsList : Bool
  deriving DecidableEq, Repr

def kuSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .bylaw,
    act := "Kolektivni ugovor za uposlenike u Ministarstvu za unutrašnje poslove Bosansko-podrinjskog kantona Goražde",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 2/26", article }

def zpsSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 13/19, 7/20 – ispravka, 2/21 – ispravka, 11/21", article }

/-- KU čl. 10 st. 2 with st. 1 (quoted above).

Conditions: less work or the abolition of the body. Compliant: a list is set only with the unions' consent. -/
def agreement : Norm Case Act :=
  { source := kuSource "čl. 10 st. 2"
    enacted := 20260204
    scope := fun s => s.lessWork = true ∨ s.bodyAbolished = true
    deontic := .duty fun s a => a.setsList = true → s.consentGiven = true }

/-- ZPS čl. 75 st. 2 with st. 1 (quoted above).

Conditions: one of the three cases of st. 1; the union's opinion obtained. Allowed: the commissioner sets the list. -/
def law : Norm Case Act :=
  { source := zpsSource "čl. 75 st. 2"
    enacted := 20191113
    scope := fun s => (s.reorganisation = true ∨ s.lessWork = true ∨ s.securityObstacle = true) ∧ s.opinionObtained = true
    deontic := .permission fun _ a => a.setsList = true }

/-- Less work; the unions were asked, gave a negative opinion and refuse consent. -/
def witness : Case :=
  { lessWork := true, reorganisation := false, securityObstacle := false, bodyAbolished := false, opinionObtained := true, consentGiven := false }

theorem unsettled : ¬ Settled law agreement ∧ ¬ Settled agreement law :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The work of the Police Administration has decreased; the unions gave a negative opinion and refuse consent: the law lets the commissioner set the list, the agreement forbids it.
The agreement stands below the law, so no reconciling rule decides. -/
theorem conflict : GenuineConflict law agreement :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inr (Or.inl rfl), rfl⟩, Norm.applies_of_no_exceptions rfl (Or.inl rfl),
    ⟨true⟩, rfl, fun h => Bool.noConfusion (h rfl)⟩, unsettled⟩

/-- 'Utvrđuje' read as a duty of the commissioner to set the list. -/
def lawDuty : Norm Case Act :=
  { law with deontic := .duty fun _ a => a.setsList = true }

/-- The conflict does not depend on that choice. -/
theorem conflict_if_duty : GenuineConflict lawDuty agreement :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inr (Or.inl rfl), rfl⟩, Norm.applies_of_no_exceptions rfl (Or.inl rfl),
    fun _ h => Bool.noConfusion (h.2 h.1)⟩, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: with the unions' consent nothing collides. -/
theorem no_collision_with_consent (s : Case) (h : s.consentGiven = true) : ¬ Collide law agreement s :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => h

/-- Control: a reorganisation alone, without less work, is not a case of KU čl. 10. -/
theorem no_collision_reorganisation_alone (s : Case) (h₁ : s.lessWork = false) (h₂ : s.bodyAbolished = false) : ¬ Collide law agreement s := by
  intro hc
  rcases hc.2.1.1 with h | h
  · exact Bool.noConfusion (h₁.symm.trans h)
  · exact Bool.noConfusion (h₂.symm.trans h)

/-- Control, the other reading of ZPS čl. 108: it takes what the law regulates out of the agreement. -/
def agreementExcluded : Norm Case Act :=
  { agreement with exceptions := [{ source := zpsSource "čl. 108", holds := fun _ => True }] }

theorem not_genuine_if_excluded : ¬ GenuineConflict agreementExcluded law :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inl ⟨_, List.mem_singleton.2 rfl, trivial⟩) h

end BihLaw.Findings.Bih2448
