import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0708: the experts who assess an institution or programme for accreditation: appointed by the Agency on the education authorities' proposal (Okvirni zakon o visokom obrazovanju čl. 49) vs appointed by the cantonal Ministry (ZDK Zakon o visokom obrazovanju čl. 32 st. 3)

Formalized in MH-749.

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09), čl. 49: 'U oblasti
akreditacije, Agencija je nadležna za:'
* indent 1: 'raspisivanje javnog konkursa za izbor domaćih i međunarodnih stručnjaka za ocjenjivanje i reviziju kvaliteta i
  davanje preporuka o akreditaciji visokoškolskih ustanova, odnosno njihovih studijskih programa (u daljnjem tekstu:
  stručnjaci)';
* indent 4: 'imenovanje komisije stručnjaka, na osnovu prijedloga nadležnih obrazovnih vlasti u pogledu izbora stručnjaka s
  utvrđene liste stručnjaka';
* indent 5: the Agency's recommendation on accreditation rests on that commission's opinion; indent 6: the cantonal ministries
  issue the accreditation decision.

Zakon o visokom obrazovanju (Službene novine Zeničko-dobojskog kantona 12/22, 15/24 – autentično tumačenje, 5/25, 12/26,
19/26), čl. 32:
* st. 1: 'Akreditacija je proces kojim se na osnovu vanjske revizije i ocjene kvaliteta potvrđuje …';
* st. 3: 'Stručnjake za ocjenu i reviziju kvaliteta određene visokoškolske ustanove, odnosno studijskog programa imenuje
  ministarstvo sa liste eksperata koju vodi Agencija.'

Modelling choices.
* Situation: experts to be appointed for an institution or a programme in the canton; whether for its accreditation
  (`accreditation`), and whether it is theological (an `Exception` of each norm).
* Conduct: who issues the act of appointment, whether the education authority proposed the experts, and whether they are from
  the Agency's list. An appointment is one act of one body, as in the certified BIH-0332.
* The same experts: both laws name those who carry out the 'ocjenjivanje (ocjena) i revizija kvaliteta' for accreditation,
  taken from the Agency's list; the framework forms them into a commission.
* Framework: the competence to appoint is read as the Agency's alone, the authorities' part being the proposal the same indent
  gives them.
* ZDK čl. 32 st. 3 (`Reading`):
  - `.appoints`, on which the theorem rests: 'imenuje' is the act of appointment, as in the rest of the law (the Government
    'imenuje' board members, čl. 52 st. 3; the senate 'imenuje' commissions, čl. 56 st. 2 tač. j).
  - `.proposes`: the Ministry's choice is its proposal to the Agency. `no_collision_proposes` proves both are then honoured.
* ZDK čl. 120 st. 2 has the institution accredit its programmes 'u skladu sa ovim zakonom, Okvirnim zakonom o visokom
  obrazovanju i podzakonskim aktima'. It is addressed to the institution and names both laws side by side: it does not make
  čl. 32 st. 3 yield. The witness is the accreditation of an institution, which it does not mention.
* Binding force: framework čl. 63 st. 1 ('kantonalni zakoni iz oblasti visokog obrazovanja uskladit će se s odredbama
  ovog zakona'). Whether the State could bind the cantons in higher education is a constitutional question this module
  does not decide. No clause of either act orders the norms: ZDK čl. 155 calls in the framework law only for matters the
  ZDK law does not regulate, framework čl. 63 st. 2 leaves to the cantons only what the framework does not regulate, and
  both regulate this matter. Hence `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih0708

/-- What the experts assess. -/
inductive Subject where
  | institution
  | programme
  deriving Repr, DecidableEq

/-- Experts to be appointed to assess the quality of an institution or programme in Zeničko-dobojski kanton. -/
structure Assessment where
  subject : Subject
  /-- The assessment is made in the procedure of accreditation (framework čl. 49 st. 1, ZDK čl. 32 st. 1). -/
  accreditation : Bool
  /-- A theological institution, outside both laws. -/
  theological : Bool
  deriving Repr

/-- The body that issues the act of appointment. -/
inductive Appointer where
  /-- Agencija za razvoj visokog obrazovanja i osiguranje kvaliteta -/
  | agency
  /-- the cantonal Ministry of education -/
  | ministry
  deriving Repr, DecidableEq

/-- How the experts are appointed. -/
structure Appointment where
  appointer : Appointer
  /-- The competent education authority proposed the experts. -/
  proposedByAuthority : Bool
  /-- The experts are from the Agency's list. -/
  fromList : Bool
  deriving Repr

/-- How 'imenuje ministarstvo' (ZDK čl. 32 st. 3) is read. -/
inductive Reading where
  /-- The Ministry issues the act of appointment. -/
  | appoints
  /-- The Ministry chooses the experts it proposes to the Agency. -/
  | proposes
  deriving Repr, DecidableEq

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09",
    article := article }

def zdkSource (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law,
    act := "Zakon o visokom obrazovanju",
    gazette := "Službene novine Zeničko-dobojskog kantona 12/22, 15/24 – autentično tumačenje, 5/25, 12/26, 19/26",
    article := article }

/-- Framework čl. 65 st. 1: 'Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije.' -/
def frameworkTheological : Exception Assessment :=
  { source := frameworkSource "čl. 65 st. 1", holds := fun s => s.theological = true }

/-- ZDK čl. 154 st. 1: 'Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije.' -/
def zdkTheological : Exception Assessment :=
  { source := zdkSource "čl. 154 st. 1", holds := fun s => s.theological = true }

/-- Framework čl. 49 st. 1, indent 4: the Agency is competent for 'imenovanje komisije stručnjaka, na osnovu prijedloga
nadležnih obrazovnih vlasti u pogledu izbora stručnjaka s utvrđene liste stručnjaka'. Conditions encoded: 'u oblasti
akreditacije', of an institution or a programme (indent 1). Exception: čl. 65 st. 1. Compliant: the Agency appoints, on the
authority's proposal, from the list. -/
def framework : Norm Assessment Appointment :=
  { source := frameworkSource "čl. 49"
    scope := fun s => s.accreditation = true
    exceptions := [frameworkTheological]
    deontic := .duty fun _ a => a.appointer = .agency ∧ a.proposedByAuthority = true ∧ a.fromList = true }

/-- ZDK čl. 32 st. 3: 'Stručnjake za ocjenu i reviziju kvaliteta određene visokoškolske ustanove, odnosno studijskog programa
imenuje ministarstvo sa liste eksperata koju vodi Agencija.' Conditions encoded: the assessment is for accreditation (the
article's subject, st. 1), of an institution or a programme. Exception: čl. 154 st. 1. Compliant: the Ministry appoints
(`.appoints`) or proposes (`.proposes`), from the list. -/
def zdkLaw (r : Reading) : Norm Assessment Appointment :=
  { source := zdkSource "čl. 32 st. 3"
    scope := fun s => s.accreditation = true
    exceptions := [zdkTheological]
    deontic := .duty fun _ a =>
      (match r with
        | .appoints => a.appointer = .ministry
        | .proposes => a.proposedByAuthority = true) ∧ a.fromList = true }

/-- Witness: a university in the canton applies to the Ministry for a new accreditation (ZDK čl. 33 st. 1, 3), and experts
are to be appointed to assess it. -/
def witness : Assessment := { subject := .institution, accreditation := true, theological := false }

theorem framework_applies : framework.applies witness :=
  ⟨rfl, by simp [framework, frameworkTheological, witness]⟩

theorem zdk_applies (r : Reading) : (zdkLaw r).applies witness :=
  ⟨rfl, by simp [zdkLaw, zdkTheological, witness]⟩

/-- The framework makes the Agency the body that appoints the experts, the ZDK law the Ministry. One appointment, one
appointing body: no conduct honours both. Different legal orders and no deferring clause: genuine, on the reading that
'imenuje' is the appointment. -/
theorem conflict : GenuineConflict framework (zdkLaw .appoints) :=
  ⟨witness, ⟨framework_applies, zdk_applies _,
    fun _ ⟨h1, h2⟩ => Appointer.noConfusion (h1.1.symm.trans h2.1)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- On the other reading the Agency's appointment of the experts the Ministry proposed from the list honours both. -/
theorem no_collision_proposes (s : Assessment) : ¬ Collide framework (zdkLaw .proposes) s :=
  fun ⟨_, _, h⟩ => h ⟨.agency, true, true⟩ ⟨⟨rfl, rfl, rfl⟩, rfl, rfl⟩

end BihLaw.Findings.Bih0708
