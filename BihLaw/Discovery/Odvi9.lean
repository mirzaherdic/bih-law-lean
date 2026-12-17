import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.Odvi9

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/odvi-fbih-9.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Odluka o velikim izloženostima FBiH čl. 9 st. 1 and 3 (with čl. 14): the largest exposure of a bank to one person or group of connected persons as a share of its Tier 1 capital, the trading-book permission to exceed it and the exempt exposures.

* act: Odluka o velikim izloženostima, Službene novine Federacije BiH 98/25; jurisdiction `fbih`, rank `bylaw`;
  version: the text of 98/25 as published by the Banking Agency of the FBiH (no amendments in the corpus).
* situation: The exposure of a bank to one person or group of connected persons after credit risk mitigation (čl. 9 st. 1), whether an excess over the limit arises wholly from the trading book (čl. 9 st. 3 tač. a), whether the exposure is one čl. 14 exempts from čl. 9 st. 1, and the bank's Tier 1 capital (osnovni kapital) in fening. The conduct is the amount of the exposure, in fening.
* measures: osnovni kapital banke (fening; čl. 9 st. 1: "ne smije prelaziti 25% njenog osnovnog kapitala").
* feature `trading` (yes/no): prekoračenje u potpunosti proizlazi iz knjige trgovanja (čl. 9 st. 3 tač. a: "prekoračenje u odnosu na ograničenje iz stava (1) ovog člana proizlazi u potpunosti iz knjige trgovanja").
* feature `exempt` (yes/no): izloženost izuzeta od primjene člana 9. stava (1) (čl. 14: "Izloženosti koje su izuzete od primjene člana 9. stava (1) ove odluke su:").
* outcomes (MH-387): the amount of the bank's exposure to the person or group, in whole fening; each rule is a duty or a permission with an upper bound that is none, a constant or a share of a measure (`SBound`), and the clash is by stance (two duties: no amount within both bounds; a permission and a duty: an amount the permission allows above the duty's bound; two permissions: never). Each pair of rules is searched with one probe (`pairCond`): both conditions and the clash as a threshold condition (`clashSC`), whose derived thresholds join the grid, so `none` holds for every value. Rounding: 'ne smije prelaziti' (st. 1) is a ceiling, inclusive: the exposure may equal the share. An amount in whole fening is at most p/q of the capital exactly when it is at most that share rounded down to the fening (`Lim.share_exact`), so rounding down is exact and no rounding rule is read into the text.
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* no gap search: čl. 9 names no domain of values its rules must cover: they are a ceiling and a permission to exceed it, and an exposure of 0 is lawful under every rule, so no gap search is run.
* exception read: čl. 9 st. 1 does not apply where exempt = true (čl. 14: "Izloženosti koje su izuzete od primjene člana 9. stava (1) ove odluke su:"): čl. 14 names the exposures to which čl. 9 st. 1 does not apply (claims with a 0 % risk weight on governments, central banks and international organisations, exposures secured by cash deposits or deposit certificates with the lending bank, certain undrawn credit lines): an express exception to st. 1 written in another article, taken as one yes/no fact of the exposure (the feature 'exempt'); which exposures fall under tač. a–i is not decided by the grid.
* reading: One measure, the bank's Tier 1 capital ('osnovni kapital'), in whole fening; st. 1 names it 'njenog osnovnog kapitala'. St. 3 tač. c and d and st. 4 name 'osnovnog kapitala banke' for ceilings on other amounts (outside).
* reading: Stances from the words: st. 1 'ne smije prelaziti' is a prohibition, read as a duty on the amount (at most 25 %); st. 3 'mogu se prekoračiti' is a permission.
* reading: St. 3 is read as a permission on the exposure of st. 1 that names no amount ('Ograničenja iz stava (1) ovog člana mogu se prekoračiti'): its own ceilings (tač. c 500 % of the trading-book exposure, under a condition counting days; tač. d 600 % of the sum of all excesses lasting more than 10 days) bound other amounts and are in `outside`. So the permission is modelled broader than the text (with tač. a only); that can add a collision with st. 1, never hide one. This is the reading zbanke-fbih-90 gives the law's čl. 90 st. 3, which the decision restates.
* reading: Tač. a is taken as one yes/no fact of the case, the feature 'trading', as in zbanke-fbih-90.
* reading: Čl. 14 is an express exception to st. 1 ('izuzete od primjene člana 9. stava (1)'), the feature 'exempt' (`unless`); the noexc variant drops it. Whether the exemption agrees with the law's čl. 90 is the law-versus-bylaw question of BIH-0107 (certified), which a schedule of one act does not search.
* not modelled (unsupported): čl. 9 st. 2, "banka je dužna u svakom trenutku poštovati relevantno ograničenje iz stava (1) ovog člana": restates the duty of st. 1 ('u skladu sa članom 10.', at every moment): no other amount or outcome.
* not modelled (unsupported): čl. 9 st. 3 tač. b, "banka je dužna ispuniti dodatni kapitalni zahtjev": a duty to meet an additional capital requirement for the excess: another conduct than the amount held.
* not modelled (unsupported): čl. 9 st. 3 tač. c, "izloženost u knjizi trgovanja prema tom licu ili toj grupi povezanih lica ne smije prelaziti 500% osnovnog kapitala banke": a ceiling on another amount, the exposure in the trading book, under a condition counting days since the excess: not a share of the amount st. 1 bounds.
* not modelled (unsupported): čl. 9 st. 3 tač. d, "sva prekoračenja koja traju duže od 10 dana zajedno ne prelaze 600% osnovnog kapitala banke": a ceiling on the sum of all excesses lasting more than 10 days, over all persons and groups: another amount.
* not modelled (unsupported): čl. 9 st. 4, "Zbir izloženosti prema Vijeću ministara BiH, Vladi FBiH, Vladi RS-a i Vladi Brčko Distrikta ne smije prelaziti 300% osnovnog kapitala banke.": a ceiling on the sum of the exposures to four governments: another amount than the exposure to one person or group.
* not modelled (unsupported): čl. 9 st. 5, "banka bez odgađanja obavještava Agenciju o iznosu prekoračenja": a duty to notify the Agency: another conduct.
* not modelled (unsupported): čl. 9 st. 6, "garancije izdate od strane matičnog društva banke ili bilo kojeg povezanog lica matičnog društva banke ne priznaje se kao nematerijalna kreditna zaštita": how the exposure is calculated (which credit protection counts): no condition or outcome of the rules.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.Odvi9

open BihLaw.Threshold BihLaw.Discovery
open BihLaw.Search (Stance)

/-- The source of a provision of the Odluka o velikim izloženostima (Službene novine Federacije BiH 98/25). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Odluka o velikim izloženostima",
    gazette := "Službene novine Federacije BiH 98/25", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- prekoračenje u potpunosti proizlazi iz knjige trgovanja (čl. 9 st. 3 tač. a: "prekoračenje u odnosu na ograničenje iz stava (1) ovog člana proizlazi u potpunosti iz knjige trgovanja") -/
  trading : Bool
  /-- izloženost izuzeta od primjene člana 9. stava (1) (čl. 14: "Izloženosti koje su izuzete od primjene člana 9. stava (1) ove odluke su:") -/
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

def measures : List Measure := [{ name := "osnovni kapital banke", unit := "fening" }]

/-- čl. 9 st. 1, its own conditions: "Izloženost banke prema jednom licu ili grupi povezanih lica nakon primjene tehnika smanjenja kreditnog rizika u skladu sa čl. od 13. do 16. ove odluke ne smije prelaziti 25% njenog osnovnog kapitala." A duty ("ne smije prelaziti"): at most 25% of osnovni kapital banke (⌊x·1/4⌋ fening) ("ne smije prelaziti 25% njenog osnovnog kapitala"). -/
def c9_1 : FRule Features (Stance × SBound) :=
  ⟨"čl. 9 st. 1", [⟨fun _ => true, .always⟩], (.duty, ⟨0, some (.share 0 1 4)⟩)⟩
/-- čl. 9 st. 1 as the grid takes it, minus its exceptions (čl. 14: "Izloženosti koje su izuzete od primjene člana 9. stava (1) ove odluke su:"). -/
def g9_1 : FRule Features (Stance × SBound) := c9_1.minus [(fun f => decide (f.exempt = true))]
/-- čl. 9 st. 3, its own conditions: "Ograničenja iz stava (1) ovog člana mogu se prekoračiti samo u izuzetnim slučajevima za izloženosti u knjizi trgovanja banke, ako su ispunjeni svi sljedeći uslovi: a) prekoračenje u odnosu na ograničenje iz stava (1) ovog člana proizlazi u potpunosti iz knjige trgovanja;" A permission ("mogu se prekoračiti"): any amount (no upper end) ("Ograničenja iz stava (1) ovog člana mogu se prekoračiti"). -/
def c9_3 : FRule Features (Stance × SBound) :=
  ⟨"čl. 9 st. 3", [⟨fun f => decide (f.trading = true), .always⟩], (.permission, ⟨0, none⟩)⟩
def g9_3 : FRule Features (Stance × SBound) := c9_3

def rules : List (FRule Features (Stance × SBound)) :=
  [g9_1, g9_3]

end Text

namespace Noexc

/-! Reading: the provisions as written without the exceptions read from other provisions (`unless`): what each exception reading removes. -/

def measures : List Measure := [{ name := "osnovni kapital banke", unit := "fening" }]

/-- čl. 9 st. 1, its own conditions: "Izloženost banke prema jednom licu ili grupi povezanih lica nakon primjene tehnika smanjenja kreditnog rizika u skladu sa čl. od 13. do 16. ove odluke ne smije prelaziti 25% njenog osnovnog kapitala." A duty ("ne smije prelaziti"): at most 25% of osnovni kapital banke (⌊x·1/4⌋ fening) ("ne smije prelaziti 25% njenog osnovnog kapitala"). -/
def c9_1 : FRule Features (Stance × SBound) :=
  ⟨"čl. 9 st. 1", [⟨fun _ => true, .always⟩], (.duty, ⟨0, some (.share 0 1 4)⟩)⟩
def g9_1 : FRule Features (Stance × SBound) := c9_1
/-- čl. 9 st. 3, its own conditions: "Ograničenja iz stava (1) ovog člana mogu se prekoračiti samo u izuzetnim slučajevima za izloženosti u knjizi trgovanja banke, ako su ispunjeni svi sljedeći uslovi: a) prekoračenje u odnosu na ograničenje iz stava (1) ovog člana proizlazi u potpunosti iz knjige trgovanja;" A permission ("mogu se prekoračiti"): any amount (no upper end) ("Ograničenja iz stava (1) ovog člana mogu se prekoračiti"). -/
def c9_3 : FRule Features (Stance × SBound) :=
  ⟨"čl. 9 st. 3", [⟨fun f => decide (f.trading = true), .always⟩], (.permission, ⟨0, none⟩)⟩
def g9_3 : FRule Features (Stance × SBound) := c9_3

def rules : List (FRule Features (Stance × SBound)) :=
  [g9_1, g9_3]

end Noexc

/-! ## Answers -/

/-- Text, a0: čl. 9 st. 1 and čl. 9 st. 3 never clash where both apply, for any value. -/
theorem text_pair_c9_1_c9_3_0 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g9_1 Text.g9_3 a0) = .none := by decide

/-- Text, a1: čl. 9 st. 1 and čl. 9 st. 3 never clash where both apply, for any value. -/
theorem text_pair_c9_1_c9_3_1 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g9_1 Text.g9_3 a1) = .none := by decide

/-- Text, a2: čl. 9 st. 1 and čl. 9 st. 3 both apply and clash at these grid points. -/
theorem text_pair_c9_1_c9_3_2 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g9_1 Text.g9_3 a2) =
    .found [[0]] := by decide

/-- Text, a3: čl. 9 st. 1 and čl. 9 st. 3 never clash where both apply, for any value. -/
theorem text_pair_c9_1_c9_3_3 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g9_1 Text.g9_3 a3) = .none := by decide

theorem text_reach_c9_1 : Text.g9_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g9_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c9_3 : Text.g9_3.Holds a2 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g9_3.cond a2) = .found [[0]] by decide)
    (List.Mem.head _)

/-- Noexc, a0: čl. 9 st. 1 and čl. 9 st. 3 never clash where both apply, for any value. -/
theorem noexc_pair_c9_1_c9_3_0 : checkGaps (probe Noexc.measures []) (pairCond Noexc.measures Noexc.g9_1 Noexc.g9_3 a0) = .none := by decide

/-- Noexc, a1: čl. 9 st. 1 and čl. 9 st. 3 never clash where both apply, for any value. -/
theorem noexc_pair_c9_1_c9_3_1 : checkGaps (probe Noexc.measures []) (pairCond Noexc.measures Noexc.g9_1 Noexc.g9_3 a1) = .none := by decide

/-- Noexc, a2: čl. 9 st. 1 and čl. 9 st. 3 both apply and clash at these grid points. -/
theorem noexc_pair_c9_1_c9_3_2 : checkGaps (probe Noexc.measures []) (pairCond Noexc.measures Noexc.g9_1 Noexc.g9_3 a2) =
    .found [[0]] := by decide

/-- Noexc, a3: čl. 9 st. 1 and čl. 9 st. 3 both apply and clash at these grid points. -/
theorem noexc_pair_c9_1_c9_3_3 : checkGaps (probe Noexc.measures []) (pairCond Noexc.measures Noexc.g9_1 Noexc.g9_3 a3) =
    .found [[0]] := by decide

theorem noexc_reach_c9_1 : Noexc.g9_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g9_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c9_3 : Noexc.g9_3.Holds a2 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g9_3.cond a2) = .found [[0]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- The exposure of a bank to one person or group of connected persons after credit risk mitigation (čl. 9 st. 1), whether an excess over the limit arises wholly from the trading book (čl. 9 st. 3 tač. a), whether the exposure is one čl. 14 exempts from čl. 9 st. 1, and the bank's Tier 1 capital (osnovni kapital) in fening. The conduct is the amount of the exposure, in fening. -/
structure Exposure where
  /-- prekoračenje u potpunosti proizlazi iz knjige trgovanja -/
  trading : Bool
  /-- izloženost izuzeta od primjene člana 9. stava (1) -/
  exempt : Bool
  /-- osnovni kapital banke, in fening -/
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

/-- čl. 9 st. 1, a duty with its exceptions čl. 14. -/
abbrev n_c9_1 : Norm Exposure Nat :=
  fsnorm reading feat (src "čl. 9 st. 1") Text.c9_1 [(src "čl. 14", fun f => decide (f.exempt = true))]

/-- čl. 9 st. 3, a permission with no exception written elsewhere. -/
abbrev n_c9_3 : Norm Exposure Nat :=
  fsnorm reading feat (src "čl. 9 st. 3") Text.c9_3 []

theorem collide_c9_1_c9_3 : Collide n_c9_1 n_c9_3 ⟨true, false, 0⟩ :=
  (fscollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 9 st. 3 is strictly narrower than čl. 9 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c9_1_c9_3 : Settled n_c9_3 n_c9_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fsmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c9_1_c9_3 : ¬ GenuineConflict n_c9_1 n_c9_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c9_1_c9_3)

end BihLaw.Discovery.Odvi9
