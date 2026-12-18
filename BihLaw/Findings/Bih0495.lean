import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-0495: food donated to registered food-donation intermediaries: "ne smatra se prometom dobara uz naknadu", without limit (Zakon o PDV čl. 5 st. 2 tač. 3, since 46/23) vs VAT on the part above 3% of the year's supplies (Pravilnik o primjeni Zakona o PDV čl. 11a st. 6 with st. 1–3 and 5, since 62/23)

Zakon o porezu na dodatu vrijednost (Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25; the
Parliamentary Assembly's unofficial consolidated text of April 2025, corrected in `corpus/` against 46/23, 80/23 and
20/25). The Indirect Taxation Authority Governing Board's Pravilnik o primjeni Zakona o porezu na dodatu vrijednost
(Službeni glasnik BiH 93/05 with thirteen amending rulebooks to 45/26 applied in `corpus/`), adopted under law čl. 70
st. 2 ('UIO donosi propise za provođenje ovog zakona, uključujući i kriterije u vezi s oslobađanjima, te način na koji
se mogu ostvariti'). Formalized in MH-583.

Dates. Law čl. 5 st. 2 tač. 3 was added by the Zakon o dopuni Zakona o porezu na dodatu vrijednost, Službeni glasnik BiH
46/23 (issue of 30.6.2023), čl. 1, read in MH-583 on its act page on sluzbenilist.ba. Its čl. 2: 'Upravni odbor UIO dužan
je u roku od 60 dana od dana stupanja na snagu ovog zakona donijeti podzakonski akt za njegovo provođenje. Ovaj zakon
stupa na snagu osmog dana od dana objavljivanja …, a primjenjuje se od dana stupanja na snagu podzakonskog akta iz stava
1. ovog člana.' Rulebook čl. 11a was inserted by the Pravilnik o dopuni Pravilnika o primjeni Zakona o porezu na dodanu
vrijednost, Službeni glasnik BiH 62/23 (issue of 8.9.2023; adopted 4.9.2023 under law čl. 70 st. 2 'br. … 33/17 i
46/23'), read in MH-583 in the issue's PDF on sluzbenilist.ba: čl. 2 'Ovaj pravilnik stupa na snagu osmog dana od dana
objavljivanja', i.e. 16.9.2023. So the law's point applies from the day the rulebook's article enters into force, and
the two govern together from 16.9.2023; 80/23, 20/25 (law) and 25/25, 45/26 (rulebook) do not touch them.

Law čl. 5 st. 1: the use or free disposal of business goods on which input VAT could be deducted 'smatra se prometom
dobara izvršenim uz naknadu'. St. 2: 'Izuzetno od odredbe stava 1. ovog člana, ne smatra se prometom dobara uz naknadu:
… 3. davanje poklona u hrani kao donacija koju poreski obveznik u svrhu sprečavanja njenog uništavanja, zaštite okoliša
i pomoći krajnjim primateljima donira isključivo posrednicima u doniranju hrane registriranim za prikupljanje i pružanje
humanitarne pomoći.' No limit and no delegation to set one.
Rulebook čl. 11a st. 1: food donated 'u cilju sprječavanja njenog uništavanja i pružanja pomoći bez naknade (doniranje
hrane)' to an intermediary 'smatra se porezno priznatim rashodom'; st. 2: donated to prevent destruction if at most five
days (or 5% of the shelf life) remain to the 'upotrijebiti do' date; st. 3: the intermediary is a non-profit legal person
or association 'registrirano za prikupljanje, pripremanje, podjelu i/ili pružanje pomoći u hrani'; st. 5: 'Porezno
priznatim rashodom … smatra se isporuka hrane u iznosu do 3% od vrijednosti ukupnih isporuka dobara i pruženih usluga
(bez PDV) izvršenih tokom prethodne godine.'; st. 6: 'Porezni obveznik koji donira hranu, a nije poslovao u prethodnoj
godini dužan je, najkasnije u prijavi za mart naredne godine, izvršiti obračun PDV na razliku vrijednosti ukupne
donacije koja prelazi iznos od 3% isporuka dobara i pruženih usluga (bez PDV) izvršenih za prethodnu godinu.'

Modelling choices.
* Situation: the food a VAT taxpayer donated in one calendar year (value without VAT, fening) and the value of its
  supplies of goods and services without VAT in the year st. 6 counts; whether the food is business goods given free as
  a donation; whether it went only to an intermediary registered for collecting and giving (food) aid (law: 'posrednicima
  u doniranju hrane registriranim za prikupljanje i pružanje humanitarne pomoći'; rulebook st. 3); whether it was given
  for the law's purposes; whether it meets the rulebook's near-expiry test (st. 2); whether the donor did business in the
  year before the donation year (st. 6). Conduct: the VAT base the donor reports on those donations.
* Law čl. 5 st. 2 tač. 3 is read as a permission: a donation it names is not a supply for consideration, so reporting no
  VAT base on it is lawful. The purposes ('u svrhu sprečavanja njenog uništavanja, zaštite okoliša i pomoći krajnjim
  primateljima') are a fact about the donation; the witness meets the rulebook's own objective test of the first of them
  (st. 2) and goes to a public kitchen that gives the food to people in need.
* Rulebook st. 6 is a duty: VAT is computed on the part of the year's donations above 3% of the supplies. 'Za prethodnu
  godinu' is read as the year before the March return, i.e. the donation year (a donor that did not trade the year
  before has no other supplies to count). On the other reading (the year before the donation year) the 3% is of nothing
  and the whole donation is taxed; the witness collides on both readings (`collide_other_reading`).
* The claim also covers donors that traded the year before: st. 5 recognises only 3%, and the excess falls back under law
  čl. 5 st. 1 as a deemed supply. That case rests on reading st. 5 as a cap on the non-taxable part (no sentence of the
  rulebook says so for them), so it is described in the finding but not formalized; st. 6 says it expressly.
* 3% is computed in whole fening, rounded down (exact for the witness).
* Bylaw against law, neither yields: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih0495

open BihLaw BihLaw.Patterns

/-- A VAT taxpayer's food donations of one calendar year. -/
structure Donations where
  /-- Business goods (food) of a VAT taxpayer given free as a donation (law čl. 5 st. 1 and st. 2 tač. 3). -/
  foodDonatedByTaxpayer : Bool
  /-- Given only to intermediaries registered for collecting and giving (food) aid (law čl. 5 st. 2 tač. 3; rulebook
  čl. 11a st. 1 and 3). -/
  toRegisteredIntermediary : Bool
  /-- Given to prevent its destruction, for the environment and to help the final recipients (law čl. 5 st. 2
  tač. 3). -/
  lawPurposes : Bool
  /-- At most five days (or 5% of the shelf life) remained to the expiry date (rulebook čl. 11a st. 2). -/
  nearExpiry : Bool
  /-- The donor did business in the year before the donation year (rulebook čl. 11a st. 6). -/
  tradedYearBefore : Bool
  /-- Value of the food donated in the year, without VAT (fening). -/
  donated : Nat
  /-- Value of the donor's supplies of goods and services, without VAT, in the year st. 6 counts (fening). -/
  supplies : Nat
  deriving Repr

/-- What the donor reports. -/
structure Report where
  /-- The VAT base reported on the year's food donations (fening). -/
  vatBase : Nat
  deriving DecidableEq, Repr

/-- 3% of the supplies, in whole fening (rounded down). -/
def cap (s : Donations) : Nat := s.supplies * 3 / 100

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

Conditions encoded: food of a taxpayer donated, for the law's purposes, only to registered intermediaries. Allowed: no
VAT base on it. -/
def notASupply : Norm Donations Report :=
  { source := lawSrc "čl. 5 st. 2 tač. 3"
    scope := fun s => s.foodDonatedByTaxpayer = true ∧ s.toRegisteredIntermediary = true ∧ s.lawPurposes = true
    deontic := .permission fun _ r => r.vatBase = 0 }

/-- Rulebook čl. 11a st. 6: "Porezni obveznik koji donira hranu, a nije poslovao u prethodnoj godini dužan je,
najkasnije u prijavi za mart naredne godine, izvršiti obračun PDV na razliku vrijednosti ukupne donacije koja prelazi
iznos od 3% isporuka dobara i pruženih usluga (bez PDV) izvršenih za prethodnu godinu.", with st. 1–3 (the donation, the
near-expiry test, the intermediary) and st. 5 (the 3%).

Conditions encoded: food of a taxpayer donated near its expiry to a registered intermediary, by a donor that did not
trade the year before. Fixed: the VAT base is the part of the donations above 3% of the supplies. -/
def taxTheExcess : Norm Donations Report :=
  { source := rulebookSrc "čl. 11a st. 6"
    scope := fun s => s.foodDonatedByTaxpayer = true ∧ s.toRegisteredIntermediary = true ∧ s.nearExpiry = true ∧
      s.tradedYearBefore = false
    deontic := .duty fun s r => r.vatBase = s.donated - cap s }

/-- Witness: a retailer that opened in 2025, with 1.000.000 KM of supplies in 2025, donated 50.000 KM of food in 2025. -/
def witness : Donations :=
  { foodDonatedByTaxpayer := true, toRegisteredIntermediary := true, lawPurposes := true, nearExpiry := true,
    tradedYearBefore := false, donated := (km 50000).val, supplies := (km 1000000).val }

/-- The rulebook's base for the witness: 20.000 KM. -/
theorem witness_base : witness.donated - cap witness = (km 20000).val := by decide

theorem collide : Collide taxTheExcess notASupply witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    ⟨⟨0⟩, rfl, fun h => absurd h (by decide)⟩⟩

/-- The witness in words: a supermarket company registered for VAT opened in January 2025 (it did not trade in 2024).
Its 2025 supplies were 1.000.000 KM without VAT. During 2025 it gave food worth 50.000 KM, each time with at most five
days left to the 'upotrijebiti do' date, to a non-profit public kitchen registered for collecting and distributing food
aid, which gave it to people in need. Under law čl. 5 st. 2 tač. 3 none of it is a supply for consideration, so it owes
no VAT on it. Under rulebook čl. 11a st. 6 it must, in its return for March 2026 at the latest, compute VAT on the
20.000 KM above 3% (30.000 KM) of its 2025 supplies. The rulebook forbids what the law allows. Both texts govern from
16.9.2023; the rulebook is a bylaw of the law and neither yields, so no reconciling rule decides (*lex superior* names the
law). -/
theorem conflict : GenuineConflict taxTheExcess notASupply :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- On the other reading of 'za prethodnu godinu' (the year before the donation year, in which this donor had no
supplies) the 3% is zero and the whole 50.000 KM is taxed; the collision remains. -/
theorem collide_other_reading : Collide taxTheExcess notASupply { witness with supplies := 0 } :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    ⟨⟨0⟩, rfl, fun h => absurd h (by decide)⟩⟩

/-- Control: donations within 3% of the supplies are untaxed under both texts; nothing collides. -/
theorem no_collision_within_cap (s : Donations) (h : s.donated ≤ cap s) : ¬ Collide taxTheExcess notASupply s := by
  intro ⟨_, _, r, hr, hn⟩
  apply hn
  change r.vatBase = s.donated - cap s
  change r.vatBase = 0 at hr
  omega

/-- Control: a donor that traded the year before is not under st. 6. -/
theorem no_collision_traded_before (s : Donations) (h : s.tradedYearBefore = true) :
    ¬ Collide taxTheExcess notASupply s := by
  intro ⟨⟨⟨_, _, _, ht⟩, _⟩, _⟩
  rw [h] at ht
  exact Bool.noConfusion ht

/-- Control: food given to someone other than a registered intermediary is under neither text. -/
theorem no_collision_unregistered (s : Donations) (h : s.toRegisteredIntermediary = false) :
    ¬ Collide taxTheExcess notASupply s := by
  intro ⟨⟨⟨_, hr, _⟩, _⟩, _⟩
  rw [h] at hr
  exact Bool.noConfusion hr

end BihLaw.Findings.Bih0495
