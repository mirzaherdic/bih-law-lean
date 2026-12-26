import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BrckoZus17

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/brcko-zus-17.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Brčko Zakon o upravnim sporovima čl. 17 st. 2–3: the time limit for the claim that starts an administrative dispute.

* act: Zakon o upravnim sporovima Brčko Distrikta Bosne i Hercegovine, Službeni glasnik Brčko Distrikta BiH 4/00, 1/01; jurisdiction `brcko`, rank `law`;
  version: 4/00 with 1/01 applied.
* situation: A claim against an administrative act, by who lodges it (a party; the ombudsman) and by whether the act was delivered to the one who lodges it.
* measures: .
* feature `claimant` (`party` (stranci koja podnosi tužbu), `ombudsman` (Ombudsmena Bosne i Hercegovine)): podnosilac tužbe (čl. 17 st. 3: "Rok iz stava 2 ovog člana važi i za Ombudsmena Bosne i Hercegovine kada je ovlašten za podnošenje tužbe, ako mu je upravni akt dostavljen").
* feature `delivered` (yes/no): upravni akt je dostavljen podnosiocu tužbe (čl. 17 st. 3: "Rok iz stava 2 ovog člana važi i za Ombudsmena Bosne i Hercegovine kada je ovlašten za podnošenje tužbe, ako mu je upravni akt dostavljen").
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* no gap search: the act does not say what limit runs for a party to whom the act was not delivered (it can ask for delivery under the Zakon o upravnom postupku), so a domain of both claimants and both states of delivery would assume what is in question; read by hand (documentation/leads/mh-2344-administrative-disputes.md).
* reading: The 60 days of the ombudsman run from delivery to the party the act concerns; the two limits are compared as limits, whatever day starts them.
* reading: One claim has one time limit, so the two values exclude each other (Outcomes.exact).
* reading: Claims for silence (čl. 19) have no delivered act and are outside the situation.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BrckoZus17

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o upravnim sporovima Brčko Distrikta Bosne i Hercegovine (Službeni glasnik Brčko Distrikta BiH 4/00, 1/01). -/
def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o upravnim sporovima Brčko Distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko Distrikta BiH 4/00, 1/01", article }

/-- podnosilac tužbe (čl. 17 st. 3: "Rok iz stava 2 ovog člana važi i za Ombudsmena Bosne i Hercegovine kada je ovlašten za podnošenje tužbe, ako mu je upravni akt dostavljen"). -/
inductive Claimant where
  /-- stranci koja podnosi tužbu (čl. 17 st. 2) -/
  | party
  /-- Ombudsmena Bosne i Hercegovine (čl. 17 st. 3) -/
  | ombudsman
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- podnosilac tužbe (čl. 17 st. 3: "Rok iz stava 2 ovog člana važi i za Ombudsmena Bosne i Hercegovine kada je ovlašten za podnošenje tužbe, ako mu je upravni akt dostavljen") -/
  claimant : Claimant
  /-- upravni akt je dostavljen podnosiocu tužbe (čl. 17 st. 3: "Rok iz stava 2 ovog člana važi i za Ombudsmena Bosne i Hercegovine kada je ovlašten za podnošenje tužbe, ako mu je upravni akt dostavljen") -/
  delivered : Bool
  deriving DecidableEq, Repr

/-- claimant = party, delivered = false -/
def a0 : Features := ⟨.party, false⟩
/-- claimant = party, delivered = true -/
def a1 : Features := ⟨.party, true⟩
/-- claimant = ombudsman, delivered = false -/
def a2 : Features := ⟨.ombudsman, false⟩
/-- claimant = ombudsman, delivered = true -/
def a3 : Features := ⟨.ombudsman, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- the time limit for the claim. -/
inductive Outcome where
  /-- 30 dana -/
  | thirtyDays
  /-- 60 dana -/
  | sixtyDays
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 17 st. 2, its own conditions: "Tužba se podnosi u roku od 30 dana od dana dostavljanja upravnog akta stranci koja podnosi tužbu." -/
def c17_2 : FRule Features Outcome :=
  ⟨"čl. 17 st. 2", [⟨fun f => decide (f.claimant = .party) && decide (f.delivered = true), .always⟩], Outcome.thirtyDays⟩
def g17_2 : FRule Features Outcome := c17_2
/-- čl. 17 st. 3 clause 1, its own conditions: "Rok iz stava 2 ovog člana važi i za Ombudsmena Bosne i Hercegovine kada je ovlašten za podnošenje tužbe, ako mu je upravni akt dostavljen" -/
def c17_3_k1 : FRule Features Outcome :=
  ⟨"čl. 17 st. 3 clause 1", [⟨fun f => decide (f.claimant = .ombudsman) && decide (f.delivered = true), .always⟩], Outcome.thirtyDays⟩
def g17_3_k1 : FRule Features Outcome := c17_3_k1
/-- čl. 17 st. 3 clause 2, its own conditions: "ako mu akt nije dostavljen, tužbu može podnijeti u roku od 60 dana od dana dostave upravnog akta stranci kojoj je tim upravnim aktom povrijeđeno ljudsko dostojanstvo, prava i slobode zajamčene Ustavom BiH." -/
def c17_3_k2 : FRule Features Outcome :=
  ⟨"čl. 17 st. 3 clause 2", [⟨fun f => decide (f.claimant = .ombudsman) && decide (f.delivered = false), .always⟩], Outcome.sixtyDays⟩
def g17_3_k2 : FRule Features Outcome := c17_3_k2

def rules : List (FRule Features Outcome) :=
  [g17_2, g17_3_k1, g17_3_k2]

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

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c17_2 : Text.g17_2.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g17_2.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c17_3_k1 : Text.g17_3_k1.Holds a3 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g17_3_k1.cond a3) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c17_3_k2 : Text.g17_3_k2.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g17_3_k2.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.BrckoZus17
