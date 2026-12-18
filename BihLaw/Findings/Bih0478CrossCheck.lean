import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0478, cross-check (MH-576)

Second formalization, written without reading `BihLaw.Findings.Bih0478` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-576 and the texts in
`corpus/fbih/zakon-o-porezu-na-dobit/` (the Tax Administration's unofficial consolidation of 15/16 and 15/20)
and `corpus/fbih/pravilnik-o-primjeni-zakona-o-porezu-na-dobit/` (its unofficial consolidation to 39/26).

**The texts.**

* Zakon o porezu na dobit čl. 36 st. 1: "Porezni obveznik ima pravo na umanjenje plaćanja poreza na dobit na osnovu
  investiranja u skladu sa uvjetima propisanim u ovom članu." St. 2 (investment from own funds in production
  equipment above 50 % of the period's profit: 30 % less tax) and st. 4 (20 million KM in five years: 50 % less).
  St. 6: "Porezni obveznik iz st. (2) i (4) ovog člana gubi pravo na porezno oslobađanje ukoliko: a) izvrši isplatu
  dividende tokom i do treće godine od posljednje godine korištenja poreznog poticaja iz ovog člana iz dobiti koja
  je oslobođena plaćanja poreza na dobit; b) u periodu pet godina ne dostigne cenzus za investiranje iz stava (4)
  ovog člana; c) koristi pravo prijenosa poreznog gubitka do isteka druge godine nakon posljednje godine korištenja
  poticaja." St. 7: only the taxpayer "iz stava (6)" must pay the difference with interest.
* Pravilnik o primjeni Zakona o porezu na dobit čl. 95 st. 1: "Ukoliko porezni obveznik isplati dividende u bilo
  kojem obliku, novčanom ili ne, u godini u kojoj koristi porezni poticaj iz člana 36. st. (2) i (4) Zakona, ili
  izvrši isplatu dividende neovisno o obliku isplate, a do prije dvije (2) prethodne godine je koristio porezni
  poticaj iz člana 36. st. (2) i (4) Zakona, gubi pravo na porezni poticaj, te je dužan obračunati i uplatiti porez
  na dobit zajedno s pripadajućom zateznom kamatom na način kao da nije koristio porezni poticaj." Its second
  sentence: incentive for 2016, no dividend "do 31. 12. 2018." St. 2: "Ne primjenjuje se član 36. stav (6) tačka
  a) Zakona kod isplate dividende iz akumulirane, neraspoređene dobiti iz prethodnih perioda, koji prethode periodu
  korištenja poreznih poticaja …".

**Reading.** The law's right (st. 1) is lost only on the grounds of st. 6, and only that taxpayer must pay the
difference (st. 7): read *a contrario*, a taxpayer who used the incentive and meets none of them may keep the
reduction (the permission). The Pravilnik's st. 1 withdraws the incentive for a dividend paid, from any profit, in
the year of use or within two years after the last use (the duty to pay the tax as if no incentive had been used);
"do prije dvije (2) prethodne godine" is read as "in one of the two years before the year of payment", as its own
second sentence counts (2016 → 31.12.2018). St. 2 is an exception for dividends from profit of periods before the
incentive.

**The witness.** A company used the incentive of čl. 36 st. 2 for 2022 only, paid full tax on its 2023 profit and
in 2024 pays a dividend out of the 2023 profit; it carries no loss forward. The dividend is not from exempted profit
(the law keeps the incentive) and not from profit before the incentive (Pravilnik st. 2 does not save it), and it is
paid two years after the last use (the Pravilnik withdraws the incentive).
-/

namespace BihLaw.Findings.Bih0478CrossCheck

open BihLaw

/-- A taxpayer that used the investment incentive, and a dividend it pays. -/
structure Situation where
  /-- a profit taxpayer that used the incentive of čl. 36 st. 2 or 4, its conditions met -/
  usedIncentive : Bool
  /-- it pays a dividend, in any form -/
  dividendPaid : Bool
  /-- the year of payment minus the last year the incentive was used -/
  yearsAfterLastUse : Nat
  /-- the dividend is paid out of profit exempted by the incentive -/
  fromExemptProfit : Bool
  /-- the dividend is paid out of accumulated profit of periods before the incentive -/
  fromPreIncentiveProfit : Bool
  /-- čl. 36 st. 6 tač. b holds (the census of st. 4 not reached in five years) -/
  missedCensus : Bool
  /-- čl. 36 st. 6 tač. c holds (a tax loss carried forward within the period) -/
  lossCarriedForward : Bool

/-- What the taxpayer does. -/
structure Conduct where
  /-- computes and pays the tax as if no incentive had been used, with interest -/
  paysBack : Bool

def zpd (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o porezu na dobit",
    gazette := "Službene novine Federacije BiH 15/16, 15/20", article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dobit",
    gazette := "Službene novine Federacije BiH 88/16, 11/17, 96/17, 94/19, 87/20, 33/22, 36/24, 84/24, 101/24, 43/25, 75/25, 39/26",
    article }

/-- čl. 36 st. 6 tač. a: a dividend "tokom i do treće godine od posljednje godine korištenja … iz dobiti koja je
oslobođena plaćanja poreza na dobit". -/
def lawDividendGround (s : Situation) : Prop :=
  s.dividendPaid = true ∧ s.yearsAfterLastUse ≤ 3 ∧ s.fromExemptProfit = true

/-- Zakon o porezu na dobit čl. 36 st. 1, 2, 4 with st. 6 and 7, read *a contrario*: the taxpayer that used the
incentive and meets none of the grounds of st. 6 keeps the reduction. -/
def lawKeeps : Permission Situation Conduct :=
  { source := zpd "čl. 36 st. 6 tač. a"
    applies := fun s => s.usedIncentive = true ∧ ¬ lawDividendGround s ∧ s.missedCensus = false ∧
      s.lossCarriedForward = false
    allows := fun _ c => c.paysBack = false }

/-- Pravilnik čl. 95 st. 2: "Ne primjenjuje se član 36. stav (6) tačka a) Zakona kod isplate dividende iz
akumulirane, neraspoređene dobiti iz prethodnih perioda, koji prethode periodu korištenja poreznih poticaja". -/
def preIncentiveProfit : Exception Situation :=
  { source := pravilnik "čl. 95 st. 2", holds := fun s => s.fromPreIncentiveProfit = true }

/-- Pravilnik čl. 95 st. 1: a dividend "u godini u kojoj koristi porezni poticaj", or one paid when "do prije dvije
(2) prethodne godine je koristio porezni poticaj": the taxpayer "gubi pravo na porezni poticaj, te je dužan
obračunati i uplatiti porez na dobit … kao da nije koristio porezni poticaj". Conditions: the incentive used; a
dividend in any form, from any profit; paid within two years after the last use. Exception: st. 2. -/
def bylawPaysBack : Norm Situation Conduct :=
  { source := pravilnik "čl. 95 st. 1"
    scope := fun s => s.usedIncentive = true ∧ s.dividendPaid = true ∧ s.yearsAfterLastUse ≤ 2
    exceptions := [preIncentiveProfit]
    deontic := .duty fun _ c => c.paysBack = true }

def a : Norm Situation Conduct := lawKeeps.toNorm

/-- Incentive for 2022; dividend in 2024 out of the fully taxed 2023 profit. -/
def witness : Situation :=
  { usedIncentive := true, dividendPaid := true, yearsAfterLastUse := 2, fromExemptProfit := false,
    fromPreIncentiveProfit := false, missedCensus := false, lossCarriedForward := false }

theorem collide : Collide a bylawPaysBack witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, ?_, rfl, rfl⟩, ⟨⟨rfl, rfl, by decide⟩, ?_⟩,
    ⟨false⟩, rfl, fun h => Bool.noConfusion h⟩
  · intro ⟨_, _, h⟩
    exact Bool.noConfusion h
  · intro e he
    cases he with
    | head => exact fun h => Bool.noConfusion h
    | tail _ h => cases h

theorem rank_ne : a.source.rank ≠ bylawPaysBack.source.rank := by decide

/-- In the witness the law lets the company keep the 2022 reduction and the Pravilnik makes it pay the tax back;
a bylaw against its law, neither yielding: no reconciling rule decides it. -/
theorem conflict : GenuineConflict a bylawPaysBack :=
  ⟨witness, collide, unsettled_of_rank_ne rank_ne (fun h => h) (fun h => h)⟩

/-- A dividend out of exempted profit within the law's window: the law withdraws the incentive too, and the
law's permission does not govern. -/
theorem agree_of_exempt (s : Situation) (h : lawDividendGround s) : ¬ Collide a bylawPaysBack s :=
  fun ⟨⟨⟨_, hn, _⟩, _⟩, _⟩ => hn h

end BihLaw.Findings.Bih0478CrossCheck
