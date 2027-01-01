import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.K10Zpbpp14

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/k10-zpbpp-14.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Kanton 10 law on free legal aid (9/16) čl. 14 st. 3, 4: whether the means of an adult family member in the household count against the applicant.

* act: Zakon o pružanju besplatne pravne pomoći, Narodne novine Hercegbosanske županije 9/16; jurisdiction `canton-10`, rank `law`;
  version: as published in 9/16; no amending act found.
* situation: An applicant for free legal aid, by whether an adult family member in the household can bear the costs of a lawyer and whether a family member in the household is the opposing party.
* measures: .
* feature `memberHasMeans` (yes/no): punoljetni član obitelji koji može snositi troškove odvjetnika (čl. 14 st. 3: "Ne smatra se građaninom lošeg imovnog stanja osoba koja živi u zajedničkom kućanstvu sa punoljetnim članom svoje obitelji, a koji je takvog imovinskog stanja daje u mogućnosti da snosi njegove troškove odvjetmčkih usluga").
* feature `memberIsOpponent` (yes/no): član obitelji je protivna stranka (čl. 14 st. 4: "neće se uzimati u obzir prihod i imovina članova obitelji korisnika pravne pomoći, koji sa njim žive u zajedničkom kućanstvu a protivne stranke su u postupku").
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* no gap search: The act does not say that every household is to fall under st. 3 or 4; where neither applies, st. 2 alone decides..
* reading: Both paragraphs speak of the same family member, an adult of the household. St. 3 makes that member's means a bar; st. 4 takes the income and property of a member who is the opposing party out of account when poor means are established.
* reading: St. 4 refers to the citizen of st. 2, the person whose poor means are to be established; st. 3 speaks of the same status. Whether st. 4 is meant as the exception to st. 3 as well is left to the finding: no clause says so.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.K10Zpbpp14

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o pružanju besplatne pravne pomoći (Narodne novine Hercegbosanske županije 9/16). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o pružanju besplatne pravne pomoći",
    gazette := "Narodne novine Hercegbosanske županije 9/16", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- punoljetni član obitelji koji može snositi troškove odvjetnika (čl. 14 st. 3: "Ne smatra se građaninom lošeg imovnog stanja osoba koja živi u zajedničkom kućanstvu sa punoljetnim članom svoje obitelji, a koji je takvog imovinskog stanja daje u mogućnosti da snosi njegove troškove odvjetmčkih usluga") -/
  memberHasMeans : Bool
  /-- član obitelji je protivna stranka (čl. 14 st. 4: "neće se uzimati u obzir prihod i imovina članova obitelji korisnika pravne pomoći, koji sa njim žive u zajedničkom kućanstvu a protivne stranke su u postupku") -/
  memberIsOpponent : Bool
  deriving DecidableEq, Repr

/-- memberHasMeans = false, memberIsOpponent = false -/
def a0 : Features := ⟨false, false⟩
/-- memberHasMeans = false, memberIsOpponent = true -/
def a1 : Features := ⟨false, true⟩
/-- memberHasMeans = true, memberIsOpponent = false -/
def a2 : Features := ⟨true, false⟩
/-- memberHasMeans = true, memberIsOpponent = true -/
def a3 : Features := ⟨true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- whether the means of the family member decide against the applicant. -/
inductive Outcome where
  /-- Ne smatra se građaninom lošeg imovnog stanja -/
  | counted
  /-- neće se uzimati u obzir prihod i imovina -/
  | leftOut
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 14 st. 3, its own conditions: "Ne smatra se građaninom lošeg imovnog stanja osoba koja živi u zajedničkom kućanstvu sa punoljetnim članom svoje obitelji, a koji je takvog imovinskog stanja daje u mogućnosti da snosi njegove troškove odvjetmčkih usluga" -/
def c14_3 : FRule Features Outcome :=
  ⟨"čl. 14 st. 3", [⟨fun f => decide (f.memberHasMeans = true), .always⟩], Outcome.counted⟩
def g14_3 : FRule Features Outcome := c14_3
/-- čl. 14 st. 4, its own conditions: "neće se uzimati u obzir prihod i imovina članova obitelji korisnika pravne pomoći, koji sa njim žive u zajedničkom kućanstvu a protivne stranke su u postupku" -/
def c14_4 : FRule Features Outcome :=
  ⟨"čl. 14 st. 4", [⟨fun f => decide (f.memberIsOpponent = true), .always⟩], Outcome.leftOut⟩
def g14_4 : FRule Features Outcome := c14_4

def rules : List (FRule Features Outcome) :=
  [g14_3, g14_4]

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
    .found [([], "čl. 14 st. 3", "čl. 14 st. 4"),
      ([], "čl. 14 st. 4", "čl. 14 st. 3")] := by decide

theorem text_reach_c14_3 : Text.g14_3.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g14_3.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c14_4 : Text.g14_4.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g14_4.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- An applicant for free legal aid, by whether an adult family member in the household can bear the costs of a lawyer and whether a family member in the household is the opposing party. -/
structure Applicant where
  /-- punoljetni član obitelji koji može snositi troškove odvjetnika -/
  memberHasMeans : Bool
  /-- član obitelji je protivna stranka -/
  memberIsOpponent : Bool
  deriving DecidableEq, Repr

/-- The measures of a `Applicant`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Applicant where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `Applicant`. -/
def feat (s : Applicant) : Features := ⟨s.memberHasMeans, s.memberIsOpponent⟩

/-- čl. 14 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c14_3 : Norm Applicant Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 14 st. 3") Text.c14_3 []

/-- čl. 14 st. 4, a duty with no exception written elsewhere. -/
abbrev n_c14_4 : Norm Applicant Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 14 st. 4") Text.c14_4 []

theorem collide_c14_3_c14_4 : Collide n_c14_3 n_c14_4 ⟨true, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 14 st. 3 only, one under čl. 14 st. 4 only): no
priority rule settles the collision. -/
theorem genuine_c14_3_c14_4 : GenuineConflictAt n_c14_3 n_c14_4 ⟨true, true⟩ :=
  ⟨collide_c14_3_c14_4, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.K10Zpbpp14
