import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0345, cross-check (MH-535)

Second formalization, written without reading `BihLaw.Findings.Bih0345` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**State law.** Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik
BiH 88/07):

* čl. 37 st. 2: "Direktor predškolske ustanove mora imati visoku stručnu spremu iz oblasti predškolskog
  odgoja, pedagogije, specijalne pedagogije ili psihologije. Izuzetno, za direktora predškolske ustanove
  može biti imenovan istaknuti, u praksi dokazani nastavnik predškolskog odgoja i obrazovanja."
* čl. 1 st. 2: "Principi, ciljevi i standardi utvrđeni ovim zakonom i na osnovu ovog zakona ne mogu se
  smanjivati."
* čl. 3: the education authorities of the "Republici Srpskoj" and the institutions registered in BiH for
  preschool education "obavezni su primjenjivati i poštivati principe i norme utvrđene ovim zakonom".
* čl. 53 st. 2: "Odredbe ovog zakona odnose se i na privatne predškolske ustanove."

**RS law.** Zakon o predškolskom vaspitanju i obrazovanju (Službeni glasnik Republike Srpske 100/25,
59/26), čl. 87:

* st. 1: "Za direktora predškolske ustanove može biti imenovano lice koje ispunjava uslove iz člana 53.
  ovog zakona." (the conditions for educators and stručni saradnici)
* st. 2: "U predškolskoj ustanovi za direktora može biti imenovano, pored lica iz stava 1. ovog člana, i
  lice koje ima završen prvi ciklus odgovarajućeg studijskog programa potreban za rad u vaspitno-obrazovnim
  ustanovama na poslovima nastavnika ili stručnog saradnika, te diplomirani pravnik i diplomirani
  ekonomista."
* st. 3: besides the general conditions, "1) najmanje pet godina radnog iskustva u svojoj struci nakon
  sticanja odgovarajućeg visokog obrazovanja i 2) da nije osuđivano pravosnažnom presudom na bezuslovnu
  kaznu zatvora, da se protiv njega ne vodi krivični postupak i da se ne vodi u Registru lica pravosnažno
  osuđenih za krivična djela seksualne zloupotrebe i iskorišćavanja djece."
* st. 4: when a director of st. 2 is appointed, the director must appoint an assistant director for
  educational work from the educators or stručni saradnici. A duty that follows the appointment, not a
  condition of it.

**The conduct.** Whether the candidate is appointed director.

**Reading.** A law graduate holds no degree in preschool education, pedagogy, special pedagogy or
psychology and is not a preschool teacher. Neither law gives way to the other.
-/

namespace BihLaw.Findings.Bih0345CrossCheck

open BihLaw

/-- A candidate for director of a preschool institution and the appointment. -/
structure Situation where
  /-- an institution registered in BiH for preschool education (Okvirni zakon čl. 3) -/
  registeredPreschool : Bool
  /-- a preschool institution under the RS law (čl. 1, čl. 3 st. 3) -/
  rsPreschool : Bool
  /-- the post is that of director -/
  directorPost : Bool
  /-- the candidate meets the general conditions -/
  generalConditions : Bool
  /-- higher education in preschool education -/
  vssPreschool : Bool
  /-- higher education in pedagogy, special pedagogy or psychology -/
  vssPedagogyPsychology : Bool
  /-- the candidate is a "diplomirani pravnik" or a "diplomirani ekonomista" (RS čl. 87 st. 2) -/
  lawOrEconomicsGraduate : Bool
  /-- at least five years' experience in the profession after the degree (RS čl. 87 st. 3 tač. 1) -/
  fiveYears : Bool
  /-- not convicted, no criminal proceedings, not in the register (RS čl. 87 st. 3 tač. 2) -/
  noConvictionOrProceedings : Bool
  /-- a distinguished preschool teacher proven in practice (Okvirni zakon čl. 37 st. 2) -/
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

def zpvo (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o predškolskom vaspitanju i obrazovanju",
    gazette := "Službeni glasnik Republike Srpske 100/25, 59/26", article }

/-- Okvirni zakon čl. 37 st. 2, second sentence: "Izuzetno, za direktora predškolske ustanove može biti
imenovan istaknuti, u praksi dokazani nastavnik predškolskog odgoja i obrazovanja." -/
def distinguishedTeacher : Exception Situation :=
  { source := ozpoo "čl. 37 st. 2", holds := fun s => s.distinguishedPreschoolTeacher = true }

/-- Okvirni zakon čl. 37 st. 2: "Direktor predškolske ustanove mora imati visoku stručnu spremu iz
oblasti predškolskog odgoja, pedagogije, specijalne pedagogije ili psihologije." Conditions: a registered
preschool institution (čl. 3, private ones too, čl. 53 st. 2), the director's post. Exception: a
distinguished preschool teacher. -/
def stateQualification : Norm Situation Conduct :=
  { source := ozpoo "čl. 37 st. 2",
    scope := fun s => s.registeredPreschool = true ∧ s.directorPost = true,
    exceptions := [distinguishedTeacher],
    deontic := .duty fun s c =>
      c.appoint = true → (s.vssPreschool = true ∨ s.vssPedagogyPsychology = true) }

/-- RS čl. 87 st. 2 with st. 3: "za direktora može biti imenovano … te diplomirani pravnik i diplomirani
ekonomista", who besides the general conditions has "najmanje pet godina radnog iskustva u svojoj struci"
and no conviction, proceedings or register entry. Conditions: an RS preschool institution, the director's
post, the general conditions, a law or economics graduate, st. 3 tač. 1 and 2. (The teacher and stručni
saradnik first-cycle alternative of st. 2 is not modelled; it only widens the permission.) -/
def rsQualification : Norm Situation Conduct :=
  { source := zpvo "čl. 87 st. 2",
    scope := fun s => s.rsPreschool = true ∧ s.directorPost = true ∧ s.generalConditions = true ∧
      s.lawOrEconomicsGraduate = true ∧ s.fiveYears = true ∧ s.noConvictionOrProceedings = true,
    deontic := .permission fun _ c => c.appoint = true }

/-- The witness: a graduate lawyer with seven years' legal practice, no conviction or criminal
proceedings, meeting the general conditions, applies to be director of a kindergarten in the RS registered
for preschool education; the candidate holds no degree in preschool education, pedagogy, special
pedagogy or psychology and has never been a preschool teacher. -/
def witness : Situation :=
  { registeredPreschool := true, rsPreschool := true, directorPost := true, generalConditions := true,
    vssPreschool := false, vssPedagogyPsychology := false, lawOrEconomicsGraduate := true,
    fiveYears := true, noConvictionOrProceedings := true, distinguishedPreschoolTeacher := false }

theorem state_applies : stateQualification.applies witness := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he
  simp only [stateQualification, List.mem_singleton] at he
  subst he
  simp [distinguishedTeacher, witness]

theorem rs_applies : rsQualification.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩

theorem clash : Deontic.Clash stateQualification.deontic rsQualification.deontic witness :=
  ⟨⟨true⟩, rfl, by simp [witness]⟩

/-- A law graduate appointed director of an RS kindergarten: allowed by the RS law, excluded by the
Okvirni zakon. Different legal orders, neither yielding: genuine. -/
theorem conflict : GenuineConflict stateQualification rsQualification :=
  ⟨witness, ⟨state_applies, rs_applies, clash⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0345CrossCheck
