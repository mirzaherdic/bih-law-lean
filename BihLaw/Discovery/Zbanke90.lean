import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.Zbanke90

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/zbanke-fbih-90.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Zakon o bankama FBiH čl. 90 st. 1–3: the largest exposure of a bank to one person or group of connected persons, and the largest unsecured loan, as shares of the bank's Tier 1 capital.

* act: Zakon o bankama, Službene novine Federacije BiH 27/17, 22/25, 59/26; jurisdiction `fbih`, rank `law`;
  version: the corpus text of 27/17 with 22/25 and 59/26 applied by scripts/corpus/banking.py (not an official consolidated text; čl. 90 as replaced by 22/25 čl. 12).
* situation: An amount a bank holds towards one person or group of connected persons: either its exposure after credit risk mitigation (čl. 90 st. 1) or a loan not secured by collateral (čl. 90 st. 2); whether an excess over the limit of st. 1 arises wholly from the trading book (čl. 90 st. 3 tač. a); and the bank's Tier 1 capital (osnovni kapital) in fening. The conduct is the amount, in fening.
* measures: osnovni kapital banke (fening; čl. 90 st. 1: "ne smije prelaziti 25% osnovnog kapitala banke").
* feature `kind` (`izlozenost` (Izloženost banke prema jednom licu ili grupi povezanih lica nakon primjene tehnika smanjenja kreditnog rizika), `kredit` (iznos kredita koji nije osiguran kolateralom)): iznos koji članak ograničava (čl. 90 st. 1: "Izloženost banke prema jednom licu ili grupi povezanih lica").
* feature `trading` (yes/no): prekoračenje u potpunosti proizlazi iz knjige trgovanja (čl. 90 st. 3 tač. a: "izloženost prema jednom licu ili grupi povezanih lica za izloženosti iz bankarske knjige ne prelazi ograničenje iz stava (1) ovog člana, tako da prekoračenje u potpunosti proizlazi iz knjige trgovanja").
* outcomes (MH-387): the amount the bank holds towards the person or group (the exposure, or the unsecured loan), in whole fening; each rule is a duty or a permission with an upper bound that is none, a constant or a share of a measure (`SBound`), and the clash is by stance (two duties: no amount within both bounds; a permission and a duty: an amount the permission allows above the duty's bound; two permissions: never). Each pair of rules is searched with one probe (`pairCond`): both conditions and the clash as a threshold condition (`clashSC`), whose derived thresholds join the grid, so `none` holds for every value. Rounding: 'ne smije prelaziti' (st. 1) and 'ne smije biti veći od' (st. 2) are ceilings, inclusive: the amount may equal the share. An amount in whole fening is at most p/q of the capital exactly when it is at most that share rounded down to the fening (`Lim.share_exact`), so rounding down is exact and no rounding rule is read into the text.
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* no gap search: čl. 90 names no domain of values its rules must cover: they are ceilings, and an amount of 0 is lawful under every rule, so no gap search is run.
* reading: One measure, the bank's Tier 1 capital ('osnovni kapital', čl. 2 tač. gg), in whole fening; st. 1, st. 2 and st. 3 all name it ('osnovnog kapitala banke'). Regulatory capital (čl. 2 tač. kk: 'osnovni i dopunski kapital') is another measure and does not occur in čl. 90. 'Izloženost banke' is the sum of all on- and off-balance exposures to one person or group (čl. 2 tač. nn); 'knjiga trgovanja' is defined in čl. 2 tač. oo and the banking book in tač. pp.
* reading: The kind of amount is a feature: the exposure after credit risk mitigation (st. 1) and a loan not secured by collateral (st. 2) are different amounts, so a situation is one of them, and a rule on one never meets a rule on the other. (A loan is also part of the exposure; the two ceilings then bind two different amounts of one bank, and both can be met by staying under the lower.)
* reading: Stances from the words: st. 1 'ne smije prelaziti' and st. 2 'ne smije biti veći od' are prohibitions, read as duties on the amount (at most the share); st. 3 'može … prekoračiti' is a permission.
* reading: St. 3 is read as a permission on the exposure of st. 1 that names no amount ('prekoračiti ograničenja iz stava (1)'): its own ceilings bound other amounts. Tač. c bounds the exposure 'u knjizi trgovanja' (the trading-book part, not the whole exposure of st. 1) and tač. d the sum of all excesses lasting more than 10 days; tač. c's condition counts days since the excess, which the grid does not take. They are in `outside`. So the 500 % and 600 % ceilings are not shares of the amount st. 1 bounds, and the permission is modelled broader than the text (with tač. a only); that can add a collision with st. 1, never hide one.
* reading: Tač. a ('izloženost … iz bankarske knjige ne prelazi ograničenje iz stava (1) ovog člana, tako da prekoračenje u potpunosti proizlazi iz knjige trgovanja') is taken as one yes/no fact of the case, the feature 'trading'. As a comparison it would set the banking-book exposure against 25 % of Tier 1 capital, a second amount; the feature does not decide it, it only names the case where it holds.
* not modelled (unsupported): čl. 90 st. 3 tač. b, "banka je dužna ispuniti dodatni kapitalni zahtjev": a duty to meet an additional capital requirement for the excess: another conduct than the amount held.
* not modelled (unsupported): čl. 90 st. 3 tač. c, "ako je od prekoračenja iz knjige trgovanja prošlo 10 ili manje dana, izloženost u knjizi trgovanja prema tom licu ili toj grupi povezanih lica ne smije prelaziti 500% osnovnog kapitala banke": a ceiling on another amount, the exposure in the trading book (st. 1 bounds the whole exposure), under a condition that counts days since the excess (a count of days is not a measure run.py takes): not a share of the amount st. 1 bounds.
* not modelled (unsupported): čl. 90 st. 3 tač. d, "sva prekoračenja ograničenja od 25% osnovnog kapitala iz knjige trgovanja koja traju duže od 10 dana zajedno ne prelaze 600% osnovnog kapitala banke": a ceiling on the sum of all excesses lasting more than 10 days, over all persons and groups: another amount than the exposure to one person or group.
* not modelled (unsupported): čl. 90 st. 4, "banka bez odgađanja obavještava Agenciju o iznosu prekoračenja": a duty to notify the Agency: another conduct.
* not modelled (unsupported): čl. 90 st. 5, "Banka je dužna uz obavijest priložiti opis mjera": a duty to describe the measures it will take: another conduct.
* not modelled (unsupported): čl. 90 st. 6, "Agencija daje rješenje banci za usklađivanje sa ograničenjem": a competence of the Agency.
* not modelled (unsupported): čl. 90 st. 7, "Agencija propisuje bliže uslove i način izračuna velike izloženosti": a competence of the Agency to prescribe the calculation by a bylaw (another act).

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.Zbanke90

open BihLaw.Threshold BihLaw.Discovery
open BihLaw.Search (Stance)

/-- The source of a provision of the Zakon o bankama (Službene novine Federacije BiH 27/17, 22/25, 59/26). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o bankama",
    gazette := "Službene novine Federacije BiH 27/17, 22/25, 59/26", article }

/-- iznos koji članak ograničava (čl. 90 st. 1: "Izloženost banke prema jednom licu ili grupi povezanih lica"). -/
inductive AmountKind where
  /-- Izloženost banke prema jednom licu ili grupi povezanih lica nakon primjene tehnika smanjenja kreditnog rizika (čl. 90 st. 1) -/
  | izlozenost
  /-- iznos kredita koji nije osiguran kolateralom (čl. 90 st. 2) -/
  | kredit
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- iznos koji članak ograničava (čl. 90 st. 1: "Izloženost banke prema jednom licu ili grupi povezanih lica") -/
  kind : AmountKind
  /-- prekoračenje u potpunosti proizlazi iz knjige trgovanja (čl. 90 st. 3 tač. a: "izloženost prema jednom licu ili grupi povezanih lica za izloženosti iz bankarske knjige ne prelazi ograničenje iz stava (1) ovog člana, tako da prekoračenje u potpunosti proizlazi iz knjige trgovanja") -/
  trading : Bool
  deriving DecidableEq, Repr

/-- kind = izlozenost, trading = false -/
def a0 : Features := ⟨.izlozenost, false⟩
/-- kind = izlozenost, trading = true -/
def a1 : Features := ⟨.izlozenost, true⟩
/-- kind = kredit, trading = false -/
def a2 : Features := ⟨.kredit, false⟩
/-- kind = kredit, trading = true -/
def a3 : Features := ⟨.kredit, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "osnovni kapital banke", unit := "fening" }]

/-- čl. 90 st. 1, its own conditions: "Izloženost banke prema jednom licu ili grupi povezanih lica nakon primjene tehnika smanjenja kreditnog rizika ne smije prelaziti 25% osnovnog kapitala banke." A duty ("ne smije prelaziti"): at most 25% of osnovni kapital banke (⌊x·1/4⌋ fening) ("ne smije prelaziti 25% osnovnog kapitala banke"). -/
def c90_1 : FRule Features (Stance × SBound) :=
  ⟨"čl. 90 st. 1", [⟨fun f => decide (f.kind = .izlozenost), .always⟩], (.duty, ⟨0, some (.share 0 1 4)⟩)⟩
def g90_1 : FRule Features (Stance × SBound) := c90_1
/-- čl. 90 st. 2, its own conditions: "Najveći dopušteni iznos kredita koji nije osiguran kolateralom u skladu sa propisima Agencije prema jednom licu ili grupi povezanih lica ne smije biti veći od 10% osnovnog kapitala banke." A duty ("ne smije biti veći od"): at most 10% of osnovni kapital banke (⌊x·1/10⌋ fening) ("ne smije biti veći od 10% osnovnog kapitala banke"). -/
def c90_2 : FRule Features (Stance × SBound) :=
  ⟨"čl. 90 st. 2", [⟨fun f => decide (f.kind = .kredit), .always⟩], (.duty, ⟨0, some (.share 0 1 10)⟩)⟩
def g90_2 : FRule Features (Stance × SBound) := c90_2
/-- čl. 90 st. 3, its own conditions: "Banka može u izuzetnom slučaju prekoračiti ograničenja iz stava (1) ovog člana za izloženosti u knjizi trgovanja ako su ispunjeni sljedeći uslovi: a) izloženost prema jednom licu ili grupi povezanih lica za izloženosti iz bankarske knjige ne prelazi ograničenje iz stava (1) ovog člana, tako da prekoračenje u potpunosti proizlazi iz knjige trgovanja," A permission ("može u izuzetnom slučaju prekoračiti"): any amount (no upper end) ("prekoračiti ograničenja iz stava (1) ovog člana za izloženosti u knjizi trgovanja"). -/
def c90_3 : FRule Features (Stance × SBound) :=
  ⟨"čl. 90 st. 3", [⟨fun f => decide (f.kind = .izlozenost) && decide (f.trading = true), .always⟩], (.permission, ⟨0, none⟩)⟩
def g90_3 : FRule Features (Stance × SBound) := c90_3

def rules : List (FRule Features (Stance × SBound)) :=
  [g90_1, g90_2, g90_3]

end Text

namespace Trading500

/-! Reading: a reading the schedule does not take: st. 3 limited by tač. c as if its 500 % bounded the whole exposure; two shares of Tier 1 capital compared. -/

def measures : List Measure := [{ name := "osnovni kapital banke", unit := "fening" }]

/-- čl. 90 st. 1, its own conditions: "Izloženost banke prema jednom licu ili grupi povezanih lica nakon primjene tehnika smanjenja kreditnog rizika ne smije prelaziti 25% osnovnog kapitala banke." A duty ("ne smije prelaziti"): at most 25% of osnovni kapital banke (⌊x·1/4⌋ fening) ("ne smije prelaziti 25% osnovnog kapitala banke"). -/
def c90_1 : FRule Features (Stance × SBound) :=
  ⟨"čl. 90 st. 1", [⟨fun f => decide (f.kind = .izlozenost), .always⟩], (.duty, ⟨0, some (.share 0 1 4)⟩)⟩
def g90_1 : FRule Features (Stance × SBound) := c90_1
/-- čl. 90 st. 2, its own conditions: "Najveći dopušteni iznos kredita koji nije osiguran kolateralom u skladu sa propisima Agencije prema jednom licu ili grupi povezanih lica ne smije biti veći od 10% osnovnog kapitala banke." A duty ("ne smije biti veći od"): at most 10% of osnovni kapital banke (⌊x·1/10⌋ fening) ("ne smije biti veći od 10% osnovnog kapitala banke"). -/
def c90_2 : FRule Features (Stance × SBound) :=
  ⟨"čl. 90 st. 2", [⟨fun f => decide (f.kind = .kredit), .always⟩], (.duty, ⟨0, some (.share 0 1 10)⟩)⟩
def g90_2 : FRule Features (Stance × SBound) := c90_2
/-- čl. 90 st. 3, its own conditions: "Banka može u izuzetnom slučaju prekoračiti ograničenja iz stava (1) ovog člana za izloženosti u knjizi trgovanja ako su ispunjeni sljedeći uslovi: a) izloženost prema jednom licu ili grupi povezanih lica za izloženosti iz bankarske knjige ne prelazi ograničenje iz stava (1) ovog člana, tako da prekoračenje u potpunosti proizlazi iz knjige trgovanja," A permission ("može u izuzetnom slučaju prekoračiti"): any amount (no upper end) ("prekoračiti ograničenja iz stava (1) ovog člana za izloženosti u knjizi trgovanja"), limited by čl. 90 st. 3 tač. c ("izloženost u knjizi trgovanja prema tom licu ili toj grupi povezanih lica ne smije prelaziti 500% osnovnog kapitala banke": NOT the schedule's reading: tač. c taken as a ceiling on the whole exposure of st. 1, so that st. 3 allows an exposure of at most 500 % of Tier 1 capital (and tač. c's 10-day condition dropped). The text bounds the trading-book exposure instead (see the readings). The variant only shows how a permission of 500 % meets the duty of 25 % of the same capital: two shares of one measure, compared exactly (from 1 fening of capital on).) to at most 500% of osnovni kapital banke (⌊x·5/1⌋ fening). -/
def c90_3 : FRule Features (Stance × SBound) :=
  ⟨"čl. 90 st. 3", [⟨fun f => decide (f.kind = .izlozenost) && decide (f.trading = true), .always⟩], (.permission, ⟨0, some (.share 0 5 1)⟩)⟩
def g90_3 : FRule Features (Stance × SBound) := c90_3

def rules : List (FRule Features (Stance × SBound)) :=
  [g90_1, g90_2, g90_3]

end Trading500

/-! ## Answers -/

/-- Text, a0: čl. 90 st. 1 and čl. 90 st. 2 never clash where both apply, for any value. -/
theorem text_pair_c90_1_c90_2_0 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g90_1 Text.g90_2 a0) = .none := by decide

/-- Text, a0: čl. 90 st. 1 and čl. 90 st. 3 never clash where both apply, for any value. -/
theorem text_pair_c90_1_c90_3_0 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g90_1 Text.g90_3 a0) = .none := by decide

/-- Text, a0: čl. 90 st. 2 and čl. 90 st. 3 never clash where both apply, for any value. -/
theorem text_pair_c90_2_c90_3_0 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g90_2 Text.g90_3 a0) = .none := by decide

/-- Text, a1: čl. 90 st. 1 and čl. 90 st. 2 never clash where both apply, for any value. -/
theorem text_pair_c90_1_c90_2_1 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g90_1 Text.g90_2 a1) = .none := by decide

/-- Text, a1: čl. 90 st. 1 and čl. 90 st. 3 both apply and clash at these grid points. -/
theorem text_pair_c90_1_c90_3_1 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g90_1 Text.g90_3 a1) =
    .found [[0]] := by decide

/-- Text, a1: čl. 90 st. 2 and čl. 90 st. 3 never clash where both apply, for any value. -/
theorem text_pair_c90_2_c90_3_1 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g90_2 Text.g90_3 a1) = .none := by decide

/-- Text, a2: čl. 90 st. 1 and čl. 90 st. 2 never clash where both apply, for any value. -/
theorem text_pair_c90_1_c90_2_2 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g90_1 Text.g90_2 a2) = .none := by decide

/-- Text, a2: čl. 90 st. 1 and čl. 90 st. 3 never clash where both apply, for any value. -/
theorem text_pair_c90_1_c90_3_2 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g90_1 Text.g90_3 a2) = .none := by decide

/-- Text, a2: čl. 90 st. 2 and čl. 90 st. 3 never clash where both apply, for any value. -/
theorem text_pair_c90_2_c90_3_2 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g90_2 Text.g90_3 a2) = .none := by decide

/-- Text, a3: čl. 90 st. 1 and čl. 90 st. 2 never clash where both apply, for any value. -/
theorem text_pair_c90_1_c90_2_3 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g90_1 Text.g90_2 a3) = .none := by decide

/-- Text, a3: čl. 90 st. 1 and čl. 90 st. 3 never clash where both apply, for any value. -/
theorem text_pair_c90_1_c90_3_3 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g90_1 Text.g90_3 a3) = .none := by decide

/-- Text, a3: čl. 90 st. 2 and čl. 90 st. 3 never clash where both apply, for any value. -/
theorem text_pair_c90_2_c90_3_3 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g90_2 Text.g90_3 a3) = .none := by decide

theorem text_reach_c90_1 : Text.g90_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g90_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c90_2 : Text.g90_2.Holds a2 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g90_2.cond a2) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c90_3 : Text.g90_3.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g90_3.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

/-- Trading500, a0: čl. 90 st. 1 and čl. 90 st. 2 never clash where both apply, for any value. -/
theorem trading500_pair_c90_1_c90_2_0 : checkGaps (probe Trading500.measures []) (pairCond Trading500.measures Trading500.g90_1 Trading500.g90_2 a0) = .none := by decide

/-- Trading500, a0: čl. 90 st. 1 and čl. 90 st. 3 never clash where both apply, for any value. -/
theorem trading500_pair_c90_1_c90_3_0 : checkGaps (probe Trading500.measures []) (pairCond Trading500.measures Trading500.g90_1 Trading500.g90_3 a0) = .none := by decide

/-- Trading500, a0: čl. 90 st. 2 and čl. 90 st. 3 never clash where both apply, for any value. -/
theorem trading500_pair_c90_2_c90_3_0 : checkGaps (probe Trading500.measures []) (pairCond Trading500.measures Trading500.g90_2 Trading500.g90_3 a0) = .none := by decide

/-- Trading500, a1: čl. 90 st. 1 and čl. 90 st. 2 never clash where both apply, for any value. -/
theorem trading500_pair_c90_1_c90_2_1 : checkGaps (probe Trading500.measures []) (pairCond Trading500.measures Trading500.g90_1 Trading500.g90_2 a1) = .none := by decide

/-- Trading500, a1: čl. 90 st. 1 and čl. 90 st. 3 both apply and clash at these grid points. -/
theorem trading500_pair_c90_1_c90_3_1 : checkGaps (probe Trading500.measures []) (pairCond Trading500.measures Trading500.g90_1 Trading500.g90_3 a1) =
    .found [[1]] := by decide

/-- Trading500, a1: čl. 90 st. 2 and čl. 90 st. 3 never clash where both apply, for any value. -/
theorem trading500_pair_c90_2_c90_3_1 : checkGaps (probe Trading500.measures []) (pairCond Trading500.measures Trading500.g90_2 Trading500.g90_3 a1) = .none := by decide

/-- Trading500, a2: čl. 90 st. 1 and čl. 90 st. 2 never clash where both apply, for any value. -/
theorem trading500_pair_c90_1_c90_2_2 : checkGaps (probe Trading500.measures []) (pairCond Trading500.measures Trading500.g90_1 Trading500.g90_2 a2) = .none := by decide

/-- Trading500, a2: čl. 90 st. 1 and čl. 90 st. 3 never clash where both apply, for any value. -/
theorem trading500_pair_c90_1_c90_3_2 : checkGaps (probe Trading500.measures []) (pairCond Trading500.measures Trading500.g90_1 Trading500.g90_3 a2) = .none := by decide

/-- Trading500, a2: čl. 90 st. 2 and čl. 90 st. 3 never clash where both apply, for any value. -/
theorem trading500_pair_c90_2_c90_3_2 : checkGaps (probe Trading500.measures []) (pairCond Trading500.measures Trading500.g90_2 Trading500.g90_3 a2) = .none := by decide

/-- Trading500, a3: čl. 90 st. 1 and čl. 90 st. 2 never clash where both apply, for any value. -/
theorem trading500_pair_c90_1_c90_2_3 : checkGaps (probe Trading500.measures []) (pairCond Trading500.measures Trading500.g90_1 Trading500.g90_2 a3) = .none := by decide

/-- Trading500, a3: čl. 90 st. 1 and čl. 90 st. 3 never clash where both apply, for any value. -/
theorem trading500_pair_c90_1_c90_3_3 : checkGaps (probe Trading500.measures []) (pairCond Trading500.measures Trading500.g90_1 Trading500.g90_3 a3) = .none := by decide

/-- Trading500, a3: čl. 90 st. 2 and čl. 90 st. 3 never clash where both apply, for any value. -/
theorem trading500_pair_c90_2_c90_3_3 : checkGaps (probe Trading500.measures []) (pairCond Trading500.measures Trading500.g90_2 Trading500.g90_3 a3) = .none := by decide

theorem trading500_reach_c90_1 : Trading500.g90_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Trading500.measures []) (Trading500.g90_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem trading500_reach_c90_2 : Trading500.g90_2.Holds a2 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Trading500.measures []) (Trading500.g90_2.cond a2) = .found [[0]] by decide)
    (List.Mem.head _)

theorem trading500_reach_c90_3 : Trading500.g90_3.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Trading500.measures []) (Trading500.g90_3.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- An amount a bank holds towards one person or group of connected persons: either its exposure after credit risk mitigation (čl. 90 st. 1) or a loan not secured by collateral (čl. 90 st. 2); whether an excess over the limit of st. 1 arises wholly from the trading book (čl. 90 st. 3 tač. a); and the bank's Tier 1 capital (osnovni kapital) in fening. The conduct is the amount, in fening. -/
structure Exposure where
  /-- iznos koji članak ograničava -/
  kind : AmountKind
  /-- prekoračenje u potpunosti proizlazi iz knjige trgovanja -/
  trading : Bool
  /-- osnovni kapital banke, in fening -/
  tier1 : Nat
  deriving DecidableEq, Repr

/-- The measures of a `Exposure`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Exposure where
  measures := Text.measures
  read s _ := s.tier1
  build x := ⟨.izlozenost, false, x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `Exposure`. -/
def feat (s : Exposure) : Features := ⟨s.kind, s.trading⟩

/-- čl. 90 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c90_1 : Norm Exposure Nat :=
  fsnorm reading feat (src "čl. 90 st. 1") Text.c90_1 []

/-- čl. 90 st. 3, a permission with no exception written elsewhere. -/
abbrev n_c90_3 : Norm Exposure Nat :=
  fsnorm reading feat (src "čl. 90 st. 3") Text.c90_3 []

theorem collide_c90_1_c90_3 : Collide n_c90_1 n_c90_3 ⟨.izlozenost, true, 0⟩ :=
  (fscollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 90 st. 3 is strictly narrower than čl. 90 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c90_1_c90_3 : Settled n_c90_3 n_c90_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fsmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.izlozenost, false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c90_1_c90_3 : ¬ GenuineConflict n_c90_1 n_c90_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c90_1_c90_3)

end BihLaw.Discovery.Zbanke90
