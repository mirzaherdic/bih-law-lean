import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0321, cross-check (MH-526)

Second formalization, written without reading `BihLaw.Findings.Bih0321` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**State law.** Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07,
59/09):

* čl. 15 st. 1: "Upravni odbor ima između sedam i jedanaest članova od kojih najmanje jednu trećinu
  imenuje osnivač, a ostale imenuje senat te visokoškolske ustanove u skladu sa statutom."
* čl. 14 st. 1 defines the term: "Odgovornost za poslovanje licencirane javne visokoškolske ustanove
  nosi upravni odbor univerziteta ili visoke škole (u daljnjem tekstu: upravni odbor)." So čl. 15 speaks
  of the board of a licensed public higher-education institution.
* čl. 10 st. 1: "Visokoškolske ustanove u Bosni i Hercegovini su univerziteti i visoke škole."
* čl. 63 st. 1: "Zakoni Republike Srpske i kantonalni zakoni iz oblasti visokog obrazovanja uskladit će
  se s odredbama ovog zakona …": the act binds the RS legislature in this field.
* čl. 65: "Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije."
  (an exception).

**RS law.** Zakon o visokom obrazovanju (Službeni glasnik Republike Srpske 67/20, 107/24):

* čl. 50 st. 2: "Upravni odbor javnog univerziteta ima 11 članova i čine ga četiri predstavnika
  akademskog osoblja, jedan predstavnik administrativnog osoblja, jedan predstavnik studenata, dva
  predstavnika privrednika i tri predstavnika osnivača."
* čl. 50 st. 4: the academic and administrative staff representatives (five) "bira i imenuje senat".
* čl. 50 st. 5: the founder's representatives (three) "za javne visokoškolske ustanove imenuje Vlada".
* čl. 50 st. 6: the student and business representatives (three) of a public university "imenuje senat".
* čl. 34 st. 2: "Osnivač javne visokoškolske ustanove je Narodna skupština Republike Srpske … u ime
  Republike."
* čl. 150 st. 1: the act does not apply to theological faculties, schools and academies.

**Conduct.** The composition of the board as appointed: how many members, how many the senate appoints,
how many the founder's side appoints.

**Reading.** The Government (Vlada) appoints the founder's three representatives, while the founder is
the Narodna skupština. The model counts the Government's appointees as appointed by the founder (the
reading most favourable to the RS law). Under the strict reading the founder appoints none, and the
conflict only deepens. The clash does not depend on this: with 11 members and 8 appointed by the senate,
at most 3 are left for the founder, and 3 is less than a third of 11.
-/

namespace BihLaw.Findings.Bih0321CrossCheck

open BihLaw

/-- The constitution (appointment) of the governing board of a higher-education institution. -/
structure Situation where
  /-- a higher-education institution in BiH (Okvirni zakon čl. 10 st. 1) -/
  higherEducationInstitution : Bool
  /-- a university (not a visoka škola) -/
  university : Bool
  /-- a public institution (RS čl. 34 st. 2: founded by the Narodna skupština); false for private -/
  publicInstitution : Bool
  /-- licensed (Okvirni zakon čl. 14 st. 1 "licencirane"; RS: holds a dozvola za rad) -/
  licensed : Bool
  /-- an institution of Republika Srpska under the RS law (čl. 1) -/
  inRS : Bool
  /-- a theological faculty, school or academy (Okvirni zakon čl. 65, RS čl. 150) -/
  theological : Bool
  /-- the act is the appointment of the governing board's members -/
  boardAppointment : Bool
  deriving Repr, DecidableEq

/-- The board as appointed. -/
structure Conduct where
  /-- number of board members -/
  members : Nat
  /-- members appointed by the senate -/
  bySenate : Nat
  /-- members appointed by the founder or on its behalf (here: the Government's appointees) -/
  byFounder : Nat
  deriving Repr, DecidableEq

def ozvo (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09", article }

def zvoRS (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o visokom obrazovanju",
    gazette := "Službeni glasnik Republike Srpske 67/20, 107/24", article }

/-- Okvirni zakon čl. 65: not for theological institutions. -/
def stateTheological : Exception Situation :=
  { source := ozvo "čl. 65", holds := fun s => s.theological = true }

/-- RS čl. 150 st. 1: not for theological institutions. -/
def rsTheological : Exception Situation :=
  { source := zvoRS "čl. 150 st. 1", holds := fun s => s.theological = true }

/-- Okvirni zakon čl. 15 st. 1 (with čl. 14 st. 1): the board of a licensed public higher-education
institution has "između sedam i jedanaest članova od kojih najmanje jednu trećinu imenuje osnivač, a
ostale imenuje senat". Conditions: a higher-education institution, public, licensed, the board's
appointment. Exception: theological institutions (čl. 65). -/
def stateBoard : Norm Situation Conduct :=
  { source := ozvo "čl. 15 st. 1",
    scope := fun s => s.higherEducationInstitution = true ∧ s.publicInstitution = true ∧
      s.licensed = true ∧ s.boardAppointment = true,
    exceptions := [stateTheological],
    deontic := .duty fun _ c =>
      7 ≤ c.members ∧ c.members ≤ 11 ∧ c.members ≤ 3 * c.byFounder ∧ c.byFounder + c.bySenate = c.members }

/-- RS čl. 50 st. 2, 4, 5, 6: the board of a public university has 11 members; the senate appoints the
four academic, one administrative, one student and two business representatives (8), the Government
the founder's three. Conditions: an RS institution, a university, public, the board's appointment.
Exception: theological institutions (čl. 150 st. 1). -/
def rsBoard : Norm Situation Conduct :=
  { source := zvoRS "čl. 50 st. 2, 4, 5, 6",
    scope := fun s => s.inRS = true ∧ s.university = true ∧ s.publicInstitution = true ∧
      s.boardAppointment = true,
    exceptions := [rsTheological],
    deontic := .duty fun _ c => c.members = 11 ∧ c.bySenate = 8 ∧ c.byFounder = 3 }

theorem clash (s : Situation) : Deontic.Clash stateBoard.deontic rsBoard.deontic s := by
  intro c ⟨⟨_, _, h3, h4⟩, h5, h6, _⟩
  omega

/-- The witness: the appointment of the governing board of a licensed public university of Republika
Srpska that is not a theological institution. -/
def witness : Situation :=
  { higherEducationInstitution := true, university := true, publicInstitution := true, licensed := true,
    inRS := true, theological := false, boardAppointment := true }

theorem state_applies : stateBoard.applies witness := by
  refine ⟨⟨rfl, rfl, rfl, rfl⟩, ?_⟩
  intro e he
  simp only [stateBoard, List.mem_singleton] at he
  subst he
  simp [stateTheological, witness]

theorem rs_applies : rsBoard.applies witness := by
  refine ⟨⟨rfl, rfl, rfl, rfl⟩, ?_⟩
  intro e he
  simp only [rsBoard, List.mem_singleton] at he
  subst he
  simp [rsTheological, witness]

/-- The board of a public RS university: the Okvirni zakon requires at least a third of the members
appointed by the founder and the rest by the senate; the RS law fixes 11 members of whom the senate
appoints 8, leaving at most 3 (fewer than 11/3) for the founder. Different legal orders, neither
yielding: genuine. -/
theorem conflict : GenuineConflict stateBoard rsBoard :=
  ⟨witness, ⟨state_applies, rs_applies, clash witness⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0321CrossCheck
