import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1652, cross-check (MH-1496)

Second formalization, written without reading `BihLaw.Findings.Bih1652` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1496, the text of both decrees in `corpus/` and the drawings on the
gazette pages (Službene novine Kantona Sarajevo 5/00, pp. 221-233; the annex of Službene novine Federacije BiH 48/09).

**The texts.** KS Prilog tač. 1.3.1: "Rampom se smatra čvrsta, izravnana, hrapava površina koja povezuje dva nivoa …, čija je
najmanja dopuštena širina 130 cm"; tač. 4.1: public buildings "moraju biti rampom ili u nivou povezani s javnom pješačkom
površinom". FBiH čl. 10 st. 2: "Kosina mora …, odnosno imati: … 2) svijetlu širinu od tačno 90 cm".

**Both decrees govern the works.** The cantonal one covers "planiranja, projektovanja, izgradnje i izvođenja drugih zahvata
na zgradama visokogradnje i svim otvorenim i pristupnim površinama za kretanje invalidnih lica na području Kantona
Sarajevo" (čl. 1) and is kept in application by the Zakon o prostornom uređenju Kantona Sarajevo 24/17 (čl. 67 st. 2,
čl. 180). The federal one covers the buildings of its čl. 5, which must be designed and built with its conditions (čl. 2
st. 1, čl. 44, čl. 51), in all of the Federation. Neither names the other; they are of two legal orders.

**What is measured.** The canton gives the width of the surface, the Federation the clear width. Slika 6 of the federal annex
(part of the decree, čl. 3 st. 1) draws the 90 cm as the surface between the two kerbs of čl. 10 st. 2 tač. 6, each 5 to 10 cm
wide. So the two measure the same thing, and even from outer edge to outer edge the federal ramp is at most 110 cm
(`conflict_outer_edges`). Slika 7, on handrails, has 120 cm between them; it serves stairs too (čl. 11 st. 1 tač. 8), whose
outdoor flight is 120 cm (tač. 4), so it is not read as a second width of the ramp.

**The doubt.** Is a wider ramp a condition "većeg stepena pristupačnosti" (čl. 1 st. 2)? For: more room to pass. Against:
"tačno" excludes a wider one, and at 90 cm both rails are within reach. The text does not say, so the term is open and the
theorem assumes it does not hold; if it does, nothing collides (`no_collision_if_higher_degree`).
-/

namespace BihLaw.Findings.Bih1652CrossCheck

open BihLaw

/-- Works on one building or public surface. -/
structure Works where
  /-- in the territory of Kanton Sarajevo (KS čl. 1) -/
  inKantonSarajevo : Bool
  /-- planned, designed, built or altered now (KS čl. 1; FBiH čl. 2 st. 1, čl. 44, čl. 51) -/
  designedOrBuilt : Bool
  /-- a building of public or business use of FBiH čl. 5 st. 2, whose list includes stops, streets and squares -/
  publicOrBusiness : Bool
  /-- the application with the main project was filed before the federal decree took effect (čl. 64) -/
  filedBeforeDecree : Bool
  /-- reconstruction of cultural heritage, with the heritage body's consent to deviate (čl. 52) -/
  heritageDeviation : Bool
  /-- protected nature area whose aims the conditions would endanger (čl. 53 st. 1) -/
  natureProtection : Bool
  /-- a height difference on the way for persons of reduced mobility is overcome by a ramp (KS tač. 1.3, 4.1; FBiH čl. 9, 10 st. 1) -/
  ramp : Bool
  deriving DecidableEq, Repr

def ks (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .bylaw
    act := "Uredba o urbanističko-tehničkim uvjetima, prostornim standardima i normativima za otklanjanje i sprječavanje stvaranja arhitektonsko-urbanističkih barijera za kretanje invalidnih lica koja koriste tehnička i ortopedska pomagala"
    gazette := "Službene novine Kantona Sarajevo 5/00", article }

def fbih (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Uredba o prostornim standardima, urbanističko-tehničkim uvjetima i normativima za sprječavanje stvaranja arhitektonsko-urbanističkih prepreka za osobe sa umanjenim tjelesnim mogućnostima"
    gazette := "Službene novine Federacije BiH 48/09, 99/14", article }

/-- KS čl. 1, with the annex made part of the decree by čl. 2. -/
def KsScope (w : Works) : Prop := w.inKantonSarajevo = true ∧ w.designedOrBuilt = true

/-- FBiH čl. 2 st. 1, čl. 5 st. 1 and 2, čl. 44 st. 1. -/
def FbihScope (w : Works) : Prop := w.designedOrBuilt = true ∧ w.publicOrBusiness = true

/-- FBiH čl. 64: a main project under the earlier decree 10/04, filed before this one took effect. -/
def earlierProject : Exception Works :=
  { source := fbih "čl. 64", holds := fun w => w.filedBeforeDecree = true }

/-- FBiH čl. 52: "dopušteno je iznimno odstupiti od propisanih uvjeta pristupačnosti, uz prethodno pribavljenu saglasnost
nadležne institucije za zaštitu kulturno-historijskog naslijeđa". -/
def heritage : Exception Works :=
  { source := fbih "čl. 52", holds := fun w => w.heritageDeviation = true }

/-- FBiH čl. 53 st. 1: "neće se primijeniti odredbe ove Uredbe, ako bi se njihovom primjenom ugrozili ciljevi propisane
zaštite". -/
def nature : Exception Works :=
  { source := fbih "čl. 53 st. 1", holds := fun w => w.natureProtection = true }

/-- The ramp as built, in cm. -/
structure Ramp where
  /-- the surface between the kerbs -/
  clear : Nat
  /-- the width of each kerb -/
  kerb : Nat
  deriving DecidableEq, Repr

/-- FBiH čl. 1 st. 2: "Odredbe ove Uredbe ne mogu predstavljati ograničenje za primjenu uvjeta većeg stepena
pristupačnosti". `Holds w`: in `w`, a ramp surface of at least 130 cm is such a condition. -/
def higherDegree : OpenTerm Works :=
  { term := "uvjeta većeg stepena pristupačnosti"
    source := fbih "čl. 1 st. 2"
    decidedBy := "the body that issues the urbanistic consent and the building permit, the inspection, and the courts"
    why := "a wider ramp gives more room, but the decree fixes the width at exactly 90 cm, which keeps both handrails within reach; which serves accessibility better is a judgement" }

/-- FBiH čl. 1 st. 2 as an exception: a condition of a higher degree of accessibility is not limited by the decree. -/
def higherDegreeStands : Exception Works :=
  { source := fbih "čl. 1 st. 2", holds := fun w => higherDegree.Holds w }

/-- KS Prilog tač. 1.3.1: a ramp of "najmanja dopuštena širina 130 cm". -/
def ksWidth : Norm Works Ramp :=
  { source := ks "Prilog tač. 1.3.1"
    scope := fun w => KsScope w ∧ w.ramp = true
    deontic := .duty fun _ c => 130 ≤ c.clear }

/-- The same with the width taken over the kerbs, the reading easiest to meet. -/
def ksOuterWidth : Norm Works Ramp :=
  { ksWidth with deontic := .duty fun _ c => 130 ≤ c.clear + 2 * c.kerb }

/-- FBiH čl. 10 st. 2 tač. 2: a ramp used as an accessibility condition has "svijetlu širinu od tačno 90 cm". -/
def fbihWidth : Norm Works Ramp :=
  { source := fbih "čl. 10 st. 2 tač. 2"
    scope := fun w => FbihScope w ∧ w.ramp = true
    exceptions := [earlierProject, heritage, nature, higherDegreeStands]
    deontic := .duty fun _ c => c.clear = 90 }

/-- The same with the kerbs of tač. 6 as Slika 6 draws them, 5 to 10 cm wide. -/
def fbihWidthAndKerbs : Norm Works Ramp :=
  { fbihWidth with deontic := .duty fun _ c => c.clear = 90 ∧ 5 ≤ c.kerb ∧ c.kerb ≤ 10 }

/-- A new health centre in Sarajevo whose entrance is reached from the street by a ramp. -/
def witness : Works :=
  { inKantonSarajevo := true, designedOrBuilt := true, publicOrBusiness := true, filedBeforeDecree := false
    heritageDeviation := false, natureProtection := false
    ramp := true }

theorem fbihApplies (h : ¬ higherDegree.Holds witness) : fbihWidth.applies witness :=
  ⟨⟨⟨rfl, rfl⟩, rfl⟩, by
    simpa [fbihWidth, earlierProject, heritage, nature, higherDegreeStands, witness] using h⟩

/-- **The conflict.** The canton wants the ramp of the health centre at least 130 cm wide, the Federation exactly 90 cm, if the
competent body does not find the wider ramp a condition of a higher degree of accessibility. -/
theorem conflict (h : ¬ higherDegree.Holds witness) : GenuineConflict ksWidth fbihWidth :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl⟩, rfl⟩, fbihApplies h,
    fun c ⟨h₁, h₂⟩ => by
      have h₁ : 130 ≤ c.clear := h₁
      have h₂ : c.clear = 90 := h₂
      omega⟩,
    unsettled_of_order_ne (by simp [ksWidth, fbihWidth, ks, fbih]) id id⟩

/-- Measured over the kerbs, the two still collide: 90 + 2 × 10 = 110 cm. -/
theorem conflict_outer_edges (h : ¬ higherDegree.Holds witness) : GenuineConflict ksOuterWidth fbihWidthAndKerbs :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl⟩, rfl⟩, fbihApplies h,
    fun c ⟨h₁, h₂⟩ => by
      have h₁ : 130 ≤ c.clear + 2 * c.kerb := h₁
      have h₂ : c.clear = 90 ∧ 5 ≤ c.kerb ∧ c.kerb ≤ 10 := h₂
      omega⟩,
    unsettled_of_order_ne (by simp [ksOuterWidth, fbihWidthAndKerbs, ksWidth, fbihWidth, ks, fbih]) id id⟩

/-- Control: where the wider ramp is a condition of a higher degree of accessibility, the federal decree gives way. -/
theorem no_collision_if_higher_degree {w : Works} (h : higherDegree.Holds w) : ¬ Collide ksWidth fbihWidth w :=
  not_collide_of_defeated_right ⟨higherDegreeStands, by simp [fbihWidth], h⟩

end BihLaw.Findings.Bih1652CrossCheck
