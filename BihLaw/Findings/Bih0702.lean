import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0702: the term of the governing board members the university senate appoints: four years (Okvirni zakon o visokom obrazovanju čl. 15 st. 2) vs tied to the term of the founder's members, a replacement serving only the rest of the board's term (ZDK Zakon o visokom obrazovanju čl. 52 st. 5, čl. 53 st. 4)

Formalized in MH-749.

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09):
* čl. 14 st. 1: 'Odgovornost za poslovanje licencirane javne visokoškolske ustanove nosi upravni odbor univerziteta ili
  visoke škole (u daljnjem tekstu: upravni odbor).'
* čl. 15 st. 1: the founder appoints at least a third of the members, 'a ostale imenuje senat'.
* čl. 15 st. 2: 'Senat univerziteta imenuje i razrješava članove upravnog odbora na mandat od četiri godine, u javnoj i
  transparentnoj proceduri javnog konkursa.'

Zakon o visokom obrazovanju (Službene novine Zeničko-dobojskog kantona 12/22, 15/24 – autentično tumačenje, 5/25, 12/26,
19/26):
* čl. 52 st. 3: at a public institution the Government appoints the founder's members; two staff members and one student
  'imenuje senat visokoškolske ustanove u javnoj i transparentnoj proceduri javnog konkursa'.
* čl. 52 st. 5 (5/25): 'Mandat članova upravnog odbora koje imenuje osnivač je četiri godine, a mandat članova upravnog
  odbora koje imenuje senat je vezan za mandat članova upravnog odbora koje imenuje osnivač.'
* čl. 53 st. 4 (5/25): 'Mandat člana upravnog odbora koji je imenovan na mjesto razriješenog člana upravnog odbora iz
  stavova (2) i (3) ovog člana, traje do isteka mandata aktuelnog upravnog odbora.' St. 3 is the dismissal of a member the
  senate appoints.
* čl. 50: a private institution's organs, the length of their terms included, are left to its statute.

Modelling choices.
* Situation: one member of the board being appointed at an institution in the canton, with `monthsRun`, the full months of
  the founder members' four-year term already run when the member's own term begins.
* Conduct: the term, in months, the appointing act gives. Four years are 48 months.
* Framework: a fixed term, as in the certified BIH-0322, not a ceiling. A ceiling would remove the collision.
* ZDK čl. 52 st. 5 (`Reading`):
  - `.endsTogether`, on which the theorem rests: 'vezan za mandat' means the terms run out together. Before 5/25 st. 4
    read 'Mandat članova upravnog odbora je četiri godine.' for every member; the new words change something only on this
    reading, and čl. 53 st. 4 speaks of one 'mandat aktuelnog upravnog odbora'.
  - `.sameLength`: tied only in length, so also four years. `no_collision_sameLength` proves that then nothing collides.
* čl. 53 st. 4 needs no such reading: `conflict_replacement` proves the collision for a replacement separately.
* Binding force: framework čl. 63 st. 1 ('kantonalni zakoni iz oblasti visokog obrazovanja uskladit će se s odredbama
  ovog zakona'). Whether the State could bind the cantons in higher education is a constitutional question this module
  does not decide. No clause of either act orders the norms: ZDK čl. 155 calls in the framework law only for matters the
  ZDK law does not regulate, framework čl. 63 st. 2 leaves to the cantons only what the framework does not regulate, and
  both regulate this matter. Hence `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih0702

/-- A member of the governing board of a higher education institution in Zeničko-dobojski kanton being appointed. -/
structure Appointment where
  /-- The institution is licensed ('licencirane', framework čl. 14 st. 1). -/
  licensed : Bool
  /-- The institution is public ('javne', framework čl. 14 st. 1); otherwise it is private (ZDK čl. 18 st. 3). -/
  isPublic : Bool
  /-- The institution is a university ('Senat univerziteta', framework čl. 15 st. 2). -/
  university : Bool
  /-- A theological institution, outside both laws. -/
  theological : Bool
  /-- The senate appoints the member. -/
  bySenate : Bool
  /-- The member takes the place of a dismissed member (ZDK čl. 53 st. 4). -/
  replacesDismissed : Bool
  /-- Months of the founder members' term already run when this member's term begins. -/
  monthsRun : Nat
  deriving Repr

/-- How 'vezan za mandat članova … koje imenuje osnivač' (ZDK čl. 52 st. 5) is read. -/
inductive Reading where
  /-- The terms run out together. -/
  | endsTogether
  /-- The terms have the same length. -/
  | sameLength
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
def frameworkTheological : Exception Appointment :=
  { source := frameworkSource "čl. 65 st. 1", holds := fun s => s.theological = true }

/-- ZDK čl. 154 st. 1: 'Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije.' -/
def zdkTheological : Exception Appointment :=
  { source := zdkSource "čl. 154 st. 1", holds := fun s => s.theological = true }

/-- ZDK čl. 50: 'Nadležnost, broj, sastav, trajanje mandata, … organa privatne visokoškolske ustanove, uređuje se
statutom'. -/
def zdkPrivate : Exception Appointment :=
  { source := zdkSource "čl. 50", holds := fun s => s.isPublic = false }

/-- Framework čl. 15 st. 2 with čl. 14 st. 1: 'Senat univerziteta imenuje … članove upravnog odbora na mandat od četiri
godine'. Conditions encoded: a member of the board of a licensed public university, appointed by its senate. Exception:
čl. 65 st. 1. Compliant: a term of 48 months. -/
def framework : Norm Appointment Nat :=
  { source := frameworkSource "čl. 15 st. 2"
    scope := fun s => s.licensed = true ∧ s.isPublic = true ∧ s.university = true ∧ s.bySenate = true
    exceptions := [frameworkTheological]
    deontic := .duty fun _ term => term = 48 }

/-- ZDK čl. 52 st. 5: 'mandat članova upravnog odbora koje imenuje senat je vezan za mandat članova upravnog odbora koje
imenuje osnivač', the latter being four years. Conditions encoded: a member the senate appoints while the founder members'
term runs. Exceptions: čl. 50, čl. 154 st. 1. Compliant, `.endsTogether`: the part of the 48 months still to run;
`.sameLength`: 48 months. -/
def zdkTied (r : Reading) : Norm Appointment Nat :=
  { source := zdkSource "čl. 52 st. 5"
    scope := fun s => s.bySenate = true ∧ s.monthsRun < 48
    exceptions := [zdkPrivate, zdkTheological]
    deontic := .duty fun s term =>
      match r with
      | .endsTogether => s.monthsRun + term = 48
      | .sameLength => term = 48 }

/-- ZDK čl. 53 st. 4: 'Mandat člana upravnog odbora koji je imenovan na mjesto razriješenog člana … traje do isteka mandata
aktuelnog upravnog odbora.' Conditions encoded: a member appointed in place of a dismissed one while the board's term runs.
Exceptions: čl. 50, čl. 154 st. 1. Compliant: the part of the 48 months still to run. -/
def zdkReplacement : Norm Appointment Nat :=
  { source := zdkSource "čl. 53 st. 4"
    scope := fun s => s.replacesDismissed = true ∧ s.monthsRun < 48
    exceptions := [zdkPrivate, zdkTheological]
    deontic := .duty fun s term => s.monthsRun + term = 48 }

/-- Witness (a): the Government appoints the founder's four members of a licensed public university's board; the senate's
public competition ends three months later, and it then appoints a staff member. -/
def witness : Appointment :=
  { licensed := true, isPublic := true, university := true, theological := false, bySenate := true,
    replacesDismissed := false, monthsRun := 3 }

/-- Witness (b): the senate appoints a staff member in place of one dismissed two years into the board's term. -/
def replacementWitness : Appointment := { witness with replacesDismissed := true, monthsRun := 24 }

theorem framework_applies : framework.applies witness :=
  ⟨⟨rfl, rfl, rfl, rfl⟩, by simp [framework, frameworkTheological, witness]⟩

theorem zdk_applies (r : Reading) : (zdkTied r).applies witness :=
  ⟨⟨rfl, by decide⟩, by simp [zdkTied, zdkPrivate, zdkTheological, witness]⟩

/-- Witness (a): the framework gives the staff member 48 months; under the ZDK law the term ends with the founder members',
after 45. One appointment has one term. Different legal orders and no deferring clause: genuine, on the reading that the
terms run out together. -/
theorem conflict : GenuineConflict framework (zdkTied .endsTogether) := by
  refine ⟨witness, ⟨framework_applies, zdk_applies _, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro term ⟨h1, h2⟩
  have h1 : term = 48 := h1
  have h2 : 3 + term = 48 := h2
  omega

/-- Witness (b): the framework gives the replacement 48 months, ZDK čl. 53 st. 4 the remaining 24. -/
theorem conflict_replacement : GenuineConflict framework zdkReplacement := by
  refine ⟨replacementWitness, ⟨⟨⟨rfl, rfl, rfl, rfl⟩, ?_⟩, ⟨⟨rfl, by decide⟩, ?_⟩, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · simp [framework, frameworkTheological, replacementWitness, witness]
  · simp [zdkReplacement, zdkPrivate, zdkTheological, replacementWitness, witness]
  · intro term ⟨h1, h2⟩
    have h1 : term = 48 := h1
    have h2 : 24 + term = 48 := h2
    omega

/-- On the other reading of čl. 52 st. 5 a term of 48 months honours both, whenever the member is appointed. -/
theorem no_collision_sameLength (s : Appointment) : ¬ Collide framework (zdkTied .sameLength) s :=
  fun ⟨_, _, h⟩ => h 48 ⟨rfl, rfl⟩

/-- Control: where all members' terms begin together, 48 months honours both on either reading. -/
theorem no_collision_same_start (r : Reading) (s : Appointment) (h0 : s.monthsRun = 0) :
    ¬ Collide framework (zdkTied r) s := by
  intro ⟨_, _, h⟩
  refine h 48 ⟨rfl, ?_⟩
  cases r with
  | endsTogether => show s.monthsRun + 48 = 48; omega
  | sameLength => rfl

end BihLaw.Findings.Bih0702
