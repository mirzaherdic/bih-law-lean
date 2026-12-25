import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1657, cross-check (MH-1496)

Second formalization, written without reading `BihLaw.Findings.Bih1657` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1496, the text of both decrees in `corpus/` and the drawings on the
gazette pages (Službene novine Kantona Sarajevo 5/00, pp. 221-233; the annex of Službene novine Federacije BiH 48/09).

**The texts.** KS Prilog tač. 2.1: "Stajališta putnika (peroni) za sredstva javnog prometa moraju biti dovoljno velika, širine najmanje
200 cm … Izuzetno, ukoliko postoje prostorne mogućnosti, širina stajališta može biti uža, ali ne uža od 140 cm." FBiH
čl. 37 st. 1: "Stanica i peron moraju …, odnosno imati: 1) dužinu … , a širinu najmanje 200 cm".

**Both decrees govern the works.** The cantonal one covers "planiranja, projektovanja, izgradnje i izvođenja drugih zahvata
na zgradama visokogradnje i svim otvorenim i pristupnim površinama za kretanje invalidnih lica na području Kantona
Sarajevo" (čl. 1) and is kept in application by the Zakon o prostornom uređenju Kantona Sarajevo 24/17 (čl. 67 st. 2,
čl. 180). The federal one covers the buildings of its čl. 5, which must be designed and built with its conditions (čl. 2
st. 1, čl. 44, čl. 51), in all of the Federation. Neither names the other; they are of two legal orders.

**No federal exception.** Čl. 37 has exceptions for the height of the pavement only (st. 1 tač. 2: vehicles with a high step,
railway rules), none for the width. Slika 32 shows "≥ 200" too.

**Čl. 1 st. 2 of the federal decree** ("Odredbe ove Uredbe ne mogu predstavljati ograničenje za primjenu uvjeta većeg stepena
pristupačnosti") lets stricter conditions stand. It cannot help here: 200 cm is a
minimum and a stop of 140 cm stays below it.

**The canton's condition.** "ukoliko postoje prostorne mogućnosti" is printed so (one expects 'ne postoje'). In either wording it is a
judgement on the site, so it is an open term, and the conflict holds where it is found to be met.
-/

namespace BihLaw.Findings.Bih1657CrossCheck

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
  /-- a stop or platform for passengers of public transport: bus, trolleybus, tram, train (KS tač. 2.1; FBiH čl. 5 st. 2 tač. 9,
  čl. 37, čl. 44 st. 1 tač. 9) -/
  stop : Bool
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

/-- The width of the stop, in cm. -/
abbrev Width := Nat

/-- KS Prilog tač. 2.1. `Holds w`: the site meets the condition for a narrower stop. -/
def spatial : OpenTerm Works :=
  { term := "ukoliko postoje prostorne mogućnosti"
    source := ks "Prilog tač. 2.1"
    decidedBy := "the body that issues the urbanistic consent and the building permit, the inspection, and the courts"
    why := "the decree does not say what spatial possibilities justify a narrower stop, and the words as printed may be a slip for their opposite" }

/-- KS Prilog tač. 2.1, second sentence: "Izuzetno, …, širina stajališta može biti uža, ali ne uža od 140 cm." -/
def ksNarrowStop : Norm Works Width :=
  { source := ks "Prilog tač. 2.1"
    scope := fun w => KsScope w ∧ w.stop = true ∧ spatial.Holds w
    deontic := .permission fun _ c => 140 ≤ c }

/-- FBiH čl. 37 st. 1 tač. 1: "a širinu najmanje 200 cm". -/
def fbihStop : Norm Works Width :=
  { source := fbih "čl. 37 st. 1 tač. 1"
    scope := fun w => FbihScope w ∧ w.stop = true
    exceptions := [earlierProject, heritage, nature]
    deontic := .duty fun _ c => 200 ≤ c }

/-- A new bus stop in Sarajevo. -/
def witness : Works :=
  { inKantonSarajevo := true, designedOrBuilt := true, publicOrBusiness := true, filedBeforeDecree := false
    heritageDeviation := false, natureProtection := false
    stop := true }

/-- **The conflict.** Where the site meets the canton's condition, the canton allows a stop 140 cm wide; the Federation
requires at least 200 cm. -/
theorem conflict (h : Determined [spatial] witness) : GenuineConflict ksNarrowStop fbihStop :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl⟩, rfl, h _ (List.Mem.head _)⟩,
    ⟨⟨⟨rfl, rfl⟩, rfl⟩, by simp [fbihStop, earlierProject, heritage, nature, witness]⟩,
    (140 : Nat), Nat.le_refl 140, fun h : 200 ≤ 140 => absurd h (by decide)⟩,
    unsettled_of_order_ne (by simp [ksNarrowStop, fbihStop, ks, fbih]) id id⟩

/-- Control: where the condition is not met, the canton allows nothing narrower and nothing collides. -/
theorem no_collision_without_condition {w : Works} (h : ¬ spatial.Holds w) : ¬ Collide ksNarrowStop fbihStop w :=
  fun hc => h hc.1.1.2.2

end BihLaw.Findings.Bih1657CrossCheck
