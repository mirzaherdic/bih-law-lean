import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1653, cross-check (MH-1496)

Second formalization, written without reading `BihLaw.Findings.Bih1653` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1496, the text of both decrees in `corpus/` and the drawings on the
gazette pages (Službene novine Kantona Sarajevo 5/00, pp. 221-233; the annex of Službene novine Federacije BiH 48/09).

**The texts.** KS Prilog tač. 1.3.1: a ramp's "poželjni nagib" is "1:20 (5%), a najveći dopušteni nagib 1:12 (8,3%)". FBiH
čl. 10 st. 2: "Kosina mora …, odnosno imati: 1) dopušteni nagib do max. 6%".

**Both decrees govern the works.** The cantonal one covers "planiranja, projektovanja, izgradnje i izvođenja drugih zahvata
na zgradama visokogradnje i svim otvorenim i pristupnim površinama za kretanje invalidnih lica na području Kantona
Sarajevo" (čl. 1) and is kept in application by the Zakon o prostornom uređenju Kantona Sarajevo 24/17 (čl. 67 st. 2,
čl. 180). The federal one covers the buildings of its čl. 5, which must be designed and built with its conditions (čl. 2
st. 1, čl. 44, čl. 51), in all of the Federation. Neither names the other; they are of two legal orders.

**A permission.** The canton tells the preferred slope from the steepest one it still permits ("dopušteni"); whoever builds at 1:12
is within what it allows. As two ceilings the rules could both be kept (`both_kept_at_five_percent`); the conflict is that
one allows what the other forbids.

**Čl. 1 st. 2 of the federal decree** ("Odredbe ove Uredbe ne mogu predstavljati ograničenje za primjenu uvjeta većeg stepena
pristupačnosti") lets stricter conditions stand. It cannot help here: a steeper ramp is
harder to use, and the canton itself prefers the gentler slope.

**A drawing that differs.** Slika 15 of the federal annex, an example of indoor communications (čl. 17 st. 2), shows a ramp of
"5-8,3 %". Čl. 17 st. 1 tač. 3 sends such ramps back to the rules of the decree, so čl. 10 holds for them too; but the
drawing leaves a doubt indoors. The witness is an outdoor ramp (Slika 6, without a slope), and the federal norm here
is kept to outdoor ramps, so nothing rests on that doubt.
-/

namespace BihLaw.Findings.Bih1653CrossCheck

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
  /-- a height difference is overcome by a ramp (KS tač. 1.3, 4.1; FBiH čl. 9, čl. 10 st. 1) -/
  ramp : Bool
  /-- the ramp is outdoors ("u unutarnjem ili vanjskom prostoru", FBiH čl. 10 st. 1) -/
  outdoors : Bool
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

/-- The slope of the ramp: it climbs `rise` over the horizontal length `run`. -/
structure Slope where
  rise : Nat
  run : Nat
  deriving DecidableEq, Repr

/-- KS Prilog tač. 1.3.1: "najveći dopušteni nagib 1:12 (8,3%)". -/
def ksSlope : Norm Works Slope :=
  { source := ks "Prilog tač. 1.3.1"
    scope := fun w => KsScope w ∧ w.ramp = true
    deontic := .permission fun _ c => 0 < c.run ∧ 12 * c.rise ≤ c.run }

/-- FBiH čl. 10 st. 2 tač. 1: "dopušteni nagib do max. 6%", for ramps outdoors (see above). -/
def fbihSlope : Norm Works Slope :=
  { source := fbih "čl. 10 st. 2 tač. 1"
    scope := fun w => FbihScope w ∧ w.ramp = true ∧ w.outdoors = true
    exceptions := [earlierProject, heritage, nature]
    deontic := .duty fun _ c => 0 < c.run ∧ 100 * c.rise ≤ 6 * c.run }

/-- The federal rule for every ramp, indoors too, as čl. 10 st. 1 words it. -/
def fbihSlopeEverywhere : Norm Works Slope :=
  { fbihSlope with scope := fun w => FbihScope w ∧ w.ramp = true }

/-- A new health centre in Sarajevo whose entrance is reached from the street by an outdoor ramp. -/
def witness : Works :=
  { inKantonSarajevo := true, designedOrBuilt := true, publicOrBusiness := true, filedBeforeDecree := false
    heritageDeviation := false, natureProtection := false
    ramp := true, outdoors := true }

/-- **The conflict.** The canton allows the ramp a slope of 1:12 (8,3 %); the Federation forbids more than 6 %. -/
theorem conflict : GenuineConflict ksSlope fbihSlope :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl⟩, rfl⟩,
    ⟨⟨⟨rfl, rfl⟩, rfl, rfl⟩, by simp [fbihSlope, earlierProject, heritage, nature, witness]⟩,
    ⟨1, 12⟩, by decide, by decide⟩,
    unsettled_of_order_ne (by simp [ksSlope, fbihSlope, ks, fbih]) id id⟩

/-- The same with the federal rule read for all ramps, as its text is. -/
theorem conflict_everywhere : GenuineConflict ksSlope fbihSlopeEverywhere :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl⟩, rfl⟩,
    ⟨⟨⟨rfl, rfl⟩, rfl⟩, by simp [fbihSlopeEverywhere, fbihSlope, earlierProject, heritage, nature, witness]⟩,
    ⟨1, 12⟩, by decide, by decide⟩,
    unsettled_of_order_ne (by simp [ksSlope, fbihSlopeEverywhere, fbihSlope, ks, fbih]) id id⟩

/-- Control: a ramp at the canton's preferred 1:20 (5 %) keeps both limits, so as two ceilings they do not clash. -/
theorem both_kept_at_five_percent : 12 * 1 ≤ 20 ∧ 100 * 1 ≤ 6 * 20 := by decide

end BihLaw.Findings.Bih1653CrossCheck
