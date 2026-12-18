import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Temporal
import BihLaw.Validity.Generated.FbihPravilnikOBlizimUvjetimaProstoraOpremeIKadraZaOsnivanjeI

/-!
# BIH-0456, cross-check (MH-590)

Second formalization, written without reading `BihLaw.Findings.Bih0456` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**Law.** Zakon o zdravstvenoj zaštiti (Službene novine Federacije BiH 46/10, 75/13):

* čl. 86 st. 1–2: the family medicine clinic (ambulanta porodične medicine) gives primary care; it "može se
  organizovati kao dio doma zdravlja ili privatna praksa".
* čl. 87 st. 1: "U ambulanti porodične medicine radi tim porodične medicine."; st. 2: the team is "specijalista
  porodične medicine i najmanje jedna medicinska sestra-tehničar, koja ima dodatnu edukaciju iz porodične
  medicine."
* čl. 87 st. 3: "Izuzetno od stava 2. ovog člana, tim porodične medicine može da čini specijalista druge grane
  medicine sa dodatnom edukacijom iz porodične medicine, odnosno doktor medicine sa dodatnom edukacijom iz porodične
  medicine i najmanje jedna medicinska sestra-tehničar, koja ima dodatnu edukaciju iz porodične medicine."
* čl. 238 st. 1 (transitional): "Do uspostavljanja modela porodične medicine na teritoriji Federacije poslove i
  zadatke porodične medicine mogu obavljati i doktori medicine, odnosno specijalisti opšte medicine." It widens
  who may do family-medicine work for a time; it takes nothing from čl. 87 st. 3 and is not encoded (it would only
  add permissions on the law's side).

*Reading.* St. 3 is a permission: a team may be made of a doctor of medicine (without specialisation) with
additional family-medicine training and at least one nurse with that training. "Izuzetno" names no further
condition (no shortage of specialists, no time limit), so none is encoded. Čl. 55 st. 4 (the rulebook "bliži
uslovi … kadra") is a delegation to regulate in more detail, not a clause by which čl. 87 st. 3 gives way.

**Bylaw.** Pravilnik o bližim uvjetima prostora, opreme i kadra za osnivanje i obavljanje zdravstvene djelatnosti
u zdravstvenim ustanovama (Službene novine Federacije BiH 5/20, 1/26), which sets the minimum conditions health
institutions must meet (čl. 1 st. 1–2), čl. 29 as replaced by 1/26 čl. 1: "Usluge zdravstvene zaštite u ambulanti
porodične medicine pruža tim porodične medicine: jedan doktor medicine specijalista porodične medicine ili doktor
medicine specijalista druge grane medicine sa završenom dodatnom edukacijom iz porodične medicine, jedna medicinska
sestra/tehničar SSS sa završenom edukacijom iz porodične medicine (PAT) i 0,33 medicinska sestra/tehničar općeg
smjera sa završenim prvim ciklusom VSS, a za poslove promocije zdravlja i prevencije bolesti."

*Reading.* The team's doctor must be a specialist (of family medicine, or of another branch with the additional
training); a doctor without specialisation does not meet it, however the "minimum" of čl. 1 st. 2 is read (a team
may have more, not a lesser doctor). Applied from 1. 1. 2027 (1/26 čl. 21 "a počet će se primjenjivati 01.01.2027.
godine"; generated validity `group1`); 1/26 čl. 20 b lets a dom zdravlja start earlier, which does not matter for a
witness dated after 1. 1. 2027. The rulebook binds health institutions (čl. 1), so the witness is a clinic of a dom
zdravlja, not a private practice.

**Priority.** A law and its bylaw, neither yielding: `unsettled_of_rank_ne` (dating changes no priority rule).

**Conduct.** The composition of the clinic's team.
-/

namespace BihLaw.Findings.Bih0456CrossCheck

open BihLaw

inductive Doctor where
  | specialistFamilyMedicine
  | specialistOtherWithTraining
  | specialistOtherWithoutTraining
  /-- a doctor of medicine without specialisation, with additional family-medicine training -/
  | doctorWithTraining
  | doctorWithoutTraining
  deriving Repr, DecidableEq

structure Situation where
  /-- a family medicine clinic in the Federation (čl. 86) -/
  familyMedicineClinic : Bool
  /-- the clinic is part of a health institution (a dom zdravlja), not a private practice -/
  inHealthInstitution : Bool
  /-- the day on which the team works -/
  day : Date
  deriving Repr, DecidableEq

structure Conduct where
  /-- the team's doctor -/
  doctor : Doctor
  /-- nurses/technicians (SSS) with family-medicine training (PAT) -/
  nursesFamilyMedicine : Nat
  /-- the share, in hundredths of a full post, of a general nurse with a first-cycle degree (VSS) for health
  promotion and prevention -/
  vssNurseHundredths : Nat
  deriving Repr, DecidableEq

def zakon (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Službene novine Federacije BiH 46/10, 75/13", article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o bližim uvjetima prostora, opreme i kadra za osnivanje i obavljanje zdravstvene djelatnosti u zdravstvenim ustanovama",
    gazette := "Službene novine Federacije BiH 5/20, 1/26", article }

/-- Zakon čl. 87 st. 3: "Izuzetno od stava 2. ovog člana, tim porodične medicine može da čini specijalista druge
grane medicine sa dodatnom edukacijom iz porodične medicine, odnosno doktor medicine sa dodatnom edukacijom iz
porodične medicine i najmanje jedna medicinska sestra-tehničar, koja ima dodatnu edukaciju iz porodične medicine."
Conditions: a family medicine clinic. Permission: a team of such a doctor and at least one trained nurse. -/
def lawTeam : Norm Situation Conduct :=
  { source := zakon "čl. 87 st. 3",
    scope := fun s => s.familyMedicineClinic = true,
    deontic := .permission fun _ c =>
      (c.doctor = .specialistOtherWithTraining ∨ c.doctor = .doctorWithTraining) ∧ 1 ≤ c.nursesFamilyMedicine }

/-- Pravilnik čl. 29 (1/26): "… pruža tim porodične medicine: jedan doktor medicine specijalista porodične
medicine ili doktor medicine specijalista druge grane medicine sa završenom dodatnom edukacijom iz porodične
medicine, jedna medicinska sestra/tehničar SSS sa završenom edukacijom iz porodične medicine (PAT) i 0,33 medicinska
sestra/tehničar općeg smjera …". Conditions: a family medicine clinic of a health institution. Duty: a specialist
doctor, a PAT nurse and 0,33 of a VSS nurse (at least, čl. 1 st. 2). -/
def bylawTeam : Norm Situation Conduct :=
  { source := pravilnik "čl. 29",
    scope := fun s => s.familyMedicineClinic = true ∧ s.inHealthInstitution = true,
    deontic := .duty fun _ c =>
      (c.doctor = .specialistFamilyMedicine ∨ c.doctor = .specialistOtherWithTraining) ∧
        1 ≤ c.nursesFamilyMedicine ∧ 33 ≤ c.vssNurseHundredths }

/-- čl. 29 governs from 1. 1. 2027 (`group1` of the generated validity module), by the day the team works. -/
def τ29 : Temporal Situation :=
  { validity := Validity.Generated.FbihPravilnikOBlizimUvjetimaProstoraOpremeIKadraZaOsnivanjeI.group1 Situation,
    source := pravilnik "čl. 29; 1/26 čl. 21", time := fun s => s.day }

def bylawTeamDated : Norm Situation Conduct := bylawTeam.dated τ29

/-- A family medicine clinic of a dom zdravlja in the Federation, on 15. 1. 2027. -/
def witness : Situation :=
  { familyMedicineClinic := true, inHealthInstitution := true, day := ⟨2027, 1, 15⟩ }

theorem law_applies : lawTeam.applies witness :=
  Norm.applies_of_no_exceptions rfl rfl

theorem governs29 : τ29.Governs witness :=
  ⟨show (⟨2027, 1, 1⟩ : Date) ≤ witness.day by decide, Or.inl trivial⟩

theorem bylaw_applies : bylawTeamDated.applies witness :=
  Norm.dated_applies.2 ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, governs29⟩

/-- A team of a doctor of medicine without specialisation with family-medicine training, one PAT nurse and a
third of a VSS nurse: the law allows it, the rulebook does not (its doctor is no specialist). -/
theorem clash : Deontic.Clash lawTeam.deontic bylawTeamDated.deontic witness := by
  refine ⟨⟨.doctorWithTraining, 1, 33⟩, ⟨Or.inr rfl, by decide⟩, ?_⟩
  intro ⟨h, _⟩
  rcases h with h | h <;> exact Doctor.noConfusion h

theorem unsettled : ¬ Settled lawTeam bylawTeamDated ∧ ¬ Settled bylawTeamDated lawTeam :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- A family medicine clinic of a dom zdravlja, on 15. 1. 2027, whose team is a doctor of medicine without
specialisation who has the additional family-medicine training, with a PAT nurse and a third of a VSS nurse. The
law allows such a team (čl. 87 st. 3); the rulebook, applied from 1. 1. 2027, requires the team's doctor to be a
specialist (čl. 29). A law and its bylaw, neither yielding: genuine (the bylaw is unlawful where it collides). -/
theorem conflict : GenuineConflict lawTeam bylawTeamDated :=
  ⟨witness, ⟨law_applies, bylaw_applies, clash⟩, unsettled⟩

/-! ## Controls -/

/-- Before 1. 1. 2027 the new čl. 29 does not govern: no collision with it. -/
theorem no_collision_2026 :
    ¬ Collide lawTeam bylawTeamDated { witness with day := ⟨2026, 12, 31⟩ } := by
  intro ⟨_, hb, _⟩
  have hg := (Norm.dated_applies.1 hb).2
  exact absurd (show (⟨2027, 1, 1⟩ : Date) ≤ ⟨2026, 12, 31⟩ from hg.1) (by decide)

/-- A specialist of another branch with the training is allowed by both: the permission's other arm does not
clash. -/
theorem specialist_other_ok :
    (match bylawTeamDated.deontic with
      | .duty f => f witness ⟨.specialistOtherWithTraining, 1, 33⟩
      | .permission _ => False) := by
  simp only [bylawTeamDated, Norm.dated, bylawTeam]; decide

/-- A private practice is outside the rulebook (čl. 1: health institutions). -/
theorem no_collision_private_practice :
    ¬ Collide lawTeam bylawTeamDated { witness with inHealthInstitution := false } := by
  intro ⟨_, hb, _⟩
  have h := (Norm.dated_applies.1 hb).1.1.2
  exact Bool.noConfusion h

end BihLaw.Findings.Bih0456CrossCheck
