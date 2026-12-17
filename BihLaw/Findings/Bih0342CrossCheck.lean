import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0342, cross-check (MH-535)

Second formalization, written without reading `BihLaw.Findings.Bih0342` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**State law.** Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik
BiH 88/07):

* čl. 37 st. 2: "Direktor predškolske ustanove mora imati visoku stručnu spremu iz oblasti predškolskog
  odgoja, pedagogije, specijalne pedagogije ili psihologije. Izuzetno, za direktora predškolske ustanove
  može biti imenovan istaknuti, u praksi dokazani nastavnik predškolskog odgoja i obrazovanja." The
  second sentence is an exception to the first.
* čl. 1 st. 2: "Principi, ciljevi i standardi utvrđeni ovim zakonom i na osnovu ovog zakona ne mogu se
  smanjivati." The qualification is a floor the District may not lower.
* čl. 3: the education authorities of "Brčko Distriktu" and the institutions registered in BiH for
  preschool education "obavezni su primjenjivati i poštivati principe i norme utvrđene ovim zakonom".
* čl. 53 st. 2: "Odredbe ovog zakona odnose se i na privatne predškolske ustanove."

**Brčko law.** Zakon o predškolskom vaspitanju i obrazovanju u Brčko distriktu Bosne i Hercegovine
(Službeni glasnik Brčko distrikta BiH 13/07, …, 24/20, …, 31/25), čl. 39: "Za direktora i pomoćnika
direktora predškolske ustanove može biti imenovana osoba koja pored općih uslova ispunjava i sljedeće
posebne uslove: a) visoka stručna sprema u oblasti predškolskog odgoja, osnovnog i srednjeg obrazovanja,
pedagogije, specijalne pedagogije, psihologije ili pedagogije-psihologije; b) najmanje pet godina radnog
iskustva u struci nakon sticanja visoke stručne spreme; c) izražene organizacione sposobnosti."

**The conduct.** Whether the candidate is appointed director.

**Reading.** 'pedagogija-psihologija' is counted as pedagogy and psychology, so the state law accepts it
too; only 'osnovnog i srednjeg obrazovanja' is outside the state list. A degree for teaching in primary or
secondary schools does not make its holder an 'istaknuti, u praksi dokazani nastavnik predškolskog odgoja
i obrazovanja'. Neither law gives way to the other. 'izražene organizacione sposobnosti' (tač. c) is an
open term, decided by the gradonačelnik on the proposal of the Odbor za zapošljavanje u obrazovnim
institucijama (Brčko čl. 38 st. 2), by the founder for a private institution (čl. 38 st. 6); the conflict is
proved on its determination. (The blind version encoded it as a `Bool` the witness set to true; changed to
an `OpenTerm` after the comparison with `BihLaw.Findings.Bih0342`, as docs/method.md "Open terms" requires.)
-/

namespace BihLaw.Findings.Bih0342CrossCheck

open BihLaw

/-- A candidate for director of a preschool institution and the appointment. -/
structure Situation where
  /-- an institution registered in BiH for preschool education (Okvirni zakon čl. 3) -/
  registeredPreschool : Bool
  /-- a preschool institution of Brčko District (Brčko Zakon čl. 1) -/
  brckoPreschool : Bool
  /-- the post is that of director (not assistant director) -/
  directorPost : Bool
  /-- the candidate meets the general conditions ("opći uslovi") -/
  generalConditions : Bool
  /-- higher education (visoka stručna sprema) in preschool education -/
  vssPreschool : Bool
  /-- … in pedagogy, special pedagogy, psychology or pedagogy-psychology -/
  vssPedagogyPsychology : Bool
  /-- … in primary and secondary education ("osnovnog i srednjeg obrazovanja") -/
  vssPrimarySecondary : Bool
  /-- at least five years' experience in the profession after the degree (Brčko čl. 39 tač. b) -/
  fiveYears : Bool
  /-- a distinguished preschool teacher proven in practice (Okvirni zakon čl. 37 st. 2, second
  sentence) -/
  distinguishedPreschoolTeacher : Bool
  deriving Repr, DecidableEq

/-- Whether the candidate is appointed. -/
structure Conduct where
  appoint : Bool
  deriving Repr, DecidableEq

def ozpoo (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 88/07", article }

def zpvoBd (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law,
    act := "Zakon o predškolskom vaspitanju i obrazovanju u Brčko distriktu Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 13/07, 19/07, 39/08, 21/10, 48/16, 22/17, 24/20, " ++
      "13/21, 13/22, 31/23, 31/25", article }

/-- Brčko čl. 39 tač. c: 'izražene organizacione sposobnosti'. -/
def organisationalAbility : OpenTerm Situation :=
  { term := "izražene organizacione sposobnosti", source := zpvoBd "čl. 39 tač. c",
    decidedBy := "the gradonačelnik on the proposal of the Odbor za zapošljavanje u obrazovnim " ++
      "institucijama (čl. 38 st. 2); the founder of a private institution (čl. 38 st. 6)",
    why := "the law gives no criteria for organisational ability" }

/-- Okvirni zakon čl. 37 st. 2, second sentence: "Izuzetno, za direktora predškolske ustanove može biti
imenovan istaknuti, u praksi dokazani nastavnik predškolskog odgoja i obrazovanja." -/
def distinguishedTeacher : Exception Situation :=
  { source := ozpoo "čl. 37 st. 2", holds := fun s => s.distinguishedPreschoolTeacher = true }

/-- Okvirni zakon čl. 37 st. 2: "Direktor predškolske ustanove mora imati visoku stručnu spremu iz
oblasti predškolskog odgoja, pedagogije, specijalne pedagogije ili psihologije." Conditions: an
institution registered for preschool education (čl. 3; private ones too, čl. 53 st. 2), the director's
post. Only a candidate with such a degree may be appointed. Exception: a distinguished preschool teacher. -/
def stateQualification : Norm Situation Conduct :=
  { source := ozpoo "čl. 37 st. 2",
    scope := fun s => s.registeredPreschool = true ∧ s.directorPost = true,
    exceptions := [distinguishedTeacher],
    deontic := .duty fun s c =>
      c.appoint = true → (s.vssPreschool = true ∨ s.vssPedagogyPsychology = true) }

/-- Brčko čl. 39: "Za direktora … predškolske ustanove može biti imenovana osoba koja pored općih uslova
ispunjava i sljedeće posebne uslove: a) visoka stručna sprema u oblasti predškolskog odgoja, osnovnog i
srednjeg obrazovanja, pedagogije, specijalne pedagogije, psihologije ili pedagogije-psihologije; b) najmanje
pet godina radnog iskustva …; c) izražene organizacione sposobnosti." Conditions: a Brčko preschool
institution, the director's post, the general conditions, tač. a, b and c. -/
def brckoQualification : Norm Situation Conduct :=
  { source := zpvoBd "čl. 39",
    scope := fun s => s.brckoPreschool = true ∧ s.directorPost = true ∧ s.generalConditions = true ∧
      (s.vssPreschool = true ∨ s.vssPrimarySecondary = true ∨ s.vssPedagogyPsychology = true) ∧
      s.fiveYears = true ∧ organisationalAbility.Holds s,
    deontic := .permission fun _ c => c.appoint = true }

/-- The witness: a candidate for director of a public kindergarten in Brčko District, registered for
preschool education, who holds a university degree as a primary school class teacher, has eight years'
teaching experience, meets the general conditions, holds no degree in
preschool education, pedagogy, special pedagogy or psychology, and has never been a preschool teacher. -/
def witness : Situation :=
  { registeredPreschool := true, brckoPreschool := true, directorPost := true, generalConditions := true,
    vssPreschool := false, vssPedagogyPsychology := false, vssPrimarySecondary := true,
    fiveYears := true, distinguishedPreschoolTeacher := false }

theorem state_applies : stateQualification.applies witness := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he
  simp only [stateQualification, List.mem_singleton] at he
  subst he
  simp [distinguishedTeacher, witness]

theorem brcko_applies (h : Determined [organisationalAbility] witness) :
    brckoQualification.applies witness :=
  Norm.applies_of_no_exceptions rfl
    ⟨rfl, rfl, rfl, Or.inr (Or.inl rfl), rfl, h _ (List.mem_singleton.mpr rfl)⟩

/-- Appointing the candidate: allowed by Brčko čl. 39, not compliant with Okvirni zakon čl. 37 st. 2. -/
theorem clash : Deontic.Clash stateQualification.deontic brckoQualification.deontic witness :=
  ⟨⟨true⟩, rfl, by simp [witness]⟩

/-- A class teacher appointed director of a Brčko kindergarten: if the appointing body finds her
organisational abilities marked, allowed by the Brčko law, excluded by the Okvirni zakon. Different legal
orders, neither yielding: genuine. -/
theorem conflict (h : Determined [organisationalAbility] witness) :
    GenuineConflict stateQualification brckoQualification :=
  ⟨witness, ⟨state_applies, brcko_applies h, clash⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0342CrossCheck
