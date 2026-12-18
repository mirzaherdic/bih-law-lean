import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0478: a dividend paid within two years after the last year of an investment incentive, out of profit that was taxed in full: the incentive kept (FBiH Zakon o porezu na dobit čl. 36 st. 2, 4 and 6 tač. a) vs the incentive lost (Pravilnik o primjeni Zakona o porezu na dobit čl. 95 st. 1)

Zakon o porezu na dobit (FBiH; Službene novine Federacije BiH 15/16, 15/20; the Tax Administration's unofficial
consolidation; 15/20 changed čl. 16, 18, 19 and 49 only, so čl. 36 is the 15/16 text, in force since the eighth day
after its publication, čl. 62) and the Federal Minister of Finance's Pravilnik o primjeni Zakona o porezu na dobit
(Službene novine Federacije BiH 88/16, 11/17, 96/17, 94/19, 87/20, 33/22, 36/24, 84/24, 101/24, 43/25, 75/25, 39/26;
the Tax Administration's consolidation of 3 June 2026, corrected after a comparison with 88/16 and the eleven amending
rulebooks), adopted under čl. 60 st. 1 and čl. 36 st. 9 of the law. Čl. 95 st. 1 is the 88/16 text (read in MH-567: the
amending acts' instructions name čl. 1, 4, 12, 36, 41, 42, 47, 55, 57, 61, 62, 91, 93–95, 99, 101–119 and 121, and the
only one that names čl. 95, 75/25 čl. 7, adds st. 2 after st. 1 and leaves st. 1 alone; 11/17, a scan, writes čl. 1,
38, 89, 92, 107, 110 and 118 by `meta.json`). St. 2 applies since 75/25 entered into force (30 September 2025, the
consolidation's footnote, dropped from the text and kept in `meta.json`). Formalized in MH-567.

Law čl. 36 st. 2: a taxpayer that invests from own funds in production equipment more than 50 % of the period's profit
has its computed profit tax reduced by 30 % in the year of investment; st. 4: one that invests 20 million KM in five
consecutive years, 4 million in the first, has it reduced by 50 % 'u godinama investiranja'; st. 6: 'Porezni obveznik
iz st. (2) i (4) ovog člana gubi pravo na porezno oslobađanje ukoliko: a) izvrši isplatu dividende tokom i do treće
godine od posljednje godine korištenja poreznog poticaja iz ovog člana iz dobiti koja je oslobođena plaćanja poreza na
dobit; b) u periodu pet godina ne dostigne cenzus za investiranje iz stava (4) ovog člana; c) koristi pravo prijenosa
poreznog gubitka do isteka druge godine nakon posljednje godine korištenja poticaja.'; st. 7: such a taxpayer pays the
difference with default interest; st. 9: the rulebook prescribes the form of the overview of incentives 'kao i
postupak dokazivanja'.
Rulebook čl. 95 st. 1: 'Ukoliko porezni obveznik isplati dividende u bilo kojem obliku, novčanom ili ne, u godini u
kojoj koristi porezni poticaj iz člana 36. st. (2) i (4) Zakona, ili izvrši isplatu dividende neovisno o obliku isplate, a
do prije dvije (2) prethodne godine je koristio porezni poticaj iz člana 36. st. (2) i (4) Zakona, gubi pravo na porezni
poticaj, te je dužan obračunati i uplatiti porez na dobit zajedno s pripadajućom zateznom kamatom na način kao da nije
koristio porezni poticaj. Ukoliko porezni obveznik koristi poticaj za porezno razdoblje u 2016. godini, ne može
isplaćivati dividendu do 31. 12. 2018. ili gubi pravo na porezni poticaj.'; st. 2 (75/25): 'Ne primjenjuje se član 36.
stav (6) tačka a) Zakona kod isplate dividende iz akumulirane, neraspoređene dobiti iz prethodnih perioda, koji prethode
periodu korištenja poreznih poticaja iz člana 36. st. (2) i (4) Zakona.'

Modelling choices.
* Situation: a taxpayer that met the conditions of law čl. 36 st. 2 or 4 and used the reduction, with the first and
  last calendar year of use; whether, and in which year, it pays a dividend; whether that dividend is paid out of the
  profit the incentive exempted, or out of accumulated profit of periods before the incentive (per the distribution
  decision); whether it missed the census of st. 4 within five years; whether it carried a tax loss forward before the
  end of the second year after the last year of use. Conduct: whether the taxpayer keeps the reduction (does not pay the
  difference of st. 7).
* Law čl. 36 st. 2 and 4 grant the reduction: a permission to keep it. The three grounds of st. 6 are `Exception`s,
  each with its own source. Tač. a is read as written: a dividend paid during the years of use or up to the third year
  after the last, **and** out of the exempted profit.
* Rulebook čl. 95 st. 1 is a duty: the taxpayer loses the incentive and must pay the tax as if it had not used it. Its
  window: a dividend in a year of use, or in one of the two years after the last ('do prije dvije (2) prethodne
  godine'), read inclusive as the sentence on 2016 shows (an incentive for 2016, no dividend until 31.12.2018). It has
  no condition on the profit the dividend is paid from. St. 2 is an `Exception` (dividends out of profit of periods
  before the incentive).
* The windows (the law's 'do treće godine', the rulebook's two years) are not part of the claim; the witness's dividend
  is in both. Tač. b is avoided by a witness under st. 4 that reached the census, so no reading of tač. b for a
  taxpayer under st. 2 is needed.
* Bylaw against law, neither yields: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih0478

/-- A taxpayer that used the investment incentive of law čl. 36 st. 2 or 4, and a dividend it pays. -/
structure Case where
  /-- The taxpayer met the conditions of law čl. 36 st. 2 or 4 and used the reduction. -/
  usedIncentive : Bool
  /-- The first calendar year in which it used the reduction. -/
  firstYear : Nat
  /-- The last calendar year in which it used the reduction ('posljednja godina korištenja'). -/
  lastYear : Nat
  /-- It pays a dividend. -/
  dividendPaid : Bool
  /-- The calendar year in which the dividend is paid. -/
  dividendYear : Nat
  /-- The dividend is paid out of the profit the incentive exempted from profit tax (law čl. 36 st. 6 tač. a). -/
  fromExemptProfit : Bool
  /-- The dividend is paid out of accumulated, undistributed profit of periods before the incentive (rulebook čl. 95
  st. 2). -/
  fromProfitBeforeIncentive : Bool
  /-- Within five years the taxpayer did not reach the census of law čl. 36 st. 4 (st. 6 tač. b). -/
  censusMissed : Bool
  /-- It carried a tax loss forward before the end of the second year after the last year of use (st. 6 tač. c). -/
  lossCarriedForward : Bool
  deriving Repr

/-- What the taxpayer does about the reduction it used. -/
structure Conduct where
  /-- It keeps the reduction (does not compute and pay the difference with interest). -/
  keepsReduction : Bool
  deriving DecidableEq, Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o porezu na dobit",
    gazette := "Službene novine Federacije BiH 15/16, 15/20", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dobit",
    gazette := "Službene novine Federacije BiH 88/16, 11/17, 96/17, 94/19, 87/20, 33/22, 36/24, 84/24, 101/24, 43/25, 75/25, 39/26",
    article }

/-- Law čl. 36 st. 6 tač. a: "izvrši isplatu dividende tokom i do treće godine od posljednje godine korištenja poreznog
poticaja iz ovog člana iz dobiti koja je oslobođena plaćanja poreza na dobit;" -/
def lossByExemptDividend : Exception Case :=
  { source := lawSrc "čl. 36 st. 6 tač. a"
    holds := fun c => c.dividendPaid = true ∧ c.firstYear ≤ c.dividendYear ∧ c.dividendYear ≤ c.lastYear + 3 ∧
      c.fromExemptProfit = true }

/-- Law čl. 36 st. 6 tač. b: "u periodu pet godina ne dostigne cenzus za investiranje iz stava (4) ovog člana;" -/
def lossByCensus : Exception Case :=
  { source := lawSrc "čl. 36 st. 6 tač. b"
    holds := fun c => c.censusMissed = true }

/-- Law čl. 36 st. 6 tač. c: "koristi pravo prijenosa poreznog gubitka do isteka druge godine nakon posljednje godine
korištenja poticaja." -/
def lossByCarryForward : Exception Case :=
  { source := lawSrc "čl. 36 st. 6 tač. c"
    holds := fun c => c.lossCarriedForward = true }

/-- Law čl. 36 st. 2: "Poreznom obvezniku koji izvrši investiranje iz vlastitih sredstava u proizvodnu opremu u
vrijednosti više od 50% ostvarene dobiti tekućeg poreznog perioda, umanjuje se obaveza obračunatog porez na dobit za 30%
iznosa u godini investiranja."; st. 4: "… umanjuje se obaveza obračunatog porez na dobit za 50% iznosa u godinama
investiranja."

Conditions encoded: the conditions of st. 2 or 4 met and the reduction used. Exceptions: the three grounds of st. 6.
Allowed: keeping the reduction. -/
def keepsIncentive : Norm Case Conduct :=
  { source := lawSrc "čl. 36 st. 2 i 4"
    scope := fun c => c.usedIncentive = true
    exceptions := [lossByExemptDividend, lossByCensus, lossByCarryForward]
    deontic := .permission fun _ k => k.keepsReduction = true }

/-- Rulebook čl. 95 st. 2 (75/25): "Ne primjenjuje se član 36. stav (6) tačka a) Zakona kod isplate dividende iz
akumulirane, neraspoređene dobiti iz prethodnih perioda, koji prethode periodu korištenja poreznih poticaja iz člana 36.
st. (2) i (4) Zakona." -/
def priorProfit : Exception Case :=
  { source := rulebookSrc "čl. 95 st. 2"
    holds := fun c => c.fromProfitBeforeIncentive = true }

/-- Rulebook čl. 95 st. 1: "Ukoliko porezni obveznik isplati dividende u bilo kojem obliku, novčanom ili ne, u godini
u kojoj koristi porezni poticaj iz člana 36. st. (2) i (4) Zakona, ili izvrši isplatu dividende neovisno o obliku
isplate, a do prije dvije (2) prethodne godine je koristio porezni poticaj iz člana 36. st. (2) i (4) Zakona, gubi
pravo na porezni poticaj, te je dužan obračunati i uplatiti porez na dobit zajedno s pripadajućom zateznom kamatom na
način kao da nije koristio porezni poticaj."

Conditions encoded: the incentive used; a dividend paid in a year of use or in one of the two years after the last.
Exception: st. 2. Compliant: the reduction is not kept. -/
def losesIncentive : Norm Case Conduct :=
  { source := rulebookSrc "čl. 95 st. 1"
    scope := fun c => c.usedIncentive = true ∧ c.dividendPaid = true ∧ c.firstYear ≤ c.dividendYear ∧
      c.dividendYear ≤ c.lastYear + 2
    exceptions := [priorProfit]
    deontic := .duty fun _ k => k.keepsReduction = false }

/-- Witness: the 50 % reduction of st. 4 used for 2019–2023 (census reached), 2024 taxed in full, and in 2025 a dividend
paid out of the 2024 profit only. -/
def witness : Case :=
  { usedIncentive := true, firstYear := 2019, lastYear := 2023, dividendPaid := true, dividendYear := 2025,
    fromExemptProfit := false, fromProfitBeforeIncentive := false, censusMissed := false,
    lossCarriedForward := false }

theorem keeps_applies : keepsIncentive.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp only [keepsIncentive, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl
  · intro ⟨_, _, _, h⟩; exact Bool.noConfusion h
  · intro h; exact Bool.noConfusion h
  · intro h; exact Bool.noConfusion h

theorem loses_applies : losesIncentive.applies witness := by
  refine ⟨⟨rfl, rfl, by decide, by decide⟩, ?_⟩
  intro e he
  simp only [losesIncentive, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  intro h; exact Bool.noConfusion h

theorem collide : Collide keepsIncentive losesIncentive witness :=
  ⟨keeps_applies, loses_applies, ⟨⟨true⟩, rfl, fun h => Bool.noConfusion h⟩⟩

/-- The witness in words: an FBiH manufacturer invests 4 million KM in 2019 and 20 million KM in all by 2023 in plant
and equipment from its own funds, and uses the 50 % reduction of law čl. 36 st. 4 for 2019–2023. It uses no incentive
for 2024 and pays profit tax on its 2024 profit in full, and carries no tax loss forward. In 2025 its assembly
distributes a dividend out of the 2024 profit only, as the decision states. Under law čl. 36 st. 6 tač. a it loses the
reduction only for a dividend out of the exempted profit, which this is not, so it keeps it. Under rulebook čl. 95 st. 1
a dividend paid in 2025, two years after it last used the incentive, forfeits it, and the taxpayer must pay the tax for
2019–2023 as if it had not used it, with default interest; st. 2 does not help, as the profit distributed is not of a
period before the incentive. The rulebook forbids what the law allows. It is a bylaw of the law and neither yields, so no
reconciling rule decides (*lex superior* names the law). -/
theorem conflict : GenuineConflict keepsIncentive losesIncentive :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: a dividend paid out of the exempted profit within the windows is a ground of loss under the law too; the
law's permission is defeated and nothing collides. -/
theorem no_collision_if_from_exempt_profit (c : Case) (hd : c.dividendPaid = true)
    (hf : c.firstYear ≤ c.dividendYear) (hl : c.dividendYear ≤ c.lastYear + 3) (he : c.fromExemptProfit = true) :
    ¬ Collide keepsIncentive losesIncentive c :=
  not_collide_of_defeated_left ⟨lossByExemptDividend, by simp [keepsIncentive], hd, hf, hl, he⟩

/-- Control: since 75/25, a dividend out of accumulated profit of periods before the incentive is outside the
rulebook's paragraph (st. 2); nothing collides. -/
theorem no_collision_if_prior_profit (c : Case) (h : c.fromProfitBeforeIncentive = true) :
    ¬ Collide keepsIncentive losesIncentive c :=
  not_collide_of_defeated_right ⟨priorProfit, by simp [losesIncentive], h⟩

/-- Control: a dividend paid more than two years after the last year of use is outside the rulebook's window. -/
theorem no_collision_after_window (c : Case) (h : c.lastYear + 2 < c.dividendYear) :
    ¬ Collide keepsIncentive losesIncentive c := by
  intro ⟨_, ⟨⟨_, _, _, hle⟩, _⟩, _⟩
  omega

end BihLaw.Findings.Bih0478
