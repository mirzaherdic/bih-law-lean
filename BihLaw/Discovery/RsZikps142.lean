import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.RsZikps142

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/rs-zikps-142.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

RS law on the execution of sanctions čl. 142 st. 1 to 3: part of the sentence to be served before benefits outside the prison, by the sentence, the offence and the person.

* act: Zakon o izvršenju krivičnih i prekršajnih sankcija Republike Srpske, Službeni glasnik Republike Srpske 63/18, 55/23, 29/26; jurisdiction `rs`, rank `law`;
  version: 63/18 with 55/23 and 29/26 applied in this project (no official consolidated text).
* situation: A prisoner who asks for an ordinary benefit used outside the prison (not an extraordinary one, st. 5), by the length of the sentence in years, the offence and the person.
* measures: trajanje kazne zatvora (godina; čl. 142 st. 1 tač. 1: "koji su osuđeni na kaznu zatvora u trajanju od deset i više godina, bez obzira na vrstu krivičnog djela,").
* feature `listed` (yes/no): krivično djelo iz stava 1. tačka 2) (čl. 142 st. 1 tač. 2: "zbog počinjenih krivičnih djela genocida, ratnog zločina, zločina protiv čovječnosti").
* feature `risk` (yes/no): povratnik, alkoholičar ili narkoman (čl. 142 st. 1 tač. 3: "povratnicima u vršenju krivičnih djela, alkoholičarima i narkomanima").
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* gap domain: every prison sentence for a term of years (čl. 142 st. 1: "Nakon izdržane jedne polovine pravosnažno izrečene kazne zatvora, pogodnosti koje se koriste van kruga Ustanove mogu se odobravati zatvorenicima:").
* reading: 'od pet do deset godina' and 'do pet godina' include their ends, as in the certified findings on 'od … do'; 'deset i više' includes ten in terms.
* reading: 'Drugim zatvorenicima' in st. 3 is not used as a condition here: st. 3 names its own length and its own exceptions. Read as 'those not in st. 2', it would settle the case of exactly five years; the candidate says so.
* reading: Lengths are counted in whole years; a sentence of some years and months behaves like the next whole year above the threshold.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.RsZikps142

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o izvršenju krivičnih i prekršajnih sankcija Republike Srpske (Službeni glasnik Republike Srpske 63/18, 55/23, 29/26). -/
def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o izvršenju krivičnih i prekršajnih sankcija Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 63/18, 55/23, 29/26", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- krivično djelo iz stava 1. tačka 2) (čl. 142 st. 1 tač. 2: "zbog počinjenih krivičnih djela genocida, ratnog zločina, zločina protiv čovječnosti") -/
  listed : Bool
  /-- povratnik, alkoholičar ili narkoman (čl. 142 st. 1 tač. 3: "povratnicima u vršenju krivičnih djela, alkoholičarima i narkomanima") -/
  risk : Bool
  deriving DecidableEq, Repr

/-- listed = false, risk = false -/
def a0 : Features := ⟨false, false⟩
/-- listed = false, risk = true -/
def a1 : Features := ⟨false, true⟩
/-- listed = true, risk = false -/
def a2 : Features := ⟨true, false⟩
/-- listed = true, risk = true -/
def a3 : Features := ⟨true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- the part of the sentence before which no benefit is granted. -/
inductive Outcome where
  /-- jedne polovine -/
  | half
  /-- jedne trećine -/
  | third
  /-- jedne četvrtine -/
  | quarter
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "trajanje kazne zatvora", unit := "godina" }]

/-- čl. 142 st. 1 tač. 1, its own conditions: "koji su osuđeni na kaznu zatvora u trajanju od deset i više godina, bez obzira na vrstu krivičnog djela," -/
def c142_1_1 : FRule Features Outcome :=
  ⟨"čl. 142 st. 1 tač. 1", [⟨fun _ => true, (.atom (.cmp 0 .ge 10 "godina"))⟩], Outcome.half⟩
def g142_1_1 : FRule Features Outcome := c142_1_1
/-- čl. 142 st. 1 tač. 2, its own conditions: "koji su osuđeni na kaznu zatvora u trajanju do deset godina zbog počinjenih krivičnih djela genocida, ratnog zločina, zločina protiv čovječnosti" -/
def c142_1_2 : FRule Features Outcome :=
  ⟨"čl. 142 st. 1 tač. 2", [⟨fun f => decide (f.listed = true), (.atom (.cmp 0 .le 10 "godina"))⟩], Outcome.half⟩
def g142_1_2 : FRule Features Outcome := c142_1_2
/-- čl. 142 st. 1 tač. 3, its own conditions: "povratnicima u vršenju krivičnih djela, alkoholičarima i narkomanima, bez obzira na visinu izrečene kazne zatvora." -/
def c142_1_3 : FRule Features Outcome :=
  ⟨"čl. 142 st. 1 tač. 3", [⟨fun f => decide (f.risk = true), .always⟩], Outcome.half⟩
def g142_1_3 : FRule Features Outcome := c142_1_3
/-- čl. 142 st. 2, its own conditions: "Nakon izdržane jedne trećine pravosnažno izrečene kazne zatvora, osim lica iz stava 1. t. 2) i 3) ovog člana, mogu se odobriti pogodnosti koje se koriste van kruga Ustanove licima koja su osuđena na kaznu zatvora u trajanju od pet do deset godina." -/
def c142_2 : FRule Features Outcome :=
  ⟨"čl. 142 st. 2", [⟨fun f => decide (f.listed = false) && decide (f.risk = false), (.and (.atom (.cmp 0 .ge 5 "godina")) (.atom (.cmp 0 .le 10 "godina")))⟩], Outcome.third⟩
def g142_2 : FRule Features Outcome := c142_2
/-- čl. 142 st. 3, its own conditions: "Drugim zatvorenicima koji su osuđeni na kaznu zatvora do pet godina, osim lica iz stava 1. t. 2) i 3) ovog člana, može se odobriti pogodnost koja se koristi van kruga Ustanove nakon izdržane jedne četvrtine pravosnažno izrečene kazne zatvora." -/
def c142_3 : FRule Features Outcome :=
  ⟨"čl. 142 st. 3", [⟨fun f => decide (f.listed = false) && decide (f.risk = false), (.atom (.cmp 0 .le 5 "godina"))⟩], Outcome.quarter⟩
def g142_3 : FRule Features Outcome := c142_3

def rules : List (FRule Features Outcome) :=
  [g142_1_1, g142_1_2, g142_1_3, g142_2, g142_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every prison sentence for a term of years. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([10], "čl. 142 st. 1 tač. 1", "čl. 142 st. 2"),
      ([10], "čl. 142 st. 2", "čl. 142 st. 1 tač. 1"),
      ([5], "čl. 142 st. 2", "čl. 142 st. 3"),
      ([5], "čl. 142 st. 3", "čl. 142 st. 2")] := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text, a2: no two rules give different outcomes for any value. -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) = .none := by decide

/-- Text, a3: no two rules give different outcomes for any value. -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) = .none := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text, a2: every value of the domain has an outcome. -/
theorem text_gaps_2 : checkGaps (Text.schedule.at a2) Text.domain = .none := by decide

/-- Text, a3: every value of the domain has an outcome. -/
theorem text_gaps_3 : checkGaps (Text.schedule.at a3) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c142_1_1 : Text.g142_1_1.Holds a0 (Logic.vecFun [10]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g142_1_1.cond a0) = .found [[10]] by decide)
    (List.Mem.head _)

theorem text_reach_c142_1_2 : Text.g142_1_2.Holds a2 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g142_1_2.cond a2) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c142_1_3 : Text.g142_1_3.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g142_1_3.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c142_2 : Text.g142_2.Holds a0 (Logic.vecFun [5]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g142_2.cond a0) = .found [[5]] by decide)
    (List.Mem.head _)

theorem text_reach_c142_3 : Text.g142_3.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g142_3.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A prisoner who asks for an ordinary benefit used outside the prison (not an extraordinary one, st. 5), by the length of the sentence in years, the offence and the person. -/
structure OutsideBenefit where
  /-- krivično djelo iz stava 1. tačka 2) -/
  listed : Bool
  /-- povratnik, alkoholičar ili narkoman -/
  risk : Bool
  /-- trajanje kazne zatvora, in godina -/
  length : Nat
  deriving DecidableEq, Repr

/-- The measures of a `OutsideBenefit`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading OutsideBenefit where
  measures := Text.measures
  read s _ := s.length
  build x := ⟨false, false, x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `OutsideBenefit`. -/
def feat (s : OutsideBenefit) : Features := ⟨s.listed, s.risk⟩

/-- čl. 142 st. 1 tač. 1, a duty with no exception written elsewhere. -/
abbrev n_c142_1_1 : Norm OutsideBenefit Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 142 st. 1 tač. 1") Text.c142_1_1 []

/-- čl. 142 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c142_2 : Norm OutsideBenefit Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 142 st. 2") Text.c142_2 []

/-- čl. 142 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c142_3 : Norm OutsideBenefit Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 142 st. 3") Text.c142_3 []

theorem collide_c142_1_1_c142_2 : Collide n_c142_1_1 n_c142_2 ⟨false, false, 10⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 142 st. 1 tač. 1 only, one under čl. 142 st. 2 only): no
priority rule settles the collision. -/
theorem genuine_c142_1_1_c142_2 : GenuineConflictAt n_c142_1_1 n_c142_2 ⟨false, false, 10⟩ :=
  ⟨collide_c142_1_1_c142_2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, false, 11⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, 5⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c142_2_c142_3 : Collide n_c142_2 n_c142_3 ⟨false, false, 5⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 142 st. 2 only, one under čl. 142 st. 3 only): no
priority rule settles the collision. -/
theorem genuine_c142_2_c142_3 : GenuineConflictAt n_c142_2 n_c142_3 ⟨false, false, 5⟩ :=
  ⟨collide_c142_2_c142_3, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, false, 6⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.RsZikps142
