import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-0544: food donated to registered intermediaries by a donor that traded the year before: "ne smatra se prometom dobara uz naknadu", without limit (Zakon o PDV čl. 5 st. 2 tač. 3) vs a VAT-free "porezno priznati rashod" only up to 3% of the previous year's supplies (Pravilnik o primjeni Zakona o PDV čl. 11a st. 5, a contrario)

Split from BIH-0495 in MH-589. BIH-0495 is certified for rulebook čl. 11a **st. 6** only (a donor that did not trade
in the previous year, which the rulebook expressly obliges to account VAT on the excess). This module formalizes the
other case of BIH-0495's claim: a donor that **did** trade in the previous year, for which the rulebook has no express
duty and the duty is the *a contrario* reading of st. 5. Written in MH-589 without opening
`BihLaw/Findings/Bih0495CrossCheck.lean`.

Zakon o porezu na dodatu vrijednost (Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25; the
Parliamentary Assembly's unofficial consolidated text of April 2025, corrected in `corpus/` against 46/23, 80/23 and
20/25). Pravilnik o primjeni Zakona o porezu na dodatu vrijednost of the Indirect Taxation Authority's Governing Board
(Službeni glasnik BiH 93/05 with thirteen amending rulebooks to 45/26 applied in `corpus/`; čl. 11a inserted by 62/23),
adopted under law čl. 70 ('UIO donosi propise za provođenje ovog zakona, uključujući i kriterije u vezi s oslobađanjima,
te način na koji se mogu ostvariti').

Dates: law čl. 5 st. 2 tač. 3 (46/23) applies from the entry into force of the bylaw that implements it; rulebook čl. 11a
(62/23) entered into force on 16.9.2023 (both read in MH-583 on the gazette pages, see BIH-0495's first module). The
witness year, 2025, lies after it; neither text was changed since (law 80/23, 20/25; rulebook 25/25, 45/26 do not touch
them).

What the texts say.
* Law čl. 5 st. 1: where a taxpayer 'dobrima raspolaže besplatno', 'te ako se PDV na dobra koja su u pitanju ili njihove
  sastavne dijelove može u potpunosti ili djelimično odbiti, takva upotreba ili raspolaganje smatra se prometom dobara
  izvršenim uz naknadu'. St. 2: 'Izuzetno od odredbe stava 1. ovog člana, ne smatra se prometom dobara uz naknadu: … 3.
  davanje poklona u hrani kao donacija koju poreski obveznik u svrhu sprečavanja njenog uništavanja, zaštite okoliša i
  pomoći krajnjim primateljima donira isključivo posrednicima u doniranju hrane registriranim za prikupljanje i pružanje
  humanitarne pomoći.' No amount, no delegation to set one.
* Rulebook čl. 11a st. 1: the delivery of food a taxpayer makes, to prevent its destruction and give aid without
  payment ('doniranje hrane'), to an intermediary 'koji organizira i/ili učestvuje u lancu doniranja hrane' 'smatra se
  porezno priznatim rashodom'. St. 2: donated to prevent destruction if at most five days (or 5% of the shelf life; 7%
  for infant food) remain to the 'upotrijebiti do' date. St. 3: the intermediary is 'neprofitno pravno lice ili
  udruženje … koje je kod nadležnog organa registrirano za prikupljanje, pripremanje, podjelu i/ili pružanje pomoći u
  hrani'. St. 5: 'Porezno priznatim rashodom poreznog obveznika iz stava (1) ovog člana smatra se isporuka hrane u iznosu
  do 3% od vrijednosti ukupnih isporuka dobara i pruženih usluga (bez PDV) izvršenih tokom prethodne godine.' St. 6:
  the donor that 'nije poslovao u prethodnoj godini' must account VAT on the part of the donation above 3%. St. 9: the
  right to the 'porezno priznati rashod' needs every condition of the preceding paragraphs.

The reading (`Reading`), the finding's main doubt. No sentence says that a donor that traded the year before pays VAT on
the part above 3%. The duty rests on two steps:
1. 'Porezno priznati rashod' in čl. 11a means a disposal on which **no VAT is due** (`Reading.vatRelief`). For: the
   article is in the rulebook's VAT chapter 'Promet dobara i usluga', right after čl. 11, where a 'rashod' (losses by
   'kalo, rastur, kvar i lom') 'do propisanog iznosa … ne podliježe oporezivanju' (čl. 11 st. 3) and the permitted amount
   is set by a 'Normativ za utvrđivanje rashoda na koji se ne plaća PDV' (st. 4), while a shortage beyond it is deemed
   own use and 'podliježe oporezivanju' (st. 2); st. 4 of čl. 11a lets the UIO, the VAT authority, check 'ispunjenost
   uvjeta za porezno priznati rashod'; st. 6 attaches a VAT consequence to the same 3%. The other reading
   (`Reading.noVatEffect`: an expense deductible for the profit tax, or any meaning without VAT effect) would make st. 5
   a rule on a tax the UIO does not administer, in a VAT rulebook adopted under the VAT law's čl. 70; on it st. 5 imposes
   nothing on VAT and nothing collides (`no_collision_noVatEffect`).
2. *A contrario*: st. 5 recognises the donation only 'u iznosu do 3%' of the previous year's supplies, so the part
   above is not a 'porezno priznati rashod' and falls back under the rulebook's general rule for a free disposal, law
   čl. 5 st. 1: a supply for consideration, taxed where input VAT on the food could be deducted. St. 6 confirms the
   consequence for the donors it names; read otherwise, a donor that traded the year before would donate without limit
   while a newly opened one pays VAT above 3%, which the article gives no ground for.

Modelling choices.
* Situation: the food a VAT taxpayer donated in one calendar year (value without VAT, fening) and its supplies of goods
  and services without VAT in the year before; whether it is food of the taxpayer given free as a donation; whether it
  went only to intermediaries the law names, and to an intermediary of rulebook st. 3 (two flags: the two texts word the
  intermediary differently); whether it was given for the law's purposes; whether it meets the near-expiry test of st. 2;
  whether the donor traded in the year before; whether input VAT on the food could be deducted (law čl. 5 st. 1, the
  condition of the fallback). Conduct: the value of the year's donations the donor treats as a supply for consideration
  (the part on which it accounts VAT).
* Law čl. 5 st. 2 tač. 3 is a permission: none of a donation it names is a supply for consideration, so treating none
  of it as one is lawful.
* Rulebook čl. 11a st. 5 (a contrario) is a duty on `Reading.vatRelief`: treat **at least** the part above 3% as a
  supply. 'At least' is the weaker duty (the base of a deemed supply, law čl. 33, is not modelled); the collision needs
  only that zero is not allowed. Its scope holds every condition of st. 1–3 and 5, that the donor traded the year before
  (the case BIH-0495's certification leaves out), and the input-VAT condition of law čl. 5 st. 1 without which the excess
  would not be a deemed supply. The formal conditions of st. 7, 8 and 10 (form I-DH, the intermediary's statement, the
  records) are not modelled: missing them loses the whole relief (st. 9), so the part above 3% is taxed either way.
* 'Tokom prethodne godine' is the calendar year before the donation year. 3% is computed in whole fening, rounded
  down (exact for the witness).
* Bylaw against law, neither yields: `unsettled_of_rank_ne`. Law čl. 70 delegates 'kriterije u vezi s oslobađanjima'
  (exemptions); čl. 5 st. 2 is a rule on what is not a supply, not an exemption, and the delegation names no limit; it is
  not a clause by which the law yields to the rulebook.
-/

namespace BihLaw.Findings.Bih0544

open BihLaw BihLaw.Patterns

/-- What 'porezno priznati rashod' in rulebook čl. 11a means. -/
inductive Reading where
  /-- A disposal on which no VAT is due; what st. 5 does not recognise falls back under law čl. 5 st. 1. -/
  | vatRelief
  /-- A meaning without VAT effect (e.g. a deductible expense for the profit tax). -/
  | noVatEffect
  deriving DecidableEq, Repr

/-- A VAT taxpayer's food donations of one calendar year. -/
structure Donations where
  /-- Food of a VAT taxpayer given free, as a donation (law čl. 5 st. 1 'raspolaže besplatno', st. 2 tač. 3; rulebook
  čl. 11a st. 1 'pružanja pomoći bez naknade'). -/
  foodDonated : Bool
  /-- Given only to intermediaries 'u doniranju hrane registriranim za prikupljanje i pružanje humanitarne pomoći'
  (law čl. 5 st. 2 tač. 3). -/
  lawIntermediary : Bool
  /-- Given to an intermediary that organises or takes part in the food-donation chain, a non-profit legal person or
  association registered for collecting, preparing, distributing and/or giving food aid (rulebook čl. 11a st. 1 and
  3). -/
  rulebookIntermediary : Bool
  /-- 'u svrhu sprečavanja njenog uništavanja, zaštite okoliša i pomoći krajnjim primateljima' (law čl. 5 st. 2 tač. 3). -/
  lawPurposes : Bool
  /-- At most five days (or 5%, for infant food 7%, of the shelf life) remained to the expiry date (rulebook čl. 11a
  st. 2). -/
  nearExpiry : Bool
  /-- The donor did business in the year before the donation year (rulebook čl. 11a st. 5 and 6). -/
  tradedYearBefore : Bool
  /-- 'ako se PDV na dobra koja su u pitanju ili njihove sastavne dijelove može u potpunosti ili djelimično odbiti'
  (law čl. 5 st. 1). -/
  inputVatDeductible : Bool
  /-- Value of the food donated in the year, without VAT (fening). -/
  donated : Nat
  /-- Value of the donor's supplies of goods and services, without VAT, in the year before (fening). -/
  suppliesPrevYear : Nat
  deriving Repr

/-- How the donor treats the year's donations. -/
structure Treatment where
  /-- Value of the year's donations treated as a supply for consideration, VAT accounted on it (fening). -/
  treatedAsSupply : Nat
  deriving DecidableEq, Repr

/-- 3% of the previous year's supplies, in whole fening (rounded down). -/
def cap (s : Donations) : Nat := s.suppliesPrevYear * 3 / 100

def lawSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 93/05, 21/06, 60/06, 6/07, 100/07, 35/08, 65/10, 85/17, 44/20, 47/22, 87/22, 62/23, 25/25, 45/26",
    article }

/-- Law čl. 5 st. 2 tač. 3: "Izuzetno od odredbe stava 1. ovog člana, ne smatra se prometom dobara uz naknadu: … 3.
davanje poklona u hrani kao donacija koju poreski obveznik u svrhu sprečavanja njenog uništavanja, zaštite okoliša i
pomoći krajnjim primateljima donira isključivo posrednicima u doniranju hrane registriranim za prikupljanje i pružanje
humanitarne pomoći."

Conditions encoded: food of a taxpayer donated, for the law's purposes, only to intermediaries registered for
collecting and giving humanitarian aid. Allowed: none of it treated as a supply. -/
def notASupply : Norm Donations Treatment :=
  { source := lawSrc "čl. 5 st. 2 tač. 3"
    scope := fun s => s.foodDonated = true ∧ s.lawIntermediary = true ∧ s.lawPurposes = true
    deontic := .permission fun _ t => t.treatedAsSupply = 0 }

/-- Rulebook čl. 11a st. 5, read *a contrario*: "Porezno priznatim rashodom poreznog obveznika iz stava (1) ovog člana
smatra se isporuka hrane u iznosu do 3% od vrijednosti ukupnih isporuka dobara i pruženih usluga (bez PDV) izvršenih
tokom prethodne godine.", with st. 1 ("Isporuka hrane koju porezni obveznik, u cilju sprječavanja njenog uništavanja i
pružanja pomoći bez naknade (doniranje hrane), vrši posredniku koji organizira i/ili učestvuje u lancu doniranja hrane
smatra se porezno priznatim rashodom."), st. 2 (the near-expiry test), st. 3 (the intermediary), and law čl. 5 st. 1
(the fallback: a free disposal 'ako se PDV … može u potpunosti ili djelimično odbiti' 'smatra se prometom dobara
izvršenim uz naknadu').

Conditions encoded: on `Reading.vatRelief`, food of a taxpayer donated near its expiry to an intermediary of st. 3, by
a donor that traded the year before, input VAT on the food deductible. Required: at least the part above 3% of the
previous year's supplies treated as a supply. -/
def taxTheExcess (rd : Reading) : Norm Donations Treatment :=
  { source := rulebookSrc "čl. 11a st. 5 (a contrario)"
    scope := fun s => rd = .vatRelief ∧ s.foodDonated = true ∧ s.rulebookIntermediary = true ∧
      s.nearExpiry = true ∧ s.tradedYearBefore = true ∧ s.inputVatDeductible = true
    deontic := .duty fun s t => s.donated - cap s ≤ t.treatedAsSupply }

/-- Witness: a supermarket company trading since 2015, with 1.000.000 KM of supplies in 2024, donated 50.000 KM of food
in 2025. -/
def witness : Donations :=
  { foodDonated := true, lawIntermediary := true, rulebookIntermediary := true, lawPurposes := true,
    nearExpiry := true, tradedYearBefore := true, inputVatDeductible := true,
    donated := (km 50000).val, suppliesPrevYear := (km 1000000).val }

/-- The part above 3% for the witness: 20.000 KM (3% of 1.000.000 KM is 30.000 KM). -/
theorem witness_excess : witness.donated - cap witness = (km 20000).val := by decide

theorem collide : Collide (taxTheExcess .vatRelief) notASupply witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    ⟨⟨0⟩, rfl, fun h => absurd h (by decide)⟩⟩

/-- The witness in words: a supermarket company registered for VAT has traded since 2015; its 2024 supplies were
1.000.000 KM without VAT. During 2025 it gave food worth 50.000 KM, bought with deductible input VAT, each time with at
most five days left to the 'upotrijebiti do' date, to a non-profit public kitchen registered with the competent body
for collecting and distributing food aid (humanitarian aid), which gave it to people in need. Under law čl. 5 st. 2
tač. 3 none of it is a supply for consideration, so it may account no VAT on it. Under rulebook čl. 11a st. 5 only
30.000 KM (3% of its 2024 supplies) is a 'porezno priznati rashod'; on `Reading.vatRelief` the other 20.000 KM falls
back under law čl. 5 st. 1 and must be treated as a supply for consideration. The rulebook forbids what the law allows.
Both texts govern in 2025; the rulebook is a bylaw of the law and neither yields, so no reconciling rule decides (*lex
superior* names the law). -/
theorem conflict : GenuineConflict (taxTheExcess .vatRelief) notASupply :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- On the other reading of 'porezno priznati rashod' st. 5 imposes nothing on VAT: no collision in any situation. -/
theorem no_collision_noVatEffect (s : Donations) : ¬ Collide (taxTheExcess .noVatEffect) notASupply s := by
  intro ⟨⟨⟨hr, _⟩, _⟩, _⟩
  exact Reading.noConfusion hr

/-- Control: donations within 3% of the previous year's supplies are untaxed under both texts. -/
theorem no_collision_within_cap (rd : Reading) (s : Donations) (h : s.donated ≤ cap s) :
    ¬ Collide (taxTheExcess rd) notASupply s := by
  intro ⟨_, _, t, ht, hn⟩
  apply hn
  change s.donated - cap s ≤ t.treatedAsSupply
  change t.treatedAsSupply = 0 at ht
  omega

/-- Control: a donor that did not trade the year before is not under this norm (it is BIH-0495's st. 6 case). -/
theorem no_collision_new_donor (rd : Reading) (s : Donations) (h : s.tradedYearBefore = false) :
    ¬ Collide (taxTheExcess rd) notASupply s := by
  intro ⟨⟨⟨_, _, _, _, ht, _⟩, _⟩, _⟩
  rw [h] at ht
  exact Bool.noConfusion ht

/-- Control: where input VAT on the food could not be deducted, the excess would not be a deemed supply (law čl. 5
st. 1), and nothing collides. -/
theorem no_collision_no_deduction (rd : Reading) (s : Donations) (h : s.inputVatDeductible = false) :
    ¬ Collide (taxTheExcess rd) notASupply s := by
  intro ⟨⟨⟨_, _, _, _, _, hd⟩, _⟩, _⟩
  rw [h] at hd
  exact Bool.noConfusion hd

/-- Control: food given to someone other than an intermediary of the law is outside the law's point. -/
theorem no_collision_other_recipient (rd : Reading) (s : Donations) (h : s.lawIntermediary = false) :
    ¬ Collide (taxTheExcess rd) notASupply s := by
  intro ⟨_, ⟨⟨_, hi, _⟩, _⟩, _⟩
  rw [h] at hi
  exact Bool.noConfusion hi

end BihLaw.Findings.Bih0544
