import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0473, cross-check (MH-612)

Second formalization, written without reading `BihLaw.Findings.Bih0473` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**Law.** Zakon o porezu na dobit (Službene novine Federacije BiH 15/16, 15/20):

* čl. 22 st. 1: "Sva otpisana potraživanja iz čl. 16. i 17. ovog zakona koja su bila iskazana kao porezno priznat
  rashod, a koja se kasnije naplate ili za koja povjerilac povuče tužbu ili prijedlog za izvršenje ili prijavu u
  stečajnu ili likvidacijsku masu, ulaze u poreznu osnovicu poreznog obveznika."
* čl. 16 st. 1: financial institutions deduct impairments of balance-sheet receivables and provisions for expected
  credit losses on off-balance items made under the accounting rules and classified by the supervisors' rules at
  credit-risk level 3.
* čl. 2 st. 2 tač. e: "finansijske institucije" includes banks, insurers, leasing and microcredit companies, ….

*Reading.* St. 1 is written for every taxpayer and every receivable "iz čl. 16" (the financial institutions'
level-3 impairments) or "iz čl. 17" that was a tax-deductible expense and has been written off ("otpisana"); its
conditions are joined by 'i' (written off, of čl. 16 or 17, deducted) and its triggers by 'ili' (collected later,
or the creditor withdraws the lawsuit, the enforcement motion or the claim lodged in bankruptcy or liquidation).
The law has no exception for a deduction that still meets čl. 16. Duty: the amount enters the tax base.

**Bylaw.** Pravilnik o primjeni Zakona o porezu na dobit (Službene novine Federacije BiH 88/16, 11/17, 96/17,
94/19, 87/20, 33/22, 36/24, 84/24, 101/24, 43/25, 75/25, 39/26), čl. 37 st. 2: "Ukoliko financijske institucije
povuku tužbu ili prijedlog za izvršenje ili prijavu u stečajnu ili likvidacijsku masu, a ispravke vrijednosti ili
rezerviranja za gubitke po izvanbilansnim stavovima su smatrani porezno priznatim rashodom u prethodnom razdoblju,
porezni obveznik neće uvećati poreznu osnovicu za te rashode ukoliko ti rashodi ispunjavaju uslove iz člana 16.
Zakona. U suprotnom, … uvećat će poreznu osnovicu."

*Reading.* First sentence: a financial institution, a withdrawal (lawsuit, motion or claim), the impairment or
provision deducted in an earlier period, and the expense still meeting čl. 16: the base is not increased. It does
not exclude written-off receivables. The second sentence agrees with the law (control below).

**Priority.** A law and its implementing bylaw of the Federation (law čl. 60 st. 1); neither text yields to the
other. Different ranks: genuine (`unsettled_of_rank_ne`); the law prevails, the bylaw is unlawful where it collides.

**Conduct.** Whether the taxpayer includes the deducted amount in its tax base for the period of the withdrawal.
-/

namespace BihLaw.Findings.Bih0473CrossCheck

open BihLaw

/-- A taxpayer, one receivable whose value adjustment was deducted, and what happened to it. -/
structure Situation where
  /-- the taxpayer is a financial institution (law čl. 2 st. 2 tač. e) -/
  financialInstitution : Bool
  /-- the impairment / provision is one of law čl. 16 (level 3) -/
  ofArt16 : Bool
  /-- the value adjustment is one of law čl. 17 -/
  ofArt17 : Bool
  /-- it was shown as a tax-deductible expense in an earlier period ("iskazana kao porezno priznat rashod") -/
  deductedEarlier : Bool
  /-- the receivable has been written off ("otpisana potraživanja") -/
  writtenOff : Bool
  /-- the receivable is collected later -/
  collectedLater : Bool
  /-- the creditor withdraws the lawsuit, the enforcement motion or the claim in bankruptcy or liquidation -/
  withdraws : Bool
  /-- the expense still meets the conditions of law čl. 16 (bylaw čl. 37 st. 2) -/
  stillMeetsArt16 : Bool
  deriving Repr, DecidableEq

structure Conduct where
  /-- the deducted amount is included in the tax base -/
  includesInBase : Bool
  deriving Repr, DecidableEq

def zakon (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o porezu na dobit",
    gazette := "Službene novine Federacije BiH 15/16, 15/20", article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dobit",
    gazette := "Službene novine Federacije BiH 88/16, 11/17, 96/17, 94/19, 87/20, 33/22, 36/24, 84/24, 101/24, 43/25, 75/25, 39/26", article }

/-- Law čl. 22 st. 1: "Sva otpisana potraživanja iz čl. 16. i 17. ovog zakona koja su bila iskazana kao porezno
priznat rashod, a koja se kasnije naplate ili za koja povjerilac povuče tužbu ili prijedlog za izvršenje ili prijavu
u stečajnu ili likvidacijsku masu, ulaze u poreznu osnovicu". Conditions: written off, of čl. 16 or 17, deducted,
and collected later or withdrawn. Duty: include in the base. -/
def lawInclude : Norm Situation Conduct :=
  { source := zakon "čl. 22 st. 1",
    scope := fun s => s.writtenOff = true ∧ (s.ofArt16 = true ∨ s.ofArt17 = true) ∧ s.deductedEarlier = true ∧
      (s.collectedLater = true ∨ s.withdraws = true),
    deontic := .duty fun _ c => c.includesInBase = true }

/-- Bylaw čl. 37 st. 2, first sentence: "Ukoliko financijske institucije povuku tužbu ili prijedlog za izvršenje
ili prijavu u stečajnu ili likvidacijsku masu, a ispravke vrijednosti ili rezerviranja … su smatrani porezno
priznatim rashodom u prethodnom razdoblju, porezni obveznik neće uvećati poreznu osnovicu za te rashode ukoliko ti
rashodi ispunjavaju uslove iz člana 16. Zakona." Conditions: financial institution, withdrawal, deducted earlier,
still meeting čl. 16 (the expense is one of čl. 16). Duty: do not include. -/
def bylawExclude : Norm Situation Conduct :=
  { source := pravilnik "čl. 37 st. 2",
    scope := fun s => s.financialInstitution = true ∧ s.withdraws = true ∧ s.deductedEarlier = true ∧
      s.ofArt16 = true ∧ s.stillMeetsArt16 = true,
    deontic := .duty fun _ c => c.includesInBase = false }

/-- Bylaw čl. 37 st. 2, second sentence: "U suprotnom, ukoliko ti rashodi ne ispunjavaju uslove iz člana 16.
Zakona uvećat će poreznu osnovicu." (control: agrees with the law). -/
def bylawIncludeOtherwise : Norm Situation Conduct :=
  { source := pravilnik "čl. 37 st. 2",
    scope := fun s => s.financialInstitution = true ∧ s.withdraws = true ∧ s.deductedEarlier = true ∧
      s.stillMeetsArt16 = false,
    deontic := .duty fun _ c => c.includesInBase = true }

/-- A bank withdraws its enforcement motion on a written-off loan whose level-3 impairment it deducted earlier and
which still meets čl. 16. -/
def witness : Situation :=
  { financialInstitution := true, ofArt16 := true, ofArt17 := false, deductedEarlier := true, writtenOff := true,
    collectedLater := false, withdraws := true, stillMeetsArt16 := true }

theorem clash (s : Situation) : Deontic.Clash lawInclude.deontic bylawExclude.deontic s := by
  intro c ⟨h1, h2⟩
  exact Bool.noConfusion (h1.symm.trans h2)

theorem unsettled : ¬ Settled lawInclude bylawExclude ∧ ¬ Settled bylawExclude lawInclude :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The witness: a bank (a financial institution of law čl. 2 st. 2 tač. e) wrote off a loan whose level-3
impairment it had deducted under čl. 16 in an earlier period, and withdraws its enforcement motion; the impairment
still meets čl. 16. Law čl. 22 st. 1 puts the amount into the tax base; bylaw čl. 37 st. 2 says the taxpayer shall
not increase the base. No conduct does both; law against bylaw, no yielding clause: genuine. -/
theorem conflict : GenuineConflict lawInclude bylawExclude :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl, rfl, Or.inr rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl⟩, clash witness⟩,
    unsettled⟩

/-- Control: where the expense no longer meets čl. 16, the bylaw's second sentence agrees with the law. -/
theorem no_collision_otherwise (s : Situation) :
    ¬ Collide lawInclude bylawIncludeOtherwise s := by
  intro ⟨_, _, h⟩
  exact h ⟨true⟩ ⟨rfl, rfl⟩

/-- Control: without a write-off the law's st. 1 does not reach the case; no collision. -/
theorem no_collision_not_written_off :
    ¬ Collide lawInclude bylawExclude { witness with writtenOff := false } := by
  intro ⟨⟨⟨h, _⟩, _⟩, _⟩
  exact absurd h (by decide)

end BihLaw.Findings.Bih0473CrossCheck
