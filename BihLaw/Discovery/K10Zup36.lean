import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.K10Zup36

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/k10-zup-36.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Kanton 10 Zakon o unutarnjim poslovima čl. 36 st. 8–9: whether a decision of the Independent Board is adopted, by the number of members who voted for it and whether it is a decision on the police commissioner.

* act: Zakon o unutarnjim poslovima Kantona 10, Narodne novine Hercegbosanske županije 11/23, 10/26; jurisdiction `canton-10`, rank `law`;
  version: the corpus text of 11/23 with 10/26 applied (MH-1686).
* situation: One decision put to the vote of the Independent Board for selection and review of Kanton 10 (seven members, čl. 28 st. 1), with the number of members who voted for it and whether it is a decision on the selection, the proposal for dismissal, the annual evaluation or the disciplinary responsibility of the police commissioner (čl. 36 st. 9).
* measures: broj članova koji su glasali za odluku (član; čl. 36 st. 8: "za koje su glasovala najmanje četiri člana").
* feature `commissioner` (yes/no): the decision is one on the selection, the proposal for dismissal, the annual evaluation or the disciplinary responsibility of the police commissioner (čl. 36 st. 9) (čl. 36 st. 9: "Odluka o izboru, prijedlogu o smjeni, godišnjoj ocjeni rada policijskog komesara i disciplinskoj odgovornosti policijskog komesara").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* gap domain: every decision of the Independent Board put to the vote: st. 8 speaks of the decisions of regular sessions in general, st. 9 of the decisions on four matters concerning the police commissioner (čl. 36 st. 8: "Na redovnim sjednicama Neovisni odbor za izbor i reviziju donosi odluke, za koje su glasovala najmanje četiri člana.").
* exception read: čl. 36 st. 8 does not apply where commissioner = true (čl. 36 st. 9: "Odluka o izboru, prijedlogu o smjeni, godišnjoj ocjeni rada policijskog komesara i disciplinskoj odgovornosti policijskog komesara"): st. 9 names the decisions on four matters concerning the police commissioner and sets them a majority of its own (five members); it is read as the special rule for those decisions, so the general majority of st. 8 governs the other decisions only
* reading: The measure is the number of members who voted for the decision ('glasovala najmanje četiri člana', 'glasovalo najmanje pet članova'), a whole count; 'najmanje' is at least (ge). The Board has seven members (čl. 28 st. 1); counts above seven do not occur, and the grid's answers hold for every count.
* reading: Both paragraphs are read as stating the condition of adoption (a contrario rules): below the majority the decision is not adopted. Two different outcomes clash (Outcomes.exact).
* reading: St. 9 is read as an exception to st. 8 for the decisions it names (the unless of the st. 8 rule); the noexc variant drops that reading. St. 8 says 'Na redovnim sjednicama'; a decision on the commissioner may be taken at a regular session, so the two are not kept apart by the kind of session alone.
* not modelled (unsupported): čl. 36 st. 7, "Neovisni odbor za izbor i reviziju ima kvorum ukoliko je pet od sedam članova prisutno.": the quorum counts the members present, another measure than the votes for a decision, and gives no outcome on adoption; read: a session with a quorum of five can reach both majorities.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.K10Zup36

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o unutarnjim poslovima Kantona 10 (Narodne novine Hercegbosanske županije 11/23, 10/26). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o unutarnjim poslovima Kantona 10",
    gazette := "Narodne novine Hercegbosanske županije 11/23, 10/26", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- the decision is one on the selection, the proposal for dismissal, the annual evaluation or the disciplinary responsibility of the police commissioner (čl. 36 st. 9) (čl. 36 st. 9: "Odluka o izboru, prijedlogu o smjeni, godišnjoj ocjeni rada policijskog komesara i disciplinskoj odgovornosti policijskog komesara") -/
  commissioner : Bool
  deriving DecidableEq, Repr

/-- commissioner = false -/
def a0 : Features := ⟨false⟩
/-- commissioner = true -/
def a1 : Features := ⟨true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- whether the decision is adopted. -/
inductive Outcome where
  /-- donosi -/
  | donesena
  /-- ne donosi odluku -/
  | nijeDonesena
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "broj članova koji su glasali za odluku", unit := "član" }]

/-- čl. 36 st. 8, its own conditions: "Na redovnim sjednicama Neovisni odbor za izbor i reviziju donosi odluke, za koje su glasovala najmanje četiri člana." -/
def c36_8 : FRule Features Outcome :=
  ⟨"čl. 36 st. 8", [⟨fun _ => true, (.atom (.cmp 0 .ge 4 "član"))⟩], Outcome.donesena⟩
/-- čl. 36 st. 8 as the grid takes it, minus its exceptions (čl. 36 st. 9: "Odluka o izboru, prijedlogu o smjeni, godišnjoj ocjeni rada policijskog komesara i disciplinskoj odgovornosti policijskog komesara"). -/
def g36_8 : FRule Features Outcome := c36_8.minus [(fun f => decide (f.commissioner = true))]
/-- čl. 36 st. 8 (a contrario), its own conditions: "Na redovnim sjednicama Neovisni odbor za izbor i reviziju donosi odluke, za koje su glasovala najmanje četiri člana." -/
def c36_8_ac : FRule Features Outcome :=
  ⟨"čl. 36 st. 8 (a contrario)", [⟨fun _ => true, (.atom (.cmp 0 .lt 4 "član"))⟩], Outcome.nijeDonesena⟩
def g36_8_ac : FRule Features Outcome := c36_8_ac
/-- čl. 36 st. 9, its own conditions: "Odluka o izboru, prijedlogu o smjeni, godišnjoj ocjeni rada policijskog komesara i disciplinskoj odgovornosti policijskog komesara je donesena, ako je za nju glasovalo najmanje pet članova." -/
def c36_9 : FRule Features Outcome :=
  ⟨"čl. 36 st. 9", [⟨fun f => decide (f.commissioner = true), (.atom (.cmp 0 .ge 5 "član"))⟩], Outcome.donesena⟩
def g36_9 : FRule Features Outcome := c36_9
/-- čl. 36 st. 9 (a contrario), its own conditions: "Odluka o izboru, prijedlogu o smjeni, godišnjoj ocjeni rada policijskog komesara i disciplinskoj odgovornosti policijskog komesara je donesena, ako je za nju glasovalo najmanje pet članova." -/
def c36_9_ac : FRule Features Outcome :=
  ⟨"čl. 36 st. 9 (a contrario)", [⟨fun f => decide (f.commissioner = true), (.atom (.cmp 0 .lt 5 "član"))⟩], Outcome.nijeDonesena⟩
def g36_9_ac : FRule Features Outcome := c36_9_ac

def rules : List (FRule Features Outcome) :=
  [g36_8, g36_8_ac, g36_9, g36_9_ac]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every decision of the Independent Board put to the vote: st. 8 speaks of the decisions of regular sessions in general, st. 9 of the decisions on four matters concerning the police commissioner. -/
def domain : Condition := .always

end Text

namespace Noexc

/-! Reading: the provisions as written without the exceptions read from other provisions (`unless`): what each exception reading removes. -/

def measures : List Measure := [{ name := "broj članova koji su glasali za odluku", unit := "član" }]

/-- čl. 36 st. 8, its own conditions: "Na redovnim sjednicama Neovisni odbor za izbor i reviziju donosi odluke, za koje su glasovala najmanje četiri člana." -/
def c36_8 : FRule Features Outcome :=
  ⟨"čl. 36 st. 8", [⟨fun _ => true, (.atom (.cmp 0 .ge 4 "član"))⟩], Outcome.donesena⟩
def g36_8 : FRule Features Outcome := c36_8
/-- čl. 36 st. 8 (a contrario), its own conditions: "Na redovnim sjednicama Neovisni odbor za izbor i reviziju donosi odluke, za koje su glasovala najmanje četiri člana." -/
def c36_8_ac : FRule Features Outcome :=
  ⟨"čl. 36 st. 8 (a contrario)", [⟨fun _ => true, (.atom (.cmp 0 .lt 4 "član"))⟩], Outcome.nijeDonesena⟩
def g36_8_ac : FRule Features Outcome := c36_8_ac
/-- čl. 36 st. 9, its own conditions: "Odluka o izboru, prijedlogu o smjeni, godišnjoj ocjeni rada policijskog komesara i disciplinskoj odgovornosti policijskog komesara je donesena, ako je za nju glasovalo najmanje pet članova." -/
def c36_9 : FRule Features Outcome :=
  ⟨"čl. 36 st. 9", [⟨fun f => decide (f.commissioner = true), (.atom (.cmp 0 .ge 5 "član"))⟩], Outcome.donesena⟩
def g36_9 : FRule Features Outcome := c36_9
/-- čl. 36 st. 9 (a contrario), its own conditions: "Odluka o izboru, prijedlogu o smjeni, godišnjoj ocjeni rada policijskog komesara i disciplinskoj odgovornosti policijskog komesara je donesena, ako je za nju glasovalo najmanje pet članova." -/
def c36_9_ac : FRule Features Outcome :=
  ⟨"čl. 36 st. 9 (a contrario)", [⟨fun f => decide (f.commissioner = true), (.atom (.cmp 0 .lt 5 "član"))⟩], Outcome.nijeDonesena⟩
def g36_9_ac : FRule Features Outcome := c36_9_ac

def rules : List (FRule Features Outcome) :=
  [g36_8, g36_8_ac, g36_9, g36_9_ac]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every decision of the Independent Board put to the vote: st. 8 speaks of the decisions of regular sessions in general, st. 9 of the decisions on four matters concerning the police commissioner. -/
def domain : Condition := .always

end Noexc

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c36_8 : Text.g36_8.Holds a0 (Logic.vecFun [4]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g36_8.cond a0) = .found [[4]] by decide)
    (List.Mem.head _)

theorem text_reach_c36_8_ac : Text.g36_8_ac.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g36_8_ac.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c36_9 : Text.g36_9.Holds a1 (Logic.vecFun [5]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g36_9.cond a1) = .found [[5]] by decide)
    (List.Mem.head _)

theorem text_reach_c36_9_ac : Text.g36_9_ac.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g36_9_ac.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

/-- Noexc, a0: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_0 : checkOverlaps (Noexc.schedule.at a0) = .none := by decide

/-- Noexc, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_1 : checkOverlaps (Noexc.schedule.at a1) =
    .found [([4], "čl. 36 st. 8", "čl. 36 st. 9 (a contrario)"),
      ([4], "čl. 36 st. 9 (a contrario)", "čl. 36 st. 8")] := by decide

/-- Noexc, a0: every value of the domain has an outcome. -/
theorem noexc_gaps_0 : checkGaps (Noexc.schedule.at a0) Noexc.domain = .none := by decide

/-- Noexc, a1: every value of the domain has an outcome. -/
theorem noexc_gaps_1 : checkGaps (Noexc.schedule.at a1) Noexc.domain = .none := by decide

/-- Noexc: no gap on the domain for any feature assignment. -/
theorem noexc_complete : Noexc.schedule.Complete Noexc.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem noexc_reach_c36_8 : Noexc.g36_8.Holds a0 (Logic.vecFun [4]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g36_8.cond a0) = .found [[4]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c36_8_ac : Noexc.g36_8_ac.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g36_8_ac.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c36_9 : Noexc.g36_9.Holds a1 (Logic.vecFun [5]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g36_9.cond a1) = .found [[5]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c36_9_ac : Noexc.g36_9_ac.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g36_9_ac.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- One decision put to the vote of the Independent Board for selection and review of Kanton 10 (seven members, čl. 28 st. 1), with the number of members who voted for it and whether it is a decision on the selection, the proposal for dismissal, the annual evaluation or the disciplinary responsibility of the police commissioner (čl. 36 st. 9). -/
structure BoardDecision where
  /-- the decision is one on the selection, the proposal for dismissal, the annual evaluation or the disciplinary responsibility of the police commissioner (čl. 36 st. 9) -/
  commissioner : Bool
  /-- broj članova koji su glasali za odluku, in član -/
  votes : Nat
  deriving DecidableEq, Repr

/-- The measures of a `BoardDecision`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading BoardDecision where
  measures := Text.measures
  read s _ := s.votes
  build x := ⟨false, x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `BoardDecision`. -/
def feat (s : BoardDecision) : Features := ⟨s.commissioner⟩

/-- čl. 36 st. 8, a duty with its exceptions čl. 36 st. 9. -/
abbrev n_c36_8 : Norm BoardDecision Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 36 st. 8") Text.c36_8 [(src "čl. 36 st. 9", fun f => decide (f.commissioner = true))]

/-- čl. 36 st. 9 (a contrario), a duty with no exception written elsewhere. -/
abbrev n_c36_9_ac : Norm BoardDecision Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 36 st. 9 (a contrario)") Text.c36_9_ac []

/-- Without the exceptions čl. 36 st. 8 and čl. 36 st. 9 (a contrario) collide (noexc, genuine); with them they
never do, for any feature assignment and value. -/
theorem apart_c36_8_c36_9_ac : ∀ s, ¬ Collide n_c36_8 n_c36_9_ac s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

end BihLaw.Discovery.K10Zup36
