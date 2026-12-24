import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.RsOvi6

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/rs-ovi-6.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

RS Odluka o velikim izloženostima čl. 6 st. 1 and 3 (with čl. 11): the largest exposure to one person or group of connected persons as a share of core capital, the trading-book permission to exceed it and the exempt exposures.

* act: Одлука о великим изложеностима, Službeni glasnik Republike Srpske 106/25, 103/26; jurisdiction `rs`, rank `bylaw`;
  version: 106/25 with 103/26 applied in corpus/.
* situation: The exposure of a bank to one person or group of connected persons after credit risk mitigation, whether an excess arises wholly from the trading book (čl. 6 st. 3 tač. 1), whether čl. 11 exempts the exposure, and the bank's core capital in fening. The conduct is the amount of the exposure, in fening.
* measures: основни капитал банке (fening; čl. 6 st. 1: "не смије прелазити 25% њеног основног капитала").
* feature `trading` (yes/no): прекорачење произилази у потпуности из књиге трговања (čl. 6 st. 3 tač. 1: "произилази у потпуности из књиге трговања").
* feature `exempt` (yes/no): изложеност изузета од примјене члана 6. став 1 (čl. 11: "Сљедеће изложености изузете су од примјене члана 6. став 1. ове oдлуке:").
* outcomes (MH-387): the amount of the bank's exposure to the person or group, in whole fening; each rule is a duty or a permission with an upper bound that is none, a constant or a share of a measure (`SBound`), and the clash is by stance (two duties: no amount within both bounds; a permission and a duty: an amount the permission allows above the duty's bound; two permissions: never). Each pair of rules is searched with one probe (`pairCond`): both conditions and the clash as a threshold condition (`clashSC`), whose derived thresholds join the grid, so `none` holds for every value. Rounding: 'не смије прелазити' is a ceiling, inclusive. An amount in whole fening is at most p/q of the capital exactly when it is at most that share rounded down to the fening (`Lim.share_exact`).
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* no gap search: a ceiling and a permission to exceed it: an exposure of 0 is lawful under both, so there is no gap to search.
* exception read: čl. 6 st. 1 does not apply where exempt = true (čl. 11: "Сљедеће изложености изузете су од примјене члана 6. став 1. ове oдлуке:"): čl. 11 names the exposures to which čl. 6 st. 1 does not apply: an express exception written in another article, taken as one yes/no fact
* reading: The readings of odvi-fbih-9 (the FBiH decision with the same structure) apply, each checked against the RS text.
* reading: St. 3 is read as a permission that names no amount; its own ceilings (tač. 3 and 4) bound other amounts and are outside. So it is modelled broader than the text, which can add a collision and never hide one.
* reading: Čl. 11 is an express exception to st. 1; whether it agrees with the law is BIH-0114.
* not modelled (unsupported): čl. 6 st. 2, "банкa je дужнa у сваком тренутку поштовати релевантно ограничење из става 1. овог члана": restates the duty of st. 1.
* not modelled (unsupported): čl. 6 st. 3 tač. 3, "изложеност у књизи трговања према том лицу или тој групи повезаних лица не смије прелазити 500% основног капитала банке": a ceiling on another amount, the trading-book exposure, in the first ten days.
* not modelled (unsupported): čl. 6 st. 3 tač. 4, "сва прекорачења која трају дуже од 10 дана заједно не прелазе 600% основног капитала банке": a ceiling on the sum of all longer excesses: another amount.
* not modelled (unsupported): čl. 6 st. 4, "не смије прелазити 350% основног капитала банке": a ceiling on the sum of the exposures to four governments: another amount.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.RsOvi6

open BihLaw.Threshold BihLaw.Discovery
open BihLaw.Search (Stance)

/-- The source of a provision of the Одлука о великим изложеностима (Službeni glasnik Republike Srpske 106/25, 103/26). -/
def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw, act := "Одлука о великим изложеностима",
    gazette := "Službeni glasnik Republike Srpske 106/25, 103/26", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- прекорачење произилази у потпуности из књиге трговања (čl. 6 st. 3 tač. 1: "произилази у потпуности из књиге трговања") -/
  trading : Bool
  /-- изложеност изузета од примјене члана 6. став 1 (čl. 11: "Сљедеће изложености изузете су од примјене члана 6. став 1. ове oдлуке:") -/
  exempt : Bool
  deriving DecidableEq, Repr

/-- trading = false, exempt = false -/
def a0 : Features := ⟨false, false⟩
/-- trading = false, exempt = true -/
def a1 : Features := ⟨false, true⟩
/-- trading = true, exempt = false -/
def a2 : Features := ⟨true, false⟩
/-- trading = true, exempt = true -/
def a3 : Features := ⟨true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "основни капитал банке", unit := "fening" }]

/-- čl. 6 st. 1, its own conditions: "Изложеност банке према једном лицу или групи повезаних лица након примјене техника смањења кредитног ризика у складу са чл. 10–13. ове oдлуке не смије прелазити 25% њеног основног капитала." A duty ("не смије прелазити"): at most 25% of основни капитал банке (⌊x·1/4⌋ fening) ("не смије прелазити 25% њеног основног капитала"). -/
def c6_1 : FRule Features (Stance × SBound) :=
  ⟨"čl. 6 st. 1", [⟨fun _ => true, .always⟩], (.duty, ⟨0, some (.share 0 1 4)⟩)⟩
/-- čl. 6 st. 1 as the grid takes it, minus its exceptions (čl. 11: "Сљедеће изложености изузете су од примјене члана 6. став 1. ове oдлуке:"). -/
def g6_1 : FRule Features (Stance × SBound) := c6_1.minus [(fun f => decide (f.exempt = true))]
/-- čl. 6 st. 3, its own conditions: "Ограничења из става 1. овог члана могу се прекорачити само у изузетним случајевима за изложености у књизи трговања банке, ако су испуњени сви сљедећи услови: 1) прекорачење у односу на ограничење из става 1. овог члана произилази у потпуности из књиге трговања," A permission ("могу се прекорачити"): any amount (no upper end) ("Ограничења из става 1. овог члана могу се прекорачити"). -/
def c6_3 : FRule Features (Stance × SBound) :=
  ⟨"čl. 6 st. 3", [⟨fun f => decide (f.trading = true), .always⟩], (.permission, ⟨0, none⟩)⟩
def g6_3 : FRule Features (Stance × SBound) := c6_3

def rules : List (FRule Features (Stance × SBound)) :=
  [g6_1, g6_3]

end Text

namespace Noexc

/-! Reading: the provisions as written without the exceptions read from other provisions (`unless`): what each exception reading removes. -/

def measures : List Measure := [{ name := "основни капитал банке", unit := "fening" }]

/-- čl. 6 st. 1, its own conditions: "Изложеност банке према једном лицу или групи повезаних лица након примјене техника смањења кредитног ризика у складу са чл. 10–13. ове oдлуке не смије прелазити 25% њеног основног капитала." A duty ("не смије прелазити"): at most 25% of основни капитал банке (⌊x·1/4⌋ fening) ("не смије прелазити 25% њеног основног капитала"). -/
def c6_1 : FRule Features (Stance × SBound) :=
  ⟨"čl. 6 st. 1", [⟨fun _ => true, .always⟩], (.duty, ⟨0, some (.share 0 1 4)⟩)⟩
def g6_1 : FRule Features (Stance × SBound) := c6_1
/-- čl. 6 st. 3, its own conditions: "Ограничења из става 1. овог члана могу се прекорачити само у изузетним случајевима за изложености у књизи трговања банке, ако су испуњени сви сљедећи услови: 1) прекорачење у односу на ограничење из става 1. овог члана произилази у потпуности из књиге трговања," A permission ("могу се прекорачити"): any amount (no upper end) ("Ограничења из става 1. овог члана могу се прекорачити"). -/
def c6_3 : FRule Features (Stance × SBound) :=
  ⟨"čl. 6 st. 3", [⟨fun f => decide (f.trading = true), .always⟩], (.permission, ⟨0, none⟩)⟩
def g6_3 : FRule Features (Stance × SBound) := c6_3

def rules : List (FRule Features (Stance × SBound)) :=
  [g6_1, g6_3]

end Noexc

/-! ## Answers -/

/-- Text, a0: čl. 6 st. 1 and čl. 6 st. 3 never clash where both apply, for any value. -/
theorem text_pair_c6_1_c6_3_0 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g6_1 Text.g6_3 a0) = .none := by decide

/-- Text, a1: čl. 6 st. 1 and čl. 6 st. 3 never clash where both apply, for any value. -/
theorem text_pair_c6_1_c6_3_1 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g6_1 Text.g6_3 a1) = .none := by decide

/-- Text, a2: čl. 6 st. 1 and čl. 6 st. 3 both apply and clash at these grid points. -/
theorem text_pair_c6_1_c6_3_2 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g6_1 Text.g6_3 a2) =
    .found [[0]] := by decide

/-- Text, a3: čl. 6 st. 1 and čl. 6 st. 3 never clash where both apply, for any value. -/
theorem text_pair_c6_1_c6_3_3 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g6_1 Text.g6_3 a3) = .none := by decide

theorem text_reach_c6_1 : Text.g6_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g6_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c6_3 : Text.g6_3.Holds a2 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g6_3.cond a2) = .found [[0]] by decide)
    (List.Mem.head _)

/-- Noexc, a0: čl. 6 st. 1 and čl. 6 st. 3 never clash where both apply, for any value. -/
theorem noexc_pair_c6_1_c6_3_0 : checkGaps (probe Noexc.measures []) (pairCond Noexc.measures Noexc.g6_1 Noexc.g6_3 a0) = .none := by decide

/-- Noexc, a1: čl. 6 st. 1 and čl. 6 st. 3 never clash where both apply, for any value. -/
theorem noexc_pair_c6_1_c6_3_1 : checkGaps (probe Noexc.measures []) (pairCond Noexc.measures Noexc.g6_1 Noexc.g6_3 a1) = .none := by decide

/-- Noexc, a2: čl. 6 st. 1 and čl. 6 st. 3 both apply and clash at these grid points. -/
theorem noexc_pair_c6_1_c6_3_2 : checkGaps (probe Noexc.measures []) (pairCond Noexc.measures Noexc.g6_1 Noexc.g6_3 a2) =
    .found [[0]] := by decide

/-- Noexc, a3: čl. 6 st. 1 and čl. 6 st. 3 both apply and clash at these grid points. -/
theorem noexc_pair_c6_1_c6_3_3 : checkGaps (probe Noexc.measures []) (pairCond Noexc.measures Noexc.g6_1 Noexc.g6_3 a3) =
    .found [[0]] := by decide

theorem noexc_reach_c6_1 : Noexc.g6_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g6_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c6_3 : Noexc.g6_3.Holds a2 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g6_3.cond a2) = .found [[0]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- The exposure of a bank to one person or group of connected persons after credit risk mitigation, whether an excess arises wholly from the trading book (čl. 6 st. 3 tač. 1), whether čl. 11 exempts the exposure, and the bank's core capital in fening. The conduct is the amount of the exposure, in fening. -/
structure Exposure where
  /-- прекорачење произилази у потпуности из књиге трговања -/
  trading : Bool
  /-- изложеност изузета од примјене члана 6. став 1 -/
  exempt : Bool
  /-- основни капитал банке, in fening -/
  tier1 : Nat
  deriving DecidableEq, Repr

/-- The measures of a `Exposure`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Exposure where
  measures := Text.measures
  read s _ := s.tier1
  build x := ⟨false, false, x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `Exposure`. -/
def feat (s : Exposure) : Features := ⟨s.trading, s.exempt⟩

/-- čl. 6 st. 1, a duty with its exceptions čl. 11. -/
abbrev n_c6_1 : Norm Exposure Nat :=
  fsnorm reading feat (src "čl. 6 st. 1") Text.c6_1 [(src "čl. 11", fun f => decide (f.exempt = true))]

/-- čl. 6 st. 3, a permission with no exception written elsewhere. -/
abbrev n_c6_3 : Norm Exposure Nat :=
  fsnorm reading feat (src "čl. 6 st. 3") Text.c6_3 []

theorem collide_c6_1_c6_3 : Collide n_c6_1 n_c6_3 ⟨true, false, 0⟩ :=
  (fscollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 6 st. 3 is strictly narrower than čl. 6 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c6_1_c6_3 : Settled n_c6_3 n_c6_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fsmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c6_1_c6_3 : ¬ GenuineConflict n_c6_1 n_c6_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c6_1_c6_3)

end BihLaw.Discovery.RsOvi6
