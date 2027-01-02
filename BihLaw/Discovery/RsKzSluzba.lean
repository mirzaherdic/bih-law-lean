import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.RsKzSluzba

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/rs-kz-sluzba.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

RS Krivični zakonik čl. 315, 316, 317 and 346: penalty bands of offences in office, by the gain or value.

* act: Krivični zakonik Republike Srpske, Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23; jurisdiction `rs`, rank `law`;
  version: 64/17 with every amending act to 78/26 and the court decisions applied here (no official consolidated text).
* situation: One offence of these articles, by the amount its paragraphs name.
* measures: iznos koristi, štete, vrijednosti ili obaveze (KM; čl. 317 st. 2: "imovinska korist u iznosu koji prelazi 10.000 KM").
* feature `offence` (`polozaj` (iskorištavanjem svog službenog položaja), `pronevjera` (protivpravno prisvoji novac), `isplata` (podnošenjem lažnih obračuna), `sudija` (donese nezakonitu odluku)): krivično djelo (član) (čl. 315 st. 1: "iskorištavanjem svog službenog položaja").
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* no gap search: The schedule compares the paragraphs of single offences, each article only with itself; acts below the first amount fall under the basic paragraph or under no offence of the article..
* reading: The outcome is the penalty band as printed, without a fine beside it. Two different bands may overlap: a raw collision means that some sentence is allowed by one and forbidden by the other, not that no sentence meets both.
* reading: A paragraph for a higher amount is strictly narrower than the one for a lower amount or none of the same article: lex specialis, not a lead.
* reading: Čl. 316 st. 2 also asks for the intention to obtain a small value; it is left out of the rule and only makes the paragraph narrower.
* not modelled (unsupported): čl. 315 st. 4, "pri vršenju javnih nabavki ili na štetu sredstava budžeta": a fact, no amount; read by hand: narrower than st. 1–3.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.RsKzSluzba

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Krivični zakonik Republike Srpske (Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23). -/
def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Krivični zakonik Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23", article }

/-- krivično djelo (član) (čl. 315 st. 1: "iskorištavanjem svog službenog položaja"). -/
inductive Kind where
  /-- iskorištavanjem svog službenog položaja (čl. 315 st. 1) -/
  | polozaj
  /-- protivpravno prisvoji novac (čl. 316 st. 1) -/
  | pronevjera
  /-- podnošenjem lažnih obračuna (čl. 317 st. 1) -/
  | isplata
  /-- donese nezakonitu odluku (čl. 346 st. 1) -/
  | sudija
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- krivično djelo (član) (čl. 315 st. 1: "iskorištavanjem svog službenog položaja") -/
  offence : Kind
  deriving DecidableEq, Repr

/-- offence = polozaj -/
def a0 : Features := ⟨.polozaj⟩
/-- offence = pronevjera -/
def a1 : Features := ⟨.pronevjera⟩
/-- offence = isplata -/
def a2 : Features := ⟨.isplata⟩
/-- offence = sudija -/
def a3 : Features := ⟨.sudija⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the penalty band. -/
inductive Outcome where
  /-- kaznom zatvora od jedne do pet godine -/
  | y1to5
  /-- kaznom zatvora od jedne do deset godina -/
  | y1to10
  /-- kaznom zatvora od dvije do dvanaest godina -/
  | y2to12
  /-- kaznom zatvora od šest mjeseci do pet godina -/
  | m6to5
  /-- kaznom zatvora do jedne godine -/
  | upto1
  /-- kaznom zatvora od jedne do osam godina -/
  | y1to8
  /-- kaznom zatvora od dvije do deset godina -/
  | y2to10
  /-- kaznom zatvora u trajanju od jedne do osam godina -/
  | y1to8z
  /-- kaznom zatvora u trajanju od dvije do dvanaest godina -/
  | y2to12z
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "iznos koristi, štete, vrijednosti ili obaveze", unit := "KM" }]

/-- čl. 315 st. 1, its own conditions: "Službeno ili odgovorno lice koje iskorištavanjem svog službenog položaja ili ovlaštenja, prekoračenjem granice svog službenog ovlaštenja ili neizvršenjem svoje službene dužnosti pribavi sebi ili drugom neku korist, drugom nanese štetu ili teže povrijedi prava drugog, kazniće se kaznom zatvora od jedne do pet godine." -/
def c315_1 : FRule Features Outcome :=
  ⟨"čl. 315 st. 1", [⟨fun f => decide (f.offence = .polozaj), .always⟩], Outcome.y1to5⟩
def g315_1 : FRule Features Outcome := c315_1
/-- čl. 315 st. 2 clause 1, its own conditions: "Ako je djelom iz stava 1. ovog člana pribavljena imovinska korist u iznosu koji prelazi 10.000 KM, učinilac će se kazniti kaznom zatvora od jedne do deset godina" -/
def c315_2_k1 : FRule Features Outcome :=
  ⟨"čl. 315 st. 2 clause 1", [⟨fun f => decide (f.offence = .polozaj), (.atom (.cmp 0 .gt 10000 "KM"))⟩], Outcome.y1to10⟩
def g315_2_k1 : FRule Features Outcome := c315_2_k1
/-- čl. 315 st. 2 clause 2, its own conditions: "ako taj iznos prelazi 50.000 KM, kazniće se kaznom zatvora od dvije do dvanaest godina." -/
def c315_2_k2 : FRule Features Outcome :=
  ⟨"čl. 315 st. 2 clause 2", [⟨fun f => decide (f.offence = .polozaj), (.atom (.cmp 0 .gt 50000 "KM"))⟩], Outcome.y2to12⟩
def g315_2_k2 : FRule Features Outcome := c315_2_k2
/-- čl. 316 st. 1, its own conditions: "Ko protivpravno prisvoji novac, vrijednosne papire ili druge pokretne stvari koje su mu povjerene na radu, kazniće se kaznom zatvora od šest mjeseci do pet godina." -/
def c316_1 : FRule Features Outcome :=
  ⟨"čl. 316 st. 1", [⟨fun f => decide (f.offence = .pronevjera), .always⟩], Outcome.m6to5⟩
def g316_1 : FRule Features Outcome := c316_1
/-- čl. 316 st. 2, its own conditions: "Ako vrijednost pronevjerenih stvari iz stava 1. ovog člana ne prelazi iznos od 300 KM, a učinilac je imao namjeru da pribavi malu vrijednost, kazniće se novčanom kaznom ili kaznom zatvora do jedne godine." -/
def c316_2 : FRule Features Outcome :=
  ⟨"čl. 316 st. 2", [⟨fun f => decide (f.offence = .pronevjera), (.atom (.cmp 0 .le 300 "KM"))⟩], Outcome.upto1⟩
def g316_2 : FRule Features Outcome := c316_2
/-- čl. 316 st. 3 clause 1, its own conditions: "Ako je djelom iz stava 1. ovog člana pribavljena imovinska korist u iznosu koji prelazi 10.000 KM, učinilac će se kazniti kaznom zatvora od jedne do osam godina" -/
def c316_3_k1 : FRule Features Outcome :=
  ⟨"čl. 316 st. 3 clause 1", [⟨fun f => decide (f.offence = .pronevjera), (.atom (.cmp 0 .gt 10000 "KM"))⟩], Outcome.y1to8⟩
def g316_3_k1 : FRule Features Outcome := c316_3_k1
/-- čl. 316 st. 3 clause 2, its own conditions: "ako taj iznos prelazi 50.000 KM, kazniće se kaznom zatvora od dvije do deset godina." -/
def c316_3_k2 : FRule Features Outcome :=
  ⟨"čl. 316 st. 3 clause 2", [⟨fun f => decide (f.offence = .pronevjera), (.atom (.cmp 0 .gt 50000 "KM"))⟩], Outcome.y2to10⟩
def g316_3_k2 : FRule Features Outcome := c316_3_k2
/-- čl. 317 st. 1, its own conditions: "Službeno ili odgovorno lice koje u namjeri da sebi ili drugom pribavi protivpravnu imovinsku korist podnošenjem lažnih obračuna ili na drugi način dovede u zabludu ovlašteno lice da izvrši nezakonitu isplatu, kazniće se kaznom zatvora od šest mjeseci do pet godina." -/
def c317_1 : FRule Features Outcome :=
  ⟨"čl. 317 st. 1", [⟨fun f => decide (f.offence = .isplata), .always⟩], Outcome.m6to5⟩
def g317_1 : FRule Features Outcome := c317_1
/-- čl. 317 st. 2 clause 1, its own conditions: "Ako je djelom iz stava 1. ovog člana pribavljena imovinska korist u iznosu koji prelazi 10.000 KM, učinilac će se kazniti kaznom zatvora od jedne do osam godina" -/
def c317_2_k1 : FRule Features Outcome :=
  ⟨"čl. 317 st. 2 clause 1", [⟨fun f => decide (f.offence = .isplata), (.atom (.cmp 0 .gt 10000 "KM"))⟩], Outcome.y1to8⟩
def g317_2_k1 : FRule Features Outcome := c317_2_k1
/-- čl. 317 st. 2 clause 2, its own conditions: "ako taj iznos prelazi 50.000 KM, kazniće se kaznom zatvora od dvije do deset godina." -/
def c317_2_k2 : FRule Features Outcome :=
  ⟨"čl. 317 st. 2 clause 2", [⟨fun f => decide (f.offence = .isplata), (.atom (.cmp 0 .gt 50000 "KM"))⟩], Outcome.y2to10⟩
def g317_2_k2 : FRule Features Outcome := c317_2_k2
/-- čl. 346 st. 1, its own conditions: "Sudija ili javni tužilac koji u vršenju svoje službene dužnosti u namjeri da pribavi sebi ili drugom korist ili da drugom nanese štetu, donese nezakonitu odluku ili na drugi način prekrši zakon, kazniće se kaznom zatvora od šest mjeseci do pet godina." -/
def c346_1 : FRule Features Outcome :=
  ⟨"čl. 346 st. 1", [⟨fun f => decide (f.offence = .sudija), .always⟩], Outcome.m6to5⟩
def g346_1 : FRule Features Outcome := c346_1
/-- čl. 346 st. 3 clause 1, its own conditions: "Ako je djelom iz st. 1. ili 2. ovog člana pribavljena korist ili nanesena šteta u iznosu koji prelazi 10.000 KM, učinilac će se kazniti kaznom zatvora u trajanju od jedne do osam godina" -/
def c346_3_k1 : FRule Features Outcome :=
  ⟨"čl. 346 st. 3 clause 1", [⟨fun f => decide (f.offence = .sudija), (.atom (.cmp 0 .gt 10000 "KM"))⟩], Outcome.y1to8z⟩
def g346_3_k1 : FRule Features Outcome := c346_3_k1
/-- čl. 346 st. 3 clause 2, its own conditions: "ako taj iznos prelazi 50.000 KM, kazniće se kaznom zatvora u trajanju od dvije do dvanaest godina." -/
def c346_3_k2 : FRule Features Outcome :=
  ⟨"čl. 346 st. 3 clause 2", [⟨fun f => decide (f.offence = .sudija), (.atom (.cmp 0 .gt 50000 "KM"))⟩], Outcome.y2to12z⟩
def g346_3_k2 : FRule Features Outcome := c346_3_k2

def rules : List (FRule Features Outcome) :=
  [g315_1, g315_2_k1, g315_2_k2, g316_1, g316_2, g316_3_k1, g316_3_k2, g317_1, g317_2_k1, g317_2_k2, g346_1, g346_3_k1, g346_3_k2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([10001], "čl. 315 st. 1", "čl. 315 st. 2 clause 1"),
      ([10001], "čl. 315 st. 2 clause 1", "čl. 315 st. 1"),
      ([50001], "čl. 315 st. 1", "čl. 315 st. 2 clause 1"),
      ([50001], "čl. 315 st. 1", "čl. 315 st. 2 clause 2"),
      ([50001], "čl. 315 st. 2 clause 1", "čl. 315 st. 1"),
      ([50001], "čl. 315 st. 2 clause 1", "čl. 315 st. 2 clause 2"),
      ([50001], "čl. 315 st. 2 clause 2", "čl. 315 st. 1"),
      ([50001], "čl. 315 st. 2 clause 2", "čl. 315 st. 2 clause 1")] := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([0], "čl. 316 st. 1", "čl. 316 st. 2"),
      ([0], "čl. 316 st. 2", "čl. 316 st. 1"),
      ([10001], "čl. 316 st. 1", "čl. 316 st. 3 clause 1"),
      ([10001], "čl. 316 st. 3 clause 1", "čl. 316 st. 1"),
      ([50001], "čl. 316 st. 1", "čl. 316 st. 3 clause 1"),
      ([50001], "čl. 316 st. 1", "čl. 316 st. 3 clause 2"),
      ([50001], "čl. 316 st. 3 clause 1", "čl. 316 st. 1"),
      ([50001], "čl. 316 st. 3 clause 1", "čl. 316 st. 3 clause 2"),
      ([50001], "čl. 316 st. 3 clause 2", "čl. 316 st. 1"),
      ([50001], "čl. 316 st. 3 clause 2", "čl. 316 st. 3 clause 1")] := by decide

/-- Text, a2: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) =
    .found [([10001], "čl. 317 st. 1", "čl. 317 st. 2 clause 1"),
      ([10001], "čl. 317 st. 2 clause 1", "čl. 317 st. 1"),
      ([50001], "čl. 317 st. 1", "čl. 317 st. 2 clause 1"),
      ([50001], "čl. 317 st. 1", "čl. 317 st. 2 clause 2"),
      ([50001], "čl. 317 st. 2 clause 1", "čl. 317 st. 1"),
      ([50001], "čl. 317 st. 2 clause 1", "čl. 317 st. 2 clause 2"),
      ([50001], "čl. 317 st. 2 clause 2", "čl. 317 st. 1"),
      ([50001], "čl. 317 st. 2 clause 2", "čl. 317 st. 2 clause 1")] := by decide

/-- Text, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) =
    .found [([10001], "čl. 346 st. 1", "čl. 346 st. 3 clause 1"),
      ([10001], "čl. 346 st. 3 clause 1", "čl. 346 st. 1"),
      ([50001], "čl. 346 st. 1", "čl. 346 st. 3 clause 1"),
      ([50001], "čl. 346 st. 1", "čl. 346 st. 3 clause 2"),
      ([50001], "čl. 346 st. 3 clause 1", "čl. 346 st. 1"),
      ([50001], "čl. 346 st. 3 clause 1", "čl. 346 st. 3 clause 2"),
      ([50001], "čl. 346 st. 3 clause 2", "čl. 346 st. 1"),
      ([50001], "čl. 346 st. 3 clause 2", "čl. 346 st. 3 clause 1")] := by decide

theorem text_reach_c315_1 : Text.g315_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g315_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c315_2_k1 : Text.g315_2_k1.Holds a0 (Logic.vecFun [10001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g315_2_k1.cond a0) = .found [[10001]] by decide)
    (List.Mem.head _)

theorem text_reach_c315_2_k2 : Text.g315_2_k2.Holds a0 (Logic.vecFun [50001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g315_2_k2.cond a0) = .found [[50001]] by decide)
    (List.Mem.head _)

theorem text_reach_c316_1 : Text.g316_1.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g316_1.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c316_2 : Text.g316_2.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g316_2.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c316_3_k1 : Text.g316_3_k1.Holds a1 (Logic.vecFun [10001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g316_3_k1.cond a1) = .found [[10001]] by decide)
    (List.Mem.head _)

theorem text_reach_c316_3_k2 : Text.g316_3_k2.Holds a1 (Logic.vecFun [50001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g316_3_k2.cond a1) = .found [[50001]] by decide)
    (List.Mem.head _)

theorem text_reach_c317_1 : Text.g317_1.Holds a2 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g317_1.cond a2) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c317_2_k1 : Text.g317_2_k1.Holds a2 (Logic.vecFun [10001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g317_2_k1.cond a2) = .found [[10001]] by decide)
    (List.Mem.head _)

theorem text_reach_c317_2_k2 : Text.g317_2_k2.Holds a2 (Logic.vecFun [50001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g317_2_k2.cond a2) = .found [[50001]] by decide)
    (List.Mem.head _)

theorem text_reach_c346_1 : Text.g346_1.Holds a3 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g346_1.cond a3) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c346_3_k1 : Text.g346_3_k1.Holds a3 (Logic.vecFun [10001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g346_3_k1.cond a3) = .found [[10001]] by decide)
    (List.Mem.head _)

theorem text_reach_c346_3_k2 : Text.g346_3_k2.Holds a3 (Logic.vecFun [50001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g346_3_k2.cond a3) = .found [[50001]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- One offence of these articles, by the amount its paragraphs name. -/
structure Offence where
  /-- krivično djelo (član) -/
  offence : Kind
  /-- iznos koristi, štete, vrijednosti ili obaveze, in KM -/
  amount : Nat
  deriving DecidableEq, Repr

/-- The measures of a `Offence`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Offence where
  measures := Text.measures
  read s _ := s.amount
  build x := ⟨.polozaj, x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `Offence`. -/
def feat (s : Offence) : Features := ⟨s.offence⟩

/-- čl. 315 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c315_1 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 315 st. 1") Text.c315_1 []

/-- čl. 315 st. 2 clause 1, a duty with no exception written elsewhere. -/
abbrev n_c315_2_k1 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 315 st. 2 clause 1") Text.c315_2_k1 []

/-- čl. 315 st. 2 clause 2, a duty with no exception written elsewhere. -/
abbrev n_c315_2_k2 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 315 st. 2 clause 2") Text.c315_2_k2 []

/-- čl. 316 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c316_1 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 316 st. 1") Text.c316_1 []

/-- čl. 316 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c316_2 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 316 st. 2") Text.c316_2 []

/-- čl. 316 st. 3 clause 1, a duty with no exception written elsewhere. -/
abbrev n_c316_3_k1 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 316 st. 3 clause 1") Text.c316_3_k1 []

/-- čl. 316 st. 3 clause 2, a duty with no exception written elsewhere. -/
abbrev n_c316_3_k2 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 316 st. 3 clause 2") Text.c316_3_k2 []

/-- čl. 317 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c317_1 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 317 st. 1") Text.c317_1 []

/-- čl. 317 st. 2 clause 1, a duty with no exception written elsewhere. -/
abbrev n_c317_2_k1 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 317 st. 2 clause 1") Text.c317_2_k1 []

/-- čl. 317 st. 2 clause 2, a duty with no exception written elsewhere. -/
abbrev n_c317_2_k2 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 317 st. 2 clause 2") Text.c317_2_k2 []

/-- čl. 346 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c346_1 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 346 st. 1") Text.c346_1 []

/-- čl. 346 st. 3 clause 1, a duty with no exception written elsewhere. -/
abbrev n_c346_3_k1 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 346 st. 3 clause 1") Text.c346_3_k1 []

/-- čl. 346 st. 3 clause 2, a duty with no exception written elsewhere. -/
abbrev n_c346_3_k2 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 346 st. 3 clause 2") Text.c346_3_k2 []

theorem collide_c315_1_c315_2_k1 : Collide n_c315_1 n_c315_2_k1 ⟨.polozaj, 10001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 315 st. 2 clause 1 is strictly narrower than čl. 315 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c315_1_c315_2_k1 : Settled n_c315_2_k1 n_c315_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.polozaj, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c315_1_c315_2_k1 : ¬ GenuineConflict n_c315_1 n_c315_2_k1 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c315_1_c315_2_k1)

theorem collide_c315_1_c315_2_k2 : Collide n_c315_1 n_c315_2_k2 ⟨.polozaj, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 315 st. 2 clause 2 is strictly narrower than čl. 315 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c315_1_c315_2_k2 : Settled n_c315_2_k2 n_c315_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.polozaj, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c315_1_c315_2_k2 : ¬ GenuineConflict n_c315_1 n_c315_2_k2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c315_1_c315_2_k2)

theorem collide_c315_2_k1_c315_2_k2 : Collide n_c315_2_k1 n_c315_2_k2 ⟨.polozaj, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 315 st. 2 clause 2 is strictly narrower than čl. 315 st. 2 clause 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c315_2_k1_c315_2_k2 : Settled n_c315_2_k2 n_c315_2_k1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.polozaj, 10001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c315_2_k1_c315_2_k2 : ¬ GenuineConflict n_c315_2_k1 n_c315_2_k2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c315_2_k1_c315_2_k2)

theorem collide_c316_1_c316_2 : Collide n_c316_1 n_c316_2 ⟨.pronevjera, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 316 st. 2 is strictly narrower than čl. 316 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c316_1_c316_2 : Settled n_c316_2 n_c316_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.pronevjera, 301⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c316_1_c316_2 : ¬ GenuineConflict n_c316_1 n_c316_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c316_1_c316_2)

theorem collide_c316_1_c316_3_k1 : Collide n_c316_1 n_c316_3_k1 ⟨.pronevjera, 10001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 316 st. 3 clause 1 is strictly narrower than čl. 316 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c316_1_c316_3_k1 : Settled n_c316_3_k1 n_c316_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.pronevjera, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c316_1_c316_3_k1 : ¬ GenuineConflict n_c316_1 n_c316_3_k1 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c316_1_c316_3_k1)

theorem collide_c316_1_c316_3_k2 : Collide n_c316_1 n_c316_3_k2 ⟨.pronevjera, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 316 st. 3 clause 2 is strictly narrower than čl. 316 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c316_1_c316_3_k2 : Settled n_c316_3_k2 n_c316_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.pronevjera, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c316_1_c316_3_k2 : ¬ GenuineConflict n_c316_1 n_c316_3_k2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c316_1_c316_3_k2)

theorem collide_c316_3_k1_c316_3_k2 : Collide n_c316_3_k1 n_c316_3_k2 ⟨.pronevjera, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 316 st. 3 clause 2 is strictly narrower than čl. 316 st. 3 clause 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c316_3_k1_c316_3_k2 : Settled n_c316_3_k2 n_c316_3_k1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.pronevjera, 10001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c316_3_k1_c316_3_k2 : ¬ GenuineConflict n_c316_3_k1 n_c316_3_k2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c316_3_k1_c316_3_k2)

theorem collide_c317_1_c317_2_k1 : Collide n_c317_1 n_c317_2_k1 ⟨.isplata, 10001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 317 st. 2 clause 1 is strictly narrower than čl. 317 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c317_1_c317_2_k1 : Settled n_c317_2_k1 n_c317_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.isplata, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c317_1_c317_2_k1 : ¬ GenuineConflict n_c317_1 n_c317_2_k1 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c317_1_c317_2_k1)

theorem collide_c317_1_c317_2_k2 : Collide n_c317_1 n_c317_2_k2 ⟨.isplata, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 317 st. 2 clause 2 is strictly narrower than čl. 317 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c317_1_c317_2_k2 : Settled n_c317_2_k2 n_c317_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.isplata, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c317_1_c317_2_k2 : ¬ GenuineConflict n_c317_1 n_c317_2_k2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c317_1_c317_2_k2)

theorem collide_c317_2_k1_c317_2_k2 : Collide n_c317_2_k1 n_c317_2_k2 ⟨.isplata, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 317 st. 2 clause 2 is strictly narrower than čl. 317 st. 2 clause 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c317_2_k1_c317_2_k2 : Settled n_c317_2_k2 n_c317_2_k1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.isplata, 10001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c317_2_k1_c317_2_k2 : ¬ GenuineConflict n_c317_2_k1 n_c317_2_k2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c317_2_k1_c317_2_k2)

theorem collide_c346_1_c346_3_k1 : Collide n_c346_1 n_c346_3_k1 ⟨.sudija, 10001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 346 st. 3 clause 1 is strictly narrower than čl. 346 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c346_1_c346_3_k1 : Settled n_c346_3_k1 n_c346_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.sudija, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c346_1_c346_3_k1 : ¬ GenuineConflict n_c346_1 n_c346_3_k1 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c346_1_c346_3_k1)

theorem collide_c346_1_c346_3_k2 : Collide n_c346_1 n_c346_3_k2 ⟨.sudija, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 346 st. 3 clause 2 is strictly narrower than čl. 346 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c346_1_c346_3_k2 : Settled n_c346_3_k2 n_c346_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.sudija, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c346_1_c346_3_k2 : ¬ GenuineConflict n_c346_1 n_c346_3_k2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c346_1_c346_3_k2)

theorem collide_c346_3_k1_c346_3_k2 : Collide n_c346_3_k1 n_c346_3_k2 ⟨.sudija, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 346 st. 3 clause 2 is strictly narrower than čl. 346 st. 3 clause 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c346_3_k1_c346_3_k2 : Settled n_c346_3_k2 n_c346_3_k1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.sudija, 10001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c346_3_k1_c346_3_k2 : ¬ GenuineConflict n_c346_3_k1 n_c346_3_k2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c346_3_k1_c346_3_k2)

end BihLaw.Discovery.RsKzSluzba
