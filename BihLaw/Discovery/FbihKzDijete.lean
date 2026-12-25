import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihKzDijete

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-kz-dijete.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Krivični zakon čl. 203, 210c, 210d, 222a: imprisonment for sexual intercourse with a child, by age, consent and relationship.

* act: Krivični zakon Federacije Bosne i Hercegovine, Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25; jurisdiction `fbih`, rank `law`;
  version: 36/03 with the amendments to 58/25 applied here (no official consolidated text).
* situation: A completed sexual intercourse, without force, with a child as victim, by the age of the child, consent and the relationship to the perpetrator.
* measures: dob djeteta (godina; čl. 210d st. 2: "s djetetom starijim od 15 godina").
* feature `nonconsent` (yes/no): bez pristanka (čl. 203 st. 1: "bez njezina pristanka").
* feature `trusted` (yes/no): srodnik ili osoba kojoj je dijete povjereno (čl. 210c st. 2: "srodnik po krvi u pravoj liniji do bilo kojeg stepena").
* feature `weakness` (yes/no): iskorištena nezrelost ili stanje nemoći (čl. 210d st. 2: "iskoristivši njegovu psihičku nezrelost ili lakomislenost ili stanje nemoći").
* feature `incest` (yes/no): krvni srodnik u pravoj liniji, brat ili sestra (čl. 222a st. 1: "s krvnim srodnikom u pravoj liniji ili s bratom ili sestrom").
* the search runs once per feature assignment (16, `assignments`), each a threshold grid.
* gap domain: every sexual intercourse or equal act with a child (čl. 2 st. 12: "Dijete je osoba koja nije navršila 18 godina života.").
* reading: Two different ranges are different outcomes (Outcomes.exact): the grid says only that the ranges differ. Whether a sentence exists that fits both (3–10 years fits 1–10 and 3–12) is read afterwards from the ranges, not searched.
* reading: The victim is a child (čl. 2 st. 12, under 18). The grid value 15 is the 15th birthday; every age after it, a day or two years, sorts as above 15 ('starijem od 15 godina'). Only the order against the threshold is used.
* reading: 'Trusted' joins the relatives and the persons entrusted with the child of čl. 210c st. 2 and čl. 210d st. 1; a blood relative in the direct line is always one, so assignments with 'incest' and not 'trusted' are only possible for a relationship no rule here turns on.
* reading: čl. 203 st. 7 says when consent is missing; abuse of a position over a dependent person and use of a state in which the victim could not refuse are such cases, so 'trusted' or 'weakness' may stand together with 'nonconsent'. They need not.
* not modelled (unsupported): čl. 210c st. 9, "ako razlika u dobi između osoba koje vrše spolni odnošaj ili s njim izjednačenu spolnu radnju nije veća od tri godine": a difference between two ages (a measure against a measure).
* not modelled (unsupported): čl. 210c st. 8, "Učinitelj koji je bio u otklonjivoj zabludi u odnosu na životnu dob djeteta": the perpetrator's mistake about the age, not the age.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihKzDijete

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Krivični zakon Federacije Bosne i Hercegovine (Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- bez pristanka (čl. 203 st. 1: "bez njezina pristanka") -/
  nonconsent : Bool
  /-- srodnik ili osoba kojoj je dijete povjereno (čl. 210c st. 2: "srodnik po krvi u pravoj liniji do bilo kojeg stepena") -/
  trusted : Bool
  /-- iskorištena nezrelost ili stanje nemoći (čl. 210d st. 2: "iskoristivši njegovu psihičku nezrelost ili lakomislenost ili stanje nemoći") -/
  weakness : Bool
  /-- krvni srodnik u pravoj liniji, brat ili sestra (čl. 222a st. 1: "s krvnim srodnikom u pravoj liniji ili s bratom ili sestrom") -/
  incest : Bool
  deriving DecidableEq, Repr

/-- nonconsent = false, trusted = false, weakness = false, incest = false -/
def a0 : Features := ⟨false, false, false, false⟩
/-- nonconsent = false, trusted = false, weakness = false, incest = true -/
def a1 : Features := ⟨false, false, false, true⟩
/-- nonconsent = false, trusted = false, weakness = true, incest = false -/
def a2 : Features := ⟨false, false, true, false⟩
/-- nonconsent = false, trusted = false, weakness = true, incest = true -/
def a3 : Features := ⟨false, false, true, true⟩
/-- nonconsent = false, trusted = true, weakness = false, incest = false -/
def a4 : Features := ⟨false, true, false, false⟩
/-- nonconsent = false, trusted = true, weakness = false, incest = true -/
def a5 : Features := ⟨false, true, false, true⟩
/-- nonconsent = false, trusted = true, weakness = true, incest = false -/
def a6 : Features := ⟨false, true, true, false⟩
/-- nonconsent = false, trusted = true, weakness = true, incest = true -/
def a7 : Features := ⟨false, true, true, true⟩
/-- nonconsent = true, trusted = false, weakness = false, incest = false -/
def a8 : Features := ⟨true, false, false, false⟩
/-- nonconsent = true, trusted = false, weakness = false, incest = true -/
def a9 : Features := ⟨true, false, false, true⟩
/-- nonconsent = true, trusted = false, weakness = true, incest = false -/
def a10 : Features := ⟨true, false, true, false⟩
/-- nonconsent = true, trusted = false, weakness = true, incest = true -/
def a11 : Features := ⟨true, false, true, true⟩
/-- nonconsent = true, trusted = true, weakness = false, incest = false -/
def a12 : Features := ⟨true, true, false, false⟩
/-- nonconsent = true, trusted = true, weakness = false, incest = true -/
def a13 : Features := ⟨true, true, false, true⟩
/-- nonconsent = true, trusted = true, weakness = true, incest = false -/
def a14 : Features := ⟨true, true, true, false⟩
/-- nonconsent = true, trusted = true, weakness = true, incest = true -/
def a15 : Features := ⟨true, true, true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15], fun f => by cases f with | mk x0 x1 x2 x3 => cases x0 <;> cases x1 <;> cases x2 <;> cases x3 <;> decide⟩

/-- the range of imprisonment laid down for the act. -/
inductive Outcome where
  /-- od jedne do pet godina -/
  | p1_5
  /-- od tri do 12 godina -/
  | p3_12
  /-- od jedne do deset godina -/
  | p1_10
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "dob djeteta", unit := "godina" }]

/-- čl. 203 st. 1, its own conditions: "Ko s drugom osobom bez njezina pristanka izvrši spolni odnošaj ili s njim izjednačenu spolnu radnju ili navede drugu osobu da bez svog pristanka s trećom osobom izvrši spolni odnošaj ili s njim izjednačenu spolnu radnju ili da bez svog pristanka nad samom sobom izvrši sa spolnim odnošajem izjednačenu spolnu radnju, kaznit će se kaznom zatvora od jedne do pet godina." -/
def c203_1 : FRule Features Outcome :=
  ⟨"čl. 203 st. 1", [⟨fun f => decide (f.nonconsent = true), .always⟩], Outcome.p1_5⟩
def g203_1 : FRule Features Outcome := c203_1
/-- čl. 203 st. 4, its own conditions: "Ko krivično djelo iz stava (1) ovog člana učini prema članu porodice ili bliskoj osobi ili prema osobi posebno ranjivoj zbog bolesti, zavisnosti, trudnoće, invaliditeta, teže tjelesne ili duševne smetnje ili prema djetetu starijem od 15 godina ili na osobito okrutan ili osobito ponižavajući način ili iz mržnje ili zajedno s jednim ili više učinitelja pri čemu je prema istoj osobi izvršeno više spolnih odnošaja ili s njim izjednačenih spolnih radnji ili uz upotrebu oružja ili opasnog oruđa ili ako je silovana osoba teško tjelesno ozlijeđena ili je ostala trudna, kaznit će se kaznom zatvora od tri do 12 godina." -/
def c203_4 : FRule Features Outcome :=
  ⟨"čl. 203 st. 4", [⟨fun f => decide (f.nonconsent = true), (.atom (.cmp 0 .gt 15 "godina"))⟩], Outcome.p3_12⟩
def g203_4 : FRule Features Outcome := c203_4
/-- čl. 210c st. 1, its own conditions: "Ko izvrši spolni odnošaj ili s njim izjednačenu spolnu radnju s djetetom mlađim od 15 godina ili ga navede da izvrši spolni odnošaj ili s njim izjednačenu spolnu radnju s trećom osobom ili da nad samim sobom izvrši sa spolnim odnošajem izjednačenu spolnu radnju, kaznit će se kaznom zatvora od jedne do deset godina." -/
def c210c_1 : FRule Features Outcome :=
  ⟨"čl. 210c st. 1", [⟨fun _ => true, (.atom (.cmp 0 .lt 15 "godina"))⟩], Outcome.p1_10⟩
def g210c_1 : FRule Features Outcome := c210c_1
/-- čl. 210c st. 2, its own conditions: "Ako djelo iz stava (1) ovog člana učini srodnik po krvi u pravoj liniji do bilo kojeg stepena, u pobočnoj liniji zaključno s četvrtim stepenom, očuh, maćeha, usvojitelj, staratelj, nastavnik, vaspitač, ljekar, vjerski službenik ili druga osoba kojoj je dijete povjereno radi učenja, vaspitanja, čuvanja, staranja ili njege, učinitelj će se kazniti kaznom zatvora od tri do 12 godina." -/
def c210c_2 : FRule Features Outcome :=
  ⟨"čl. 210c st. 2", [⟨fun f => decide (f.trusted = true), (.atom (.cmp 0 .lt 15 "godina"))⟩], Outcome.p3_12⟩
def g210c_2 : FRule Features Outcome := c210c_2
/-- čl. 210d st. 1, its own conditions: "Srodnik po krvi u pravoj liniji do bilo kojeg stepena, u pobočnoj liniji zaključno s četvrtim stepenom, očuh, maćeha, usvojitelj, staratelj, nastavnik, vaspitač, ljekar, vjerski službenik ili druga osoba koja izvrši obljubu ili s njom izjednačenu spolnu radnju s djetetom koje je navršilo 15 godina koje mu je povjereno na čuvanje, učenje, vaspitanje, staranje ili njegu ili ga navede da izvrši spolni odnošaj ili s njim izjednačenu spolnu radnju s trećom osobom ili da nad samim sobom izvrši sa spolnim odnošajem izjednačenu spolnu radnju, kaznit će se kaznom zatvora od jedne do deset godina." -/
def c210d_1 : FRule Features Outcome :=
  ⟨"čl. 210d st. 1", [⟨fun f => decide (f.trusted = true), (.atom (.cmp 0 .ge 15 "godina"))⟩], Outcome.p1_10⟩
def g210d_1 : FRule Features Outcome := c210d_1
/-- čl. 210d st. 2, its own conditions: "Kaznom iz stava (1) ovog člana kaznit će se i ko izvrši obljubu ili s njom izjednačenu spolnu radnju s djetetom starijim od 15 godina, iskoristivši njegovu psihičku nezrelost ili lakomislenost ili stanje nemoći ili ga navede da izvrši spolni odnošaj ili s njim izjednačenu spolnu radnju s trećom osobom ili da nad samim sobom izvrši sa spolnim odnošajem izjednačenu spolnu radnju." -/
def c210d_2 : FRule Features Outcome :=
  ⟨"čl. 210d st. 2", [⟨fun f => decide (f.weakness = true), (.atom (.cmp 0 .gt 15 "godina"))⟩], Outcome.p1_10⟩
def g210d_2 : FRule Features Outcome := c210d_2
/-- čl. 222a st. 2, its own conditions: "Ko djelo iz stava (1) ovog člana učini s djetetom, kaznit će se kaznom zatvora od jedne do deset godina." -/
def c222a_2 : FRule Features Outcome :=
  ⟨"čl. 222a st. 2", [⟨fun f => decide (f.incest = true), .always⟩], Outcome.p1_10⟩
def g222a_2 : FRule Features Outcome := c222a_2

def rules : List (FRule Features Outcome) :=
  [g203_1, g203_4, g210c_1, g210c_2, g210d_1, g210d_2, g222a_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every sexual intercourse or equal act with a child. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text, a2: no two rules give different outcomes for any value. -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) = .none := by decide

/-- Text, a3: no two rules give different outcomes for any value. -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) = .none := by decide

/-- Text, a4: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_4 : checkOverlaps (Text.schedule.at a4) =
    .found [([0], "čl. 210c st. 1", "čl. 210c st. 2"),
      ([0], "čl. 210c st. 2", "čl. 210c st. 1")] := by decide

/-- Text, a5: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_5 : checkOverlaps (Text.schedule.at a5) =
    .found [([0], "čl. 210c st. 1", "čl. 210c st. 2"),
      ([0], "čl. 210c st. 2", "čl. 210c st. 1"),
      ([0], "čl. 210c st. 2", "čl. 222a st. 2"),
      ([0], "čl. 222a st. 2", "čl. 210c st. 2")] := by decide

/-- Text, a6: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_6 : checkOverlaps (Text.schedule.at a6) =
    .found [([0], "čl. 210c st. 1", "čl. 210c st. 2"),
      ([0], "čl. 210c st. 2", "čl. 210c st. 1")] := by decide

/-- Text, a7: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_7 : checkOverlaps (Text.schedule.at a7) =
    .found [([0], "čl. 210c st. 1", "čl. 210c st. 2"),
      ([0], "čl. 210c st. 2", "čl. 210c st. 1"),
      ([0], "čl. 210c st. 2", "čl. 222a st. 2"),
      ([0], "čl. 222a st. 2", "čl. 210c st. 2")] := by decide

/-- Text, a8: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_8 : checkOverlaps (Text.schedule.at a8) =
    .found [([0], "čl. 203 st. 1", "čl. 210c st. 1"),
      ([0], "čl. 210c st. 1", "čl. 203 st. 1"),
      ([16], "čl. 203 st. 1", "čl. 203 st. 4"),
      ([16], "čl. 203 st. 4", "čl. 203 st. 1")] := by decide

/-- Text, a9: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_9 : checkOverlaps (Text.schedule.at a9) =
    .found [([0], "čl. 203 st. 1", "čl. 210c st. 1"),
      ([0], "čl. 203 st. 1", "čl. 222a st. 2"),
      ([0], "čl. 210c st. 1", "čl. 203 st. 1"),
      ([0], "čl. 222a st. 2", "čl. 203 st. 1"),
      ([16], "čl. 203 st. 1", "čl. 203 st. 4"),
      ([16], "čl. 203 st. 1", "čl. 222a st. 2"),
      ([16], "čl. 203 st. 4", "čl. 203 st. 1"),
      ([16], "čl. 203 st. 4", "čl. 222a st. 2"),
      ([16], "čl. 222a st. 2", "čl. 203 st. 1"),
      ([16], "čl. 222a st. 2", "čl. 203 st. 4"),
      ([15], "čl. 203 st. 1", "čl. 222a st. 2"),
      ([15], "čl. 222a st. 2", "čl. 203 st. 1")] := by decide

/-- Text, a10: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_10 : checkOverlaps (Text.schedule.at a10) =
    .found [([0], "čl. 203 st. 1", "čl. 210c st. 1"),
      ([0], "čl. 210c st. 1", "čl. 203 st. 1"),
      ([16], "čl. 203 st. 1", "čl. 203 st. 4"),
      ([16], "čl. 203 st. 1", "čl. 210d st. 2"),
      ([16], "čl. 203 st. 4", "čl. 203 st. 1"),
      ([16], "čl. 203 st. 4", "čl. 210d st. 2"),
      ([16], "čl. 210d st. 2", "čl. 203 st. 1"),
      ([16], "čl. 210d st. 2", "čl. 203 st. 4")] := by decide

/-- Text, a11: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_11 : checkOverlaps (Text.schedule.at a11) =
    .found [([0], "čl. 203 st. 1", "čl. 210c st. 1"),
      ([0], "čl. 203 st. 1", "čl. 222a st. 2"),
      ([0], "čl. 210c st. 1", "čl. 203 st. 1"),
      ([0], "čl. 222a st. 2", "čl. 203 st. 1"),
      ([15], "čl. 203 st. 1", "čl. 222a st. 2"),
      ([15], "čl. 222a st. 2", "čl. 203 st. 1"),
      ([16], "čl. 203 st. 1", "čl. 203 st. 4"),
      ([16], "čl. 203 st. 1", "čl. 210d st. 2"),
      ([16], "čl. 203 st. 1", "čl. 222a st. 2"),
      ([16], "čl. 203 st. 4", "čl. 203 st. 1"),
      ([16], "čl. 203 st. 4", "čl. 210d st. 2"),
      ([16], "čl. 203 st. 4", "čl. 222a st. 2"),
      ([16], "čl. 210d st. 2", "čl. 203 st. 1"),
      ([16], "čl. 210d st. 2", "čl. 203 st. 4"),
      ([16], "čl. 222a st. 2", "čl. 203 st. 1"),
      ([16], "čl. 222a st. 2", "čl. 203 st. 4")] := by decide

/-- Text, a12: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_12 : checkOverlaps (Text.schedule.at a12) =
    .found [([0], "čl. 203 st. 1", "čl. 210c st. 1"),
      ([0], "čl. 203 st. 1", "čl. 210c st. 2"),
      ([0], "čl. 210c st. 1", "čl. 203 st. 1"),
      ([0], "čl. 210c st. 1", "čl. 210c st. 2"),
      ([0], "čl. 210c st. 2", "čl. 203 st. 1"),
      ([0], "čl. 210c st. 2", "čl. 210c st. 1"),
      ([16], "čl. 203 st. 1", "čl. 203 st. 4"),
      ([16], "čl. 203 st. 1", "čl. 210d st. 1"),
      ([16], "čl. 203 st. 4", "čl. 203 st. 1"),
      ([16], "čl. 203 st. 4", "čl. 210d st. 1"),
      ([16], "čl. 210d st. 1", "čl. 203 st. 1"),
      ([16], "čl. 210d st. 1", "čl. 203 st. 4"),
      ([15], "čl. 203 st. 1", "čl. 210d st. 1"),
      ([15], "čl. 210d st. 1", "čl. 203 st. 1")] := by decide

/-- Text, a13: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_13 : checkOverlaps (Text.schedule.at a13) =
    .found [([0], "čl. 203 st. 1", "čl. 210c st. 1"),
      ([0], "čl. 203 st. 1", "čl. 210c st. 2"),
      ([0], "čl. 203 st. 1", "čl. 222a st. 2"),
      ([0], "čl. 210c st. 1", "čl. 203 st. 1"),
      ([0], "čl. 210c st. 1", "čl. 210c st. 2"),
      ([0], "čl. 210c st. 2", "čl. 203 st. 1"),
      ([0], "čl. 210c st. 2", "čl. 210c st. 1"),
      ([0], "čl. 210c st. 2", "čl. 222a st. 2"),
      ([0], "čl. 222a st. 2", "čl. 203 st. 1"),
      ([0], "čl. 222a st. 2", "čl. 210c st. 2"),
      ([16], "čl. 203 st. 1", "čl. 203 st. 4"),
      ([16], "čl. 203 st. 1", "čl. 210d st. 1"),
      ([16], "čl. 203 st. 1", "čl. 222a st. 2"),
      ([16], "čl. 203 st. 4", "čl. 203 st. 1"),
      ([16], "čl. 203 st. 4", "čl. 210d st. 1"),
      ([16], "čl. 203 st. 4", "čl. 222a st. 2"),
      ([16], "čl. 210d st. 1", "čl. 203 st. 1"),
      ([16], "čl. 210d st. 1", "čl. 203 st. 4"),
      ([16], "čl. 222a st. 2", "čl. 203 st. 1"),
      ([16], "čl. 222a st. 2", "čl. 203 st. 4"),
      ([15], "čl. 203 st. 1", "čl. 210d st. 1"),
      ([15], "čl. 203 st. 1", "čl. 222a st. 2"),
      ([15], "čl. 210d st. 1", "čl. 203 st. 1"),
      ([15], "čl. 222a st. 2", "čl. 203 st. 1")] := by decide

/-- Text, a14: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_14 : checkOverlaps (Text.schedule.at a14) =
    .found [([0], "čl. 203 st. 1", "čl. 210c st. 1"),
      ([0], "čl. 203 st. 1", "čl. 210c st. 2"),
      ([0], "čl. 210c st. 1", "čl. 203 st. 1"),
      ([0], "čl. 210c st. 1", "čl. 210c st. 2"),
      ([0], "čl. 210c st. 2", "čl. 203 st. 1"),
      ([0], "čl. 210c st. 2", "čl. 210c st. 1"),
      ([15], "čl. 203 st. 1", "čl. 210d st. 1"),
      ([15], "čl. 210d st. 1", "čl. 203 st. 1"),
      ([16], "čl. 203 st. 1", "čl. 203 st. 4"),
      ([16], "čl. 203 st. 1", "čl. 210d st. 1"),
      ([16], "čl. 203 st. 1", "čl. 210d st. 2"),
      ([16], "čl. 203 st. 4", "čl. 203 st. 1"),
      ([16], "čl. 203 st. 4", "čl. 210d st. 1"),
      ([16], "čl. 203 st. 4", "čl. 210d st. 2"),
      ([16], "čl. 210d st. 1", "čl. 203 st. 1"),
      ([16], "čl. 210d st. 1", "čl. 203 st. 4"),
      ([16], "čl. 210d st. 2", "čl. 203 st. 1"),
      ([16], "čl. 210d st. 2", "čl. 203 st. 4")] := by decide

/-- Text, a15: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_15 : checkOverlaps (Text.schedule.at a15) =
    .found [([0], "čl. 203 st. 1", "čl. 210c st. 1"),
      ([0], "čl. 203 st. 1", "čl. 210c st. 2"),
      ([0], "čl. 203 st. 1", "čl. 222a st. 2"),
      ([0], "čl. 210c st. 1", "čl. 203 st. 1"),
      ([0], "čl. 210c st. 1", "čl. 210c st. 2"),
      ([0], "čl. 210c st. 2", "čl. 203 st. 1"),
      ([0], "čl. 210c st. 2", "čl. 210c st. 1"),
      ([0], "čl. 210c st. 2", "čl. 222a st. 2"),
      ([0], "čl. 222a st. 2", "čl. 203 st. 1"),
      ([0], "čl. 222a st. 2", "čl. 210c st. 2"),
      ([15], "čl. 203 st. 1", "čl. 210d st. 1"),
      ([15], "čl. 203 st. 1", "čl. 222a st. 2"),
      ([15], "čl. 210d st. 1", "čl. 203 st. 1"),
      ([15], "čl. 222a st. 2", "čl. 203 st. 1"),
      ([16], "čl. 203 st. 1", "čl. 203 st. 4"),
      ([16], "čl. 203 st. 1", "čl. 210d st. 1"),
      ([16], "čl. 203 st. 1", "čl. 210d st. 2"),
      ([16], "čl. 203 st. 1", "čl. 222a st. 2"),
      ([16], "čl. 203 st. 4", "čl. 203 st. 1"),
      ([16], "čl. 203 st. 4", "čl. 210d st. 1"),
      ([16], "čl. 203 st. 4", "čl. 210d st. 2"),
      ([16], "čl. 203 st. 4", "čl. 222a st. 2"),
      ([16], "čl. 210d st. 1", "čl. 203 st. 1"),
      ([16], "čl. 210d st. 1", "čl. 203 st. 4"),
      ([16], "čl. 210d st. 2", "čl. 203 st. 1"),
      ([16], "čl. 210d st. 2", "čl. 203 st. 4"),
      ([16], "čl. 222a st. 2", "čl. 203 st. 1"),
      ([16], "čl. 222a st. 2", "čl. 203 st. 4")] := by decide

/-- Text, a0: values of the domain with no outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .found [[15]] := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text, a2: values of the domain with no outcome. -/
theorem text_gaps_2 : checkGaps (Text.schedule.at a2) Text.domain = .found [[15]] := by decide

/-- Text, a3: every value of the domain has an outcome. -/
theorem text_gaps_3 : checkGaps (Text.schedule.at a3) Text.domain = .none := by decide

/-- Text, a4: every value of the domain has an outcome. -/
theorem text_gaps_4 : checkGaps (Text.schedule.at a4) Text.domain = .none := by decide

/-- Text, a5: every value of the domain has an outcome. -/
theorem text_gaps_5 : checkGaps (Text.schedule.at a5) Text.domain = .none := by decide

/-- Text, a6: every value of the domain has an outcome. -/
theorem text_gaps_6 : checkGaps (Text.schedule.at a6) Text.domain = .none := by decide

/-- Text, a7: every value of the domain has an outcome. -/
theorem text_gaps_7 : checkGaps (Text.schedule.at a7) Text.domain = .none := by decide

/-- Text, a8: every value of the domain has an outcome. -/
theorem text_gaps_8 : checkGaps (Text.schedule.at a8) Text.domain = .none := by decide

/-- Text, a9: every value of the domain has an outcome. -/
theorem text_gaps_9 : checkGaps (Text.schedule.at a9) Text.domain = .none := by decide

/-- Text, a10: every value of the domain has an outcome. -/
theorem text_gaps_10 : checkGaps (Text.schedule.at a10) Text.domain = .none := by decide

/-- Text, a11: every value of the domain has an outcome. -/
theorem text_gaps_11 : checkGaps (Text.schedule.at a11) Text.domain = .none := by decide

/-- Text, a12: every value of the domain has an outcome. -/
theorem text_gaps_12 : checkGaps (Text.schedule.at a12) Text.domain = .none := by decide

/-- Text, a13: every value of the domain has an outcome. -/
theorem text_gaps_13 : checkGaps (Text.schedule.at a13) Text.domain = .none := by decide

/-- Text, a14: every value of the domain has an outcome. -/
theorem text_gaps_14 : checkGaps (Text.schedule.at a14) Text.domain = .none := by decide

/-- Text, a15: every value of the domain has an outcome. -/
theorem text_gaps_15 : checkGaps (Text.schedule.at a15) Text.domain = .none := by decide

theorem text_reach_c203_1 : Text.g203_1.Holds a8 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g203_1.cond a8) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c203_4 : Text.g203_4.Holds a8 (Logic.vecFun [16]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g203_4.cond a8) = .found [[16]] by decide)
    (List.Mem.head _)

theorem text_reach_c210c_1 : Text.g210c_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g210c_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c210c_2 : Text.g210c_2.Holds a4 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g210c_2.cond a4) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c210d_1 : Text.g210d_1.Holds a4 (Logic.vecFun [15]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g210d_1.cond a4) = .found [[15]] by decide)
    (List.Mem.head _)

theorem text_reach_c210d_2 : Text.g210d_2.Holds a2 (Logic.vecFun [16]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g210d_2.cond a2) = .found [[16]] by decide)
    (List.Mem.head _)

theorem text_reach_c222a_2 : Text.g222a_2.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g222a_2.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A completed sexual intercourse, without force, with a child as victim, by the age of the child, consent and the relationship to the perpetrator. -/
structure ChildVictim where
  /-- bez pristanka -/
  nonconsent : Bool
  /-- srodnik ili osoba kojoj je dijete povjereno -/
  trusted : Bool
  /-- iskorištena nezrelost ili stanje nemoći -/
  weakness : Bool
  /-- krvni srodnik u pravoj liniji, brat ili sestra -/
  incest : Bool
  /-- dob djeteta, in godina -/
  age : Nat
  deriving DecidableEq, Repr

/-- The measures of a `ChildVictim`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading ChildVictim where
  measures := Text.measures
  read s _ := s.age
  build x := ⟨false, false, false, false, x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `ChildVictim`. -/
def feat (s : ChildVictim) : Features := ⟨s.nonconsent, s.trusted, s.weakness, s.incest⟩

/-- čl. 210c st. 1, a duty with no exception written elsewhere. -/
abbrev n_c210c_1 : Norm ChildVictim Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 210c st. 1") Text.c210c_1 []

/-- čl. 210c st. 2, a duty with no exception written elsewhere. -/
abbrev n_c210c_2 : Norm ChildVictim Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 210c st. 2") Text.c210c_2 []

/-- čl. 222a st. 2, a duty with no exception written elsewhere. -/
abbrev n_c222a_2 : Norm ChildVictim Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 222a st. 2") Text.c222a_2 []

/-- čl. 203 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c203_1 : Norm ChildVictim Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 203 st. 1") Text.c203_1 []

/-- čl. 203 st. 4, a duty with no exception written elsewhere. -/
abbrev n_c203_4 : Norm ChildVictim Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 203 st. 4") Text.c203_4 []

/-- čl. 210d st. 2, a duty with no exception written elsewhere. -/
abbrev n_c210d_2 : Norm ChildVictim Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 210d st. 2") Text.c210d_2 []

/-- čl. 210d st. 1, a duty with no exception written elsewhere. -/
abbrev n_c210d_1 : Norm ChildVictim Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 210d st. 1") Text.c210d_1 []

theorem collide_c210c_1_c210c_2 : Collide n_c210c_1 n_c210c_2 ⟨false, true, false, false, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 210c st. 2 is strictly narrower than čl. 210c st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c210c_1_c210c_2 : Settled n_c210c_2 n_c210c_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, false, false, false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c210c_1_c210c_2 : ¬ GenuineConflict n_c210c_1 n_c210c_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c210c_1_c210c_2)

theorem collide_c210c_2_c222a_2 : Collide n_c210c_2 n_c222a_2 ⟨false, true, false, true, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 210c st. 2 only, one under čl. 222a st. 2 only): no
priority rule settles the collision. -/
theorem genuine_c210c_2_c222a_2 : GenuineConflictAt n_c210c_2 n_c222a_2 ⟨false, true, false, true, 0⟩ :=
  ⟨collide_c210c_2_c222a_2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, true, false, false, 0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, false, true, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c203_1_c210c_1 : Collide n_c203_1 n_c210c_1 ⟨true, false, false, false, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 203 st. 1 only, one under čl. 210c st. 1 only): no
priority rule settles the collision. -/
theorem genuine_c203_1_c210c_1 : GenuineConflictAt n_c203_1 n_c210c_1 ⟨true, false, false, false, 0⟩ :=
  ⟨collide_c203_1_c210c_1, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, false, 15⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, false, false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c203_1_c203_4 : Collide n_c203_1 n_c203_4 ⟨true, false, false, false, 16⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 203 st. 4 is strictly narrower than čl. 203 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c203_1_c203_4 : Settled n_c203_4 n_c203_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨true, false, false, false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c203_1_c203_4 : ¬ GenuineConflict n_c203_1 n_c203_4 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c203_1_c203_4)

theorem collide_c203_1_c222a_2 : Collide n_c203_1 n_c222a_2 ⟨true, false, false, true, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 203 st. 1 only, one under čl. 222a st. 2 only): no
priority rule settles the collision. -/
theorem genuine_c203_1_c222a_2 : GenuineConflictAt n_c203_1 n_c222a_2 ⟨true, false, false, true, 0⟩ :=
  ⟨collide_c203_1_c222a_2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, false, 0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, false, true, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c203_4_c222a_2 : Collide n_c203_4 n_c222a_2 ⟨true, false, false, true, 16⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 203 st. 4 only, one under čl. 222a st. 2 only): no
priority rule settles the collision. -/
theorem genuine_c203_4_c222a_2 : GenuineConflictAt n_c203_4 n_c222a_2 ⟨true, false, false, true, 16⟩ :=
  ⟨collide_c203_4_c222a_2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, false, 16⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, false, true, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c203_1_c210d_2 : Collide n_c203_1 n_c210d_2 ⟨true, false, true, false, 16⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 203 st. 1 only, one under čl. 210d st. 2 only): no
priority rule settles the collision. -/
theorem genuine_c203_1_c210d_2 : GenuineConflictAt n_c203_1 n_c210d_2 ⟨true, false, true, false, 16⟩ :=
  ⟨collide_c203_1_c210d_2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, false, 0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, true, false, 16⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c203_4_c210d_2 : Collide n_c203_4 n_c210d_2 ⟨true, false, true, false, 16⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 203 st. 4 only, one under čl. 210d st. 2 only): no
priority rule settles the collision. -/
theorem genuine_c203_4_c210d_2 : GenuineConflictAt n_c203_4 n_c210d_2 ⟨true, false, true, false, 16⟩ :=
  ⟨collide_c203_4_c210d_2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, false, 16⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, true, false, 16⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c203_1_c210c_2 : Collide n_c203_1 n_c210c_2 ⟨true, true, false, false, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 203 st. 1 only, one under čl. 210c st. 2 only): no
priority rule settles the collision. -/
theorem genuine_c203_1_c210c_2 : GenuineConflictAt n_c203_1 n_c210c_2 ⟨true, true, false, false, 0⟩ :=
  ⟨collide_c203_1_c210c_2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, false, 0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, false, false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c203_1_c210d_1 : Collide n_c203_1 n_c210d_1 ⟨true, true, false, false, 16⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 203 st. 1 only, one under čl. 210d st. 1 only): no
priority rule settles the collision. -/
theorem genuine_c203_1_c210d_1 : GenuineConflictAt n_c203_1 n_c210d_1 ⟨true, true, false, false, 16⟩ :=
  ⟨collide_c203_1_c210d_1, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, false, 0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, false, false, 15⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c203_4_c210d_1 : Collide n_c203_4 n_c210d_1 ⟨true, true, false, false, 16⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 203 st. 4 only, one under čl. 210d st. 1 only): no
priority rule settles the collision. -/
theorem genuine_c203_4_c210d_1 : GenuineConflictAt n_c203_4 n_c210d_1 ⟨true, true, false, false, 16⟩ :=
  ⟨collide_c203_4_c210d_1, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, false, 16⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, false, false, 15⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.FbihKzDijete
