import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0472, cross-check (MH-609)

Second formalization, written without reading `BihLaw.Findings.Bih0472` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**Law.** Zakon o porezu na dobit (Službene novine Federacije BiH 15/16, 15/20):

* čl. 22 st. 1: "Sva otpisana potraživanja iz čl. 16. i 17. ovog zakona koja su bila iskazana kao porezno
  priznat rashod, a koja se kasnije naplate ili za koja povjerilac povuče tužbu ili prijedlog za izvršenje ili
  prijavu u stečajnu ili likvidacijsku masu, ulaze u poreznu osnovicu poreznog obveznika." No exception for
  write-offs that still meet čl. 17.
* čl. 17 st. 1: write-offs are recognised if (a) the receivable was in revenue in the previous period and is
  unpaid 12 months after it fell due, or (b) it was sued, enforced or claimed in liquidation or bankruptcy.

**Bylaw.** Pravilnik o primjeni Zakona o porezu na dobit (Službene novine Federacije BiH 88/16, 11/17, 96/17,
94/19, 87/20, 33/22, 36/24, 84/24, 101/24, 43/25, 75/25, 39/26), čl. 39 st. 2: "Ukoliko porezni obveznik povuče
tužbu ili prijedlog za izvršenje ili prijavu u stečajnu ili likvidacijsku masu, a rashodi na ime ispravke
potraživanja ili otpisa potraživanja su smatrani porezno priznatim rashodom u prethodnom razdoblju, porezni
obveznik će uvećati poreznu osnovicu za te rashode, osim u slučaju da ti rashodi ispunjavaju uslove iz člana
17. Zakona." The 'osim' lets the taxpayer leave the write-off out of the base when it still meets čl. 17;
financial institutions have their own article (bylaw čl. 37), so the witness is not one.

**Re-deduction.** One might say the law's addition is offset by a new deduction under čl. 17. Čl. 17
recognises an expense booked for an impairment or write-off; in the year of the withdrawal no new expense is
booked (the write-off was booked earlier), so nothing offsets the addition.

**The conduct.** Whether the taxpayer adds the earlier write-off to the tax base.
-/

namespace BihLaw.Findings.Bih0472CrossCheck

open BihLaw

/-- A creditor's withdrawal of its lawsuit for a receivable it wrote off earlier. -/
structure Situation where
  /-- an FBiH profit taxpayer, not a financial institution (law čl. 17 st. 3; bylaw čl. 37) -/
  taxpayerNotFinancialInstitution : Bool
  /-- the receivable was written off and the write-off was a tax-recognised expense in an earlier period
  (law čl. 22 st. 1; bylaw čl. 39 st. 2) -/
  writtenOffRecognised : Bool
  /-- the creditor withdraws the lawsuit, enforcement motion or bankruptcy or liquidation claim -/
  withdraws : Bool
  /-- the write-off still meets law čl. 17 (here st. 1 tač. a: in revenue in the previous period, unpaid
  12 months after it fell due; no simultaneous debt to the debtor) -/
  stillMeetsArt17 : Bool
  deriving Repr, DecidableEq

/-- Whether the earlier write-off is added to the tax base. -/
structure Conduct where
  addsToBase : Bool
  deriving Repr, DecidableEq

def zpd (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o porezu na dobit",
    gazette := "Službene novine Federacije BiH 15/16, 15/20", article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dobit",
    gazette := "Službene novine Federacije BiH 88/16, 11/17, 96/17, 94/19, 87/20, 33/22, 36/24, 84/24, 101/24, 43/25, 75/25, 39/26",
    article }

/-- Law čl. 22 st. 1: "Sva otpisana potraživanja … koja su bila iskazana kao porezno priznat rashod, a … za
koja povjerilac povuče tužbu ili prijedlog za izvršenje ili prijavu u stečajnu ili likvidacijsku masu, ulaze u
poreznu osnovicu". Conditions: a taxpayer, a recognised write-off, the withdrawal. Compliant: adding it. -/
def lawAdd : Norm Situation Conduct :=
  { source := zpd "čl. 22 st. 1",
    scope := fun s => s.taxpayerNotFinancialInstitution = true ∧ s.writtenOffRecognised = true ∧
      s.withdraws = true,
    deontic := .duty fun _ c => c.addsToBase = true }

/-- Bylaw čl. 39 st. 2, its 'osim': "porezni obveznik će uvećati poreznu osnovicu za te rashode, osim u
slučaju da ti rashodi ispunjavaju uslove iz člana 17. Zakona". Conditions: a taxpayer, a recognised write-off,
the withdrawal, the write-off still meets čl. 17. Allows: not adding it. -/
def bylawMayKeepOut : Norm Situation Conduct :=
  { source := pravilnik "čl. 39 st. 2",
    scope := fun s => s.taxpayerNotFinancialInstitution = true ∧ s.writtenOffRecognised = true ∧
      s.withdraws = true ∧ s.stillMeetsArt17 = true,
    deontic := .permission fun _ c => c.addsToBase = false }

/-- The witness: a company invoiced goods in 2023 (booked as revenue), due 1 March 2023; it sued, wrote the
receivable off in 2023 and deducted it. In 2025 it withdraws the lawsuit; the receivable is still unpaid, more
than 12 months after it fell due, and the company owes the debtor nothing, so the write-off meets čl. 17 st. 1
tač. a. -/
def witness : Situation :=
  { taxpayerNotFinancialInstitution := true, writtenOffRecognised := true, withdraws := true,
    stillMeetsArt17 := true }

theorem law_applies : lawAdd.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩

theorem bylaw_applies : bylawMayKeepOut.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩

theorem clash : Deontic.Clash lawAdd.deontic bylawMayKeepOut.deontic witness :=
  ⟨⟨false⟩, rfl, by decide⟩

/-- A creditor withdraws its lawsuit for a receivable it wrote off and deducted earlier, which still meets
čl. 17 st. 1 tač. a: the law puts every such write-off back into the base; the bylaw lets the taxpayer leave it
out. A bylaw against its law, neither yielding: genuine. -/
theorem conflict : GenuineConflict lawAdd bylawMayKeepOut :=
  ⟨witness, ⟨law_applies, bylaw_applies, clash⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0472CrossCheck
