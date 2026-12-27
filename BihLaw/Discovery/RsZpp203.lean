import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.RsZpp203

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/rs-zpp-203.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

RS Zakon o parničnom postupku čl. 203, 422, 426, 433, 433e, 433lj: the time limit for an appeal against a judgment of first instance.

* act: Закон о парничном поступку, Službeni glasnik Republike Srpske 58/03, 85/03, 74/05, 63/07, 49/09, 61/13, 109/21, 27/24, 29/26; jurisdiction `rs`, rank `law`;
  version: 58/03 with the amendments to 29/26 applied by script (not an official consolidation).
* situation: An appeal against a first-instance decision on the claim, by the kinds of dispute that have their own time limit.
* measures: .
* feature `bill` (yes/no): mjenični ili čekovni spor (čl. 203 st. 1: "У мјеничним и чековним споровима овај рок је 15 дана.").
* feature `labour` (yes/no): parnica iz radnih odnosa (čl. 422: "Рок за подношење жалбе на пресуду, односно рјешење из радних односа износи 15 дана.").
* feature `possession` (yes/no): parnica zbog smetanja posjeda (čl. 426 st. 4: "Против рјешења донијетих у парницама због сметања посједа ревизија није дозвољена.").
* feature `small` (yes/no): spor male vrijednosti (čl. 433 st. 1: "Пресуда или рјешење којим се завршава спор мале вриједности").
* feature `commercial` (yes/no): privredni spor (čl. 433a: "У поступку у привредним споровима примјењују се одредбе овог закона").
* feature `family` (yes/no): porodični ili bračni spor (čl. 433z: "У поступку у породичним и брачним споровима примјењују се одредбе овог закона").
* the search runs once per feature assignment (64, `assignments`), each a threshold grid.
* no gap search: every first-instance judgment falls under čl. 203 st. 1 unless a shorter limit is set, so no kind of dispute can be without one; read by hand.
* exception read: čl. 203 st. 1 sentence 1 does not apply where bill = true (čl. 203 st. 1: "У мјеничним и чековним споровима овај рок је 15 дана."): čl. 203 st. 1 gives way to another time limit of this law
* exception read: čl. 203 st. 1 sentence 1 does not apply where labour = true (čl. 422: "Рок за подношење жалбе на пресуду, односно рјешење из радних односа износи 15 дана."): čl. 203 st. 1 gives way to another time limit of this law
* exception read: čl. 203 st. 1 sentence 1 does not apply where possession = true (čl. 426 st. 2: "Рок за подношење жалбе износи 15 дана."): čl. 203 st. 1 gives way to another time limit of this law
* exception read: čl. 203 st. 1 sentence 1 does not apply where small = true (čl. 433 st. 3: "Против првостепене пресуде, односно рјешења из става 1. овог члана странке могу изјавити жалбу у року од 15 дана."): čl. 203 st. 1 gives way to another time limit of this law
* exception read: čl. 203 st. 1 sentence 1 does not apply where commercial = true (čl. 433e: "Против првостепене пресуде странке могу изјавити жалбу у року од 15 дана"): čl. 203 st. 1 gives way to another time limit of this law
* exception read: čl. 203 st. 1 sentence 1 does not apply where family = true (čl. 433lj: "Против првостепене пресуде странке могу изјавити жалбу у року од 15 дана"): čl. 203 st. 1 gives way to another time limit of this law
* reading: Čl. 426 st. 2 stands in chapter XXVIII, on suits for disturbance of possession, čl. 433e in chapter XXIX.a), on commercial disputes, čl. 433lj in chapter XXIXb, on family and matrimonial disputes; each limit is for the disputes of its chapter.
* reading: The kinds may meet (a small commercial claim); the grid does not assume that they exclude each other.
* reading: The limits are compared as limits, whatever day starts them (čl. 185 st. 3, 203 st. 1, 324).

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.RsZpp203

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Закон о парничном поступку (Službeni glasnik Republike Srpske 58/03, 85/03, 74/05, 63/07, 49/09, 61/13, 109/21, 27/24, 29/26). -/
def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Закон о парничном поступку",
    gazette := "Službeni glasnik Republike Srpske 58/03, 85/03, 74/05, 63/07, 49/09, 61/13, 109/21, 27/24, 29/26", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- mjenični ili čekovni spor (čl. 203 st. 1: "У мјеничним и чековним споровима овај рок је 15 дана.") -/
  bill : Bool
  /-- parnica iz radnih odnosa (čl. 422: "Рок за подношење жалбе на пресуду, односно рјешење из радних односа износи 15 дана.") -/
  labour : Bool
  /-- parnica zbog smetanja posjeda (čl. 426 st. 4: "Против рјешења донијетих у парницама због сметања посједа ревизија није дозвољена.") -/
  possession : Bool
  /-- spor male vrijednosti (čl. 433 st. 1: "Пресуда или рјешење којим се завршава спор мале вриједности") -/
  small : Bool
  /-- privredni spor (čl. 433a: "У поступку у привредним споровима примјењују се одредбе овог закона") -/
  commercial : Bool
  /-- porodični ili bračni spor (čl. 433z: "У поступку у породичним и брачним споровима примјењују се одредбе овог закона") -/
  family : Bool
  deriving DecidableEq, Repr

/-- bill = false, labour = false, possession = false, small = false, commercial = false, family = false -/
def a0 : Features := ⟨false, false, false, false, false, false⟩
/-- bill = false, labour = false, possession = false, small = false, commercial = false, family = true -/
def a1 : Features := ⟨false, false, false, false, false, true⟩
/-- bill = false, labour = false, possession = false, small = false, commercial = true, family = false -/
def a2 : Features := ⟨false, false, false, false, true, false⟩
/-- bill = false, labour = false, possession = false, small = false, commercial = true, family = true -/
def a3 : Features := ⟨false, false, false, false, true, true⟩
/-- bill = false, labour = false, possession = false, small = true, commercial = false, family = false -/
def a4 : Features := ⟨false, false, false, true, false, false⟩
/-- bill = false, labour = false, possession = false, small = true, commercial = false, family = true -/
def a5 : Features := ⟨false, false, false, true, false, true⟩
/-- bill = false, labour = false, possession = false, small = true, commercial = true, family = false -/
def a6 : Features := ⟨false, false, false, true, true, false⟩
/-- bill = false, labour = false, possession = false, small = true, commercial = true, family = true -/
def a7 : Features := ⟨false, false, false, true, true, true⟩
/-- bill = false, labour = false, possession = true, small = false, commercial = false, family = false -/
def a8 : Features := ⟨false, false, true, false, false, false⟩
/-- bill = false, labour = false, possession = true, small = false, commercial = false, family = true -/
def a9 : Features := ⟨false, false, true, false, false, true⟩
/-- bill = false, labour = false, possession = true, small = false, commercial = true, family = false -/
def a10 : Features := ⟨false, false, true, false, true, false⟩
/-- bill = false, labour = false, possession = true, small = false, commercial = true, family = true -/
def a11 : Features := ⟨false, false, true, false, true, true⟩
/-- bill = false, labour = false, possession = true, small = true, commercial = false, family = false -/
def a12 : Features := ⟨false, false, true, true, false, false⟩
/-- bill = false, labour = false, possession = true, small = true, commercial = false, family = true -/
def a13 : Features := ⟨false, false, true, true, false, true⟩
/-- bill = false, labour = false, possession = true, small = true, commercial = true, family = false -/
def a14 : Features := ⟨false, false, true, true, true, false⟩
/-- bill = false, labour = false, possession = true, small = true, commercial = true, family = true -/
def a15 : Features := ⟨false, false, true, true, true, true⟩
/-- bill = false, labour = true, possession = false, small = false, commercial = false, family = false -/
def a16 : Features := ⟨false, true, false, false, false, false⟩
/-- bill = false, labour = true, possession = false, small = false, commercial = false, family = true -/
def a17 : Features := ⟨false, true, false, false, false, true⟩
/-- bill = false, labour = true, possession = false, small = false, commercial = true, family = false -/
def a18 : Features := ⟨false, true, false, false, true, false⟩
/-- bill = false, labour = true, possession = false, small = false, commercial = true, family = true -/
def a19 : Features := ⟨false, true, false, false, true, true⟩
/-- bill = false, labour = true, possession = false, small = true, commercial = false, family = false -/
def a20 : Features := ⟨false, true, false, true, false, false⟩
/-- bill = false, labour = true, possession = false, small = true, commercial = false, family = true -/
def a21 : Features := ⟨false, true, false, true, false, true⟩
/-- bill = false, labour = true, possession = false, small = true, commercial = true, family = false -/
def a22 : Features := ⟨false, true, false, true, true, false⟩
/-- bill = false, labour = true, possession = false, small = true, commercial = true, family = true -/
def a23 : Features := ⟨false, true, false, true, true, true⟩
/-- bill = false, labour = true, possession = true, small = false, commercial = false, family = false -/
def a24 : Features := ⟨false, true, true, false, false, false⟩
/-- bill = false, labour = true, possession = true, small = false, commercial = false, family = true -/
def a25 : Features := ⟨false, true, true, false, false, true⟩
/-- bill = false, labour = true, possession = true, small = false, commercial = true, family = false -/
def a26 : Features := ⟨false, true, true, false, true, false⟩
/-- bill = false, labour = true, possession = true, small = false, commercial = true, family = true -/
def a27 : Features := ⟨false, true, true, false, true, true⟩
/-- bill = false, labour = true, possession = true, small = true, commercial = false, family = false -/
def a28 : Features := ⟨false, true, true, true, false, false⟩
/-- bill = false, labour = true, possession = true, small = true, commercial = false, family = true -/
def a29 : Features := ⟨false, true, true, true, false, true⟩
/-- bill = false, labour = true, possession = true, small = true, commercial = true, family = false -/
def a30 : Features := ⟨false, true, true, true, true, false⟩
/-- bill = false, labour = true, possession = true, small = true, commercial = true, family = true -/
def a31 : Features := ⟨false, true, true, true, true, true⟩
/-- bill = true, labour = false, possession = false, small = false, commercial = false, family = false -/
def a32 : Features := ⟨true, false, false, false, false, false⟩
/-- bill = true, labour = false, possession = false, small = false, commercial = false, family = true -/
def a33 : Features := ⟨true, false, false, false, false, true⟩
/-- bill = true, labour = false, possession = false, small = false, commercial = true, family = false -/
def a34 : Features := ⟨true, false, false, false, true, false⟩
/-- bill = true, labour = false, possession = false, small = false, commercial = true, family = true -/
def a35 : Features := ⟨true, false, false, false, true, true⟩
/-- bill = true, labour = false, possession = false, small = true, commercial = false, family = false -/
def a36 : Features := ⟨true, false, false, true, false, false⟩
/-- bill = true, labour = false, possession = false, small = true, commercial = false, family = true -/
def a37 : Features := ⟨true, false, false, true, false, true⟩
/-- bill = true, labour = false, possession = false, small = true, commercial = true, family = false -/
def a38 : Features := ⟨true, false, false, true, true, false⟩
/-- bill = true, labour = false, possession = false, small = true, commercial = true, family = true -/
def a39 : Features := ⟨true, false, false, true, true, true⟩
/-- bill = true, labour = false, possession = true, small = false, commercial = false, family = false -/
def a40 : Features := ⟨true, false, true, false, false, false⟩
/-- bill = true, labour = false, possession = true, small = false, commercial = false, family = true -/
def a41 : Features := ⟨true, false, true, false, false, true⟩
/-- bill = true, labour = false, possession = true, small = false, commercial = true, family = false -/
def a42 : Features := ⟨true, false, true, false, true, false⟩
/-- bill = true, labour = false, possession = true, small = false, commercial = true, family = true -/
def a43 : Features := ⟨true, false, true, false, true, true⟩
/-- bill = true, labour = false, possession = true, small = true, commercial = false, family = false -/
def a44 : Features := ⟨true, false, true, true, false, false⟩
/-- bill = true, labour = false, possession = true, small = true, commercial = false, family = true -/
def a45 : Features := ⟨true, false, true, true, false, true⟩
/-- bill = true, labour = false, possession = true, small = true, commercial = true, family = false -/
def a46 : Features := ⟨true, false, true, true, true, false⟩
/-- bill = true, labour = false, possession = true, small = true, commercial = true, family = true -/
def a47 : Features := ⟨true, false, true, true, true, true⟩
/-- bill = true, labour = true, possession = false, small = false, commercial = false, family = false -/
def a48 : Features := ⟨true, true, false, false, false, false⟩
/-- bill = true, labour = true, possession = false, small = false, commercial = false, family = true -/
def a49 : Features := ⟨true, true, false, false, false, true⟩
/-- bill = true, labour = true, possession = false, small = false, commercial = true, family = false -/
def a50 : Features := ⟨true, true, false, false, true, false⟩
/-- bill = true, labour = true, possession = false, small = false, commercial = true, family = true -/
def a51 : Features := ⟨true, true, false, false, true, true⟩
/-- bill = true, labour = true, possession = false, small = true, commercial = false, family = false -/
def a52 : Features := ⟨true, true, false, true, false, false⟩
/-- bill = true, labour = true, possession = false, small = true, commercial = false, family = true -/
def a53 : Features := ⟨true, true, false, true, false, true⟩
/-- bill = true, labour = true, possession = false, small = true, commercial = true, family = false -/
def a54 : Features := ⟨true, true, false, true, true, false⟩
/-- bill = true, labour = true, possession = false, small = true, commercial = true, family = true -/
def a55 : Features := ⟨true, true, false, true, true, true⟩
/-- bill = true, labour = true, possession = true, small = false, commercial = false, family = false -/
def a56 : Features := ⟨true, true, true, false, false, false⟩
/-- bill = true, labour = true, possession = true, small = false, commercial = false, family = true -/
def a57 : Features := ⟨true, true, true, false, false, true⟩
/-- bill = true, labour = true, possession = true, small = false, commercial = true, family = false -/
def a58 : Features := ⟨true, true, true, false, true, false⟩
/-- bill = true, labour = true, possession = true, small = false, commercial = true, family = true -/
def a59 : Features := ⟨true, true, true, false, true, true⟩
/-- bill = true, labour = true, possession = true, small = true, commercial = false, family = false -/
def a60 : Features := ⟨true, true, true, true, false, false⟩
/-- bill = true, labour = true, possession = true, small = true, commercial = false, family = true -/
def a61 : Features := ⟨true, true, true, true, false, true⟩
/-- bill = true, labour = true, possession = true, small = true, commercial = true, family = false -/
def a62 : Features := ⟨true, true, true, true, true, false⟩
/-- bill = true, labour = true, possession = true, small = true, commercial = true, family = true -/
def a63 : Features := ⟨true, true, true, true, true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15, a16, a17, a18, a19, a20, a21, a22, a23, a24, a25, a26, a27, a28, a29, a30, a31, a32, a33, a34, a35, a36, a37, a38, a39, a40, a41, a42, a43, a44, a45, a46, a47, a48, a49, a50, a51, a52, a53, a54, a55, a56, a57, a58, a59, a60, a61, a62, a63], fun f => by cases f with | mk x0 x1 x2 x3 x4 x5 => cases x0 <;> cases x1 <;> cases x2 <;> cases x3 <;> cases x4 <;> cases x5 <;> decide⟩

/-- the time limit for the appeal. -/
inductive Outcome where
  /-- 30 дана -/
  | thirtyDays
  /-- 15 дана -/
  | fifteenDays
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 203 st. 1 sentence 1, its own conditions: "Против пресуде донијете у првом степену странке могу изјавити жалбу у року од 30 дана од дана доношења пресуде, односно, ако се пресуда доставља у складу са одредбама овог закона о достављању, 30 дана након достављања преписа пресуде, ако у овом закону није одређен други рок" -/
def c203_1_s1 : FRule Features Outcome :=
  ⟨"čl. 203 st. 1 sentence 1", [⟨fun _ => true, .always⟩], Outcome.thirtyDays⟩
/-- čl. 203 st. 1 sentence 1 as the grid takes it, minus its exceptions (čl. 203 st. 1: "У мјеничним и чековним споровима овај рок је 15 дана."; čl. 422: "Рок за подношење жалбе на пресуду, односно рјешење из радних односа износи 15 дана."; čl. 426 st. 2: "Рок за подношење жалбе износи 15 дана."; čl. 433 st. 3: "Против првостепене пресуде, односно рјешења из става 1. овог члана странке могу изјавити жалбу у року од 15 дана."; čl. 433e: "Против првостепене пресуде странке могу изјавити жалбу у року од 15 дана"; čl. 433lj: "Против првостепене пресуде странке могу изјавити жалбу у року од 15 дана"). -/
def g203_1_s1 : FRule Features Outcome := c203_1_s1.minus [(fun f => decide (f.bill = true)), (fun f => decide (f.labour = true)), (fun f => decide (f.possession = true)), (fun f => decide (f.small = true)), (fun f => decide (f.commercial = true)), (fun f => decide (f.family = true))]
/-- čl. 203 st. 1 sentence 2, its own conditions: "У мјеничним и чековним споровима овај рок је 15 дана." -/
def c203_1_s2 : FRule Features Outcome :=
  ⟨"čl. 203 st. 1 sentence 2", [⟨fun f => decide (f.bill = true), .always⟩], Outcome.fifteenDays⟩
def g203_1_s2 : FRule Features Outcome := c203_1_s2
/-- čl. 422, its own conditions: "Рок за подношење жалбе на пресуду, односно рјешење из радних односа износи 15 дана." -/
def c422 : FRule Features Outcome :=
  ⟨"čl. 422", [⟨fun f => decide (f.labour = true), .always⟩], Outcome.fifteenDays⟩
def g422 : FRule Features Outcome := c422
/-- čl. 426 st. 2, its own conditions: "Рок за подношење жалбе износи 15 дана." -/
def c426_2 : FRule Features Outcome :=
  ⟨"čl. 426 st. 2", [⟨fun f => decide (f.possession = true), .always⟩], Outcome.fifteenDays⟩
def g426_2 : FRule Features Outcome := c426_2
/-- čl. 433 st. 3, its own conditions: "Против првостепене пресуде, односно рјешења из става 1. овог члана странке могу изјавити жалбу у року од 15 дана." -/
def c433_3 : FRule Features Outcome :=
  ⟨"čl. 433 st. 3", [⟨fun f => decide (f.small = true), .always⟩], Outcome.fifteenDays⟩
def g433_3 : FRule Features Outcome := c433_3
/-- čl. 433e, its own conditions: "Против првостепене пресуде странке могу изјавити жалбу у року од 15 дана" -/
def c433e : FRule Features Outcome :=
  ⟨"čl. 433e", [⟨fun f => decide (f.commercial = true), .always⟩], Outcome.fifteenDays⟩
def g433e : FRule Features Outcome := c433e
/-- čl. 433lj, its own conditions: "Против првостепене пресуде странке могу изјавити жалбу у року од 15 дана" -/
def c433lj : FRule Features Outcome :=
  ⟨"čl. 433lj", [⟨fun f => decide (f.family = true), .always⟩], Outcome.fifteenDays⟩
def g433lj : FRule Features Outcome := c433lj

def rules : List (FRule Features Outcome) :=
  [g203_1_s1, g203_1_s2, g422, g426_2, g433_3, g433e, g433lj]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

namespace Noexc

/-! Reading: the provisions as written without the exceptions read from other provisions (`unless`): what each exception reading removes. -/

def measures : List Measure := []

/-- čl. 203 st. 1 sentence 1, its own conditions: "Против пресуде донијете у првом степену странке могу изјавити жалбу у року од 30 дана од дана доношења пресуде, односно, ако се пресуда доставља у складу са одредбама овог закона о достављању, 30 дана након достављања преписа пресуде, ако у овом закону није одређен други рок" -/
def c203_1_s1 : FRule Features Outcome :=
  ⟨"čl. 203 st. 1 sentence 1", [⟨fun _ => true, .always⟩], Outcome.thirtyDays⟩
def g203_1_s1 : FRule Features Outcome := c203_1_s1
/-- čl. 203 st. 1 sentence 2, its own conditions: "У мјеничним и чековним споровима овај рок је 15 дана." -/
def c203_1_s2 : FRule Features Outcome :=
  ⟨"čl. 203 st. 1 sentence 2", [⟨fun f => decide (f.bill = true), .always⟩], Outcome.fifteenDays⟩
def g203_1_s2 : FRule Features Outcome := c203_1_s2
/-- čl. 422, its own conditions: "Рок за подношење жалбе на пресуду, односно рјешење из радних односа износи 15 дана." -/
def c422 : FRule Features Outcome :=
  ⟨"čl. 422", [⟨fun f => decide (f.labour = true), .always⟩], Outcome.fifteenDays⟩
def g422 : FRule Features Outcome := c422
/-- čl. 426 st. 2, its own conditions: "Рок за подношење жалбе износи 15 дана." -/
def c426_2 : FRule Features Outcome :=
  ⟨"čl. 426 st. 2", [⟨fun f => decide (f.possession = true), .always⟩], Outcome.fifteenDays⟩
def g426_2 : FRule Features Outcome := c426_2
/-- čl. 433 st. 3, its own conditions: "Против првостепене пресуде, односно рјешења из става 1. овог члана странке могу изјавити жалбу у року од 15 дана." -/
def c433_3 : FRule Features Outcome :=
  ⟨"čl. 433 st. 3", [⟨fun f => decide (f.small = true), .always⟩], Outcome.fifteenDays⟩
def g433_3 : FRule Features Outcome := c433_3
/-- čl. 433e, its own conditions: "Против првостепене пресуде странке могу изјавити жалбу у року од 15 дана" -/
def c433e : FRule Features Outcome :=
  ⟨"čl. 433e", [⟨fun f => decide (f.commercial = true), .always⟩], Outcome.fifteenDays⟩
def g433e : FRule Features Outcome := c433e
/-- čl. 433lj, its own conditions: "Против првостепене пресуде странке могу изјавити жалбу у року од 15 дана" -/
def c433lj : FRule Features Outcome :=
  ⟨"čl. 433lj", [⟨fun f => decide (f.family = true), .always⟩], Outcome.fifteenDays⟩
def g433lj : FRule Features Outcome := c433lj

def rules : List (FRule Features Outcome) :=
  [g203_1_s1, g203_1_s2, g422, g426_2, g433_3, g433e, g433lj]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Noexc

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text, a2: no two rules give different outcomes for any value. -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) = .none := by decide

/-- Text, a3: no two rules give different outcomes for any value. -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) = .none := by decide

/-- Text, a4: no two rules give different outcomes for any value. -/
theorem text_overlaps_4 : checkOverlaps (Text.schedule.at a4) = .none := by decide

/-- Text, a5: no two rules give different outcomes for any value. -/
theorem text_overlaps_5 : checkOverlaps (Text.schedule.at a5) = .none := by decide

/-- Text, a6: no two rules give different outcomes for any value. -/
theorem text_overlaps_6 : checkOverlaps (Text.schedule.at a6) = .none := by decide

/-- Text, a7: no two rules give different outcomes for any value. -/
theorem text_overlaps_7 : checkOverlaps (Text.schedule.at a7) = .none := by decide

/-- Text, a8: no two rules give different outcomes for any value. -/
theorem text_overlaps_8 : checkOverlaps (Text.schedule.at a8) = .none := by decide

/-- Text, a9: no two rules give different outcomes for any value. -/
theorem text_overlaps_9 : checkOverlaps (Text.schedule.at a9) = .none := by decide

/-- Text, a10: no two rules give different outcomes for any value. -/
theorem text_overlaps_10 : checkOverlaps (Text.schedule.at a10) = .none := by decide

/-- Text, a11: no two rules give different outcomes for any value. -/
theorem text_overlaps_11 : checkOverlaps (Text.schedule.at a11) = .none := by decide

/-- Text, a12: no two rules give different outcomes for any value. -/
theorem text_overlaps_12 : checkOverlaps (Text.schedule.at a12) = .none := by decide

/-- Text, a13: no two rules give different outcomes for any value. -/
theorem text_overlaps_13 : checkOverlaps (Text.schedule.at a13) = .none := by decide

/-- Text, a14: no two rules give different outcomes for any value. -/
theorem text_overlaps_14 : checkOverlaps (Text.schedule.at a14) = .none := by decide

/-- Text, a15: no two rules give different outcomes for any value. -/
theorem text_overlaps_15 : checkOverlaps (Text.schedule.at a15) = .none := by decide

/-- Text, a16: no two rules give different outcomes for any value. -/
theorem text_overlaps_16 : checkOverlaps (Text.schedule.at a16) = .none := by decide

/-- Text, a17: no two rules give different outcomes for any value. -/
theorem text_overlaps_17 : checkOverlaps (Text.schedule.at a17) = .none := by decide

/-- Text, a18: no two rules give different outcomes for any value. -/
theorem text_overlaps_18 : checkOverlaps (Text.schedule.at a18) = .none := by decide

/-- Text, a19: no two rules give different outcomes for any value. -/
theorem text_overlaps_19 : checkOverlaps (Text.schedule.at a19) = .none := by decide

/-- Text, a20: no two rules give different outcomes for any value. -/
theorem text_overlaps_20 : checkOverlaps (Text.schedule.at a20) = .none := by decide

/-- Text, a21: no two rules give different outcomes for any value. -/
theorem text_overlaps_21 : checkOverlaps (Text.schedule.at a21) = .none := by decide

/-- Text, a22: no two rules give different outcomes for any value. -/
theorem text_overlaps_22 : checkOverlaps (Text.schedule.at a22) = .none := by decide

/-- Text, a23: no two rules give different outcomes for any value. -/
theorem text_overlaps_23 : checkOverlaps (Text.schedule.at a23) = .none := by decide

/-- Text, a24: no two rules give different outcomes for any value. -/
theorem text_overlaps_24 : checkOverlaps (Text.schedule.at a24) = .none := by decide

/-- Text, a25: no two rules give different outcomes for any value. -/
theorem text_overlaps_25 : checkOverlaps (Text.schedule.at a25) = .none := by decide

/-- Text, a26: no two rules give different outcomes for any value. -/
theorem text_overlaps_26 : checkOverlaps (Text.schedule.at a26) = .none := by decide

/-- Text, a27: no two rules give different outcomes for any value. -/
theorem text_overlaps_27 : checkOverlaps (Text.schedule.at a27) = .none := by decide

/-- Text, a28: no two rules give different outcomes for any value. -/
theorem text_overlaps_28 : checkOverlaps (Text.schedule.at a28) = .none := by decide

/-- Text, a29: no two rules give different outcomes for any value. -/
theorem text_overlaps_29 : checkOverlaps (Text.schedule.at a29) = .none := by decide

/-- Text, a30: no two rules give different outcomes for any value. -/
theorem text_overlaps_30 : checkOverlaps (Text.schedule.at a30) = .none := by decide

/-- Text, a31: no two rules give different outcomes for any value. -/
theorem text_overlaps_31 : checkOverlaps (Text.schedule.at a31) = .none := by decide

/-- Text, a32: no two rules give different outcomes for any value. -/
theorem text_overlaps_32 : checkOverlaps (Text.schedule.at a32) = .none := by decide

/-- Text, a33: no two rules give different outcomes for any value. -/
theorem text_overlaps_33 : checkOverlaps (Text.schedule.at a33) = .none := by decide

/-- Text, a34: no two rules give different outcomes for any value. -/
theorem text_overlaps_34 : checkOverlaps (Text.schedule.at a34) = .none := by decide

/-- Text, a35: no two rules give different outcomes for any value. -/
theorem text_overlaps_35 : checkOverlaps (Text.schedule.at a35) = .none := by decide

/-- Text, a36: no two rules give different outcomes for any value. -/
theorem text_overlaps_36 : checkOverlaps (Text.schedule.at a36) = .none := by decide

/-- Text, a37: no two rules give different outcomes for any value. -/
theorem text_overlaps_37 : checkOverlaps (Text.schedule.at a37) = .none := by decide

/-- Text, a38: no two rules give different outcomes for any value. -/
theorem text_overlaps_38 : checkOverlaps (Text.schedule.at a38) = .none := by decide

/-- Text, a39: no two rules give different outcomes for any value. -/
theorem text_overlaps_39 : checkOverlaps (Text.schedule.at a39) = .none := by decide

/-- Text, a40: no two rules give different outcomes for any value. -/
theorem text_overlaps_40 : checkOverlaps (Text.schedule.at a40) = .none := by decide

/-- Text, a41: no two rules give different outcomes for any value. -/
theorem text_overlaps_41 : checkOverlaps (Text.schedule.at a41) = .none := by decide

/-- Text, a42: no two rules give different outcomes for any value. -/
theorem text_overlaps_42 : checkOverlaps (Text.schedule.at a42) = .none := by decide

/-- Text, a43: no two rules give different outcomes for any value. -/
theorem text_overlaps_43 : checkOverlaps (Text.schedule.at a43) = .none := by decide

/-- Text, a44: no two rules give different outcomes for any value. -/
theorem text_overlaps_44 : checkOverlaps (Text.schedule.at a44) = .none := by decide

/-- Text, a45: no two rules give different outcomes for any value. -/
theorem text_overlaps_45 : checkOverlaps (Text.schedule.at a45) = .none := by decide

/-- Text, a46: no two rules give different outcomes for any value. -/
theorem text_overlaps_46 : checkOverlaps (Text.schedule.at a46) = .none := by decide

/-- Text, a47: no two rules give different outcomes for any value. -/
theorem text_overlaps_47 : checkOverlaps (Text.schedule.at a47) = .none := by decide

/-- Text, a48: no two rules give different outcomes for any value. -/
theorem text_overlaps_48 : checkOverlaps (Text.schedule.at a48) = .none := by decide

/-- Text, a49: no two rules give different outcomes for any value. -/
theorem text_overlaps_49 : checkOverlaps (Text.schedule.at a49) = .none := by decide

/-- Text, a50: no two rules give different outcomes for any value. -/
theorem text_overlaps_50 : checkOverlaps (Text.schedule.at a50) = .none := by decide

/-- Text, a51: no two rules give different outcomes for any value. -/
theorem text_overlaps_51 : checkOverlaps (Text.schedule.at a51) = .none := by decide

/-- Text, a52: no two rules give different outcomes for any value. -/
theorem text_overlaps_52 : checkOverlaps (Text.schedule.at a52) = .none := by decide

/-- Text, a53: no two rules give different outcomes for any value. -/
theorem text_overlaps_53 : checkOverlaps (Text.schedule.at a53) = .none := by decide

/-- Text, a54: no two rules give different outcomes for any value. -/
theorem text_overlaps_54 : checkOverlaps (Text.schedule.at a54) = .none := by decide

/-- Text, a55: no two rules give different outcomes for any value. -/
theorem text_overlaps_55 : checkOverlaps (Text.schedule.at a55) = .none := by decide

/-- Text, a56: no two rules give different outcomes for any value. -/
theorem text_overlaps_56 : checkOverlaps (Text.schedule.at a56) = .none := by decide

/-- Text, a57: no two rules give different outcomes for any value. -/
theorem text_overlaps_57 : checkOverlaps (Text.schedule.at a57) = .none := by decide

/-- Text, a58: no two rules give different outcomes for any value. -/
theorem text_overlaps_58 : checkOverlaps (Text.schedule.at a58) = .none := by decide

/-- Text, a59: no two rules give different outcomes for any value. -/
theorem text_overlaps_59 : checkOverlaps (Text.schedule.at a59) = .none := by decide

/-- Text, a60: no two rules give different outcomes for any value. -/
theorem text_overlaps_60 : checkOverlaps (Text.schedule.at a60) = .none := by decide

/-- Text, a61: no two rules give different outcomes for any value. -/
theorem text_overlaps_61 : checkOverlaps (Text.schedule.at a61) = .none := by decide

/-- Text, a62: no two rules give different outcomes for any value. -/
theorem text_overlaps_62 : checkOverlaps (Text.schedule.at a62) = .none := by decide

/-- Text, a63: no two rules give different outcomes for any value. -/
theorem text_overlaps_63 : checkOverlaps (Text.schedule.at a63) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c203_1_s1 : Text.g203_1_s1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g203_1_s1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c203_1_s2 : Text.g203_1_s2.Holds a32 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g203_1_s2.cond a32) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c422 : Text.g422.Holds a16 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g422.cond a16) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c426_2 : Text.g426_2.Holds a8 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g426_2.cond a8) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c433_3 : Text.g433_3.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g433_3.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c433e : Text.g433e.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g433e.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c433lj : Text.g433lj.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g433lj.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-- Noexc, a0: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_0 : checkOverlaps (Noexc.schedule.at a0) = .none := by decide

/-- Noexc, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_1 : checkOverlaps (Noexc.schedule.at a1) =
    .found [([], "čl. 203 st. 1 sentence 1", "čl. 433lj"),
      ([], "čl. 433lj", "čl. 203 st. 1 sentence 1")] := by decide

/-- Noexc, a2: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_2 : checkOverlaps (Noexc.schedule.at a2) =
    .found [([], "čl. 203 st. 1 sentence 1", "čl. 433e"),
      ([], "čl. 433e", "čl. 203 st. 1 sentence 1")] := by decide

/-- Noexc, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_3 : checkOverlaps (Noexc.schedule.at a3) =
    .found [([], "čl. 203 st. 1 sentence 1", "čl. 433e"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433lj"),
      ([], "čl. 433e", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433lj", "čl. 203 st. 1 sentence 1")] := by decide

/-- Noexc, a4: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_4 : checkOverlaps (Noexc.schedule.at a4) =
    .found [([], "čl. 203 st. 1 sentence 1", "čl. 433 st. 3"),
      ([], "čl. 433 st. 3", "čl. 203 st. 1 sentence 1")] := by decide

/-- Noexc, a5: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_5 : checkOverlaps (Noexc.schedule.at a5) =
    .found [([], "čl. 203 st. 1 sentence 1", "čl. 433 st. 3"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433lj"),
      ([], "čl. 433 st. 3", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433lj", "čl. 203 st. 1 sentence 1")] := by decide

/-- Noexc, a6: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_6 : checkOverlaps (Noexc.schedule.at a6) =
    .found [([], "čl. 203 st. 1 sentence 1", "čl. 433 st. 3"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433e"),
      ([], "čl. 433 st. 3", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433e", "čl. 203 st. 1 sentence 1")] := by decide

/-- Noexc, a7: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_7 : checkOverlaps (Noexc.schedule.at a7) =
    .found [([], "čl. 203 st. 1 sentence 1", "čl. 433 st. 3"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433e"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433lj"),
      ([], "čl. 433 st. 3", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433e", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433lj", "čl. 203 st. 1 sentence 1")] := by decide

/-- Noexc, a8: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_8 : checkOverlaps (Noexc.schedule.at a8) =
    .found [([], "čl. 203 st. 1 sentence 1", "čl. 426 st. 2"),
      ([], "čl. 426 st. 2", "čl. 203 st. 1 sentence 1")] := by decide

/-- Noexc, a9: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_9 : checkOverlaps (Noexc.schedule.at a9) =
    .found [([], "čl. 203 st. 1 sentence 1", "čl. 426 st. 2"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433lj"),
      ([], "čl. 426 st. 2", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433lj", "čl. 203 st. 1 sentence 1")] := by decide

/-- Noexc, a10: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_10 : checkOverlaps (Noexc.schedule.at a10) =
    .found [([], "čl. 203 st. 1 sentence 1", "čl. 426 st. 2"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433e"),
      ([], "čl. 426 st. 2", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433e", "čl. 203 st. 1 sentence 1")] := by decide

/-- Noexc, a11: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_11 : checkOverlaps (Noexc.schedule.at a11) =
    .found [([], "čl. 203 st. 1 sentence 1", "čl. 426 st. 2"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433e"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433lj"),
      ([], "čl. 426 st. 2", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433e", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433lj", "čl. 203 st. 1 sentence 1")] := by decide

/-- Noexc, a12: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_12 : checkOverlaps (Noexc.schedule.at a12) =
    .found [([], "čl. 203 st. 1 sentence 1", "čl. 426 st. 2"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433 st. 3"),
      ([], "čl. 426 st. 2", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433 st. 3", "čl. 203 st. 1 sentence 1")] := by decide

/-- Noexc, a13: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_13 : checkOverlaps (Noexc.schedule.at a13) =
    .found [([], "čl. 203 st. 1 sentence 1", "čl. 426 st. 2"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433 st. 3"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433lj"),
      ([], "čl. 426 st. 2", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433 st. 3", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433lj", "čl. 203 st. 1 sentence 1")] := by decide

/-- Noexc, a14: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_14 : checkOverlaps (Noexc.schedule.at a14) =
    .found [([], "čl. 203 st. 1 sentence 1", "čl. 426 st. 2"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433 st. 3"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433e"),
      ([], "čl. 426 st. 2", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433 st. 3", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433e", "čl. 203 st. 1 sentence 1")] := by decide

/-- Noexc, a15: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_15 : checkOverlaps (Noexc.schedule.at a15) =
    .found [([], "čl. 203 st. 1 sentence 1", "čl. 426 st. 2"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433 st. 3"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433e"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433lj"),
      ([], "čl. 426 st. 2", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433 st. 3", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433e", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433lj", "čl. 203 st. 1 sentence 1")] := by decide

/-- Noexc, a16: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_16 : checkOverlaps (Noexc.schedule.at a16) =
    .found [([], "čl. 203 st. 1 sentence 1", "čl. 422"),
      ([], "čl. 422", "čl. 203 st. 1 sentence 1")] := by decide

/-- Noexc, a17: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_17 : checkOverlaps (Noexc.schedule.at a17) =
    .found [([], "čl. 203 st. 1 sentence 1", "čl. 422"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433lj"),
      ([], "čl. 422", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433lj", "čl. 203 st. 1 sentence 1")] := by decide

/-- Noexc, a18: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_18 : checkOverlaps (Noexc.schedule.at a18) =
    .found [([], "čl. 203 st. 1 sentence 1", "čl. 422"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433e"),
      ([], "čl. 422", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433e", "čl. 203 st. 1 sentence 1")] := by decide

/-- Noexc, a19: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_19 : checkOverlaps (Noexc.schedule.at a19) =
    .found [([], "čl. 203 st. 1 sentence 1", "čl. 422"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433e"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433lj"),
      ([], "čl. 422", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433e", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433lj", "čl. 203 st. 1 sentence 1")] := by decide

/-- Noexc, a20: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_20 : checkOverlaps (Noexc.schedule.at a20) =
    .found [([], "čl. 203 st. 1 sentence 1", "čl. 422"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433 st. 3"),
      ([], "čl. 422", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433 st. 3", "čl. 203 st. 1 sentence 1")] := by decide

/-- Noexc, a21: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_21 : checkOverlaps (Noexc.schedule.at a21) =
    .found [([], "čl. 203 st. 1 sentence 1", "čl. 422"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433 st. 3"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433lj"),
      ([], "čl. 422", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433 st. 3", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433lj", "čl. 203 st. 1 sentence 1")] := by decide

/-- Noexc, a22: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_22 : checkOverlaps (Noexc.schedule.at a22) =
    .found [([], "čl. 203 st. 1 sentence 1", "čl. 422"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433 st. 3"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433e"),
      ([], "čl. 422", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433 st. 3", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433e", "čl. 203 st. 1 sentence 1")] := by decide

/-- Noexc, a23: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_23 : checkOverlaps (Noexc.schedule.at a23) =
    .found [([], "čl. 203 st. 1 sentence 1", "čl. 422"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433 st. 3"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433e"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433lj"),
      ([], "čl. 422", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433 st. 3", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433e", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433lj", "čl. 203 st. 1 sentence 1")] := by decide

/-- Noexc, a24: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_24 : checkOverlaps (Noexc.schedule.at a24) =
    .found [([], "čl. 203 st. 1 sentence 1", "čl. 422"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 426 st. 2"),
      ([], "čl. 422", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 426 st. 2", "čl. 203 st. 1 sentence 1")] := by decide

/-- Noexc, a25: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_25 : checkOverlaps (Noexc.schedule.at a25) =
    .found [([], "čl. 203 st. 1 sentence 1", "čl. 422"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 426 st. 2"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433lj"),
      ([], "čl. 422", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 426 st. 2", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433lj", "čl. 203 st. 1 sentence 1")] := by decide

/-- Noexc, a26: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_26 : checkOverlaps (Noexc.schedule.at a26) =
    .found [([], "čl. 203 st. 1 sentence 1", "čl. 422"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 426 st. 2"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433e"),
      ([], "čl. 422", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 426 st. 2", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433e", "čl. 203 st. 1 sentence 1")] := by decide

/-- Noexc, a27: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_27 : checkOverlaps (Noexc.schedule.at a27) =
    .found [([], "čl. 203 st. 1 sentence 1", "čl. 422"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 426 st. 2"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433e"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433lj"),
      ([], "čl. 422", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 426 st. 2", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433e", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433lj", "čl. 203 st. 1 sentence 1")] := by decide

/-- Noexc, a28: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_28 : checkOverlaps (Noexc.schedule.at a28) =
    .found [([], "čl. 203 st. 1 sentence 1", "čl. 422"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 426 st. 2"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433 st. 3"),
      ([], "čl. 422", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 426 st. 2", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433 st. 3", "čl. 203 st. 1 sentence 1")] := by decide

/-- Noexc, a29: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_29 : checkOverlaps (Noexc.schedule.at a29) =
    .found [([], "čl. 203 st. 1 sentence 1", "čl. 422"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 426 st. 2"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433 st. 3"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433lj"),
      ([], "čl. 422", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 426 st. 2", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433 st. 3", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433lj", "čl. 203 st. 1 sentence 1")] := by decide

/-- Noexc, a30: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_30 : checkOverlaps (Noexc.schedule.at a30) =
    .found [([], "čl. 203 st. 1 sentence 1", "čl. 422"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 426 st. 2"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433 st. 3"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433e"),
      ([], "čl. 422", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 426 st. 2", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433 st. 3", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433e", "čl. 203 st. 1 sentence 1")] := by decide

/-- Noexc, a31: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_31 : checkOverlaps (Noexc.schedule.at a31) =
    .found [([], "čl. 203 st. 1 sentence 1", "čl. 422"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 426 st. 2"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433 st. 3"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433e"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433lj"),
      ([], "čl. 422", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 426 st. 2", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433 st. 3", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433e", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433lj", "čl. 203 st. 1 sentence 1")] := by decide

/-- Noexc, a32: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_32 : checkOverlaps (Noexc.schedule.at a32) =
    .found [([], "čl. 203 st. 1 sentence 1", "čl. 203 st. 1 sentence 2"),
      ([], "čl. 203 st. 1 sentence 2", "čl. 203 st. 1 sentence 1")] := by decide

/-- Noexc, a33: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_33 : checkOverlaps (Noexc.schedule.at a33) =
    .found [([], "čl. 203 st. 1 sentence 1", "čl. 203 st. 1 sentence 2"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433lj"),
      ([], "čl. 203 st. 1 sentence 2", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433lj", "čl. 203 st. 1 sentence 1")] := by decide

/-- Noexc, a34: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_34 : checkOverlaps (Noexc.schedule.at a34) =
    .found [([], "čl. 203 st. 1 sentence 1", "čl. 203 st. 1 sentence 2"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433e"),
      ([], "čl. 203 st. 1 sentence 2", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433e", "čl. 203 st. 1 sentence 1")] := by decide

/-- Noexc, a35: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_35 : checkOverlaps (Noexc.schedule.at a35) =
    .found [([], "čl. 203 st. 1 sentence 1", "čl. 203 st. 1 sentence 2"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433e"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433lj"),
      ([], "čl. 203 st. 1 sentence 2", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433e", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433lj", "čl. 203 st. 1 sentence 1")] := by decide

/-- Noexc, a36: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_36 : checkOverlaps (Noexc.schedule.at a36) =
    .found [([], "čl. 203 st. 1 sentence 1", "čl. 203 st. 1 sentence 2"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433 st. 3"),
      ([], "čl. 203 st. 1 sentence 2", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433 st. 3", "čl. 203 st. 1 sentence 1")] := by decide

/-- Noexc, a37: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_37 : checkOverlaps (Noexc.schedule.at a37) =
    .found [([], "čl. 203 st. 1 sentence 1", "čl. 203 st. 1 sentence 2"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433 st. 3"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433lj"),
      ([], "čl. 203 st. 1 sentence 2", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433 st. 3", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433lj", "čl. 203 st. 1 sentence 1")] := by decide

/-- Noexc, a38: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_38 : checkOverlaps (Noexc.schedule.at a38) =
    .found [([], "čl. 203 st. 1 sentence 1", "čl. 203 st. 1 sentence 2"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433 st. 3"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433e"),
      ([], "čl. 203 st. 1 sentence 2", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433 st. 3", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433e", "čl. 203 st. 1 sentence 1")] := by decide

/-- Noexc, a39: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_39 : checkOverlaps (Noexc.schedule.at a39) =
    .found [([], "čl. 203 st. 1 sentence 1", "čl. 203 st. 1 sentence 2"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433 st. 3"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433e"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433lj"),
      ([], "čl. 203 st. 1 sentence 2", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433 st. 3", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433e", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433lj", "čl. 203 st. 1 sentence 1")] := by decide

/-- Noexc, a40: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_40 : checkOverlaps (Noexc.schedule.at a40) =
    .found [([], "čl. 203 st. 1 sentence 1", "čl. 203 st. 1 sentence 2"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 426 st. 2"),
      ([], "čl. 203 st. 1 sentence 2", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 426 st. 2", "čl. 203 st. 1 sentence 1")] := by decide

/-- Noexc, a41: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_41 : checkOverlaps (Noexc.schedule.at a41) =
    .found [([], "čl. 203 st. 1 sentence 1", "čl. 203 st. 1 sentence 2"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 426 st. 2"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433lj"),
      ([], "čl. 203 st. 1 sentence 2", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 426 st. 2", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433lj", "čl. 203 st. 1 sentence 1")] := by decide

/-- Noexc, a42: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_42 : checkOverlaps (Noexc.schedule.at a42) =
    .found [([], "čl. 203 st. 1 sentence 1", "čl. 203 st. 1 sentence 2"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 426 st. 2"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433e"),
      ([], "čl. 203 st. 1 sentence 2", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 426 st. 2", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433e", "čl. 203 st. 1 sentence 1")] := by decide

/-- Noexc, a43: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_43 : checkOverlaps (Noexc.schedule.at a43) =
    .found [([], "čl. 203 st. 1 sentence 1", "čl. 203 st. 1 sentence 2"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 426 st. 2"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433e"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433lj"),
      ([], "čl. 203 st. 1 sentence 2", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 426 st. 2", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433e", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433lj", "čl. 203 st. 1 sentence 1")] := by decide

/-- Noexc, a44: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_44 : checkOverlaps (Noexc.schedule.at a44) =
    .found [([], "čl. 203 st. 1 sentence 1", "čl. 203 st. 1 sentence 2"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 426 st. 2"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433 st. 3"),
      ([], "čl. 203 st. 1 sentence 2", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 426 st. 2", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433 st. 3", "čl. 203 st. 1 sentence 1")] := by decide

/-- Noexc, a45: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_45 : checkOverlaps (Noexc.schedule.at a45) =
    .found [([], "čl. 203 st. 1 sentence 1", "čl. 203 st. 1 sentence 2"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 426 st. 2"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433 st. 3"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433lj"),
      ([], "čl. 203 st. 1 sentence 2", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 426 st. 2", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433 st. 3", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433lj", "čl. 203 st. 1 sentence 1")] := by decide

/-- Noexc, a46: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_46 : checkOverlaps (Noexc.schedule.at a46) =
    .found [([], "čl. 203 st. 1 sentence 1", "čl. 203 st. 1 sentence 2"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 426 st. 2"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433 st. 3"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433e"),
      ([], "čl. 203 st. 1 sentence 2", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 426 st. 2", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433 st. 3", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433e", "čl. 203 st. 1 sentence 1")] := by decide

/-- Noexc, a47: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_47 : checkOverlaps (Noexc.schedule.at a47) =
    .found [([], "čl. 203 st. 1 sentence 1", "čl. 203 st. 1 sentence 2"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 426 st. 2"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433 st. 3"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433e"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433lj"),
      ([], "čl. 203 st. 1 sentence 2", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 426 st. 2", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433 st. 3", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433e", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433lj", "čl. 203 st. 1 sentence 1")] := by decide

/-- Noexc, a48: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_48 : checkOverlaps (Noexc.schedule.at a48) =
    .found [([], "čl. 203 st. 1 sentence 1", "čl. 203 st. 1 sentence 2"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 422"),
      ([], "čl. 203 st. 1 sentence 2", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 422", "čl. 203 st. 1 sentence 1")] := by decide

/-- Noexc, a49: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_49 : checkOverlaps (Noexc.schedule.at a49) =
    .found [([], "čl. 203 st. 1 sentence 1", "čl. 203 st. 1 sentence 2"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 422"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433lj"),
      ([], "čl. 203 st. 1 sentence 2", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 422", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433lj", "čl. 203 st. 1 sentence 1")] := by decide

/-- Noexc, a50: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_50 : checkOverlaps (Noexc.schedule.at a50) =
    .found [([], "čl. 203 st. 1 sentence 1", "čl. 203 st. 1 sentence 2"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 422"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433e"),
      ([], "čl. 203 st. 1 sentence 2", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 422", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433e", "čl. 203 st. 1 sentence 1")] := by decide

/-- Noexc, a51: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_51 : checkOverlaps (Noexc.schedule.at a51) =
    .found [([], "čl. 203 st. 1 sentence 1", "čl. 203 st. 1 sentence 2"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 422"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433e"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433lj"),
      ([], "čl. 203 st. 1 sentence 2", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 422", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433e", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433lj", "čl. 203 st. 1 sentence 1")] := by decide

/-- Noexc, a52: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_52 : checkOverlaps (Noexc.schedule.at a52) =
    .found [([], "čl. 203 st. 1 sentence 1", "čl. 203 st. 1 sentence 2"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 422"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433 st. 3"),
      ([], "čl. 203 st. 1 sentence 2", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 422", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433 st. 3", "čl. 203 st. 1 sentence 1")] := by decide

/-- Noexc, a53: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_53 : checkOverlaps (Noexc.schedule.at a53) =
    .found [([], "čl. 203 st. 1 sentence 1", "čl. 203 st. 1 sentence 2"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 422"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433 st. 3"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433lj"),
      ([], "čl. 203 st. 1 sentence 2", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 422", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433 st. 3", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433lj", "čl. 203 st. 1 sentence 1")] := by decide

/-- Noexc, a54: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_54 : checkOverlaps (Noexc.schedule.at a54) =
    .found [([], "čl. 203 st. 1 sentence 1", "čl. 203 st. 1 sentence 2"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 422"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433 st. 3"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433e"),
      ([], "čl. 203 st. 1 sentence 2", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 422", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433 st. 3", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433e", "čl. 203 st. 1 sentence 1")] := by decide

/-- Noexc, a55: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_55 : checkOverlaps (Noexc.schedule.at a55) =
    .found [([], "čl. 203 st. 1 sentence 1", "čl. 203 st. 1 sentence 2"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 422"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433 st. 3"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433e"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433lj"),
      ([], "čl. 203 st. 1 sentence 2", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 422", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433 st. 3", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433e", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433lj", "čl. 203 st. 1 sentence 1")] := by decide

/-- Noexc, a56: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_56 : checkOverlaps (Noexc.schedule.at a56) =
    .found [([], "čl. 203 st. 1 sentence 1", "čl. 203 st. 1 sentence 2"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 422"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 426 st. 2"),
      ([], "čl. 203 st. 1 sentence 2", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 422", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 426 st. 2", "čl. 203 st. 1 sentence 1")] := by decide

/-- Noexc, a57: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_57 : checkOverlaps (Noexc.schedule.at a57) =
    .found [([], "čl. 203 st. 1 sentence 1", "čl. 203 st. 1 sentence 2"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 422"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 426 st. 2"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433lj"),
      ([], "čl. 203 st. 1 sentence 2", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 422", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 426 st. 2", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433lj", "čl. 203 st. 1 sentence 1")] := by decide

/-- Noexc, a58: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_58 : checkOverlaps (Noexc.schedule.at a58) =
    .found [([], "čl. 203 st. 1 sentence 1", "čl. 203 st. 1 sentence 2"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 422"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 426 st. 2"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433e"),
      ([], "čl. 203 st. 1 sentence 2", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 422", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 426 st. 2", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433e", "čl. 203 st. 1 sentence 1")] := by decide

/-- Noexc, a59: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_59 : checkOverlaps (Noexc.schedule.at a59) =
    .found [([], "čl. 203 st. 1 sentence 1", "čl. 203 st. 1 sentence 2"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 422"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 426 st. 2"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433e"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433lj"),
      ([], "čl. 203 st. 1 sentence 2", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 422", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 426 st. 2", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433e", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433lj", "čl. 203 st. 1 sentence 1")] := by decide

/-- Noexc, a60: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_60 : checkOverlaps (Noexc.schedule.at a60) =
    .found [([], "čl. 203 st. 1 sentence 1", "čl. 203 st. 1 sentence 2"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 422"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 426 st. 2"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433 st. 3"),
      ([], "čl. 203 st. 1 sentence 2", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 422", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 426 st. 2", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433 st. 3", "čl. 203 st. 1 sentence 1")] := by decide

/-- Noexc, a61: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_61 : checkOverlaps (Noexc.schedule.at a61) =
    .found [([], "čl. 203 st. 1 sentence 1", "čl. 203 st. 1 sentence 2"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 422"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 426 st. 2"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433 st. 3"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433lj"),
      ([], "čl. 203 st. 1 sentence 2", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 422", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 426 st. 2", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433 st. 3", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433lj", "čl. 203 st. 1 sentence 1")] := by decide

/-- Noexc, a62: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_62 : checkOverlaps (Noexc.schedule.at a62) =
    .found [([], "čl. 203 st. 1 sentence 1", "čl. 203 st. 1 sentence 2"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 422"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 426 st. 2"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433 st. 3"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433e"),
      ([], "čl. 203 st. 1 sentence 2", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 422", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 426 st. 2", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433 st. 3", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433e", "čl. 203 st. 1 sentence 1")] := by decide

/-- Noexc, a63: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_63 : checkOverlaps (Noexc.schedule.at a63) =
    .found [([], "čl. 203 st. 1 sentence 1", "čl. 203 st. 1 sentence 2"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 422"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 426 st. 2"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433 st. 3"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433e"),
      ([], "čl. 203 st. 1 sentence 1", "čl. 433lj"),
      ([], "čl. 203 st. 1 sentence 2", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 422", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 426 st. 2", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433 st. 3", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433e", "čl. 203 st. 1 sentence 1"),
      ([], "čl. 433lj", "čl. 203 st. 1 sentence 1")] := by decide

theorem noexc_reach_c203_1_s1 : Noexc.g203_1_s1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g203_1_s1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c203_1_s2 : Noexc.g203_1_s2.Holds a32 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g203_1_s2.cond a32) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c422 : Noexc.g422.Holds a16 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g422.cond a16) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c426_2 : Noexc.g426_2.Holds a8 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g426_2.cond a8) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c433_3 : Noexc.g433_3.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g433_3.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c433e : Noexc.g433e.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g433e.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c433lj : Noexc.g433lj.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g433lj.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- An appeal against a first-instance decision on the claim, by the kinds of dispute that have their own time limit. -/
structure Appeal where
  /-- mjenični ili čekovni spor -/
  bill : Bool
  /-- parnica iz radnih odnosa -/
  labour : Bool
  /-- parnica zbog smetanja posjeda -/
  possession : Bool
  /-- spor male vrijednosti -/
  small : Bool
  /-- privredni spor -/
  commercial : Bool
  /-- porodični ili bračni spor -/
  family : Bool
  deriving DecidableEq, Repr

/-- The measures of a `Appeal`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Appeal where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false, false, false, false, false, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `Appeal`. -/
def feat (s : Appeal) : Features := ⟨s.bill, s.labour, s.possession, s.small, s.commercial, s.family⟩

/-- čl. 203 st. 1 sentence 1, a duty with its exceptions čl. 203 st. 1, čl. 422, čl. 426 st. 2, čl. 433 st. 3, čl. 433e, čl. 433lj. -/
abbrev n_c203_1_s1 : Norm Appeal Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 203 st. 1 sentence 1") Text.c203_1_s1 [(src "čl. 203 st. 1", fun f => decide (f.bill = true)), (src "čl. 422", fun f => decide (f.labour = true)), (src "čl. 426 st. 2", fun f => decide (f.possession = true)), (src "čl. 433 st. 3", fun f => decide (f.small = true)), (src "čl. 433e", fun f => decide (f.commercial = true)), (src "čl. 433lj", fun f => decide (f.family = true))]

/-- čl. 433lj, a duty with no exception written elsewhere. -/
abbrev n_c433lj : Norm Appeal Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 433lj") Text.c433lj []

/-- čl. 433e, a duty with no exception written elsewhere. -/
abbrev n_c433e : Norm Appeal Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 433e") Text.c433e []

/-- čl. 433 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c433_3 : Norm Appeal Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 433 st. 3") Text.c433_3 []

/-- čl. 426 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c426_2 : Norm Appeal Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 426 st. 2") Text.c426_2 []

/-- čl. 422, a duty with no exception written elsewhere. -/
abbrev n_c422 : Norm Appeal Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 422") Text.c422 []

/-- čl. 203 st. 1 sentence 2, a duty with no exception written elsewhere. -/
abbrev n_c203_1_s2 : Norm Appeal Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 203 st. 1 sentence 2") Text.c203_1_s2 []

/-- Without the exceptions čl. 203 st. 1 sentence 1 and čl. 433lj collide (noexc, settled); with them they
never do, for any feature assignment and value. -/
theorem apart_c203_1_s1_c433lj : ∀ s, ¬ Collide n_c203_1_s1 n_c433lj s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

/-- Without the exceptions čl. 203 st. 1 sentence 1 and čl. 433e collide (noexc, settled); with them they
never do, for any feature assignment and value. -/
theorem apart_c203_1_s1_c433e : ∀ s, ¬ Collide n_c203_1_s1 n_c433e s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

/-- Without the exceptions čl. 203 st. 1 sentence 1 and čl. 433 st. 3 collide (noexc, settled); with them they
never do, for any feature assignment and value. -/
theorem apart_c203_1_s1_c433_3 : ∀ s, ¬ Collide n_c203_1_s1 n_c433_3 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

/-- Without the exceptions čl. 203 st. 1 sentence 1 and čl. 426 st. 2 collide (noexc, settled); with them they
never do, for any feature assignment and value. -/
theorem apart_c203_1_s1_c426_2 : ∀ s, ¬ Collide n_c203_1_s1 n_c426_2 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

/-- Without the exceptions čl. 203 st. 1 sentence 1 and čl. 422 collide (noexc, settled); with them they
never do, for any feature assignment and value. -/
theorem apart_c203_1_s1_c422 : ∀ s, ¬ Collide n_c203_1_s1 n_c422 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

/-- Without the exceptions čl. 203 st. 1 sentence 1 and čl. 203 st. 1 sentence 2 collide (noexc, settled); with them they
never do, for any feature assignment and value. -/
theorem apart_c203_1_s1_c203_1_s2 : ∀ s, ¬ Collide n_c203_1_s1 n_c203_1_s2 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

end BihLaw.Discovery.RsZpp203
