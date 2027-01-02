import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.ZdkSzz32

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/zdk-szz-32.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Zenica-Doboj Zakon o socijalnoj zaštiti čl. 32: the care allowance, by whether aids let the old person move unaided.

* act: Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom, Službene novine Zeničko-dobojskog kantona 4/25 – prečišćeni tekst (13/07, 13/11, 14/12, 3/15, 2/16, 3/17, 16/22, 8/24); jurisdiction `canton-zenicko-dobojski`, rank `law`;
  version: the official consolidated text 4/25, as read in corpus/.
* situation: An old and infirm person with the right to the care allowance (čl. 30, 31), by whether orthopaedic or prosthetic aids let them make the movements needed to meet basic needs alone.
* measures: .
* feature `aids` (yes/no): uz pomagala može da vrši pokrete tijela (čl. 32 tač. a: "može uz upotrebu ortopedskih ili protetičkih pomagala da vrši pokrete tijela").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* gap domain: every old and infirm person with the right to the allowance (čl. 32: "Visina novčane naknade utvrđuje se u iznosima kako slijedi").
* reading: A person who could make the movements without any aid has no need of care by another person (čl. 30 st. 1) and is outside the situation type.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.ZdkSzz32

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom (Službene novine Zeničko-dobojskog kantona 4/25 – prečišćeni tekst (13/07, 13/11, 14/12, 3/15, 2/16, 3/17, 16/22, 8/24)). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom",
    gazette := "Službene novine Zeničko-dobojskog kantona 4/25 – prečišćeni tekst (13/07, 13/11, 14/12, 3/15, 2/16, 3/17, 16/22, 8/24)", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- uz pomagala može da vrši pokrete tijela (čl. 32 tač. a: "može uz upotrebu ortopedskih ili protetičkih pomagala da vrši pokrete tijela") -/
  aids : Bool
  deriving DecidableEq, Repr

/-- aids = false -/
def a0 : Features := ⟨false⟩
/-- aids = true -/
def a1 : Features := ⟨true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the allowance as a share of the average pay of the canton. -/
inductive Outcome where
  /-- 5% od prosječne plaće Kantona -/
  | p5
  /-- 10% od prosječne plaće Kantona -/
  | p10
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 32 tač. a, its own conditions: "5% od prosječne plaće Kantona za staro i nemoćno lice koje može uz upotrebu ortopedskih ili protetičkih pomagala da vrši pokrete tijela neophodne za samostalno zadovoljavanje osnovnih životnih potreba" -/
def c32_a : FRule Features Outcome :=
  ⟨"čl. 32 tač. a", [⟨fun f => decide (f.aids = true), .always⟩], Outcome.p5⟩
def g32_a : FRule Features Outcome := c32_a
/-- čl. 32 tač. b, its own conditions: "10% od prosječne plaće Kantona za staro i nemoćno lice koje ni uz korištenje ortopedskih ili protetičkih pomagala ne može da vrši pokrete tijela neophodne za samostalno zadovoljavanje osnovnih životnih potreba" -/
def c32_b : FRule Features Outcome :=
  ⟨"čl. 32 tač. b", [⟨fun f => decide (f.aids = false), .always⟩], Outcome.p10⟩
def g32_b : FRule Features Outcome := c32_b

def rules : List (FRule Features Outcome) :=
  [g32_a, g32_b]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every old and infirm person with the right to the allowance. -/
def domain : Condition := .always

end Text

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

theorem text_reach_c32_a : Text.g32_a.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g32_a.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c32_b : Text.g32_b.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g32_b.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.ZdkSzz32
