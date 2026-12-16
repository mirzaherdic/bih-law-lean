import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.Zjn61

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/zjn-61.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

ZJN čl. 61 st. 2–4: the bid guarantee and the performance guarantee a contracting authority may require, bounded by the value of the procurement and as a share of the contract value.

* act: Zakon o javnim nabavkama, Službeni glasnik BiH 39/14, 59/22, 50/24; jurisdiction `state`, rank `law`;
  version: the corpus rebuild of 39/14 with 59/22 and 50/24 applied (not an official consolidated text).
* situation: A guarantee a contracting authority requires in a procurement: its kind (čl. 61 st. 1: for the seriousness of the tender, or for the performance of the contract), the value of the procurement, the estimated value of the contract and the value of the contract, each in fening. The conduct is the amount of the guarantee required, in fening (0: none required).
* measures: vrijednost nabavke (fening; čl. 61 st. 2: "ako je vrijednost nabavke manja od 100.000,00 KM"); procijenjena vrijednost ugovora (fening; čl. 61 st. 3: "neće preći 1,5% procijenjene vrijednosti ugovora"); vrijednost ugovora (fening; čl. 61 st. 4: "u iznosu većem od 10% od vrijednosti ugovora").
* feature `kind` (`ozbiljnost` (garancija za ozbiljnost ponude), `izvrsenje` (garancija za uredno izvršenje ugovora)): vrsta garancije (čl. 61 st. 1: "Vrste garancija su").
* outcomes (MH-387): the amount of the guarantee the contracting authority requires, in whole fening; each rule is a duty or a permission with an upper bound that is none, a constant or a share of a measure (`SBound`), and the clash is by stance (two duties: no amount within both bounds; a permission and a duty: an amount the permission allows above the duty's bound; two permissions: never). Each pair of rules is searched with one probe (`pairCond`): both conditions and the clash as a threshold condition (`clashSC`), whose derived thresholds join the grid, so `none` holds for every value. Rounding: the guarantee 'neće preći' (st. 3) and may not be required 'u iznosu većem od' (st. 4) the share: both are ceilings, inclusive. An amount in whole fening is at most p/q of a value exactly when it is at most that share rounded down to the fening (`Lim.share_exact`), so rounding down is exact and no rounding rule is read into the text.
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* no gap search: čl. 61 names no domain of values its rules must cover: the permissions of st. 2 and st. 4 apply to every procurement, and a guarantee not required (amount 0) is lawful under every rule, so no gap search is run.
* limit read: čl. 61 st. 4 sentence 1 is read with čl. 61 st. 4 sentence 2 ("Garancija za izvršenje ne može se zahtijevati u iznosu većem od 10% od vrijednosti ugovora"): st. 4 is one paragraph about the performance guarantee: sentence 1 allows the authority to require one ('može zahtijevati … odgovarajućom garancijom'), naming no amount, and sentence 2, with the same conditions, forbids requiring it 'u iznosu većem od 10% od vrijednosti ugovora'. Read together, sentence 1 allows a guarantee of at most 10 % of the contract value. Read apart, the two sentences would collide wherever a guarantee is required and no priority rule could order them (same conditions, one act), so sentence 2 would have no effect; the noexc variant shows exactly that collision.
* reading: Measures in whole fening: the threshold of st. 2 is written in KM with fening ('100.000,00 KM'), and the shares of st. 3 and st. 4 are amounts of money, counted in whole fening like the guarantee.
* reading: The three values are kept apart, as the article words them: 'vrijednost nabavke' (the thresholds of st. 2 and st. 3), 'procijenjena vrijednost ugovora' (the share of st. 3) and 'vrijednost ugovora' (the share of st. 4). The grid does not equate them; BIH-0074's cross-check already noted that the article tells the procurement's value from the contract's.
* reading: The kind of guarantee is a feature (čl. 61 st. 1 tač. a and b): a situation is one guarantee, so a rule on the bid guarantee and a rule on the performance guarantee never apply together.
* reading: Stances from the words: st. 2 sentence 1 and st. 4 sentence 1 'može zahtijevati' (permissions); st. 2 sentence 2 and st. 4 sentence 2 'ne može se zahtijevati' and st. 3 'neće preći' (prohibitions, read as duties on the amount). 'Ne može se zahtijevati ako …' forbids requiring the guarantee at all: the lawful amount is 0.
* reading: The permissions name no amount ('odgovarajućom garancijom'): they allow any amount, and their limits come from the prohibitions. Against st. 2 sentence 2 and st. 3 that is settled by lex specialis (both are narrower than st. 2 sentence 1); st. 4 sentence 1 is read with its own sentence 2 (limited_by).
* reading: 'U slučaju kada je vrijednost nabavke jednaka ili veća od vrijednosti iz stava (2)' (st. 3) is 100.000,00 KM and above, inclusive; st. 2 sentence 2 'manja od 100.000,00 KM' is strict, so the two meet without a hole or an overlap.
* not modelled (definition): čl. 61 st. 1, "Vrste garancija su": the definitions of the two kinds of guarantee; no rule on an amount. They define the feature 'kind'.
* not modelled (unsupported): čl. 61 st. 3, "Grupa ponuđača dostavlja garanciju koja odgovara traženom iznosu bez obzira da li je dostavlja jedan član, više ili svi članovi grupe ponuđača.": sentence 2 of st. 3 (and the same sentence 3 of st. 4): a duty of a group of tenderers about who submits the guarantee, another addressee and conduct than the amount the authority requires.
* not modelled (unsupported): čl. 61 st. 5, "Ugovorni organ ne može odbaciti garanciju za ozbiljnost ponude ili garanciju za uredno izvršenje ugovora na osnovu činjenice da garancija nije izdata u Bosni i Hercegovini": a prohibition about another conduct (rejecting a guarantee issued abroad), not about the amount required.
* not modelled (unsupported): čl. 61 st. 6, "Forme garancije za ozbiljnost ponude i izvršenje ugovora definirat će se podzakonskim aktom koji donosi Agencija.": a competence of the Agency to define the forms of guarantees by a bylaw; the bylaw is another act and is not in this schedule (one act per schedule).

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.Zjn61

open BihLaw.Threshold BihLaw.Discovery
open BihLaw.Search (Stance)

/-- The source of a provision of the Zakon o javnim nabavkama (Službeni glasnik BiH 39/14, 59/22, 50/24). -/
def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o javnim nabavkama",
    gazette := "Službeni glasnik BiH 39/14, 59/22, 50/24", article }

/-- vrsta garancije (čl. 61 st. 1: "Vrste garancija su"). -/
inductive GuaranteeKind where
  /-- garancija za ozbiljnost ponude (čl. 61 st. 1 tač. a) -/
  | ozbiljnost
  /-- garancija za uredno izvršenje ugovora (čl. 61 st. 1 tač. b) -/
  | izvrsenje
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- vrsta garancije (čl. 61 st. 1: "Vrste garancija su") -/
  kind : GuaranteeKind
  deriving DecidableEq, Repr

/-- kind = ozbiljnost -/
def a0 : Features := ⟨.ozbiljnost⟩
/-- kind = izvrsenje -/
def a1 : Features := ⟨.izvrsenje⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "vrijednost nabavke", unit := "fening" }, { name := "procijenjena vrijednost ugovora", unit := "fening" }, { name := "vrijednost ugovora", unit := "fening" }]

/-- čl. 61 st. 2 sentence 1, its own conditions: "Ugovorni organ može zahtijevati da se ponuda garantira odgovarajućom garancijom za ozbiljnost ponude." A permission ("može zahtijevati"): any amount (no upper end) ("odgovarajućom garancijom za ozbiljnost ponude"). -/
def c61_2_s1 : FRule Features (Stance × SBound) :=
  ⟨"čl. 61 st. 2 sentence 1", [⟨fun f => decide (f.kind = .ozbiljnost), .always⟩], (.permission, ⟨0, none⟩)⟩
def g61_2_s1 : FRule Features (Stance × SBound) := c61_2_s1
/-- čl. 61 st. 2 sentence 2, its own conditions: "Garancija za ozbiljnost ponude ne može se zahtijevati ako je vrijednost nabavke manja od 100.000,00 KM." A duty ("ne može se zahtijevati"): no amount (0) ("ne može se zahtijevati"). -/
def c61_2_s2 : FRule Features (Stance × SBound) :=
  ⟨"čl. 61 st. 2 sentence 2", [⟨fun f => decide (f.kind = .ozbiljnost), (.atom (.cmp 0 .lt 10000000 "fening"))⟩], (.duty, ⟨0, some (.const 0)⟩)⟩
def g61_2_s2 : FRule Features (Stance × SBound) := c61_2_s2
/-- čl. 61 st. 3 sentence 1, its own conditions: "U slučaju kada je vrijednost nabavke jednaka ili veća od vrijednosti iz stava (2) ovog člana, garancija za ozbiljnost ponude neće preći 1,5% procijenjene vrijednosti ugovora." A duty ("neće preći"): at most 1,5% of procijenjena vrijednost ugovora (⌊x·3/200⌋ fening) ("neće preći 1,5% procijenjene vrijednosti ugovora"). -/
def c61_3_s1 : FRule Features (Stance × SBound) :=
  ⟨"čl. 61 st. 3 sentence 1", [⟨fun f => decide (f.kind = .ozbiljnost), (.atom (.cmp 0 .ge 10000000 "fening"))⟩], (.duty, ⟨0, some (.share 1 3 200)⟩)⟩
def g61_3_s1 : FRule Features (Stance × SBound) := c61_3_s1
/-- čl. 61 st. 4 sentence 1, its own conditions: "Ugovorni organ može zahtijevati da se izvršenje ugovora garantira odgovarajućom garancijom za izvršenje ugovora." A permission ("može zahtijevati"): any amount (no upper end) ("odgovarajućom garancijom za izvršenje ugovora"), limited by čl. 61 st. 4 sentence 2 ("Garancija za izvršenje ne može se zahtijevati u iznosu većem od 10% od vrijednosti ugovora": st. 4 is one paragraph about the performance guarantee: sentence 1 allows the authority to require one ('može zahtijevati … odgovarajućom garancijom'), naming no amount, and sentence 2, with the same conditions, forbids requiring it 'u iznosu većem od 10% od vrijednosti ugovora'. Read together, sentence 1 allows a guarantee of at most 10 % of the contract value. Read apart, the two sentences would collide wherever a guarantee is required and no priority rule could order them (same conditions, one act), so sentence 2 would have no effect; the noexc variant shows exactly that collision.) to at most 10% of vrijednost ugovora (⌊x·1/10⌋ fening). -/
def c61_4_s1 : FRule Features (Stance × SBound) :=
  ⟨"čl. 61 st. 4 sentence 1", [⟨fun f => decide (f.kind = .izvrsenje), .always⟩], (.permission, ⟨0, some (.share 2 1 10)⟩)⟩
def g61_4_s1 : FRule Features (Stance × SBound) := c61_4_s1
/-- čl. 61 st. 4 sentence 2, its own conditions: "Garancija za izvršenje ne može se zahtijevati u iznosu većem od 10% od vrijednosti ugovora." A duty ("ne može se zahtijevati"): at most 10% of vrijednost ugovora (⌊x·1/10⌋ fening) ("ne može se zahtijevati u iznosu većem od 10% od vrijednosti ugovora"). -/
def c61_4_s2 : FRule Features (Stance × SBound) :=
  ⟨"čl. 61 st. 4 sentence 2", [⟨fun f => decide (f.kind = .izvrsenje), .always⟩], (.duty, ⟨0, some (.share 2 1 10)⟩)⟩
def g61_4_s2 : FRule Features (Stance × SBound) := c61_4_s2

def rules : List (FRule Features (Stance × SBound)) :=
  [g61_2_s1, g61_2_s2, g61_3_s1, g61_4_s1, g61_4_s2]

end Text

namespace Noexc

/-! Reading: the provisions as written without the exceptions and limits read from other provisions (`unless`, `limited_by`): what each of these readings removes. -/

def measures : List Measure := [{ name := "vrijednost nabavke", unit := "fening" }, { name := "procijenjena vrijednost ugovora", unit := "fening" }, { name := "vrijednost ugovora", unit := "fening" }]

/-- čl. 61 st. 2 sentence 1, its own conditions: "Ugovorni organ može zahtijevati da se ponuda garantira odgovarajućom garancijom za ozbiljnost ponude." A permission ("može zahtijevati"): any amount (no upper end) ("odgovarajućom garancijom za ozbiljnost ponude"). -/
def c61_2_s1 : FRule Features (Stance × SBound) :=
  ⟨"čl. 61 st. 2 sentence 1", [⟨fun f => decide (f.kind = .ozbiljnost), .always⟩], (.permission, ⟨0, none⟩)⟩
def g61_2_s1 : FRule Features (Stance × SBound) := c61_2_s1
/-- čl. 61 st. 2 sentence 2, its own conditions: "Garancija za ozbiljnost ponude ne može se zahtijevati ako je vrijednost nabavke manja od 100.000,00 KM." A duty ("ne može se zahtijevati"): no amount (0) ("ne može se zahtijevati"). -/
def c61_2_s2 : FRule Features (Stance × SBound) :=
  ⟨"čl. 61 st. 2 sentence 2", [⟨fun f => decide (f.kind = .ozbiljnost), (.atom (.cmp 0 .lt 10000000 "fening"))⟩], (.duty, ⟨0, some (.const 0)⟩)⟩
def g61_2_s2 : FRule Features (Stance × SBound) := c61_2_s2
/-- čl. 61 st. 3 sentence 1, its own conditions: "U slučaju kada je vrijednost nabavke jednaka ili veća od vrijednosti iz stava (2) ovog člana, garancija za ozbiljnost ponude neće preći 1,5% procijenjene vrijednosti ugovora." A duty ("neće preći"): at most 1,5% of procijenjena vrijednost ugovora (⌊x·3/200⌋ fening) ("neće preći 1,5% procijenjene vrijednosti ugovora"). -/
def c61_3_s1 : FRule Features (Stance × SBound) :=
  ⟨"čl. 61 st. 3 sentence 1", [⟨fun f => decide (f.kind = .ozbiljnost), (.atom (.cmp 0 .ge 10000000 "fening"))⟩], (.duty, ⟨0, some (.share 1 3 200)⟩)⟩
def g61_3_s1 : FRule Features (Stance × SBound) := c61_3_s1
/-- čl. 61 st. 4 sentence 1, its own conditions: "Ugovorni organ može zahtijevati da se izvršenje ugovora garantira odgovarajućom garancijom za izvršenje ugovora." A permission ("može zahtijevati"): any amount (no upper end) ("odgovarajućom garancijom za izvršenje ugovora"). -/
def c61_4_s1 : FRule Features (Stance × SBound) :=
  ⟨"čl. 61 st. 4 sentence 1", [⟨fun f => decide (f.kind = .izvrsenje), .always⟩], (.permission, ⟨0, none⟩)⟩
def g61_4_s1 : FRule Features (Stance × SBound) := c61_4_s1
/-- čl. 61 st. 4 sentence 2, its own conditions: "Garancija za izvršenje ne može se zahtijevati u iznosu većem od 10% od vrijednosti ugovora." A duty ("ne može se zahtijevati"): at most 10% of vrijednost ugovora (⌊x·1/10⌋ fening) ("ne može se zahtijevati u iznosu većem od 10% od vrijednosti ugovora"). -/
def c61_4_s2 : FRule Features (Stance × SBound) :=
  ⟨"čl. 61 st. 4 sentence 2", [⟨fun f => decide (f.kind = .izvrsenje), .always⟩], (.duty, ⟨0, some (.share 2 1 10)⟩)⟩
def g61_4_s2 : FRule Features (Stance × SBound) := c61_4_s2

def rules : List (FRule Features (Stance × SBound)) :=
  [g61_2_s1, g61_2_s2, g61_3_s1, g61_4_s1, g61_4_s2]

end Noexc

/-! ## Answers -/

/-- Text, a0: čl. 61 st. 2 sentence 1 and čl. 61 st. 2 sentence 2 both apply and clash at these grid points. -/
theorem text_pair_c61_2_s1_c61_2_s2_0 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g61_2_s1 Text.g61_2_s2 a0) =
    .found [[0, 0, 0]] := by decide

/-- Text, a0: čl. 61 st. 2 sentence 1 and čl. 61 st. 3 sentence 1 both apply and clash at these grid points. -/
theorem text_pair_c61_2_s1_c61_3_s1_0 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g61_2_s1 Text.g61_3_s1 a0) =
    .found [[10000000, 0, 0]] := by decide

/-- Text, a0: čl. 61 st. 2 sentence 1 and čl. 61 st. 4 sentence 1 never clash where both apply, for any value. -/
theorem text_pair_c61_2_s1_c61_4_s1_0 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g61_2_s1 Text.g61_4_s1 a0) = .none := by decide

/-- Text, a0: čl. 61 st. 2 sentence 1 and čl. 61 st. 4 sentence 2 never clash where both apply, for any value. -/
theorem text_pair_c61_2_s1_c61_4_s2_0 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g61_2_s1 Text.g61_4_s2 a0) = .none := by decide

/-- Text, a0: čl. 61 st. 2 sentence 2 and čl. 61 st. 3 sentence 1 never clash where both apply, for any value. -/
theorem text_pair_c61_2_s2_c61_3_s1_0 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g61_2_s2 Text.g61_3_s1 a0) = .none := by decide

/-- Text, a0: čl. 61 st. 2 sentence 2 and čl. 61 st. 4 sentence 1 never clash where both apply, for any value. -/
theorem text_pair_c61_2_s2_c61_4_s1_0 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g61_2_s2 Text.g61_4_s1 a0) = .none := by decide

/-- Text, a0: čl. 61 st. 2 sentence 2 and čl. 61 st. 4 sentence 2 never clash where both apply, for any value. -/
theorem text_pair_c61_2_s2_c61_4_s2_0 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g61_2_s2 Text.g61_4_s2 a0) = .none := by decide

/-- Text, a0: čl. 61 st. 3 sentence 1 and čl. 61 st. 4 sentence 1 never clash where both apply, for any value. -/
theorem text_pair_c61_3_s1_c61_4_s1_0 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g61_3_s1 Text.g61_4_s1 a0) = .none := by decide

/-- Text, a0: čl. 61 st. 3 sentence 1 and čl. 61 st. 4 sentence 2 never clash where both apply, for any value. -/
theorem text_pair_c61_3_s1_c61_4_s2_0 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g61_3_s1 Text.g61_4_s2 a0) = .none := by decide

/-- Text, a0: čl. 61 st. 4 sentence 1 and čl. 61 st. 4 sentence 2 never clash where both apply, for any value. -/
theorem text_pair_c61_4_s1_c61_4_s2_0 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g61_4_s1 Text.g61_4_s2 a0) = .none := by decide

/-- Text, a1: čl. 61 st. 2 sentence 1 and čl. 61 st. 2 sentence 2 never clash where both apply, for any value. -/
theorem text_pair_c61_2_s1_c61_2_s2_1 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g61_2_s1 Text.g61_2_s2 a1) = .none := by decide

/-- Text, a1: čl. 61 st. 2 sentence 1 and čl. 61 st. 3 sentence 1 never clash where both apply, for any value. -/
theorem text_pair_c61_2_s1_c61_3_s1_1 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g61_2_s1 Text.g61_3_s1 a1) = .none := by decide

/-- Text, a1: čl. 61 st. 2 sentence 1 and čl. 61 st. 4 sentence 1 never clash where both apply, for any value. -/
theorem text_pair_c61_2_s1_c61_4_s1_1 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g61_2_s1 Text.g61_4_s1 a1) = .none := by decide

/-- Text, a1: čl. 61 st. 2 sentence 1 and čl. 61 st. 4 sentence 2 never clash where both apply, for any value. -/
theorem text_pair_c61_2_s1_c61_4_s2_1 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g61_2_s1 Text.g61_4_s2 a1) = .none := by decide

/-- Text, a1: čl. 61 st. 2 sentence 2 and čl. 61 st. 3 sentence 1 never clash where both apply, for any value. -/
theorem text_pair_c61_2_s2_c61_3_s1_1 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g61_2_s2 Text.g61_3_s1 a1) = .none := by decide

/-- Text, a1: čl. 61 st. 2 sentence 2 and čl. 61 st. 4 sentence 1 never clash where both apply, for any value. -/
theorem text_pair_c61_2_s2_c61_4_s1_1 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g61_2_s2 Text.g61_4_s1 a1) = .none := by decide

/-- Text, a1: čl. 61 st. 2 sentence 2 and čl. 61 st. 4 sentence 2 never clash where both apply, for any value. -/
theorem text_pair_c61_2_s2_c61_4_s2_1 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g61_2_s2 Text.g61_4_s2 a1) = .none := by decide

/-- Text, a1: čl. 61 st. 3 sentence 1 and čl. 61 st. 4 sentence 1 never clash where both apply, for any value. -/
theorem text_pair_c61_3_s1_c61_4_s1_1 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g61_3_s1 Text.g61_4_s1 a1) = .none := by decide

/-- Text, a1: čl. 61 st. 3 sentence 1 and čl. 61 st. 4 sentence 2 never clash where both apply, for any value. -/
theorem text_pair_c61_3_s1_c61_4_s2_1 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g61_3_s1 Text.g61_4_s2 a1) = .none := by decide

/-- Text, a1: čl. 61 st. 4 sentence 1 and čl. 61 st. 4 sentence 2 never clash where both apply, for any value. -/
theorem text_pair_c61_4_s1_c61_4_s2_1 : checkGaps (probe Text.measures []) (pairCond Text.measures Text.g61_4_s1 Text.g61_4_s2 a1) = .none := by decide

theorem text_reach_c61_2_s1 : Text.g61_2_s1.Holds a0 (Logic.vecFun [0, 0, 0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g61_2_s1.cond a0) = .found [[0, 0, 0]] by decide)
    (List.Mem.head _)

theorem text_reach_c61_2_s2 : Text.g61_2_s2.Holds a0 (Logic.vecFun [0, 0, 0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g61_2_s2.cond a0) = .found [[0, 0, 0]] by decide)
    (List.Mem.head _)

theorem text_reach_c61_3_s1 : Text.g61_3_s1.Holds a0 (Logic.vecFun [10000000, 0, 0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g61_3_s1.cond a0) = .found [[10000000, 0, 0]] by decide)
    (List.Mem.head _)

theorem text_reach_c61_4_s1 : Text.g61_4_s1.Holds a1 (Logic.vecFun [0, 0, 0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g61_4_s1.cond a1) = .found [[0, 0, 0]] by decide)
    (List.Mem.head _)

theorem text_reach_c61_4_s2 : Text.g61_4_s2.Holds a1 (Logic.vecFun [0, 0, 0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g61_4_s2.cond a1) = .found [[0, 0, 0]] by decide)
    (List.Mem.head _)

/-- Noexc, a0: čl. 61 st. 2 sentence 1 and čl. 61 st. 2 sentence 2 both apply and clash at these grid points. -/
theorem noexc_pair_c61_2_s1_c61_2_s2_0 : checkGaps (probe Noexc.measures []) (pairCond Noexc.measures Noexc.g61_2_s1 Noexc.g61_2_s2 a0) =
    .found [[0, 0, 0]] := by decide

/-- Noexc, a0: čl. 61 st. 2 sentence 1 and čl. 61 st. 3 sentence 1 both apply and clash at these grid points. -/
theorem noexc_pair_c61_2_s1_c61_3_s1_0 : checkGaps (probe Noexc.measures []) (pairCond Noexc.measures Noexc.g61_2_s1 Noexc.g61_3_s1 a0) =
    .found [[10000000, 0, 0]] := by decide

/-- Noexc, a0: čl. 61 st. 2 sentence 1 and čl. 61 st. 4 sentence 1 never clash where both apply, for any value. -/
theorem noexc_pair_c61_2_s1_c61_4_s1_0 : checkGaps (probe Noexc.measures []) (pairCond Noexc.measures Noexc.g61_2_s1 Noexc.g61_4_s1 a0) = .none := by decide

/-- Noexc, a0: čl. 61 st. 2 sentence 1 and čl. 61 st. 4 sentence 2 never clash where both apply, for any value. -/
theorem noexc_pair_c61_2_s1_c61_4_s2_0 : checkGaps (probe Noexc.measures []) (pairCond Noexc.measures Noexc.g61_2_s1 Noexc.g61_4_s2 a0) = .none := by decide

/-- Noexc, a0: čl. 61 st. 2 sentence 2 and čl. 61 st. 3 sentence 1 never clash where both apply, for any value. -/
theorem noexc_pair_c61_2_s2_c61_3_s1_0 : checkGaps (probe Noexc.measures []) (pairCond Noexc.measures Noexc.g61_2_s2 Noexc.g61_3_s1 a0) = .none := by decide

/-- Noexc, a0: čl. 61 st. 2 sentence 2 and čl. 61 st. 4 sentence 1 never clash where both apply, for any value. -/
theorem noexc_pair_c61_2_s2_c61_4_s1_0 : checkGaps (probe Noexc.measures []) (pairCond Noexc.measures Noexc.g61_2_s2 Noexc.g61_4_s1 a0) = .none := by decide

/-- Noexc, a0: čl. 61 st. 2 sentence 2 and čl. 61 st. 4 sentence 2 never clash where both apply, for any value. -/
theorem noexc_pair_c61_2_s2_c61_4_s2_0 : checkGaps (probe Noexc.measures []) (pairCond Noexc.measures Noexc.g61_2_s2 Noexc.g61_4_s2 a0) = .none := by decide

/-- Noexc, a0: čl. 61 st. 3 sentence 1 and čl. 61 st. 4 sentence 1 never clash where both apply, for any value. -/
theorem noexc_pair_c61_3_s1_c61_4_s1_0 : checkGaps (probe Noexc.measures []) (pairCond Noexc.measures Noexc.g61_3_s1 Noexc.g61_4_s1 a0) = .none := by decide

/-- Noexc, a0: čl. 61 st. 3 sentence 1 and čl. 61 st. 4 sentence 2 never clash where both apply, for any value. -/
theorem noexc_pair_c61_3_s1_c61_4_s2_0 : checkGaps (probe Noexc.measures []) (pairCond Noexc.measures Noexc.g61_3_s1 Noexc.g61_4_s2 a0) = .none := by decide

/-- Noexc, a0: čl. 61 st. 4 sentence 1 and čl. 61 st. 4 sentence 2 never clash where both apply, for any value. -/
theorem noexc_pair_c61_4_s1_c61_4_s2_0 : checkGaps (probe Noexc.measures []) (pairCond Noexc.measures Noexc.g61_4_s1 Noexc.g61_4_s2 a0) = .none := by decide

/-- Noexc, a1: čl. 61 st. 2 sentence 1 and čl. 61 st. 2 sentence 2 never clash where both apply, for any value. -/
theorem noexc_pair_c61_2_s1_c61_2_s2_1 : checkGaps (probe Noexc.measures []) (pairCond Noexc.measures Noexc.g61_2_s1 Noexc.g61_2_s2 a1) = .none := by decide

/-- Noexc, a1: čl. 61 st. 2 sentence 1 and čl. 61 st. 3 sentence 1 never clash where both apply, for any value. -/
theorem noexc_pair_c61_2_s1_c61_3_s1_1 : checkGaps (probe Noexc.measures []) (pairCond Noexc.measures Noexc.g61_2_s1 Noexc.g61_3_s1 a1) = .none := by decide

/-- Noexc, a1: čl. 61 st. 2 sentence 1 and čl. 61 st. 4 sentence 1 never clash where both apply, for any value. -/
theorem noexc_pair_c61_2_s1_c61_4_s1_1 : checkGaps (probe Noexc.measures []) (pairCond Noexc.measures Noexc.g61_2_s1 Noexc.g61_4_s1 a1) = .none := by decide

/-- Noexc, a1: čl. 61 st. 2 sentence 1 and čl. 61 st. 4 sentence 2 never clash where both apply, for any value. -/
theorem noexc_pair_c61_2_s1_c61_4_s2_1 : checkGaps (probe Noexc.measures []) (pairCond Noexc.measures Noexc.g61_2_s1 Noexc.g61_4_s2 a1) = .none := by decide

/-- Noexc, a1: čl. 61 st. 2 sentence 2 and čl. 61 st. 3 sentence 1 never clash where both apply, for any value. -/
theorem noexc_pair_c61_2_s2_c61_3_s1_1 : checkGaps (probe Noexc.measures []) (pairCond Noexc.measures Noexc.g61_2_s2 Noexc.g61_3_s1 a1) = .none := by decide

/-- Noexc, a1: čl. 61 st. 2 sentence 2 and čl. 61 st. 4 sentence 1 never clash where both apply, for any value. -/
theorem noexc_pair_c61_2_s2_c61_4_s1_1 : checkGaps (probe Noexc.measures []) (pairCond Noexc.measures Noexc.g61_2_s2 Noexc.g61_4_s1 a1) = .none := by decide

/-- Noexc, a1: čl. 61 st. 2 sentence 2 and čl. 61 st. 4 sentence 2 never clash where both apply, for any value. -/
theorem noexc_pair_c61_2_s2_c61_4_s2_1 : checkGaps (probe Noexc.measures []) (pairCond Noexc.measures Noexc.g61_2_s2 Noexc.g61_4_s2 a1) = .none := by decide

/-- Noexc, a1: čl. 61 st. 3 sentence 1 and čl. 61 st. 4 sentence 1 never clash where both apply, for any value. -/
theorem noexc_pair_c61_3_s1_c61_4_s1_1 : checkGaps (probe Noexc.measures []) (pairCond Noexc.measures Noexc.g61_3_s1 Noexc.g61_4_s1 a1) = .none := by decide

/-- Noexc, a1: čl. 61 st. 3 sentence 1 and čl. 61 st. 4 sentence 2 never clash where both apply, for any value. -/
theorem noexc_pair_c61_3_s1_c61_4_s2_1 : checkGaps (probe Noexc.measures []) (pairCond Noexc.measures Noexc.g61_3_s1 Noexc.g61_4_s2 a1) = .none := by decide

/-- Noexc, a1: čl. 61 st. 4 sentence 1 and čl. 61 st. 4 sentence 2 both apply and clash at these grid points. -/
theorem noexc_pair_c61_4_s1_c61_4_s2_1 : checkGaps (probe Noexc.measures []) (pairCond Noexc.measures Noexc.g61_4_s1 Noexc.g61_4_s2 a1) =
    .found [[0, 0, 0]] := by decide

theorem noexc_reach_c61_2_s1 : Noexc.g61_2_s1.Holds a0 (Logic.vecFun [0, 0, 0]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g61_2_s1.cond a0) = .found [[0, 0, 0]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c61_2_s2 : Noexc.g61_2_s2.Holds a0 (Logic.vecFun [0, 0, 0]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g61_2_s2.cond a0) = .found [[0, 0, 0]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c61_3_s1 : Noexc.g61_3_s1.Holds a0 (Logic.vecFun [10000000, 0, 0]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g61_3_s1.cond a0) = .found [[10000000, 0, 0]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c61_4_s1 : Noexc.g61_4_s1.Holds a1 (Logic.vecFun [0, 0, 0]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g61_4_s1.cond a1) = .found [[0, 0, 0]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c61_4_s2 : Noexc.g61_4_s2.Holds a1 (Logic.vecFun [0, 0, 0]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g61_4_s2.cond a1) = .found [[0, 0, 0]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A guarantee a contracting authority requires in a procurement: its kind (čl. 61 st. 1: for the seriousness of the tender, or for the performance of the contract), the value of the procurement, the estimated value of the contract and the value of the contract, each in fening. The conduct is the amount of the guarantee required, in fening (0: none required). -/
structure Guarantee where
  /-- vrsta garancije -/
  kind : GuaranteeKind
  /-- vrijednost nabavke, in fening -/
  value : Nat
  /-- procijenjena vrijednost ugovora, in fening -/
  estContract : Nat
  /-- vrijednost ugovora, in fening -/
  contract : Nat
  deriving DecidableEq, Repr

/-- The measures of a `Guarantee`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Guarantee where
  measures := Text.measures
  read s i := if i = 0 then s.value else if i = 1 then s.estContract else s.contract
  build x := ⟨.ozbiljnost, x 0, x 1, x 2⟩
  read_build x i hi := by
    have : i = 0 ∨ i = 1 ∨ i = 2 := by simp [Text.measures] at hi; omega
    rcases this with rfl | rfl | rfl <;> rfl

/-- The features of a `Guarantee`. -/
def feat (s : Guarantee) : Features := ⟨s.kind⟩

/-- čl. 61 st. 2 sentence 1, a permission with no exception written elsewhere. -/
abbrev n_c61_2_s1 : Norm Guarantee Nat :=
  fsnorm reading feat (src "čl. 61 st. 2 sentence 1") Text.c61_2_s1 []

/-- čl. 61 st. 2 sentence 2, a duty with no exception written elsewhere. -/
abbrev n_c61_2_s2 : Norm Guarantee Nat :=
  fsnorm reading feat (src "čl. 61 st. 2 sentence 2") Text.c61_2_s2 []

/-- čl. 61 st. 3 sentence 1, a duty with no exception written elsewhere. -/
abbrev n_c61_3_s1 : Norm Guarantee Nat :=
  fsnorm reading feat (src "čl. 61 st. 3 sentence 1") Text.c61_3_s1 []

/-- čl. 61 st. 4 sentence 1, a permission with no exception written elsewhere, limited by čl. 61 st. 4 sentence 2 (it allows at most 10% of vrijednost ugovora (⌊x·1/10⌋ fening)). -/
abbrev n_c61_4_s1 : Norm Guarantee Nat :=
  fsnorm reading feat (src "čl. 61 st. 4 sentence 1") Text.c61_4_s1 []

/-- čl. 61 st. 4 sentence 2, a duty with no exception written elsewhere. -/
abbrev n_c61_4_s2 : Norm Guarantee Nat :=
  fsnorm reading feat (src "čl. 61 st. 4 sentence 2") Text.c61_4_s2 []

theorem collide_c61_2_s1_c61_2_s2 : Collide n_c61_2_s1 n_c61_2_s2 ⟨.ozbiljnost, 0, 0, 0⟩ :=
  (fscollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 61 st. 2 sentence 2 is strictly narrower than čl. 61 st. 2 sentence 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c61_2_s1_c61_2_s2 : Settled n_c61_2_s2 n_c61_2_s1 :=
  settled_specialis_within_act rfl rfl rfl
    (fsmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.ozbiljnost, 10000000, 0, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c61_2_s1_c61_2_s2 : ¬ GenuineConflict n_c61_2_s1 n_c61_2_s2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c61_2_s1_c61_2_s2)

theorem collide_c61_2_s1_c61_3_s1 : Collide n_c61_2_s1 n_c61_3_s1 ⟨.ozbiljnost, 10000000, 0, 0⟩ :=
  (fscollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 61 st. 3 sentence 1 is strictly narrower than čl. 61 st. 2 sentence 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c61_2_s1_c61_3_s1 : Settled n_c61_3_s1 n_c61_2_s1 :=
  settled_specialis_within_act rfl rfl rfl
    (fsmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.ozbiljnost, 0, 0, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c61_2_s1_c61_3_s1 : ¬ GenuineConflict n_c61_2_s1 n_c61_3_s1 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c61_2_s1_c61_3_s1)

/-- Without the exceptions and limits čl. 61 st. 4 sentence 1 and čl. 61 st. 4 sentence 2 collide (noexc, same_conditions); with them they
never do, for any feature assignment and value. -/
theorem apart_c61_4_s1_c61_4_s2 : ∀ s, ¬ Collide n_c61_4_s1 n_c61_4_s2 s :=
  fsapart_of_none (limit := defaultLimit) assignments (by decide)

end BihLaw.Discovery.Zjn61
