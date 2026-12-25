import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1655, cross-check (MH-1496)

Second formalization, written without reading `BihLaw.Findings.Bih1655` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1496, the text of both decrees in `corpus/` and the drawings on the
gazette pages (Službene novine Kantona Sarajevo 5/00, pp. 221-233; the annex of Službene novine Federacije BiH 48/09).

**The texts.** KS Prilog tač. 1.7: "Javnim invalidskim WC-om … smatra se WC koji je izveden jednim od tri standardizirana tipa … Sva
tri tipa WC-a obavezno imaju: … - umivaonik 30 x 50 cm na visini od 80 cm, dobro učvršćen". FBiH čl. 18 st. 1: "WC mora …,
odnosno imati: … 9) inkluzivno oblikovan konzolni umivaonik najmanje širine 60 cm na visini od 80 cm".

**Both decrees govern the works.** The cantonal one covers "planiranja, projektovanja, izgradnje i izvođenja drugih zahvata
na zgradama visokogradnje i svim otvorenim i pristupnim površinama za kretanje invalidnih lica na području Kantona
Sarajevo" (čl. 1) and is kept in application by the Zakon o prostornom uređenju Kantona Sarajevo 24/17 (čl. 67 st. 2,
čl. 180). The federal one covers the buildings of its čl. 5, which must be designed and built with its conditions (čl. 2
st. 1, čl. 44, čl. 51), in all of the Federation. Neither names the other; they are of two legal orders.

**One washbasin.** Both decrees speak of the WC's washbasin in the singular, and their drawings (KS Slika 7, FBiH Slika 16) show one;
the conduct is that basin. The canton gives its size without "najmanje", which it writes where it means a minimum; whichever
of the two sides faces the user, it is under 60 cm.

**Čl. 1 st. 2 of the federal decree** ("Odredbe ove Uredbe ne mogu predstavljati ograničenje za primjenu uvjeta većeg stepena
pristupačnosti") lets stricter conditions stand. *Corrected after the comparison (MH-1496):* the version committed before
the first module was opened left the clause out, since 60 cm is a minimum and the canton's basin stays below it. The first
module points out that a smaller basin leaves more room to turn. The decree gives no scale for such a comparison, so the
clause is now an exception with an open term here too, and the theorem assumes that it does not hold.

**A drawing that differs.** Slika 16 of the federal annex marks the basin's side along the wall "≥ 50". By čl. 18 st. 2 it shows
"primjeri WC-a i uvjeti iz stava 1", so it illustrates st. 1 and does not replace it; the text says 60 (the Ministry's
consolidation too). Read as a second minimum, 50 leaves the one of 60 binding (`text_binds_beside_drawing`). Only if the
drawing displaced the text would a basin 50 cm wide meet both decrees (`compatible_if_drawing_displaced_text`).
-/

namespace BihLaw.Findings.Bih1655CrossCheck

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
  /-- a WC built for the needs of persons with disabilities and open to the public (KS tač. 1.7, 2.7, 5.5.1; FBiH čl. 18, where
  čl. 44, 48 or 49 require it) -/
  publicAccessibleWc : Bool
  /-- reconstruction of a small venue of čl. 49 st. 1 whose urbanistic consent sets a deviation (čl. 49 st. 4) -/
  smallVenueDeviation : Bool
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

/-- The washbasin, in cm. -/
structure Basin where
  /-- the side along the wall, which the user faces -/
  width : Nat
  depth : Nat
  deriving DecidableEq, Repr

/-- FBiH čl. 1 st. 2. `Holds w`: in `w`, a washbasin of 30 x 50 cm is such a condition (added after the comparison). -/
def higherDegree : OpenTerm Works :=
  { term := "uvjeta većeg stepena pristupačnosti"
    source := fbih "čl. 1 st. 2"
    decidedBy := "the body that issues the urbanistic consent and the building permit, the inspection, and the courts"
    why := "the decree gives no scale for comparing two measures; a smaller basin is under the minimum but leaves more room to turn" }

/-- FBiH čl. 1 st. 2 as an exception: a condition of a higher degree of accessibility is not limited by the decree. -/
def higherDegreeStands : Exception Works :=
  { source := fbih "čl. 1 st. 2", holds := fun w => higherDegree.Holds w }

/-- FBiH čl. 49 st. 4: "urbanističkom saglasnošću može se utvrditi odstupanje od uvjeta pristupačnosti iz toga stava". -/
def smallVenue : Exception Works :=
  { source := fbih "čl. 49 st. 4", holds := fun w => w.smallVenueDeviation = true }

/-- KS Prilog tač. 1.7: "obavezno imaju: … umivaonik 30 x 50 cm", whichever side is the width. -/
def ksBasin : Norm Works Basin :=
  { source := ks "Prilog tač. 1.7"
    scope := fun w => KsScope w ∧ w.publicAccessibleWc = true
    deontic := .duty fun _ c => (c.width = 50 ∧ c.depth = 30) ∨ (c.width = 30 ∧ c.depth = 50) }

/-- FBiH čl. 18 st. 1 tač. 9: "umivaonik najmanje širine 60 cm". -/
def fbihBasin : Norm Works Basin :=
  { source := fbih "čl. 18 st. 1 tač. 9"
    scope := fun w => FbihScope w ∧ w.publicAccessibleWc = true
    exceptions := [earlierProject, heritage, nature, smallVenue, higherDegreeStands]
    deontic := .duty fun _ c => 60 ≤ c.width }

/-- The public WC for persons with disabilities in a new health centre in Sarajevo (KS tač. 5.5.1; FBiH čl. 44 st. 1 tač. 5). -/
def witness : Works :=
  { inKantonSarajevo := true, designedOrBuilt := true, publicOrBusiness := true, filedBeforeDecree := false
    heritageDeviation := false, natureProtection := false
    publicAccessibleWc := true, smallVenueDeviation := false }

/-- **The conflict.** The canton prescribes a washbasin of 30 x 50 cm, the Federation one at least 60 cm wide, if
the competent body does not find the smaller basin a condition of a higher degree of accessibility. -/
theorem conflict (h : ¬ higherDegree.Holds witness) : GenuineConflict ksBasin fbihBasin :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl⟩, rfl⟩,
    ⟨⟨⟨rfl, rfl⟩, rfl⟩, by
      simpa [fbihBasin, earlierProject, heritage, nature, smallVenue, higherDegreeStands, witness] using h⟩,
    fun c ⟨h₁, h₂⟩ => by
      have h₁ : (c.width = 50 ∧ c.depth = 30) ∨ (c.width = 30 ∧ c.depth = 50) := h₁
      have h₂ : 60 ≤ c.width := h₂
      omega⟩,
    unsettled_of_order_ne (by simp [ksBasin, fbihBasin, ks, fbih]) id id⟩

/-- Control: where the smaller basin is a condition of a higher degree of accessibility, the federal decree gives way. -/
theorem no_collision_if_higher_degree {w : Works} (h : higherDegree.Holds w) : ¬ Collide ksBasin fbihBasin w :=
  not_collide_of_defeated_right ⟨higherDegreeStands, by simp [fbihBasin], h⟩

/-- With the drawing's minimum of 50 cm beside the text's 60, the text still decides. -/
theorem text_binds_beside_drawing (width : Nat) : (60 ≤ width ∧ 50 ≤ width) ↔ 60 ≤ width := by omega

/-- Control: were 50 cm (Slika 16) the only federal minimum, the canton's basin set lengthwise would meet both. -/
theorem compatible_if_drawing_displaced_text :
    ∃ c : Basin, ((c.width = 50 ∧ c.depth = 30) ∨ (c.width = 30 ∧ c.depth = 50)) ∧ 50 ≤ c.width :=
  ⟨⟨50, 30⟩, by decide⟩

end BihLaw.Findings.Bih1655CrossCheck
