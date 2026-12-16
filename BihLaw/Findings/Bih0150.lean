import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0150 (rejected): any doctor of medicine in a family medicine team refers to MR and CT (Pravilnik o postupku ostvarivanja prava čl. 4 st. 1, čl. 10 st. 4, čl. 11 tač. 1) vs access to diagnostics on the proposal of a 'specijalista porodične medicine' (ZZO čl. 31 st. 1)

Zakon o obaveznom zdravstvenom osiguranju (RS; Službeni glasnik Republike Srpske 93/22, 132/22, 67/26;
not an official consolidated text, the corpus's consolidation) and the Minister's Правилник о поступку
остваривања права на здравствену заштиту у Републици Српској (53/25 with 105/26 applied). Examined in MH-128.

ZZO čl. 31 st. 1 gives access to diagnostic procedures (CT and MR among them, st. 2) 'na prijedlog doktora
medicine specijaliste porodične medicine, doktora medicine specijaliste pedijatrije, doktora medicine
specijaliste ginekologije i akušerstva ili doktora stomatologije kod kojeg je registrovan'. The rulebook
registers insured persons with a 'доктор медицине у тиму породичне медицине' (čl. 4 st. 1) and lets the Fund
authorise that doctor, through a code, to refer 'на терет средстава обавезног здравственог осигурања' to MR
and CT (čl. 10 st. 4, čl. 11 tač. 1 al. 4). The RS Zakon o zdravstvenoj zaštiti lets a family medicine team be
led by a doctor of medicine without specialisation (čl. 58 st. 6).

Read literally, 'specijaliste porodične medicine' excludes such a doctor, and the rulebook allows a referral at
the expense of insurance that the law does not give (`literal_collides`). But the ZZO itself uses those words
as the name of the doctor of the family medicine team with whom the person is registered, whoever leads it:
* čl. 74 st. 1 gives the establishment of temporary incapacity of up to 30 days to the 'doktor medicine u timu
  porodične medicine kod kojeg je lice registrovano'; st. 7 tač. 1 calls the same doctor 'ovlašćenog doktora
  medicine specijaliste porodične medicine koji je utvrđivao privremenu spriječenost za rad u trajanju do 30
  dana';
* čl. 76 st. 2 to 4 give the monthly report, the continuation after the commission's extension and the early
  end of the incapacity to the 'doktor medicine specijalista porodične medicine kod kojeg je lice
  registrovano', the doctor who under čl. 74 st. 1 established it;
* access to the primary level is 'preko tima porodične medicine … kod koga je registrovano u skladu sa
  propisom kojim je uređena oblast zdravstvene zaštite' (čl. 29 st. 1), and that law allows the non-specialist
  team leader.
Read strictly, those provisions would leave every person registered with a lawfully led non-specialist team
without an objection to the doctor's assessment (čl. 74 st. 7 tač. 1), without the continuation of čl. 76
st. 3 and without diagnostics at the expense of insurance, against the equality of insured persons in the
exercise of their rights (čl. 2 st. 2). The list in čl. 31 st. 1 names each team by its regular leader (Zakon o
zdravstvenoj zaštiti čl. 58 st. 2–4); it names who proposes, the registered doctor, not a qualification on top
of registration. Read so, the referral the rulebook allows is a proposal of the doctor with whom the person is
registered, and both texts are honoured in every situation (`compatible`).

Modelling choices.
* Situation: a referral to MR or CT by the chosen doctor in a family medicine team: whether the person is
  registered with that doctor in a contracted institution, the doctor's qualification, and whether the Fund
  gave the doctor the MR/CT authority through its code (rulebook čl. 10 st. 4). Restricting the situation to
  referrals from a family medicine team applies to both norms alike.
* Conduct: whether the procedure is performed at the expense of compulsory insurance on the referral.
* The law's duty is written twice: as the candidate read it (`lawLiteral`) and as read here (`lawRead`).
-/

namespace BihLaw.Findings.Bih0150

/-- The qualification of the referring doctor. -/
inductive Qualification where
  | familyMedicineSpecialist
  /-- A doctor of medicine without specialisation (Zakon o zdravstvenoj zaštiti čl. 58 st. 6). -/
  | doctorOfMedicine
  /-- A specialist of another branch leading the team (ibid.). -/
  | otherSpecialist
  deriving Repr, DecidableEq

/-- A referral to MR or CT by a doctor of a family medicine team. -/
structure Referral where
  /-- The insured person is registered with the referring doctor in the family medicine team, in an
  institution under contract with the Fund (rulebook čl. 4 st. 1; ZZO čl. 29 st. 1). -/
  registeredWithReferrer : Bool
  qualification : Qualification
  /-- The Fund gave the doctor, through the code, the authority to refer to MR and CT (rulebook čl. 10
  st. 4, čl. 11 tač. 1 al. 4). -/
  mrCtAuthority : Bool
  deriving Repr

/-- Conduct: the procedure is performed at the expense of compulsory insurance on the referral. -/
abbrev Covered := Bool

def zzoSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o obaveznom zdravstvenom osiguranju",
    gazette := "Službeni glasnik Republike Srpske 93/22, 132/22, 67/26", article }

def rulebookSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о поступку остваривања права на здравствену заштиту у Републици Српској",
    gazette := "Službeni glasnik Republike Srpske 53/25, 105/26", article }

/-- Rulebook čl. 10 st. 4: "Додјелом шифре … Фонд може доктору медицине … према правилима из члана 11. овог
правилника додијелити овлашћење да осигураном лицу на терет средстава обавезног здравственог осигурања …
предложи и/или упути на услуге радиолошке дијагностике – магнетна резонанца … и компјутеризована томографија
…"; čl. 11 tač. 1: "доктору медицине у тиму породичне медицине за: … 4. упућивање на услуге радиолошке
дијагностике – МР и КТ"; čl. 4 st. 1 (registration "код доктора медицине у тиму породичне медицине").

Conditions encoded: the person registered with the referring doctor of the family medicine team, who holds the
MR/CT authority. No condition on the doctor's qualification. Allowed: the procedure at the expense of
insurance. -/
def mrCtReferral : Norm Referral Covered :=
  { source := rulebookSource "čl. 4 st. 1, čl. 10 st. 4, čl. 11 tač. 1"
    scope := fun s => s.registeredWithReferrer = true ∧ s.mrCtAuthority = true
    deontic := .permission fun _ c => c = true }

/-- ZZO čl. 31 st. 1 as the candidate read it: "Osigurano lice pristup dijagnostičkim procedurama ostvaruje …
na prijedlog doktora medicine specijaliste porodične medicine, … kod kojeg je registrovan …", with čl. 71
tač. 7. Compliant: covered only on the proposal of a registered doctor who is a specialist of family
medicine. -/
def lawLiteral : Norm Referral Covered :=
  { source := zzoSource "čl. 31 st. 1, čl. 71 tač. 7"
    scope := fun _ => True
    deontic := .duty fun s c =>
      c = true → s.registeredWithReferrer = true ∧ s.qualification = .familyMedicineSpecialist }

/-- ZZO čl. 31 st. 1 as read here: the proposal of the doctor of the family medicine team with whom the person
is registered (čl. 29 st. 1, čl. 74 st. 1 and st. 7 tač. 1, čl. 76 st. 2–4). Compliant: covered only on the
proposal of the registered doctor. -/
def lawRead : Norm Referral Covered :=
  { source := zzoSource "čl. 31 st. 1, čl. 71 tač. 7"
    scope := fun _ => True
    deontic := .duty fun s c => c = true → s.registeredWithReferrer = true }

/-- The candidate's witness: a person registered with a family medicine team led by a doctor of medicine
without specialisation, who holds the MR/CT authority and refers the person to a CT. -/
def witness : Referral :=
  { registeredWithReferrer := true, qualification := .doctorOfMedicine, mrCtAuthority := true }

/-- On the literal reading the two collide. -/
theorem literal_collides : Collide mrCtReferral lawLiteral witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl trivial,
    true, rfl, fun h => by have := (h rfl).2; cases this⟩

/-- Why rejected: read as the ZZO itself uses 'doktor medicine specijalista porodične medicine' (the doctor
of the family medicine team with whom the person is registered), the law accepts every referral the rulebook
allows; in no situation do they collide. -/
theorem compatible (s : Referral) : ¬ Collide mrCtReferral lawRead s :=
  fun ⟨⟨⟨hreg, _⟩, _⟩, _, _, _, hn⟩ => hn fun _ => hreg

end BihLaw.Findings.Bih0150
