import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihPsi906

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-psi-9-06-28.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Repealed FBiH Pravilnik o polaganju stručnih ispita (9/06) čl. 4 st. 1 and čl. 28 st. 1–2: which parts of the professional examination a candidate sat, by the examinations already passed and the degree acquired since.

* act: Pravilnik o polaganju stručnih ispita iz oblasti arhitekture, građevinarstva, elektrotehnike, mašinstva i saobraćaja, Službene novine Federacije BiH 9/06, 6/08, 4/10, 42/11, 65/11, 14/17; jurisdiction `fbih`, rank `bylaw`;
  version: 9/06 with 6/08, 4/10, 42/11, 65/11 and 14/17 applied, as it stood when 41/18 replaced it (in force to 30. 5. 2018); not an official consolidated text.
* situation: A candidate who applied to sit the professional examination under the 9/06 rulebook (to 30. 5. 2018), by three yes/no facts: whether, after passing the examination, the candidate acquired a higher degree (čl. 28 st. 1); whether the candidate passed the professional examination in a field (čl. 28 st. 2); whether the application is for another field or another direction (smjer) of the same field (čl. 28 st. 2). The act numbers no paragraph: 'st. 1' and 'st. 2' are its first and second paragraphs, as norms.jsonl counts them. The features are independent here; which combinations occur is read by hand. Copied from the approach of fbih-psi-29 (41/18 čl. 29); the 9/06 version has no counterpart of 41/18 čl. 29 st. 3.
* measures: .
* feature `visaSprema` (yes/no): kandidat je poslije položenog ispita stekao viši stepen stručne spreme (čl. 28 st. 1) (čl. 28 st. 1: "Kandidat koji je poslije položenog ispita stekao viši stepen stručne spreme").
* feature `polozioOblast` (yes/no): kandidat je položio stručni ispit iz određene oblasti (čl. 28 st. 2) (čl. 28 st. 2: "Kandidat koji je položio stručni ispit iz određene oblasti").
* feature `drugaOblast` (yes/no): zahtjev je za polaganje stručnog ispita iz druge oblasti ili drugog smjera iste oblasti (čl. 28 st. 2) (čl. 28 st. 2: "koji podnese zahjev za polaganje stručnog ispita iz druge oblasti ili drugog smjera iste oblasti").
* the search runs once per feature assignment (8, `assignments`), each a threshold grid.
* no gap search: čl. 4 st. 1 gives every candidate the whole examination (a written and an oral part, the oral part special and general, čl. 5 st. 1), so every assignment has an outcome and a gap search would find none.
* reading: The outcome is the scope of the examination the candidate sits on one application, read as exclusive values (Outcomes.exact): the whole examination of čl. 4 st. 1 and čl. 5 st. 1 (written part; oral part, special and general), or only the special part (čl. 28: 'polaže samo posebni dio', which čl. 27 odjeljak 5 A calls the defence of the written paper, so no general part).
* reading: 'polaže' in čl. 28 is read as fixing what the candidate sits (the extraction calls both paragraphs permissions; the words are the indicative 'polaže', without 'može'), as in fbih-psi-29.
* reading: The act numbers no paragraph; the citations 'st. 1' and 'st. 2' name its paragraphs in order, as norms.jsonl and coverage.py count them (run.py reads 'st. N' of an article without numbered paragraphs as its N-th paragraph, MH-647).
* reading: visaSprema is one fact; the purpose words 'da bi mogao obavljati poslove uslovljene tim stepenom' are read as describing why such a candidate applies, not as a further condition.
* not modelled (unsupported): čl. 4 st. 2, "Pismeni dio ispita sastoji se od izrade pismenog rada": what the written part consists of (a written paper by the kind and degree of schooling), not a scope of the examination by the candidate's facts.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihPsi906

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Pravilnik o polaganju stručnih ispita iz oblasti arhitekture, građevinarstva, elektrotehnike, mašinstva i saobraćaja (Službene novine Federacije BiH 9/06, 6/08, 4/10, 42/11, 65/11, 14/17). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o polaganju stručnih ispita iz oblasti arhitekture, građevinarstva, elektrotehnike, mašinstva i saobraćaja",
    gazette := "Službene novine Federacije BiH 9/06, 6/08, 4/10, 42/11, 65/11, 14/17", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- kandidat je poslije položenog ispita stekao viši stepen stručne spreme (čl. 28 st. 1) (čl. 28 st. 1: "Kandidat koji je poslije položenog ispita stekao viši stepen stručne spreme") -/
  visaSprema : Bool
  /-- kandidat je položio stručni ispit iz određene oblasti (čl. 28 st. 2) (čl. 28 st. 2: "Kandidat koji je položio stručni ispit iz određene oblasti") -/
  polozioOblast : Bool
  /-- zahtjev je za polaganje stručnog ispita iz druge oblasti ili drugog smjera iste oblasti (čl. 28 st. 2) (čl. 28 st. 2: "koji podnese zahjev za polaganje stručnog ispita iz druge oblasti ili drugog smjera iste oblasti") -/
  drugaOblast : Bool
  deriving DecidableEq, Repr

/-- visaSprema = false, polozioOblast = false, drugaOblast = false -/
def a0 : Features := ⟨false, false, false⟩
/-- visaSprema = false, polozioOblast = false, drugaOblast = true -/
def a1 : Features := ⟨false, false, true⟩
/-- visaSprema = false, polozioOblast = true, drugaOblast = false -/
def a2 : Features := ⟨false, true, false⟩
/-- visaSprema = false, polozioOblast = true, drugaOblast = true -/
def a3 : Features := ⟨false, true, true⟩
/-- visaSprema = true, polozioOblast = false, drugaOblast = false -/
def a4 : Features := ⟨true, false, false⟩
/-- visaSprema = true, polozioOblast = false, drugaOblast = true -/
def a5 : Features := ⟨true, false, true⟩
/-- visaSprema = true, polozioOblast = true, drugaOblast = false -/
def a6 : Features := ⟨true, true, false⟩
/-- visaSprema = true, polozioOblast = true, drugaOblast = true -/
def a7 : Features := ⟨true, true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7], fun f => by cases f with | mk x0 x1 x2 => cases x0 <;> cases x1 <;> cases x2 <;> decide⟩

/-- which parts of the professional examination the candidate sits on this application. -/
inductive Outcome where
  /-- pismenog i usmenog dijela -/
  | cijeli
  /-- samo posebni dio -/
  | samoPosebni
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 4 st. 1, its own conditions: "Ispit se sastoji od pismenog i usmenog dijela." -/
def c4_1 : FRule Features Outcome :=
  ⟨"čl. 4 st. 1", [⟨fun _ => true, .always⟩], Outcome.cijeli⟩
def g4_1 : FRule Features Outcome := c4_1
/-- čl. 28 st. 1, its own conditions: "Kandidat koji je poslije položenog ispita stekao viši stepen stručne spreme da bi mogao obavljati poslove uslovljene tim stepenom stručne spreme, polaže samo posebni dio ispita." -/
def c28_1 : FRule Features Outcome :=
  ⟨"čl. 28 st. 1", [⟨fun f => decide (f.visaSprema = true), .always⟩], Outcome.samoPosebni⟩
def g28_1 : FRule Features Outcome := c28_1
/-- čl. 28 st. 2, its own conditions: "Kandidat koji je položio stručni ispit iz određene oblasti i koji podnese zahjev za polaganje stručnog ispita iz druge oblasti ili drugog smjera iste oblasti, polaže samo posebni dio stručnog ispita." -/
def c28_2 : FRule Features Outcome :=
  ⟨"čl. 28 st. 2", [⟨fun f => decide (f.polozioOblast = true) && decide (f.drugaOblast = true), .always⟩], Outcome.samoPosebni⟩
def g28_2 : FRule Features Outcome := c28_2

def rules : List (FRule Features Outcome) :=
  [g4_1, g28_1, g28_2]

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
    .found [([], "čl. 4 st. 1", "čl. 28 st. 2"),
      ([], "čl. 28 st. 2", "čl. 4 st. 1")] := by decide

/-- Text, a4: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_4 : checkOverlaps (Text.schedule.at a4) =
    .found [([], "čl. 4 st. 1", "čl. 28 st. 1"),
      ([], "čl. 28 st. 1", "čl. 4 st. 1")] := by decide

/-- Text, a5: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_5 : checkOverlaps (Text.schedule.at a5) =
    .found [([], "čl. 4 st. 1", "čl. 28 st. 1"),
      ([], "čl. 28 st. 1", "čl. 4 st. 1")] := by decide

/-- Text, a6: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_6 : checkOverlaps (Text.schedule.at a6) =
    .found [([], "čl. 4 st. 1", "čl. 28 st. 1"),
      ([], "čl. 28 st. 1", "čl. 4 st. 1")] := by decide

/-- Text, a7: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_7 : checkOverlaps (Text.schedule.at a7) =
    .found [([], "čl. 4 st. 1", "čl. 28 st. 1"),
      ([], "čl. 4 st. 1", "čl. 28 st. 2"),
      ([], "čl. 28 st. 1", "čl. 4 st. 1"),
      ([], "čl. 28 st. 2", "čl. 4 st. 1")] := by decide

theorem text_reach_c4_1 : Text.g4_1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g4_1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c28_1 : Text.g28_1.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g28_1.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c28_2 : Text.g28_2.Holds a3 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g28_2.cond a3) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A candidate who applied to sit the professional examination under the 9/06 rulebook (to 30. 5. 2018), by three yes/no facts: whether, after passing the examination, the candidate acquired a higher degree (čl. 28 st. 1); whether the candidate passed the professional examination in a field (čl. 28 st. 2); whether the application is for another field or another direction (smjer) of the same field (čl. 28 st. 2). The act numbers no paragraph: 'st. 1' and 'st. 2' are its first and second paragraphs, as norms.jsonl counts them. The features are independent here; which combinations occur is read by hand. Copied from the approach of fbih-psi-29 (41/18 čl. 29); the 9/06 version has no counterpart of 41/18 čl. 29 st. 3. -/
structure Candidate where
  /-- kandidat je poslije položenog ispita stekao viši stepen stručne spreme (čl. 28 st. 1) -/
  visaSprema : Bool
  /-- kandidat je položio stručni ispit iz određene oblasti (čl. 28 st. 2) -/
  polozioOblast : Bool
  /-- zahtjev je za polaganje stručnog ispita iz druge oblasti ili drugog smjera iste oblasti (čl. 28 st. 2) -/
  drugaOblast : Bool
  deriving DecidableEq, Repr

/-- The measures of a `Candidate`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Candidate where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false, false, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `Candidate`. -/
def feat (s : Candidate) : Features := ⟨s.visaSprema, s.polozioOblast, s.drugaOblast⟩

/-- čl. 4 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c4_1 : Norm Candidate Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 4 st. 1") Text.c4_1 []

/-- čl. 28 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c28_2 : Norm Candidate Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 28 st. 2") Text.c28_2 []

/-- čl. 28 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c28_1 : Norm Candidate Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 28 st. 1") Text.c28_1 []

theorem collide_c4_1_c28_2 : Collide n_c4_1 n_c28_2 ⟨false, true, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 28 st. 2 is strictly narrower than čl. 4 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c4_1_c28_2 : Settled n_c28_2 n_c4_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c4_1_c28_2 : ¬ GenuineConflict n_c4_1 n_c28_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c4_1_c28_2)

theorem collide_c4_1_c28_1 : Collide n_c4_1 n_c28_1 ⟨true, false, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 28 st. 1 is strictly narrower than čl. 4 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c4_1_c28_1 : Settled n_c28_1 n_c4_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c4_1_c28_1 : ¬ GenuineConflict n_c4_1 n_c28_1 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c4_1_c28_1)

end BihLaw.Discovery.FbihPsi906
