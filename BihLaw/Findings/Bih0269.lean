import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0269 (rejected): the University of Bihać's governing board, the Senate's appointment and the Government's 'konačno imenovanje'

Unsko-sanski kanton, Zakon o Univerzitetu u Bihaću (Službeni glasnik Unsko-sanskog kantona 24/17 – prečišćeni
tekst, 25/17, 19/25):

* čl. 16 st. 2: "Upravni odbor Univerziteta ima devet članova i to pet koje imenuje Vlada Unsko-sanskog kantona u
  javnoj i transparentnoj konkursnoj proceduri i četiri iz reda akademske zajednice koje u javnoj i transparentnoj
  konkursnoj proceduri imenuje Senat Univerziteta u Bihaću."
* čl. 16 st. 3: "Konačno imenovanje Upravnog odbora Univerziteta u Bihaću vrši Vlada Unsko-sanskog kantona."
* čl. 22 st. 1 tač. f: the Senate "imenuje članove Upravnog odbora iz reda predstavnika Univerziteta";
  čl. 18 st. 1: "Vlada, odnosno Senat mogu razriješiti člana Upravnog odbora kojeg su imenovali …".

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09), čl. 15 st. 1:
"Upravni odbor ima između sedam i jedanaest članova od kojih najmanje jednu trećinu imenuje osnivač, a ostale
imenuje senat te visokoškolske ustanove u skladu sa statutom." St. 2: "Senat univerziteta imenuje i razrješava
članove upravnog odbora …".

**The candidate** read čl. 16 st. 3 as making the Government the body that appoints all nine members, the four
academic ones included, against the framework's "ostale imenuje senat".

**Why it is rejected (MH-667).** 'Konačno imenovanje' is a term of Federation law with a defined meaning, and the
canton's own higher education law uses it for an act that comes on top of the Senate's appointment, not in its place.

1. The FBiH Zakon o ministarskim, vladinim i drugim imenovanjima (12/03, 34/03, 65/13), which "primjenjuje se na
   svim nivoima vlasti u Federaciji …, uključujući kantone" (čl. 1 st. 2), defines it (čl. 2 st. 1 tač. 1.3):
   "''Konačno imenovanje'' je konačni čin potvrđivanja imenovanja koje vrši lice ili organ (uključujući ministra u
   vladi, vladu, kantonalne, gradske i općinske organe vlasti) u regulirani organ nakon što je ispoštovan postupak
   izbora utvrđen ovim zakonom": the final act confirming an appointment, after the selection.
2. The USK Zakon o visokom obrazovanju (26/24), the general law of the same canton and field, has both acts in one
   act and keeps them apart: čl. 77 st. 6 "pet članova van akademske zajednice imenuje osnivač, a ostale članove iz
   reda akademske zajednice imenuje senat univerziteta" (the framework's own allocation), and čl. 17 tač. k the
   Government "vrši konačno imenovanje upravnog odbora javne visokoškolske ustanove", beside tač. j, by which it
   "imenuje članove upravnog odbora iz reda osnivača". Within one act the Senate appoints the academic members and
   the Government makes the final appointment of the board; the act treats them as two acts that coexist.
3. The Zakon o Univerzitetu repeats the pattern: the Senate "imenuje" the four (čl. 16 st. 2, čl. 22 st. 1 tač. f)
   and may dismiss the member "kojeg su imenovali" (čl. 18 st. 1), which treats the Senate as the appointing body
   after the Government's final act too.

Read so, čl. 16 st. 3 asks for a further act of the Government on the board as constituted; the four academic members
are still appointed by the Senate, as the framework requires. The conduct "the Senate appoints the four after its
competition, the Government performs the final act on the board" honours both norms in every situation
(`no_collision`). No text gives the Government a power to refuse the Senate's appointees (MH-641); the appointments
law, for its part, obliges the official to see the first-ranked candidate appointed (čl. 12 st. 3). A Government
that withheld its final act would breach čl. 16 st. 3, not use a permission of it, so no permission conflict is left
either. The candidate's reading is encoded too (`candidate_reading_collides`): it needs 'konačno imenovanje' to name
the appointment itself, made by the Government in the Senate's place, which neither the defined term nor 26/24 bears.

Not part of this finding and not decided here: who acts for the founder (the Assembly of the Canton, čl. 2 st. 1)
in appointing the other five.

Modelled: whether the seat is one of the members the framework leaves to the Senate (not the founder's third), and,
for conduct, which body appoints the member and whether the Government performs the final act on the board.
-/

namespace BihLaw.Findings.Bih0269

open BihLaw

/-- A seat on the governing board of the University of Bihać. -/
structure Seat where
  /-- one of the four members "iz reda akademske zajednice" (USK čl. 16 st. 2), the "ostale" the framework leaves
  to the senate (čl. 15 st. 1), not the founder's third -/
  academic : Bool
  deriving Repr

/-- A body that may perform an appointing act. -/
inductive Body where
  | senate
  | government
  deriving DecidableEq, Repr

/-- What is done to fill the seat. -/
structure Filling where
  /-- the body whose act appoints the member -/
  appointedBy : Body
  /-- the Government performs the final act on the board ('konačno imenovanje') -/
  governmentFinalAct : Bool
  deriving Repr

def uskSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o Univerzitetu u Bihaću",
    gazette := "Službeni glasnik Unsko-sanskog kantona 24/17 – prečišćeni tekst, 25/17, 19/25", article }

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09", article }

/-- USK čl. 16 st. 2–3 read together, with 'konačno imenovanje' in its defined sense (appointments law čl. 2 st. 1
tač. 1.3, "konačni čin potvrđivanja imenovanja") and as 26/24 čl. 17 tač. k with čl. 77 st. 6 uses it: the four
academic members "imenuje Senat", and "Konačno imenovanje Upravnog odbora … vrši Vlada".

Conditions encoded: an academic seat. Compliant: the Senate appoints the member and the Government performs the
final act. -/
def uskFinalAppointment : Norm Seat Filling :=
  { source := uskSource "čl. 16 st. 3",
    scope := fun s => s.academic = true,
    deontic := .duty fun _ f => f.appointedBy = .senate ∧ f.governmentFinalAct = true }

/-- Framework čl. 15 st. 1–2: "najmanje jednu trećinu imenuje osnivač, a ostale imenuje senat"; "Senat
univerziteta imenuje i razrješava članove upravnog odbora".

Conditions encoded: a seat not of the founder's third. Compliant: the senate appoints the member. -/
def frameworkSenate : Norm Seat Filling :=
  { source := frameworkSource "čl. 15 st. 1",
    scope := fun s => s.academic = true,
    deontic := .duty fun _ f => f.appointedBy = .senate }

/-- The conduct that honours both: the Senate appoints, the Government performs the final act. -/
def senateThenGovernment : Filling := { appointedBy := .senate, governmentFinalAct := true }

/-- The rejection: in no seat do the two norms collide; the Senate's appointment followed by the Government's final
act meets both. -/
theorem no_collision (s : Seat) : ¬ Collide uskFinalAppointment frameworkSenate s :=
  fun ⟨_, _, h⟩ => h senateThenGovernment ⟨⟨rfl, rfl⟩, rfl⟩

/-- Hence no genuine conflict. -/
theorem not_genuine : ¬ GenuineConflict uskFinalAppointment frameworkSenate :=
  fun ⟨s, h, _⟩ => no_collision s h

/-- The candidate's reading of čl. 16 st. 3: 'konačno imenovanje' is the appointment itself, made by the Government
for every member, the academic ones included. -/
def uskGovernmentAppoints : Norm Seat Filling :=
  { uskFinalAppointment with deontic := .duty fun _ f => f.appointedBy = .government }

/-- An academic seat. -/
def academicSeat : Seat := { academic := true }

/-- Control: on the candidate's reading the academic seat is a collision. That reading takes 'konačno imenovanje'
for the appointment rather than the final confirming act the appointments law defines and 26/24 uses beside the
Senate's appointment, which is why it is not taken. -/
theorem candidate_reading_collides : Collide uskGovernmentAppoints frameworkSenate academicSeat :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    fun _ ⟨hg, hs⟩ => Body.noConfusion (hg.symm.trans hs)⟩

end BihLaw.Findings.Bih0269
