import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.UskZbpp19

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/usk-zbpp-19.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

USK Zakon o pružanju besplatne pravne pomoći čl. 16 st. 4 and 19 st. 2: appeal against the director's decision, by its ground.

* act: Zakon o pružanju besplatne pravne pomoći, Službeni glasnik Unsko-sanskog kantona 22/12, 3/16, 7/24; jurisdiction `canton-unsko-sanski`, rank `law`;
  version: 22/12 with 3/16 and 7/24 applied here (no official consolidated text).
* situation: A decision of the head of the Institute on a request or on the withdrawal of granted aid, by whether it refuses or withdraws aid on a ground of čl. 16 st. 1 or 2.
* measures: .
* feature `ground16` (yes/no): a decision that refuses or withdraws aid on a ground of čl. 16 (čl. 16 st. 3: "U slučaju iz stava (1) i (2) ovog člana, direktor Zavoda će rješenjem odbiti ili uskratiti dalje pružanje pravne pomoći.").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* no gap search: čl. 19 st. 2 covers every decision of st. 1.
* reading: The decision of čl. 16 st. 3 is read as one of those of čl. 19 st. 1: the same head of the Institute decides 'o zahtjevu' and 'o otkazivanju odobrene pravne pomoći'.
* reading: 'Korisnik' in čl. 19 st. 2 is read as the addressee of the decision, as čl. 19 st. 1 also covers the decision that refuses a request.
* not modelled (unsupported): čl. 20 st. 3, "primjenjuju se odredbe člana 19.ovog zakona": a reference to the whole of čl. 19, no outcome of its own.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.UskZbpp19

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o pružanju besplatne pravne pomoći (Službeni glasnik Unsko-sanskog kantona 22/12, 3/16, 7/24). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o pružanju besplatne pravne pomoći",
    gazette := "Službeni glasnik Unsko-sanskog kantona 22/12, 3/16, 7/24", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- a decision that refuses or withdraws aid on a ground of čl. 16 (čl. 16 st. 3: "U slučaju iz stava (1) i (2) ovog člana, direktor Zavoda će rješenjem odbiti ili uskratiti dalje pružanje pravne pomoći.") -/
  ground16 : Bool
  deriving DecidableEq, Repr

/-- ground16 = false -/
def a0 : Features := ⟨false⟩
/-- ground16 = true -/
def a1 : Features := ⟨true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- whether an appeal lies. -/
inductive Outcome where
  /-- ima pravo uložiti žalbu -/
  | open
  /-- nije dopuštena žalba -/
  | barred
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 16 st. 4, its own conditions: "Rješenja iz stava (3) ovog člana su konačna i protiv njih nije dopuštena žalba" -/
def c16_4 : FRule Features Outcome :=
  ⟨"čl. 16 st. 4", [⟨fun f => decide (f.ground16 = true), .always⟩], Outcome.barred⟩
def g16_4 : FRule Features Outcome := c16_4
/-- čl. 19 st. 2, its own conditions: "Protiv rješenja iz stava (1) ovog člana korisnik ima pravo uložiti žalbu" -/
def c19_2 : FRule Features Outcome :=
  ⟨"čl. 19 st. 2", [⟨fun _ => true, .always⟩], Outcome.open⟩
def g19_2 : FRule Features Outcome := c19_2

def rules : List (FRule Features Outcome) :=
  [g16_4, g19_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([], "čl. 16 st. 4", "čl. 19 st. 2"),
      ([], "čl. 19 st. 2", "čl. 16 st. 4")] := by decide

theorem text_reach_c16_4 : Text.g16_4.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g16_4.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c19_2 : Text.g19_2.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g19_2.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A decision of the head of the Institute on a request or on the withdrawal of granted aid, by whether it refuses or withdraws aid on a ground of čl. 16 st. 1 or 2. -/
structure Decision19 where
  /-- a decision that refuses or withdraws aid on a ground of čl. 16 -/
  ground16 : Bool
  deriving DecidableEq, Repr

/-- The measures of a `Decision19`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Decision19 where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `Decision19`. -/
def feat (s : Decision19) : Features := ⟨s.ground16⟩

/-- čl. 16 st. 4, a duty with no exception written elsewhere. -/
abbrev n_c16_4 : Norm Decision19 Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 16 st. 4") Text.c16_4 []

/-- čl. 19 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c19_2 : Norm Decision19 Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 19 st. 2") Text.c19_2 []

theorem collide_c16_4_c19_2 : Collide n_c16_4 n_c19_2 ⟨true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 16 st. 4 is strictly narrower than čl. 19 st. 2 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c16_4_c19_2 : Settled n_c16_4 n_c19_2 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c16_4_c19_2 : ¬ GenuineConflict n_c16_4 n_c19_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inl settled_c16_4_c19_2)

end BihLaw.Discovery.UskZbpp19
