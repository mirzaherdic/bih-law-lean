import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.Zbanke94

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/zbanke-fbih-94.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Zakon o bankama FBiH čl. 94 st. 4–6: ceilings on a bank's ownership holdings and fixed assets as shares of its regulatory (eligible) capital.

* act: Zakon o bankama, Službene novine Federacije BiH 27/17, 22/25, 59/26; jurisdiction `fbih`, rank `law`;
  version: the corpus text of 27/17 with 22/25 and 59/26 applied by scripts/corpus/banking.py (not an official consolidated text; neither amendment changes čl. 94).
* situation: An investment of a bank: its kind (a holding in one legal person, čl. 94 st. 4; the total of its holdings in persons of one sector, st. 5; its total investment in fixed assets, st. 6), whether the persons are persons in the financial sector (čl. 2 tač. dd), and the bank's regulatory capital (regulatorni, also called priznati, kapital; čl. 2 tač. kk) in fening. The conduct is the amount of the investment, in fening.
* measures: regulatorni (priznati) kapital banke (fening; čl. 94 st. 4: "ne može preći 10% njenog regulatornog kapitala").
* feature `kind` (`jedno` (vlasničko učešće u jednom pravnom licu), `ukupno` (Ukupno učešće banke), `osnovna` (Ukupno ulaganje banke u osnovna sredstva)): vrsta ulaganja (čl. 94 st. 7: "smatrat će se ulaganjima u smislu ograničenja u ovom članu").
* feature `financial` (yes/no): lice u finansijskom sektoru (čl. 2 tač. dd: "Lice u finansijskom sektoru je banka, razvojna banka, društvo za osiguranje, mikrokreditna organizacija").
* outcomes (MH-387): the amount of the investment (the holding, the total of the holdings in one sector, or the fixed assets), in whole fening; each rule is a duty or a permission with an upper bound that is none, a constant or a share of a measure (`SBound`), and the clash is by stance (two duties: no amount within both bounds; a permission and a duty: an amount the permission allows above the duty's bound; two permissions: never). Each pair of rules is searched with one probe (`pairCond`): both conditions and the clash as a threshold condition (`clashSC`), whose derived thresholds join the grid, so `none` holds for every value. Rounding: 'koji prelazi' after 'ne može … imati' (st. 4), 'ne može preći' (st. 4, st. 5) and 'ne može biti veće od' (st. 5, st. 6) are ceilings, inclusive: the investment may equal the share. An amount in whole fening is at most p/q of the capital exactly when it is at most that share rounded down to the fening (`Lim.share_exact`), so rounding down is exact and no rounding rule is read into the text.
* the search runs once per feature assignment (6, `assignments`), each a threshold grid.
* no gap search: čl. 94 names no domain of values its rules must cover: they are ceilings, and an investment of 0 is lawful under every rule, so no gap search is run.
* reading: One measure: 'regulatorni kapital' (st. 4) and 'priznati kapital' (st. 5, st. 6) are the same capital, because čl. 2 tač. kk defines them together ('Regulatorni kapital (priznati kapital) predstavlјa zbir osnovnog i dopunskog kapitala'). Tier 1 capital ('osnovni kapital', čl. 2 tač. gg) is another measure and does not occur in st. 4–6. 'Njenog' is the bank's.
* reading: The kind of investment is a feature: a holding in one legal person (st. 4), the total of the holdings in persons of one sector (st. 5) and the total investment in fixed assets (st. 6) are different amounts, so a situation is one of them. A holding is also part of a total; the ceilings then bind different amounts of one bank, each met by staying under it.
* reading: 'Nefinansijsko lice' (st. 4) and 'lica koja nisu lica u finansijskom sektoru' (st. 5) are read as persons that are not persons in the financial sector as čl. 2 tač. dd defines them: the feature 'financial' false. 'Jedno pravno lice' (st. 4 clause 1) is any legal person, of either sector.
* reading: Stances from the words: every rule is a prohibition ('ne može'), read as a duty on the amount (at most the share). St. 4 clause 1 ('ne može … imati vlasničko učešće u jednom pravnom licu koji prelazi 15%') forbids a holding above 15 %, so the holding may be at most 15 %.
* reading: No exception is modelled: čl. 95 st. 1 (the bank may exceed st. 4 and 5 if the excess is fully covered by regulatory capital, a comparison of two amounts) and st. 8 (investments acquired in exchange for claims do not count for three years) are in `outside`. Every rule here is a duty with a ceiling, and an exception can only remove a collision, never add one.
* not modelled (unsupported): čl. 94 st. 1, "Banka ne može, direktno ili indirektno, bez prethodnog pisanog odobrenja Agencije imati": a prior approval for a significant ownership interest 'koji prelazi iznos od 5% regulatornog kapitala banke' (tač. a) and for the total net value of all holdings 'iznad 20% regulatornog kapitala banke' (tač. b). Left out as MH-394 directs (a comparison of an amount with a share of a measure). It could also be read as a ceiling on the holding held without the approval (the approval and 'značajan' as features), which the adapter takes; that reading is not taken here.
* not modelled (unsupported): čl. 94 st. 2, "Kriteriji za odlučivanje o izdavanju odobrenja Agencije": criteria of the Agency's decision on the approval of st. 1: a competence.
* not modelled (unsupported): čl. 94 st. 3, "za prekogranična ulaganja banke": further criteria for cross-border investments: a competence.
* not modelled (unsupported): čl. 94 st. 4, "niti vlasničko učešće može preći 49% vlasništva nefinansijskog pravnog lica": clause 3 of st. 4: a ceiling on the holding as a share of the ownership of the non-financial legal person, a proportion of that person's ownership rather than an amount of the bank's investment in fening: another quantity.
* not modelled (definition): čl. 94 st. 7, "Krediti banke pravnim licima u kojima banka ima investicije smatrat će se ulaganjima u smislu ograničenja u ovom članu": what counts as an investment for the limits of the article (loans to legal persons in which the bank has investments); it defines the amounts, not a rule on them.
* not modelled (unsupported): čl. 94 st. 8, "Ulaganjima iz st. (4), (5) i (6) ovog člana ne smatraju se ulaganja koja je banka stekla, u prve tri godine nakon sticanja, u zamjenu za svoja potraživanja": an exception to st. 4–6 (investments acquired in exchange for claims, for three years), not modelled: it can only remove collisions of these duties, and there are none.
* not modelled (unsupported): čl. 95 st. 1, "Banka može prekoračiti ograničenja iz člana 94. st. (4) i (5) ovog zakona ako je iznos ulaganja koji prekoračuje ograničenje u potpunosti pokriven regulatornim kapitalom.": a permission to exceed st. 4 and 5 whose condition compares the excess with regulatory capital, two amounts: not a threshold the grid takes. It is the express exception to st. 4 and 5; no collision depends on it.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.Zbanke94

open BihLaw.Threshold BihLaw.Discovery
open BihLaw.Search (Stance)

/-- The source of a provision of the Zakon o bankama (Službene novine Federacije BiH 27/17, 22/25, 59/26). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o bankama",
    gazette := "Službene novine Federacije BiH 27/17, 22/25, 59/26", article }

/-- vrsta ulaganja (čl. 94 st. 7: "smatrat će se ulaganjima u smislu ograničenja u ovom članu"). -/
inductive InvestmentKind where
  /-- vlasničko učešće u jednom pravnom licu (čl. 94 st. 4) -/
  | jedno
  /-- Ukupno učešće banke (čl. 94 st. 5) -/
  | ukupno
  /-- Ukupno ulaganje banke u osnovna sredstva (čl. 94 st. 6) -/
  | osnovna
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- vrsta ulaganja (čl. 94 st. 7: "smatrat će se ulaganjima u smislu ograničenja u ovom članu") -/
  kind : InvestmentKind
  /-- lice u finansijskom sektoru (čl. 2 tač. dd: "Lice u finansijskom sektoru je banka, razvojna banka, društvo za osiguranje, mikrokreditna organizacija") -/
  financial : Bool
  deriving DecidableEq, Repr

/-- kind = jedno, financial = false -/
def a0 : Features := ⟨.jedno, false⟩
/-- kind = jedno, financial = true -/
def a1 : Features := ⟨.jedno, true⟩
/-- kind = ukupno, financial = false -/
def a2 : Features := ⟨.ukupno, false⟩
/-- kind = ukupno, financial = true -/
def a3 : Features := ⟨.ukupno, true⟩
/-- kind = osnovna, financial = false -/
def a4 : Features := ⟨.osnovna, false⟩
/-- kind = osnovna, financial = true -/
def a5 : Features := ⟨.osnovna, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "regulatorni (priznati) kapital banke", unit := "fening" }]

/-- čl. 94 st. 4 clause 1, its own conditions: "Banka ne može, direktno ili indirektno, imati vlasničko učešće u jednom pravnom licu koji prelazi 15% njenog regulatornog kapitala" A duty ("ne može"): at most 15% of regulatorni (priznati) kapital banke (⌊x·3/20⌋ fening) ("ne može, direktno ili indirektno, imati vlasničko učešće u jednom pravnom licu koji prelazi 15% njenog regulatornog kapitala"). -/
def c94_4_k1 : FRule Features (Stance × SBound) :=
  ⟨"čl. 94 st. 4 clause 1", [⟨fun f => decide (f.kind = .jedno), .always⟩], (.duty, ⟨0, some (.share 0 3 20)⟩)⟩
def g94_4_k1 : FRule Features (Stance × SBound) := c94_4_k1
/-- čl. 94 st. 4 clause 2, its own conditions: "vlasničko učešće u nefinansijskom licu ne može preći 10% njenog regulatornog kapitala" A duty ("ne može preći"): at most 10% of regulatorni (priznati) kapital banke (⌊x·1/10⌋ fening) ("ne može preći 10% njenog regulatornog kapitala"). -/
def c94_4_k2 : FRule Features (Stance × SBound) :=
  ⟨"čl. 94 st. 4 clause 2", [⟨fun f => decide (f.kind = .jedno) && decide (f.financial = false), .always⟩], (.duty, ⟨0, some (.share 0 1 10)⟩)⟩
def g94_4_k2 : FRule Features (Stance × SBound) := c94_4_k2
/-- čl. 94 st. 5 clause 1, its own conditions: "Ukupno učešće banke u licima koja nisu lica u finansijskom sektoru ne može biti veće od 25% priznatog kapitala banke" A duty ("ne može biti veće od"): at most 25% of regulatorni (priznati) kapital banke (⌊x·1/4⌋ fening) ("ne može biti veće od 25% priznatog kapitala banke"). -/
def c94_5_k1 : FRule Features (Stance × SBound) :=
  ⟨"čl. 94 st. 5 clause 1", [⟨fun f => decide (f.kind = .ukupno) && decide (f.financial = false), .always⟩], (.duty, ⟨0, some (.share 0 1 4)⟩)⟩
def g94_5_k1 : FRule Features (Stance × SBound) := c94_5_k1
/-- čl. 94 st. 5 clause 2, its own conditions: "ukupno učešće banke u licima u finansijskom sektoru ne može preći 50% njenog priznatog kapitala." A duty ("ne može preći"): at most 50% of regulatorni (priznati) kapital banke (⌊x·1/2⌋ fening) ("ne može preći 50% njenog priznatog kapitala"). -/
def c94_5_k2 : FRule Features (Stance × SBound) :=
  ⟨"čl. 94 st. 5 clause 2", [⟨fun f => decide (f.kind = .ukupno) && decide (f.financial = true), .always⟩], (.duty, ⟨0, some (.share 0 1 2)⟩)⟩
def g94_5_k2 : FRule Features (Stance × SBound) := c94_5_k2
/-- čl. 94 st. 6, its own conditions: "Ukupno ulaganje banke u osnovna sredstva ne može biti veće od 40% iznosa priznatog kapitala banke." A duty ("ne može biti veće od"): at most 40% of regulatorni (priznati) kapital banke (⌊x·2/5⌋ fening) ("ne može biti veće od 40% iznosa priznatog kapitala banke"). -/
def c94_6 : FRule Features (Stance × SBound) :=
  ⟨"čl. 94 st. 6", [⟨fun f => decide (f.kind = .osnovna), .always⟩], (.duty, ⟨0, some (.share 0 2 5)⟩)⟩
def g94_6 : FRule Features (Stance × SBound) := c94_6

def rules : List (FRule Features (Stance × SBound)) :=
  [g94_4_k1, g94_4_k2, g94_5_k1, g94_5_k2, g94_6]

end Text

/-! ## Answers -/

/-- Text, a0: čl. 94 st. 4 clause 1 and čl. 94 st. 4 clause 2 never clash where both apply, for any value. -/
theorem text_pair_c94_4_k1_c94_4_k2_0 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g94_4_k1 Text.g94_4_k2 a0) = .none := by decide

/-- Text, a0: čl. 94 st. 4 clause 1 and čl. 94 st. 5 clause 1 never clash where both apply, for any value. -/
theorem text_pair_c94_4_k1_c94_5_k1_0 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g94_4_k1 Text.g94_5_k1 a0) = .none := by decide

/-- Text, a0: čl. 94 st. 4 clause 1 and čl. 94 st. 5 clause 2 never clash where both apply, for any value. -/
theorem text_pair_c94_4_k1_c94_5_k2_0 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g94_4_k1 Text.g94_5_k2 a0) = .none := by decide

/-- Text, a0: čl. 94 st. 4 clause 1 and čl. 94 st. 6 never clash where both apply, for any value. -/
theorem text_pair_c94_4_k1_c94_6_0 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g94_4_k1 Text.g94_6 a0) = .none := by decide

/-- Text, a0: čl. 94 st. 4 clause 2 and čl. 94 st. 5 clause 1 never clash where both apply, for any value. -/
theorem text_pair_c94_4_k2_c94_5_k1_0 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g94_4_k2 Text.g94_5_k1 a0) = .none := by decide

/-- Text, a0: čl. 94 st. 4 clause 2 and čl. 94 st. 5 clause 2 never clash where both apply, for any value. -/
theorem text_pair_c94_4_k2_c94_5_k2_0 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g94_4_k2 Text.g94_5_k2 a0) = .none := by decide

/-- Text, a0: čl. 94 st. 4 clause 2 and čl. 94 st. 6 never clash where both apply, for any value. -/
theorem text_pair_c94_4_k2_c94_6_0 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g94_4_k2 Text.g94_6 a0) = .none := by decide

/-- Text, a0: čl. 94 st. 5 clause 1 and čl. 94 st. 5 clause 2 never clash where both apply, for any value. -/
theorem text_pair_c94_5_k1_c94_5_k2_0 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g94_5_k1 Text.g94_5_k2 a0) = .none := by decide

/-- Text, a0: čl. 94 st. 5 clause 1 and čl. 94 st. 6 never clash where both apply, for any value. -/
theorem text_pair_c94_5_k1_c94_6_0 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g94_5_k1 Text.g94_6 a0) = .none := by decide

/-- Text, a0: čl. 94 st. 5 clause 2 and čl. 94 st. 6 never clash where both apply, for any value. -/
theorem text_pair_c94_5_k2_c94_6_0 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g94_5_k2 Text.g94_6 a0) = .none := by decide

/-- Text, a1: čl. 94 st. 4 clause 1 and čl. 94 st. 4 clause 2 never clash where both apply, for any value. -/
theorem text_pair_c94_4_k1_c94_4_k2_1 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g94_4_k1 Text.g94_4_k2 a1) = .none := by decide

/-- Text, a1: čl. 94 st. 4 clause 1 and čl. 94 st. 5 clause 1 never clash where both apply, for any value. -/
theorem text_pair_c94_4_k1_c94_5_k1_1 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g94_4_k1 Text.g94_5_k1 a1) = .none := by decide

/-- Text, a1: čl. 94 st. 4 clause 1 and čl. 94 st. 5 clause 2 never clash where both apply, for any value. -/
theorem text_pair_c94_4_k1_c94_5_k2_1 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g94_4_k1 Text.g94_5_k2 a1) = .none := by decide

/-- Text, a1: čl. 94 st. 4 clause 1 and čl. 94 st. 6 never clash where both apply, for any value. -/
theorem text_pair_c94_4_k1_c94_6_1 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g94_4_k1 Text.g94_6 a1) = .none := by decide

/-- Text, a1: čl. 94 st. 4 clause 2 and čl. 94 st. 5 clause 1 never clash where both apply, for any value. -/
theorem text_pair_c94_4_k2_c94_5_k1_1 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g94_4_k2 Text.g94_5_k1 a1) = .none := by decide

/-- Text, a1: čl. 94 st. 4 clause 2 and čl. 94 st. 5 clause 2 never clash where both apply, for any value. -/
theorem text_pair_c94_4_k2_c94_5_k2_1 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g94_4_k2 Text.g94_5_k2 a1) = .none := by decide

/-- Text, a1: čl. 94 st. 4 clause 2 and čl. 94 st. 6 never clash where both apply, for any value. -/
theorem text_pair_c94_4_k2_c94_6_1 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g94_4_k2 Text.g94_6 a1) = .none := by decide

/-- Text, a1: čl. 94 st. 5 clause 1 and čl. 94 st. 5 clause 2 never clash where both apply, for any value. -/
theorem text_pair_c94_5_k1_c94_5_k2_1 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g94_5_k1 Text.g94_5_k2 a1) = .none := by decide

/-- Text, a1: čl. 94 st. 5 clause 1 and čl. 94 st. 6 never clash where both apply, for any value. -/
theorem text_pair_c94_5_k1_c94_6_1 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g94_5_k1 Text.g94_6 a1) = .none := by decide

/-- Text, a1: čl. 94 st. 5 clause 2 and čl. 94 st. 6 never clash where both apply, for any value. -/
theorem text_pair_c94_5_k2_c94_6_1 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g94_5_k2 Text.g94_6 a1) = .none := by decide

/-- Text, a2: čl. 94 st. 4 clause 1 and čl. 94 st. 4 clause 2 never clash where both apply, for any value. -/
theorem text_pair_c94_4_k1_c94_4_k2_2 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g94_4_k1 Text.g94_4_k2 a2) = .none := by decide

/-- Text, a2: čl. 94 st. 4 clause 1 and čl. 94 st. 5 clause 1 never clash where both apply, for any value. -/
theorem text_pair_c94_4_k1_c94_5_k1_2 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g94_4_k1 Text.g94_5_k1 a2) = .none := by decide

/-- Text, a2: čl. 94 st. 4 clause 1 and čl. 94 st. 5 clause 2 never clash where both apply, for any value. -/
theorem text_pair_c94_4_k1_c94_5_k2_2 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g94_4_k1 Text.g94_5_k2 a2) = .none := by decide

/-- Text, a2: čl. 94 st. 4 clause 1 and čl. 94 st. 6 never clash where both apply, for any value. -/
theorem text_pair_c94_4_k1_c94_6_2 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g94_4_k1 Text.g94_6 a2) = .none := by decide

/-- Text, a2: čl. 94 st. 4 clause 2 and čl. 94 st. 5 clause 1 never clash where both apply, for any value. -/
theorem text_pair_c94_4_k2_c94_5_k1_2 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g94_4_k2 Text.g94_5_k1 a2) = .none := by decide

/-- Text, a2: čl. 94 st. 4 clause 2 and čl. 94 st. 5 clause 2 never clash where both apply, for any value. -/
theorem text_pair_c94_4_k2_c94_5_k2_2 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g94_4_k2 Text.g94_5_k2 a2) = .none := by decide

/-- Text, a2: čl. 94 st. 4 clause 2 and čl. 94 st. 6 never clash where both apply, for any value. -/
theorem text_pair_c94_4_k2_c94_6_2 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g94_4_k2 Text.g94_6 a2) = .none := by decide

/-- Text, a2: čl. 94 st. 5 clause 1 and čl. 94 st. 5 clause 2 never clash where both apply, for any value. -/
theorem text_pair_c94_5_k1_c94_5_k2_2 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g94_5_k1 Text.g94_5_k2 a2) = .none := by decide

/-- Text, a2: čl. 94 st. 5 clause 1 and čl. 94 st. 6 never clash where both apply, for any value. -/
theorem text_pair_c94_5_k1_c94_6_2 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g94_5_k1 Text.g94_6 a2) = .none := by decide

/-- Text, a2: čl. 94 st. 5 clause 2 and čl. 94 st. 6 never clash where both apply, for any value. -/
theorem text_pair_c94_5_k2_c94_6_2 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g94_5_k2 Text.g94_6 a2) = .none := by decide

/-- Text, a3: čl. 94 st. 4 clause 1 and čl. 94 st. 4 clause 2 never clash where both apply, for any value. -/
theorem text_pair_c94_4_k1_c94_4_k2_3 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g94_4_k1 Text.g94_4_k2 a3) = .none := by decide

/-- Text, a3: čl. 94 st. 4 clause 1 and čl. 94 st. 5 clause 1 never clash where both apply, for any value. -/
theorem text_pair_c94_4_k1_c94_5_k1_3 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g94_4_k1 Text.g94_5_k1 a3) = .none := by decide

/-- Text, a3: čl. 94 st. 4 clause 1 and čl. 94 st. 5 clause 2 never clash where both apply, for any value. -/
theorem text_pair_c94_4_k1_c94_5_k2_3 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g94_4_k1 Text.g94_5_k2 a3) = .none := by decide

/-- Text, a3: čl. 94 st. 4 clause 1 and čl. 94 st. 6 never clash where both apply, for any value. -/
theorem text_pair_c94_4_k1_c94_6_3 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g94_4_k1 Text.g94_6 a3) = .none := by decide

/-- Text, a3: čl. 94 st. 4 clause 2 and čl. 94 st. 5 clause 1 never clash where both apply, for any value. -/
theorem text_pair_c94_4_k2_c94_5_k1_3 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g94_4_k2 Text.g94_5_k1 a3) = .none := by decide

/-- Text, a3: čl. 94 st. 4 clause 2 and čl. 94 st. 5 clause 2 never clash where both apply, for any value. -/
theorem text_pair_c94_4_k2_c94_5_k2_3 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g94_4_k2 Text.g94_5_k2 a3) = .none := by decide

/-- Text, a3: čl. 94 st. 4 clause 2 and čl. 94 st. 6 never clash where both apply, for any value. -/
theorem text_pair_c94_4_k2_c94_6_3 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g94_4_k2 Text.g94_6 a3) = .none := by decide

/-- Text, a3: čl. 94 st. 5 clause 1 and čl. 94 st. 5 clause 2 never clash where both apply, for any value. -/
theorem text_pair_c94_5_k1_c94_5_k2_3 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g94_5_k1 Text.g94_5_k2 a3) = .none := by decide

/-- Text, a3: čl. 94 st. 5 clause 1 and čl. 94 st. 6 never clash where both apply, for any value. -/
theorem text_pair_c94_5_k1_c94_6_3 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g94_5_k1 Text.g94_6 a3) = .none := by decide

/-- Text, a3: čl. 94 st. 5 clause 2 and čl. 94 st. 6 never clash where both apply, for any value. -/
theorem text_pair_c94_5_k2_c94_6_3 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g94_5_k2 Text.g94_6 a3) = .none := by decide

/-- Text, a4: čl. 94 st. 4 clause 1 and čl. 94 st. 4 clause 2 never clash where both apply, for any value. -/
theorem text_pair_c94_4_k1_c94_4_k2_4 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g94_4_k1 Text.g94_4_k2 a4) = .none := by decide

/-- Text, a4: čl. 94 st. 4 clause 1 and čl. 94 st. 5 clause 1 never clash where both apply, for any value. -/
theorem text_pair_c94_4_k1_c94_5_k1_4 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g94_4_k1 Text.g94_5_k1 a4) = .none := by decide

/-- Text, a4: čl. 94 st. 4 clause 1 and čl. 94 st. 5 clause 2 never clash where both apply, for any value. -/
theorem text_pair_c94_4_k1_c94_5_k2_4 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g94_4_k1 Text.g94_5_k2 a4) = .none := by decide

/-- Text, a4: čl. 94 st. 4 clause 1 and čl. 94 st. 6 never clash where both apply, for any value. -/
theorem text_pair_c94_4_k1_c94_6_4 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g94_4_k1 Text.g94_6 a4) = .none := by decide

/-- Text, a4: čl. 94 st. 4 clause 2 and čl. 94 st. 5 clause 1 never clash where both apply, for any value. -/
theorem text_pair_c94_4_k2_c94_5_k1_4 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g94_4_k2 Text.g94_5_k1 a4) = .none := by decide

/-- Text, a4: čl. 94 st. 4 clause 2 and čl. 94 st. 5 clause 2 never clash where both apply, for any value. -/
theorem text_pair_c94_4_k2_c94_5_k2_4 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g94_4_k2 Text.g94_5_k2 a4) = .none := by decide

/-- Text, a4: čl. 94 st. 4 clause 2 and čl. 94 st. 6 never clash where both apply, for any value. -/
theorem text_pair_c94_4_k2_c94_6_4 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g94_4_k2 Text.g94_6 a4) = .none := by decide

/-- Text, a4: čl. 94 st. 5 clause 1 and čl. 94 st. 5 clause 2 never clash where both apply, for any value. -/
theorem text_pair_c94_5_k1_c94_5_k2_4 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g94_5_k1 Text.g94_5_k2 a4) = .none := by decide

/-- Text, a4: čl. 94 st. 5 clause 1 and čl. 94 st. 6 never clash where both apply, for any value. -/
theorem text_pair_c94_5_k1_c94_6_4 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g94_5_k1 Text.g94_6 a4) = .none := by decide

/-- Text, a4: čl. 94 st. 5 clause 2 and čl. 94 st. 6 never clash where both apply, for any value. -/
theorem text_pair_c94_5_k2_c94_6_4 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g94_5_k2 Text.g94_6 a4) = .none := by decide

/-- Text, a5: čl. 94 st. 4 clause 1 and čl. 94 st. 4 clause 2 never clash where both apply, for any value. -/
theorem text_pair_c94_4_k1_c94_4_k2_5 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g94_4_k1 Text.g94_4_k2 a5) = .none := by decide

/-- Text, a5: čl. 94 st. 4 clause 1 and čl. 94 st. 5 clause 1 never clash where both apply, for any value. -/
theorem text_pair_c94_4_k1_c94_5_k1_5 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g94_4_k1 Text.g94_5_k1 a5) = .none := by decide

/-- Text, a5: čl. 94 st. 4 clause 1 and čl. 94 st. 5 clause 2 never clash where both apply, for any value. -/
theorem text_pair_c94_4_k1_c94_5_k2_5 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g94_4_k1 Text.g94_5_k2 a5) = .none := by decide

/-- Text, a5: čl. 94 st. 4 clause 1 and čl. 94 st. 6 never clash where both apply, for any value. -/
theorem text_pair_c94_4_k1_c94_6_5 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g94_4_k1 Text.g94_6 a5) = .none := by decide

/-- Text, a5: čl. 94 st. 4 clause 2 and čl. 94 st. 5 clause 1 never clash where both apply, for any value. -/
theorem text_pair_c94_4_k2_c94_5_k1_5 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g94_4_k2 Text.g94_5_k1 a5) = .none := by decide

/-- Text, a5: čl. 94 st. 4 clause 2 and čl. 94 st. 5 clause 2 never clash where both apply, for any value. -/
theorem text_pair_c94_4_k2_c94_5_k2_5 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g94_4_k2 Text.g94_5_k2 a5) = .none := by decide

/-- Text, a5: čl. 94 st. 4 clause 2 and čl. 94 st. 6 never clash where both apply, for any value. -/
theorem text_pair_c94_4_k2_c94_6_5 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g94_4_k2 Text.g94_6 a5) = .none := by decide

/-- Text, a5: čl. 94 st. 5 clause 1 and čl. 94 st. 5 clause 2 never clash where both apply, for any value. -/
theorem text_pair_c94_5_k1_c94_5_k2_5 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g94_5_k1 Text.g94_5_k2 a5) = .none := by decide

/-- Text, a5: čl. 94 st. 5 clause 1 and čl. 94 st. 6 never clash where both apply, for any value. -/
theorem text_pair_c94_5_k1_c94_6_5 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g94_5_k1 Text.g94_6 a5) = .none := by decide

/-- Text, a5: čl. 94 st. 5 clause 2 and čl. 94 st. 6 never clash where both apply, for any value. -/
theorem text_pair_c94_5_k2_c94_6_5 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g94_5_k2 Text.g94_6 a5) = .none := by decide

/-- Text: no two rules clash for any feature assignment and any value. -/
theorem text_consistent : SConsistent Text.rules :=
  sconsistent_of_none (ms := Text.measures) (limit := defaultLimit) assignments (by decide)

theorem text_reach_c94_4_k1 : Text.g94_4_k1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g94_4_k1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c94_4_k2 : Text.g94_4_k2.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g94_4_k2.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c94_5_k1 : Text.g94_5_k1.Holds a2 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g94_5_k1.cond a2) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c94_5_k2 : Text.g94_5_k2.Holds a3 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g94_5_k2.cond a3) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c94_6 : Text.g94_6.Holds a4 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g94_6.cond a4) = .found [[0]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.Zbanke94
