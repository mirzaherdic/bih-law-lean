import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihKz384

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-kz-384.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Krivični zakon čl. 384, 385 and 395: penalty bands by the gain.

* act: Krivični zakon Federacije Bosne i Hercegovine, Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25; jurisdiction `fbih`, rank `law`;
  version: 36/03 with every amending act to 58/25 applied here (no official consolidated text).
* situation: One offence of these articles, by the property gain.
* measures: pribavljena imovinska korist (KM; čl. 384 st. 2: "pribavljena imovinska korist koja prelazi 10.000 KM").
* feature `pronevjera` (yes/no): čl. 384 st. 1 (čl. 384 st. 1: "koje su mu povjerene u službi").
* feature `prijevara` (yes/no): čl. 385 st. 1 (čl. 385 st. 1: "podnošenjem lažnih obračuna").
* feature `racunalna` (yes/no): čl. 395 st. 1 (čl. 395 st. 1: "utiče na ishod elektronske obrade podataka").
* the search runs once per feature assignment (8, `assignments`), each a threshold grid.
* no gap search: The schedule compares the paragraphs of single offences..
* reading: The outcome is the penalty band as printed. Two different bands may overlap: a raw collision means that some sentence is allowed by one and forbidden by the other, not that no sentence meets both.
* reading: A paragraph for a higher amount is strictly narrower than the one for a lower amount or none of the same article: lex specialis, not a lead.
* reading: 'Krivičnim djelom iz stava 1. ovog člana' carries the feature of st. 1.
* reading: The three offences may meet in one act on the grid; whether they can in law is read by hand.
* not modelled (unsupported): čl. 395 st. 4, "Ko krivično djelo iz stava 1. ovog člana učini samo s ciljem da drugog ošteti, kaznit će se novčanom kaznom ili kaznom zatvora do tri godine.": the aim to harm only, without a gain; it excludes st. 1 to 3 by its own words.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihKz384

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Krivični zakon Federacije Bosne i Hercegovine (Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- čl. 384 st. 1 (čl. 384 st. 1: "koje su mu povjerene u službi") -/
  pronevjera : Bool
  /-- čl. 385 st. 1 (čl. 385 st. 1: "podnošenjem lažnih obračuna") -/
  prijevara : Bool
  /-- čl. 395 st. 1 (čl. 395 st. 1: "utiče na ishod elektronske obrade podataka") -/
  racunalna : Bool
  deriving DecidableEq, Repr

/-- pronevjera = false, prijevara = false, racunalna = false -/
def a0 : Features := ⟨false, false, false⟩
/-- pronevjera = false, prijevara = false, racunalna = true -/
def a1 : Features := ⟨false, false, true⟩
/-- pronevjera = false, prijevara = true, racunalna = false -/
def a2 : Features := ⟨false, true, false⟩
/-- pronevjera = false, prijevara = true, racunalna = true -/
def a3 : Features := ⟨false, true, true⟩
/-- pronevjera = true, prijevara = false, racunalna = false -/
def a4 : Features := ⟨true, false, false⟩
/-- pronevjera = true, prijevara = false, racunalna = true -/
def a5 : Features := ⟨true, false, true⟩
/-- pronevjera = true, prijevara = true, racunalna = false -/
def a6 : Features := ⟨true, true, false⟩
/-- pronevjera = true, prijevara = true, racunalna = true -/
def a7 : Features := ⟨true, true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7], fun f => by cases f with | mk x0 x1 x2 => cases x0 <;> cases x1 <;> cases x2 <;> decide⟩

/-- the penalty band. -/
inductive Outcome where
  /-- kaznom zatvora od šest mjeseci do pet godina -/
  | m6to5
  /-- kaznom zatvora od jedne do deset godina -/
  | y1to10
  /-- kaznom zatvora najmanje tri godine -/
  | y3
  /-- kaznom zatvora od dvije do deset godina -/
  | y2to10
  /-- kaznom zatvora od dvije do dvanaest godina -/
  | y2to12
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "pribavljena imovinska korist", unit := "KM" }]

/-- čl. 384 st. 1, its own conditions: "Ko s ciljem da sebi ili drugom pribavi protupravnu imovinsku korist prisvoji novac, vrijednosne papire ili druge pokretnine koje su mu povjerene u službi ili uopće na radu u institucijama u Federaciji, kaznit će se kaznom zatvora od šest mjeseci do pet godina." -/
def c384_1 : FRule Features Outcome :=
  ⟨"čl. 384 st. 1", [⟨fun f => decide (f.pronevjera = true), .always⟩], Outcome.m6to5⟩
def g384_1 : FRule Features Outcome := c384_1
/-- čl. 384 st. 2, its own conditions: "Ako je krivičnim djelom iz stava 1. ovog člana pribavljena imovinska korist koja prelazi 10.000 KM, učinitelj će se kazniti kaznom zatvora od jedne do deset godina." -/
def c384_2 : FRule Features Outcome :=
  ⟨"čl. 384 st. 2", [⟨fun f => decide (f.pronevjera = true), (.atom (.cmp 0 .gt 10000 "KM"))⟩], Outcome.y1to10⟩
def g384_2 : FRule Features Outcome := c384_2
/-- čl. 384 st. 3, its own conditions: "Ako je krivičnim djelom iz stava 1. ovog člana pribavljena imovinska korist koja prelazi 50.000 KM, učinitelj će se kazniti kaznom zatvora najmanje tri godine." -/
def c384_3 : FRule Features Outcome :=
  ⟨"čl. 384 st. 3", [⟨fun f => decide (f.pronevjera = true), (.atom (.cmp 0 .gt 50000 "KM"))⟩], Outcome.y3⟩
def g384_3 : FRule Features Outcome := c384_3
/-- čl. 385 st. 1, its own conditions: "Službena ili odgovorna osoba u Federaciji koja s ciljem da sebi ili drugom pribavi protupravnu imovinsku korist podnošenjem lažnih obračuna ili na drugi način dovede u zabludu ovlašćenu osobu da učini nezakonitu isplatu, kaznit će se kaznom zatvora od šest mjeseci do pet godina." -/
def c385_1 : FRule Features Outcome :=
  ⟨"čl. 385 st. 1", [⟨fun f => decide (f.prijevara = true), .always⟩], Outcome.m6to5⟩
def g385_1 : FRule Features Outcome := c385_1
/-- čl. 385 st. 2, its own conditions: "Ako je krivičnim djelom iz stava 1. ovog člana pribavljena imovinska korist koja prelazi 10.000 KM, učinitelj će se kazniti kaznom zatvora od jedne do deset godina." -/
def c385_2 : FRule Features Outcome :=
  ⟨"čl. 385 st. 2", [⟨fun f => decide (f.prijevara = true), (.atom (.cmp 0 .gt 10000 "KM"))⟩], Outcome.y1to10⟩
def g385_2 : FRule Features Outcome := c385_2
/-- čl. 385 st. 3, its own conditions: "Ako je krivičnim djelom iz stava 1. ovog člana pribavljena imovinska korist koja prelazi 50.000 KM, učinitelj će se kazniti kaznom zatvora najmanje tri godine." -/
def c385_3 : FRule Features Outcome :=
  ⟨"čl. 385 st. 3", [⟨fun f => decide (f.prijevara = true), (.atom (.cmp 0 .gt 50000 "KM"))⟩], Outcome.y3⟩
def g385_3 : FRule Features Outcome := c385_3
/-- čl. 395 st. 1, its own conditions: "Ko neovlašćeno unese, ošteti, izmijeni ili prikrije računalni podatak ili program ili na drugi način utiče na ishod elektronske obrade podataka s ciljem da sebi ili drugom pribavi protupravnu imovinsku korist i time drugom prouzrokuje imovinsku štetu, kaznit će se kaznom zatvora od šest mjeseci do pet godina." -/
def c395_1 : FRule Features Outcome :=
  ⟨"čl. 395 st. 1", [⟨fun f => decide (f.racunalna = true), .always⟩], Outcome.m6to5⟩
def g395_1 : FRule Features Outcome := c395_1
/-- čl. 395 st. 2, its own conditions: "Ako je krivičnim djelom iz stava 1. ovog člana pribavljena imovinska korist koja prelazi 10.000 KM, učinitelj će se kazniti kaznom zatvora od dvije do deset godina." -/
def c395_2 : FRule Features Outcome :=
  ⟨"čl. 395 st. 2", [⟨fun f => decide (f.racunalna = true), (.atom (.cmp 0 .gt 10000 "KM"))⟩], Outcome.y2to10⟩
def g395_2 : FRule Features Outcome := c395_2
/-- čl. 395 st. 3, its own conditions: "Ako je krivičnim djelom iz stava 1. ovog člana pribavljena imovinska korist koja prelazi 50.000 KM, učinitelj će se kazniti kaznom zatvora od dvije do dvanaest godina." -/
def c395_3 : FRule Features Outcome :=
  ⟨"čl. 395 st. 3", [⟨fun f => decide (f.racunalna = true), (.atom (.cmp 0 .gt 50000 "KM"))⟩], Outcome.y2to12⟩
def g395_3 : FRule Features Outcome := c395_3

def rules : List (FRule Features Outcome) :=
  [g384_1, g384_2, g384_3, g385_1, g385_2, g385_3, g395_1, g395_2, g395_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([10001], "čl. 395 st. 1", "čl. 395 st. 2"),
      ([10001], "čl. 395 st. 2", "čl. 395 st. 1"),
      ([50001], "čl. 395 st. 1", "čl. 395 st. 2"),
      ([50001], "čl. 395 st. 1", "čl. 395 st. 3"),
      ([50001], "čl. 395 st. 2", "čl. 395 st. 1"),
      ([50001], "čl. 395 st. 2", "čl. 395 st. 3"),
      ([50001], "čl. 395 st. 3", "čl. 395 st. 1"),
      ([50001], "čl. 395 st. 3", "čl. 395 st. 2")] := by decide

/-- Text, a2: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) =
    .found [([10001], "čl. 385 st. 1", "čl. 385 st. 2"),
      ([10001], "čl. 385 st. 2", "čl. 385 st. 1"),
      ([50001], "čl. 385 st. 1", "čl. 385 st. 2"),
      ([50001], "čl. 385 st. 1", "čl. 385 st. 3"),
      ([50001], "čl. 385 st. 2", "čl. 385 st. 1"),
      ([50001], "čl. 385 st. 2", "čl. 385 st. 3"),
      ([50001], "čl. 385 st. 3", "čl. 385 st. 1"),
      ([50001], "čl. 385 st. 3", "čl. 385 st. 2")] := by decide

/-- Text, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) =
    .found [([10001], "čl. 385 st. 1", "čl. 385 st. 2"),
      ([10001], "čl. 385 st. 1", "čl. 395 st. 2"),
      ([10001], "čl. 385 st. 2", "čl. 385 st. 1"),
      ([10001], "čl. 385 st. 2", "čl. 395 st. 1"),
      ([10001], "čl. 385 st. 2", "čl. 395 st. 2"),
      ([10001], "čl. 395 st. 1", "čl. 385 st. 2"),
      ([10001], "čl. 395 st. 1", "čl. 395 st. 2"),
      ([10001], "čl. 395 st. 2", "čl. 385 st. 1"),
      ([10001], "čl. 395 st. 2", "čl. 385 st. 2"),
      ([10001], "čl. 395 st. 2", "čl. 395 st. 1"),
      ([50001], "čl. 385 st. 1", "čl. 385 st. 2"),
      ([50001], "čl. 385 st. 1", "čl. 385 st. 3"),
      ([50001], "čl. 385 st. 1", "čl. 395 st. 2"),
      ([50001], "čl. 385 st. 1", "čl. 395 st. 3"),
      ([50001], "čl. 385 st. 2", "čl. 385 st. 1"),
      ([50001], "čl. 385 st. 2", "čl. 385 st. 3"),
      ([50001], "čl. 385 st. 2", "čl. 395 st. 1"),
      ([50001], "čl. 385 st. 2", "čl. 395 st. 2"),
      ([50001], "čl. 385 st. 2", "čl. 395 st. 3"),
      ([50001], "čl. 385 st. 3", "čl. 385 st. 1"),
      ([50001], "čl. 385 st. 3", "čl. 385 st. 2"),
      ([50001], "čl. 385 st. 3", "čl. 395 st. 1"),
      ([50001], "čl. 385 st. 3", "čl. 395 st. 2"),
      ([50001], "čl. 385 st. 3", "čl. 395 st. 3"),
      ([50001], "čl. 395 st. 1", "čl. 385 st. 2"),
      ([50001], "čl. 395 st. 1", "čl. 385 st. 3"),
      ([50001], "čl. 395 st. 1", "čl. 395 st. 2"),
      ([50001], "čl. 395 st. 1", "čl. 395 st. 3"),
      ([50001], "čl. 395 st. 2", "čl. 385 st. 1"),
      ([50001], "čl. 395 st. 2", "čl. 385 st. 2"),
      ([50001], "čl. 395 st. 2", "čl. 385 st. 3"),
      ([50001], "čl. 395 st. 2", "čl. 395 st. 1"),
      ([50001], "čl. 395 st. 2", "čl. 395 st. 3"),
      ([50001], "čl. 395 st. 3", "čl. 385 st. 1"),
      ([50001], "čl. 395 st. 3", "čl. 385 st. 2"),
      ([50001], "čl. 395 st. 3", "čl. 385 st. 3"),
      ([50001], "čl. 395 st. 3", "čl. 395 st. 1"),
      ([50001], "čl. 395 st. 3", "čl. 395 st. 2")] := by decide

/-- Text, a4: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_4 : checkOverlaps (Text.schedule.at a4) =
    .found [([10001], "čl. 384 st. 1", "čl. 384 st. 2"),
      ([10001], "čl. 384 st. 2", "čl. 384 st. 1"),
      ([50001], "čl. 384 st. 1", "čl. 384 st. 2"),
      ([50001], "čl. 384 st. 1", "čl. 384 st. 3"),
      ([50001], "čl. 384 st. 2", "čl. 384 st. 1"),
      ([50001], "čl. 384 st. 2", "čl. 384 st. 3"),
      ([50001], "čl. 384 st. 3", "čl. 384 st. 1"),
      ([50001], "čl. 384 st. 3", "čl. 384 st. 2")] := by decide

/-- Text, a5: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_5 : checkOverlaps (Text.schedule.at a5) =
    .found [([10001], "čl. 384 st. 1", "čl. 384 st. 2"),
      ([10001], "čl. 384 st. 1", "čl. 395 st. 2"),
      ([10001], "čl. 384 st. 2", "čl. 384 st. 1"),
      ([10001], "čl. 384 st. 2", "čl. 395 st. 1"),
      ([10001], "čl. 384 st. 2", "čl. 395 st. 2"),
      ([10001], "čl. 395 st. 1", "čl. 384 st. 2"),
      ([10001], "čl. 395 st. 1", "čl. 395 st. 2"),
      ([10001], "čl. 395 st. 2", "čl. 384 st. 1"),
      ([10001], "čl. 395 st. 2", "čl. 384 st. 2"),
      ([10001], "čl. 395 st. 2", "čl. 395 st. 1"),
      ([50001], "čl. 384 st. 1", "čl. 384 st. 2"),
      ([50001], "čl. 384 st. 1", "čl. 384 st. 3"),
      ([50001], "čl. 384 st. 1", "čl. 395 st. 2"),
      ([50001], "čl. 384 st. 1", "čl. 395 st. 3"),
      ([50001], "čl. 384 st. 2", "čl. 384 st. 1"),
      ([50001], "čl. 384 st. 2", "čl. 384 st. 3"),
      ([50001], "čl. 384 st. 2", "čl. 395 st. 1"),
      ([50001], "čl. 384 st. 2", "čl. 395 st. 2"),
      ([50001], "čl. 384 st. 2", "čl. 395 st. 3"),
      ([50001], "čl. 384 st. 3", "čl. 384 st. 1"),
      ([50001], "čl. 384 st. 3", "čl. 384 st. 2"),
      ([50001], "čl. 384 st. 3", "čl. 395 st. 1"),
      ([50001], "čl. 384 st. 3", "čl. 395 st. 2"),
      ([50001], "čl. 384 st. 3", "čl. 395 st. 3"),
      ([50001], "čl. 395 st. 1", "čl. 384 st. 2"),
      ([50001], "čl. 395 st. 1", "čl. 384 st. 3"),
      ([50001], "čl. 395 st. 1", "čl. 395 st. 2"),
      ([50001], "čl. 395 st. 1", "čl. 395 st. 3"),
      ([50001], "čl. 395 st. 2", "čl. 384 st. 1"),
      ([50001], "čl. 395 st. 2", "čl. 384 st. 2"),
      ([50001], "čl. 395 st. 2", "čl. 384 st. 3"),
      ([50001], "čl. 395 st. 2", "čl. 395 st. 1"),
      ([50001], "čl. 395 st. 2", "čl. 395 st. 3"),
      ([50001], "čl. 395 st. 3", "čl. 384 st. 1"),
      ([50001], "čl. 395 st. 3", "čl. 384 st. 2"),
      ([50001], "čl. 395 st. 3", "čl. 384 st. 3"),
      ([50001], "čl. 395 st. 3", "čl. 395 st. 1"),
      ([50001], "čl. 395 st. 3", "čl. 395 st. 2")] := by decide

/-- Text, a6: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_6 : checkOverlaps (Text.schedule.at a6) =
    .found [([10001], "čl. 384 st. 1", "čl. 384 st. 2"),
      ([10001], "čl. 384 st. 1", "čl. 385 st. 2"),
      ([10001], "čl. 384 st. 2", "čl. 384 st. 1"),
      ([10001], "čl. 384 st. 2", "čl. 385 st. 1"),
      ([10001], "čl. 385 st. 1", "čl. 384 st. 2"),
      ([10001], "čl. 385 st. 1", "čl. 385 st. 2"),
      ([10001], "čl. 385 st. 2", "čl. 384 st. 1"),
      ([10001], "čl. 385 st. 2", "čl. 385 st. 1"),
      ([50001], "čl. 384 st. 1", "čl. 384 st. 2"),
      ([50001], "čl. 384 st. 1", "čl. 384 st. 3"),
      ([50001], "čl. 384 st. 1", "čl. 385 st. 2"),
      ([50001], "čl. 384 st. 1", "čl. 385 st. 3"),
      ([50001], "čl. 384 st. 2", "čl. 384 st. 1"),
      ([50001], "čl. 384 st. 2", "čl. 384 st. 3"),
      ([50001], "čl. 384 st. 2", "čl. 385 st. 1"),
      ([50001], "čl. 384 st. 2", "čl. 385 st. 3"),
      ([50001], "čl. 384 st. 3", "čl. 384 st. 1"),
      ([50001], "čl. 384 st. 3", "čl. 384 st. 2"),
      ([50001], "čl. 384 st. 3", "čl. 385 st. 1"),
      ([50001], "čl. 384 st. 3", "čl. 385 st. 2"),
      ([50001], "čl. 385 st. 1", "čl. 384 st. 2"),
      ([50001], "čl. 385 st. 1", "čl. 384 st. 3"),
      ([50001], "čl. 385 st. 1", "čl. 385 st. 2"),
      ([50001], "čl. 385 st. 1", "čl. 385 st. 3"),
      ([50001], "čl. 385 st. 2", "čl. 384 st. 1"),
      ([50001], "čl. 385 st. 2", "čl. 384 st. 3"),
      ([50001], "čl. 385 st. 2", "čl. 385 st. 1"),
      ([50001], "čl. 385 st. 2", "čl. 385 st. 3"),
      ([50001], "čl. 385 st. 3", "čl. 384 st. 1"),
      ([50001], "čl. 385 st. 3", "čl. 384 st. 2"),
      ([50001], "čl. 385 st. 3", "čl. 385 st. 1"),
      ([50001], "čl. 385 st. 3", "čl. 385 st. 2")] := by decide

/-- Text, a7: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_7 : checkOverlaps (Text.schedule.at a7) =
    .found [([10001], "čl. 384 st. 1", "čl. 384 st. 2"),
      ([10001], "čl. 384 st. 1", "čl. 385 st. 2"),
      ([10001], "čl. 384 st. 1", "čl. 395 st. 2"),
      ([10001], "čl. 384 st. 2", "čl. 384 st. 1"),
      ([10001], "čl. 384 st. 2", "čl. 385 st. 1"),
      ([10001], "čl. 384 st. 2", "čl. 395 st. 1"),
      ([10001], "čl. 384 st. 2", "čl. 395 st. 2"),
      ([10001], "čl. 385 st. 1", "čl. 384 st. 2"),
      ([10001], "čl. 385 st. 1", "čl. 385 st. 2"),
      ([10001], "čl. 385 st. 1", "čl. 395 st. 2"),
      ([10001], "čl. 385 st. 2", "čl. 384 st. 1"),
      ([10001], "čl. 385 st. 2", "čl. 385 st. 1"),
      ([10001], "čl. 385 st. 2", "čl. 395 st. 1"),
      ([10001], "čl. 385 st. 2", "čl. 395 st. 2"),
      ([10001], "čl. 395 st. 1", "čl. 384 st. 2"),
      ([10001], "čl. 395 st. 1", "čl. 385 st. 2"),
      ([10001], "čl. 395 st. 1", "čl. 395 st. 2"),
      ([10001], "čl. 395 st. 2", "čl. 384 st. 1"),
      ([10001], "čl. 395 st. 2", "čl. 384 st. 2"),
      ([10001], "čl. 395 st. 2", "čl. 385 st. 1"),
      ([10001], "čl. 395 st. 2", "čl. 385 st. 2"),
      ([10001], "čl. 395 st. 2", "čl. 395 st. 1"),
      ([50001], "čl. 384 st. 1", "čl. 384 st. 2"),
      ([50001], "čl. 384 st. 1", "čl. 384 st. 3"),
      ([50001], "čl. 384 st. 1", "čl. 385 st. 2"),
      ([50001], "čl. 384 st. 1", "čl. 385 st. 3"),
      ([50001], "čl. 384 st. 1", "čl. 395 st. 2"),
      ([50001], "čl. 384 st. 1", "čl. 395 st. 3"),
      ([50001], "čl. 384 st. 2", "čl. 384 st. 1"),
      ([50001], "čl. 384 st. 2", "čl. 384 st. 3"),
      ([50001], "čl. 384 st. 2", "čl. 385 st. 1"),
      ([50001], "čl. 384 st. 2", "čl. 385 st. 3"),
      ([50001], "čl. 384 st. 2", "čl. 395 st. 1"),
      ([50001], "čl. 384 st. 2", "čl. 395 st. 2"),
      ([50001], "čl. 384 st. 2", "čl. 395 st. 3"),
      ([50001], "čl. 384 st. 3", "čl. 384 st. 1"),
      ([50001], "čl. 384 st. 3", "čl. 384 st. 2"),
      ([50001], "čl. 384 st. 3", "čl. 385 st. 1"),
      ([50001], "čl. 384 st. 3", "čl. 385 st. 2"),
      ([50001], "čl. 384 st. 3", "čl. 395 st. 1"),
      ([50001], "čl. 384 st. 3", "čl. 395 st. 2"),
      ([50001], "čl. 384 st. 3", "čl. 395 st. 3"),
      ([50001], "čl. 385 st. 1", "čl. 384 st. 2"),
      ([50001], "čl. 385 st. 1", "čl. 384 st. 3"),
      ([50001], "čl. 385 st. 1", "čl. 385 st. 2"),
      ([50001], "čl. 385 st. 1", "čl. 385 st. 3"),
      ([50001], "čl. 385 st. 1", "čl. 395 st. 2"),
      ([50001], "čl. 385 st. 1", "čl. 395 st. 3"),
      ([50001], "čl. 385 st. 2", "čl. 384 st. 1"),
      ([50001], "čl. 385 st. 2", "čl. 384 st. 3"),
      ([50001], "čl. 385 st. 2", "čl. 385 st. 1"),
      ([50001], "čl. 385 st. 2", "čl. 385 st. 3"),
      ([50001], "čl. 385 st. 2", "čl. 395 st. 1"),
      ([50001], "čl. 385 st. 2", "čl. 395 st. 2"),
      ([50001], "čl. 385 st. 2", "čl. 395 st. 3"),
      ([50001], "čl. 385 st. 3", "čl. 384 st. 1"),
      ([50001], "čl. 385 st. 3", "čl. 384 st. 2"),
      ([50001], "čl. 385 st. 3", "čl. 385 st. 1"),
      ([50001], "čl. 385 st. 3", "čl. 385 st. 2"),
      ([50001], "čl. 385 st. 3", "čl. 395 st. 1"),
      ([50001], "čl. 385 st. 3", "čl. 395 st. 2"),
      ([50001], "čl. 385 st. 3", "čl. 395 st. 3"),
      ([50001], "čl. 395 st. 1", "čl. 384 st. 2"),
      ([50001], "čl. 395 st. 1", "čl. 384 st. 3"),
      ([50001], "čl. 395 st. 1", "čl. 385 st. 2"),
      ([50001], "čl. 395 st. 1", "čl. 385 st. 3"),
      ([50001], "čl. 395 st. 1", "čl. 395 st. 2"),
      ([50001], "čl. 395 st. 1", "čl. 395 st. 3"),
      ([50001], "čl. 395 st. 2", "čl. 384 st. 1"),
      ([50001], "čl. 395 st. 2", "čl. 384 st. 2"),
      ([50001], "čl. 395 st. 2", "čl. 384 st. 3"),
      ([50001], "čl. 395 st. 2", "čl. 385 st. 1"),
      ([50001], "čl. 395 st. 2", "čl. 385 st. 2"),
      ([50001], "čl. 395 st. 2", "čl. 385 st. 3"),
      ([50001], "čl. 395 st. 2", "čl. 395 st. 1"),
      ([50001], "čl. 395 st. 2", "čl. 395 st. 3"),
      ([50001], "čl. 395 st. 3", "čl. 384 st. 1"),
      ([50001], "čl. 395 st. 3", "čl. 384 st. 2"),
      ([50001], "čl. 395 st. 3", "čl. 384 st. 3"),
      ([50001], "čl. 395 st. 3", "čl. 385 st. 1"),
      ([50001], "čl. 395 st. 3", "čl. 385 st. 2"),
      ([50001], "čl. 395 st. 3", "čl. 385 st. 3"),
      ([50001], "čl. 395 st. 3", "čl. 395 st. 1"),
      ([50001], "čl. 395 st. 3", "čl. 395 st. 2")] := by decide

theorem text_reach_c384_1 : Text.g384_1.Holds a4 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g384_1.cond a4) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c384_2 : Text.g384_2.Holds a4 (Logic.vecFun [10001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g384_2.cond a4) = .found [[10001]] by decide)
    (List.Mem.head _)

theorem text_reach_c384_3 : Text.g384_3.Holds a4 (Logic.vecFun [50001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g384_3.cond a4) = .found [[50001]] by decide)
    (List.Mem.head _)

theorem text_reach_c385_1 : Text.g385_1.Holds a2 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g385_1.cond a2) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c385_2 : Text.g385_2.Holds a2 (Logic.vecFun [10001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g385_2.cond a2) = .found [[10001]] by decide)
    (List.Mem.head _)

theorem text_reach_c385_3 : Text.g385_3.Holds a2 (Logic.vecFun [50001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g385_3.cond a2) = .found [[50001]] by decide)
    (List.Mem.head _)

theorem text_reach_c395_1 : Text.g395_1.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g395_1.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c395_2 : Text.g395_2.Holds a1 (Logic.vecFun [10001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g395_2.cond a1) = .found [[10001]] by decide)
    (List.Mem.head _)

theorem text_reach_c395_3 : Text.g395_3.Holds a1 (Logic.vecFun [50001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g395_3.cond a1) = .found [[50001]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- One offence of these articles, by the property gain. -/
structure Offence where
  /-- čl. 384 st. 1 -/
  pronevjera : Bool
  /-- čl. 385 st. 1 -/
  prijevara : Bool
  /-- čl. 395 st. 1 -/
  racunalna : Bool
  /-- pribavljena imovinska korist, in KM -/
  amount : Nat
  deriving DecidableEq, Repr

/-- The measures of a `Offence`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Offence where
  measures := Text.measures
  read s _ := s.amount
  build x := ⟨false, false, false, x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `Offence`. -/
def feat (s : Offence) : Features := ⟨s.pronevjera, s.prijevara, s.racunalna⟩

/-- čl. 395 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c395_1 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 395 st. 1") Text.c395_1 []

/-- čl. 395 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c395_2 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 395 st. 2") Text.c395_2 []

/-- čl. 395 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c395_3 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 395 st. 3") Text.c395_3 []

/-- čl. 385 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c385_1 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 385 st. 1") Text.c385_1 []

/-- čl. 385 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c385_2 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 385 st. 2") Text.c385_2 []

/-- čl. 385 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c385_3 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 385 st. 3") Text.c385_3 []

/-- čl. 384 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c384_1 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 384 st. 1") Text.c384_1 []

/-- čl. 384 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c384_2 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 384 st. 2") Text.c384_2 []

/-- čl. 384 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c384_3 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 384 st. 3") Text.c384_3 []

theorem collide_c395_1_c395_2 : Collide n_c395_1 n_c395_2 ⟨false, false, true, 10001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 395 st. 2 is strictly narrower than čl. 395 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c395_1_c395_2 : Settled n_c395_2 n_c395_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, false, true, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c395_1_c395_2 : ¬ GenuineConflict n_c395_1 n_c395_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c395_1_c395_2)

theorem collide_c395_1_c395_3 : Collide n_c395_1 n_c395_3 ⟨false, false, true, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 395 st. 3 is strictly narrower than čl. 395 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c395_1_c395_3 : Settled n_c395_3 n_c395_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, false, true, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c395_1_c395_3 : ¬ GenuineConflict n_c395_1 n_c395_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c395_1_c395_3)

theorem collide_c395_2_c395_3 : Collide n_c395_2 n_c395_3 ⟨false, false, true, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 395 st. 3 is strictly narrower than čl. 395 st. 2 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c395_2_c395_3 : Settled n_c395_3 n_c395_2 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, false, true, 10001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c395_2_c395_3 : ¬ GenuineConflict n_c395_2 n_c395_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c395_2_c395_3)

theorem collide_c385_1_c385_2 : Collide n_c385_1 n_c385_2 ⟨false, true, false, 10001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 385 st. 2 is strictly narrower than čl. 385 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c385_1_c385_2 : Settled n_c385_2 n_c385_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, true, false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c385_1_c385_2 : ¬ GenuineConflict n_c385_1 n_c385_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c385_1_c385_2)

theorem collide_c385_1_c385_3 : Collide n_c385_1 n_c385_3 ⟨false, true, false, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 385 st. 3 is strictly narrower than čl. 385 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c385_1_c385_3 : Settled n_c385_3 n_c385_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, true, false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c385_1_c385_3 : ¬ GenuineConflict n_c385_1 n_c385_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c385_1_c385_3)

theorem collide_c385_2_c385_3 : Collide n_c385_2 n_c385_3 ⟨false, true, false, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 385 st. 3 is strictly narrower than čl. 385 st. 2 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c385_2_c385_3 : Settled n_c385_3 n_c385_2 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, true, false, 10001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c385_2_c385_3 : ¬ GenuineConflict n_c385_2 n_c385_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c385_2_c385_3)

theorem collide_c385_1_c395_2 : Collide n_c385_1 n_c395_2 ⟨false, true, true, 10001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 385 st. 1 only, one under čl. 395 st. 2 only): no
priority rule settles the collision. -/
theorem genuine_c385_1_c395_2 : GenuineConflictAt n_c385_1 n_c395_2 ⟨false, true, true, 10001⟩ :=
  ⟨collide_c385_1_c395_2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, true, false, 0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, true, 10001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c385_2_c395_1 : Collide n_c385_2 n_c395_1 ⟨false, true, true, 10001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 385 st. 2 only, one under čl. 395 st. 1 only): no
priority rule settles the collision. -/
theorem genuine_c385_2_c395_1 : GenuineConflictAt n_c385_2 n_c395_1 ⟨false, true, true, 10001⟩ :=
  ⟨collide_c385_2_c395_1, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, true, false, 10001⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, true, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c385_2_c395_2 : Collide n_c385_2 n_c395_2 ⟨false, true, true, 10001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 385 st. 2 only, one under čl. 395 st. 2 only): no
priority rule settles the collision. -/
theorem genuine_c385_2_c395_2 : GenuineConflictAt n_c385_2 n_c395_2 ⟨false, true, true, 10001⟩ :=
  ⟨collide_c385_2_c395_2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, true, false, 10001⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, true, 10001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c385_1_c395_3 : Collide n_c385_1 n_c395_3 ⟨false, true, true, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 385 st. 1 only, one under čl. 395 st. 3 only): no
priority rule settles the collision. -/
theorem genuine_c385_1_c395_3 : GenuineConflictAt n_c385_1 n_c395_3 ⟨false, true, true, 50001⟩ :=
  ⟨collide_c385_1_c395_3, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, true, false, 0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, true, 50001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c385_2_c395_3 : Collide n_c385_2 n_c395_3 ⟨false, true, true, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 385 st. 2 only, one under čl. 395 st. 3 only): no
priority rule settles the collision. -/
theorem genuine_c385_2_c395_3 : GenuineConflictAt n_c385_2 n_c395_3 ⟨false, true, true, 50001⟩ :=
  ⟨collide_c385_2_c395_3, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, true, false, 10001⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, true, 50001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c385_3_c395_1 : Collide n_c385_3 n_c395_1 ⟨false, true, true, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 385 st. 3 only, one under čl. 395 st. 1 only): no
priority rule settles the collision. -/
theorem genuine_c385_3_c395_1 : GenuineConflictAt n_c385_3 n_c395_1 ⟨false, true, true, 50001⟩ :=
  ⟨collide_c385_3_c395_1, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, true, false, 50001⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, true, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c385_3_c395_2 : Collide n_c385_3 n_c395_2 ⟨false, true, true, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 385 st. 3 only, one under čl. 395 st. 2 only): no
priority rule settles the collision. -/
theorem genuine_c385_3_c395_2 : GenuineConflictAt n_c385_3 n_c395_2 ⟨false, true, true, 50001⟩ :=
  ⟨collide_c385_3_c395_2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, true, false, 50001⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, true, 10001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c385_3_c395_3 : Collide n_c385_3 n_c395_3 ⟨false, true, true, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 385 st. 3 only, one under čl. 395 st. 3 only): no
priority rule settles the collision. -/
theorem genuine_c385_3_c395_3 : GenuineConflictAt n_c385_3 n_c395_3 ⟨false, true, true, 50001⟩ :=
  ⟨collide_c385_3_c395_3, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, true, false, 50001⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, true, 50001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c384_1_c384_2 : Collide n_c384_1 n_c384_2 ⟨true, false, false, 10001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 384 st. 2 is strictly narrower than čl. 384 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c384_1_c384_2 : Settled n_c384_2 n_c384_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨true, false, false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c384_1_c384_2 : ¬ GenuineConflict n_c384_1 n_c384_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c384_1_c384_2)

theorem collide_c384_1_c384_3 : Collide n_c384_1 n_c384_3 ⟨true, false, false, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 384 st. 3 is strictly narrower than čl. 384 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c384_1_c384_3 : Settled n_c384_3 n_c384_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨true, false, false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c384_1_c384_3 : ¬ GenuineConflict n_c384_1 n_c384_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c384_1_c384_3)

theorem collide_c384_2_c384_3 : Collide n_c384_2 n_c384_3 ⟨true, false, false, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 384 st. 3 is strictly narrower than čl. 384 st. 2 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c384_2_c384_3 : Settled n_c384_3 n_c384_2 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨true, false, false, 10001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c384_2_c384_3 : ¬ GenuineConflict n_c384_2 n_c384_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c384_2_c384_3)

theorem collide_c384_1_c395_2 : Collide n_c384_1 n_c395_2 ⟨true, false, true, 10001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 384 st. 1 only, one under čl. 395 st. 2 only): no
priority rule settles the collision. -/
theorem genuine_c384_1_c395_2 : GenuineConflictAt n_c384_1 n_c395_2 ⟨true, false, true, 10001⟩ :=
  ⟨collide_c384_1_c395_2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, 0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, true, 10001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c384_2_c395_1 : Collide n_c384_2 n_c395_1 ⟨true, false, true, 10001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 384 st. 2 only, one under čl. 395 st. 1 only): no
priority rule settles the collision. -/
theorem genuine_c384_2_c395_1 : GenuineConflictAt n_c384_2 n_c395_1 ⟨true, false, true, 10001⟩ :=
  ⟨collide_c384_2_c395_1, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, 10001⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, true, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c384_2_c395_2 : Collide n_c384_2 n_c395_2 ⟨true, false, true, 10001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 384 st. 2 only, one under čl. 395 st. 2 only): no
priority rule settles the collision. -/
theorem genuine_c384_2_c395_2 : GenuineConflictAt n_c384_2 n_c395_2 ⟨true, false, true, 10001⟩ :=
  ⟨collide_c384_2_c395_2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, 10001⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, true, 10001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c384_1_c395_3 : Collide n_c384_1 n_c395_3 ⟨true, false, true, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 384 st. 1 only, one under čl. 395 st. 3 only): no
priority rule settles the collision. -/
theorem genuine_c384_1_c395_3 : GenuineConflictAt n_c384_1 n_c395_3 ⟨true, false, true, 50001⟩ :=
  ⟨collide_c384_1_c395_3, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, 0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, true, 50001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c384_2_c395_3 : Collide n_c384_2 n_c395_3 ⟨true, false, true, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 384 st. 2 only, one under čl. 395 st. 3 only): no
priority rule settles the collision. -/
theorem genuine_c384_2_c395_3 : GenuineConflictAt n_c384_2 n_c395_3 ⟨true, false, true, 50001⟩ :=
  ⟨collide_c384_2_c395_3, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, 10001⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, true, 50001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c384_3_c395_1 : Collide n_c384_3 n_c395_1 ⟨true, false, true, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 384 st. 3 only, one under čl. 395 st. 1 only): no
priority rule settles the collision. -/
theorem genuine_c384_3_c395_1 : GenuineConflictAt n_c384_3 n_c395_1 ⟨true, false, true, 50001⟩ :=
  ⟨collide_c384_3_c395_1, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, 50001⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, true, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c384_3_c395_2 : Collide n_c384_3 n_c395_2 ⟨true, false, true, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 384 st. 3 only, one under čl. 395 st. 2 only): no
priority rule settles the collision. -/
theorem genuine_c384_3_c395_2 : GenuineConflictAt n_c384_3 n_c395_2 ⟨true, false, true, 50001⟩ :=
  ⟨collide_c384_3_c395_2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, 50001⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, true, 10001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c384_3_c395_3 : Collide n_c384_3 n_c395_3 ⟨true, false, true, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 384 st. 3 only, one under čl. 395 st. 3 only): no
priority rule settles the collision. -/
theorem genuine_c384_3_c395_3 : GenuineConflictAt n_c384_3 n_c395_3 ⟨true, false, true, 50001⟩ :=
  ⟨collide_c384_3_c395_3, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, 50001⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, true, 50001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c384_1_c385_2 : Collide n_c384_1 n_c385_2 ⟨true, true, false, 10001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 384 st. 1 only, one under čl. 385 st. 2 only): no
priority rule settles the collision. -/
theorem genuine_c384_1_c385_2 : GenuineConflictAt n_c384_1 n_c385_2 ⟨true, true, false, 10001⟩ :=
  ⟨collide_c384_1_c385_2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, 0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, false, 10001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c384_2_c385_1 : Collide n_c384_2 n_c385_1 ⟨true, true, false, 10001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 384 st. 2 only, one under čl. 385 st. 1 only): no
priority rule settles the collision. -/
theorem genuine_c384_2_c385_1 : GenuineConflictAt n_c384_2 n_c385_1 ⟨true, true, false, 10001⟩ :=
  ⟨collide_c384_2_c385_1, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, 10001⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c384_1_c385_3 : Collide n_c384_1 n_c385_3 ⟨true, true, false, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 384 st. 1 only, one under čl. 385 st. 3 only): no
priority rule settles the collision. -/
theorem genuine_c384_1_c385_3 : GenuineConflictAt n_c384_1 n_c385_3 ⟨true, true, false, 50001⟩ :=
  ⟨collide_c384_1_c385_3, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, 0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, false, 50001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c384_2_c385_3 : Collide n_c384_2 n_c385_3 ⟨true, true, false, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 384 st. 2 only, one under čl. 385 st. 3 only): no
priority rule settles the collision. -/
theorem genuine_c384_2_c385_3 : GenuineConflictAt n_c384_2 n_c385_3 ⟨true, true, false, 50001⟩ :=
  ⟨collide_c384_2_c385_3, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, 10001⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, false, 50001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c384_3_c385_1 : Collide n_c384_3 n_c385_1 ⟨true, true, false, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 384 st. 3 only, one under čl. 385 st. 1 only): no
priority rule settles the collision. -/
theorem genuine_c384_3_c385_1 : GenuineConflictAt n_c384_3 n_c385_1 ⟨true, true, false, 50001⟩ :=
  ⟨collide_c384_3_c385_1, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, 50001⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c384_3_c385_2 : Collide n_c384_3 n_c385_2 ⟨true, true, false, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 384 st. 3 only, one under čl. 385 st. 2 only): no
priority rule settles the collision. -/
theorem genuine_c384_3_c385_2 : GenuineConflictAt n_c384_3 n_c385_2 ⟨true, true, false, 50001⟩ :=
  ⟨collide_c384_3_c385_2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, 50001⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, false, 10001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.FbihKz384
