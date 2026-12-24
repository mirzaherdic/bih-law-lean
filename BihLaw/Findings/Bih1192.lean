import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1192: a child over 15 in primary education for adults in Županija Zapadnohercegovačka, resident there for less than a year: participants bear the costs (Zakon o obrazovanju odraslih čl. 30 st. 1, čl. 31 st. 1) vs free primary education for every child under 18 (Okvirni zakon o osnovnom i srednjem obrazovanju čl. 16 st. 5–6)

Formalized in MH-945. Twin of BIH-0988 (Zeničko-dobojski kanton).

Framework law (18/03) čl. 16 st. 5: 'Obavezno obrazovanje je besplatno. Besplatno osnovno obrazovanje osigurava se svoj
djeci.' st. 6: 'Dijete u smislu ovog zakona je svaka osoba do navršene osamnaeste godine života.' čl. 20 st. 3: adult
education is regulated by the entities and cantons 'u skladu s principima i standardima definiranim ovim zakonom'.

Adult education law (17/15) čl. 2 st. 2: 'Odrasli u smislu ovoga Zakona su osobe starije od 15 godina, koje nisu redoviti
učenici.' čl. 30 st. 1: 'Troškove pohađanja obrazovanja odraslih snose polaznici, poslodavac kod kojega je uposlen ili Zavod
za zapošljavanje, a mogu i drugi subjekti sukladno mogućnostima …'. čl. 31 st. 1: the budget of the Županija holds funds 'za
troškove izvođenja programa osnovnog obrazovanja odraslih za sve polaznike do 18 godina života, koji imaju prebivalište u
Županiji Zapadnohercegovačkoj najmanje godinu dana'.

**The canton's primary school law does not dissolve it.** Zakon o odgoju i obrazovanju u osnovnoj školi (20/17, 11/24) čl. 4
tač. d makes education in the primary school free 'za sve učenike', but its čl. 28 says 'Postupak, uvjeti i način
osnovnoškolskog obrazovanja odraslih provodi se u skladu s važećim županijskim zakonom o obrazovanju odraslih', and an adult
is by definition not a regular pupil. Unlike the law in BIH-0988 (3/18 čl. 5 st. 1–2) it does not speak of every child
under 18. So it is no exception to čl. 30.

Modelling choices.
* Situation: a person in a programme of adult education. Conduct: what the participant pays for it, in fening.
* The second sentence of framework čl. 16 st. 5 speaks of all children and of primary education as such, not of regular
  school only. Framework čl. 20 st. 1–2 describes adult education as vocational and personal development, and st. 3 binds
  the cantonal law to the framework's principles; neither takes a child out of čl. 16.
* Čl. 30 st. 1 lists alternative payers, so it is encoded as a permission that the participant bears the costs, not as a duty.
* Čl. 31 st. 1 has the budget carry the costs of residents of a year up to 18: an exception to čl. 30 st. 1. For others the
  costs may still be met by another payer ('mogu i drugi subjekti'), which nobody owes: `otherPayer`; then nothing collides.
* A free place in a regular school would not make this programme free.
* Binding force of the framework: its čl. 1 st. 16 and čl. 59 st. 3. Whether the State could bind the cantons in education is a
  constitutional question not decided here.
* Adult education law čl. 40 st. 2 ('U slučaju sukoba odredbi ovoga zakona i drugog zakona, primijenit će se odredbe ovog
  zakona') is given as `overrides`: a cantonal law can order only norms of its own legal order, so it settles nothing here.
-/

namespace BihLaw.Findings.Bih1192

/-- A person in a programme of adult education in the Županija. -/
structure Participant where
  /-- The programme is one of primary education ('program osnovnog obrazovanja odraslih'). -/
  primaryProgramme : Bool
  /-- Completed months of life. -/
  ageMonths : Nat
  regularPupil : Bool
  /-- Full months of 'prebivalište' in the Županija. -/
  residenceMonths : Nat
  /-- An employer, the employment service or another body in fact bears the costs. -/
  otherPayer : Bool
  /-- The costs of the person's place, in fening. -/
  cost : Nat

def frameworkSource : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 18/03", article := "čl. 16 st. 5" }

def aduSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o obrazovanju odraslih",
    gazette := "Narodne novine Županije Zapadnohercegovačke 17/15", article }

/-- Framework čl. 16 st. 5–6 (quoted above). Conditions: primary education; under 18. Compliant: nothing is paid. -/
def frameworkFree : Norm Participant Nat :=
  { source := frameworkSource
    enacted := 20030701
    scope := fun p => p.primaryProgramme = true ∧ p.ageMonths < 216
    deontic := .duty fun _ paid => paid = 0 }

/-- Adult education law čl. 31 st. 1 (quoted above): the budget carries the costs. -/
def budgetPays : Exception Participant :=
  { source := aduSource "čl. 31 st. 1"
    holds := fun p => p.primaryProgramme = true ∧ p.ageMonths < 216 ∧ 12 ≤ p.residenceMonths }

/-- Adult education law čl. 30 st. 1 with čl. 2 st. 2 (quoted above). Conditions: an adult (over 15, not a regular pupil) in a
programme of adult education whose costs no other payer bears. Exception: čl. 31 st. 1. Allowed: that the participant pays up
to the costs. -/
def participantPays : Norm Participant Nat :=
  { source := aduSource "čl. 30 st. 1"
    enacted := 20150724
    scope := fun p => 180 < p.ageMonths ∧ p.regularPupil = false ∧ p.otherPayer = false
    exceptions := [budgetPays]
    overrides := fun _ => True
    deontic := .permission fun p paid => paid ≤ p.cost }

/-- Every such child with less than a year of residence whose place costs anything. -/
theorem collide_of (p : Participant) (hp : p.primaryProgramme = true) (hs : participantPays.scope p)
    (ha : p.ageMonths < 216) (hr : p.residenceMonths < 12) (hc : 0 < p.cost) :
    Collide frameworkFree participantPays p := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨hp, ha⟩, ⟨hs, ?_⟩, p.cost, Nat.le_refl _, ?_⟩
  · intro e he
    simp only [participantPays, List.mem_singleton] at he
    subst he
    intro ⟨_, _, h⟩
    omega
  · intro h
    have h' : p.cost = 0 := h
    omega

/-- Witness: a person of 16 who left school in the eighth grade moves from Mostar to Ljubuški in June and enrols in
September in primary education for adults. No one else pays; the place costs 500 KM (an assumed figure; any does). -/
def witness : Participant :=
  { primaryProgramme := true, ageMonths := 195, regularPupil := false, residenceMonths := 3, otherPayer := false,
    cost := 50000 }

/-- The cantonal law lets the witness be charged, since the budget pays only for residents of a year; the framework law makes
the primary education of a person under 18 free. Different legal orders, and neither defers to the other: genuine. -/
theorem conflict : GenuineConflict frameworkFree participantPays :=
  ⟨witness, collide_of witness rfl ⟨by decide, rfl, rfl⟩ (by decide) (by decide) (by decide),
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: a resident of a year, for whom the budget pays. -/
theorem no_collision_resident (p : Participant) (h : 12 ≤ p.residenceMonths) :
    ¬ Collide frameworkFree participantPays p := by
  intro hc
  exact not_collide_of_defeated_right
    ⟨budgetPays, List.mem_singleton.mpr rfl, hc.1.1.1, hc.1.1.2, h⟩ hc

/-- Control: another payer bears the costs. -/
theorem no_collision_other_payer (p : Participant) (h : p.otherPayer = true) :
    ¬ Collide frameworkFree participantPays p := by
  intro ⟨_, ⟨⟨_, _, h'⟩, _⟩, _⟩
  rw [h] at h'
  exact Bool.noConfusion h'

/-- Control: from 18 on the framework law promises nothing. -/
theorem no_collision_of_age (p : Participant) (h : 216 ≤ p.ageMonths) :
    ¬ Collide frameworkFree participantPays p := by
  intro ⟨⟨⟨_, h'⟩, _⟩, _⟩
  omega

end BihLaw.Findings.Bih1192
