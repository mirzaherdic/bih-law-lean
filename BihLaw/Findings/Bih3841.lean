import BihLaw.Defeasible

/-!
# BIH-3841 (rejected): a consulting fee paid to a non-resident that works through its permanent establishment in the RS: final withholding tax (RS Zakon o porezu na dobit čl. 45, 47) and the profit tax base of the establishment (čl. 40)

Službeni glasnik Republike Srpske 94/15, 1/17, 58/19, 48/24, 114/25. Examined in MH-2583.

* čl. 47 st. 1: a payer from the RS who pays a non-resident income of čl. 45 (st. 1 t. 5: "za stručne, naučne, tehničke i obrazovne usluge (… konsalting …)") "dužan je da
  odbije porez od iznosa prihoda nerezidenta"; čl. 44: 10 %, "ukoliko ugovorom o izbjegavanju dvostrukog oporezivanja nije drugačije uređeno".
* čl. 47 st. 2: "Plaćeni porez po odbitku u skladu s ovim članom je konačan porez u vezi sa tim prihodom nerezidenta."
* čl. 40 st. 1: "Nerezident koje obavlja poslovnu djelatnost preko stalnog mjesta poslovanja u Republici Srpskoj plaća porez na dobit na poresku osnovicu koja se
  odnosi na to stalno mjesto poslovanja."
* čl. 40 st. 2: "Poreska osnovica iz stava 1. ovog člana određuje se u skladu sa odredbama koje su propisane u glavi III ovog zakona, tako da se: 1) samo prihodi koji se
  odnose na stalno mjesto poslovanja uključuju u utvrđivanje poreske osnovice i …"
* čl. 6 (chapter III): "Oporezivi prihod u cilju izračunavanja poreske osnovice uključuje ukupan prihod iskazan u bilansu uspjeha, …, osim prihoda koji u skladu sa ovim
  zakonom imaju drugačiji tretman."

**Why rejected: čl. 6 takes the fee out of the base.** Čl. 40 has no rule of its own on what is included: it sends to chapter III and adds a limit ("samo"). In chapter III
čl. 6 leaves out revenue that has another treatment "u skladu sa ovim zakonom", so anywhere in the act, not only in that chapter. Income on which čl. 47 st. 2 calls the
withheld tax final has such a treatment. The payer withholds 10 %, the establishment leaves the fee out, and all the articles are honoured (`not_genuine`).
Čl. 40 keeps all other income of the establishment (`keeps_other_income`). That "drugačiji tretman" covers final taxation in chapter VI is an inference from the words, not
a clause that names čl. 47.

**The readings not taken.**
* "Drugačiji tretman" means only the rules of chapter III (čl. 7, 22 and others): the conditions cross and the conflict is genuine (`conflict_without_clause`).
* Čl. 45 does not reach what is earned through an establishment: nothing collides either (`apart_if_not_reached`). The act does not say so, as the rulebook on withholding tax
  (115/17) čl. 9 st. 2 does for technical services only; čl. 46 t. 1 exempts only the profit sent home.

Either way that avoids the collision, the fee is taxed once; which way is right decides how, and is not settled here.
-/

namespace BihLaw.Findings.Bih3841

open BihLaw

/-- Income of a non-resident. -/
structure Income where
  /-- the non-resident works through a permanent establishment in the RS (čl. 41) -/
  establishment : Bool
  /-- the income relates to that establishment (čl. 40 st. 2 t. 1) -/
  attributable : Bool
  /-- a payment of čl. 45, and none of čl. 46 -/
  listed : Bool
  /-- the payer is a taxpayer from the RS (čl. 47 st. 1) -/
  payerRS : Bool
  /-- a tax treaty provides otherwise (čl. 44) -/
  treaty : Bool
  /-- in fening -/
  amount : Nat

/-- How the income is taxed. -/
structure Taxation where
  /-- the tax withheld, in fening -/
  withheld : Nat
  /-- what of the income is taken into the base of the profit tax, in fening -/
  inBase : Nat

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o porezu na dobit",
    gazette := "Službeni glasnik Republike Srpske 94/15, 1/17, 58/19, 48/24, 114/25", article }

/-- Čl. 47 st. 1 and 2 with čl. 44 and 45 (quoted above). Conditions: a listed payment by a payer from the RS. Exception: a treaty that provides otherwise. Compliant: 10 % are
withheld, and that is the final tax, so nothing goes into another base. -/
def finalTax : Norm Income Taxation :=
  { source := src "čl. 47 st. 1 i 2"
    scope := fun i => i.listed = true ∧ i.payerRS = true
    exceptions := [{ source := src "čl. 44", holds := fun i => i.treaty = true }]
    deontic := .duty fun i t => 10 * t.withheld = i.amount ∧ t.inBase = 0 }

/-- Čl. 40 st. 1 and 2 without čl. 6. Conditions: a non-resident with an establishment; income that relates to it. Compliant: the income is in the base. -/
def establishmentBaseLiteral : Norm Income Taxation :=
  { source := src "čl. 40 st. 1 i 2"
    scope := fun i => i.establishment = true ∧ i.attributable = true
    deontic := .duty fun i t => t.inBase = i.amount }

/-- Čl. 40 st. 1 and 2 with čl. 6, to which it sends: revenue with another treatment under the act is left out, here income taxed finally by čl. 47. -/
def establishmentBase : Norm Income Taxation :=
  { establishmentBaseLiteral with exceptions := [{ source := src "čl. 6", holds := finalTax.applies }] }

/-- The rejection: where čl. 47 taxes the income finally, čl. 6 takes it out of the base. -/
theorem not_genuine : ¬ GenuineConflict finalTax establishmentBase :=
  fun ⟨_, hc, _⟩ => hc.2.1.2 _ (List.mem_singleton.mpr rfl) hc.1

/-- An RS company pays 100.000 KM to a Vienna consulting firm for advice given by its office in Banja Luka; no treaty is applied. -/
def fee : Income :=
  { establishment := true, attributable := true, listed := true, payerRS := true, treaty := false, amount := 10000000 }

/-- Goods the establishment sells: no payment of čl. 45. -/
def goods : Income := { fee with listed := false }

/-- A fee paid to a firm without an establishment. -/
def fromVienna : Income := { fee with establishment := false, attributable := false }

theorem finalTax_fee : finalTax.applies fee := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he
  simp [finalTax] at he
  subst he
  exact Bool.noConfusion

/-- Čl. 40 is not emptied: it still governs the establishment's other income. -/
theorem keeps_other_income : establishmentBase.applies goods := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he
  have h : e = { source := src "čl. 6", holds := finalTax.applies } := List.mem_singleton.mp he
  subst h
  exact fun h => Bool.noConfusion h.1.1

/-! ## The readings not taken -/

/-- Without čl. 6 the fee is taxed finally and is in the base too, and nothing settles it. -/
theorem conflict_without_clause : GenuineConflict finalTax establishmentBaseLiteral := by
  refine ⟨fee, ⟨finalTax_fee, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ?_⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := fromVienna) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := goods) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  intro t ⟨h1, h2⟩
  have h3 := h1.2
  simp only [fee] at h2
  omega

/-- Čl. 45 read as leaving out income of an establishment. -/
def finalTaxElsewhere : Norm Income Taxation :=
  { finalTax with scope := fun i => finalTax.scope i ∧ ¬ (i.establishment = true ∧ i.attributable = true) }

theorem apart_if_not_reached : ¬ GenuineConflict finalTaxElsewhere establishmentBaseLiteral :=
  fun ⟨_, hc, _⟩ => hc.1.1.2 hc.2.1.1

end BihLaw.Findings.Bih3841
