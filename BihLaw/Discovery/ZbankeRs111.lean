import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.ZbankeRs111

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/zbanke-rs-111.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Zakon o bankama Republike Srpske čl. 111 st. 1–3: the largest participation of a bank in one legal person, as shares of its priznati kapital, with and without the Agency's prior consent.

* act: Zakon o bankama Republike Srpske, Službeni glasnik Republike Srpske 4/17, 19/18, 54/19, 63/24, 45/25; jurisdiction `rs`, rank `law`;
  version: the corpus text of 4/17 with 19/18, 54/19, 63/24 and 45/25 applied by scripts/corpus/rs_banking.py (not an official consolidated text; čl. 111 as published in 4/17).
* situation: A bank's participation (učešće), direct or indirect, in one legal person (or its subsidiary): whether that person is a person in the financial sector (čl. 2 tač. 7), whether the Agency gave its prior consent (čl. 111 st. 1), and the bank's priznati kapital in fening. The conduct is the amount of the participation, in fening.
* measures: priznati kapital banke (fening; čl. 111 st. 1: "koje prelazi iznos od 5% priznatog kapitala banke").
* feature `financial` (yes/no): lice u finansijskom sektoru (čl. 2: "lice u finansijskom sektoru je banka, društvo za izdavanje elektronskog novca, mikrokreditna organizacija").
* feature `consent` (yes/no): prethodna saglasnost Agencije (čl. 111 st. 6: "Agencija izdaje saglasnost iz stava 1. ovog člana ako su ispunjeni slјedeći kriterijumi").
* outcomes (MH-387): the amount of the bank's participation in the one legal person, in whole fening; each rule is a duty or a permission with an upper bound that is none, a constant or a share of a measure (`SBound`), and the clash is by stance (two duties: no amount within both bounds; a permission and a duty: an amount the permission allows above the duty's bound; two permissions: never). Each pair of rules is searched with one probe (`pairCond`): both conditions and the clash as a threshold condition (`clashSC`), whose derived thresholds join the grid, so `none` holds for every value. Rounding: 'koje prelazi iznos od 5%' (st. 1: the prohibited participation exceeds the share), 'može biti najviše do 15%' (st. 2) and 'ne smije preći 10%' (st. 3) are ceilings, inclusive: the participation may equal the share. An amount in whole fening is at most p/q of the capital exactly when it is at most that share rounded down to the fening (`Lim.share_exact`), so rounding down is exact and no rounding rule is read into the text.
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* no gap search: čl. 111 st. 1–3 name no domain of values their rules must cover: they are ceilings, and a participation of 0 is lawful under every rule, so no gap search is run.
* reading: One measure, the bank's priznati kapital, in whole fening: st. 1 writes 'priznatog kapitala banke', st. 2 and st. 3 'njenog priznatog kapitala'; čl. 109 st. 4 fixes it for the whole law ('Priznati kapital, u smislu ovog zakona, jednak je regulatornom kapitalu banke').
* reading: Stances from the words: st. 1 'Zabranjeno je da banka … bez prethodne saglasnosti Agencije ima: 1) učešće … koje prelazi iznos od 5%' is a prohibition, read as a duty on the participation (at most 5 % without consent); st. 2 'može biti najviše do 15%' sets a maximum, a prohibition's modality (norms.jsonl: prohibition), read as a duty (at most 15 %), not as a permission; st. 3 'ne smije preći 10%' is a prohibition, a duty (at most 10 %).
* reading: St. 1 tač. 1 binds only a participation held without the Agency's prior consent (feature consent false); with the consent (st. 6–7) st. 1 sets no ceiling, and st. 2 or st. 3 still bind. St. 2 binds a participation in a person in the financial sector (čl. 2 tač. 7), st. 3 one in a person that is not; each is read with and without consent alike, since neither names it.
* reading: St. 5 counts the bank's loans to a legal person it has invested in as participation; that changes what is summed into the amount, not the ceilings, so it enters only through the reading of the amount. St. 8 (exceptions to the limit on fixed assets apply here too) points to čl. 112, another measure, and is not read into the grid.
* reading: Only ceilings on the participation in one person, as shares of one measure, are compared. Two ceilings on one amount never clash (both are met under the lower), so the search can only confirm there is no overlap; it does not look at the totals over all participations, which are other amounts.
* not modelled (unsupported): čl. 111 st. 1, "ukupnu neto vrijednost svih učešća banke u drugim pravnim licima i zavisnim društvima tih pravnih lica iznad 20% priznatog kapitala banke": a ceiling on the sum of all participations (tač. 2): another amount than the participation in one person.
* not modelled (unsupported): čl. 111 st. 3, "niti 49% kapitala tog lica": a share of another measure, the capital of the person invested in: shares of two measures are not compared.
* not modelled (unsupported): čl. 111 st. 4, "Ukupno učešće banke u licima koja nisu lica u finansijskom sektoru može biti najviše do 25% priznatog kapitala banke": ceilings (25 % and 50 %) on the totals over all persons outside and inside the financial sector: other amounts than the participation in one person.
* not modelled (unsupported): čl. 111 st. 5, "Krediti banke pravnim licima u kojima banka ima investiciona ulaganja smatraju se učešćem": what counts as participation: it shapes the amount, not a rule on it (see the readings).
* not modelled (unsupported): čl. 111 st. 6, "Agencija izdaje saglasnost iz stava 1. ovog člana ako su ispunjeni slјedeći kriterijumi": the Agency's criteria for consent (and st. 7 abroad): another conduct; consent enters only as the yes/no feature.
* not modelled (unsupported): čl. 111 st. 8, "Izuzeci od ograničenja ukupnog ulaganja banke u osnovna sredstva uobziruju se i kod ograničenja iz ovog člana.": a reference to the exceptions of the limit on fixed assets (čl. 112), another measure; which exceptions carry over is not said.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.ZbankeRs111

open BihLaw.Threshold BihLaw.Discovery
open BihLaw.Search (Stance)

/-- The source of a provision of the Zakon o bankama Republike Srpske (Službeni glasnik Republike Srpske 4/17, 19/18, 54/19, 63/24, 45/25). -/
def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o bankama Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 4/17, 19/18, 54/19, 63/24, 45/25", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- lice u finansijskom sektoru (čl. 2: "lice u finansijskom sektoru je banka, društvo za izdavanje elektronskog novca, mikrokreditna organizacija") -/
  financial : Bool
  /-- prethodna saglasnost Agencije (čl. 111 st. 6: "Agencija izdaje saglasnost iz stava 1. ovog člana ako su ispunjeni slјedeći kriterijumi") -/
  consent : Bool
  deriving DecidableEq, Repr

/-- financial = false, consent = false -/
def a0 : Features := ⟨false, false⟩
/-- financial = false, consent = true -/
def a1 : Features := ⟨false, true⟩
/-- financial = true, consent = false -/
def a2 : Features := ⟨true, false⟩
/-- financial = true, consent = true -/
def a3 : Features := ⟨true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "priznati kapital banke", unit := "fening" }]

/-- čl. 111 st. 1, its own conditions: "Zabranjeno je da banka direktno ili indirektno bez prethodne saglasnosti Agencije ima: 1) učešće u pravnom licu ili u zavisnom društvu tog pravnog lica koje prelazi iznos od 5% priznatog kapitala banke" A duty ("Zabranjeno je"): at most 5% of priznati kapital banke (⌊x·1/20⌋ fening) ("Zabranjeno je da banka direktno ili indirektno bez prethodne saglasnosti Agencije ima: 1) učešće u pravnom licu ili u zavisnom društvu tog pravnog lica koje prelazi iznos od 5% priznatog kapitala banke"). -/
def c111_1 : FRule Features (Stance × SBound) :=
  ⟨"čl. 111 st. 1", [⟨fun f => decide (f.consent = false), .always⟩], (.duty, ⟨0, some (.share 0 1 20)⟩)⟩
def g111_1 : FRule Features (Stance × SBound) := c111_1
/-- čl. 111 st. 2, its own conditions: "Učešće banke u jednom pravnom licu iz finansijskog sektora direktno ili indirektno može biti najviše do 15% njenog priznatog kapitala." A duty ("može biti najviše do"): at most 15% of priznati kapital banke (⌊x·3/20⌋ fening) ("može biti najviše do 15% njenog priznatog kapitala"). -/
def c111_2 : FRule Features (Stance × SBound) :=
  ⟨"čl. 111 st. 2", [⟨fun f => decide (f.financial = true), .always⟩], (.duty, ⟨0, some (.share 0 3 20)⟩)⟩
def g111_2 : FRule Features (Stance × SBound) := c111_2
/-- čl. 111 st. 3 clause 1, its own conditions: "Učešće banke u licu koje nije lice u finansijskom sektoru ne smije preći 10% njenog priznatog kapitala" A duty ("ne smije preći"): at most 10% of priznati kapital banke (⌊x·1/10⌋ fening) ("ne smije preći 10% njenog priznatog kapitala"). -/
def c111_3_k1 : FRule Features (Stance × SBound) :=
  ⟨"čl. 111 st. 3 clause 1", [⟨fun f => decide (f.financial = false), .always⟩], (.duty, ⟨0, some (.share 0 1 10)⟩)⟩
def g111_3_k1 : FRule Features (Stance × SBound) := c111_3_k1

def rules : List (FRule Features (Stance × SBound)) :=
  [g111_1, g111_2, g111_3_k1]

end Text

/-! ## Answers -/

/-- Text, a0: čl. 111 st. 1 and čl. 111 st. 2 never clash where both apply, for any value. -/
theorem text_pair_c111_1_c111_2_0 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g111_1 Text.g111_2 a0) = .none := by decide

/-- Text, a0: čl. 111 st. 1 and čl. 111 st. 3 clause 1 never clash where both apply, for any value. -/
theorem text_pair_c111_1_c111_3_k1_0 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g111_1 Text.g111_3_k1 a0) = .none := by decide

/-- Text, a0: čl. 111 st. 2 and čl. 111 st. 3 clause 1 never clash where both apply, for any value. -/
theorem text_pair_c111_2_c111_3_k1_0 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g111_2 Text.g111_3_k1 a0) = .none := by decide

/-- Text, a1: čl. 111 st. 1 and čl. 111 st. 2 never clash where both apply, for any value. -/
theorem text_pair_c111_1_c111_2_1 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g111_1 Text.g111_2 a1) = .none := by decide

/-- Text, a1: čl. 111 st. 1 and čl. 111 st. 3 clause 1 never clash where both apply, for any value. -/
theorem text_pair_c111_1_c111_3_k1_1 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g111_1 Text.g111_3_k1 a1) = .none := by decide

/-- Text, a1: čl. 111 st. 2 and čl. 111 st. 3 clause 1 never clash where both apply, for any value. -/
theorem text_pair_c111_2_c111_3_k1_1 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g111_2 Text.g111_3_k1 a1) = .none := by decide

/-- Text, a2: čl. 111 st. 1 and čl. 111 st. 2 never clash where both apply, for any value. -/
theorem text_pair_c111_1_c111_2_2 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g111_1 Text.g111_2 a2) = .none := by decide

/-- Text, a2: čl. 111 st. 1 and čl. 111 st. 3 clause 1 never clash where both apply, for any value. -/
theorem text_pair_c111_1_c111_3_k1_2 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g111_1 Text.g111_3_k1 a2) = .none := by decide

/-- Text, a2: čl. 111 st. 2 and čl. 111 st. 3 clause 1 never clash where both apply, for any value. -/
theorem text_pair_c111_2_c111_3_k1_2 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g111_2 Text.g111_3_k1 a2) = .none := by decide

/-- Text, a3: čl. 111 st. 1 and čl. 111 st. 2 never clash where both apply, for any value. -/
theorem text_pair_c111_1_c111_2_3 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g111_1 Text.g111_2 a3) = .none := by decide

/-- Text, a3: čl. 111 st. 1 and čl. 111 st. 3 clause 1 never clash where both apply, for any value. -/
theorem text_pair_c111_1_c111_3_k1_3 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g111_1 Text.g111_3_k1 a3) = .none := by decide

/-- Text, a3: čl. 111 st. 2 and čl. 111 st. 3 clause 1 never clash where both apply, for any value. -/
theorem text_pair_c111_2_c111_3_k1_3 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g111_2 Text.g111_3_k1 a3) = .none := by decide

/-- Text: no two rules clash for any feature assignment and any value. -/
theorem text_consistent : SConsistent Text.rules :=
  sconsistent_of_none (ms := Text.measures) (limit := defaultLimit) assignments (by decide)

theorem text_reach_c111_1 : Text.g111_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g111_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c111_2 : Text.g111_2.Holds a2 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g111_2.cond a2) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c111_3_k1 : Text.g111_3_k1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g111_3_k1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.ZbankeRs111
