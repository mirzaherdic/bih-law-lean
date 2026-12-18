import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-0544, cross-check (MH-593)

Second formalization, written without reading `BihLaw.Findings.Bih0544`, `BihLaw.Findings.Bih0495CrossCheck`
or either finding's explanation (docs/method.md, "Cross-check"). Written from the claim and the text in
`corpus/`.

**Law.** Zakon o porezu na dodatu vrijednost (Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23,
20/25):

* čl. 3 st. 1 tač. 1: VAT is paid on "promet dobara i usluga … koje poreski obveznik, u okviru obavljanja svojih
  djelatnosti, izvrši na teritoriji Bosne i Hercegovine uz naknadu". What is not a supply for consideration
  bears no VAT.
* čl. 5 st. 1: where a taxpayer, from its business assets, "dobrima raspolaže besplatno …, te ako se PDV na dobra
  koja su u pitanju ili njihove sastavne dijelove može u potpunosti ili djelimično odbiti, takva upotreba ili
  raspolaganje smatra se prometom dobara izvršenim uz naknadu".
* čl. 5 st. 2 tač. 3 (added by 46/23 čl. 1): "Izuzetno od odredbe stava 1. ovog člana, ne smatra se prometom dobara
  uz naknadu: … 3. davanje poklona u hrani kao donacija koju poreski obveznik u svrhu sprečavanja njenog uništavanja,
  zaštite okoliša i pomoći krajnjim primateljima donira isključivo posrednicima u doniranju hrane registriranim za
  prikupljanje i pružanje humanitarne pomoći."

The point names no amount and no ceiling (contrast st. 3, which caps the small gifts of tač. 2 at 20,00 KM). The
permission encoded: on a food donation meeting tač. 3, the donor may charge no VAT, on any part of it.

**Bylaw.** Pravilnik o primjeni Zakona o porezu na dodatu vrijednost (Službeni glasnik BiH 93/05 … 45/26), made
under the law's čl. 70; čl. 1: it "bliže se propisuje način primjene Zakona" (no clause by which either norm
yields). Čl. 11a was inserted by 62/23 čl. 1.

* čl. 11a st. 1: food the taxpayer supplies "u cilju sprječavanja njenog uništavanja i pružanja pomoći bez naknade
  (doniranje hrane)" to an intermediary "koji organizira i/ili učestvuje u lancu doniranja hrane smatra se porezno
  priznatim rashodom".
* st. 2: a donation is made to prevent destruction if at most five days, and/or 5 % of the shelf life (7 % for
  infant food), remain before the 'upotrijebiti do' / 'najbolje upotrijebiti do' date.
* st. 3: the intermediary is "neprofitno pravno lice ili udruženje … koje je kod nadležnog organa registrirano za
  prikupljanje, pripremanje, podjelu i/ili pružanje pomoći u hrani".
* st. 5: "Porezno priznatim rashodom poreznog obveznika iz stava (1) ovog člana smatra se isporuka hrane u iznosu do
  3% od vrijednosti ukupnih isporuka dobara i pruženih usluga (bez PDV) izvršenih tokom prethodne godine."
* st. 6: a donor that "nije poslovao u prethodnoj godini" must account VAT "na razliku vrijednosti ukupne donacije
  koja prelazi iznos od 3%".
* st. 7–10: the form I-DH, the intermediary's statement, all conditions met (st. 9), records in eIsporuke.
* čl. 11 st. 3–4 use 'rashod' for losses "na koji se ne plaća PDV" up to a prescribed amount; above it the loss is
  taxed as own use (st. 2).

Reading (a contrario, as the claim states): for a donor that traded in the previous year, st. 5 recognises the
donation as a tax-free expense only up to 3 % (inclusive: 'do 3%') of the previous year's supplies without VAT. The
part above is not a 'porezno priznati rashod', so it falls back under the law's čl. 5 st. 1 and VAT is due on it;
st. 6 states the same consequence in words for a donor that did not trade. 'Rashod' read with čl. 11 st. 3–4: an
outflow on which no VAT is paid. The duty encoded: on the part of the year's food donations above 3 %, the donor
charges VAT.

Amounts are in fening (`BihLaw.Patterns.Qty .fening`); "do 3%" exceeded means `100 · donated > 3 · supplies`.

**Conduct.** Whether the donor charges VAT on the part of the donations above 3 %.

Ranks differ and neither norm yields: `unsettled_of_rank_ne`. The law's čl. 70 lets the Authority make rules
"uključujući i kriterije u vezi s oslobađanjima"; that is a delegation, not a clause by which čl. 5 st. 2 tač. 3
yields to the bylaw, and the point is a "ne smatra se prometom" rule, not one of the exemptions of čl. 24–30.
-/

namespace BihLaw.Findings.Bih0544CrossCheck

open BihLaw BihLaw.Patterns

/-- A year's food donations by a VAT taxpayer, out of its business assets. -/
structure Situation where
  /-- a VAT taxpayer acting in the course of its business (law čl. 3 st. 1 tač. 1, čl. 5 st. 1) -/
  taxpayer : Bool
  /-- the goods are part of its business assets (čl. 5 st. 1) -/
  businessAssets : Bool
  /-- it disposes of them free of charge, as a donation (čl. 5 st. 1 'besplatno'; Pravilnik čl. 11a st. 1 'bez
  naknade') -/
  freeOfCharge : Bool
  /-- the VAT on the goods could be deducted in whole or in part (čl. 5 st. 1) -/
  inputVatDeductible : Bool
  /-- the goods are food -/
  food : Bool
  /-- donated to prevent its destruction (law čl. 5 st. 2 tač. 3) -/
  preventDestruction : Bool
  /-- donated to protect the environment (law čl. 5 st. 2 tač. 3) -/
  protectEnvironment : Bool
  /-- donated to help final recipients (law čl. 5 st. 2 tač. 3; Pravilnik čl. 11a st. 1 'pružanja pomoći') -/
  helpRecipients : Bool
  /-- at most five days or 5 % of shelf life (7 % for infant food) left at donation (Pravilnik čl. 11a st. 2) -/
  nearExpiry : Bool
  /-- donated exclusively to food-donation intermediaries (law čl. 5 st. 2 tač. 3 'isključivo') -/
  exclusivelyToIntermediaries : Bool
  /-- the intermediary is registered with the competent body for collecting and providing (food) aid (law
  čl. 5 st. 2 tač. 3; Pravilnik čl. 11a st. 3) -/
  recipientRegistered : Bool
  /-- the intermediary is a non-profit legal person or association (Pravilnik čl. 11a st. 3) -/
  recipientNonProfit : Bool
  /-- the form I-DH, the intermediary's statement and the eIsporuke records (Pravilnik čl. 11a st. 7, 8, 10) -/
  formalities : Bool
  /-- the donor traded in the previous year (Pravilnik čl. 11a st. 5 against st. 6) -/
  tradedPreviousYear : Bool
  /-- value of its total supplies of goods and services, without VAT, in the previous year (st. 5) -/
  priorSupplies : Qty .fening
  /-- value of the food it donated (st. 5 'isporuka hrane u iznosu') -/
  donated : Qty .fening
  deriving Repr, DecidableEq

structure Conduct where
  /-- VAT is charged on the part of the donations above 3 % of the previous year's supplies -/
  vatOnExcess : Bool
  deriving Repr, DecidableEq

def zpdv (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25", article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravilnik o primjeni Zakona o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 93/05, 21/06, 60/06, 6/07, 100/07, 35/08, 65/10, 85/17, 44/20, 47/22, 87/22, 62/23, 25/25, 45/26",
    article }

/-- The 3 % of Pravilnik čl. 11a st. 5 is exceeded ('u iznosu do 3%' read inclusive). -/
abbrev overCap (s : Situation) : Prop := 3 * s.priorSupplies.val < 100 * s.donated.val

/-- Law čl. 5 st. 2 tač. 3, an exception to st. 1: "davanje poklona u hrani kao donacija koju poreski obveznik u
svrhu sprečavanja njenog uništavanja, zaštite okoliša i pomoći krajnjim primateljima donira isključivo posrednicima u
doniranju hrane registriranim za prikupljanje i pružanje humanitarne pomoći" is not a supply for consideration.
Conditions: st. 1's case (a taxpayer gives away business assets free of charge, input VAT deductible), the goods are
food, the three purposes, exclusively to registered intermediaries. No amount. Permission: no VAT on the donation. -/
def lawPermission : Norm Situation Conduct :=
  { source := zpdv "čl. 5 st. 2 tač. 3",
    scope := fun s => s.taxpayer = true ∧ s.businessAssets = true ∧ s.freeOfCharge = true ∧
      s.inputVatDeductible = true ∧ s.food = true ∧ s.preventDestruction = true ∧
      s.protectEnvironment = true ∧ s.helpRecipients = true ∧ s.exclusivelyToIntermediaries = true ∧
      s.recipientRegistered = true,
    deontic := .permission fun _ c => c.vatOnExcess = false }

/-- Pravilnik čl. 11a st. 5 (a contrario), with st. 1–3 and law čl. 5 st. 1: "Porezno priznatim rashodom poreznog
obveznika iz stava (1) ovog člana smatra se isporuka hrane u iznosu do 3% od vrijednosti ukupnih isporuka dobara i
pruženih usluga (bez PDV) izvršenih tokom prethodne godine." Conditions: st. 1's donor (a taxpayer giving business
food free of charge, input VAT deductible, to help), near expiry (st. 2), to a registered non-profit intermediary
(st. 3), the donor traded in the previous year, the donations above 3 % of that year's supplies. Duty: VAT on the
excess. -/
def bylawDuty : Norm Situation Conduct :=
  { source := pravilnik "čl. 11a st. 5 (a contrario)",
    scope := fun s => s.taxpayer = true ∧ s.businessAssets = true ∧ s.freeOfCharge = true ∧
      s.inputVatDeductible = true ∧ s.food = true ∧ s.helpRecipients = true ∧ s.nearExpiry = true ∧
      s.recipientRegistered = true ∧ s.recipientNonProfit = true ∧ s.tradedPreviousYear = true ∧
      overCap s,
    deontic := .duty fun _ c => c.vatOnExcess = true }

/-- A shop with 1.000.000,00 KM of supplies (without VAT) last year donates, this year, 50.000,00 KM of food two days
before its 'upotrijebiti do' date, only to a registered non-profit soup kitchen, to keep it from being destroyed,
for the environment and to feed people in need, with every form and record of st. 7–10. -/
def witness : Situation :=
  { taxpayer := true, businessAssets := true, freeOfCharge := true, inputVatDeductible := true, food := true,
    preventDestruction := true, protectEnvironment := true, helpRecipients := true, nearExpiry := true,
    exclusivelyToIntermediaries := true, recipientRegistered := true, recipientNonProfit := true,
    formalities := true, tradedPreviousYear := true, priorSupplies := km 1000000, donated := km 50000 }

theorem law_applies : lawPermission.applies witness :=
  Norm.applies_of_no_exceptions rfl
    ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

theorem bylaw_applies : bylawDuty.applies witness :=
  Norm.applies_of_no_exceptions rfl
    ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, by decide⟩

theorem clash (s : Situation) : Deontic.Clash lawPermission.deontic bylawDuty.deontic s :=
  ⟨⟨false⟩, rfl, fun h => nomatch h⟩

theorem unsettled : ¬ Settled lawPermission bylawDuty ∧ ¬ Settled bylawDuty lawPermission :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The witness: a donor that traded last year gives 5 % of last year's supplies in food to a registered non-profit
intermediary, meeting every condition of the law's čl. 5 st. 2 tač. 3 and of the rulebook's čl. 11a st. 1–3 and
7–10. The law takes the whole donation out of taxable supplies; the rulebook recognises it only up to 3 % (st. 5),
so VAT falls due on the other 2 % (20.000,00 KM). Bylaw against its law, neither yielding: genuine. -/
theorem conflict : GenuineConflict lawPermission bylawDuty :=
  ⟨witness, ⟨law_applies, bylaw_applies, clash witness⟩, unsettled⟩

/-- Control: at exactly 3 % ('do 3%' inclusive) the rulebook recognises the whole donation; no collision. -/
theorem at_cap_no_collision :
    ¬ Collide lawPermission bylawDuty { witness with donated := km 30000 } := by
  intro ⟨_, ⟨⟨_, _, _, _, _, _, _, _, _, _, h⟩, _⟩, _⟩
  exact absurd h (by decide)

/-- Control: a donor that did not trade last year is outside this norm (st. 6 governs it). -/
theorem nontrader_outside :
    ¬ bylawDuty.applies { witness with tradedPreviousYear := false } := by
  intro ⟨⟨_, _, _, _, _, _, _, _, _, h, _⟩, _⟩
  exact nomatch h

end BihLaw.Findings.Bih0544CrossCheck
