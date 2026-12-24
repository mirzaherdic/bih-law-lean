import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihZuf26

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-zuf-26.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Zakon o udruženjima i fondacijama čl. 26 st. 2–3 and čl. 36 st. 1: the authority that keeps the register in which an organisation is entered.

* act: Zakon o udruženjima i fondacijama, Službene novine Federacije BiH 45/02; jurisdiction `fbih`, rank `law`;
  version: 45/02 (no amending law found).
* situation: The entry of an organisation in a register under the FBiH law, by its kind (association, foundation, foreign non-governmental organisation) and by whether its statute provides for work in two or more cantons or in one.
* measures: .
* feature `organisation` (`association` (Registar udruženja), `foundation` (fondacija), `foreignNgo` (stranih nevladinih organizacija)): vrsta organizacije (čl. 26 st. 3: "Registar svih fondacija i svih stranih nevladinih organizacija vodi Federalno ministarstvo.").
* feature `severalCantons` (yes/no): statutom se predviđa djelovanje na području dva ili više kantona (čl. 26 st. 2: "ako se statutom udruženja predvidi da će udruženje djelovati na području dva ili više kantona").
* the search runs once per feature assignment (6, `assignments`), each a threshold grid.
* no gap search: the act does not say that every statute names the cantons of its work (čl. 14 does not ask for it), so a domain of the three kinds and two areas would assume what is in question; the association whose statute is silent on the area was read by hand (documentation/leads/mh-999-associations.md).
* reading: Every situation is a registration in which the statute names the area of work, one canton or more; an association whose statute is silent on it is outside the grid, for every rule alike.
* reading: An organisation is entered in the register of one keeper, so the Federal Ministry and the cantonal body exclude each other (Outcomes.exact).
* reading: The associations of Republika Srpska (čl. 5) are entered in the same registers 'u skladu sa članom 26', so they are not a further category.
* not modelled (unsupported): čl. 5 st. 2, "rješenje o upisu u registar udruženja odnosno fondacija u Federalnom ministarstvu pravde": names both keepers without a condition of its own and refers to čl. 26 for the choice.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihZuf26

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o udruženjima i fondacijama (Službene novine Federacije BiH 45/02). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o udruženjima i fondacijama",
    gazette := "Službene novine Federacije BiH 45/02", article }

/-- vrsta organizacije (čl. 26 st. 3: "Registar svih fondacija i svih stranih nevladinih organizacija vodi Federalno ministarstvo."). -/
inductive Organisation where
  /-- Registar udruženja (čl. 26 st. 2) -/
  | association
  /-- fondacija (čl. 26 st. 3) -/
  | foundation
  /-- stranih nevladinih organizacija (čl. 26 st. 3) -/
  | foreignNgo
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- vrsta organizacije (čl. 26 st. 3: "Registar svih fondacija i svih stranih nevladinih organizacija vodi Federalno ministarstvo.") -/
  organisation : Organisation
  /-- statutom se predviđa djelovanje na području dva ili više kantona (čl. 26 st. 2: "ako se statutom udruženja predvidi da će udruženje djelovati na području dva ili više kantona") -/
  severalCantons : Bool
  deriving DecidableEq, Repr

/-- organisation = association, severalCantons = false -/
def a0 : Features := ⟨.association, false⟩
/-- organisation = association, severalCantons = true -/
def a1 : Features := ⟨.association, true⟩
/-- organisation = foundation, severalCantons = false -/
def a2 : Features := ⟨.foundation, false⟩
/-- organisation = foundation, severalCantons = true -/
def a3 : Features := ⟨.foundation, true⟩
/-- organisation = foreignNgo, severalCantons = false -/
def a4 : Features := ⟨.foreignNgo, false⟩
/-- organisation = foreignNgo, severalCantons = true -/
def a5 : Features := ⟨.foreignNgo, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- the authority that keeps the register. -/
inductive Outcome where
  /-- Federalno ministarstvo -/
  | federal
  /-- kantonalni organ -/
  | cantonal
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 26 st. 2 clause 1, its own conditions: "Registar udruženja vodi Federalno ministarstvo ako se statutom udruženja predvidi da će udruženje djelovati na području dva ili više kantona" -/
def c26_2_k1 : FRule Features Outcome :=
  ⟨"čl. 26 st. 2 clause 1", [⟨fun f => decide (f.organisation = .association) && decide (f.severalCantons = true), .always⟩], Outcome.federal⟩
def g26_2_k1 : FRule Features Outcome := c26_2_k1
/-- čl. 26 st. 2 clause 2, its own conditions: "ako se statutom predvidi da će udruženje djelovati na području jednog kantona, registar udruženja će vodit kantonalni organ" -/
def c26_2_k2 : FRule Features Outcome :=
  ⟨"čl. 26 st. 2 clause 2", [⟨fun f => decide (f.organisation = .association) && decide (f.severalCantons = false), .always⟩], Outcome.cantonal⟩
def g26_2_k2 : FRule Features Outcome := c26_2_k2
/-- čl. 26 st. 3, its own conditions: "Registar svih fondacija i svih stranih nevladinih organizacija vodi Federalno ministarstvo." | "Registar svih fondacija i svih stranih nevladinih organizacija vodi Federalno ministarstvo." -/
def c26_3 : FRule Features Outcome :=
  ⟨"čl. 26 st. 3", [⟨fun f => decide (f.organisation = .foundation), .always⟩, ⟨fun f => decide (f.organisation = .foreignNgo), .always⟩], Outcome.federal⟩
def g26_3 : FRule Features Outcome := c26_3
/-- čl. 36 st. 1, its own conditions: "U registar Federalnog ministarstva upisuju se strane i međunarodne nevladine organizacije." -/
def c36_1 : FRule Features Outcome :=
  ⟨"čl. 36 st. 1", [⟨fun f => decide (f.organisation = .foreignNgo), .always⟩], Outcome.federal⟩
def g36_1 : FRule Features Outcome := c36_1

def rules : List (FRule Features Outcome) :=
  [g26_2_k1, g26_2_k2, g26_3, g36_1]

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

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c26_2_k1 : Text.g26_2_k1.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g26_2_k1.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c26_2_k2 : Text.g26_2_k2.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g26_2_k2.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c26_3 : Text.g26_3.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g26_3.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c36_1 : Text.g36_1.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g36_1.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.FbihZuf26
