import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BrckoKzDijete

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/brcko-kz-dijete.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Brčko Krivični zakon čl. 200, 207d, 207e, 218a: imprisonment for sexual intercourse with a child, by age, consent, force and relationship.

* act: Krivični zakon Brčko distrikta Bosne i Hercegovine, Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24; jurisdiction `brcko`, rank `law`;
  version: 19/20 (consolidated by the Assembly's Legislative Commission) with 3/24 and 14/24 applied here.
* situation: One sexual intercourse or equal act with a child, by the age of the child, the consent, the force and the relationship.
* measures: dob djeteta (godina; čl. 207d st. 1: "s djetetom mlađim od 15 godina").
* feature `nonconsent` (yes/no): bez pristanka (čl. 200 st. 1) (čl. 200 st. 1: "bez njegovog pristanka").
* feature `force` (yes/no): sila ili prijetnja (čl. 200 st. 2, čl. 207d st. 3) (čl. 200 st. 2: "upotrebom sile ili prijetnje").
* feature `trusted` (yes/no): srodnik ili lice kojem je dijete povjereno (čl. 207d st. 2, čl. 207e st. 1) (čl. 207d st. 2: "srodnik po krvi u pravoj liniji").
* feature `incest` (yes/no): krvni srodnik u pravoj liniji, brat ili sestra (čl. 218a) (čl. 218a: "s krvnim srodnikom u pravoj liniji ili s bratom ili sestrom").
* the search runs once per feature assignment (16, `assignments`), each a threshold grid.
* gap domain: every sexual intercourse or equal act with a child (čl. 2 st. 13: "Dijete je lice koje nije navršilo 18 godina života.").
* reading: Two different ranges are different outcomes (Outcomes.exact): the grid says only that the ranges differ. Whether a sentence exists that fits both (3–10 years fits 1–10 and 3–12) is read afterwards from the ranges, not searched.
* reading: The victim is a child (čl. 2 st. 13, under 18). The grid value 15 is the 15th birthday; every age after it sorts as above 15 ('starijem od 15 godina').
* reading: 'Trusted' joins the relatives and the persons entrusted with the child of čl. 207d st. 2 and čl. 207e st. 1.
* reading: čl. 200 st. 3 takes the acts of st. 1 (no consent) and st. 2 (force); the rule carries the first, since force excludes consent. Its other circumstances (cruelty, hatred, grave injury, several perpetrators) are read by hand.
* reading: čl. 207e st. 2 (weakness) has its range by reference to st. 1 and prints none, so it is read by hand.
* reading: 'Prijetnja' in čl. 207d st. 3 is wider than the threat to life or body of čl. 200 st. 2; the feature is the force both name.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BrckoKzDijete

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Krivični zakon Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24). -/
def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Krivični zakon Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- bez pristanka (čl. 200 st. 1) (čl. 200 st. 1: "bez njegovog pristanka") -/
  nonconsent : Bool
  /-- sila ili prijetnja (čl. 200 st. 2, čl. 207d st. 3) (čl. 200 st. 2: "upotrebom sile ili prijetnje") -/
  force : Bool
  /-- srodnik ili lice kojem je dijete povjereno (čl. 207d st. 2, čl. 207e st. 1) (čl. 207d st. 2: "srodnik po krvi u pravoj liniji") -/
  trusted : Bool
  /-- krvni srodnik u pravoj liniji, brat ili sestra (čl. 218a) (čl. 218a: "s krvnim srodnikom u pravoj liniji ili s bratom ili sestrom") -/
  incest : Bool
  deriving DecidableEq, Repr

/-- nonconsent = false, force = false, trusted = false, incest = false -/
def a0 : Features := ⟨false, false, false, false⟩
/-- nonconsent = false, force = false, trusted = false, incest = true -/
def a1 : Features := ⟨false, false, false, true⟩
/-- nonconsent = false, force = false, trusted = true, incest = false -/
def a2 : Features := ⟨false, false, true, false⟩
/-- nonconsent = false, force = false, trusted = true, incest = true -/
def a3 : Features := ⟨false, false, true, true⟩
/-- nonconsent = false, force = true, trusted = false, incest = false -/
def a4 : Features := ⟨false, true, false, false⟩
/-- nonconsent = false, force = true, trusted = false, incest = true -/
def a5 : Features := ⟨false, true, false, true⟩
/-- nonconsent = false, force = true, trusted = true, incest = false -/
def a6 : Features := ⟨false, true, true, false⟩
/-- nonconsent = false, force = true, trusted = true, incest = true -/
def a7 : Features := ⟨false, true, true, true⟩
/-- nonconsent = true, force = false, trusted = false, incest = false -/
def a8 : Features := ⟨true, false, false, false⟩
/-- nonconsent = true, force = false, trusted = false, incest = true -/
def a9 : Features := ⟨true, false, false, true⟩
/-- nonconsent = true, force = false, trusted = true, incest = false -/
def a10 : Features := ⟨true, false, true, false⟩
/-- nonconsent = true, force = false, trusted = true, incest = true -/
def a11 : Features := ⟨true, false, true, true⟩
/-- nonconsent = true, force = true, trusted = false, incest = false -/
def a12 : Features := ⟨true, true, false, false⟩
/-- nonconsent = true, force = true, trusted = false, incest = true -/
def a13 : Features := ⟨true, true, false, true⟩
/-- nonconsent = true, force = true, trusted = true, incest = false -/
def a14 : Features := ⟨true, true, true, false⟩
/-- nonconsent = true, force = true, trusted = true, incest = true -/
def a15 : Features := ⟨true, true, true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15], fun f => by cases f with | mk x0 x1 x2 x3 => cases x0 <;> cases x1 <;> cases x2 <;> cases x3 <;> decide⟩

/-- the range of imprisonment laid down for the act. -/
inductive Outcome where
  /-- kaznom zatvora od jedne do osam godina -/
  | p1_8
  /-- kaznom zatvora od tri do deset godina -/
  | p3_10
  /-- kaznom zatvora od pet do 15 godina -/
  | p5_15
  /-- kaznom zatvora od jedne do deset godina -/
  | p1_10
  /-- kaznom zatvora od tri do 12 godina -/
  | p3_12
  /-- kaznom zatvora najmanje tri godine -/
  | p3
  /-- kaznom zatvora od šest mjeseci do pet godina -/
  | p6m_5
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "dob djeteta", unit := "godina" }]

/-- čl. 200 st. 1, its own conditions: "Ko s drugim licem bez njegovog pristanka učini spolni odnos ili s njim izjednačenu spolnu radnju ili navede drugo lice da bez svog pristanka s trećim licem učini spolni odnos ili s njim izjednačenu spolnu radnju, kaznit će se kaznom zatvora od jedne do osam godina." -/
def c200_1 : FRule Features Outcome :=
  ⟨"čl. 200 st. 1", [⟨fun f => decide (f.nonconsent = true), .always⟩], Outcome.p1_8⟩
def g200_1 : FRule Features Outcome := c200_1
/-- čl. 200 st. 2, its own conditions: "Ko drugo lice upotrebom sile ili prijetnje da će neposredno napasti na njegov život ili tijelo ili na život ili tijelo njemu bliskog lica prisili na spolni odnos ili s njim izjednačenu spolnu radnju, kaznit će se kaznom zatvora od tri do deset godina." -/
def c200_2 : FRule Features Outcome :=
  ⟨"čl. 200 st. 2", [⟨fun f => decide (f.force = true), .always⟩], Outcome.p3_10⟩
def g200_2 : FRule Features Outcome := c200_2
/-- čl. 200 st. 3, its own conditions: "Ko krivično djelo iz stavova 1 i 2 ovoga člana učini prema članu porodice ili prema djetetu starijem od 15 godina, na naročito svirep ili naročito ponižavajući način, ili iz mržnje, ili je silovano lice teško tjelesno povrijeđeno, ili mu je teško narušeno zdravlje, ili je silovano žensko lice ostalo trudno, ili ako je istom prilikom prema istoj žrtvi učinjeno više spolnih odnosa ili s njim izjednačenih spolnih radnji od više učinilaca, kaznit će se kaznom zatvora od pet do 15 godina." -/
def c200_3 : FRule Features Outcome :=
  ⟨"čl. 200 st. 3", [⟨fun f => decide (f.nonconsent = true), (.atom (.cmp 0 .gt 15 "godina"))⟩], Outcome.p5_15⟩
def g200_3 : FRule Features Outcome := c200_3
/-- čl. 207d st. 1, its own conditions: "Ko učini spolni odnos ili s njim izjednačenu spolnu radnju s djetetom mlađim od 15 godina ili ga navede da učini spolni odnos ili s njim izjednačenu spolnu radnju s trećim licem, kaznit će se kaznom zatvora od jedne do deset godina." -/
def c207d_1 : FRule Features Outcome :=
  ⟨"čl. 207d st. 1", [⟨fun _ => true, (.atom (.cmp 0 .lt 15 "godina"))⟩], Outcome.p1_10⟩
def g207d_1 : FRule Features Outcome := c207d_1
/-- čl. 207d st. 2, its own conditions: "Ako djelo iz stava 1 ovoga člana učini srodnik po krvi u pravoj liniji do bilo kojeg stepena, u pobočnoj liniji zaključno s četvrtim stepenom, očuh, maćeha, usvojilac, staratelj, nastavnik, vaspitač, ljekar, vjerski službenik ili drugo lice kojem je dijete povjereno radi učenja, vaspitanja, čuvanja, staranja ili njege, učinilac će se kazniti kaznom zatvora od tri do 12 godina." -/
def c207d_2 : FRule Features Outcome :=
  ⟨"čl. 207d st. 2", [⟨fun f => decide (f.trusted = true), (.atom (.cmp 0 .lt 15 "godina"))⟩], Outcome.p3_12⟩
def g207d_2 : FRule Features Outcome := c207d_2
/-- čl. 207d st. 3, its own conditions: "Ako je djelo iz stava 1 ovoga člana učinjeno upotrebom sile ili prijetnje ili iskorištavanjem duševne poremećenosti ili nemoćnog stanja djeteta ili na naročito svirep ili ponižavajući način ili od strane više lica ili je usljed djela nastupila teška tjelesna povreda, teško narušenje zdravlja ili trudnoća lica prema kojoj je djelo učinjeno, učinilac će se kazniti kaznom zatvora najmanje tri godine." -/
def c207d_3 : FRule Features Outcome :=
  ⟨"čl. 207d st. 3", [⟨fun f => decide (f.force = true), (.atom (.cmp 0 .lt 15 "godina"))⟩], Outcome.p3⟩
def g207d_3 : FRule Features Outcome := c207d_3
/-- čl. 207e st. 1, its own conditions: "Srodnik po krvi u pravoj liniji do bilo kojeg stepena, u pobočnoj liniji zaključno s četvrtim stepenom, očuh, maćeha, usvojilac, staratelj, nastavnik, vaspitač, ljekar, vjerski službenik ili drugo lice koja učini obljubu ili s njom izjednačenu spolnu radnju s djetetom koje je navršilo 15 godina koje mu je povjereno na čuvanje, učenje, vaspitanje, staranje ili njegu ili ga navede da učini spolni odnos ili s njim izjednačenu spolnu radnju s trećim licem, kaznit će se kaznom zatvora od jedne do deset godina." -/
def c207e_1 : FRule Features Outcome :=
  ⟨"čl. 207e st. 1", [⟨fun f => decide (f.trusted = true), (.atom (.cmp 0 .ge 15 "godina"))⟩], Outcome.p1_10⟩
def g207e_1 : FRule Features Outcome := c207e_1
/-- čl. 218a, its own conditions: "Ko učini spolni odnos ili s njim izjednačenu spolnu radnju s krvnim srodnikom u pravoj liniji ili s bratom ili sestrom, kaznit će se kaznom zatvora od šest mjeseci do pet godina." -/
def c218a : FRule Features Outcome :=
  ⟨"čl. 218a", [⟨fun f => decide (f.incest = true), .always⟩], Outcome.p6m_5⟩
def g218a : FRule Features Outcome := c218a

def rules : List (FRule Features Outcome) :=
  [g200_1, g200_2, g200_3, g207d_1, g207d_2, g207d_3, g207e_1, g218a]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every sexual intercourse or equal act with a child. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([0], "čl. 207d st. 1", "čl. 218a"),
      ([0], "čl. 218a", "čl. 207d st. 1")] := by decide

/-- Text, a2: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) =
    .found [([0], "čl. 207d st. 1", "čl. 207d st. 2"),
      ([0], "čl. 207d st. 2", "čl. 207d st. 1")] := by decide

/-- Text, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) =
    .found [([0], "čl. 207d st. 1", "čl. 207d st. 2"),
      ([0], "čl. 207d st. 1", "čl. 218a"),
      ([0], "čl. 207d st. 2", "čl. 207d st. 1"),
      ([0], "čl. 207d st. 2", "čl. 218a"),
      ([0], "čl. 218a", "čl. 207d st. 1"),
      ([0], "čl. 218a", "čl. 207d st. 2"),
      ([15], "čl. 207e st. 1", "čl. 218a"),
      ([15], "čl. 218a", "čl. 207e st. 1")] := by decide

/-- Text, a4: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_4 : checkOverlaps (Text.schedule.at a4) =
    .found [([0], "čl. 200 st. 2", "čl. 207d st. 1"),
      ([0], "čl. 200 st. 2", "čl. 207d st. 3"),
      ([0], "čl. 207d st. 1", "čl. 200 st. 2"),
      ([0], "čl. 207d st. 1", "čl. 207d st. 3"),
      ([0], "čl. 207d st. 3", "čl. 200 st. 2"),
      ([0], "čl. 207d st. 3", "čl. 207d st. 1")] := by decide

/-- Text, a5: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_5 : checkOverlaps (Text.schedule.at a5) =
    .found [([0], "čl. 200 st. 2", "čl. 207d st. 1"),
      ([0], "čl. 200 st. 2", "čl. 207d st. 3"),
      ([0], "čl. 200 st. 2", "čl. 218a"),
      ([0], "čl. 207d st. 1", "čl. 200 st. 2"),
      ([0], "čl. 207d st. 1", "čl. 207d st. 3"),
      ([0], "čl. 207d st. 1", "čl. 218a"),
      ([0], "čl. 207d st. 3", "čl. 200 st. 2"),
      ([0], "čl. 207d st. 3", "čl. 207d st. 1"),
      ([0], "čl. 207d st. 3", "čl. 218a"),
      ([0], "čl. 218a", "čl. 200 st. 2"),
      ([0], "čl. 218a", "čl. 207d st. 1"),
      ([0], "čl. 218a", "čl. 207d st. 3"),
      ([15], "čl. 200 st. 2", "čl. 218a"),
      ([15], "čl. 218a", "čl. 200 st. 2")] := by decide

/-- Text, a6: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_6 : checkOverlaps (Text.schedule.at a6) =
    .found [([0], "čl. 200 st. 2", "čl. 207d st. 1"),
      ([0], "čl. 200 st. 2", "čl. 207d st. 2"),
      ([0], "čl. 200 st. 2", "čl. 207d st. 3"),
      ([0], "čl. 207d st. 1", "čl. 200 st. 2"),
      ([0], "čl. 207d st. 1", "čl. 207d st. 2"),
      ([0], "čl. 207d st. 1", "čl. 207d st. 3"),
      ([0], "čl. 207d st. 2", "čl. 200 st. 2"),
      ([0], "čl. 207d st. 2", "čl. 207d st. 1"),
      ([0], "čl. 207d st. 2", "čl. 207d st. 3"),
      ([0], "čl. 207d st. 3", "čl. 200 st. 2"),
      ([0], "čl. 207d st. 3", "čl. 207d st. 1"),
      ([0], "čl. 207d st. 3", "čl. 207d st. 2"),
      ([15], "čl. 200 st. 2", "čl. 207e st. 1"),
      ([15], "čl. 207e st. 1", "čl. 200 st. 2")] := by decide

/-- Text, a7: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_7 : checkOverlaps (Text.schedule.at a7) =
    .found [([0], "čl. 200 st. 2", "čl. 207d st. 1"),
      ([0], "čl. 200 st. 2", "čl. 207d st. 2"),
      ([0], "čl. 200 st. 2", "čl. 207d st. 3"),
      ([0], "čl. 200 st. 2", "čl. 218a"),
      ([0], "čl. 207d st. 1", "čl. 200 st. 2"),
      ([0], "čl. 207d st. 1", "čl. 207d st. 2"),
      ([0], "čl. 207d st. 1", "čl. 207d st. 3"),
      ([0], "čl. 207d st. 1", "čl. 218a"),
      ([0], "čl. 207d st. 2", "čl. 200 st. 2"),
      ([0], "čl. 207d st. 2", "čl. 207d st. 1"),
      ([0], "čl. 207d st. 2", "čl. 207d st. 3"),
      ([0], "čl. 207d st. 2", "čl. 218a"),
      ([0], "čl. 207d st. 3", "čl. 200 st. 2"),
      ([0], "čl. 207d st. 3", "čl. 207d st. 1"),
      ([0], "čl. 207d st. 3", "čl. 207d st. 2"),
      ([0], "čl. 207d st. 3", "čl. 218a"),
      ([0], "čl. 218a", "čl. 200 st. 2"),
      ([0], "čl. 218a", "čl. 207d st. 1"),
      ([0], "čl. 218a", "čl. 207d st. 2"),
      ([0], "čl. 218a", "čl. 207d st. 3"),
      ([15], "čl. 200 st. 2", "čl. 207e st. 1"),
      ([15], "čl. 200 st. 2", "čl. 218a"),
      ([15], "čl. 207e st. 1", "čl. 200 st. 2"),
      ([15], "čl. 207e st. 1", "čl. 218a"),
      ([15], "čl. 218a", "čl. 200 st. 2"),
      ([15], "čl. 218a", "čl. 207e st. 1")] := by decide

/-- Text, a8: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_8 : checkOverlaps (Text.schedule.at a8) =
    .found [([0], "čl. 200 st. 1", "čl. 207d st. 1"),
      ([0], "čl. 207d st. 1", "čl. 200 st. 1"),
      ([16], "čl. 200 st. 1", "čl. 200 st. 3"),
      ([16], "čl. 200 st. 3", "čl. 200 st. 1")] := by decide

/-- Text, a9: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_9 : checkOverlaps (Text.schedule.at a9) =
    .found [([0], "čl. 200 st. 1", "čl. 207d st. 1"),
      ([0], "čl. 200 st. 1", "čl. 218a"),
      ([0], "čl. 207d st. 1", "čl. 200 st. 1"),
      ([0], "čl. 207d st. 1", "čl. 218a"),
      ([0], "čl. 218a", "čl. 200 st. 1"),
      ([0], "čl. 218a", "čl. 207d st. 1"),
      ([16], "čl. 200 st. 1", "čl. 200 st. 3"),
      ([16], "čl. 200 st. 1", "čl. 218a"),
      ([16], "čl. 200 st. 3", "čl. 200 st. 1"),
      ([16], "čl. 200 st. 3", "čl. 218a"),
      ([16], "čl. 218a", "čl. 200 st. 1"),
      ([16], "čl. 218a", "čl. 200 st. 3"),
      ([15], "čl. 200 st. 1", "čl. 218a"),
      ([15], "čl. 218a", "čl. 200 st. 1")] := by decide

/-- Text, a10: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_10 : checkOverlaps (Text.schedule.at a10) =
    .found [([0], "čl. 200 st. 1", "čl. 207d st. 1"),
      ([0], "čl. 200 st. 1", "čl. 207d st. 2"),
      ([0], "čl. 207d st. 1", "čl. 200 st. 1"),
      ([0], "čl. 207d st. 1", "čl. 207d st. 2"),
      ([0], "čl. 207d st. 2", "čl. 200 st. 1"),
      ([0], "čl. 207d st. 2", "čl. 207d st. 1"),
      ([16], "čl. 200 st. 1", "čl. 200 st. 3"),
      ([16], "čl. 200 st. 1", "čl. 207e st. 1"),
      ([16], "čl. 200 st. 3", "čl. 200 st. 1"),
      ([16], "čl. 200 st. 3", "čl. 207e st. 1"),
      ([16], "čl. 207e st. 1", "čl. 200 st. 1"),
      ([16], "čl. 207e st. 1", "čl. 200 st. 3"),
      ([15], "čl. 200 st. 1", "čl. 207e st. 1"),
      ([15], "čl. 207e st. 1", "čl. 200 st. 1")] := by decide

/-- Text, a11: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_11 : checkOverlaps (Text.schedule.at a11) =
    .found [([0], "čl. 200 st. 1", "čl. 207d st. 1"),
      ([0], "čl. 200 st. 1", "čl. 207d st. 2"),
      ([0], "čl. 200 st. 1", "čl. 218a"),
      ([0], "čl. 207d st. 1", "čl. 200 st. 1"),
      ([0], "čl. 207d st. 1", "čl. 207d st. 2"),
      ([0], "čl. 207d st. 1", "čl. 218a"),
      ([0], "čl. 207d st. 2", "čl. 200 st. 1"),
      ([0], "čl. 207d st. 2", "čl. 207d st. 1"),
      ([0], "čl. 207d st. 2", "čl. 218a"),
      ([0], "čl. 218a", "čl. 200 st. 1"),
      ([0], "čl. 218a", "čl. 207d st. 1"),
      ([0], "čl. 218a", "čl. 207d st. 2"),
      ([16], "čl. 200 st. 1", "čl. 200 st. 3"),
      ([16], "čl. 200 st. 1", "čl. 207e st. 1"),
      ([16], "čl. 200 st. 1", "čl. 218a"),
      ([16], "čl. 200 st. 3", "čl. 200 st. 1"),
      ([16], "čl. 200 st. 3", "čl. 207e st. 1"),
      ([16], "čl. 200 st. 3", "čl. 218a"),
      ([16], "čl. 207e st. 1", "čl. 200 st. 1"),
      ([16], "čl. 207e st. 1", "čl. 200 st. 3"),
      ([16], "čl. 207e st. 1", "čl. 218a"),
      ([16], "čl. 218a", "čl. 200 st. 1"),
      ([16], "čl. 218a", "čl. 200 st. 3"),
      ([16], "čl. 218a", "čl. 207e st. 1"),
      ([15], "čl. 200 st. 1", "čl. 207e st. 1"),
      ([15], "čl. 200 st. 1", "čl. 218a"),
      ([15], "čl. 207e st. 1", "čl. 200 st. 1"),
      ([15], "čl. 207e st. 1", "čl. 218a"),
      ([15], "čl. 218a", "čl. 200 st. 1"),
      ([15], "čl. 218a", "čl. 207e st. 1")] := by decide

/-- Text, a12: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_12 : checkOverlaps (Text.schedule.at a12) =
    .found [([0], "čl. 200 st. 1", "čl. 200 st. 2"),
      ([0], "čl. 200 st. 1", "čl. 207d st. 1"),
      ([0], "čl. 200 st. 1", "čl. 207d st. 3"),
      ([0], "čl. 200 st. 2", "čl. 200 st. 1"),
      ([0], "čl. 200 st. 2", "čl. 207d st. 1"),
      ([0], "čl. 200 st. 2", "čl. 207d st. 3"),
      ([0], "čl. 207d st. 1", "čl. 200 st. 1"),
      ([0], "čl. 207d st. 1", "čl. 200 st. 2"),
      ([0], "čl. 207d st. 1", "čl. 207d st. 3"),
      ([0], "čl. 207d st. 3", "čl. 200 st. 1"),
      ([0], "čl. 207d st. 3", "čl. 200 st. 2"),
      ([0], "čl. 207d st. 3", "čl. 207d st. 1"),
      ([16], "čl. 200 st. 1", "čl. 200 st. 2"),
      ([16], "čl. 200 st. 1", "čl. 200 st. 3"),
      ([16], "čl. 200 st. 2", "čl. 200 st. 1"),
      ([16], "čl. 200 st. 2", "čl. 200 st. 3"),
      ([16], "čl. 200 st. 3", "čl. 200 st. 1"),
      ([16], "čl. 200 st. 3", "čl. 200 st. 2"),
      ([15], "čl. 200 st. 1", "čl. 200 st. 2"),
      ([15], "čl. 200 st. 2", "čl. 200 st. 1")] := by decide

/-- Text, a13: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_13 : checkOverlaps (Text.schedule.at a13) =
    .found [([0], "čl. 200 st. 1", "čl. 200 st. 2"),
      ([0], "čl. 200 st. 1", "čl. 207d st. 1"),
      ([0], "čl. 200 st. 1", "čl. 207d st. 3"),
      ([0], "čl. 200 st. 1", "čl. 218a"),
      ([0], "čl. 200 st. 2", "čl. 200 st. 1"),
      ([0], "čl. 200 st. 2", "čl. 207d st. 1"),
      ([0], "čl. 200 st. 2", "čl. 207d st. 3"),
      ([0], "čl. 200 st. 2", "čl. 218a"),
      ([0], "čl. 207d st. 1", "čl. 200 st. 1"),
      ([0], "čl. 207d st. 1", "čl. 200 st. 2"),
      ([0], "čl. 207d st. 1", "čl. 207d st. 3"),
      ([0], "čl. 207d st. 1", "čl. 218a"),
      ([0], "čl. 207d st. 3", "čl. 200 st. 1"),
      ([0], "čl. 207d st. 3", "čl. 200 st. 2"),
      ([0], "čl. 207d st. 3", "čl. 207d st. 1"),
      ([0], "čl. 207d st. 3", "čl. 218a"),
      ([0], "čl. 218a", "čl. 200 st. 1"),
      ([0], "čl. 218a", "čl. 200 st. 2"),
      ([0], "čl. 218a", "čl. 207d st. 1"),
      ([0], "čl. 218a", "čl. 207d st. 3"),
      ([16], "čl. 200 st. 1", "čl. 200 st. 2"),
      ([16], "čl. 200 st. 1", "čl. 200 st. 3"),
      ([16], "čl. 200 st. 1", "čl. 218a"),
      ([16], "čl. 200 st. 2", "čl. 200 st. 1"),
      ([16], "čl. 200 st. 2", "čl. 200 st. 3"),
      ([16], "čl. 200 st. 2", "čl. 218a"),
      ([16], "čl. 200 st. 3", "čl. 200 st. 1"),
      ([16], "čl. 200 st. 3", "čl. 200 st. 2"),
      ([16], "čl. 200 st. 3", "čl. 218a"),
      ([16], "čl. 218a", "čl. 200 st. 1"),
      ([16], "čl. 218a", "čl. 200 st. 2"),
      ([16], "čl. 218a", "čl. 200 st. 3"),
      ([15], "čl. 200 st. 1", "čl. 200 st. 2"),
      ([15], "čl. 200 st. 1", "čl. 218a"),
      ([15], "čl. 200 st. 2", "čl. 200 st. 1"),
      ([15], "čl. 200 st. 2", "čl. 218a"),
      ([15], "čl. 218a", "čl. 200 st. 1"),
      ([15], "čl. 218a", "čl. 200 st. 2")] := by decide

/-- Text, a14: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_14 : checkOverlaps (Text.schedule.at a14) =
    .found [([0], "čl. 200 st. 1", "čl. 200 st. 2"),
      ([0], "čl. 200 st. 1", "čl. 207d st. 1"),
      ([0], "čl. 200 st. 1", "čl. 207d st. 2"),
      ([0], "čl. 200 st. 1", "čl. 207d st. 3"),
      ([0], "čl. 200 st. 2", "čl. 200 st. 1"),
      ([0], "čl. 200 st. 2", "čl. 207d st. 1"),
      ([0], "čl. 200 st. 2", "čl. 207d st. 2"),
      ([0], "čl. 200 st. 2", "čl. 207d st. 3"),
      ([0], "čl. 207d st. 1", "čl. 200 st. 1"),
      ([0], "čl. 207d st. 1", "čl. 200 st. 2"),
      ([0], "čl. 207d st. 1", "čl. 207d st. 2"),
      ([0], "čl. 207d st. 1", "čl. 207d st. 3"),
      ([0], "čl. 207d st. 2", "čl. 200 st. 1"),
      ([0], "čl. 207d st. 2", "čl. 200 st. 2"),
      ([0], "čl. 207d st. 2", "čl. 207d st. 1"),
      ([0], "čl. 207d st. 2", "čl. 207d st. 3"),
      ([0], "čl. 207d st. 3", "čl. 200 st. 1"),
      ([0], "čl. 207d st. 3", "čl. 200 st. 2"),
      ([0], "čl. 207d st. 3", "čl. 207d st. 1"),
      ([0], "čl. 207d st. 3", "čl. 207d st. 2"),
      ([16], "čl. 200 st. 1", "čl. 200 st. 2"),
      ([16], "čl. 200 st. 1", "čl. 200 st. 3"),
      ([16], "čl. 200 st. 1", "čl. 207e st. 1"),
      ([16], "čl. 200 st. 2", "čl. 200 st. 1"),
      ([16], "čl. 200 st. 2", "čl. 200 st. 3"),
      ([16], "čl. 200 st. 2", "čl. 207e st. 1"),
      ([16], "čl. 200 st. 3", "čl. 200 st. 1"),
      ([16], "čl. 200 st. 3", "čl. 200 st. 2"),
      ([16], "čl. 200 st. 3", "čl. 207e st. 1"),
      ([16], "čl. 207e st. 1", "čl. 200 st. 1"),
      ([16], "čl. 207e st. 1", "čl. 200 st. 2"),
      ([16], "čl. 207e st. 1", "čl. 200 st. 3"),
      ([15], "čl. 200 st. 1", "čl. 200 st. 2"),
      ([15], "čl. 200 st. 1", "čl. 207e st. 1"),
      ([15], "čl. 200 st. 2", "čl. 200 st. 1"),
      ([15], "čl. 200 st. 2", "čl. 207e st. 1"),
      ([15], "čl. 207e st. 1", "čl. 200 st. 1"),
      ([15], "čl. 207e st. 1", "čl. 200 st. 2")] := by decide

/-- Text, a15: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_15 : checkOverlaps (Text.schedule.at a15) =
    .found [([0], "čl. 200 st. 1", "čl. 200 st. 2"),
      ([0], "čl. 200 st. 1", "čl. 207d st. 1"),
      ([0], "čl. 200 st. 1", "čl. 207d st. 2"),
      ([0], "čl. 200 st. 1", "čl. 207d st. 3"),
      ([0], "čl. 200 st. 1", "čl. 218a"),
      ([0], "čl. 200 st. 2", "čl. 200 st. 1"),
      ([0], "čl. 200 st. 2", "čl. 207d st. 1"),
      ([0], "čl. 200 st. 2", "čl. 207d st. 2"),
      ([0], "čl. 200 st. 2", "čl. 207d st. 3"),
      ([0], "čl. 200 st. 2", "čl. 218a"),
      ([0], "čl. 207d st. 1", "čl. 200 st. 1"),
      ([0], "čl. 207d st. 1", "čl. 200 st. 2"),
      ([0], "čl. 207d st. 1", "čl. 207d st. 2"),
      ([0], "čl. 207d st. 1", "čl. 207d st. 3"),
      ([0], "čl. 207d st. 1", "čl. 218a"),
      ([0], "čl. 207d st. 2", "čl. 200 st. 1"),
      ([0], "čl. 207d st. 2", "čl. 200 st. 2"),
      ([0], "čl. 207d st. 2", "čl. 207d st. 1"),
      ([0], "čl. 207d st. 2", "čl. 207d st. 3"),
      ([0], "čl. 207d st. 2", "čl. 218a"),
      ([0], "čl. 207d st. 3", "čl. 200 st. 1"),
      ([0], "čl. 207d st. 3", "čl. 200 st. 2"),
      ([0], "čl. 207d st. 3", "čl. 207d st. 1"),
      ([0], "čl. 207d st. 3", "čl. 207d st. 2"),
      ([0], "čl. 207d st. 3", "čl. 218a"),
      ([0], "čl. 218a", "čl. 200 st. 1"),
      ([0], "čl. 218a", "čl. 200 st. 2"),
      ([0], "čl. 218a", "čl. 207d st. 1"),
      ([0], "čl. 218a", "čl. 207d st. 2"),
      ([0], "čl. 218a", "čl. 207d st. 3"),
      ([16], "čl. 200 st. 1", "čl. 200 st. 2"),
      ([16], "čl. 200 st. 1", "čl. 200 st. 3"),
      ([16], "čl. 200 st. 1", "čl. 207e st. 1"),
      ([16], "čl. 200 st. 1", "čl. 218a"),
      ([16], "čl. 200 st. 2", "čl. 200 st. 1"),
      ([16], "čl. 200 st. 2", "čl. 200 st. 3"),
      ([16], "čl. 200 st. 2", "čl. 207e st. 1"),
      ([16], "čl. 200 st. 2", "čl. 218a"),
      ([16], "čl. 200 st. 3", "čl. 200 st. 1"),
      ([16], "čl. 200 st. 3", "čl. 200 st. 2"),
      ([16], "čl. 200 st. 3", "čl. 207e st. 1"),
      ([16], "čl. 200 st. 3", "čl. 218a"),
      ([16], "čl. 207e st. 1", "čl. 200 st. 1"),
      ([16], "čl. 207e st. 1", "čl. 200 st. 2"),
      ([16], "čl. 207e st. 1", "čl. 200 st. 3"),
      ([16], "čl. 207e st. 1", "čl. 218a"),
      ([16], "čl. 218a", "čl. 200 st. 1"),
      ([16], "čl. 218a", "čl. 200 st. 2"),
      ([16], "čl. 218a", "čl. 200 st. 3"),
      ([16], "čl. 218a", "čl. 207e st. 1"),
      ([15], "čl. 200 st. 1", "čl. 200 st. 2"),
      ([15], "čl. 200 st. 1", "čl. 207e st. 1"),
      ([15], "čl. 200 st. 1", "čl. 218a"),
      ([15], "čl. 200 st. 2", "čl. 200 st. 1"),
      ([15], "čl. 200 st. 2", "čl. 207e st. 1"),
      ([15], "čl. 200 st. 2", "čl. 218a"),
      ([15], "čl. 207e st. 1", "čl. 200 st. 1"),
      ([15], "čl. 207e st. 1", "čl. 200 st. 2"),
      ([15], "čl. 207e st. 1", "čl. 218a"),
      ([15], "čl. 218a", "čl. 200 st. 1"),
      ([15], "čl. 218a", "čl. 200 st. 2"),
      ([15], "čl. 218a", "čl. 207e st. 1")] := by decide

/-- Text, a0: values of the domain with no outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .found [[15]] := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text, a2: every value of the domain has an outcome. -/
theorem text_gaps_2 : checkGaps (Text.schedule.at a2) Text.domain = .none := by decide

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

theorem text_reach_c200_1 : Text.g200_1.Holds a8 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g200_1.cond a8) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c200_2 : Text.g200_2.Holds a4 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g200_2.cond a4) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c200_3 : Text.g200_3.Holds a8 (Logic.vecFun [16]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g200_3.cond a8) = .found [[16]] by decide)
    (List.Mem.head _)

theorem text_reach_c207d_1 : Text.g207d_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g207d_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c207d_2 : Text.g207d_2.Holds a2 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g207d_2.cond a2) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c207d_3 : Text.g207d_3.Holds a4 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g207d_3.cond a4) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c207e_1 : Text.g207e_1.Holds a2 (Logic.vecFun [15]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g207e_1.cond a2) = .found [[15]] by decide)
    (List.Mem.head _)

theorem text_reach_c218a : Text.g218a.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g218a.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- One sexual intercourse or equal act with a child, by the age of the child, the consent, the force and the relationship. -/
structure ChildVictim where
  /-- bez pristanka (čl. 200 st. 1) -/
  nonconsent : Bool
  /-- sila ili prijetnja (čl. 200 st. 2, čl. 207d st. 3) -/
  force : Bool
  /-- srodnik ili lice kojem je dijete povjereno (čl. 207d st. 2, čl. 207e st. 1) -/
  trusted : Bool
  /-- krvni srodnik u pravoj liniji, brat ili sestra (čl. 218a) -/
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
def feat (s : ChildVictim) : Features := ⟨s.nonconsent, s.force, s.trusted, s.incest⟩

/-- čl. 207d st. 1, a duty with no exception written elsewhere. -/
abbrev n_c207d_1 : Norm ChildVictim Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 207d st. 1") Text.c207d_1 []

/-- čl. 218a, a duty with no exception written elsewhere. -/
abbrev n_c218a : Norm ChildVictim Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 218a") Text.c218a []

/-- čl. 207d st. 2, a duty with no exception written elsewhere. -/
abbrev n_c207d_2 : Norm ChildVictim Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 207d st. 2") Text.c207d_2 []

/-- čl. 207e st. 1, a duty with no exception written elsewhere. -/
abbrev n_c207e_1 : Norm ChildVictim Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 207e st. 1") Text.c207e_1 []

/-- čl. 200 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c200_2 : Norm ChildVictim Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 200 st. 2") Text.c200_2 []

/-- čl. 207d st. 3, a duty with no exception written elsewhere. -/
abbrev n_c207d_3 : Norm ChildVictim Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 207d st. 3") Text.c207d_3 []

/-- čl. 200 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c200_1 : Norm ChildVictim Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 200 st. 1") Text.c200_1 []

/-- čl. 200 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c200_3 : Norm ChildVictim Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 200 st. 3") Text.c200_3 []

theorem collide_c207d_1_c218a : Collide n_c207d_1 n_c218a ⟨false, false, false, true, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 207d st. 1 only, one under čl. 218a only): no
priority rule settles the collision. -/
theorem genuine_c207d_1_c218a : GenuineConflictAt n_c207d_1 n_c218a ⟨false, false, false, true, 0⟩ :=
  ⟨collide_c207d_1_c218a, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, false, false, false, 0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, false, true, 15⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c207d_1_c207d_2 : Collide n_c207d_1 n_c207d_2 ⟨false, false, true, false, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 207d st. 2 is strictly narrower than čl. 207d st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c207d_1_c207d_2 : Settled n_c207d_2 n_c207d_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, false, false, false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c207d_1_c207d_2 : ¬ GenuineConflict n_c207d_1 n_c207d_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c207d_1_c207d_2)

theorem collide_c207d_2_c218a : Collide n_c207d_2 n_c218a ⟨false, false, true, true, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 207d st. 2 only, one under čl. 218a only): no
priority rule settles the collision. -/
theorem genuine_c207d_2_c218a : GenuineConflictAt n_c207d_2 n_c218a ⟨false, false, true, true, 0⟩ :=
  ⟨collide_c207d_2_c218a, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, false, true, false, 0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, false, true, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c207e_1_c218a : Collide n_c207e_1 n_c218a ⟨false, false, true, true, 15⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 207e st. 1 only, one under čl. 218a only): no
priority rule settles the collision. -/
theorem genuine_c207e_1_c218a : GenuineConflictAt n_c207e_1 n_c218a ⟨false, false, true, true, 15⟩ :=
  ⟨collide_c207e_1_c218a, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, false, true, false, 15⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, false, true, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c200_2_c207d_1 : Collide n_c200_2 n_c207d_1 ⟨false, true, false, false, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 200 st. 2 only, one under čl. 207d st. 1 only): no
priority rule settles the collision. -/
theorem genuine_c200_2_c207d_1 : GenuineConflictAt n_c200_2 n_c207d_1 ⟨false, true, false, false, 0⟩ :=
  ⟨collide_c200_2_c207d_1, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, true, false, false, 15⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, false, false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c200_2_c207d_3 : Collide n_c200_2 n_c207d_3 ⟨false, true, false, false, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 207d st. 3 is strictly narrower than čl. 200 st. 2 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c200_2_c207d_3 : Settled n_c207d_3 n_c200_2 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, true, false, false, 15⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c200_2_c207d_3 : ¬ GenuineConflict n_c200_2 n_c207d_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c200_2_c207d_3)

theorem collide_c207d_1_c207d_3 : Collide n_c207d_1 n_c207d_3 ⟨false, true, false, false, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 207d st. 3 is strictly narrower than čl. 207d st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c207d_1_c207d_3 : Settled n_c207d_3 n_c207d_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, false, false, false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c207d_1_c207d_3 : ¬ GenuineConflict n_c207d_1 n_c207d_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c207d_1_c207d_3)

theorem collide_c200_2_c218a : Collide n_c200_2 n_c218a ⟨false, true, false, true, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 200 st. 2 only, one under čl. 218a only): no
priority rule settles the collision. -/
theorem genuine_c200_2_c218a : GenuineConflictAt n_c200_2 n_c218a ⟨false, true, false, true, 0⟩ :=
  ⟨collide_c200_2_c218a, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, true, false, false, 0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, false, true, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c207d_3_c218a : Collide n_c207d_3 n_c218a ⟨false, true, false, true, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 207d st. 3 only, one under čl. 218a only): no
priority rule settles the collision. -/
theorem genuine_c207d_3_c218a : GenuineConflictAt n_c207d_3 n_c218a ⟨false, true, false, true, 0⟩ :=
  ⟨collide_c207d_3_c218a, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, true, false, false, 0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, false, true, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c200_2_c207d_2 : Collide n_c200_2 n_c207d_2 ⟨false, true, true, false, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 200 st. 2 only, one under čl. 207d st. 2 only): no
priority rule settles the collision. -/
theorem genuine_c200_2_c207d_2 : GenuineConflictAt n_c200_2 n_c207d_2 ⟨false, true, true, false, 0⟩ :=
  ⟨collide_c200_2_c207d_2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, true, false, false, 0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, true, false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c207d_2_c207d_3 : Collide n_c207d_2 n_c207d_3 ⟨false, true, true, false, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 207d st. 2 only, one under čl. 207d st. 3 only): no
priority rule settles the collision. -/
theorem genuine_c207d_2_c207d_3 : GenuineConflictAt n_c207d_2 n_c207d_3 ⟨false, true, true, false, 0⟩ :=
  ⟨collide_c207d_2_c207d_3, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, false, true, false, 0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, false, false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c200_2_c207e_1 : Collide n_c200_2 n_c207e_1 ⟨false, true, true, false, 15⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 200 st. 2 only, one under čl. 207e st. 1 only): no
priority rule settles the collision. -/
theorem genuine_c200_2_c207e_1 : GenuineConflictAt n_c200_2 n_c207e_1 ⟨false, true, true, false, 15⟩ :=
  ⟨collide_c200_2_c207e_1, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, true, false, false, 0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, true, false, 15⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c200_1_c207d_1 : Collide n_c200_1 n_c207d_1 ⟨true, false, false, false, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 200 st. 1 only, one under čl. 207d st. 1 only): no
priority rule settles the collision. -/
theorem genuine_c200_1_c207d_1 : GenuineConflictAt n_c200_1 n_c207d_1 ⟨true, false, false, false, 0⟩ :=
  ⟨collide_c200_1_c207d_1, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, false, 15⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, false, false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c200_1_c200_3 : Collide n_c200_1 n_c200_3 ⟨true, false, false, false, 16⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 200 st. 3 is strictly narrower than čl. 200 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c200_1_c200_3 : Settled n_c200_3 n_c200_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨true, false, false, false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c200_1_c200_3 : ¬ GenuineConflict n_c200_1 n_c200_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c200_1_c200_3)

theorem collide_c200_1_c218a : Collide n_c200_1 n_c218a ⟨true, false, false, true, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 200 st. 1 only, one under čl. 218a only): no
priority rule settles the collision. -/
theorem genuine_c200_1_c218a : GenuineConflictAt n_c200_1 n_c218a ⟨true, false, false, true, 0⟩ :=
  ⟨collide_c200_1_c218a, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, false, 0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, false, true, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c200_3_c218a : Collide n_c200_3 n_c218a ⟨true, false, false, true, 16⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 200 st. 3 only, one under čl. 218a only): no
priority rule settles the collision. -/
theorem genuine_c200_3_c218a : GenuineConflictAt n_c200_3 n_c218a ⟨true, false, false, true, 16⟩ :=
  ⟨collide_c200_3_c218a, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, false, 16⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, false, true, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c200_1_c207d_2 : Collide n_c200_1 n_c207d_2 ⟨true, false, true, false, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 200 st. 1 only, one under čl. 207d st. 2 only): no
priority rule settles the collision. -/
theorem genuine_c200_1_c207d_2 : GenuineConflictAt n_c200_1 n_c207d_2 ⟨true, false, true, false, 0⟩ :=
  ⟨collide_c200_1_c207d_2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, false, 0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, true, false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c200_1_c207e_1 : Collide n_c200_1 n_c207e_1 ⟨true, false, true, false, 16⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 200 st. 1 only, one under čl. 207e st. 1 only): no
priority rule settles the collision. -/
theorem genuine_c200_1_c207e_1 : GenuineConflictAt n_c200_1 n_c207e_1 ⟨true, false, true, false, 16⟩ :=
  ⟨collide_c200_1_c207e_1, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, false, 0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, true, false, 15⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c200_3_c207e_1 : Collide n_c200_3 n_c207e_1 ⟨true, false, true, false, 16⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 200 st. 3 only, one under čl. 207e st. 1 only): no
priority rule settles the collision. -/
theorem genuine_c200_3_c207e_1 : GenuineConflictAt n_c200_3 n_c207e_1 ⟨true, false, true, false, 16⟩ :=
  ⟨collide_c200_3_c207e_1, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, false, 16⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, true, false, 15⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c200_1_c200_2 : Collide n_c200_1 n_c200_2 ⟨true, true, false, false, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 200 st. 1 only, one under čl. 200 st. 2 only): no
priority rule settles the collision. -/
theorem genuine_c200_1_c200_2 : GenuineConflictAt n_c200_1 n_c200_2 ⟨true, true, false, false, 0⟩ :=
  ⟨collide_c200_1_c200_2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, false, 0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, false, false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c200_1_c207d_3 : Collide n_c200_1 n_c207d_3 ⟨true, true, false, false, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 200 st. 1 only, one under čl. 207d st. 3 only): no
priority rule settles the collision. -/
theorem genuine_c200_1_c207d_3 : GenuineConflictAt n_c200_1 n_c207d_3 ⟨true, true, false, false, 0⟩ :=
  ⟨collide_c200_1_c207d_3, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, false, 0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, false, false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c200_2_c200_3 : Collide n_c200_2 n_c200_3 ⟨true, true, false, false, 16⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 200 st. 2 only, one under čl. 200 st. 3 only): no
priority rule settles the collision. -/
theorem genuine_c200_2_c200_3 : GenuineConflictAt n_c200_2 n_c200_3 ⟨true, true, false, false, 16⟩ :=
  ⟨collide_c200_2_c200_3, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, true, false, false, 0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨true, false, false, false, 16⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.BrckoKzDijete
