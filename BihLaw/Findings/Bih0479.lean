import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0479: production equipment bought from own funds in one year and put into use the next: the 30 % reduction in the year of purchase allowed (FBiH Zakon o porezu na dobit čl. 36 st. 2 and 3) vs not allowed (Pravilnik o primjeni Zakona o porezu na dobit čl. 88 st. 1 tač. c, a contrario)

Zakon o porezu na dobit (FBiH; Službene novine Federacije BiH 15/16, 15/20; the Tax Administration's unofficial
consolidation; 15/20 changed čl. 16, 18, 19 and 49 only, so čl. 36 is the 15/16 text, in force since the eighth day
after its publication, čl. 62) and the Federal Minister of Finance's Pravilnik o primjeni Zakona o porezu na dobit
(Službene novine Federacije BiH 88/16, 11/17, 96/17, 94/19, 87/20, 33/22, 36/24, 84/24, 101/24, 43/25, 75/25, 39/26;
the Tax Administration's consolidation of 3 June 2026), adopted under čl. 60 st. 1 and čl. 36 st. 9 of the law. Čl. 88
is the 88/16 text (no amending rulebook names it: read in MH-567 and again in MH-595 against the eleven amending acts;
88/16 prints tač. c in its Croatian edition with 'porezne obveze'). Both texts govern since 2016. Formalized in MH-595.

Law čl. 36 st. 1: 'Porezni obveznik ima pravo na umanjenje plaćanja poreza na dobit na osnovu investiranja u skladu sa
uvjetima propisanim u ovom članu.' St. 2: 'Poreznom obvezniku koji izvrši investiranje iz vlastitih sredstava u
proizvodnu opremu u vrijednosti više od 50% ostvarene dobiti tekućeg poreznog perioda, umanjuje se obaveza obračunatog
porez na dobit za 30% iznosa u godini investiranja.' St. 3: 'Pod investiranjem u proizvodnu opremu iz stava (2) ovog
člana podrazumijeva se kupovina stalnih sredstava i to: postrojenja i opreme, uz izuzetak putničkih automobila, koju
obveznik kupuje vlastitim sredstvima u svrhu obavljanja proizvodne djelatnosti.' St. 6: the right is lost on a
dividend, a missed census or a loss carried forward; st. 8: 'Porezni obveznik ima pravo u jednom poreznom periodu
koristiti jedan od navedenih poreznih poticaja iz ovog člana.' St. 9: 'Federalni ministar finansija će Pravilnikom o
primjeni Zakona o porezu na dobit propisati sadržaj i oblik obrasca pregleda nastalih, iskorištenih i neiskorištenih
poreznih poticaja, kao i postupak dokazivanja.'
Rulebook čl. 88 st. 1: 'Obvezniku iz člana 3. Zakona će se umanjiti utvrđena porezna obaveza za 30% ukoliko porezni
obveznik izvrši kupovinu proizvodne opreme u godini za koju se utvrđuje dobit, prema sljedećim kumulativno ispunjenim
uslovima: a) vrijednost proizvodne opreme iznosi više od 50% ostvarene dobiti prije oporezivanja iz poreznog razdoblja
za koje se umanjuje porezna obaveza, b) kupovina opreme se vrši iz vlastitih sredstava c) proizvodna oprema je kupljena
i stavljena u upotrebu u godini za koju se traži umanjenje porezne obaveze.' St. 2: own funds are shown by the cash flow
statement (NPA ≥ NIA + NFA); st. 3: production equipment is plant or equipment the taxpayer uses directly in creating
new value, passenger cars excepted.

Readings the proof rests on.
* Law čl. 36 st. 2 with st. 3 grants a right (st. 1 'ima pravo'): the investment is the purchase ('podrazumijeva se
  kupovina') of plant or equipment from own funds for the purpose of production ('u svrhu obavljanja proizvodne
  djelatnosti'), and the reduction is due 'u godini investiranja', the year of the purchase. 'u svrhu' is the purpose of
  the purchase, not its use within the year: equipment bought for production and put into use in the next January was
  bought for that purpose.
* Rulebook čl. 88 st. 1 is read *a contrario* as a prohibition: the tax is reduced only 'prema sljedećim kumulativno
  ispunjenim uslovima', so where tač. c fails there is no reduction for that year. For equipment bought in one year and
  put into use in another, tač. c fails for every year: not in use in the year of purchase, not bought in the year of
  use (`rulebook_no_year`).
* St. 9 delegates the form of the overview and 'postupak dokazivanja', a procedure of proof; čl. 60 st. 1 procedures for
  using incentives. Tač. c is written as a condition of the reduction, not as a means of proving the purchase or its
  purpose. Whether the delegation could carry it does not matter for the conflict: *lex superior* names the law.
* The law measures the value against 'ostvarene dobiti tekućeg poreznog perioda', the rulebook against 'ostvarene dobiti
  prije oporezivanja'; the witness exceeds half of either (two conditions, both true), so the difference does not
  matter here.

Modelling choices.
* Situation: an FBiH profit taxpayer's purchase of plant or equipment (not a passenger car) for production, from own
  funds; whether its value exceeds half the period's profit on the law's and on the rulebook's measure; the year of
  purchase, the year it is put into use and the year for which the reduction is claimed; whether the right is lost under
  st. 6, or another incentive of čl. 36 is used for that period (st. 8), each an exception of the law's norm. Conduct:
  whether the taxpayer reduces its computed tax by 30 % for the claimed year.
* The rulebook's prohibition is stated only for purchases that meet the law's and its own other conditions (tač. a and
  b), so the model asserts nothing the rulebook does not.
* Bylaw against law, neither yields: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih0479

/-- A purchase of production equipment, and the tax year for which the reduction is claimed. -/
structure Investment where
  /-- Plant or equipment, not a passenger car, bought for production (law čl. 36 st. 3; rulebook čl. 88 st. 3). -/
  productionEquipment : Bool
  /-- Bought from the taxpayer's own funds (law st. 2 and 3; rulebook tač. b with st. 2). -/
  ownFunds : Bool
  /-- Its value exceeds 50 % of the period's profit ('ostvarene dobiti tekućeg poreznog perioda', law st. 2). -/
  overHalfOfProfit : Bool
  /-- Its value exceeds 50 % of the period's profit before tax (rulebook tač. a). -/
  overHalfOfProfitBeforeTax : Bool
  /-- The year it was bought. -/
  purchaseYear : Nat
  /-- The year it was put into use. -/
  useYear : Nat
  /-- The year for which the reduction is claimed. -/
  claimYear : Nat
  /-- The right is lost under law čl. 36 st. 6 (a dividend, a missed census, a loss carried forward). -/
  lostUnderSt6 : Bool
  /-- Another incentive of čl. 36 is used for the claimed period (st. 8). -/
  otherIncentiveThatPeriod : Bool
  deriving Repr

/-- What the taxpayer does in its return for the claimed year. -/
structure Treatment where
  /-- It reduces its computed profit tax by 30 %. -/
  reduces : Bool
  deriving DecidableEq, Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o porezu na dobit",
    gazette := "Službene novine Federacije BiH 15/16, 15/20", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dobit",
    gazette := "Službene novine Federacije BiH 88/16, 11/17, 96/17, 94/19, 87/20, 33/22, 36/24, 84/24, 101/24, 43/25, 75/25, 39/26",
    article }

/-- Law čl. 36 st. 2 and 3 (with st. 1): "Poreznom obvezniku koji izvrši investiranje iz vlastitih sredstava u
proizvodnu opremu u vrijednosti više od 50% ostvarene dobiti tekućeg poreznog perioda, umanjuje se obaveza obračunatog
porez na dobit za 30% iznosa u godini investiranja." / "Pod investiranjem u proizvodnu opremu iz stava (2) ovog člana
podrazumijeva se kupovina stalnih sredstava i to: postrojenja i opreme, uz izuzetak putničkih automobila, koju obveznik
kupuje vlastitim sredstvima u svrhu obavljanja proizvodne djelatnosti."

Conditions encoded: production equipment bought from own funds, value over half the period's profit, the reduction
claimed for the year of purchase. Exceptions: st. 6 ("… gubi pravo na porezno oslobađanje ukoliko: …") and st. 8
("… u jednom poreznom periodu koristiti jedan od navedenih poreznih poticaja iz ovog člana"). Allowed: the 30 %
reduction. -/
def reductionInYearOfInvestment : Norm Investment Treatment :=
  { source := lawSrc "čl. 36 st. 2 and 3"
    scope := fun s => s.productionEquipment = true ∧ s.ownFunds = true ∧ s.overHalfOfProfit = true ∧
      s.claimYear = s.purchaseYear
    exceptions := [{ source := lawSrc "čl. 36 st. 6", holds := fun s => s.lostUnderSt6 = true },
                   { source := lawSrc "čl. 36 st. 8", holds := fun s => s.otherIncentiveThatPeriod = true }]
    deontic := .permission fun _ t => t.reduces = true }

/-- Rulebook čl. 88 st. 1 tač. c (a contrario): "… prema sljedećim kumulativno ispunjenim uslovima: … c) proizvodna
oprema je kupljena i stavljena u upotrebu u godini za koju se traži umanjenje porezne obaveze."

Conditions encoded: production equipment bought from own funds (tač. b) in the claimed year, value over half the
period's profit before tax (tač. a), not put into use in the claimed year (tač. c fails). Compliant: no reduction. -/
def boughtAndInUseThatYear : Norm Investment Treatment :=
  { source := rulebookSrc "čl. 88 st. 1 tač. c (a contrario)"
    scope := fun s => s.productionEquipment = true ∧ s.ownFunds = true ∧ s.overHalfOfProfitBeforeTax = true ∧
      s.claimYear = s.purchaseYear ∧ s.useYear ≠ s.claimYear
    deontic := .duty fun _ t => t.reduces = false }

/-- Witness: a production line bought from own funds in 2025 for 600.000 KM, against a 2025 profit of 1.000.000 KM
before tax, put into use in 2026; the reduction claimed for 2025. -/
def witness : Investment :=
  { productionEquipment := true, ownFunds := true, overHalfOfProfit := true, overHalfOfProfitBeforeTax := true,
    purchaseYear := 2025, useYear := 2026, claimYear := 2025, lostUnderSt6 := false,
    otherIncentiveThatPeriod := false }

theorem law_applies {s : Investment} (h : reductionInYearOfInvestment.scope s) (h6 : s.lostUnderSt6 = false)
    (h8 : s.otherIncentiveThatPeriod = false) : reductionInYearOfInvestment.applies s := by
  refine ⟨h, ?_⟩
  intro e he
  simp only [reductionInYearOfInvestment, List.mem_cons, List.mem_singleton, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · intro h'
    have h'' : s.lostUnderSt6 = true := h'
    rw [h6] at h''; exact Bool.noConfusion h''
  · intro h'
    have h'' : s.otherIncentiveThatPeriod = true := h'
    rw [h8] at h''; exact Bool.noConfusion h''

theorem collide : Collide reductionInYearOfInvestment boughtAndInUseThatYear witness :=
  ⟨law_applies ⟨rfl, rfl, rfl, rfl⟩ rfl rfl,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, by decide⟩,
    ⟨⟨true⟩, rfl, fun h => Bool.noConfusion h⟩⟩

/-- The witness in words: a manufacturer with a 2025 profit of 1.000.000 KM before tax buys from its own funds a
production line for 600.000 KM, delivered and paid in December 2025, and puts it into use in February 2026, after
installation. It pays no dividend, has no census of st. 4 to reach and carries no loss forward, and uses no other incentive
of čl. 36 for 2025. Law čl. 36 st. 2 and 3: the investment, the purchase from own funds of production equipment worth
more than half the period's profit, was made in 2025, so its 2025 tax is reduced by 30 %. Rulebook čl. 88 st. 1: the
reduction is due only if the equipment was bought and put into use in the year claimed; for 2025 it was not in use, so
the manufacturer may not reduce its 2025 tax (nor its 2026 tax: not bought in 2026). The rulebook forbids what the law
allows. It is a bylaw of the law and neither yields, so no reconciling rule decides (*lex superior* names the law). -/
theorem conflict : GenuineConflict reductionInYearOfInvestment boughtAndInUseThatYear :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Under the rulebook, equipment bought in one year and put into use in another gives no year in which tač. c holds:
the reduction is lost altogether, not moved to the year of use. -/
theorem rulebook_no_year (s : Investment) (h : s.purchaseYear ≠ s.useYear) :
    ¬ (s.claimYear = s.purchaseYear ∧ s.claimYear = s.useYear) := by
  intro ⟨h₁, h₂⟩
  exact h (h₁ ▸ h₂)

/-- Control: equipment bought and put into use in the same year is outside the rulebook's prohibition. -/
theorem no_collision_same_year (s : Investment) (h : s.useYear = s.purchaseYear) :
    ¬ Collide reductionInYearOfInvestment boughtAndInUseThatYear s := by
  intro ⟨_, ⟨⟨_, _, _, hc, hu⟩, _⟩, _⟩
  exact hu (h.trans hc.symm)

/-- Control: another incentive of čl. 36 used for the same period removes the law's permission (st. 8). -/
theorem no_collision_other_incentive (s : Investment) (h : s.otherIncentiveThatPeriod = true) :
    ¬ Collide reductionInYearOfInvestment boughtAndInUseThatYear s :=
  not_collide_of_defeated_left ⟨_, List.mem_cons_of_mem _ (List.mem_singleton.mpr rfl), h⟩

/-- Control: a purchase not made from own funds is under neither provision. -/
theorem no_collision_not_own_funds (s : Investment) (h : s.ownFunds = false) :
    ¬ Collide reductionInYearOfInvestment boughtAndInUseThatYear s := by
  intro ⟨⟨⟨_, ho, _, _⟩, _⟩, _⟩
  rw [h] at ho
  exact Bool.noConfusion ho

end BihLaw.Findings.Bih0479
