import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.TkZup32

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/tk-zup-32.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Tuzlanski kanton Zakon o unutarnjim poslovima čl. 32 st. 2–3: whether a decision of the Independent Board is adopted, by the number of members who voted for it and whether it is a decision on the director of the Police Administration.

* act: Zakon o unutarnjim poslovima Tuzlanskog kantona, Službene novine Tuzlanskog kantona 4/10, 5/11, 14/11, 2/12, 8/13, 10/14, 9/15, 13/16, 14/17, 11/18, 14/18; jurisdiction `canton-tuzlanski`, rank `law`;
  version: the corpus text of 4/10 with the ten amending laws to 14/18 applied (čl. 32 st. 3 as renamed by 11/18 čl. 1: 'директора Управе полиције' for 'policijskog komesara').
* situation: One decision put to the vote of the Independent Board of Tuzlanski kanton (seven members, čl. 24 st. 1), with the number of members who voted for it and whether it is the decision on the selection, the proposal for dismissal or the annual evaluation of the director of the Police Administration.
* measures: broj članova koji su glasali za odluku (član; čl. 32 st. 2: "ako je za njih glasalo najmanje četiri člana").
* feature `director` (yes/no): the decision is on the selection, the proposal for dismissal or the annual evaluation of the director of the Police Administration (čl. 32 st. 3) (čl. 32 st. 3: "Odluka o izboru, prijedlogu o smjeni i godišnjoj ocjeni rada").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* gap domain: every decision of the Independent Board put to the vote: st. 2 speaks of the Board's decisions in general ('Odluke Nezavisnog odbora'), st. 3 of three kinds of them (čl. 32 st. 2: "Odluke Nezavisnog odbora su donesene, ako je za njih glasalo najmanje četiri člana.").
* exception read: čl. 32 st. 2 does not apply where director = true (čl. 32 st. 3: "Odluka o izboru, prijedlogu o smjeni i godišnjoj ocjeni rada"): st. 3 names three kinds of the Board's decisions and sets them a majority of its own (five members); it is read as the special rule for those decisions, so the general majority of st. 2 governs the other decisions only
* reading: The measure is the number of members who voted for the decision ('glasalo najmanje četiri člana', 'najmanje pet članova'), a whole count; 'najmanje' is at least (ge). The Board has seven members (čl. 24 st. 1); counts above seven do not occur, and the grid's answers hold for every count.
* reading: Both paragraphs are read as stating the condition of adoption (a contrario rules): below the majority the decision is not adopted. Two different outcomes clash (Outcomes.exact).
* reading: St. 3 is read as an exception to st. 2 for the three kinds of decision it names (the unless of the st. 2 rule); the noexc variant drops that reading.
* not modelled (unsupported): čl. 32 st. 1, "Nezavisni odbor ima kvorum, ukoliko sjednici Nezavisnog odbora prisustvuje najmanje pet članova.": the quorum counts the members present, another measure than the votes for a decision, and gives no outcome on adoption; it was read: a session with a quorum of five can reach both majorities.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.TkZup32

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o unutarnjim poslovima Tuzlanskog kantona (Službene novine Tuzlanskog kantona 4/10, 5/11, 14/11, 2/12, 8/13, 10/14, 9/15, 13/16, 14/17, 11/18, 14/18). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o unutarnjim poslovima Tuzlanskog kantona",
    gazette := "Službene novine Tuzlanskog kantona 4/10, 5/11, 14/11, 2/12, 8/13, 10/14, 9/15, 13/16, 14/17, 11/18, 14/18", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- the decision is on the selection, the proposal for dismissal or the annual evaluation of the director of the Police Administration (čl. 32 st. 3) (čl. 32 st. 3: "Odluka o izboru, prijedlogu o smjeni i godišnjoj ocjeni rada") -/
  director : Bool
  deriving DecidableEq, Repr

/-- director = false -/
def a0 : Features := ⟨false⟩
/-- director = true -/
def a1 : Features := ⟨true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- whether the decision is adopted. -/
inductive Outcome where
  /-- donesena -/
  | donesena
  /-- nije donesena -/
  | nijeDonesena
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "broj članova koji su glasali za odluku", unit := "član" }]

/-- čl. 32 st. 2, its own conditions: "Odluke Nezavisnog odbora su donesene, ako je za njih glasalo najmanje četiri člana." -/
def c32_2 : FRule Features Outcome :=
  ⟨"čl. 32 st. 2", [⟨fun _ => true, (.atom (.cmp 0 .ge 4 "član"))⟩], Outcome.donesena⟩
/-- čl. 32 st. 2 as the grid takes it, minus its exceptions (čl. 32 st. 3: "Odluka o izboru, prijedlogu o smjeni i godišnjoj ocjeni rada"). -/
def g32_2 : FRule Features Outcome := c32_2.minus [(fun f => decide (f.director = true))]
/-- čl. 32 st. 2 (a contrario), its own conditions: "Odluke Nezavisnog odbora su donesene, ako je za njih glasalo najmanje četiri člana." -/
def c32_2_ac : FRule Features Outcome :=
  ⟨"čl. 32 st. 2 (a contrario)", [⟨fun _ => true, (.atom (.cmp 0 .lt 4 "član"))⟩], Outcome.nijeDonesena⟩
def g32_2_ac : FRule Features Outcome := c32_2_ac
/-- čl. 32 st. 3, its own conditions: "Odluka o izboru, prijedlogu o smjeni i godišnjoj ocjeni rada директора Управе полиције je donesena, ako je za nju glasalo najmanje pet članova." -/
def c32_3 : FRule Features Outcome :=
  ⟨"čl. 32 st. 3", [⟨fun f => decide (f.director = true), (.atom (.cmp 0 .ge 5 "član"))⟩], Outcome.donesena⟩
def g32_3 : FRule Features Outcome := c32_3
/-- čl. 32 st. 3 (a contrario), its own conditions: "Odluka o izboru, prijedlogu o smjeni i godišnjoj ocjeni rada директора Управе полиције je donesena, ako je za nju glasalo najmanje pet članova." -/
def c32_3_ac : FRule Features Outcome :=
  ⟨"čl. 32 st. 3 (a contrario)", [⟨fun f => decide (f.director = true), (.atom (.cmp 0 .lt 5 "član"))⟩], Outcome.nijeDonesena⟩
def g32_3_ac : FRule Features Outcome := c32_3_ac

def rules : List (FRule Features Outcome) :=
  [g32_2, g32_2_ac, g32_3, g32_3_ac]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every decision of the Independent Board put to the vote: st. 2 speaks of the Board's decisions in general ('Odluke Nezavisnog odbora'), st. 3 of three kinds of them. -/
def domain : Condition := .always

end Text

namespace Noexc

/-! Reading: the provisions as written without the exceptions read from other provisions (`unless`): what each exception reading removes. -/

def measures : List Measure := [{ name := "broj članova koji su glasali za odluku", unit := "član" }]

/-- čl. 32 st. 2, its own conditions: "Odluke Nezavisnog odbora su donesene, ako je za njih glasalo najmanje četiri člana." -/
def c32_2 : FRule Features Outcome :=
  ⟨"čl. 32 st. 2", [⟨fun _ => true, (.atom (.cmp 0 .ge 4 "član"))⟩], Outcome.donesena⟩
def g32_2 : FRule Features Outcome := c32_2
/-- čl. 32 st. 2 (a contrario), its own conditions: "Odluke Nezavisnog odbora su donesene, ako je za njih glasalo najmanje četiri člana." -/
def c32_2_ac : FRule Features Outcome :=
  ⟨"čl. 32 st. 2 (a contrario)", [⟨fun _ => true, (.atom (.cmp 0 .lt 4 "član"))⟩], Outcome.nijeDonesena⟩
def g32_2_ac : FRule Features Outcome := c32_2_ac
/-- čl. 32 st. 3, its own conditions: "Odluka o izboru, prijedlogu o smjeni i godišnjoj ocjeni rada директора Управе полиције je donesena, ako je za nju glasalo najmanje pet članova." -/
def c32_3 : FRule Features Outcome :=
  ⟨"čl. 32 st. 3", [⟨fun f => decide (f.director = true), (.atom (.cmp 0 .ge 5 "član"))⟩], Outcome.donesena⟩
def g32_3 : FRule Features Outcome := c32_3
/-- čl. 32 st. 3 (a contrario), its own conditions: "Odluka o izboru, prijedlogu o smjeni i godišnjoj ocjeni rada директора Управе полиције je donesena, ako je za nju glasalo najmanje pet članova." -/
def c32_3_ac : FRule Features Outcome :=
  ⟨"čl. 32 st. 3 (a contrario)", [⟨fun f => decide (f.director = true), (.atom (.cmp 0 .lt 5 "član"))⟩], Outcome.nijeDonesena⟩
def g32_3_ac : FRule Features Outcome := c32_3_ac

def rules : List (FRule Features Outcome) :=
  [g32_2, g32_2_ac, g32_3, g32_3_ac]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every decision of the Independent Board put to the vote: st. 2 speaks of the Board's decisions in general ('Odluke Nezavisnog odbora'), st. 3 of three kinds of them. -/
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

theorem text_reach_c32_2 : Text.g32_2.Holds a0 (Logic.vecFun [4]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g32_2.cond a0) = .found [[4]] by decide)
    (List.Mem.head _)

theorem text_reach_c32_2_ac : Text.g32_2_ac.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g32_2_ac.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c32_3 : Text.g32_3.Holds a1 (Logic.vecFun [5]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g32_3.cond a1) = .found [[5]] by decide)
    (List.Mem.head _)

theorem text_reach_c32_3_ac : Text.g32_3_ac.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g32_3_ac.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

/-- Noexc, a0: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_0 : checkOverlaps (Noexc.schedule.at a0) = .none := by decide

/-- Noexc, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_1 : checkOverlaps (Noexc.schedule.at a1) =
    .found [([4], "čl. 32 st. 2", "čl. 32 st. 3 (a contrario)"),
      ([4], "čl. 32 st. 3 (a contrario)", "čl. 32 st. 2")] := by decide

/-- Noexc, a0: every value of the domain has an outcome. -/
theorem noexc_gaps_0 : checkGaps (Noexc.schedule.at a0) Noexc.domain = .none := by decide

/-- Noexc, a1: every value of the domain has an outcome. -/
theorem noexc_gaps_1 : checkGaps (Noexc.schedule.at a1) Noexc.domain = .none := by decide

/-- Noexc: no gap on the domain for any feature assignment. -/
theorem noexc_complete : Noexc.schedule.Complete Noexc.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem noexc_reach_c32_2 : Noexc.g32_2.Holds a0 (Logic.vecFun [4]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g32_2.cond a0) = .found [[4]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c32_2_ac : Noexc.g32_2_ac.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g32_2_ac.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c32_3 : Noexc.g32_3.Holds a1 (Logic.vecFun [5]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g32_3.cond a1) = .found [[5]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c32_3_ac : Noexc.g32_3_ac.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g32_3_ac.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- One decision put to the vote of the Independent Board of Tuzlanski kanton (seven members, čl. 24 st. 1), with the number of members who voted for it and whether it is the decision on the selection, the proposal for dismissal or the annual evaluation of the director of the Police Administration. -/
structure BoardDecision where
  /-- the decision is on the selection, the proposal for dismissal or the annual evaluation of the director of the Police Administration (čl. 32 st. 3) -/
  director : Bool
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
def feat (s : BoardDecision) : Features := ⟨s.director⟩

/-- čl. 32 st. 2, a duty with its exceptions čl. 32 st. 3. -/
abbrev n_c32_2 : Norm BoardDecision Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 32 st. 2") Text.c32_2 [(src "čl. 32 st. 3", fun f => decide (f.director = true))]

/-- čl. 32 st. 3 (a contrario), a duty with no exception written elsewhere. -/
abbrev n_c32_3_ac : Norm BoardDecision Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 32 st. 3 (a contrario)") Text.c32_3_ac []

/-- Without the exceptions čl. 32 st. 2 and čl. 32 st. 3 (a contrario) collide (noexc, genuine); with them they
never do, for any feature assignment and value. -/
theorem apart_c32_2_c32_3_ac : ∀ s, ¬ Collide n_c32_2 n_c32_3_ac s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

end BihLaw.Discovery.TkZup32
