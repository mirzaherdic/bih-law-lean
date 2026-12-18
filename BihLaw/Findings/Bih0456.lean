import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Temporal
import BihLaw.Validity.Generated.FbihPravilnikOBlizimUvjetimaProstoraOpremeIKadraZaOsnivanjeI

/-!
# BIH-0456: from 1. 1. 2027 the family medicine team of a health institution may not be led by a doctor of medicine without specialisation who has the additional family-medicine training (FBiH Pravilnik o bližim uvjetima prostora, opreme i kadra čl. 29, as replaced by 1/26), while the FBiH Zakon o zdravstvenoj zaštiti čl. 87 st. 3 expressly allows such a team

Federation: Zakon o zdravstvenoj zaštiti (Službene novine Federacije BiH 46/10, 75/13; 75/13 replaces only čl. 53) and
the Federal Minister of Health's Pravilnik o bližim uvjetima prostora, opreme i kadra za osnivanje i obavljanje
zdravstvene djelatnosti u zdravstvenim ustanovama (Službene novine Federacije BiH 5/20, 1/26), adopted 'Na osnovu člana
55. stav (4) Zakona o zdravstvenoj zaštiti'. Formalized in MH-588.

Delegation. Law čl. 55 st. 4: 'Bliži uslovi u pogledu prostora, opreme i kadra za osnivanje i obavljanje zdravstvene
djelatnosti zdravstvenih ustanova iz stava 1. ovog člana, biće utvrđeni pravilnikom federalnog ministra.' Rulebook čl. 1:
'(1) Ovim pravilnikom se uređuju bliži uvjeti prostora, opreme i kadra … (2) Uvjeti prostora, opreme i kadra iz stava (1)
ovog člana predstavljaju minimum uvjeta koje mora ispunjavati zdravstvena ustanova.'

Dates (the generated module `BihLaw.Validity.Generated.FbihPravilnikOBlizimUvjetimaProstoraOpremeIKadraZaOsnivanjeI`,
from `meta.json` `validity`). Rulebook čl. 29 is the text of 1/26 čl. 1 (published 9. 1. 2026, in force 17. 1. 2026),
applied from 1. 1. 2027 (1/26 čl. 21: 'a počet će se primjenjivati 01.01.2027. godine'): `group1`. The 5/20 text of čl. 29
still allowed 'doktor medicine sa završenom dodatnom edukacijom iz porodične medicine' and agreed with the law. 1/26
čl. 20 tač. b lets a dom zdravlja that meets the new conditions apply them during 2026, a day the act does not fix; that
early start is not modelled (it can only widen the window). Law čl. 87 is the text of 46/10, in force since August 2010
and not amended (75/13 replaces only čl. 53); it is left undated.

Law čl. 87 st. 1: 'U ambulanti porodične medicine radi tim porodične medicine.' St. 2: 'Tim porodične medicine čini
specijalista porodične medicine i najmanje jedna medicinska sestra-tehničar, koja ima dodatnu edukaciju iz porodične
medicine.' St. 3: 'Izuzetno od stava 2. ovog člana, tim porodične medicine može da čini specijalista druge grane medicine
sa dodatnom edukacijom iz porodične medicine, odnosno doktor medicine sa dodatnom edukacijom iz porodične medicine i
najmanje jedna medicinska sestra-tehničar, koja ima dodatnu edukaciju iz porodične medicine.' čl. 86 st. 2: 'Ambulanta
porodične medicine može se organizovati kao dio doma zdravlja ili privatna praksa.'
Rulebook čl. 29 (1/26): 'Usluge zdravstvene zaštite u ambulanti porodične medicine pruža tim porodične medicine: jedan
doktor medicine specijalista porodične medicine ili doktor medicine specijalista druge grane medicine sa završenom
dodatnom edukacijom iz porodične medicine, jedna medicinska sestra/tehničar SSS sa završenom edukacijom iz porodične
medicine (PAT) i 0,33 medicinska sestra/tehničar općeg smjera sa završenim prvim ciklusom VSS, a za poslove promocije
zdravlja i prevencije bolesti.'

Modelling choices.
* Situation: a family medicine clinic (ambulanta porodične medicine) and whether it is run by a health institution (a
  dom zdravlja; the rulebook governs health institutions, čl. 1, not private practice), and the day on which its team
  works. Conduct: the qualification of the team's doctor.
* The nurses are left out of the conduct. The law sets a floor ('najmanje jedna medicinska sestra-tehničar'), which the
  rulebook's one PAT nurse and its 0,33 VSS nurse meet, so the nurse requirements of the two texts can be met together;
  the rulebook's additional 0,33 VSS nurse is read as a more detailed staffing condition čl. 55 st. 4 allows, not as a
  collision. The claim is the doctor alone.
* Law čl. 87 st. 3 is a permission ('Izuzetno od stava 2. … može da čini'): the team's doctor may be a specialist of
  another branch with the additional training or a doctor of medicine with the additional training ('odnosno' read as
  'or', as the two alternatives are different persons).
* Rulebook čl. 29 with čl. 1 st. 2 is a duty: a health institution's team must have a family-medicine specialist or a
  specialist of another branch with completed additional training. A doctor of medicine without specialisation is
  neither.
* Law čl. 55 st. 4 ('Bliži uslovi … kadra') is not read as a power to take away a team composition the law itself
  allows; it is no clause the law's permission yields to, so `yields` stays unset. Law čl. 238 st. 1 (until the family
  medicine model is established 'mogu obavljati i doktori medicine') points the same way as čl. 87 st. 3 and is not
  needed for the claim.
* The rulebook norm is dated with `group1` (`Norm.dated`, time = the day the team works).
* Bylaw against law, neither yields: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih0456

open BihLaw

/-- A family medicine clinic and the day its team works. -/
structure Clinic where
  /-- An ambulanta porodične medicine (law čl. 86, 87; rulebook čl. 29). -/
  familyMedicine : Bool
  /-- Run by a health institution (a dom zdravlja), not a private practice (law čl. 86 st. 2; rulebook čl. 1). -/
  healthInstitution : Bool
  /-- The day the team works. -/
  day : Date
  deriving Repr

/-- The qualification of the team's doctor. -/
inductive Doctor where
  /-- A specialist of family medicine. -/
  | familySpecialist
  /-- A specialist of another branch with (completed) additional training in family medicine. -/
  | otherSpecialistTrained
  /-- A specialist of another branch without that training. -/
  | otherSpecialistUntrained
  /-- A doctor of medicine without specialisation, with the additional training in family medicine. -/
  | doctorTrained
  /-- A doctor of medicine without specialisation and without that training. -/
  | doctorUntrained
  deriving DecidableEq, Repr

/-- The team, as far as the claim goes: its doctor. -/
structure Team where
  doctor : Doctor
  deriving DecidableEq, Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Službene novine Federacije BiH 46/10, 75/13", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o bližim uvjetima prostora, opreme i kadra za osnivanje i obavljanje zdravstvene djelatnosti u zdravstvenim ustanovama",
    gazette := "Službene novine Federacije BiH 5/20, 1/26", article }

/-- Law čl. 87 st. 3: "Izuzetno od stava 2. ovog člana, tim porodične medicine može da čini specijalista druge grane
medicine sa dodatnom edukacijom iz porodične medicine, odnosno doktor medicine sa dodatnom edukacijom iz porodične
medicine i najmanje jedna medicinska sestra-tehničar, koja ima dodatnu edukaciju iz porodične medicine."

Conditions encoded: a family medicine clinic. Allowed: a team whose doctor is a specialist of another branch or a doctor
of medicine, either with the additional training. -/
def teamPermission : Norm Clinic Team :=
  { source := lawSrc "čl. 87 st. 3"
    scope := fun c => c.familyMedicine = true
    deontic := .permission fun _ t => t.doctor = .otherSpecialistTrained ∨ t.doctor = .doctorTrained }

/-- Rulebook čl. 29 (1/26), with čl. 1 st. 2: "Usluge zdravstvene zaštite u ambulanti porodične medicine pruža tim
porodične medicine: jedan doktor medicine specijalista porodične medicine ili doktor medicine specijalista druge grane
medicine sa završenom dodatnom edukacijom iz porodične medicine, …"; "Uvjeti … predstavljaju minimum uvjeta koje mora
ispunjavati zdravstvena ustanova."

Conditions encoded: a family medicine clinic of a health institution. Compliant: the team's doctor is a family-medicine
specialist or a specialist of another branch with completed additional training. Undated; `teamRuleDated` adds 1/26's
dates. -/
def teamRule : Norm Clinic Team :=
  { source := rulebookSrc "čl. 29"
    scope := fun c => c.familyMedicine = true ∧ c.healthInstitution = true
    deontic := .duty fun _ t => t.doctor = .familySpecialist ∨ t.doctor = .otherSpecialistTrained }

/-- The dates of rulebook čl. 29 as written by 1/26: applied from 1. 1. 2027, read on the day the team works. -/
def τ29 : Temporal Clinic :=
  { validity := BihLaw.Validity.Generated.FbihPravilnikOBlizimUvjetimaProstoraOpremeIKadraZaOsnivanjeI.group1 Clinic,
    source := BihLaw.Validity.Generated.FbihPravilnikOBlizimUvjetimaProstoraOpremeIKadraZaOsnivanjeI.src "čl. 21 of 1/26",
    time := Clinic.day }

/-- Rulebook čl. 29, governing only from 1. 1. 2027. -/
def teamRuleDated : Norm Clinic Team := teamRule.dated τ29

/-- Witness: the family medicine clinic of a dom zdravlja on 1 March 2027. -/
def witness : Clinic := { familyMedicine := true, healthInstitution := true, day := ⟨2027, 3, 1⟩ }

theorem governs_of (c : Clinic) (h : (⟨2027, 1, 1⟩ : Date) ≤ c.day) : τ29.Governs c :=
  ⟨h, Or.inl trivial⟩

theorem collide_of (c : Clinic) (hf : c.familyMedicine = true) (hi : c.healthInstitution = true)
    (hd : (⟨2027, 1, 1⟩ : Date) ≤ c.day) : Collide teamRuleDated teamPermission c :=
  ⟨Norm.dated_applies.2 ⟨Norm.applies_of_no_exceptions rfl ⟨hf, hi⟩, governs_of c hd⟩,
    Norm.applies_of_no_exceptions rfl hf,
    ⟨⟨.doctorTrained⟩, Or.inr rfl, fun h => by rcases h with h | h <;> exact Doctor.noConfusion h⟩⟩

theorem collide : Collide teamRuleDated teamPermission witness :=
  collide_of witness rfl rfl (by decide)

/-- The witness in words: on 1 March 2027 a dom zdravlja runs a family medicine clinic whose team is a doctor of
medicine without specialisation who has completed the additional training in family medicine, an SSS nurse with the PAT
training and a third of a VSS nurse for promotion and prevention. Law čl. 87 st. 3 allows such a team ('tim porodične
medicine može da čini … doktor medicine sa dodatnom edukacijom iz porodične medicine'). Rulebook čl. 29 as replaced by
1/26, applied from 1. 1. 2027, makes a family-medicine specialist or a trained specialist of another branch a minimum
condition the institution must meet, so the team fails it. The rulebook forbids what the law allows. It is a bylaw of
the law and neither yields, so no reconciling rule decides (*lex superior* names the law). -/
theorem conflict : GenuineConflict teamRuleDated teamPermission :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: before 1. 1. 2027 the new čl. 29 does not govern; nothing collides (1/26 čl. 20 tač. b, an earlier start
during 2026 for a dom zdravlja that meets the new conditions, is not modelled). -/
theorem no_collision_before_2027 (c : Clinic) (h : c.day < (⟨2027, 1, 1⟩ : Date)) :
    ¬ Collide teamRuleDated teamPermission c := by
  intro ⟨ha, _, _⟩
  have hg := (Norm.dated_applies.1 ha).2
  have h1 : (⟨2027, 1, 1⟩ : Date).key ≤ c.day.key := hg.1
  have h2 : c.day.key < (⟨2027, 1, 1⟩ : Date).key := h
  omega

/-- Control: a team led by a trained specialist of another branch meets both texts; only the doctor of medicine without
specialisation is allowed by the law and refused by the rulebook. -/
theorem collision_only_doctorTrained (t : Team) (hp : t.doctor = .otherSpecialistTrained ∨ t.doctor = .doctorTrained)
    (hn : ¬ (t.doctor = .familySpecialist ∨ t.doctor = .otherSpecialistTrained)) : t.doctor = .doctorTrained := by
  rcases hp with h | h
  · exact absurd (Or.inr h) hn
  · exact h

/-- Control: a private practice is outside the rulebook (it governs health institutions); nothing collides. -/
theorem no_collision_private_practice (c : Clinic) (h : c.healthInstitution = false) :
    ¬ Collide teamRuleDated teamPermission c := by
  intro ⟨ha, _, _⟩
  have hi := ((Norm.dated_applies.1 ha).1).1.2
  rw [h] at hi
  exact Bool.noConfusion hi

end BihLaw.Findings.Bih0456
