import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0294, cross-check (MH-518)

Second formalization, written without reading `BihLaw.Findings.Bih0294` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**State law.**

* Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 18/03)
  čl. 52 st. 1: "Direktora javne škole imenuje školski odbor, po proceduri koja se bliže uređuje zakonima
  entiteta, kantona, Brčko Distrikta BiH i općim aktima škole." čl. 1 st. 16 (the 16th unnumbered
  paragraph): "Organi vlasti nadležni za organiziranje obrazovnog sistema u Brčko Distriktu BiH, …
  ustanove koje se prema važećim zakonima u Bosni i Hercegovini registriraju za pružanje usluga u oblasti
  … osnovnog i srednjeg obrazovanja … (u daljem tekstu: škole) … obavezni su primjenjivati i poštivati
  principe i norme utvrđene ovim zakonom".
* Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni i Hercegovini (Službeni glasnik BiH 63/08)
  čl. 17 st. 1: "Direktora javne škole imenuje školski odbor u skladu sa Statutom/pravilima škole i
  odgovarajućim zakonima koje donose nadležne obrazovne vlasti …"; schools of čl. 2 tač. b (technical and
  vocational, art, special-purpose schools). čl. 24: the laws of "Brčko Distriktu BiH" "bit će usaglašeni
  sa odredbama ovog zakona, najkasnije u roku od 6 mjeseci".

**Brčko law.** Zakon o obrazovanju u osnovnim i srednjim školama Brčko distrikta Bosne i Hercegovine
(Službeni glasnik Brčko distrikta BiH 21/24 (prečišćeni tekst), 27/26, 35/26 (ispravka)):

* čl. 127 st. 4: "Direktora, odnosno pomoćnika direktora škole imenuje gradonačelnik na osnovu odluke
  Komisije na period od četiri godine …".
* čl. 119a st. 1: "Komisija za izbor direktora i pomoćnika direktora (u daljnjem tekstu: Komisija) je
  organ koji vrši izbor direktora i pomoćnika direktora u školama čiji je osnivač Distrikt." St. 2: "Za
  svaki raspisani javni konkurs gradonačelnik imenuje Komisiju" of five members: the head of the
  Department, two of its staff, two employees "neke škole čiji je osnivač Distrikt". The school board is
  not on it.
* čl. 120 tač. e, čl. 121 st. 6: the Commission decides on the choice of the candidate.
* čl. 124 st. 1–3: the Mayor must issue the appointment within eight days of the choice becoming final;
  if not, "smatra se da je saglasan s odlukom Odbora, odnosno Komisije", and the Commission's decision
  "zamjenjuje rješenje o imenovanju". So a lawful appointment comes from the Mayor or, by default, from
  the Commission's decision; never from the school board.
* čl. 20: "Osnovna i srednja škola, koju osniva Distrikt, ima status javnih ustanova".
* čl. 125 st. 1, 2: the school board is the school's governing body, its members appointed by the Mayor;
  čl. 126 lists its powers, which do not include the director.

**The conduct.** One appointment act, issued by one body (or, for the default of čl. 124 st. 2–3, the
Commission's decision standing in for it).

**Reading.** As in BIH-0292: the state laws delegate the procedure, not the appointing body, so no state
norm `yield`s. Brčko District is a legal order of its own (`Jurisdiction.brcko`); the state laws expressly
bind its authorities (čl. 1 st. 16; čl. 24). `conflict`'s witness is a gymnasium, so it needs only the first
framework law; `conflict_vocational` uses the special one for a technical school.
-/

namespace BihLaw.Findings.Bih0294CrossCheck

open BihLaw

/-- The body whose act appoints a school's director. -/
inductive Appointer where
  | schoolBoard
  | mayor
  /-- the Komisija za izbor direktora, whose decision replaces the appointment (čl. 124 st. 2–3) -/
  | commission
  | departmentHead
  deriving Repr, DecidableEq

/-- An appointment of the director of a primary or secondary school. -/
structure Situation where
  /-- an institution registered under the laws in force in BiH to provide primary or secondary
  education: a "škola" of the Okvirni zakon (čl. 1 st. 16) -/
  registeredSchool : Bool
  /-- a school of the Brčko Zakon o obrazovanju u osnovnim i srednjim školama (čl. 1) -/
  brckoSchool : Bool
  /-- founded by the District (čl. 20, čl. 119a st. 1) -/
  foundedByDistrict : Bool
  /-- a public school ("javna škola", Okvirni zakon čl. 52 st. 1; čl. 20 Brčko: a school the District
  founds is a public institution) -/
  publicSchool : Bool
  /-- an institution of secondary vocational education (Okvirni zakon o srednjem stručnom obrazovanju i
  obuci čl. 2 tač. b); false for a gymnasium or a primary school -/
  vocationalSchool : Bool
  /-- the act is the appointment of the school's director -/
  directorAppointment : Bool
  /-- the Commission has decided on the choice of the candidate (čl. 120 tač. e, čl. 121 st. 6) -/
  commissionDecided : Bool
  deriving Repr, DecidableEq

/-- Whose act appoints. -/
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

def zoos (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law,
    act := "Zakon o obrazovanju u osnovnim i srednjim školama Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 21/24 (prečišćeni tekst), 27/26, 35/26 (ispravka)",
    article }

/-- Okvirni zakon o osnovnom i srednjem obrazovanju čl. 52 st. 1: "Direktora javne škole imenuje školski
odbor". -/
def stateBoard : Norm Situation Conduct :=
  { source := ozoso "čl. 52 st. 1",
    scope := fun s => s.registeredSchool = true ∧ s.publicSchool = true ∧ s.directorAppointment = true,
    deontic := .duty fun _ c => c.appointer = .schoolBoard }

/-- Okvirni zakon o srednjem stručnom obrazovanju i obuci čl. 17 st. 1: "Direktora javne škole imenuje
školski odbor …", for the schools of čl. 2 tač. b. -/
def stateVocationalBoard : Norm Situation Conduct :=
  { source := ozssoo "čl. 17 st. 1",
    scope := fun s => s.vocationalSchool = true ∧ s.publicSchool = true ∧ s.directorAppointment = true,
    deontic := .duty fun _ c => c.appointer = .schoolBoard }

/-- Brčko čl. 127 st. 4 with čl. 119a st. 1, 2 and čl. 124 st. 2–3: "Direktora … škole imenuje
gradonačelnik na osnovu odluke Komisije"; the Commission acts "u školama čiji je osnivač Distrikt"; and
the Commission's decision replaces the appointment if the Mayor issues none within eight days. Conditions:
a school of this law founded by the District, the director's appointment, the Commission's decision. -/
def brckoMayor : Norm Situation Conduct :=
  { source := zoos "čl. 127 st. 4",
    scope := fun s => s.brckoSchool = true ∧ s.foundedByDistrict = true ∧
      s.directorAppointment = true ∧ s.commissionDecided = true,
    deontic := .duty fun _ c => c.appointer = .mayor ∨ c.appointer = .commission }

theorem clash (s : Situation) : Deontic.Clash stateBoard.deontic brckoMayor.deontic s := by
  intro c ⟨h1, h2⟩
  rcases h2 with h2 | h2 <;> exact Appointer.noConfusion (h1.symm.trans h2)

theorem clash_vocational (s : Situation) :
    Deontic.Clash stateVocationalBoard.deontic brckoMayor.deontic s := by
  intro c ⟨h1, h2⟩
  rcases h2 with h2 | h2 <;> exact Appointer.noConfusion (h1.symm.trans h2)

/-- The witness: a gymnasium founded by Brčko District (a public institution, čl. 20), registered for
secondary education; the Commission has chosen the candidate. -/
def witness : Situation :=
  { registeredSchool := true, brckoSchool := true, foundedByDistrict := true, publicSchool := true,
    vocationalSchool := false, directorAppointment := true, commissionDecided := true }

/-- The director of a District school: the Okvirni zakon requires the school board to appoint, the Brčko
law the Mayor on the Commission's decision (or the Commission's decision itself). Different legal orders,
neither yielding: genuine. -/
theorem conflict : GenuineConflict stateBoard brckoMayor :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, clash witness⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- A technical school founded by the District. -/
def witnessVocational : Situation := { witness with vocationalSchool := true }

theorem conflict_vocational : GenuineConflict stateVocationalBoard brckoMayor :=
  ⟨witnessVocational, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, clash_vocational witnessVocational⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0294CrossCheck
