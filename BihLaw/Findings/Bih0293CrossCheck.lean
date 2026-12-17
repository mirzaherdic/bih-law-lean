import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0293, cross-check (MH-518)

Second formalization, written without reading `BihLaw.Findings.Bih0293` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**State law.**

* Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 18/03)
  čl. 52 st. 1: "Direktora javne škole imenuje školski odbor, po proceduri koja se bliže uređuje zakonima
  entiteta, kantona, Brčko Distrikta BiH i općim aktima škole." čl. 1 st. 16 (the 16th unnumbered
  paragraph) binds "nadležne obrazovne vlasti" of the RS and the institutions registered in BiH for
  "predškolskog, osnovnog i srednjeg obrazovanja" ("škole") to "primjenjivati i poštivati principe i norme
  utvrđene ovim zakonom".
* Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni i Hercegovini (Službeni glasnik BiH 63/08)
  čl. 17 st. 1: "Direktora javne škole imenuje školski odbor u skladu sa Statutom/pravilima škole i
  odgovarajućim zakonima koje donose nadležne obrazovne vlasti koji uključuju i reguliranje mandata
  direktora." "škole" are the institutions of čl. 2 tač. b: "srednja škola organizirana kao srednja
  tehnička i stručna škola, umjetnička škola, škole posebne namjene i druge vrste škola …". čl. 15 st. 1:
  the director "je izabran i djeluje u skladu sa čl. 50. do 52." of the first framework law. čl. 24: RS
  laws "bit će usaglašeni sa odredbama ovog zakona, najkasnije u roku od 6 mjeseci".

**RS law.** Zakon o srednjem obrazovanju i vaspitanju (Službeni glasnik Republike Srpske 41/18, 35/20,
92/20, 55/23, 59/26):

* čl. 130 st. 2: "Na prijedlog ministra, Vlada imenuje za direktora jednog od kandidata sa spiska iz člana
  128. stav 1. tačka 10) ovog zakona."
* čl. 128 st. 1: the board "8) donosi odluku i raspisuje konkurs za izbor direktora …, 9) razmatra prijave
  kandidata …, 10) ministru dostavlja dokumentaciju i spisak kandidata koji ispunjavaju uslove konkursa za
  imenovanje direktora".
* čl. 130 st. 3, 4: no proposal from the list means a new competition and an acting director the
  Government appoints. The witness has a proposal.
* čl. 131 st. 1: "Školski odbor privatne škole imenuje direktora škole." An exception for private schools;
  čl. 15 st. 1, 2: "Škola može biti osnovana kao javna ili kao privatna ustanova." "Vlada, u ime Republike,
  osniva javnu školu …".

**The conduct.** One appointment act, issued by one body ("imenuje" names it).

**Reading.** As in BIH-0292: the state laws delegate the *procedure* ("po proceduri koja se bliže uređuje
zakonima entiteta"; "u skladu sa … odgovarajućim zakonima koje donose nadležne obrazovne vlasti"), not the
appointing body, so neither state norm `yield`s on who appoints. Whether the first framework law reaches
vocational schools directly (čl. 59 st. 5 extended its principles to "škole srednjeg usmjerenog
obrazovanja" until a special law) does not matter for `conflict`, whose witness is a gymnasium; for a
vocational school the special law's čl. 17 st. 1 says the same (`conflict_vocational`).
-/

namespace BihLaw.Findings.Bih0293CrossCheck

open BihLaw

/-- The body that issues the act appointing a school's director. -/
inductive Appointer where
  | schoolBoard
  | government
  | minister
  | founder
  deriving Repr, DecidableEq

/-- An appointment of the director of a secondary school. -/
structure Situation where
  /-- an institution registered under the laws in force in BiH to provide secondary education: a
  "škola" of the Okvirni zakon o osnovnom i srednjem obrazovanju (čl. 1 st. 16) -/
  registeredSchool : Bool
  /-- a school of the RS Zakon o srednjem obrazovanju i vaspitanju ("srednje škole (u daljem tekstu:
  škola)", čl. 1) -/
  rsSecondarySchool : Bool
  /-- an institution of secondary vocational education and training (Okvirni zakon o srednjem stručnom
  obrazovanju i obuci čl. 2 tač. b: a technical and vocational school, an art school, a school of special
  purpose, …); false for a gymnasium -/
  vocationalSchool : Bool
  /-- founded as a public institution ("javna škola"; RS čl. 15 st. 1, 2); false for a private school -/
  publicSchool : Bool
  /-- the act is the appointment of the school's director (not of an acting director, čl. 130 st. 4) -/
  directorAppointment : Bool
  /-- the board has delivered to the minister the list of candidates meeting the competition's
  conditions (čl. 128 st. 1 tač. 10) -/
  candidateListDelivered : Bool
  /-- the minister proposes a candidate from that list (čl. 130 st. 2; otherwise st. 3) -/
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

def ozssoo (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 63/08", article }

def zsov (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o srednjem obrazovanju i vaspitanju",
    gazette := "Službeni glasnik Republike Srpske 41/18, 35/20, 92/20, 55/23, 59/26", article }

/-- Okvirni zakon o osnovnom i srednjem obrazovanju čl. 52 st. 1: "Direktora javne škole imenuje školski
odbor". Conditions: a school of čl. 1 st. 16, public, the director's appointment. -/
def stateBoard : Norm Situation Conduct :=
  { source := ozoso "čl. 52 st. 1",
    scope := fun s => s.registeredSchool = true ∧ s.publicSchool = true ∧ s.directorAppointment = true,
    deontic := .duty fun _ c => c.appointer = .schoolBoard }

/-- Okvirni zakon o srednjem stručnom obrazovanju i obuci čl. 17 st. 1: "Direktora javne škole imenuje
školski odbor …". Conditions: an institution of secondary vocational education (čl. 2 tač. b), public,
the director's appointment. -/
def stateVocationalBoard : Norm Situation Conduct :=
  { source := ozssoo "čl. 17 st. 1",
    scope := fun s => s.vocationalSchool = true ∧ s.publicSchool = true ∧ s.directorAppointment = true,
    deontic := .duty fun _ c => c.appointer = .schoolBoard }

/-- RS čl. 131 st. 1: a private school's board appoints its director. -/
def privateSchool : Exception Situation :=
  { source := zsov "čl. 131 st. 1", holds := fun s => s.publicSchool = false }

/-- RS čl. 130 st. 2 with čl. 128 st. 1 tač. 10: "Na prijedlog ministra, Vlada imenuje za direktora jednog
od kandidata sa spiska …". Conditions: a school of this law, the director's appointment, the list
delivered, the minister's proposal. Exception: a private school (čl. 131 st. 1). -/
def rsGovernment : Norm Situation Conduct :=
  { source := zsov "čl. 130 st. 2",
    scope := fun s => s.rsSecondarySchool = true ∧ s.directorAppointment = true ∧
      s.candidateListDelivered = true ∧ s.ministerProposes = true,
    exceptions := [privateSchool],
    deontic := .duty fun _ c => c.appointer = .government }

theorem rs_applies_of {s : Situation} (h1 : s.rsSecondarySchool = true) (h2 : s.directorAppointment = true)
    (h3 : s.candidateListDelivered = true) (h4 : s.ministerProposes = true) (h5 : s.publicSchool = true) :
    rsGovernment.applies s := by
  refine ⟨⟨h1, h2, h3, h4⟩, ?_⟩
  intro e he
  simp only [rsGovernment, List.mem_singleton] at he
  subst he
  simp [privateSchool, h5]

theorem clash (s : Situation) : Deontic.Clash stateBoard.deontic rsGovernment.deontic s :=
  fun _ hc => Appointer.noConfusion (hc.1.symm.trans hc.2)

theorem clash_vocational (s : Situation) :
    Deontic.Clash stateVocationalBoard.deontic rsGovernment.deontic s :=
  fun _ hc => Appointer.noConfusion (hc.1.symm.trans hc.2)

/-- The witness: a public gymnasium in the RS (founded by the Government, čl. 15 st. 2), registered for
secondary education; the board has sent the list of eligible candidates, and the minister proposes one. -/
def witness : Situation :=
  { registeredSchool := true, rsSecondarySchool := true, vocationalSchool := false, publicSchool := true,
    directorAppointment := true, candidateListDelivered := true, ministerProposes := true }

/-- The director of a public RS gymnasium: the Okvirni zakon requires the school board to appoint, the RS
law the Government on the minister's proposal. Different legal orders, neither yielding: genuine. -/
theorem conflict : GenuineConflict stateBoard rsGovernment :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, rs_applies_of rfl rfl rfl rfl rfl,
      clash witness⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same case for a public technical school in the RS. -/
def witnessVocational : Situation := { witness with vocationalSchool := true }

/-- For a public vocational school the special framework law (čl. 17 st. 1) collides with the RS law in
the same way. -/
theorem conflict_vocational : GenuineConflict stateVocationalBoard rsGovernment :=
  ⟨witnessVocational,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, rs_applies_of rfl rfl rfl rfl rfl,
      clash_vocational witnessVocational⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- And the first framework law collides with the RS law at the vocational school too. -/
theorem conflict_at_vocational : GenuineConflictAt stateBoard rsGovernment witnessVocational :=
  ⟨⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, rs_applies_of rfl rfl rfl rfl rfl,
      clash witnessVocational⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0293CrossCheck
