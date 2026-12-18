import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0495, cross-check (MH-587)

Second formalization, written without reading `BihLaw.Findings.Bih0495` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**Law.** Zakon o porezu na dodatu vrijednost (Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23,
20/25), čl. 5:

* st. 1: where a taxpayer disposes of goods of its business assets free of charge ("kada dobrima raspolaže
  besplatno"), and the VAT on them can be wholly or partly deducted, the disposal "smatra se prometom dobara
  izvršenim uz naknadu" (taxed, čl. 3 tač. 1).
* st. 2 tač. 3 (added by 46/23): "Izuzetno od odredbe stava 1. ovog člana, ne smatra se prometom dobara uz
  naknadu: … 3. davanje poklona u hrani kao donacija koju poreski obveznik u svrhu sprečavanja njenog
  uništavanja, zaštite okoliša i pomoći krajnjim primateljima donira isključivo posrednicima u doniranju hrane
  registriranim za prikupljanje i pružanje humanitarne pomoći."

Conditions: a gift of food as a donation by a taxpayer, for the purposes named, exclusively to intermediaries
registered for collecting and giving humanitarian aid. No limit on the amount. Such a donation is not a supply
for consideration, so no VAT is due on it: the taxpayer may account no VAT on it (the permission encoded).

**Bylaw.** Pravilnik o primjeni Zakona o porezu na dodatu vrijednost (Službeni glasnik BiH 93/05 … 45/26),
made by the Governing Board of the UIO under the law's čl. 70; čl. 1: it "bliže se propisuje način primjene
Zakona" (no clause by which it yields). Čl. 11a ("Doniranje hrane"):

* st. 1: a delivery of food "u cilju sprječavanja njenog uništavanja i pružanja pomoći bez naknade (doniranje
  hrane)" to an intermediary in the food-donation chain "smatra se porezno priznatim rashodom";
* st. 2: the donation prevents destruction if, when donated, at most five days remain to the 'use by'/'best
  before' date "i/ili" 5 % of the shelf life (7 % for infant food) — the witness meets both;
* st. 3: the intermediary is a non-profit legal person or association registered with the competent body for
  collecting, preparing, distributing or giving food aid;
* st. 5: "Porezno priznatim rashodom poreznog obveznika iz stava (1) ovog člana smatra se isporuka hrane u
  iznosu do 3% od vrijednosti ukupnih isporuka dobara i pruženih usluga (bez PDV) izvršenih tokom prethodne
  godine."
* st. 6: a taxpayer that "nije poslovao u prethodnoj godini dužan je, najkasnije u prijavi za mart naredne
  godine, izvršiti obračun PDV na razliku vrijednosti ukupne donacije koja prelazi iznos od 3% isporuka dobara
  i pruženih usluga (bez PDV) izvršenih za prethodnu godinu."
* st. 7–9: form I-DH for each donation, the intermediary's statement that the food is not used commercially,
  and all conditions on both sides; the witness meets them.

*Reading.* In this VAT rulebook 'porezno priznati rashod' is the part of a free disposal on which no VAT is
due: st. 6 makes VAT due exactly on the value above the 3 % mark. Read with st. 6, st. 5 means that the value
donated above 3 % of the previous year's supplies (without VAT) is not covered, and so falls back under čl. 5
st. 1 of the law: VAT is accounted on the excess. The duty encoded: account VAT on a base equal to the excess.
This is st. 5 read *a contrario* with st. 6; st. 6 states the duty expressly only for a taxpayer that did not
operate in the previous year (`conflict_newTaxpayer` proves the pair for that case too, on the base year its
words name). The 3 % is taken rounded down to the fening; the witness's numbers are exact.

**Conduct.** The VAT base (fening) the donor accounts on the donation.

Ranks differ, neither yields: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih0495CrossCheck

open BihLaw

/-- A donation of food by a VAT taxpayer. -/
structure Situation where
  /-- the donor is a taxpayer giving food from its business assets free of charge -/
  taxpayerDonatesFood : Bool
  /-- VAT on the food can be wholly or partly deducted (law čl. 5 st. 1) -/
  vatDeductible : Bool
  /-- for preventing destruction, protecting the environment and helping final recipients (law čl. 5 st. 2
  tač. 3) -/
  lawPurposes : Bool
  /-- at most five days to the date mark and at most 5 % of the shelf life left (Pravilnik čl. 11a st. 2) -/
  nearExpiry : Bool
  /-- exclusively to an intermediary registered for collecting and giving (food) aid (law čl. 5 st. 2 tač. 3;
  Pravilnik čl. 11a st. 1, 3) -/
  registeredIntermediary : Bool
  /-- form I-DH and the intermediary's statement made, all conditions met (Pravilnik čl. 11a st. 7–9) -/
  documented : Bool
  /-- the donor operated in the previous year -/
  operatedPreviousYear : Bool
  /-- value of the donated food (without VAT), fening -/
  value : Nat
  /-- value of all supplies (without VAT) of the year the 3 % is taken of, fening -/
  baseYearSupplies : Nat
  deriving Repr, DecidableEq

structure Conduct where
  /-- VAT base accounted on the donation, fening -/
  vatBase : Nat
  deriving Repr, DecidableEq

/-- 3 % of the base year's supplies, rounded down to the fening. -/
def cap (s : Situation) : Nat := s.baseYearSupplies * 3 / 100

def zpdv (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25", article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravilnik o primjeni Zakona o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 93/05, 21/06, 60/06, 6/07, 100/07, 35/08, 65/10, 85/17, 44/20, 47/22, 87/22, 62/23, 25/25, 45/26",
    article }

/-- Law čl. 5 st. 2 tač. 3: a gift of food donated "u svrhu sprečavanja njenog uništavanja, zaštite okoliša i
pomoći krajnjim primateljima … isključivo posrednicima u doniranju hrane registriranim za prikupljanje i
pružanje humanitarne pomoći" is not a supply for consideration. Permission: account no VAT on it. -/
def lawPermission : Norm Situation Conduct :=
  { source := zpdv "čl. 5 st. 2 tač. 3",
    scope := fun s => s.taxpayerDonatesFood = true ∧ s.lawPurposes = true ∧
      s.registeredIntermediary = true,
    deontic := .permission fun _ c => c.vatBase = 0 }

/-- Pravilnik čl. 11a st. 5 (read with st. 1–3, 6, 9): food donated to a registered intermediary to prevent
its destruction is untaxed only "u iznosu do 3% od vrijednosti ukupnih isporuka … izvršenih tokom prethodne
godine"; VAT is accounted on the excess. Conditions: a documented near-expiry donation to a registered
intermediary by a taxpayer that operated in the previous year, VAT deductible. Duty: VAT base = excess. -/
def bylawDuty : Norm Situation Conduct :=
  { source := pravilnik "čl. 11a st. 5",
    scope := fun s => s.taxpayerDonatesFood = true ∧ s.vatDeductible = true ∧ s.nearExpiry = true ∧
      s.registeredIntermediary = true ∧ s.documented = true ∧ s.operatedPreviousYear = true,
    deontic := .duty fun s c => c.vatBase = s.value - cap s }

/-- Pravilnik čl. 11a st. 6: a donor that "nije poslovao u prethodnoj godini dužan je … izvršiti obračun PDV
na razliku vrijednosti ukupne donacije koja prelazi iznos od 3% isporuka …". Duty: VAT base = excess. -/
def bylawDutyNew : Norm Situation Conduct :=
  { source := pravilnik "čl. 11a st. 6",
    scope := fun s => s.taxpayerDonatesFood = true ∧ s.vatDeductible = true ∧ s.nearExpiry = true ∧
      s.registeredIntermediary = true ∧ s.documented = true ∧ s.operatedPreviousYear = false,
    deontic := .duty fun s c => c.vatBase = s.value - cap s }

/-- A shop that had 100.000 KM of supplies last year donates, in one documented delivery, 5.000 KM of food
two days before its 'best before' date to a registered soup kitchen: 2.000 KM above the 3 % mark. -/
def witness : Situation :=
  { taxpayerDonatesFood := true, vatDeductible := true, lawPurposes := true, nearExpiry := true,
    registeredIntermediary := true, documented := true, operatedPreviousYear := true,
    value := 500000, baseYearSupplies := 10000000 }

theorem witness_excess : witness.value - cap witness = 200000 := by decide

theorem law_applies (s : Situation) (h : lawPermission.scope s) : lawPermission.applies s :=
  Norm.applies_of_no_exceptions rfl h

theorem clash (s : Situation) (h : 0 < s.value - cap s) :
    Deontic.Clash lawPermission.deontic bylawDuty.deontic s :=
  ⟨⟨0⟩, rfl, fun e => by simp only at e; omega⟩

theorem clashNew (s : Situation) (h : 0 < s.value - cap s) :
    Deontic.Clash lawPermission.deontic bylawDutyNew.deontic s :=
  ⟨⟨0⟩, rfl, fun e => by simp only at e; omega⟩

theorem unsettled : ¬ Settled lawPermission bylawDuty ∧ ¬ Settled bylawDuty lawPermission :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

theorem unsettledNew : ¬ Settled lawPermission bylawDutyNew ∧ ¬ Settled bylawDutyNew lawPermission :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The witness: a donation that meets every condition of both the law and the rulebook and exceeds 3 % of
the previous year's supplies. The law says it is not a supply for consideration, whatever its value (čl. 5
st. 2 tač. 3); the rulebook makes VAT due on the 2.000 KM above the mark (čl. 11a st. 5 with st. 6). Bylaw
against its law, neither yielding: genuine. -/
theorem conflict : GenuineConflict lawPermission bylawDuty :=
  ⟨witness,
    ⟨law_applies witness ⟨rfl, rfl, rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩,
      clash witness (by rw [witness_excess]; decide)⟩,
    unsettled⟩

/-- The same donation by a taxpayer that did not operate in the previous year, with the express duty of
st. 6 (3 % of the supplies of the year its words name, here 100.000 KM). -/
def witnessNew : Situation := { witness with operatedPreviousYear := false }

theorem conflict_newTaxpayer : GenuineConflict lawPermission bylawDutyNew :=
  ⟨witnessNew,
    ⟨law_applies witnessNew ⟨rfl, rfl, rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩,
      clashNew witnessNew (by decide)⟩,
    unsettledNew⟩

/-- Control: a donation within the 3 % mark leaves a VAT base of 0 under the rulebook too; no clash. -/
theorem within_cap_agrees :
    ¬ Deontic.Clash lawPermission.deontic bylawDuty.deontic { witness with value := 300000 } := by
  intro ⟨c, h0, hne⟩
  apply hne
  simp only at h0 ⊢
  rw [h0]
  decide

end BihLaw.Findings.Bih0495CrossCheck
