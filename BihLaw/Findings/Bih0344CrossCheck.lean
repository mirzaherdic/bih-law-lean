import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0344, cross-check (MH-518)

Second formalization, written without reading `BihLaw.Findings.Bih0344` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**State law.** Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik
BiH 88/07):

* čl. 37 st. 1: "Direktora predškolske ustanove imenuje upravni odbor po postupku koji se određuje
  zakonima ili propisima Republike Srpske, kantona u Federaciji Bosne i Hercegovine i Brčko Distrikta i
  općim aktima predškolske ustanove."
* čl. 37 st. 4: "Direktora privatne predškolske ustanove imenuje osnivač." An exception to st. 1.
* čl. 36 st. 1: "Organ upravljanja u javnoj predškolskoj ustanovi je upravni odbor."
* čl. 3: the education authorities of the "Republici Srpskoj" and the institutions registered in BiH for
  preschool education "obavezni su primjenjivati i poštivati principe i norme utvrđene ovim zakonom".
* čl. 51: "U roku od šest mjeseci od dana stupanja na snagu ovog zakona, Republika Srpska, … obavezni su
  donijeti svoje zakone i uskladiti ih s ovim zakonom."

**RS law.** Zakon o predškolskom vaspitanju i obrazovanju (Službeni glasnik Republike Srpske 100/25, 59/26):

* čl. 86 st. 2: "Direktora javne predškolske ustanove imenuje i razrješava osnivač na period od četiri
  godine i uz prethodno sproveden postupak javne konkurencije."
* čl. 87 st. 6, 8: "Osnivač javne predškolske ustanove raspisuje konkurs za izbor direktora …";
  "Osnivač javne predškolske ustanove imenuje direktora."
* čl. 88 st. 1: if the founder appoints no director, the founder appoints an acting one (not this case).
* čl. 12 st. 3: founders are "1) Republika, 2) jedinica lokalne samouprave, 3) vjerska zajednica, 4) drugo
  pravno i fizičko lice".
* čl. 94 st. 1, 2: "Predškolskom ustanovom čiji je osnivač Republika ili jedinica lokalne samouprave
  upravlja upravni odbor." "Upravni odbor imenuje i razrješava osnivač." So the founder and the upravni
  odbor are different bodies (the founder appoints the board), and čl. 95 lists the board's powers without
  the director.

**The conduct.** One appointment act, issued by one body.

**Reading.** "po postupku koji se određuje zakonima ili propisima Republike Srpske" delegates the procedure,
not the appointing body, so the state norm does not `yield` to RS law on who appoints. No RS provision
gives way to the state law.
-/

namespace BihLaw.Findings.Bih0344CrossCheck

open BihLaw

/-- The body whose act appoints the director of a preschool institution. -/
inductive Appointer where
  /-- the upravni odbor (governing board) of the institution -/
  | governingBoard
  /-- the founder: for a public institution the Republic or a local self-government unit -/
  | founder
  | minister
  deriving Repr, DecidableEq

/-- An appointment of the director of a preschool institution. -/
structure Situation where
  /-- an institution registered under the laws in force in BiH for preschool education (Okvirni zakon
  čl. 3) -/
  registeredPreschool : Bool
  /-- a preschool institution under the RS Zakon o predškolskom vaspitanju i obrazovanju (čl. 1) -/
  rsPreschool : Bool
  /-- a public institution ("javna predškolska ustanova", čl. 12 st. 1, čl. 86 st. 2); false for a
  private one -/
  publicInstitution : Bool
  /-- the act is the appointment of the director (not of an acting director, čl. 88 st. 1) -/
  directorAppointment : Bool
  /-- the public competition has been held ("uz prethodno sproveden postupak javne konkurencije",
  čl. 86 st. 2; čl. 87 st. 6) -/
  competitionHeld : Bool
  deriving Repr, DecidableEq

/-- Whose act appoints. -/
structure Conduct where
  appointer : Appointer
  deriving Repr, DecidableEq

def ozpoo (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 88/07", article }

def zpvo (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o predškolskom vaspitanju i obrazovanju",
    gazette := "Službeni glasnik Republike Srpske 100/25, 59/26", article }

/-- Okvirni zakon čl. 37 st. 4: a private institution's director is appointed by its founder. -/
def privateInstitution : Exception Situation :=
  { source := ozpoo "čl. 37 st. 4", holds := fun s => s.publicInstitution = false }

/-- Okvirni zakon čl. 37 st. 1: "Direktora predškolske ustanove imenuje upravni odbor". Conditions: an
institution registered for preschool education in BiH (čl. 3), the director's appointment. Exception: a
private institution (st. 4). -/
def stateBoard : Norm Situation Conduct :=
  { source := ozpoo "čl. 37 st. 1",
    scope := fun s => s.registeredPreschool = true ∧ s.directorAppointment = true,
    exceptions := [privateInstitution],
    deontic := .duty fun _ c => c.appointer = .governingBoard }

/-- RS čl. 86 st. 2 with čl. 87 st. 8: "Direktora javne predškolske ustanove imenuje i razrješava osnivač
… uz prethodno sproveden postupak javne konkurencije." Conditions: a public RS institution, the
director's appointment, the competition held. -/
def rsFounder : Norm Situation Conduct :=
  { source := zpvo "čl. 86 st. 2",
    scope := fun s => s.rsPreschool = true ∧ s.publicInstitution = true ∧
      s.directorAppointment = true ∧ s.competitionHeld = true,
    deontic := .duty fun _ c => c.appointer = .founder }

theorem clash (s : Situation) : Deontic.Clash stateBoard.deontic rsFounder.deontic s :=
  fun _ hc => Appointer.noConfusion (hc.1.symm.trans hc.2)

/-- The witness: a public preschool institution founded by an RS city (a local self-government unit,
čl. 12 st. 3 tač. 2), governed by an upravni odbor (čl. 94 st. 1), registered for preschool education; the
founder has held the public competition for its director. -/
def witness : Situation :=
  { registeredPreschool := true, rsPreschool := true, publicInstitution := true,
    directorAppointment := true, competitionHeld := true }

theorem state_applies : stateBoard.applies witness := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he
  simp only [stateBoard, List.mem_singleton] at he
  subst he
  simp [privateInstitution, witness]

/-- The director of a public preschool institution in the RS: the Okvirni zakon requires its governing
board to appoint, the RS law its founder. Different legal orders, neither yielding: genuine. -/
theorem conflict : GenuineConflict stateBoard rsFounder :=
  ⟨witness, ⟨state_applies, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, clash witness⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0344CrossCheck
