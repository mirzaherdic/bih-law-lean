import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.RsOdb32

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/rs-odb-32.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

RS Odluka o izdavanju dozvola, odobrenja i saglasnosti bankama čl. 32 st. 3–4: the largest participation of a bank in one legal person, as shares of its recognised capital.

* act: Одлука о условима и поступку издавања дозвола, одобрења и сагласности банкама које обављају дјелатност у Републици Српској, Službeni glasnik Republike Srpske 96/25, 18/26; jurisdiction `rs`, rank `bylaw`;
  version: 96/25 with 18/26 applied in corpus/.
* situation: A bank's participation in one legal person, whether that person is in the financial sector, and the bank's recognised capital (признати капитал) in fening. The conduct is the amount of the participation, in fening.
* measures: признати капитал банке (fening; čl. 32 st. 3: "може бити највише до 15% њеног признатог капитала").
* feature `financial` (yes/no): лице у финансијском сектору (čl. 32 st. 4: "лицу које није лице у финансијском сектору").
* outcomes (MH-387): the amount of the bank's participation in the one legal person, in whole fening; each rule is a duty or a permission with an upper bound that is none, a constant or a share of a measure (`SBound`), and the clash is by stance (two duties: no amount within both bounds; a permission and a duty: an amount the permission allows above the duty's bound; two permissions: never). Each pair of rules is searched with one probe (`pairCond`): both conditions and the clash as a threshold condition (`clashSC`), whose derived thresholds join the grid, so `none` holds for every value. Rounding: Both are ceilings, inclusive; rounding down to the fening is exact (`Lim.share_exact`).
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* no gap search: ceilings only: a participation of 0 is lawful under both.
* reading: The rules repeat Zakon o bankama Republike Srpske čl. 111 st. 2–3 (schedule zbanke-rs-111), whose readings apply.
* reading: Two ceilings on one amount never clash, and the two rules take opposite values of the feature; the search can only confirm that.
* not modelled (unsupported): čl. 32 st. 2, "изнад 20% признатог капитала банке": consent for the total of all participations: another amount.
* not modelled (unsupported): čl. 32 st. 4, "нити 49% капитала тог лица": a share of another measure, the capital of the person invested in.
* not modelled (unsupported): čl. 32 st. 5, "може бити највише до 25% признатог капитала банке": totals over all persons outside and in the financial sector (25 % and 50 %): other amounts.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.RsOdb32

open BihLaw.Threshold BihLaw.Discovery
open BihLaw.Search (Stance)

/-- The source of a provision of the Одлука о условима и поступку издавања дозвола, одобрења и сагласности банкама које обављају дјелатност у Републици Српској (Službeni glasnik Republike Srpske 96/25, 18/26). -/
def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw, act := "Одлука о условима и поступку издавања дозвола, одобрења и сагласности банкама које обављају дјелатност у Републици Српској",
    gazette := "Službeni glasnik Republike Srpske 96/25, 18/26", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- лице у финансијском сектору (čl. 32 st. 4: "лицу које није лице у финансијском сектору") -/
  financial : Bool
  deriving DecidableEq, Repr

/-- financial = false -/
def a0 : Features := ⟨false⟩
/-- financial = true -/
def a1 : Features := ⟨true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "признати капитал банке", unit := "fening" }]

/-- čl. 32 st. 3, its own conditions: "Учешће банке у једном правном лицу из финансијског сектора, директно или индиректно, може бити највише до 15% њеног признатог капитала." A duty ("може бити највише до"): at most 15% of признати капитал банке (⌊x·3/20⌋ fening) ("може бити највише до 15% њеног признатог капитала"). -/
def c32_3 : FRule Features (Stance × SBound) :=
  ⟨"čl. 32 st. 3", [⟨fun f => decide (f.financial = true), .always⟩], (.duty, ⟨0, some (.share 0 3 20)⟩)⟩
def g32_3 : FRule Features (Stance × SBound) := c32_3
/-- čl. 32 st. 4, its own conditions: "Учешће банке у лицу које није лице у финансијском сектору не смије прећи 10% њеног признатог капитала" A duty ("не смије прећи"): at most 10% of признати капитал банке (⌊x·1/10⌋ fening) ("не смије прећи 10% њеног признатог капитала"). -/
def c32_4 : FRule Features (Stance × SBound) :=
  ⟨"čl. 32 st. 4", [⟨fun f => decide (f.financial = false), .always⟩], (.duty, ⟨0, some (.share 0 1 10)⟩)⟩
def g32_4 : FRule Features (Stance × SBound) := c32_4

def rules : List (FRule Features (Stance × SBound)) :=
  [g32_3, g32_4]

end Text

/-! ## Answers -/

/-- Text, a0: čl. 32 st. 3 and čl. 32 st. 4 never clash where both apply, for any value. -/
theorem text_pair_c32_3_c32_4_0 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g32_3 Text.g32_4 a0) = .none := by decide

/-- Text, a1: čl. 32 st. 3 and čl. 32 st. 4 never clash where both apply, for any value. -/
theorem text_pair_c32_3_c32_4_1 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g32_3 Text.g32_4 a1) = .none := by decide

/-- Text: no two rules clash for any feature assignment and any value. -/
theorem text_consistent : SConsistent Text.rules :=
  sconsistent_of_none (ms := Text.measures) (limit := defaultLimit) assignments (by decide)

theorem text_reach_c32_3 : Text.g32_3.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g32_3.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c32_4 : Text.g32_4.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g32_4.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.RsOdb32
