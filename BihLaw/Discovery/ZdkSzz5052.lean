import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.ZdkSzz5052

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/zdk-szz-50-52.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Zenica-Doboj Zakon o socijalnoj zaštiti čl. 50 st. 3 and 52 st. 2: the share of their income an adult resident of an institution pays, by whether the household's income exceeds the minimum pension.

* act: Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom, Službene novine Zeničko-dobojskog kantona 4/25 – prečišćeni tekst (13/07, 13/11, 14/12, 3/15, 2/16, 3/17, 16/22, 8/24); jurisdiction `canton-zenicko-dobojski`, rank `law`;
  version: the official consolidated text 4/25, as read in corpus/.
* situation: A person placed in a social care institution who pays for the placement, by whether they are an adult and whether the total income of their household exceeds the minimum pension in the Federation.
* measures: .
* feature `adult` (yes/no): odraslo lice (čl. 52 st. 2: "Odraslo lice smješteno u Ustanovu").
* feature `low` (yes/no): ukupan prihod domaćinstva ne prelazi iznos minimalne penzije (čl. 50 st. 3: "čiji ukupan prihod domaćinstva ne prelazi iznos minimalne penzije u Federaciji BiH").
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* no gap search: the persons above the limit and the children are ruled by the first part of čl. 50 st. 3, a share equal to čl. 52 st. 2, which the schedule leaves out.
* reading: 'Svim svojim prihodima' is less the amount for personal needs (čl. 52 st. 4, 20 % of a pension by čl. 55 st. 2), which is not half; the grid takes the share as printed.
* reading: Čl. 50 st. 3 is special by income and covers children too ('lice koje se smješta', st. 1); čl. 52 st. 2 is special by age and covers every income. The conditions cross.
* not modelled (unsupported): čl. 50 st. 2, "prelaze 15% od prosječne plaće Kantona": a share of the average pay, a computed value.
* not modelled (unsupported): čl. 50 st. 3, "u visini od 100% pripadajućeg dijela prihoda": the share of the persons above the limit: for an adult the same as čl. 52 st. 2 before the sum for personal needs, so no second outcome.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.ZdkSzz5052

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom (Službene novine Zeničko-dobojskog kantona 4/25 – prečišćeni tekst (13/07, 13/11, 14/12, 3/15, 2/16, 3/17, 16/22, 8/24)). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom",
    gazette := "Službene novine Zeničko-dobojskog kantona 4/25 – prečišćeni tekst (13/07, 13/11, 14/12, 3/15, 2/16, 3/17, 16/22, 8/24)", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- odraslo lice (čl. 52 st. 2: "Odraslo lice smješteno u Ustanovu") -/
  adult : Bool
  /-- ukupan prihod domaćinstva ne prelazi iznos minimalne penzije (čl. 50 st. 3: "čiji ukupan prihod domaćinstva ne prelazi iznos minimalne penzije u Federaciji BiH") -/
  low : Bool
  deriving DecidableEq, Repr

/-- adult = false, low = false -/
def a0 : Features := ⟨false, false⟩
/-- adult = false, low = true -/
def a1 : Features := ⟨false, true⟩
/-- adult = true, low = false -/
def a2 : Features := ⟨true, false⟩
/-- adult = true, low = true -/
def a3 : Features := ⟨true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- the share of the resident's income paid for the placement. -/
inductive Outcome where
  /-- 50% pripadajućeg dijela prihoda -/
  | half
  /-- svim svojim prihodima -/
  | all
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 50 st. 3, its own conditions: "a lice čiji ukupan prihod domaćinstva ne prelazi iznos minimalne penzije u Federaciji BiH plaća troškove smještaja u visini 50% pripadajućeg dijela prihoda lica koje se smješta u Ustanovu" -/
def c50_3 : FRule Features Outcome :=
  ⟨"čl. 50 st. 3", [⟨fun f => decide (f.low = true), .always⟩], Outcome.half⟩
def g50_3 : FRule Features Outcome := c50_3
/-- čl. 52 st. 2, its own conditions: "Odraslo lice smješteno u Ustanovu, dužno je plaćati cijenu smještaja svim svojim prihodima i novčanim sredstvima." -/
def c52_2 : FRule Features Outcome :=
  ⟨"čl. 52 st. 2", [⟨fun f => decide (f.adult = true), .always⟩], Outcome.all⟩
def g52_2 : FRule Features Outcome := c52_2

def rules : List (FRule Features Outcome) :=
  [g50_3, g52_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text, a2: no two rules give different outcomes for any value. -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) = .none := by decide

/-- Text, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) =
    .found [([], "čl. 50 st. 3", "čl. 52 st. 2"),
      ([], "čl. 52 st. 2", "čl. 50 st. 3")] := by decide

theorem text_reach_c50_3 : Text.g50_3.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g50_3.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c52_2 : Text.g52_2.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g52_2.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A person placed in a social care institution who pays for the placement, by whether they are an adult and whether the total income of their household exceeds the minimum pension in the Federation. -/
structure Resident where
  /-- odraslo lice -/
  adult : Bool
  /-- ukupan prihod domaćinstva ne prelazi iznos minimalne penzije -/
  low : Bool
  deriving DecidableEq, Repr

/-- The measures of a `Resident`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Resident where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `Resident`. -/
def feat (s : Resident) : Features := ⟨s.adult, s.low⟩

/-- čl. 50 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c50_3 : Norm Resident Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 50 st. 3") Text.c50_3 []

/-- čl. 52 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c52_2 : Norm Resident Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 52 st. 2") Text.c52_2 []

theorem collide_c50_3_c52_2 : Collide n_c50_3 n_c52_2 ⟨true, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 50 st. 3 only, one under čl. 52 st. 2 only): no
priority rule settles the collision. -/
theorem genuine_c50_3_c52_2 : GenuineConflictAt n_c50_3 n_c52_2 ⟨true, true⟩ :=
  ⟨collide_c50_3_c52_2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, true⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨true, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.ZdkSzz5052
