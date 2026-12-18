import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0479, cross-check (MH-596)

Second formalization, written without reading `BihLaw.Findings.Bih0479` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-596 and the texts in
`corpus/fbih/zakon-o-porezu-na-dobit/` (15/16, 15/20) and
`corpus/fbih/pravilnik-o-primjeni-zakona-o-porezu-na-dobit/` (the Tax Administration's consolidation to 39/26).

**The texts.**

* Zakon o porezu na dobit čl. 36 st. 2: "Poreznom obvezniku koji izvrši investiranje iz vlastitih sredstava u
  proizvodnu opremu u vrijednosti više od 50% ostvarene dobiti tekućeg poreznog perioda, umanjuje se obaveza
  obračunatog porez na dobit za 30% iznosa u godini investiranja."
* čl. 36 st. 3: "Pod investiranjem u proizvodnu opremu iz stava (2) ovog člana podrazumijeva se kupovina stalnih
  sredstava i to: postrojenja i opreme, uz izuzetak putničkih automobila, koju obveznik kupuje vlastitim sredstvima u
  svrhu obavljanja proizvodne djelatnosti." So the year of investment is the year of the purchase; the law asks
  nothing about when the equipment is put into use (only its purpose, production).
* čl. 36 st. 8: one incentive of čl. 36 per tax period; st. 6 takes the right away later (dividends, the census of
  st. 4, loss carry-forward); none of them in the witness. čl. 2 st. 2 tač. i: "dobit" is the total profit before tax.
* Pravilnik čl. 88 st. 1: "Obvezniku iz člana 3. Zakona će se umanjiti utvrđena porezna obaveza za 30% ukoliko
  porezni obveznik izvrši kupovinu proizvodne opreme u godini za koju se utvrđuje dobit, prema sljedećim kumulativno
  ispunjenim uslovima: a) vrijednost proizvodne opreme iznosi više od 50% ostvarene dobiti prije oporezivanja iz
  poreznog razdoblja za koje se umanjuje porezna obaveza, b) kupovina opreme se vrši iz vlastitih sredstava c)
  proizvodna oprema je kupljena i stavljena u upotrebu u godini za koju se traži umanjenje porezne obaveze."
  St. 2 proves own funds by the cash-flow test (NPA ≥ NIA + NFA); st. 3: production equipment is plant or equipment
  "koju porezni obveznik direktno koristi u procesu stvaranja nove vrijednosti … kao sredstvo rada, s izuzetkom
  putničkih automobila".
* The Pravilnik is the Federal Minister's bylaw under the law's čl. 60 st. 1 and čl. 36 st. 9 (the form and "postupak
  dokazivanja"); neither text says which prevails.

**Reading.** čl. 36 st. 2 and 3 are a permission: the taxpayer may reduce the tax of the year of the purchase by 30 %.
čl. 88 st. 1 tač. c is a duty: the reduction may be claimed for a year only if the equipment was both bought and put
into use in it. Equipment bought in one year and put into use in the next meets the law in the year of purchase and
the Pravilnik in no year. The Pravilnik's own-funds test (st. 2) and its definition (st. 3, equipment of the kind used
directly as means of work) are encoded as conditions of the Pravilnik's norm and hold in the witness.

**The witness.** A manufacturing company with a profit before tax of 1.000.000 KM in 2025 buys a production line from
its own funds for 600.000 KM in December 2025 (the cash-flow test met); the line is installed and put into use in
January 2026. It uses no other incentive of čl. 36. The law allows the 30 % reduction for 2025; the Pravilnik does
not (the line was not put into use in 2025), nor for 2026 (not bought then).
-/

namespace BihLaw.Findings.Bih0479CrossCheck

open BihLaw

/-- A purchase of production equipment. Amounts in fening. -/
structure Situation where
  /-- an obveznik poreza na dobit of the Federation (čl. 3) -/
  taxpayer : Bool
  /-- plant or equipment (postrojenja i oprema), a fixed asset -/
  plantOrEquipment : Bool
  /-- a passenger car (the exception of čl. 36 st. 3, Pravilnik čl. 88 st. 3) -/
  passengerCar : Bool
  /-- bought for the purpose of production activity -/
  forProduction : Bool
  /-- of a kind the taxpayer uses directly as means of work in creating new value (Pravilnik čl. 88 st. 3) -/
  directMeansOfWork : Bool
  /-- bought from own funds -/
  ownFunds : Bool
  /-- the Pravilnik's cash-flow test NPA ≥ NIA + NFA holds (čl. 88 st. 2) -/
  cashFlowTest : Bool
  /-- uses no other incentive of čl. 36 in the period (čl. 36 st. 8) -/
  onlyThisIncentive : Bool
  /-- purchase value of the equipment -/
  value : Nat
  /-- profit before tax of the year of purchase -/
  profit : Nat
  /-- year of purchase -/
  purchaseYear : Nat
  /-- year the equipment is put into use -/
  useYear : Nat

/-- What the taxpayer claims. -/
structure Conduct where
  /-- claims the 30 % reduction -/
  claims : Bool
  /-- for this tax year -/
  year : Nat

def zpd (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o porezu na dobit",
    gazette := "Službene novine Federacije BiH 15/16, 15/20", article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dobit",
    gazette := "Službene novine Federacije BiH 88/16, 11/17, 96/17, 94/19, 87/20, 33/22, 36/24, 84/24, 101/24, 43/25, 75/25, 39/26",
    article }

/-- Zakon o porezu na dobit čl. 36 st. 2 and 3: "Poreznom obvezniku koji izvrši investiranje iz vlastitih sredstava u
proizvodnu opremu u vrijednosti više od 50% ostvarene dobiti tekućeg poreznog perioda, umanjuje se obaveza
obračunatog porez na dobit za 30% iznosa u godini investiranja." / "… kupovina stalnih sredstava i to: postrojenja i
opreme, uz izuzetak putničkih automobila, koju obveznik kupuje vlastitim sredstvima u svrhu obavljanja proizvodne
djelatnosti." With st. 8 (one incentive of čl. 36 per period). "više od 50%" is 2 · value > profit. -/
def lawReduction : Permission Situation Conduct :=
  { source := zpd "čl. 36 st. 2; čl. 36 st. 3"
    applies := fun s => s.taxpayer = true ∧ s.plantOrEquipment = true ∧ s.passengerCar = false ∧
      s.forProduction = true ∧ s.ownFunds = true ∧ s.onlyThisIncentive = true ∧ s.profit < 2 * s.value
    allows := fun s c => c.claims = true ∧ c.year = s.purchaseYear }

/-- Pravilnik čl. 88 st. 1 (with st. 2 and 3): "… ukoliko porezni obveznik izvrši kupovinu proizvodne opreme u godini
za koju se utvrđuje dobit, prema sljedećim kumulativno ispunjenim uslovima: a) vrijednost proizvodne opreme iznosi
više od 50% ostvarene dobiti prije oporezivanja …, b) kupovina opreme se vrši iz vlastitih sredstava c) proizvodna
oprema je kupljena i stavljena u upotrebu u godini za koju se traži umanjenje porezne obaveze." Lawful: claiming the
reduction for a year only if the equipment was bought and put into use in that year. -/
def bylawReduction : Duty Situation Conduct :=
  { source := pravilnik "čl. 88 st. 1 tač. c"
    applies := fun s => s.taxpayer = true ∧ s.plantOrEquipment = true ∧ s.passengerCar = false ∧
      s.directMeansOfWork = true ∧ s.ownFunds = true ∧ s.cashFlowTest = true ∧ s.profit < 2 * s.value
    compliant := fun s c => c.claims = true → c.year = s.purchaseYear ∧ c.year = s.useYear }

def a : Norm Situation Conduct := lawReduction.toNorm
def b : Norm Situation Conduct := bylawReduction.toNorm

/-- A production line bought from own funds in December 2025 for 600.000 KM, against a 2025 profit of
1.000.000 KM, put into use in January 2026. -/
def witness : Situation :=
  { taxpayer := true, plantOrEquipment := true, passengerCar := false, forProduction := true,
    directMeansOfWork := true, ownFunds := true, cashFlowTest := true, onlyThisIncentive := true,
    value := 60000000, profit := 100000000, purchaseYear := 2025, useYear := 2026 }

theorem collision : PermissionConflict lawReduction bylawReduction :=
  ⟨witness, ⟨true, 2025⟩, by simp [lawReduction, witness], by simp [bylawReduction, witness],
    by simp [lawReduction, witness], by simp [bylawReduction, witness]⟩

theorem rank_ne : a.source.rank ≠ b.source.rank := by decide

/-- In the witness the law allows the reduction for 2025, the year of the purchase, and the Pravilnik forbids it
(the line was put into use only in 2026); a bylaw against its law, neither yielding: no reconciling rule decides
it. -/
theorem conflict : GenuineConflict a b := by
  obtain ⟨s, hc⟩ := (permissionConflict_iff _ _).mp collision
  exact ⟨s, hc, unsettled_of_rank_ne rank_ne (fun h => h) (fun h => h)⟩

/-- Nor does the Pravilnik allow it for 2026: the line was not bought then. -/
theorem no_year_under_bylaw : ∀ y, ¬ bylawReduction.compliant witness ⟨true, y⟩ := by
  intro y h
  obtain ⟨h1, h2⟩ := h rfl
  have : (2025 : Nat) = 2026 := h1.symm.trans h2
  exact absurd this (by decide)

end BihLaw.Findings.Bih0479CrossCheck
