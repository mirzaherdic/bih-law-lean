import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.StateZiks174

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/state-ziks-174.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

State law on the execution of sanctions čl. 174 st. 2: part of the sentence to be served before benefits outside the prison, by the length of the sentence.

* act: Zakon Bosne i Hercegovine o izvršenju krivičnih sankcija, pritvora i drugih mjera, Službeni glasnik BiH 22/16 (prečišćeni tekst: 12/10, 100/13); jurisdiction `state`, rank `law`;
  version: official consolidated text 22/16.
* situation: A prisoner who asks for a benefit used outside the prison (not čl. 169 tač. 4, st. 5), by the length of the sentence in years, the offence and the person.
* measures: trajanje kazne zatvora (godina; čl. 174 st. 2: "Licima koja su osuđena na kaznu zatvora od osam do deset godina, a nisu počinila krivična djela iz tač. 1. i 2. stava (1) ovog člana i nisu višestruki povratnici, alkoholičari ili narkomani, pogodnosti koje se koriste van kruga zavoda mogu se odobriti nakon izdržane jedne polovine izrečene kazne zatvora").
* feature `listed` (yes/no): krivično djelo iz stava (1) tačka 1. (čl. 174 st. 1: "za krivična djela genocida, zločina protiv čovječnosti, ratnog zločina, terorizma").
* feature `risk` (yes/no): alkoholičar, narkoman ili višestruki povratnik (čl. 174 st. 1: "Alkoholičarima, narkomanima i višestrukim povratnicima.").
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* no gap search: čl. 174 st. 1 (three fifths, for listed offences, over ten years and for persons at risk) and the residual st. 3 ('ostalim zatvorenicima', after a quarter) take the cases st. 2 leaves.
* reading: 'od osam do deset' and 'od pet do osam godina' include both ends, as in the certified findings on 'od … do'.
* reading: The second clause of st. 2 does not repeat the exceptions of the first (offences of st. 1, multiple recidivists, alcoholics, addicts). It is the second half of one sentence and st. 1 forbids the benefit to those persons in terms, so the exceptions are read into it.
* reading: 'krivična djela iz tač. 1. i 2.': tač. 2 names a length and no offence, so only the offences of tač. 1 are meant.
* reading: Lengths are counted in whole years; a sentence of some years and months behaves like the next whole year above the threshold.
* reading: St. 2 is one sentence with two rules; the tool splits it at every ', a ', which would cut the first rule in two, so 'čl. 174 st. 2' names its first rule and 'čl. 174 st. 2 sentence 1' its second.
* not modelled (unsupported): čl. 174 st. 1, "(1) Sljedećim licima ne mogu se odobravati pogodnosti koje će se koristiti van kruga zavoda, prije nego izdrže tri petine izrečene kazne zatvora:": the outcome stands in the lead-in of a list numbered '1.', which the tool does not read; by hand: st. 2 excepts the offences and the persons of st. 1, and 'preko deset' begins above 'do deset', so st. 1 and st. 2 share no case.
* not modelled (unsupported): čl. 174 st. 3, "Pogodnosti koje se koriste van kruga zavoda mogu se odobravati ostalim zatvorenicima nakon izdržane jedne četvrtine kazne zatvora.": 'ostalim zatvorenicima': a residual rule without a condition of its own.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.StateZiks174

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon Bosne i Hercegovine o izvršenju krivičnih sankcija, pritvora i drugih mjera (Službeni glasnik BiH 22/16 (prečišćeni tekst: 12/10, 100/13)). -/
def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon Bosne i Hercegovine o izvršenju krivičnih sankcija, pritvora i drugih mjera",
    gazette := "Službeni glasnik BiH 22/16 (prečišćeni tekst: 12/10, 100/13)", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- krivično djelo iz stava (1) tačka 1. (čl. 174 st. 1: "za krivična djela genocida, zločina protiv čovječnosti, ratnog zločina, terorizma") -/
  listed : Bool
  /-- alkoholičar, narkoman ili višestruki povratnik (čl. 174 st. 1: "Alkoholičarima, narkomanima i višestrukim povratnicima.") -/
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
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "trajanje kazne zatvora", unit := "godina" }]

/-- čl. 174 st. 2, its own conditions: "(2) Licima koja su osuđena na kaznu zatvora od osam do deset godina, a nisu počinila krivična djela iz tač. 1. i 2. stava (1) ovog člana i nisu višestruki povratnici, alkoholičari ili narkomani, pogodnosti koje se koriste van kruga zavoda mogu se odobriti nakon izdržane jedne polovine izrečene kazne zatvora" -/
def c174_2 : FRule Features Outcome :=
  ⟨"čl. 174 st. 2", [⟨fun f => decide (f.listed = false) && decide (f.risk = false), (.and (.atom (.cmp 0 .ge 8 "godina")) (.atom (.cmp 0 .le 10 "godina")))⟩], Outcome.half⟩
def g174_2 : FRule Features Outcome := c174_2
/-- čl. 174 st. 2 sentence 1, its own conditions: "(2) Licima koja su osuđena na kaznu zatvora od osam do deset godina, a nisu počinila krivična djela iz tač. 1. i 2. stava (1) ovog člana i nisu višestruki povratnici, alkoholičari ili narkomani, pogodnosti koje se koriste van kruga zavoda mogu se odobriti nakon izdržane jedne polovine izrečene kazne zatvora, a za lica osuđena na kaznu zatvora od pet do osam godina zatvora, pogodnosti koje se koriste van kruga zavoda, mogu se odobriti nakon izdržane jedne trećine kazne zatvora." -/
def c174_2_s1 : FRule Features Outcome :=
  ⟨"čl. 174 st. 2 sentence 1", [⟨fun f => decide (f.listed = false) && decide (f.risk = false), (.and (.atom (.cmp 0 .ge 5 "godina")) (.atom (.cmp 0 .le 8 "godina")))⟩], Outcome.third⟩
def g174_2_s1 : FRule Features Outcome := c174_2_s1

def rules : List (FRule Features Outcome) :=
  [g174_2, g174_2_s1]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([8], "čl. 174 st. 2", "čl. 174 st. 2 sentence 1"),
      ([8], "čl. 174 st. 2 sentence 1", "čl. 174 st. 2")] := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text, a2: no two rules give different outcomes for any value. -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) = .none := by decide

/-- Text, a3: no two rules give different outcomes for any value. -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) = .none := by decide

theorem text_reach_c174_2 : Text.g174_2.Holds a0 (Logic.vecFun [8]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g174_2.cond a0) = .found [[8]] by decide)
    (List.Mem.head _)

theorem text_reach_c174_2_s1 : Text.g174_2_s1.Holds a0 (Logic.vecFun [5]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g174_2_s1.cond a0) = .found [[5]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A prisoner who asks for a benefit used outside the prison (not čl. 169 tač. 4, st. 5), by the length of the sentence in years, the offence and the person. -/
structure OutsideBenefit where
  /-- krivično djelo iz stava (1) tačka 1. -/
  listed : Bool
  /-- alkoholičar, narkoman ili višestruki povratnik -/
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

/-- čl. 174 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c174_2 : Norm OutsideBenefit Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 174 st. 2") Text.c174_2 []

/-- čl. 174 st. 2 sentence 1, a duty with no exception written elsewhere. -/
abbrev n_c174_2_s1 : Norm OutsideBenefit Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 174 st. 2 sentence 1") Text.c174_2_s1 []

theorem collide_c174_2_c174_2_s1 : Collide n_c174_2 n_c174_2_s1 ⟨false, false, 8⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 174 st. 2 only, one under čl. 174 st. 2 sentence 1 only): no
priority rule settles the collision. -/
theorem genuine_c174_2_c174_2_s1 : GenuineConflictAt n_c174_2 n_c174_2_s1 ⟨false, false, 8⟩ :=
  ⟨collide_c174_2_c174_2_s1, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, false, 9⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, 5⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.StateZiks174
