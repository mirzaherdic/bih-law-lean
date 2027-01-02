import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.HnkZbpp21

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/hnk-zbpp-21.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

HNK Zakon o pružanju besplatne pravne pomoći čl. 20, 21, 23: whether the beneficiary returns the cost of the aid, by the outcome of the case and a change of means.

* act: Zakon o pružanju besplatne pravne pomoći, Službene novine Hercegovačko-neretvanskog kantona 7/13, 3/26; jurisdiction `canton-hercegovacko-neretvanski`, rank `law`;
  version: 7/13 with 3/26 applied here (no official consolidated text).
* situation: A beneficiary of free legal aid, by whether the case was lost and whether the aid was cancelled for abuse or the means changed during the proceedings.
* measures: .
* feature `lost` (yes/no): the case was lost (čl. 23: "Kada korisnik izgubi spor za čije vođenje mu je odobrena besplatna pravna pomoć").
* feature `changed` (yes/no): aid cancelled for abuse, or means changed so that the costs can be returned (čl. 21 st. 1: "Kada se u toku postupka donese rješenje o otkazivanju besplatne pravne pomoći zbog zloupotrebe prava na besplatnu pravnu pomoć ili se utvrdi da su se finansijske prilike korisnika ili članova njegovog porodičnog domaćinstva bitno izmijenile").
* feature `won` (yes/no): the case was won, wholly or in part, and costs were awarded (čl. 20 st. 1: "Kada je korisnik potpuno ili djelimično uspio u postupku i dosuđeni mu troškovi postupka").
* the search runs once per feature assignment (8, `assignments`), each a threshold grid.
* no gap search: the acts say when the beneficiary pays and that the loser does not; a case neither won nor lost (a settlement) falls under the general rule that the aid is free (čl. 5 st. 4).
* reading: 'Izgubi spor' is losing it wholly; who succeeds in part has succeeded 'djelimično' and falls under the article on success.
* reading: 'Troškove pravne pomoći' (čl. 23) and 'sredstva utrošena na pružanje pravne pomoći' (čl. 21) are the same money: both are what the aid cost the canton.
* not modelled (unsupported): čl. 21 st. 2, "Na rješenje iz stava (1) ovog člana primjenjuju se odredbe člana 18. ovog Zakona.": a reference to the article on decisions, no outcome of its own.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.HnkZbpp21

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o pružanju besplatne pravne pomoći (Službene novine Hercegovačko-neretvanskog kantona 7/13, 3/26). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law, act := "Zakon o pružanju besplatne pravne pomoći",
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 7/13, 3/26", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- the case was lost (čl. 23: "Kada korisnik izgubi spor za čije vođenje mu je odobrena besplatna pravna pomoć") -/
  lost : Bool
  /-- aid cancelled for abuse, or means changed so that the costs can be returned (čl. 21 st. 1: "Kada se u toku postupka donese rješenje o otkazivanju besplatne pravne pomoći zbog zloupotrebe prava na besplatnu pravnu pomoć ili se utvrdi da su se finansijske prilike korisnika ili članova njegovog porodičnog domaćinstva bitno izmijenile") -/
  changed : Bool
  /-- the case was won, wholly or in part, and costs were awarded (čl. 20 st. 1: "Kada je korisnik potpuno ili djelimično uspio u postupku i dosuđeni mu troškovi postupka") -/
  won : Bool
  deriving DecidableEq, Repr

/-- lost = false, changed = false, won = false -/
def a0 : Features := ⟨false, false, false⟩
/-- lost = false, changed = false, won = true -/
def a1 : Features := ⟨false, false, true⟩
/-- lost = false, changed = true, won = false -/
def a2 : Features := ⟨false, true, false⟩
/-- lost = false, changed = true, won = true -/
def a3 : Features := ⟨false, true, true⟩
/-- lost = true, changed = false, won = false -/
def a4 : Features := ⟨true, false, false⟩
/-- lost = true, changed = false, won = true -/
def a5 : Features := ⟨true, false, true⟩
/-- lost = true, changed = true, won = false -/
def a6 : Features := ⟨true, true, false⟩
/-- lost = true, changed = true, won = true -/
def a7 : Features := ⟨true, true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7], fun f => by cases f with | mk x0 x1 x2 => cases x0 <;> cases x1 <;> cases x2 <;> decide⟩

/-- whether the beneficiary has to pay for the aid. -/
inductive Outcome where
  /-- dužan vratiti -/
  | pays
  /-- nije dužan nadoknaditi -/
  | free
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 20 st. 1, its own conditions: "Kada je korisnik potpuno ili djelimično uspio u postupku i dosuđeni mu troškovi postupka, na zahtjev nadležnog organa dužan je da vrati u budžet Kantona" -/
def c20_1 : FRule Features Outcome :=
  ⟨"čl. 20 st. 1", [⟨fun f => decide (f.won = true) && decide (f.lost = false), .always⟩], Outcome.pays⟩
def g20_1 : FRule Features Outcome := c20_1
/-- čl. 21 st. 1, its own conditions: "(1) Kada se u toku postupka donese rješenje o otkazivanju besplatne pravne pomoći zbog zloupotrebe prava na besplatnu pravnu pomoć ili se utvrdi da su se finansijske prilike korisnika ili članova njegovog porodičnog domaćinstva bitno izmijenile tako da je isti u mogućnosti potpuno ili djelimično vratiti troškove za pruženu pravnu pomoć, korisnik je dužan vratiti u budžet Kantona sredstva utrošena na pružanje pravne pomoći, o čemu se donosi posebno rješenje." -/
def c21_1 : FRule Features Outcome :=
  ⟨"čl. 21 st. 1", [⟨fun f => decide (f.changed = true), .always⟩], Outcome.pays⟩
def g21_1 : FRule Features Outcome := c21_1
/-- čl. 23, its own conditions: "Kada korisnik izgubi spor za čije vođenje mu je odobrena besplatna pravna pomoć, nije dužan nadoknaditi troškove pravne pomoći." -/
def c23 : FRule Features Outcome :=
  ⟨"čl. 23", [⟨fun f => decide (f.lost = true), .always⟩], Outcome.free⟩
def g23 : FRule Features Outcome := c23

def rules : List (FRule Features Outcome) :=
  [g20_1, g21_1, g23]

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

/-- Text, a3: no two rules give different outcomes for any value. -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) = .none := by decide

/-- Text, a4: no two rules give different outcomes for any value. -/
theorem text_overlaps_4 : checkOverlaps (Text.schedule.at a4) = .none := by decide

/-- Text, a5: no two rules give different outcomes for any value. -/
theorem text_overlaps_5 : checkOverlaps (Text.schedule.at a5) = .none := by decide

/-- Text, a6: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_6 : checkOverlaps (Text.schedule.at a6) =
    .found [([], "čl. 21 st. 1", "čl. 23"),
      ([], "čl. 23", "čl. 21 st. 1")] := by decide

/-- Text, a7: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_7 : checkOverlaps (Text.schedule.at a7) =
    .found [([], "čl. 21 st. 1", "čl. 23"),
      ([], "čl. 23", "čl. 21 st. 1")] := by decide

theorem text_reach_c20_1 : Text.g20_1.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g20_1.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c21_1 : Text.g21_1.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g21_1.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c23 : Text.g23.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g23.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A beneficiary of free legal aid, by whether the case was lost and whether the aid was cancelled for abuse or the means changed during the proceedings. -/
structure Return21 where
  /-- the case was lost -/
  lost : Bool
  /-- aid cancelled for abuse, or means changed so that the costs can be returned -/
  changed : Bool
  /-- the case was won, wholly or in part, and costs were awarded -/
  won : Bool
  deriving DecidableEq, Repr

/-- The measures of a `Return21`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Return21 where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false, false, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `Return21`. -/
def feat (s : Return21) : Features := ⟨s.lost, s.changed, s.won⟩

/-- čl. 21 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c21_1 : Norm Return21 Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 21 st. 1") Text.c21_1 []

/-- čl. 23, a duty with no exception written elsewhere. -/
abbrev n_c23 : Norm Return21 Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 23") Text.c23 []

theorem collide_c21_1_c23 : Collide n_c21_1 n_c23 ⟨true, true, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 21 st. 1 only, one under čl. 23 only): no
priority rule settles the collision. -/
theorem genuine_c21_1_c23 : GenuineConflictAt n_c21_1 n_c23 ⟨true, true, false⟩ :=
  ⟨collide_c21_1_c23, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, true, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨true, false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.HnkZbpp21
