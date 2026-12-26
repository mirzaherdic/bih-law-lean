import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3225: purchase used up to 5 % for taxable supplies: proportional deduction (Zakon o PDV čl. 33 st. 1 and 2) vs none (Pravilnik o primjeni Zakona o PDV čl. 63 st. 4)

Zakon o porezu na dodatu vrijednost (Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25; the
Parliamentary Assembly's unofficial consolidated text of April 2025 in `corpus/`). Pravilnik o primjeni Zakona o porezu
na dodatu vrijednost (Službeni glasnik BiH 93/05 with thirteen amending rulebooks to 45/26 applied in `corpus/`).
Formalized in MH-2213.

What each text says.
* Law čl. 33 st. 1 gives a taxpayer who uses a purchase for supplies with and without a right of deduction the right to
  deduct the proportional part of the input tax; st. 2 and 3 fix that part by turnover, as a percentage of the input tax;
  st. 5 rounds the percentage to a whole number. No paragraph sets a lowest percentage.
* Rulebook čl. 63 st. 4 treats a supply used up to 5 % for taxable purposes as made wholly for untaxed purposes, and for
  those purposes there is no deduction (rulebook čl. 63 st. 2, second sentence; law čl. 32 st. 4 tač. 1).

Clauses that could remove the conflict, and why they do not.
* Law čl. 33 st. 6: without data for the previous year, or for a negligible amount, the Authority determines the
  deductible amount 'na osnovu izjave obveznika'. That says who determines the percentage in one taxpayer's case, not
  that the right is lost. `turnoverPct` is the percentage however determined, and the witness has data for the previous
  year and an amount that is not negligible.
* Law čl. 35 lets the Authority prescribe how the deductible part is calculated for kinds of goods that often serve a
  double purpose. Rulebook čl. 63 st. 4 names no kind of goods and calculates no part; the witness is a service.
* Law čl. 33 st. 4 tač. 1 keeps 'iznos za promet koji se odnosi na opremu' out of the deductible part. Read here as a rule on
  the turnover that is counted; since its words could also be read as barring equipment, the witness is no equipment.
* Law čl. 36 st. 5 (corrections under five per cent) is about correcting a deduction already made.
* Law čl. 70 st. 2 lets the Authority issue rules to carry out the law, not to take away a right it gives. No clause
  makes either norm yield.
-/

namespace BihLaw.Findings.Bih3225

/-- One purchase of a taxpayer and the use it makes of it. -/
structure Purchase where
  /-- Used in the business both for supplies with and for supplies without a right of deduction (law čl. 33 st. 1). -/
  mixedUse : Bool
  /-- Bought from another taxpayer, with an invoice that shows the VAT (law čl. 32 st. 7 tač. 1; rulebook čl. 63 st. 1). -/
  invoiced : Bool
  /-- One of the expenses for which law čl. 32 st. 6 bars deduction. -/
  barred : Bool
  /-- Input tax on the purchase, in fening. -/
  inputTax : Nat
  /-- The percentage of law čl. 33 st. 2 to 6: supplies with a right of deduction in the total turnover, whole number. -/
  turnoverPct : Nat
  /-- The part of the use of this purchase that serves taxable purposes, in per cent (rulebook čl. 63 st. 4). -/
  taxableUsePct : Nat
  deriving Repr

/-- The taxpayer's return. -/
structure Return where
  /-- Input tax deducted for the purchase, in fening. -/
  deducted : Nat
  deriving DecidableEq, Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 93/05, 21/06, 60/06, 6/07, 100/07, 35/08, 65/10, 85/17, 44/20, 47/22, 87/22, 62/23, 25/25, 45/26",
    article }

/-- Law čl. 33 st. 1: "Ako obveznik koristi isporučena ili uvezena dobra za potrebe svoje poslovne djelatnosti ili prima
usluge da bi izvršio promet dobara i usluga s pravom ili bez prava na odbitak ulaznog poreza, može da koristi pravo na
odbitak srazmjernog dijela tog ulaznog poreza." St. 2: "Srazmjerni dio ulaznog poreza odgovara onom dijelu prometa dobara
i usluga s pravom na odbitak ulaznog poreza u ukupnom prometu u koji nije uključen PDV."

Conditions encoded: mixed use; an invoice from another taxpayer (čl. 32 st. 7); no bar of čl. 32 st. 6. Allowed: a
deduction up to the percentage of the input tax. -/
def proportionalDeduction : Norm Purchase Return :=
  { source := lawSrc "čl. 33 st. 1, st. 2"
    scope := fun p => p.mixedUse = true ∧ p.invoiced = true ∧ p.barred = false
    deontic := .permission fun p r => r.deducted * 100 ≤ p.inputTax * p.turnoverPct }

/-- Rulebook čl. 63 st. 4: "Ako će se isporuka kod primatelja u beznačajnom dijelu koristiti (do 5 %) za oporezive svrhe,
smatra se da je isporuka u cijelosti obavljena u neoporezive svrhe." St. 2: "Lica koja nisu obveznici poreza na dodanu
vrijednost, nemaju pravo na odbitak ulaznog poreza. Isto se odnosi i na lica koja obavljaju isporuke dobara i usluga
oslobođenih poreza na dodatu vrijednost."

Conditions encoded: the taxable use of the purchase is at most 5 %. Compliant: nothing is deducted. -/
def wholeForUntaxed : Norm Purchase Return :=
  { source := rulebookSrc "čl. 63 st. 4"
    scope := fun p => p.taxableUsePct ≤ 5
    deontic := .duty fun _ r => r.deducted = 0 }

/-- Witness: 17.000,00 KM of input tax, 4 % of turnover with a right of deduction, 4 % taxable use. -/
def witness : Purchase :=
  { mixedUse := true, invoiced := true, barred := false, inputTax := 1700000, turnoverPct := 4, taxableUsePct := 4 }

/-- Every mixed purchase used up to 5 % for taxable purposes collides once the law's part is at least one fening. -/
theorem collide_of_small_share (p : Purchase) (hm : p.mixedUse = true) (hi : p.invoiced = true)
    (hb : p.barred = false) (hu : p.taxableUsePct ≤ 5) (h : 100 ≤ p.inputTax * p.turnoverPct) :
    Collide proportionalDeduction wholeForUntaxed p :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨hm, hi, hb⟩, Norm.applies_of_no_exceptions rfl hu,
    ⟨1⟩, (by show 1 * 100 ≤ p.inputTax * p.turnoverPct; omega), fun h0 => Nat.noConfusion (h0 : 1 = 0)⟩

theorem collide : Collide proportionalDeduction wholeForUntaxed witness :=
  collide_of_small_share witness rfl rfl rfl (by decide) (by decide)

/-- The witness in words: a bank's supplies are 96 % exempt interest and fees and 4 % taxed rents and safe-deposit boxes,
last year and this year, with no zero-rated supplies. An audit firm registered for VAT audits its whole business for
100.000,00 KM plus 17.000,00 KM of VAT, shown on the invoice; 4 % of the service serves the taxed business. Law čl. 33:
the bank may deduct 4 %, 680,00 KM. Rulebook čl. 63 st. 4: the audit counts as made wholly for untaxed purposes, so it
may deduct nothing. The rulebook is a bylaw of the law and neither yields, so no reconciling rule decides (*lex
superior* names the law). -/
theorem conflict : GenuineConflict proportionalDeduction wholeForUntaxed :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The law allows the bank of the witness 680,00 KM. -/
theorem witness_amount : witness.inputTax * witness.turnoverPct = 68000 * 100 := by decide

/-- Control: above 5 % of taxable use the rulebook's rule does not apply. -/
theorem no_collision_above_five (p : Purchase) (h : 5 < p.taxableUsePct) :
    ¬ Collide proportionalDeduction wholeForUntaxed p := by
  intro ⟨_, hb, _⟩
  have : p.taxableUsePct ≤ 5 := hb.1
  omega

/-- Control: where the law's own percentage is nought, the law allows nothing either. -/
theorem no_collision_if_zero_percent (p : Purchase) (h : p.turnoverPct = 0) :
    ¬ Collide proportionalDeduction wholeForUntaxed p := by
  intro ⟨_, _, r, hr, hn⟩
  have h1 : r.deducted * 100 ≤ p.inputTax * p.turnoverPct := hr
  rw [h, Nat.mul_zero] at h1
  exact hn (show r.deducted = 0 by omega)

end BihLaw.Findings.Bih3225
