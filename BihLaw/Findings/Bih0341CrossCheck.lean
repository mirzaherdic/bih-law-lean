import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0341, cross-check (MH-518)

Second formalization, written without reading `BihLaw.Findings.Bih0341` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**State law.** Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik
BiH 88/07):

* čl. 37 st. 1: "Direktora predškolske ustanove imenuje upravni odbor po postupku koji se određuje
  zakonima ili propisima Republike Srpske, kantona u Federaciji Bosne i Hercegovine i Brčko Distrikta i
  općim aktima predškolske ustanove."
* čl. 37 st. 4: "Direktora privatne predškolske ustanove imenuje osnivač." An exception to st. 1.
* čl. 36 st. 1: "Organ upravljanja u javnoj predškolskoj ustanovi je upravni odbor."
* čl. 3: "Organi vlasti nadležni za organiziranje obrazovnog sistema u Brčko Distriktu Bosne i
  Hercegovine, … odnosno ustanove koje su, prema važećim zakonima u Bosni i Hercegovini, registrirane za
  pružanje usluga u oblasti predškolskog odgoja i obrazovanja, obavezni su primjenjivati i poštivati
  principe i norme utvrđene ovim zakonom …".
* čl. 51: "U roku od šest mjeseci od dana stupanja na snagu ovog zakona, Republika Srpska, kantoni u
  Federaciji Bosne i Hercegovine i Brčko Distrikt obavezni su donijeti svoje zakone i uskladiti ih s ovim
  zakonom."

**Brčko law.** Zakon o predškolskom vaspitanju i obrazovanju u Brčko distriktu Bosne i Hercegovine
(Službeni glasnik Brčko distrikta BiH 13/07, 19/07, 39/08, 21/10, 48/16, 22/17, 24/20, 13/21, 13/22, 31/23,
31/25):

* čl. 38 st. 2: "Direktora i pomoćnika direktora javne predškolske ustanove imenuje gradonačelnik na
  prijedlog Odbora za zapošljavanje u obrazovnim institucijama, na period od četiri godine …".
* čl. 38 st. 6: "Direktora privatne predškolske ustanove imenuje osnivač."
* čl. 6 st. 2, čl. 8: an institution the District founds (by a Government decision) is a public one.
* čl. 35 st. 1, 2: the upravni odbor is the institution's governing body, its members appointed by the
  Mayor; čl. 36 lists its powers, which do not include the director.
* čl. 27a: the employment procedure of Part Seven of the Brčko school law applies "analogno" to public
  preschool institutions. Read so, its čl. 124 st. 2–3 (the selecting body's decision replaces the Mayor's
  appointment if the Mayor issues none in eight days) would make the Odbor za zapošljavanje's decision a
  lawful appointment too. The model allows that conduct as well: either way it is not the upravni odbor.

**The conduct.** One appointment act, issued by one body.

**Reading.** "po postupku koji se određuje zakonima … Brčko Distrikta" delegates the procedure, not the
appointing body, so the state norm does not `yield` to Brčko law on who appoints.
-/

namespace BihLaw.Findings.Bih0341CrossCheck

open BihLaw

/-- The body whose act appoints the director of a preschool institution. -/
inductive Appointer where
  /-- the upravni odbor (governing board) of the institution -/
  | governingBoard
  | mayor
  /-- the Odbor za zapošljavanje u obrazovnim institucijama (by the default of the school law's čl. 124,
  applied by analogy, čl. 27a) -/
  | employmentBoard
  | founder
  deriving Repr, DecidableEq

/-- An appointment of the director of a preschool institution. -/
structure Situation where
  /-- an institution registered under the laws in force in BiH for preschool education (Okvirni zakon
  čl. 3) -/
  registeredPreschool : Bool
  /-- a preschool institution of Brčko District under the Brčko law (čl. 1) -/
  brckoPreschool : Bool
  /-- a public institution (founded by the District, čl. 6 st. 2, čl. 8 st. 2); false for a private one -/
  publicInstitution : Bool
  /-- the act is the appointment of the institution's director -/
  directorAppointment : Bool
  /-- the Odbor za zapošljavanje has made its proposal (čl. 38 st. 2) -/
  employmentBoardProposed : Bool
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
  { jurisdiction := .brcko, rank := .law,
    act := "Zakon o predškolskom vaspitanju i obrazovanju u Brčko distriktu Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 13/07, 19/07, 39/08, 21/10, 48/16, 22/17, 24/20, 13/21, 13/22, 31/23, 31/25",
    article }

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

/-- Brčko čl. 38 st. 2: "Direktora … javne predškolske ustanove imenuje gradonačelnik na prijedlog Odbora
za zapošljavanje u obrazovnim institucijama". Conditions: a public Brčko institution, the director's
appointment, the Odbor's proposal. The Odbor's own decision is allowed too (čl. 27a with the school law's
čl. 124 st. 2–3, the wider reading). -/
def brckoMayor : Norm Situation Conduct :=
  { source := zpvo "čl. 38 st. 2",
    scope := fun s => s.brckoPreschool = true ∧ s.publicInstitution = true ∧
      s.directorAppointment = true ∧ s.employmentBoardProposed = true,
    deontic := .duty fun _ c => c.appointer = .mayor ∨ c.appointer = .employmentBoard }

theorem clash (s : Situation) : Deontic.Clash stateBoard.deontic brckoMayor.deontic s := by
  intro c ⟨h1, h2⟩
  rcases h2 with h2 | h2 <;> exact Appointer.noConfusion (h1.symm.trans h2)

/-- The witness: a public preschool institution founded by Brčko District, registered for preschool
education; the Odbor za zapošljavanje has proposed a candidate. -/
def witness : Situation :=
  { registeredPreschool := true, brckoPreschool := true, publicInstitution := true,
    directorAppointment := true, employmentBoardProposed := true }

theorem state_applies : stateBoard.applies witness := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he
  simp only [stateBoard, List.mem_singleton] at he
  subst he
  simp [privateInstitution, witness]

/-- The director of a public preschool institution in Brčko District: the Okvirni zakon requires the
governing board to appoint, the Brčko law the Mayor on the Odbor's proposal. Different legal orders,
neither yielding: genuine. -/
theorem conflict : GenuineConflict stateBoard brckoMayor :=
  ⟨witness, ⟨state_applies, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, clash witness⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0341CrossCheck
