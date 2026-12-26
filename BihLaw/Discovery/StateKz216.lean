import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.StateKz216

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/state-kz-216.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

State Krivični zakon čl. 210 and 216: import taxes evaded with a forged document, by the amount.

* act: Krivični zakon Bosne i Hercegovine, Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23; jurisdiction `state`, rank `law`;
  version: 37/03 with every amending act to 47/23 applied here (no official consolidated text).
* situation: One evasion of charges due at import, by the amount and whether it meets the basic offence of čl. 210 st. 1 and of čl. 216 st. 1.
* measures: iznos poreza, odnosno dadžbina čije se plaćanje izbjegava (KM; čl. 210 st. 1: "a iznos poreza čije se plaćanje izbjegava prelazi iznos od 10.000 KM").
* feature `tax` (yes/no): utaja poreza lažnim podacima (čl. 210 st. 1) (čl. 210 st. 1: "pružanjem lažnih podataka").
* feature `forged` (yes/no): krivotvorena isprava carinskom organu (čl. 216 st. 1) (čl. 216 st. 1: "podnese carinskom organu krivotvorenu carinsku ispravu").
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* no gap search: The schedule compares two offences; the act lays down no outcome for every evasion..
* reading: The outcome is the penalty band as printed. Two different bands may overlap: a raw collision means that some sentence is allowed by one and forbidden by the other, not that no sentence meets both.
* reading: A paragraph for a higher amount is strictly narrower than the one for a lower amount of the same article: lex specialis, not a lead.
* reading: VAT and excise due at import are read as 'druge dadžbine koje se plaćaju pri uvozu robe' (čl. 216 st. 1) and as 'davanja propisana poreznim zakonodavstvom' (čl. 210 st. 1).
* reading: Čl. 210 st. 4 prints 'od najmanje tri godine', čl. 216 st. 3 'najmanje tri godine': one band.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.StateKz216

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Krivični zakon Bosne i Hercegovine (Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23). -/
def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Krivični zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- utaja poreza lažnim podacima (čl. 210 st. 1) (čl. 210 st. 1: "pružanjem lažnih podataka") -/
  tax : Bool
  /-- krivotvorena isprava carinskom organu (čl. 216 st. 1) (čl. 216 st. 1: "podnese carinskom organu krivotvorenu carinsku ispravu") -/
  forged : Bool
  deriving DecidableEq, Repr

/-- tax = false, forged = false -/
def a0 : Features := ⟨false, false⟩
/-- tax = false, forged = true -/
def a1 : Features := ⟨false, true⟩
/-- tax = true, forged = false -/
def a2 : Features := ⟨true, false⟩
/-- tax = true, forged = true -/
def a3 : Features := ⟨true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- the penalty band. -/
inductive Outcome where
  /-- novčanom kaznom ili kaznom zatvora do tri godine -/
  | fine3
  /-- kaznom zatvora od šest mjeseci do pet godina -/
  | m6to5
  /-- kaznom zatvora od jedne do deset godina -/
  | y1to10
  /-- najmanje tri godine -/
  | from3b
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "iznos poreza, odnosno dadžbina čije se plaćanje izbjegava", unit := "KM" }]

/-- čl. 210 st. 1, its own conditions: "Ko izbjegne da plati davanja propisana poreznim zakonodavstvom Bosne i Hercegovine nepružanjem zahtijevanih podataka ili pružanjem lažnih podataka o svojim stečenim oporezivim prihodima ili o drugim činjenicama koje su od uticaja na utvrđivanje iznosa obaveza, a iznos poreza čije se plaćanje izbjegava prelazi iznos od 10.000 KM, kaznit će se kaznom zatvora od šest mjeseci do pet godina." -/
def c210_1 : FRule Features Outcome :=
  ⟨"čl. 210 st. 1", [⟨fun f => decide (f.tax = true), (.atom (.cmp 0 .gt 10000 "KM"))⟩], Outcome.m6to5⟩
def g210_1 : FRule Features Outcome := c210_1
/-- čl. 210 st. 3, its own conditions: "Ko počini krivično djelo iz stava (1) ovog člana, a iznos obaveze čije se plaćanje izbjegava prelazi 50.000 KM, ili ko počini krivično djelo iz stava (2) ovog člana, a iskazani iznos povrata ili kredita po osnovu indirektnih poreza prelazi 50.000 KM, kaznit će se kaznom zatvora od jedne do deset godina." -/
def c210_3 : FRule Features Outcome :=
  ⟨"čl. 210 st. 3", [⟨fun f => decide (f.tax = true), (.atom (.cmp 0 .gt 50000 "KM"))⟩], Outcome.y1to10⟩
def g210_3 : FRule Features Outcome := c210_3
/-- čl. 210 st. 4, its own conditions: "Ko počini krivično djelo iz stava (1) ovog člana, a iznos obaveze čije se plaćanje izbjegava prelazi 200.000 KM, ili ko počini krivično djelo iz stava (2) ovog člana, a iskazani iznos povrata ili kredita po osnovu indirektnih poreza prelazi 200.000 KM, kaznit će se kaznom zatvora od najmanje tri godine." -/
def c210_4 : FRule Features Outcome :=
  ⟨"čl. 210 st. 4", [⟨fun f => decide (f.tax = true), (.atom (.cmp 0 .gt 200000 "KM"))⟩], Outcome.from3b⟩
def g210_4 : FRule Features Outcome := c210_4
/-- čl. 216 st. 1, its own conditions: "Ko u namjeri da on ili ko drugi izbjegne plaćanje carine ili drugih dadžbina koje se plaćaju pri uvozu robe, a čiji iznos prelazi 5.000 KM, načini ili podnese carinskom organu krivotvorenu carinsku ispravu, uvjerenje ili drugi dokument koji je lažan, kaznit će se novčanom kaznom ili kaznom zatvora do tri godine." -/
def c216_1 : FRule Features Outcome :=
  ⟨"čl. 216 st. 1", [⟨fun f => decide (f.forged = true), (.atom (.cmp 0 .gt 5000 "KM"))⟩], Outcome.fine3⟩
def g216_1 : FRule Features Outcome := c216_1
/-- čl. 216 st. 2, its own conditions: "Ako obaveza iz stava 1. ovog člana prelazi iznos od 20.000 KM, učinilac će se kazniti kaznom zatvora od jedne do deset godina," -/
def c216_2 : FRule Features Outcome :=
  ⟨"čl. 216 st. 2", [⟨fun f => decide (f.forged = true), (.atom (.cmp 0 .gt 20000 "KM"))⟩], Outcome.y1to10⟩
def g216_2 : FRule Features Outcome := c216_2
/-- čl. 216 st. 3, its own conditions: "Ako obaveza iz stava 1. ovog člana prelazi iznos od 80.000 KM, učinilac će se kazniti kaznom zatvora najmanje tri godine." -/
def c216_3 : FRule Features Outcome :=
  ⟨"čl. 216 st. 3", [⟨fun f => decide (f.forged = true), (.atom (.cmp 0 .gt 80000 "KM"))⟩], Outcome.from3b⟩
def g216_3 : FRule Features Outcome := c216_3

def rules : List (FRule Features Outcome) :=
  [g210_1, g210_3, g210_4, g216_1, g216_2, g216_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([20001], "čl. 216 st. 1", "čl. 216 st. 2"),
      ([20001], "čl. 216 st. 2", "čl. 216 st. 1"),
      ([80001], "čl. 216 st. 1", "čl. 216 st. 2"),
      ([80001], "čl. 216 st. 1", "čl. 216 st. 3"),
      ([80001], "čl. 216 st. 2", "čl. 216 st. 1"),
      ([80001], "čl. 216 st. 2", "čl. 216 st. 3"),
      ([80001], "čl. 216 st. 3", "čl. 216 st. 1"),
      ([80001], "čl. 216 st. 3", "čl. 216 st. 2")] := by decide

/-- Text, a2: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) =
    .found [([50001], "čl. 210 st. 1", "čl. 210 st. 3"),
      ([50001], "čl. 210 st. 3", "čl. 210 st. 1"),
      ([200001], "čl. 210 st. 1", "čl. 210 st. 3"),
      ([200001], "čl. 210 st. 1", "čl. 210 st. 4"),
      ([200001], "čl. 210 st. 3", "čl. 210 st. 1"),
      ([200001], "čl. 210 st. 3", "čl. 210 st. 4"),
      ([200001], "čl. 210 st. 4", "čl. 210 st. 1"),
      ([200001], "čl. 210 st. 4", "čl. 210 st. 3")] := by decide

/-- Text, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) =
    .found [([10001], "čl. 210 st. 1", "čl. 216 st. 1"),
      ([10001], "čl. 216 st. 1", "čl. 210 st. 1"),
      ([50001], "čl. 210 st. 1", "čl. 210 st. 3"),
      ([50001], "čl. 210 st. 1", "čl. 216 st. 1"),
      ([50001], "čl. 210 st. 1", "čl. 216 st. 2"),
      ([50001], "čl. 210 st. 3", "čl. 210 st. 1"),
      ([50001], "čl. 210 st. 3", "čl. 216 st. 1"),
      ([50001], "čl. 216 st. 1", "čl. 210 st. 1"),
      ([50001], "čl. 216 st. 1", "čl. 210 st. 3"),
      ([50001], "čl. 216 st. 1", "čl. 216 st. 2"),
      ([50001], "čl. 216 st. 2", "čl. 210 st. 1"),
      ([50001], "čl. 216 st. 2", "čl. 216 st. 1"),
      ([200001], "čl. 210 st. 1", "čl. 210 st. 3"),
      ([200001], "čl. 210 st. 1", "čl. 210 st. 4"),
      ([200001], "čl. 210 st. 1", "čl. 216 st. 1"),
      ([200001], "čl. 210 st. 1", "čl. 216 st. 2"),
      ([200001], "čl. 210 st. 1", "čl. 216 st. 3"),
      ([200001], "čl. 210 st. 3", "čl. 210 st. 1"),
      ([200001], "čl. 210 st. 3", "čl. 210 st. 4"),
      ([200001], "čl. 210 st. 3", "čl. 216 st. 1"),
      ([200001], "čl. 210 st. 3", "čl. 216 st. 3"),
      ([200001], "čl. 210 st. 4", "čl. 210 st. 1"),
      ([200001], "čl. 210 st. 4", "čl. 210 st. 3"),
      ([200001], "čl. 210 st. 4", "čl. 216 st. 1"),
      ([200001], "čl. 210 st. 4", "čl. 216 st. 2"),
      ([200001], "čl. 216 st. 1", "čl. 210 st. 1"),
      ([200001], "čl. 216 st. 1", "čl. 210 st. 3"),
      ([200001], "čl. 216 st. 1", "čl. 210 st. 4"),
      ([200001], "čl. 216 st. 1", "čl. 216 st. 2"),
      ([200001], "čl. 216 st. 1", "čl. 216 st. 3"),
      ([200001], "čl. 216 st. 2", "čl. 210 st. 1"),
      ([200001], "čl. 216 st. 2", "čl. 210 st. 4"),
      ([200001], "čl. 216 st. 2", "čl. 216 st. 1"),
      ([200001], "čl. 216 st. 2", "čl. 216 st. 3"),
      ([200001], "čl. 216 st. 3", "čl. 210 st. 1"),
      ([200001], "čl. 216 st. 3", "čl. 210 st. 3"),
      ([200001], "čl. 216 st. 3", "čl. 216 st. 1"),
      ([200001], "čl. 216 st. 3", "čl. 216 st. 2"),
      ([20001], "čl. 210 st. 1", "čl. 216 st. 1"),
      ([20001], "čl. 210 st. 1", "čl. 216 st. 2"),
      ([20001], "čl. 216 st. 1", "čl. 210 st. 1"),
      ([20001], "čl. 216 st. 1", "čl. 216 st. 2"),
      ([20001], "čl. 216 st. 2", "čl. 210 st. 1"),
      ([20001], "čl. 216 st. 2", "čl. 216 st. 1"),
      ([80001], "čl. 210 st. 1", "čl. 210 st. 3"),
      ([80001], "čl. 210 st. 1", "čl. 216 st. 1"),
      ([80001], "čl. 210 st. 1", "čl. 216 st. 2"),
      ([80001], "čl. 210 st. 1", "čl. 216 st. 3"),
      ([80001], "čl. 210 st. 3", "čl. 210 st. 1"),
      ([80001], "čl. 210 st. 3", "čl. 216 st. 1"),
      ([80001], "čl. 210 st. 3", "čl. 216 st. 3"),
      ([80001], "čl. 216 st. 1", "čl. 210 st. 1"),
      ([80001], "čl. 216 st. 1", "čl. 210 st. 3"),
      ([80001], "čl. 216 st. 1", "čl. 216 st. 2"),
      ([80001], "čl. 216 st. 1", "čl. 216 st. 3"),
      ([80001], "čl. 216 st. 2", "čl. 210 st. 1"),
      ([80001], "čl. 216 st. 2", "čl. 216 st. 1"),
      ([80001], "čl. 216 st. 2", "čl. 216 st. 3"),
      ([80001], "čl. 216 st. 3", "čl. 210 st. 1"),
      ([80001], "čl. 216 st. 3", "čl. 210 st. 3"),
      ([80001], "čl. 216 st. 3", "čl. 216 st. 1"),
      ([80001], "čl. 216 st. 3", "čl. 216 st. 2")] := by decide

theorem text_reach_c210_1 : Text.g210_1.Holds a2 (Logic.vecFun [10001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g210_1.cond a2) = .found [[10001]] by decide)
    (List.Mem.head _)

theorem text_reach_c210_3 : Text.g210_3.Holds a2 (Logic.vecFun [50001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g210_3.cond a2) = .found [[50001]] by decide)
    (List.Mem.head _)

theorem text_reach_c210_4 : Text.g210_4.Holds a2 (Logic.vecFun [200001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g210_4.cond a2) = .found [[200001]] by decide)
    (List.Mem.head _)

theorem text_reach_c216_1 : Text.g216_1.Holds a1 (Logic.vecFun [5001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g216_1.cond a1) = .found [[5001]] by decide)
    (List.Mem.head _)

theorem text_reach_c216_2 : Text.g216_2.Holds a1 (Logic.vecFun [20001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g216_2.cond a1) = .found [[20001]] by decide)
    (List.Mem.head _)

theorem text_reach_c216_3 : Text.g216_3.Holds a1 (Logic.vecFun [80001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g216_3.cond a1) = .found [[80001]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- One evasion of charges due at import, by the amount and whether it meets the basic offence of čl. 210 st. 1 and of čl. 216 st. 1. -/
structure Evasion where
  /-- utaja poreza lažnim podacima (čl. 210 st. 1) -/
  tax : Bool
  /-- krivotvorena isprava carinskom organu (čl. 216 st. 1) -/
  forged : Bool
  /-- iznos poreza, odnosno dadžbina čije se plaćanje izbjegava, in KM -/
  amount : Nat
  deriving DecidableEq, Repr

/-- The measures of a `Evasion`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Evasion where
  measures := Text.measures
  read s _ := s.amount
  build x := ⟨false, false, x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `Evasion`. -/
def feat (s : Evasion) : Features := ⟨s.tax, s.forged⟩

/-- čl. 216 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c216_1 : Norm Evasion Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 216 st. 1") Text.c216_1 []

/-- čl. 216 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c216_2 : Norm Evasion Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 216 st. 2") Text.c216_2 []

/-- čl. 216 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c216_3 : Norm Evasion Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 216 st. 3") Text.c216_3 []

/-- čl. 210 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c210_1 : Norm Evasion Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 210 st. 1") Text.c210_1 []

/-- čl. 210 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c210_3 : Norm Evasion Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 210 st. 3") Text.c210_3 []

/-- čl. 210 st. 4, a duty with no exception written elsewhere. -/
abbrev n_c210_4 : Norm Evasion Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 210 st. 4") Text.c210_4 []

theorem collide_c216_1_c216_2 : Collide n_c216_1 n_c216_2 ⟨false, true, 20001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 216 st. 2 is strictly narrower than čl. 216 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c216_1_c216_2 : Settled n_c216_2 n_c216_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, true, 5001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c216_1_c216_2 : ¬ GenuineConflict n_c216_1 n_c216_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c216_1_c216_2)

theorem collide_c216_1_c216_3 : Collide n_c216_1 n_c216_3 ⟨false, true, 80001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 216 st. 3 is strictly narrower than čl. 216 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c216_1_c216_3 : Settled n_c216_3 n_c216_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, true, 5001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c216_1_c216_3 : ¬ GenuineConflict n_c216_1 n_c216_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c216_1_c216_3)

theorem collide_c216_2_c216_3 : Collide n_c216_2 n_c216_3 ⟨false, true, 80001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 216 st. 3 is strictly narrower than čl. 216 st. 2 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c216_2_c216_3 : Settled n_c216_3 n_c216_2 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, true, 20001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c216_2_c216_3 : ¬ GenuineConflict n_c216_2 n_c216_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c216_2_c216_3)

theorem collide_c210_1_c210_3 : Collide n_c210_1 n_c210_3 ⟨true, false, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 210 st. 3 is strictly narrower than čl. 210 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c210_1_c210_3 : Settled n_c210_3 n_c210_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨true, false, 10001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c210_1_c210_3 : ¬ GenuineConflict n_c210_1 n_c210_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c210_1_c210_3)

theorem collide_c210_1_c210_4 : Collide n_c210_1 n_c210_4 ⟨true, false, 200001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 210 st. 4 is strictly narrower than čl. 210 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c210_1_c210_4 : Settled n_c210_4 n_c210_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨true, false, 10001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c210_1_c210_4 : ¬ GenuineConflict n_c210_1 n_c210_4 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c210_1_c210_4)

theorem collide_c210_3_c210_4 : Collide n_c210_3 n_c210_4 ⟨true, false, 200001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 210 st. 4 is strictly narrower than čl. 210 st. 3 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c210_3_c210_4 : Settled n_c210_4 n_c210_3 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨true, false, 50001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c210_3_c210_4 : ¬ GenuineConflict n_c210_3 n_c210_4 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c210_3_c210_4)

theorem collide_c210_1_c216_1 : Collide n_c210_1 n_c216_1 ⟨true, true, 10001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 210 st. 1 only, one under čl. 216 st. 1 only): no
priority rule settles the collision. -/
theorem genuine_c210_1_c216_1 : GenuineConflictAt n_c210_1 n_c216_1 ⟨true, true, 10001⟩ :=
  ⟨collide_c210_1_c216_1, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, 10001⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, 5001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c210_1_c216_2 : Collide n_c210_1 n_c216_2 ⟨true, true, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 210 st. 1 only, one under čl. 216 st. 2 only): no
priority rule settles the collision. -/
theorem genuine_c210_1_c216_2 : GenuineConflictAt n_c210_1 n_c216_2 ⟨true, true, 50001⟩ :=
  ⟨collide_c210_1_c216_2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, 10001⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, 20001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c210_3_c216_1 : Collide n_c210_3 n_c216_1 ⟨true, true, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 210 st. 3 only, one under čl. 216 st. 1 only): no
priority rule settles the collision. -/
theorem genuine_c210_3_c216_1 : GenuineConflictAt n_c210_3 n_c216_1 ⟨true, true, 50001⟩ :=
  ⟨collide_c210_3_c216_1, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, 50001⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, 5001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c210_1_c216_3 : Collide n_c210_1 n_c216_3 ⟨true, true, 200001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 210 st. 1 only, one under čl. 216 st. 3 only): no
priority rule settles the collision. -/
theorem genuine_c210_1_c216_3 : GenuineConflictAt n_c210_1 n_c216_3 ⟨true, true, 200001⟩ :=
  ⟨collide_c210_1_c216_3, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, 10001⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, 80001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c210_3_c216_3 : Collide n_c210_3 n_c216_3 ⟨true, true, 200001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 210 st. 3 only, one under čl. 216 st. 3 only): no
priority rule settles the collision. -/
theorem genuine_c210_3_c216_3 : GenuineConflictAt n_c210_3 n_c216_3 ⟨true, true, 200001⟩ :=
  ⟨collide_c210_3_c216_3, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, 50001⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, 80001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c210_4_c216_1 : Collide n_c210_4 n_c216_1 ⟨true, true, 200001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 210 st. 4 only, one under čl. 216 st. 1 only): no
priority rule settles the collision. -/
theorem genuine_c210_4_c216_1 : GenuineConflictAt n_c210_4 n_c216_1 ⟨true, true, 200001⟩ :=
  ⟨collide_c210_4_c216_1, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, 200001⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, 5001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c210_4_c216_2 : Collide n_c210_4 n_c216_2 ⟨true, true, 200001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 210 st. 4 only, one under čl. 216 st. 2 only): no
priority rule settles the collision. -/
theorem genuine_c210_4_c216_2 : GenuineConflictAt n_c210_4 n_c216_2 ⟨true, true, 200001⟩ :=
  ⟨collide_c210_4_c216_2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, 200001⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, 20001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.StateKz216
