import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-0493, cross-check (MH-603)

Second formalization, written without reading `BihLaw.Findings.Bih0493` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**Law.** Zakon o porezu na dohodak (Službeni glasnik Republike Srpske 60/15 … 114/25):

* čl. 8 st. 4 tač. 10 (unchanged since 60/15): "Porez na dohodak ostvaren po drugom osnovu ne plaća se na: … 10)
  konačnu isplatu životnog osiguranja, osim iznosa uplaćene premije životnog osiguranja do 1.200 KM godišnje".
* čl. 10 st. 1 (as 105/19 čl. 2 worded it): the taxpayer may deduct from the base "iznos uplaćene premije životnog
  osiguranja … do 1.200 KM godišnje". St. 2: through the tax card monthly, or by a refund request yearly.
* čl. 51: "ostali dohodak" is every receipt not of čl. 3 tač. 1–6 "ukoliko nije oslobođen u skladu sa ovim
  zakonom"; taxed at 13 % (čl. 4 st. 3). So the part of the payout the exemption leaves out is taxed.
* čl. 2 st. 4: "Poreska oslobađanja i olakšice mogu se uvoditi samo ovim zakonom."

Reading of tač. 10: the exemption leaves out the premiums paid, up to 1.200 KM for each year, whatever happened to the
deduction of čl. 10 st. 1; the words name no condition about the deduction.

**Bylaw.** Правилник о поступку, начину обрачуна и остваривања права на ослобађање и права на одбитак од пореске
основице пореза на доходак (Službeni glasnik Republike Srpske 68/18, 6/20, 17/22), made under the law's čl. 10 st. 12
(the minister prescribes "postupak, način obračuna i ostvarivanja prava … na oslobađanje iz člana 8"). Čl. 14 tač. 9:
"Порез на доходак остварен по другом основу не плаћа се на: … 9) коначну исплату животног осигурања, осим износа
уплаћене премије животног осигурања за који је претходно остварено умањење пореске основице по истом основу". So
only the premiums actually deducted are left out of the exemption.

**Conduct.** The part of the payout, attributed to one year's premiums, on which the taxpayer pays income tax.

Ranks differ and neither yields; the delegation of čl. 10 st. 12 is about procedure, and čl. 2 st. 4 reserves
exemptions to the law: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih0493CrossCheck

open BihLaw BihLaw.Patterns

/-- The final payout of a life insurance to an RS taxpayer, looked at for one year of premiums. -/
structure Situation where
  /-- a taxpayer of the RS income tax (law čl. 6) -/
  taxpayer : Bool
  /-- the receipt is the final payout of a life insurance (law čl. 8 st. 4 tač. 10; Pravilnik čl. 14 tač. 9) -/
  finalLifePayout : Bool
  /-- the life-insurance premiums paid in the year -/
  premiumsPaid : Qty .fening
  /-- the part of those premiums for which the deduction of law čl. 10 st. 1 was used -/
  premiumsDeducted : Qty .fening
  deriving Repr, DecidableEq

structure Conduct where
  /-- the part of the payout, for that year's premiums, on which income tax is paid -/
  taxedPart : Qty .fening
  deriving Repr, DecidableEq

def zakon (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o porezu na dohodak",
    gazette := "Službeni glasnik Republike Srpske 60/15, 5/16, 66/18, 105/19, 123/20, 49/21, 119/21, 56/22, 112/23, 110/24, 114/25",
    article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о поступку, начину обрачуна и остваривања права на ослобађање и права на одбитак од пореске основице пореза на доходак",
    gazette := "Službeni glasnik Republike Srpske 68/18, 6/20, 17/22", article }

/-- The premiums the law leaves out of the exemption: those paid, up to 1.200,00 KM for the year. -/
def lawTaxed (s : Situation) : Nat := min s.premiumsPaid.val (km 1200).val

/-- Law čl. 8 st. 4 tač. 10 with čl. 51: the final payout is exempt "osim iznosa uplaćene premije životnog
osiguranja do 1.200 KM godišnje", and that amount is taxed as other income. Duty: pay tax on exactly the premiums paid
up to 1.200,00 KM for the year. -/
def lawDuty : Norm Situation Conduct :=
  { source := zakon "čl. 8 st. 4 tač. 10",
    scope := fun s => s.taxpayer = true ∧ s.finalLifePayout = true,
    deontic := .duty fun s c => c.taxedPart.val = lawTaxed s }

/-- Pravilnik čl. 14 tač. 9: the final payout is exempt "осим износа уплаћене премије животног осигурања за који је
претходно остварено умањење пореске основице по истом основу". Permission: pay tax only on the premiums deducted. -/
def bylawPermission : Norm Situation Conduct :=
  { source := pravilnik "čl. 14 tač. 9",
    scope := fun s => s.taxpayer = true ∧ s.finalLifePayout = true,
    deontic := .permission fun s c => c.taxedPart = s.premiumsDeducted }

/-- An RS resident receives the final payout of a life insurance; in one year of the policy she paid 1.000,00 KM of
premiums and never claimed the deduction of čl. 10 st. 1. -/
def witness : Situation :=
  { taxpayer := true, finalLifePayout := true, premiumsPaid := km 1000, premiumsDeducted := km 0 }

theorem law_applies : lawDuty.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩

theorem bylaw_applies : bylawPermission.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩

theorem clash : Deontic.Clash bylawPermission.deontic lawDuty.deontic witness :=
  ⟨⟨km 0⟩, rfl, by decide⟩

theorem unsettled : ¬ Settled bylawPermission lawDuty ∧ ¬ Settled lawDuty bylawPermission :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The witness: the law leaves the year's 1.000,00 KM of premiums (under the 1.200,00 KM cap) out of the exemption,
so tax is due on it; the rulebook leaves out only premiums deducted, none here, so it exempts the whole payout.
Bylaw against its law, neither yielding: genuine. -/
theorem conflict : GenuineConflict bylawPermission lawDuty :=
  ⟨witness, ⟨bylaw_applies, law_applies, clash⟩, unsettled⟩

/-- Control: where the whole year's premiums (at most 1.200,00 KM) were deducted, the two agree. -/
theorem deducted_no_clash :
    ¬ Deontic.Clash bylawPermission.deontic lawDuty.deontic
      { witness with premiumsDeducted := km 1000 } := by
  intro ⟨c, hp, hd⟩
  apply hd
  have hp' : c.taxedPart = km 1000 := hp
  show c.taxedPart.val = lawTaxed _
  rw [hp']
  decide

/-- Control: premiums of 2.000,00 KM of which the capped 1.200,00 KM were deducted: both tax 1.200,00 KM. -/
theorem capped_no_clash :
    ¬ Deontic.Clash bylawPermission.deontic lawDuty.deontic
      { witness with premiumsPaid := km 2000, premiumsDeducted := km 1200 } := by
  intro ⟨c, hp, hd⟩
  apply hd
  have hp' : c.taxedPart = km 1200 := hp
  show c.taxedPart.val = lawTaxed _
  rw [hp']
  decide

end BihLaw.Findings.Bih0493CrossCheck
