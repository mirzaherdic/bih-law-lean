import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BrckoKzSluzba

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/brcko-kz-sluzba.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Brčko Krivični zakon čl. 235a, 288, 378, 379 and 389: penalty bands by the gain, value or damage.

* act: Krivični zakon Brčko distrikta Bosne i Hercegovine, Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24; jurisdiction `brcko`, rank `law`;
  version: 19/20 (consolidated by the Assembly's Legislative Commission) with 3/24 and 14/24 applied here.
* situation: One offence of these articles, by the amount its paragraphs name.
* measures: iznos koristi, štete, vrijednosti ili obaveze (KM; čl. 379 st. 2: "imovinska korist koja prelazi 10.000 KM").
* feature `offence` (`polozaj` (iskorištavanjem svog položaja ili ovlaštenja), `prevara` (lažnim prikazivanjem ili prikrivanjem činjenica), `pronevjera` (protivpravno prisvoji novac), `isplata` (podnošenjem lažnih obračuna), `racunar` (računarski podatak ili program)): krivično djelo (član) (čl. 235a st. 1: "iskorištavanjem svog položaja ili ovlaštenja").
* the search runs once per feature assignment (5, `assignments`), each a threshold grid.
* no gap search: The schedule compares the paragraphs of single offences, each article only with itself; acts below the first amount fall under the basic paragraph or under no offence of the article..
* reading: The outcome is the penalty band as printed, without a fine beside it. Two different bands may overlap: a raw collision means that some sentence is allowed by one and forbidden by the other, not that no sentence meets both.
* reading: A paragraph for a higher amount is strictly narrower than the one for a lower amount or none of the same article: lex specialis, not a lead.
* reading: Čl. 378 st. 2 also asks for the aim to obtain a small value; it is left out of the rule and only makes the paragraph narrower.
* not modelled (unsupported): čl. 288 st. 3, "Ako je šteta male vrijednosti": 'mala vrijednost' has no amount in the act.
* not modelled (unsupported): čl. 389 st. 4, "samo s ciljem da drugoga ošteti": another aim, no amount; read by hand.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BrckoKzSluzba

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Krivični zakon Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24). -/
def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Krivični zakon Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24", article }

/-- krivično djelo (član) (čl. 235a st. 1: "iskorištavanjem svog položaja ili ovlaštenja"). -/
inductive Kind where
  /-- iskorištavanjem svog položaja ili ovlaštenja (čl. 235a st. 1) -/
  | polozaj
  /-- lažnim prikazivanjem ili prikrivanjem činjenica (čl. 288 st. 1) -/
  | prevara
  /-- protivpravno prisvoji novac (čl. 378 st. 1) -/
  | pronevjera
  /-- podnošenjem lažnih obračuna (čl. 379 st. 1) -/
  | isplata
  /-- računarski podatak ili program (čl. 389 st. 1) -/
  | racunar
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- krivično djelo (član) (čl. 235a st. 1: "iskorištavanjem svog položaja ili ovlaštenja") -/
  offence : Kind
  deriving DecidableEq, Repr

/-- offence = polozaj -/
def a0 : Features := ⟨.polozaj⟩
/-- offence = prevara -/
def a1 : Features := ⟨.prevara⟩
/-- offence = pronevjera -/
def a2 : Features := ⟨.pronevjera⟩
/-- offence = isplata -/
def a3 : Features := ⟨.isplata⟩
/-- offence = racunar -/
def a4 : Features := ⟨.racunar⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the penalty band. -/
inductive Outcome where
  /-- kaznom zatvora od šest mjeseci do tri godine -/
  | m6to3
  /-- kaznom zatvora od jedne do pet godina -/
  | y1to5
  /-- kaznom zatvora od dvije do deset godina -/
  | y2to10
  /-- kaznom zatvora do tri godine -/
  | upto3
  /-- kaznom zatvora od šest mjeseci do pet godina -/
  | m6to5
  /-- zatvorom do jedne godine -/
  | upto1
  /-- kaznom zatvora od jedne do osam godina -/
  | y1to8
  /-- zatvorom od dvije godine do deset godina -/
  | y2to10z
  /-- kaznom zatvora od jedne do deset godina -/
  | y1to10
  /-- kaznom zatvora najmanje tri godine -/
  | min3
  /-- kaznom zatvora od dvije do dvanaest godina -/
  | y2to12
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "iznos koristi, štete, vrijednosti ili obaveze", unit := "KM" }]

/-- čl. 235a st. 1, its own conditions: "Odgovorno lice koje iskorištavanjem svog položaja ili ovlaštenja, prekoračenjem granica svog ovlaštenja ili nevršenjem svoje dužnosti pribavi sebi ili drugom fizičkom ili pravnom licu protivpravnu korist ili drugom nanese imovinsku štetu, ukoliko time nisu ostvarena obilježja nekog drugog krivičnog djela, kaznit će se kaznom zatvora od šest mjeseci do tri godine." -/
def c235a_1 : FRule Features Outcome :=
  ⟨"čl. 235a st. 1", [⟨fun f => decide (f.offence = .polozaj), .always⟩], Outcome.m6to3⟩
def g235a_1 : FRule Features Outcome := c235a_1
/-- čl. 235a st. 2 clause 1, its own conditions: "Ako je izvršenjem djela iz stava 1 ovog člana pribavljena imovinska korist koja prelazi iznos od 10.000 KM, učinilac će se kazniti kaznom zatvora od jedne do pet godina i novčanom kaznom" -/
def c235a_2_k1 : FRule Features Outcome :=
  ⟨"čl. 235a st. 2 clause 1", [⟨fun f => decide (f.offence = .polozaj), (.atom (.cmp 0 .gt 10000 "KM"))⟩], Outcome.y1to5⟩
def g235a_2_k1 : FRule Features Outcome := c235a_2_k1
/-- čl. 235a st. 2 clause 2, its own conditions: "ako taj iznos prelazi 50.000 KM, kaznom zatvora od dvije do deset godina." -/
def c235a_2_k2 : FRule Features Outcome :=
  ⟨"čl. 235a st. 2 clause 2", [⟨fun f => decide (f.offence = .polozaj), (.atom (.cmp 0 .gt 50000 "KM"))⟩], Outcome.y2to10⟩
def g235a_2_k2 : FRule Features Outcome := c235a_2_k2
/-- čl. 288 st. 1, its own conditions: "Ko s ciljem da sebi ili drugome pribavi protivpravnu imovinsku korist dovede koga lažnim prikazivanjem ili prikrivanjem činjenica u zabludu ili ga održava u zabludi i time ga navede da na štetu svoje ili tuđe imovine što učini ili ne učini, kaznit će se kaznom zatvora do tri godine." -/
def c288_1 : FRule Features Outcome :=
  ⟨"čl. 288 st. 1", [⟨fun f => decide (f.offence = .prevara), .always⟩], Outcome.upto3⟩
def g288_1 : FRule Features Outcome := c288_1
/-- čl. 288 st. 2, its own conditions: "Ako šteta prelazi 30.000 KM, a učinilac je postupao s ciljem pribavljanja imovinske koristi takve vrijednosti, kaznit će se kaznom zatvora od šest mjeseci do pet godina." -/
def c288_2 : FRule Features Outcome :=
  ⟨"čl. 288 st. 2", [⟨fun f => decide (f.offence = .prevara), (.atom (.cmp 0 .gt 30000 "KM"))⟩], Outcome.m6to5⟩
def g288_2 : FRule Features Outcome := c288_2
/-- čl. 378 st. 1, its own conditions: "Ko protivpravno prisvoji novac, vrijednosne papire ili druge pokretne stvari koje su mu povjerene u službi ili uopće na radu u institucijama Brčko distrikta BiH ili pravnom licu, kaznit će se kaznom zatvora od šest mjeseci do pet godina." -/
def c378_1 : FRule Features Outcome :=
  ⟨"čl. 378 st. 1", [⟨fun f => decide (f.offence = .pronevjera), .always⟩], Outcome.m6to5⟩
def g378_1 : FRule Features Outcome := c378_1
/-- čl. 378 st. 2, its own conditions: "Ako vrijednost pronevjerenih stvari iz stava 1 ovog člana ne prelazi iznos od 500 KM, a izvršilac je postupao s ciljem da pribavi malu vrijednost, kaznit će se novčanom kaznom ili zatvorom do jedne godine." -/
def c378_2 : FRule Features Outcome :=
  ⟨"čl. 378 st. 2", [⟨fun f => decide (f.offence = .pronevjera), (.atom (.cmp 0 .le 500 "KM"))⟩], Outcome.upto1⟩
def g378_2 : FRule Features Outcome := c378_2
/-- čl. 378 st. 3 clause 1, its own conditions: "Ako je djelom iz stava 1 ovog člana pribavljena imovinska korist u iznosu koji prelazi iznos od 10.000 KM izvršilac će se kazniti kaznom zatvora od jedne do osam godina" -/
def c378_3_k1 : FRule Features Outcome :=
  ⟨"čl. 378 st. 3 clause 1", [⟨fun f => decide (f.offence = .pronevjera), (.atom (.cmp 0 .gt 10000 "KM"))⟩], Outcome.y1to8⟩
def g378_3_k1 : FRule Features Outcome := c378_3_k1
/-- čl. 378 st. 3 clause 2, its own conditions: "ako taj iznos prelazi 50.000 KM, kaznit će se zatvorom od dvije godine do deset godina." -/
def c378_3_k2 : FRule Features Outcome :=
  ⟨"čl. 378 st. 3 clause 2", [⟨fun f => decide (f.offence = .pronevjera), (.atom (.cmp 0 .gt 50000 "KM"))⟩], Outcome.y2to10z⟩
def g378_3_k2 : FRule Features Outcome := c378_3_k2
/-- čl. 379 st. 1, its own conditions: "Službeno ili odgovorno lice u Brčko distriktu koje s ciljem da sebi ili drugome pribavi protivpravnu imovinsku korist, podnošenjem lažnih obračuna ili na drugi način dovede u zabludu ovlašteno lice da učini nezakonitu isplatu, kaznit će se kaznom zatvora od šest mjeseci do pet godina." -/
def c379_1 : FRule Features Outcome :=
  ⟨"čl. 379 st. 1", [⟨fun f => decide (f.offence = .isplata), .always⟩], Outcome.m6to5⟩
def g379_1 : FRule Features Outcome := c379_1
/-- čl. 379 st. 2, its own conditions: "Ako je krivičnim djelom iz stava 1 ovoga člana pribavljena imovinska korist koja prelazi 10.000 KM, počinilac će se kazniti kaznom zatvora od jedne do deset godina." -/
def c379_2 : FRule Features Outcome :=
  ⟨"čl. 379 st. 2", [⟨fun f => decide (f.offence = .isplata), (.atom (.cmp 0 .gt 10000 "KM"))⟩], Outcome.y1to10⟩
def g379_2 : FRule Features Outcome := c379_2
/-- čl. 379 st. 3, its own conditions: "Ako je krivičnim djelom iz stava 1 ovoga člana pribavljena imovinska korist koja prelazi 50.000 KM, počinilac će se kazniti kaznom zatvora najmanje tri godine." -/
def c379_3 : FRule Features Outcome :=
  ⟨"čl. 379 st. 3", [⟨fun f => decide (f.offence = .isplata), (.atom (.cmp 0 .gt 50000 "KM"))⟩], Outcome.min3⟩
def g379_3 : FRule Features Outcome := c379_3
/-- čl. 389 st. 1, its own conditions: "Ko neovlašteno unese, ošteti, izmijeni ili prikrije računarski podatak ili program ili na drugi način utiče na ishod elektroničke obrade podataka s ciljem da sebi ili drugome pribavi protivpravnu imovinsku korist i time drugome prouzrokuje imovinsku štetu, kaznit će se kaznom zatvora od šest mjeseci do pet godina." -/
def c389_1 : FRule Features Outcome :=
  ⟨"čl. 389 st. 1", [⟨fun f => decide (f.offence = .racunar), .always⟩], Outcome.m6to5⟩
def g389_1 : FRule Features Outcome := c389_1
/-- čl. 389 st. 2, its own conditions: "Ako je krivičnim djelom iz stava 1 ovoga člana pribavljena imovinska korist koja prelazi 10.000 KM, počinilac će se kazniti kaznom zatvora od dvije do deset godina." -/
def c389_2 : FRule Features Outcome :=
  ⟨"čl. 389 st. 2", [⟨fun f => decide (f.offence = .racunar), (.atom (.cmp 0 .gt 10000 "KM"))⟩], Outcome.y2to10⟩
def g389_2 : FRule Features Outcome := c389_2
/-- čl. 389 st. 3, its own conditions: "Ako je krivičnim djelom iz stava 1 ovoga člana pribavljena imovinska korist koja prelazi 50.000 KM, počinilac će se kazniti kaznom zatvora od dvije do dvanaest godina." -/
def c389_3 : FRule Features Outcome :=
  ⟨"čl. 389 st. 3", [⟨fun f => decide (f.offence = .racunar), (.atom (.cmp 0 .gt 50000 "KM"))⟩], Outcome.y2to12⟩
def g389_3 : FRule Features Outcome := c389_3

def rules : List (FRule Features Outcome) :=
  [g235a_1, g235a_2_k1, g235a_2_k2, g288_1, g288_2, g378_1, g378_2, g378_3_k1, g378_3_k2, g379_1, g379_2, g379_3, g389_1, g389_2, g389_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([10001], "čl. 235a st. 1", "čl. 235a st. 2 clause 1"),
      ([10001], "čl. 235a st. 2 clause 1", "čl. 235a st. 1"),
      ([50001], "čl. 235a st. 1", "čl. 235a st. 2 clause 1"),
      ([50001], "čl. 235a st. 1", "čl. 235a st. 2 clause 2"),
      ([50001], "čl. 235a st. 2 clause 1", "čl. 235a st. 1"),
      ([50001], "čl. 235a st. 2 clause 1", "čl. 235a st. 2 clause 2"),
      ([50001], "čl. 235a st. 2 clause 2", "čl. 235a st. 1"),
      ([50001], "čl. 235a st. 2 clause 2", "čl. 235a st. 2 clause 1")] := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([30001], "čl. 288 st. 1", "čl. 288 st. 2"),
      ([30001], "čl. 288 st. 2", "čl. 288 st. 1")] := by decide

/-- Text, a2: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) =
    .found [([0], "čl. 378 st. 1", "čl. 378 st. 2"),
      ([0], "čl. 378 st. 2", "čl. 378 st. 1"),
      ([10001], "čl. 378 st. 1", "čl. 378 st. 3 clause 1"),
      ([10001], "čl. 378 st. 3 clause 1", "čl. 378 st. 1"),
      ([50001], "čl. 378 st. 1", "čl. 378 st. 3 clause 1"),
      ([50001], "čl. 378 st. 1", "čl. 378 st. 3 clause 2"),
      ([50001], "čl. 378 st. 3 clause 1", "čl. 378 st. 1"),
      ([50001], "čl. 378 st. 3 clause 1", "čl. 378 st. 3 clause 2"),
      ([50001], "čl. 378 st. 3 clause 2", "čl. 378 st. 1"),
      ([50001], "čl. 378 st. 3 clause 2", "čl. 378 st. 3 clause 1")] := by decide

/-- Text, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) =
    .found [([10001], "čl. 379 st. 1", "čl. 379 st. 2"),
      ([10001], "čl. 379 st. 2", "čl. 379 st. 1"),
      ([50001], "čl. 379 st. 1", "čl. 379 st. 2"),
      ([50001], "čl. 379 st. 1", "čl. 379 st. 3"),
      ([50001], "čl. 379 st. 2", "čl. 379 st. 1"),
      ([50001], "čl. 379 st. 2", "čl. 379 st. 3"),
      ([50001], "čl. 379 st. 3", "čl. 379 st. 1"),
      ([50001], "čl. 379 st. 3", "čl. 379 st. 2")] := by decide

/-- Text, a4: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_4 : checkOverlaps (Text.schedule.at a4) =
    .found [([10001], "čl. 389 st. 1", "čl. 389 st. 2"),
      ([10001], "čl. 389 st. 2", "čl. 389 st. 1"),
      ([50001], "čl. 389 st. 1", "čl. 389 st. 2"),
      ([50001], "čl. 389 st. 1", "čl. 389 st. 3"),
      ([50001], "čl. 389 st. 2", "čl. 389 st. 1"),
      ([50001], "čl. 389 st. 2", "čl. 389 st. 3"),
      ([50001], "čl. 389 st. 3", "čl. 389 st. 1"),
      ([50001], "čl. 389 st. 3", "čl. 389 st. 2")] := by decide

theorem text_reach_c235a_1 : Text.g235a_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g235a_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c235a_2_k1 : Text.g235a_2_k1.Holds a0 (Logic.vecFun [10001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g235a_2_k1.cond a0) = .found [[10001]] by decide)
    (List.Mem.head _)

theorem text_reach_c235a_2_k2 : Text.g235a_2_k2.Holds a0 (Logic.vecFun [50001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g235a_2_k2.cond a0) = .found [[50001]] by decide)
    (List.Mem.head _)

theorem text_reach_c288_1 : Text.g288_1.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g288_1.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c288_2 : Text.g288_2.Holds a1 (Logic.vecFun [30001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g288_2.cond a1) = .found [[30001]] by decide)
    (List.Mem.head _)

theorem text_reach_c378_1 : Text.g378_1.Holds a2 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g378_1.cond a2) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c378_2 : Text.g378_2.Holds a2 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g378_2.cond a2) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c378_3_k1 : Text.g378_3_k1.Holds a2 (Logic.vecFun [10001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g378_3_k1.cond a2) = .found [[10001]] by decide)
    (List.Mem.head _)

theorem text_reach_c378_3_k2 : Text.g378_3_k2.Holds a2 (Logic.vecFun [50001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g378_3_k2.cond a2) = .found [[50001]] by decide)
    (List.Mem.head _)

theorem text_reach_c379_1 : Text.g379_1.Holds a3 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g379_1.cond a3) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c379_2 : Text.g379_2.Holds a3 (Logic.vecFun [10001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g379_2.cond a3) = .found [[10001]] by decide)
    (List.Mem.head _)

theorem text_reach_c379_3 : Text.g379_3.Holds a3 (Logic.vecFun [50001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g379_3.cond a3) = .found [[50001]] by decide)
    (List.Mem.head _)

theorem text_reach_c389_1 : Text.g389_1.Holds a4 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g389_1.cond a4) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c389_2 : Text.g389_2.Holds a4 (Logic.vecFun [10001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g389_2.cond a4) = .found [[10001]] by decide)
    (List.Mem.head _)

theorem text_reach_c389_3 : Text.g389_3.Holds a4 (Logic.vecFun [50001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g389_3.cond a4) = .found [[50001]] by decide)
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

/-- čl. 235a st. 1, a duty with no exception written elsewhere. -/
abbrev n_c235a_1 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 235a st. 1") Text.c235a_1 []

/-- čl. 235a st. 2 clause 1, a duty with no exception written elsewhere. -/
abbrev n_c235a_2_k1 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 235a st. 2 clause 1") Text.c235a_2_k1 []

/-- čl. 235a st. 2 clause 2, a duty with no exception written elsewhere. -/
abbrev n_c235a_2_k2 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 235a st. 2 clause 2") Text.c235a_2_k2 []

/-- čl. 288 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c288_1 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 288 st. 1") Text.c288_1 []

/-- čl. 288 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c288_2 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 288 st. 2") Text.c288_2 []

/-- čl. 378 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c378_1 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 378 st. 1") Text.c378_1 []

/-- čl. 378 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c378_2 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 378 st. 2") Text.c378_2 []

/-- čl. 378 st. 3 clause 1, a duty with no exception written elsewhere. -/
abbrev n_c378_3_k1 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 378 st. 3 clause 1") Text.c378_3_k1 []

/-- čl. 378 st. 3 clause 2, a duty with no exception written elsewhere. -/
abbrev n_c378_3_k2 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 378 st. 3 clause 2") Text.c378_3_k2 []

/-- čl. 379 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c379_1 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 379 st. 1") Text.c379_1 []

/-- čl. 379 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c379_2 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 379 st. 2") Text.c379_2 []

/-- čl. 379 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c379_3 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 379 st. 3") Text.c379_3 []

/-- čl. 389 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c389_1 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 389 st. 1") Text.c389_1 []

/-- čl. 389 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c389_2 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 389 st. 2") Text.c389_2 []

/-- čl. 389 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c389_3 : Norm Offence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 389 st. 3") Text.c389_3 []

theorem collide_c235a_1_c235a_2_k1 : Collide n_c235a_1 n_c235a_2_k1 ⟨.polozaj, 10001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 235a st. 2 clause 1 is strictly narrower than čl. 235a st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c235a_1_c235a_2_k1 : Settled n_c235a_2_k1 n_c235a_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.polozaj, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c235a_1_c235a_2_k1 : ¬ GenuineConflict n_c235a_1 n_c235a_2_k1 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c235a_1_c235a_2_k1)

theorem collide_c235a_1_c235a_2_k2 : Collide n_c235a_1 n_c235a_2_k2 ⟨.polozaj, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 235a st. 2 clause 2 is strictly narrower than čl. 235a st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c235a_1_c235a_2_k2 : Settled n_c235a_2_k2 n_c235a_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.polozaj, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c235a_1_c235a_2_k2 : ¬ GenuineConflict n_c235a_1 n_c235a_2_k2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c235a_1_c235a_2_k2)

theorem collide_c235a_2_k1_c235a_2_k2 : Collide n_c235a_2_k1 n_c235a_2_k2 ⟨.polozaj, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 235a st. 2 clause 2 is strictly narrower than čl. 235a st. 2 clause 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c235a_2_k1_c235a_2_k2 : Settled n_c235a_2_k2 n_c235a_2_k1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.polozaj, 10001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c235a_2_k1_c235a_2_k2 : ¬ GenuineConflict n_c235a_2_k1 n_c235a_2_k2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c235a_2_k1_c235a_2_k2)

theorem collide_c288_1_c288_2 : Collide n_c288_1 n_c288_2 ⟨.prevara, 30001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 288 st. 2 is strictly narrower than čl. 288 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c288_1_c288_2 : Settled n_c288_2 n_c288_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.prevara, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c288_1_c288_2 : ¬ GenuineConflict n_c288_1 n_c288_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c288_1_c288_2)

theorem collide_c378_1_c378_2 : Collide n_c378_1 n_c378_2 ⟨.pronevjera, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 378 st. 2 is strictly narrower than čl. 378 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c378_1_c378_2 : Settled n_c378_2 n_c378_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.pronevjera, 501⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c378_1_c378_2 : ¬ GenuineConflict n_c378_1 n_c378_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c378_1_c378_2)

theorem collide_c378_1_c378_3_k1 : Collide n_c378_1 n_c378_3_k1 ⟨.pronevjera, 10001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 378 st. 3 clause 1 is strictly narrower than čl. 378 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c378_1_c378_3_k1 : Settled n_c378_3_k1 n_c378_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.pronevjera, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c378_1_c378_3_k1 : ¬ GenuineConflict n_c378_1 n_c378_3_k1 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c378_1_c378_3_k1)

theorem collide_c378_1_c378_3_k2 : Collide n_c378_1 n_c378_3_k2 ⟨.pronevjera, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 378 st. 3 clause 2 is strictly narrower than čl. 378 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c378_1_c378_3_k2 : Settled n_c378_3_k2 n_c378_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.pronevjera, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c378_1_c378_3_k2 : ¬ GenuineConflict n_c378_1 n_c378_3_k2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c378_1_c378_3_k2)

theorem collide_c378_3_k1_c378_3_k2 : Collide n_c378_3_k1 n_c378_3_k2 ⟨.pronevjera, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 378 st. 3 clause 2 is strictly narrower than čl. 378 st. 3 clause 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c378_3_k1_c378_3_k2 : Settled n_c378_3_k2 n_c378_3_k1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.pronevjera, 10001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c378_3_k1_c378_3_k2 : ¬ GenuineConflict n_c378_3_k1 n_c378_3_k2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c378_3_k1_c378_3_k2)

theorem collide_c379_1_c379_2 : Collide n_c379_1 n_c379_2 ⟨.isplata, 10001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 379 st. 2 is strictly narrower than čl. 379 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c379_1_c379_2 : Settled n_c379_2 n_c379_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.isplata, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c379_1_c379_2 : ¬ GenuineConflict n_c379_1 n_c379_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c379_1_c379_2)

theorem collide_c379_1_c379_3 : Collide n_c379_1 n_c379_3 ⟨.isplata, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 379 st. 3 is strictly narrower than čl. 379 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c379_1_c379_3 : Settled n_c379_3 n_c379_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.isplata, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c379_1_c379_3 : ¬ GenuineConflict n_c379_1 n_c379_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c379_1_c379_3)

theorem collide_c379_2_c379_3 : Collide n_c379_2 n_c379_3 ⟨.isplata, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 379 st. 3 is strictly narrower than čl. 379 st. 2 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c379_2_c379_3 : Settled n_c379_3 n_c379_2 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.isplata, 10001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c379_2_c379_3 : ¬ GenuineConflict n_c379_2 n_c379_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c379_2_c379_3)

theorem collide_c389_1_c389_2 : Collide n_c389_1 n_c389_2 ⟨.racunar, 10001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 389 st. 2 is strictly narrower than čl. 389 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c389_1_c389_2 : Settled n_c389_2 n_c389_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.racunar, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c389_1_c389_2 : ¬ GenuineConflict n_c389_1 n_c389_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c389_1_c389_2)

theorem collide_c389_1_c389_3 : Collide n_c389_1 n_c389_3 ⟨.racunar, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 389 st. 3 is strictly narrower than čl. 389 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c389_1_c389_3 : Settled n_c389_3 n_c389_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.racunar, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c389_1_c389_3 : ¬ GenuineConflict n_c389_1 n_c389_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c389_1_c389_3)

theorem collide_c389_2_c389_3 : Collide n_c389_2 n_c389_3 ⟨.racunar, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 389 st. 3 is strictly narrower than čl. 389 st. 2 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c389_2_c389_3 : Settled n_c389_3 n_c389_2 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.racunar, 10001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c389_2_c389_3 : ¬ GenuineConflict n_c389_2 n_c389_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c389_2_c389_3)

end BihLaw.Discovery.BrckoKzSluzba
