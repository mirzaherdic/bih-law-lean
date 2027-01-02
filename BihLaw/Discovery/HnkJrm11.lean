import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.HnkJrm11

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/hnk-jrm-11.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

HNK public order law čl. 11 st. 1 to 3: a ban on the activity, by a repeated offence and by the breach of an earlier ban.

* act: Zakon o javnom redu i miru, Službene novine Hercegovačko-neretvanskog kantona 9/09; jurisdiction `canton-hercegovacko-neretvanski`, rank `law`;
  version: Službene novine Hercegovačko-neretvanskog kantona 9/09, as read in corpus/.
* situation: The owner of a shop is judged for an offence of čl. 11 st. 1, by whether it is a repetition within a year and whether the owner acted against an earlier ban.
* measures: .
* feature `again` (yes/no): ponovljen prekršaj u roku od godine (čl. 11 st. 2: "U slučaju ponovljenog prekršaja").
* feature `broke` (yes/no): postupanje suprotno izrečenoj zabrani (čl. 11 st. 3: "postupi suprotno izrečenoj zaštitnoj mjeri").
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* gap domain: every offence of st. 1 by the owner of a shop (čl. 11 st. 1: "(1) Za prekršaje iz člana 5. stav (4) tačka d), g) i h); člana 7. i člana 8. ovog Zakona, privrednom društvu, drugom pravnom licu i posjedniku radnje može se izreći i zaštitna mjera zabrane obavljanja djelatnosti u trajanju do 6 (šest) mjeseci.").
* reading: The outcome is whether the ban may or must be imposed.
* reading: Only the owner of a shop is in all three paragraphs; companies are left out of st. 2 and the responsible person out of st. 1 and 3.
* reading: St. 3 is taken where the breach comes together with an offence of st. 1; a breach alone falls under st. 3 only.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.HnkJrm11

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o javnom redu i miru (Službene novine Hercegovačko-neretvanskog kantona 9/09). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law, act := "Zakon o javnom redu i miru",
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 9/09", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- ponovljen prekršaj u roku od godine (čl. 11 st. 2: "U slučaju ponovljenog prekršaja") -/
  again : Bool
  /-- postupanje suprotno izrečenoj zabrani (čl. 11 st. 3: "postupi suprotno izrečenoj zaštitnoj mjeri") -/
  broke : Bool
  deriving DecidableEq, Repr

/-- again = false, broke = false -/
def a0 : Features := ⟨false, false⟩
/-- again = false, broke = true -/
def a1 : Features := ⟨false, true⟩
/-- again = true, broke = false -/
def a2 : Features := ⟨true, false⟩
/-- again = true, broke = true -/
def a3 : Features := ⟨true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- whether the ban is left to the court or ordered. -/
inductive Outcome where
  /-- može se izreći -/
  | may
  /-- obavezno će se izreći -/
  | must
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 11 st. 1, its own conditions: "(1) Za prekršaje iz člana 5. stav (4) tačka d), g) i h); člana 7. i člana 8. ovog Zakona, privrednom društvu, drugom pravnom licu i posjedniku radnje može se izreći i zaštitna mjera zabrane obavljanja djelatnosti u trajanju do 6 (šest) mjeseci." -/
def c11_1 : FRule Features Outcome :=
  ⟨"čl. 11 st. 1", [⟨fun _ => true, .always⟩], Outcome.may⟩
def g11_1 : FRule Features Outcome := c11_1
/-- čl. 11 st. 2, its own conditions: "(2) U slučaju ponovljenog prekršaja iz stava (1), u roku od 1 godine, odgovornom licu ili posjedniku radnje, obavezno će se izreći zaštitna mjera zabrane obavljanja djelatnosti od 3 (tri) mjeseca do 6 (šest) mjeseci." -/
def c11_2 : FRule Features Outcome :=
  ⟨"čl. 11 st. 2", [⟨fun f => decide (f.again = true), .always⟩], Outcome.must⟩
def g11_2 : FRule Features Outcome := c11_2
/-- čl. 11 st. 3, its own conditions: "(3) Ista mjera će se izreći i ako lice iz stava (1) ovog člana postupi suprotno izrečenoj zaštitnoj mjeri." -/
def c11_3 : FRule Features Outcome :=
  ⟨"čl. 11 st. 3", [⟨fun f => decide (f.broke = true), .always⟩], Outcome.must⟩
def g11_3 : FRule Features Outcome := c11_3

def rules : List (FRule Features Outcome) :=
  [g11_1, g11_2, g11_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every offence of st. 1 by the owner of a shop. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([], "čl. 11 st. 1", "čl. 11 st. 3"),
      ([], "čl. 11 st. 3", "čl. 11 st. 1")] := by decide

/-- Text, a2: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) =
    .found [([], "čl. 11 st. 1", "čl. 11 st. 2"),
      ([], "čl. 11 st. 2", "čl. 11 st. 1")] := by decide

/-- Text, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) =
    .found [([], "čl. 11 st. 1", "čl. 11 st. 2"),
      ([], "čl. 11 st. 1", "čl. 11 st. 3"),
      ([], "čl. 11 st. 2", "čl. 11 st. 1"),
      ([], "čl. 11 st. 3", "čl. 11 st. 1")] := by decide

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

theorem text_reach_c11_1 : Text.g11_1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g11_1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c11_2 : Text.g11_2.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g11_2.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c11_3 : Text.g11_3.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g11_3.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- The owner of a shop is judged for an offence of čl. 11 st. 1, by whether it is a repetition within a year and whether the owner acted against an earlier ban. -/
structure Ban where
  /-- ponovljen prekršaj u roku od godine -/
  again : Bool
  /-- postupanje suprotno izrečenoj zabrani -/
  broke : Bool
  deriving DecidableEq, Repr

/-- The measures of a `Ban`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Ban where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `Ban`. -/
def feat (s : Ban) : Features := ⟨s.again, s.broke⟩

/-- čl. 11 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c11_1 : Norm Ban Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 11 st. 1") Text.c11_1 []

/-- čl. 11 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c11_3 : Norm Ban Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 11 st. 3") Text.c11_3 []

/-- čl. 11 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c11_2 : Norm Ban Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 11 st. 2") Text.c11_2 []

theorem collide_c11_1_c11_3 : Collide n_c11_1 n_c11_3 ⟨false, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 11 st. 3 is strictly narrower than čl. 11 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c11_1_c11_3 : Settled n_c11_3 n_c11_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c11_1_c11_3 : ¬ GenuineConflict n_c11_1 n_c11_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c11_1_c11_3)

theorem collide_c11_1_c11_2 : Collide n_c11_1 n_c11_2 ⟨true, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 11 st. 2 is strictly narrower than čl. 11 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c11_1_c11_2 : Settled n_c11_2 n_c11_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c11_1_c11_2 : ¬ GenuineConflict n_c11_1 n_c11_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c11_1_c11_2)

end BihLaw.Discovery.HnkJrm11
