import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihZpd23

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-zpd-23.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Zakon o porezu na dohodak čl. 23 st. 1–2 with čl. 5 tač. 10 and čl. 6 tač. 14: whether a winning from a prize game or a game of chance is taxed, by its value and whether it is a quiz prize for knowledge or a winning of a company's advertising prize game in its own products.

* act: Zakon o porezu na dohodak, Službene novine Federacije BiH 10/08, 9/10, 44/11, 7/13, 65/13; jurisdiction `fbih`, rank `law`;
  version: the corpus text (the Tax Administration's unofficial consolidation compared with and corrected to the Government register's texts of 10/08 … 65/13, MH-291; not an official consolidated text).
* situation: A single prize or winning from taking part in a prize game or a game of chance paid to a natural person (čl. 23 st. 1), by its value in fening (the market value for things, services and rights, čl. 23 st. 3), whether it is a prize for knowledge shown in a quiz or a similar competition (čl. 5 tač. 10) and whether it is won in a prize game a company organises for advertising that relates exclusively to its own products (čl. 6 tač. 14).
* measures: pojedinačna vrijednost dobitka (fening; čl. 23 st. 2: "čini svaki pojedinačno ostvareni dobitak čija je vrijednost veća od 100,00 KM").
* feature `kviz` (yes/no): nagrada za pokazano znanje u kvizovima i drugim sličnim takmičenjima (čl. 5 tač. 10) (čl. 5 tač. 10: "osvojene, odnosno dobijene nagrade u novcu, stvarima i/ili pravima za pokazano znanje u kvizovima i drugim sličnim takmičenjima").
* feature `promo` (yes/no): dobitak u nagradnoj igri koju privredno društvo organizuje u propagandne svrhe, isključivo u proizvodima iz vlastitog asortimana (čl. 6 tač. 14) (čl. 6 tač. 14: "dobici ostvareni učešćem u nagradnim igrama koje organizuju privredna društva u propagandne svrhe, a koji se isključivo odnose na proizvod ili paket proizvoda iz vlastitog proizvodnog asortimana").
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* gap domain: every single prize or winning from taking part in prize games and games of chance paid to the winner, whatever its value (čl. 23 st. 1 defines the income of this kind by them) (čl. 23 st. 1: "Dohodak od nagradnih igara i igara na sreću čini vrijednost svake pojedinačne nagrade ili dobitka ostvarenog učešćem u nagradnim igrama i igrama na sreću").
* exception read: čl. 23 st. 2 clause 1 does not apply where kviz = true (čl. 23 st. 1: "osim nagrada i dobitaka iz člana 5. stav (1) tačka 10)"): st. 2 bases 'dobitke iz stava (1)', and st. 1 leaves the quiz prizes of čl. 5 tač. 10 out of that income: the base of st. 2 is read without them
* exception read: čl. 23 st. 2 clause 1 does not apply where promo = true (čl. 23 st. 1: "i člana 6. stav (1) tačka 14) ovog zakona"): st. 1 leaves the advertising prize-game winnings of čl. 6 tač. 14 out of the income st. 2 bases, and st. 2 itself gives such winnings their own base after 'odnosno' (above 1.000,00 KM): its first branch is read for the winnings of other games
* exception read: čl. 23 st. 2 does not apply where kviz = true (čl. 23 st. 1: "osim nagrada i dobitaka iz člana 5. stav (1) tačka 10)"): st. 2 bases 'dobitke iz stava (1)', and st. 1 leaves the quiz prizes of čl. 5 tač. 10 out of that income, also where they are won in an advertising prize game
* reading: One measure, the single value of the winning, in whole fening (prizes are paid in KM and fening; the thresholds 100,00 and 1.000,00 KM are 10.000 and 100.000 fening exactly). For things, services and rights it is their market value when the winning is obtained (čl. 23 st. 3); how that value is assessed is not a question of this schedule.
* reading: The outcome is whether the winning is taxed (it is part of the base of čl. 23 st. 2, taxed at 10% by withholding under čl. 34 st. 1) or not. Three provisions say 'not': čl. 23 st. 1 leaves winnings of at most 100,00 KM out of this income ('osim … dobitaka čija pojedinačna vrijednost ne prelazi iznos od 100,00 KM'), čl. 5 tač. 10 says quiz prizes for knowledge are not income ('ne smatraju dohotkom'), čl. 6 tač. 14 says no tax is paid on advertising prize-game winnings in own products up to 1.000,00 KM ('ne plaća se'). They are one value: the act levies no tax on the winning in each case (not income, or income on which no tax is paid). 'ne prelazi iznos od' is at most (le); 'nije veća od' is at most (le); 'veća od' is above (gt).
* reading: čl. 23 st. 1 removes from the income of this kind 'nagrada i dobitaka iz člana 5. stav (1) tačka 10) i člana 6. stav (1) tačka 14)', and st. 2 bases only 'dobitke iz stava (1) ovog člana'; so the first branch of st. 2 (every winning above 100,00 KM) is read without quiz prizes and without the advertising prize-game winnings, and its second branch, after 'odnosno', is the base of the advertising prize-game winnings (above 1.000,00 KM), again without quiz prizes. These are the `unless` exceptions. Read with them, a winning above 1.000,00 KM in an advertising prize game is based by the second branch only. The noexc variant drops them and shows the collisions they remove.
* reading: čl. 5 tač. 10 names no amount: every quiz prize for knowledge is not income, whatever its value (the rule has no threshold).
* reading: Whether a winning is both a quiz prize and an advertising prize-game winning is left open by the act; both features are searched in every combination.
* reading: čl. 23 st. 2 is one sentence of two rules joined by ', odnosno ': its first clause (every winning above 100,00 KM, cited 'čl. 23 st. 2 clause 1') and the whole paragraph for the second rule (an advertising prize-game winning above 1.000,00 KM, cited 'čl. 23 st. 2', whose words 'Osnovicu za obračun poreza' stand in the first clause and govern both).
* not modelled (unsupported): čl. 23 st. 3, "Ako se dobici sastoje od stvari, usluga i/ili prava, osnovicu poreza čini tržišna vrijednost stvari, usluga i/ili prava u momentu ostvarenja dobitka.": how the value of a winning in kind is measured (its market value): it defines the measure, not an outcome by threshold.
* not modelled (unsupported): čl. 23 st. 4, "Kod utvrđivanja dohotka iz stava (1) ovog člana, rashodi se ne odbijaju.": no deduction of expenses: another question than whether the winning is taxed.
* not modelled (unsupported): čl. 34 st. 1, "plaća se po odbitku primjenom stope 10%, bez prava na umanjenje osnovice za lične odbitke iz člana 24. ovog zakona": the rate and the withholding of the tax on the base: a computed amount (10% of the value), not a threshold outcome.
* not modelled (unsupported): čl. 34 st. 3, "a obustavljeni porez su dužni uplatiti do 15. odnosno posljednjeg dana u mjesecu u kojem je porez obustavljen": the day by which the withheld tax is paid: a date counted in the month of withholding, another measure and outcome (read by hand in the MH-683 record).

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihZpd23

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o porezu na dohodak (Službene novine Federacije BiH 10/08, 9/10, 44/11, 7/13, 65/13). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o porezu na dohodak",
    gazette := "Službene novine Federacije BiH 10/08, 9/10, 44/11, 7/13, 65/13", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- nagrada za pokazano znanje u kvizovima i drugim sličnim takmičenjima (čl. 5 tač. 10) (čl. 5 tač. 10: "osvojene, odnosno dobijene nagrade u novcu, stvarima i/ili pravima za pokazano znanje u kvizovima i drugim sličnim takmičenjima") -/
  kviz : Bool
  /-- dobitak u nagradnoj igri koju privredno društvo organizuje u propagandne svrhe, isključivo u proizvodima iz vlastitog asortimana (čl. 6 tač. 14) (čl. 6 tač. 14: "dobici ostvareni učešćem u nagradnim igrama koje organizuju privredna društva u propagandne svrhe, a koji se isključivo odnose na proizvod ili paket proizvoda iz vlastitog proizvodnog asortimana") -/
  promo : Bool
  deriving DecidableEq, Repr

/-- kviz = false, promo = false -/
def a0 : Features := ⟨false, false⟩
/-- kviz = false, promo = true -/
def a1 : Features := ⟨false, true⟩
/-- kviz = true, promo = false -/
def a2 : Features := ⟨true, false⟩
/-- kviz = true, promo = true -/
def a3 : Features := ⟨true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- whether the winning is taxed as income from prize games and games of chance (enters the base of čl. 23 st. 2) or not (not income, or income on which no tax is paid). -/
inductive Outcome where
  /-- Osnovicu -/
  | osnovica
  /-- ne plaća se -/
  | neOporezuje
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "pojedinačna vrijednost dobitka", unit := "fening" }]

/-- čl. 23 st. 1, its own conditions: "osim nagrada i dobitaka iz člana 5. stav (1) tačka 10) i člana 6. stav (1) tačka 14) ovog zakona i dobitaka čija pojedinačna vrijednost ne prelazi iznos od 100,00 KM." -/
def c23_1 : FRule Features Outcome :=
  ⟨"čl. 23 st. 1", [⟨fun _ => true, (.atom (.cmp 0 .le 10000 "fening"))⟩], Outcome.neOporezuje⟩
def g23_1 : FRule Features Outcome := c23_1
/-- čl. 5 tač. 10, its own conditions: "osvojene, odnosno dobijene nagrade u novcu, stvarima i/ili pravima za pokazano znanje u kvizovima i drugim sličnim takmičenjima" -/
def c5_10 : FRule Features Outcome :=
  ⟨"čl. 5 tač. 10", [⟨fun f => decide (f.kviz = true), .always⟩], Outcome.neOporezuje⟩
def g5_10 : FRule Features Outcome := c5_10
/-- čl. 6 tač. 14, its own conditions: "dobici ostvareni učešćem u nagradnim igrama koje organizuju privredna društva u propagandne svrhe, a koji se isključivo odnose na proizvod ili paket proizvoda iz vlastitog proizvodnog asortimana, ukoliko tržišna vrijednost takvog dobitka nije veća od 1.000,00 KM." -/
def c6_14 : FRule Features Outcome :=
  ⟨"čl. 6 tač. 14", [⟨fun f => decide (f.promo = true), (.atom (.cmp 0 .le 100000 "fening"))⟩], Outcome.neOporezuje⟩
def g6_14 : FRule Features Outcome := c6_14
/-- čl. 23 st. 2 clause 1, its own conditions: "Osnovicu za obračun poreza na dobitke iz stava (1) ovog člana, čini svaki pojedinačno ostvareni dobitak čija je vrijednost veća od 100,00 KM" -/
def c23_2_k1 : FRule Features Outcome :=
  ⟨"čl. 23 st. 2 clause 1", [⟨fun _ => true, (.atom (.cmp 0 .gt 10000 "fening"))⟩], Outcome.osnovica⟩
/-- čl. 23 st. 2 clause 1 as the grid takes it, minus its exceptions (čl. 23 st. 1: "osim nagrada i dobitaka iz člana 5. stav (1) tačka 10)"; čl. 23 st. 1: "i člana 6. stav (1) tačka 14) ovog zakona"). -/
def g23_2_k1 : FRule Features Outcome := c23_2_k1.minus [(fun f => decide (f.kviz = true)), (fun f => decide (f.promo = true))]
/-- čl. 23 st. 2, its own conditions: "Osnovicu za obračun poreza na dobitke iz stava (1) ovog člana, čini svaki pojedinačno ostvareni dobitak čija je vrijednost veća od 100,00 KM, odnosno dobitak ostvaren učešćem u nagradnim igrama u skladu sa članom 6. stav (1) tačka 14) ovog zakona, čija je pojedinačna vrijednost veća od 1.000,00 KM." -/
def c23_2 : FRule Features Outcome :=
  ⟨"čl. 23 st. 2", [⟨fun f => decide (f.promo = true), (.atom (.cmp 0 .gt 100000 "fening"))⟩], Outcome.osnovica⟩
/-- čl. 23 st. 2 as the grid takes it, minus its exceptions (čl. 23 st. 1: "osim nagrada i dobitaka iz člana 5. stav (1) tačka 10)"). -/
def g23_2 : FRule Features Outcome := c23_2.minus [(fun f => decide (f.kviz = true))]

def rules : List (FRule Features Outcome) :=
  [g23_1, g5_10, g6_14, g23_2_k1, g23_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every single prize or winning from taking part in prize games and games of chance paid to the winner, whatever its value (čl. 23 st. 1 defines the income of this kind by them). -/
def domain : Condition := .always

end Text

namespace Noexc

/-! Reading: the provisions as written without the exceptions read from other provisions (`unless`): what each exception reading removes. -/

def measures : List Measure := [{ name := "pojedinačna vrijednost dobitka", unit := "fening" }]

/-- čl. 23 st. 1, its own conditions: "osim nagrada i dobitaka iz člana 5. stav (1) tačka 10) i člana 6. stav (1) tačka 14) ovog zakona i dobitaka čija pojedinačna vrijednost ne prelazi iznos od 100,00 KM." -/
def c23_1 : FRule Features Outcome :=
  ⟨"čl. 23 st. 1", [⟨fun _ => true, (.atom (.cmp 0 .le 10000 "fening"))⟩], Outcome.neOporezuje⟩
def g23_1 : FRule Features Outcome := c23_1
/-- čl. 5 tač. 10, its own conditions: "osvojene, odnosno dobijene nagrade u novcu, stvarima i/ili pravima za pokazano znanje u kvizovima i drugim sličnim takmičenjima" -/
def c5_10 : FRule Features Outcome :=
  ⟨"čl. 5 tač. 10", [⟨fun f => decide (f.kviz = true), .always⟩], Outcome.neOporezuje⟩
def g5_10 : FRule Features Outcome := c5_10
/-- čl. 6 tač. 14, its own conditions: "dobici ostvareni učešćem u nagradnim igrama koje organizuju privredna društva u propagandne svrhe, a koji se isključivo odnose na proizvod ili paket proizvoda iz vlastitog proizvodnog asortimana, ukoliko tržišna vrijednost takvog dobitka nije veća od 1.000,00 KM." -/
def c6_14 : FRule Features Outcome :=
  ⟨"čl. 6 tač. 14", [⟨fun f => decide (f.promo = true), (.atom (.cmp 0 .le 100000 "fening"))⟩], Outcome.neOporezuje⟩
def g6_14 : FRule Features Outcome := c6_14
/-- čl. 23 st. 2 clause 1, its own conditions: "Osnovicu za obračun poreza na dobitke iz stava (1) ovog člana, čini svaki pojedinačno ostvareni dobitak čija je vrijednost veća od 100,00 KM" -/
def c23_2_k1 : FRule Features Outcome :=
  ⟨"čl. 23 st. 2 clause 1", [⟨fun _ => true, (.atom (.cmp 0 .gt 10000 "fening"))⟩], Outcome.osnovica⟩
def g23_2_k1 : FRule Features Outcome := c23_2_k1
/-- čl. 23 st. 2, its own conditions: "Osnovicu za obračun poreza na dobitke iz stava (1) ovog člana, čini svaki pojedinačno ostvareni dobitak čija je vrijednost veća od 100,00 KM, odnosno dobitak ostvaren učešćem u nagradnim igrama u skladu sa članom 6. stav (1) tačka 14) ovog zakona, čija je pojedinačna vrijednost veća od 1.000,00 KM." -/
def c23_2 : FRule Features Outcome :=
  ⟨"čl. 23 st. 2", [⟨fun f => decide (f.promo = true), (.atom (.cmp 0 .gt 100000 "fening"))⟩], Outcome.osnovica⟩
def g23_2 : FRule Features Outcome := c23_2

def rules : List (FRule Features Outcome) :=
  [g23_1, g5_10, g6_14, g23_2_k1, g23_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every single prize or winning from taking part in prize games and games of chance paid to the winner, whatever its value (čl. 23 st. 1 defines the income of this kind by them). -/
def domain : Condition := .always

end Noexc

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

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text, a2: every value of the domain has an outcome. -/
theorem text_gaps_2 : checkGaps (Text.schedule.at a2) Text.domain = .none := by decide

/-- Text, a3: every value of the domain has an outcome. -/
theorem text_gaps_3 : checkGaps (Text.schedule.at a3) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c23_1 : Text.g23_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g23_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c5_10 : Text.g5_10.Holds a2 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g5_10.cond a2) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c6_14 : Text.g6_14.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g6_14.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c23_2_k1 : Text.g23_2_k1.Holds a0 (Logic.vecFun [10001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g23_2_k1.cond a0) = .found [[10001]] by decide)
    (List.Mem.head _)

theorem text_reach_c23_2 : Text.g23_2.Holds a1 (Logic.vecFun [100001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g23_2.cond a1) = .found [[100001]] by decide)
    (List.Mem.head _)

/-- Noexc, a0: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_0 : checkOverlaps (Noexc.schedule.at a0) = .none := by decide

/-- Noexc, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_1 : checkOverlaps (Noexc.schedule.at a1) =
    .found [([10001], "čl. 6 tač. 14", "čl. 23 st. 2 clause 1"),
      ([10001], "čl. 23 st. 2 clause 1", "čl. 6 tač. 14")] := by decide

/-- Noexc, a2: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_2 : checkOverlaps (Noexc.schedule.at a2) =
    .found [([10001], "čl. 5 tač. 10", "čl. 23 st. 2 clause 1"),
      ([10001], "čl. 23 st. 2 clause 1", "čl. 5 tač. 10")] := by decide

/-- Noexc, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_3 : checkOverlaps (Noexc.schedule.at a3) =
    .found [([10001], "čl. 5 tač. 10", "čl. 23 st. 2 clause 1"),
      ([10001], "čl. 6 tač. 14", "čl. 23 st. 2 clause 1"),
      ([10001], "čl. 23 st. 2 clause 1", "čl. 5 tač. 10"),
      ([10001], "čl. 23 st. 2 clause 1", "čl. 6 tač. 14"),
      ([100001], "čl. 5 tač. 10", "čl. 23 st. 2 clause 1"),
      ([100001], "čl. 5 tač. 10", "čl. 23 st. 2"),
      ([100001], "čl. 23 st. 2 clause 1", "čl. 5 tač. 10"),
      ([100001], "čl. 23 st. 2", "čl. 5 tač. 10")] := by decide

/-- Noexc, a0: every value of the domain has an outcome. -/
theorem noexc_gaps_0 : checkGaps (Noexc.schedule.at a0) Noexc.domain = .none := by decide

/-- Noexc, a1: every value of the domain has an outcome. -/
theorem noexc_gaps_1 : checkGaps (Noexc.schedule.at a1) Noexc.domain = .none := by decide

/-- Noexc, a2: every value of the domain has an outcome. -/
theorem noexc_gaps_2 : checkGaps (Noexc.schedule.at a2) Noexc.domain = .none := by decide

/-- Noexc, a3: every value of the domain has an outcome. -/
theorem noexc_gaps_3 : checkGaps (Noexc.schedule.at a3) Noexc.domain = .none := by decide

/-- Noexc: no gap on the domain for any feature assignment. -/
theorem noexc_complete : Noexc.schedule.Complete Noexc.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem noexc_reach_c23_1 : Noexc.g23_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g23_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c5_10 : Noexc.g5_10.Holds a2 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g5_10.cond a2) = .found [[0]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c6_14 : Noexc.g6_14.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g6_14.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c23_2_k1 : Noexc.g23_2_k1.Holds a0 (Logic.vecFun [10001]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g23_2_k1.cond a0) = .found [[10001]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c23_2 : Noexc.g23_2.Holds a1 (Logic.vecFun [100001]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g23_2.cond a1) = .found [[100001]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A single prize or winning from taking part in a prize game or a game of chance paid to a natural person (čl. 23 st. 1), by its value in fening (the market value for things, services and rights, čl. 23 st. 3), whether it is a prize for knowledge shown in a quiz or a similar competition (čl. 5 tač. 10) and whether it is won in a prize game a company organises for advertising that relates exclusively to its own products (čl. 6 tač. 14). -/
structure Winning where
  /-- nagrada za pokazano znanje u kvizovima i drugim sličnim takmičenjima (čl. 5 tač. 10) -/
  kviz : Bool
  /-- dobitak u nagradnoj igri koju privredno društvo organizuje u propagandne svrhe, isključivo u proizvodima iz vlastitog asortimana (čl. 6 tač. 14) -/
  promo : Bool
  /-- pojedinačna vrijednost dobitka, in fening -/
  value : Nat
  deriving DecidableEq, Repr

/-- The measures of a `Winning`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Winning where
  measures := Text.measures
  read s _ := s.value
  build x := ⟨false, false, x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `Winning`. -/
def feat (s : Winning) : Features := ⟨s.kviz, s.promo⟩

/-- čl. 6 tač. 14, a duty with no exception written elsewhere. -/
abbrev n_c6_14 : Norm Winning Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 6 tač. 14") Text.c6_14 []

/-- čl. 23 st. 2 clause 1, a duty with its exceptions čl. 23 st. 1, čl. 23 st. 1. -/
abbrev n_c23_2_k1 : Norm Winning Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 23 st. 2 clause 1") Text.c23_2_k1 [(src "čl. 23 st. 1", fun f => decide (f.kviz = true)), (src "čl. 23 st. 1", fun f => decide (f.promo = true))]

/-- čl. 5 tač. 10, a duty with no exception written elsewhere. -/
abbrev n_c5_10 : Norm Winning Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 5 tač. 10") Text.c5_10 []

/-- čl. 23 st. 2, a duty with its exceptions čl. 23 st. 1. -/
abbrev n_c23_2 : Norm Winning Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 23 st. 2") Text.c23_2 [(src "čl. 23 st. 1", fun f => decide (f.kviz = true))]

/-- Without the exceptions čl. 6 tač. 14 and čl. 23 st. 2 clause 1 collide (noexc, genuine); with them they
never do, for any feature assignment and value. -/
theorem apart_c6_14_c23_2_k1 : ∀ s, ¬ Collide n_c6_14 n_c23_2_k1 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

/-- Without the exceptions čl. 5 tač. 10 and čl. 23 st. 2 clause 1 collide (noexc, genuine); with them they
never do, for any feature assignment and value. -/
theorem apart_c5_10_c23_2_k1 : ∀ s, ¬ Collide n_c5_10 n_c23_2_k1 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

/-- Without the exceptions čl. 5 tač. 10 and čl. 23 st. 2 collide (noexc, genuine); with them they
never do, for any feature assignment and value. -/
theorem apart_c5_10_c23_2 : ∀ s, ¬ Collide n_c5_10 n_c23_2 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

end BihLaw.Discovery.FbihZpd23
