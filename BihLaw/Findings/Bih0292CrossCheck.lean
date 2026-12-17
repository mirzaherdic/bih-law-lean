import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0292, cross-check (MH-518)

Second formalization, written without reading `BihLaw.Findings.Bih0292` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**State law.** Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini (Službeni glasnik
BiH 18/03; no amending act, as the corpus records):

* čl. 52 st. 1: "Direktora javne škole imenuje školski odbor, po proceduri koja se bliže uređuje
  zakonima entiteta, kantona, Brčko Distrikta BiH i općim aktima škole."
* čl. 1 st. 16 (paragraphs are not numbered in the source; the 16th): "Organi vlasti nadležni za
  organiziranje obrazovnog sistema u Brčko Distriktu BiH, Republici Srpskoj, Federaciji BiH i kantonima
  … (u daljem tekstu: nadležne obrazovne vlasti), ustanove koje se prema važećim zakonima u Bosni i
  Hercegovini registriraju za pružanje usluga u oblasti predškolskog, osnovnog i srednjeg obrazovanja …
  (u daljem tekstu: škole), … obavezni su primjenjivati i poštivati principe i norme utvrđene ovim
  zakonom". So the norm binds RS education authorities and RS schools.
* čl. 29 st. 2: "Javne škole osnivaju nadležni organi vlasti"; čl. 51 st. 1: "Svaka škola ima školski
  odbor." čl. 59 st. 3: entity laws "uskladit će se s odredbama ovog zakona, najkasnije u roku od šest
  mjeseci".

**RS law.** Zakon o osnovnom vaspitanju i obrazovanju (Službeni glasnik Republike Srpske 81/22, 59/26):

* čl. 150 st. 4: "Na prijedlog ministra Vlada imenuje za direktora jednog kandidata sa spiska iz člana
  149. stav 1. tačka 8) ovog zakona."
* čl. 149 st. 1: the school board "6) donosi odluku i raspisuje konkurs za izbor direktora …, 7) razmatra
  prijave kandidata …, 8) ministru dostavlja dokumentaciju i spisak kandidata koji ispunjavaju uslove
  konkursa za imenovanje direktora". The board runs the competition and lists candidates; it appoints no one.
* čl. 150 st. 5: if the minister proposes no candidate from the list, the board opens a new competition
  (st. 6: the Government appoints an acting director meanwhile). The witness has a proposal.
* čl. 151: "Školski odbor privatne škole imenuje direktora privatne škole …": an exception for private
  schools, so čl. 150 st. 4 governs public schools (čl. 17 st. 1, 2: "Škola može biti osnovana kao javna
  ili kao privatna ustanova." "Vlada, u ime Republike, osniva javnu školu …").
* čl. 153 st. 2: "Odluku o prestanku dužnosti direktora donosi Vlada na prijedlog ministra." (the same
  body ends the mandate; not needed for the proof).

**The conduct.** The appointment of a director is one act, issued by one body; "imenuje" names that body.
The conduct is the body that issues it. The state norm makes only the school board's appointment lawful,
the RS norm only the Government's.

**Reading.** "po proceduri koja se bliže uređuje zakonima entiteta" delegates the *procedure* to entity
law, not the choice of the appointing body: the sentence's main clause fixes the body ("imenuje školski
odbor"), and the procedure is the board's. So the state norm does not `yield` to RS law on who appoints.
Nothing in the RS law gives way to the state law. The norms are of different legal orders, so no
specialis, posterior or overrides clause orders them (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0292CrossCheck

open BihLaw

/-- The body that issues the act appointing a school's director. -/
inductive Appointer where
  | schoolBoard
  | government
  | minister
  | founder
  deriving Repr, DecidableEq

/-- An appointment of the director of a school. -/
structure Situation where
  /-- an institution registered under the laws in force in BiH to provide primary or secondary
  education: a "škola" of the Okvirni zakon (čl. 1 st. 16) -/
  registeredSchool : Bool
  /-- a school of the RS Zakon o osnovnom vaspitanju i obrazovanju ("ustanova osnovnog vaspitanja i
  obrazovanja (u daljem tekstu: škola)", čl. 1) -/
  rsPrimarySchool : Bool
  /-- founded as a public institution ("javna škola", Okvirni zakon čl. 29 st. 2, čl. 52 st. 1; RS
  čl. 17 st. 1, 2); false for a private school -/
  publicSchool : Bool
  /-- the act is the appointment of the school's director (not of an acting director, čl. 150 st. 6) -/
  directorAppointment : Bool
  /-- the board has delivered to the minister the list of candidates who meet the competition's
  conditions (čl. 149 st. 1 tač. 8) -/
  candidateListDelivered : Bool
  /-- the minister proposes a candidate from that list (čl. 150 st. 4; otherwise st. 5) -/
  ministerProposes : Bool
  deriving Repr, DecidableEq

/-- Who issues the appointment. -/
structure Conduct where
  appointer : Appointer
  deriving Repr, DecidableEq

def ozoso (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 18/03", article }

def zovo (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o osnovnom vaspitanju i obrazovanju",
    gazette := "Službeni glasnik Republike Srpske 81/22, 59/26", article }

/-- Okvirni zakon čl. 52 st. 1: "Direktora javne škole imenuje školski odbor". Conditions: a school in
the sense of čl. 1 st. 16 (registered for primary or secondary education in BiH, which binds it and the
RS authorities), public, and the act is the director's appointment. -/
def stateBoard : Norm Situation Conduct :=
  { source := ozoso "čl. 52 st. 1",
    scope := fun s => s.registeredSchool = true ∧ s.publicSchool = true ∧ s.directorAppointment = true,
    deontic := .duty fun _ c => c.appointer = .schoolBoard }

/-- RS čl. 151: a private school's board appoints its director; such a school is out of čl. 150 st. 4. -/
def privateSchool : Exception Situation :=
  { source := zovo "čl. 151", holds := fun s => s.publicSchool = false }

/-- RS čl. 150 st. 4 with čl. 149 st. 1 tač. 8: "Na prijedlog ministra Vlada imenuje za direktora jednog
kandidata sa spiska iz člana 149. stav 1. tačka 8) ovog zakona." Conditions: a school of this law, the
director's appointment, the board's list delivered, the minister's proposal from it. Exception: a
private school (čl. 151). -/
def rsGovernment : Norm Situation Conduct :=
  { source := zovo "čl. 150 st. 4",
    scope := fun s => s.rsPrimarySchool = true ∧ s.directorAppointment = true ∧
      s.candidateListDelivered = true ∧ s.ministerProposes = true,
    exceptions := [privateSchool],
    deontic := .duty fun _ c => c.appointer = .government }

/-- The witness: a public primary school in the RS, founded by the Government (čl. 17 st. 2) and
registered as an institution of primary education; its board has run the competition and sent the list
of eligible candidates to the minister, who proposes one of them. -/
def witness : Situation :=
  { registeredSchool := true, rsPrimarySchool := true, publicSchool := true,
    directorAppointment := true, candidateListDelivered := true, ministerProposes := true }

theorem state_applies : stateBoard.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩

theorem rs_applies : rsGovernment.applies witness := by
  refine ⟨⟨rfl, rfl, rfl, rfl⟩, ?_⟩
  intro e he
  simp only [rsGovernment, List.mem_singleton] at he
  subst he
  simp [privateSchool, witness]

/-- Wherever both norms govern, no appointment honours both: the board and the Government are two
bodies. -/
theorem clash (s : Situation) : Deontic.Clash stateBoard.deontic rsGovernment.deontic s :=
  fun _ hc => Appointer.noConfusion (hc.1.symm.trans hc.2)

/-- The director of a public RS primary school, on the minister's proposal from the board's list: the
Okvirni zakon requires the school board to appoint, the RS law the Government. Different legal orders,
neither norm yielding: the conflict is genuine. -/
theorem conflict : GenuineConflict stateBoard rsGovernment :=
  ⟨witness, ⟨state_applies, rs_applies, clash witness⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Every appointment both norms govern is a collision (the clash does not depend on the case). -/
theorem collide_of_applies (s : Situation) (ha : stateBoard.applies s) (hb : rsGovernment.applies s) :
    Collide stateBoard rsGovernment s :=
  ⟨ha, hb, clash s⟩

end BihLaw.Findings.Bih0292CrossCheck
