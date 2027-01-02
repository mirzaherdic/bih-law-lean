import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.StateKz220

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/state-kz-220.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

State Krivični zakon čl. 220, 221 and 222: penalty bands of offences in office, by the gain.

* act: Krivični zakon Bosne i Hercegovine, Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23; jurisdiction `state`, rank `law`;
  version: 37/03 with every amending act to 47/23 applied here (no official consolidated text).
* situation: One offence of these articles, by the amount its paragraphs name.
* measures: iznos koristi, štete, vrijednosti ili obaveze (KM; čl. 220 st. 2: "imovinska korist u iznosu koji prelazi 10.000 KM").
* feature `offence` (`polozaj` (svog službenog položaja), `pronevjera` (prisvoji novac, vrijednosne papire), `prevara` (podnošenjem lažnih obračuna)): krivično djelo (član) (čl. 220 st. 1: "svog službenog položaja").
* the search runs once per feature assignment (3, `assignments`), each a threshold grid.
* no gap search: The schedule compares the paragraphs of single offences, each article only with itself; acts below the first amount fall under the basic paragraph or under no offence of the article..
* reading: The outcome is the penalty band as printed, without a fine beside it. Two different bands may overlap: a raw collision means that some sentence is allowed by one and forbidden by the other, not that no sentence meets both.
* reading: A paragraph for a higher amount is strictly narrower than the one for a lower amount or none of the same article: lex specialis, not a lead.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.StateKz220

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Krivični zakon Bosne i Hercegovine (Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23). -/
def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Krivični zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23", article }

/-- krivično djelo (član) (čl. 220 st. 1: "svog službenog položaja"). -/
inductive Kind where
  /-- svog službenog položaja (čl. 220 st. 1) -/
  | polozaj
  /-- prisvoji novac, vrijednosne papire (čl. 221 st. 1) -/
  | pronevjera
  /-- podnošenjem lažnih obračuna (čl. 222 st. 1) -/
  | prevara
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- krivično djelo (član) (čl. 220 st. 1: "svog službenog položaja") -/
  offence : Kind
  deriving DecidableEq, Repr

/-- offence = polozaj -/
def a0 : Features := ⟨.polozaj⟩
/-- offence = pronevjera -/
def a1 : Features := ⟨.pronevjera⟩
/-- offence = prevara -/
def a2 : Features := ⟨.prevara⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the penalty band. -/
inductive Outcome where
  /-- kaznom zatvora od šest mjeseci do pet godina -/
  | m6to5
  /-- kaznom zatvora od jedne do deset godina -/
  | y1to10
  /-- kaznom zatvora najmanje tri godine -/
  | min3
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "iznos koristi, štete, vrijednosti ili obaveze", unit := "KM" }]

/-- čl. 220 st. 1, its own conditions: "Službena ili odgovorna osoba u institucijama Bosne i Hercegovine, koja iskorištavanjem svog službenog položaja ili ovlaštenja, prekoračivši granice svog službenog ovlaštenja ili ne izvršivši svoje službene dužnosti, pribavi sebi ili drugom kakvu korist, drugom nanese kakvu štetu ili teže povrijedi prava drugog, kaznit će se kaznom zatvora od šest mjeseci do pet godina." -/
def c220_1 : FRule Features Outcome :=
  ⟨"čl. 220 st. 1", [⟨fun f => decide (f.offence = .polozaj), .always⟩], Outcome.m6to5⟩
def g220_1 : FRule Features Outcome := c220_1
/-- čl. 220 st. 2, its own conditions: "Ako je krivičnim djelom iz stava 1. ovog člana pribavljena imovinska korist u iznosu koji prelazi 10.000 KM, učinilac će se kazniti kaznom zatvora od jedne do deset godina." -/
def c220_2 : FRule Features Outcome :=
  ⟨"čl. 220 st. 2", [⟨fun f => decide (f.offence = .polozaj), (.atom (.cmp 0 .gt 10000 "KM"))⟩], Outcome.y1to10⟩
def g220_2 : FRule Features Outcome := c220_2
/-- čl. 220 st. 3, its own conditions: "Ako je krivičnim djelom iz stava 1. ovog člana pribavljena imovinska korist u iznosu koji prelazi 50.000 KM, učinilac će se kazniti kaznom zatvora najmanje tri godine." -/
def c220_3 : FRule Features Outcome :=
  ⟨"čl. 220 st. 3", [⟨fun f => decide (f.offence = .polozaj), (.atom (.cmp 0 .gt 50000 "KM"))⟩], Outcome.min3⟩
def g220_3 : FRule Features Outcome := c220_3
/-- čl. 221 st. 1, its own conditions: "Ko s ciljem da sebi ili drugom pribavi protupravnu imovinsku korist prisvoji novac, vrijednosne papire ili druge pokretne stvari koje su mu povjerene u službi ili uopće na položaju u institucijama Bosne i Hercegovine, kaznit će se kaznom zatvora od šest mjeseci do pet godina." -/
def c221_1 : FRule Features Outcome :=
  ⟨"čl. 221 st. 1", [⟨fun f => decide (f.offence = .pronevjera), .always⟩], Outcome.m6to5⟩
def g221_1 : FRule Features Outcome := c221_1
/-- čl. 221 st. 2, its own conditions: "Ako je krivičnim djelom iz stava 1. ovog člana pribavljena imovinska korist u iznosu koji prelazi 10.000 KM, učinilac će se kazniti kaznom zatvora od jedne do deset godina." -/
def c221_2 : FRule Features Outcome :=
  ⟨"čl. 221 st. 2", [⟨fun f => decide (f.offence = .pronevjera), (.atom (.cmp 0 .gt 10000 "KM"))⟩], Outcome.y1to10⟩
def g221_2 : FRule Features Outcome := c221_2
/-- čl. 221 st. 3, its own conditions: "Ako je krivičnim djelom iz stava 1. ovog člana pribavljena imovinska korist u iznosu koji prelazi 50.000 KM, učinilac će se kazniti kaznom zatvora najmanje tri godine." -/
def c221_3 : FRule Features Outcome :=
  ⟨"čl. 221 st. 3", [⟨fun f => decide (f.offence = .pronevjera), (.atom (.cmp 0 .gt 50000 "KM"))⟩], Outcome.min3⟩
def g221_3 : FRule Features Outcome := c221_3
/-- čl. 222 st. 1, its own conditions: "Službena ili odgovorna osoba u institucijama Bosne i Hercegovine koja s ciljem da sebi ili drugom pribavi protupravnu imovinsku korist, podnošenjem lažnih obračuna ili na drugi način dovede u zabludu ovlaštenu osobu da izvrši nezakonitu isplatu, kaznit će se kaznom zatvora od šest mjeseci do pet godina." -/
def c222_1 : FRule Features Outcome :=
  ⟨"čl. 222 st. 1", [⟨fun f => decide (f.offence = .prevara), .always⟩], Outcome.m6to5⟩
def g222_1 : FRule Features Outcome := c222_1
/-- čl. 222 st. 2, its own conditions: "Ako je krivičnim djelom iz stava 1. ovog člana pribavljena imovinska korist u iznosu koji prelazi 10.000 KM, učinilac će se kazniti kaznom zatvora od jedne do deset godina." -/
def c222_2 : FRule Features Outcome :=
  ⟨"čl. 222 st. 2", [⟨fun f => decide (f.offence = .prevara), (.atom (.cmp 0 .gt 10000 "KM"))⟩], Outcome.y1to10⟩
def g222_2 : FRule Features Outcome := c222_2
/-- čl. 222 st. 3, its own conditions: "Ako je krivičnim djelom iz stava 1. ovog člana pribavljena imovinska korist u iznosu koji prelazi 50.000 KM, učinilac će se kazniti kaznom zatvora najmanje tri godine." -/
def c222_3 : FRule Features Outcome :=
  ⟨"čl. 222 st. 3", [⟨fun f => decide (f.offence = .prevara), (.atom (.cmp 0 .gt 50000 "KM"))⟩], Outcome.min3⟩
def g222_3 : FRule Features Outcome := c222_3

def rules : List (FRule Features Outcome) :=
  [g220_1, g220_2, g220_3, g221_1, g221_2, g221_3, g222_1, g222_2, g222_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([10001], "čl. 220 st. 1", "čl. 220 st. 2"),
      ([10001], "čl. 220 st. 2", "čl. 220 st. 1"),
      ([50001], "čl. 220 st. 1", "čl. 220 st. 2"),
      ([50001], "čl. 220 st. 1", "čl. 220 st. 3"),
      ([50001], "čl. 220 st. 2", "čl. 220 st. 1"),
      ([50001], "čl. 220 st. 2", "čl. 220 st. 3"),
      ([50001], "čl. 220 st. 3", "čl. 220 st. 1"),
      ([50001], "čl. 220 st. 3", "čl. 220 st. 2")] := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([10001], "čl. 221 st. 1", "čl. 221 st. 2"),
      ([10001], "čl. 221 st. 2", "čl. 221 st. 1"),
      ([50001], "čl. 221 st. 1", "čl. 221 st. 2"),
      ([50001], "čl. 221 st. 1", "čl. 221 st. 3"),
      ([50001], "čl. 221 st. 2", "čl. 221 st. 1"),
      ([50001], "čl. 221 st. 2", "čl. 221 st. 3"),
      ([50001], "čl. 221 st. 3", "čl. 221 st. 1"),
      ([50001], "čl. 221 st. 3", "čl. 221 st. 2")] := by decide

/-- Text, a2: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) =
    .found [([10001], "čl. 222 st. 1", "čl. 222 st. 2"),
      ([10001], "čl. 222 st. 2", "čl. 222 st. 1"),
      ([50001], "čl. 222 st. 1", "čl. 222 st. 2"),
      ([50001], "čl. 222 st. 1", "čl. 222 st. 3"),
      ([50001], "čl. 222 st. 2", "čl. 222 st. 1"),
      ([50001], "čl. 222 st. 2", "čl. 222 st. 3"),
      ([50001], "čl. 222 st. 3", "čl. 222 st. 1"),
      ([50001], "čl. 222 st. 3", "čl. 222 st. 2")] := by decide

theorem text_reach_c220_1 : Text.g220_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g220_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c220_2 : Text.g220_2.Holds a0 (Logic.vecFun [10001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g220_2.cond a0) = .found [[10001]] by decide)
    (List.Mem.head _)

theorem text_reach_c220_3 : Text.g220_3.Holds a0 (Logic.vecFun [50001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g220_3.cond a0) = .found [[50001]] by decide)
    (List.Mem.head _)

theorem text_reach_c221_1 : Text.g221_1.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g221_1.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c221_2 : Text.g221_2.Holds a1 (Logic.vecFun [10001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g221_2.cond a1) = .found [[10001]] by decide)
    (List.Mem.head _)

theorem text_reach_c221_3 : Text.g221_3.Holds a1 (Logic.vecFun [50001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g221_3.cond a1) = .found [[50001]] by decide)
    (List.Mem.head _)

theorem text_reach_c222_1 : Text.g222_1.Holds a2 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g222_1.cond a2) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c222_2 : Text.g222_2.Holds a2 (Logic.vecFun [10001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g222_2.cond a2) = .found [[10001]] by decide)
    (List.Mem.head _)

theorem text_reach_c222_3 : Text.g222_3.Holds a2 (Logic.vecFun [50001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g222_3.cond a2) = .found [[50001]] by decide)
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

/-- čl. 220 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c220_1 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 220 st. 1") Text.c220_1 []

/-- čl. 220 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c220_2 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 220 st. 2") Text.c220_2 []

/-- čl. 220 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c220_3 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 220 st. 3") Text.c220_3 []

/-- čl. 221 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c221_1 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 221 st. 1") Text.c221_1 []

/-- čl. 221 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c221_2 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 221 st. 2") Text.c221_2 []

/-- čl. 221 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c221_3 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 221 st. 3") Text.c221_3 []

/-- čl. 222 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c222_1 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 222 st. 1") Text.c222_1 []

/-- čl. 222 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c222_2 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 222 st. 2") Text.c222_2 []

/-- čl. 222 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c222_3 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 222 st. 3") Text.c222_3 []

theorem collide_c220_1_c220_2 : Collide n_c220_1 n_c220_2 ⟨.polozaj, 10001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 220 st. 2 is strictly narrower than čl. 220 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c220_1_c220_2 : Settled n_c220_2 n_c220_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.polozaj, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c220_1_c220_2 : ¬ GenuineConflict n_c220_1 n_c220_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c220_1_c220_2)

theorem collide_c220_1_c220_3 : Collide n_c220_1 n_c220_3 ⟨.polozaj, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 220 st. 3 is strictly narrower than čl. 220 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c220_1_c220_3 : Settled n_c220_3 n_c220_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.polozaj, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c220_1_c220_3 : ¬ GenuineConflict n_c220_1 n_c220_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c220_1_c220_3)

theorem collide_c220_2_c220_3 : Collide n_c220_2 n_c220_3 ⟨.polozaj, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 220 st. 3 is strictly narrower than čl. 220 st. 2 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c220_2_c220_3 : Settled n_c220_3 n_c220_2 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.polozaj, 10001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c220_2_c220_3 : ¬ GenuineConflict n_c220_2 n_c220_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c220_2_c220_3)

theorem collide_c221_1_c221_2 : Collide n_c221_1 n_c221_2 ⟨.pronevjera, 10001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 221 st. 2 is strictly narrower than čl. 221 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c221_1_c221_2 : Settled n_c221_2 n_c221_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.pronevjera, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c221_1_c221_2 : ¬ GenuineConflict n_c221_1 n_c221_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c221_1_c221_2)

theorem collide_c221_1_c221_3 : Collide n_c221_1 n_c221_3 ⟨.pronevjera, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 221 st. 3 is strictly narrower than čl. 221 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c221_1_c221_3 : Settled n_c221_3 n_c221_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.pronevjera, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c221_1_c221_3 : ¬ GenuineConflict n_c221_1 n_c221_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c221_1_c221_3)

theorem collide_c221_2_c221_3 : Collide n_c221_2 n_c221_3 ⟨.pronevjera, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 221 st. 3 is strictly narrower than čl. 221 st. 2 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c221_2_c221_3 : Settled n_c221_3 n_c221_2 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.pronevjera, 10001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c221_2_c221_3 : ¬ GenuineConflict n_c221_2 n_c221_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c221_2_c221_3)

theorem collide_c222_1_c222_2 : Collide n_c222_1 n_c222_2 ⟨.prevara, 10001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 222 st. 2 is strictly narrower than čl. 222 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c222_1_c222_2 : Settled n_c222_2 n_c222_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.prevara, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c222_1_c222_2 : ¬ GenuineConflict n_c222_1 n_c222_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c222_1_c222_2)

theorem collide_c222_1_c222_3 : Collide n_c222_1 n_c222_3 ⟨.prevara, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 222 st. 3 is strictly narrower than čl. 222 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c222_1_c222_3 : Settled n_c222_3 n_c222_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.prevara, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c222_1_c222_3 : ¬ GenuineConflict n_c222_1 n_c222_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c222_1_c222_3)

theorem collide_c222_2_c222_3 : Collide n_c222_2 n_c222_3 ⟨.prevara, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 222 st. 3 is strictly narrower than čl. 222 st. 2 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c222_2_c222_3 : Settled n_c222_3 n_c222_2 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.prevara, 10001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c222_2_c222_3 : ¬ GenuineConflict n_c222_2 n_c222_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c222_2_c222_3)

end BihLaw.Discovery.StateKz220
