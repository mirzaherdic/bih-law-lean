import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-0503: VAT refund on a first newly built home: the VAT on the purchase (Zakon o PDV čl. 54a st. 1–2) vs only the share for 40 m² plus 15 m² per household member (Pravilnik o primjeni Zakona o PDV čl. 105a st. 3 and 5)

Zakon o porezu na dodatu vrijednost (BiH; Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25; the
Parliamentary Assembly's unofficial consolidated text of April 2025, compared with 46/23, 80/23 and 20/25). čl. 54a was
inserted by 20/25. The Governing Board of the Indirect Taxation Authority's Pravilnik o primjeni Zakona o porezu na
dodatu vrijednost (Službeni glasnik BiH 93/05 … 25/25, 45/26; 93/05 with the thirteen amending rulebooks applied in
`corpus/`); čl. 105a was inserted by 45/26 čl. 1 (published 30. 6. 2026). Formalized in MH-553.

Law čl. 54a (paragraphs not numbered, cited by position): st. 1 'Punoljetno fizičko lice koje je državljanin Bosne i
Hercegovine sa stalnim mjestom prebivališta u Bosni i Hercegovini, koje je kupac stambenog objekta, ima pravo na povrat
PDV-a prilikom kupovine prvog stambenog objekta.'; st. 2 'Stambenim objektom iz stava 1. ovog člana smatraju se
novoizgrađeni individualni stambeni objekat i/ili ekonomski djeljiva cjelina u okviru novoizgrađenog kolektivnog
stambenog objekta na teritoriji Bosne i Hercegovine namijenjeni za stanovanje.'; st. 5 'Propise kojima će se bliže
regulirati uslovi i način povrata PDV-a donosi Upravni odbor UIO.'
Rulebook čl. 105a st. 3: 'Pravo iz stava (1) ovog člana kupac može ostvariti za površinu stana do 40 m², a ukoliko se
odluči da to pravo koristi i za članove njegovog porodičnog domaćinstva tada se površina može uvećati za 15 m² po
članu.'; st. 5: 'Ukoliko kupac kupuje stan čija površina je veća od površine za koju, prema stavu (3) ovog člana ima
pravo na povrat PDV-a, pravo na povrat PDV-a može da ostvari srazmjerno do iznosa PDV-a koji odgovara površini stana iz
stava (3) ovog člana za koju kupovinu ispunjava uvjete, a u skladu sa obračunskim vrijednostima određenim u stavu (18)
ovog člana.'; st. 12: UIO decides on the request 'rješenjem'. St. 17–18 cap the refund further (the average price of a
flat × 55 m², at the converted rate 14,5299 %); that cap can only lower the refund and is not modelled.

Modelling choices.
* Situation: a request for the refund, decided by UIO after 45/26 came into force; the buyer's personal conditions
  (adult, BiH citizen, permanent residence in BiH), whether the home is newly built and residential, whether it is the
  buyer's first (owned no home before; the rulebook's seven-year look-back, st. 2 and 6 a, is then met too), the
  conditions of rulebook st. 6 b–c (the seller reported and paid the VAT; the price paid in full), the area in m², the
  household members the buyer claims for, and the VAT charged in the price, in fening. Conduct: the refund UIO grants,
  in fening.
* Law čl. 54a st. 1 grants a right to 'povrat PDV-a prilikom kupovine': read as the VAT charged on that purchase, and
  encoded in its weakest form, a floor (UIO must refund at least the VAT charged), so that the collision does not rest
  on the law forbidding a larger refund. The law sets no limit of area, price or amount. Its st. 5 delegates 'bliže'
  rules on the 'uslovi i način' of the refund: read as rules that work out the conditions st. 1–2 set and the procedure,
  not as leave to cut down the amount st. 1 grants. That is a reading; if the delegation of 'uslovi' covered limits on
  the amount, the rulebook would not contradict the law.
* Rulebook st. 3 with st. 5 is a duty (a ceiling): above the area allowed (40 m², plus 15 m² per member claimed for),
  the refund may not exceed the share of the VAT that the allowed area bears to the flat's area ('srazmjerno'), rounded
  down to the fening.
* Bylaw against law, neither yields: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih0503

open BihLaw BihLaw.Patterns

/-- A request for the refund of the VAT on a first home, as UIO decides it. -/
structure Request where
  /-- The buyer is an adult natural person, a BiH citizen with permanent residence in BiH. -/
  adultCitizenResident : Bool
  /-- The home is a newly built individual home or an economically divisible unit of a newly built collective
  residential building in BiH, intended for living (law čl. 54a st. 2, rulebook čl. 105a st. 2). -/
  newlyBuiltResidential : Bool
  /-- It is the buyer's first home: the buyer has never owned, co-owned or jointly owned a home in BiH. -/
  firstHome : Bool
  /-- Rulebook st. 6 b and c: the seller reported and paid the VAT; the price with VAT was paid in full. -/
  sellerPaidAndPricePaid : Bool
  /-- Area of the flat in m². -/
  area : Nat
  /-- Household members the buyer claims for (rulebook st. 3, 4, 6 d). -/
  members : Nat
  /-- The VAT charged in the price, in fening. -/
  vat : Nat
  deriving Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 93/05, 21/06, 60/06, 6/07, 100/07, 35/08, 65/10, 85/17, 44/20, 47/22, 87/22, 62/23, 25/25, 45/26",
    article }

/-- The area the rulebook allows: 40 m² plus 15 m² per member claimed for (st. 3). -/
def allowedArea (r : Request) : Nat := 40 + 15 * r.members

/-- The share of the VAT that the allowed area bears to the flat's area, in fening, rounded down (st. 5). -/
def proportionalVat (r : Request) : Qty .fening := ⟨r.vat * allowedArea r / r.area⟩

/-- Law čl. 54a st. 1: "Punoljetno fizičko lice koje je državljanin Bosne i Hercegovine sa stalnim mjestom
prebivališta u Bosni i Hercegovini, koje je kupac stambenog objekta, ima pravo na povrat PDV-a prilikom kupovine prvog
stambenog objekta." St. 2 (the home: newly built, intended for living).

Conditions encoded: an adult BiH citizen resident in BiH; a newly built residential home; the buyer's first. Compliant:
a refund of at least the VAT charged on the purchase. -/
def lawRefund : Norm Request (Qty .fening) :=
  { source := lawSrc "čl. 54a st. 1"
    scope := fun r => r.adultCitizenResident = true ∧ r.newlyBuiltResidential = true ∧ r.firstHome = true
    deontic := atLeast fun r => ⟨r.vat⟩ }

/-- Rulebook čl. 105a st. 5 (with st. 3): "Ukoliko kupac kupuje stan čija površina je veća od površine za koju, prema
stavu (3) ovog člana ima pravo na povrat PDV-a, pravo na povrat PDV-a može da ostvari srazmjerno do iznosa PDV-a koji
odgovara površini stana iz stava (3) ovog člana …"

Conditions encoded: the conditions of st. 1–2 and 6 a–c (an adult BiH citizen resident in BiH; a newly built
residential first home; the seller paid the VAT and the price was paid); a flat larger than the allowed area. Compliant:
a refund of at most the proportional share. -/
def rulebookCap : Norm Request (Qty .fening) :=
  { source := rulebookSrc "čl. 105a st. 5"
    scope := fun r => r.adultCitizenResident = true ∧ r.newlyBuiltResidential = true ∧ r.firstHome = true ∧
      r.sellerPaidAndPricePaid = true ∧ allowedArea r < r.area
    deontic := atMost proportionalVat }

/-- Witness: a buyer living alone buys a newly built 70 m² flat with 17.000,00 KM of VAT in the price. -/
def witness : Request :=
  { adultCitizenResident := true, newlyBuiltResidential := true, firstHome := true, sellerPaidAndPricePaid := true,
    area := 70, members := 0, vat := 1700000 }

theorem collide : Collide lawRefund rulebookCap witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, by decide⟩,
    clash_atLeast_atMost (by decide)⟩

/-- The witness in words: an adult BiH citizen resident in BiH, living alone and never having owned a home, buys a
newly built 70 m² flat in 2026 from a seller who reports and pays the VAT, pays the full price, which includes
17.000,00 KM of VAT, and asks UIO for the refund after 45/26 came into force. Law čl. 54a st. 1 gives the buyer the
refund of the VAT on the purchase, 17.000,00 KM. Rulebook čl. 105a st. 3 and 5 allow at most 40/70 of it, 9.714,28 KM.
UIO's decision fixes one amount: no amount honours both. The rulebook is a bylaw of the law and neither yields, so no
reconciling rule decides (*lex superior* names the law). -/
theorem conflict : GenuineConflict lawRefund rulebookCap :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: a flat no larger than the allowed area is outside st. 5, and nothing collides there (st. 17–18, not
modelled, may still cap it). -/
theorem no_collision_within_area (r : Request) (h : r.area ≤ allowedArea r) :
    ¬ Collide lawRefund rulebookCap r := by
  intro ⟨_, ⟨⟨_, _, _, _, hlt⟩, _⟩, _⟩
  omega

end BihLaw.Findings.Bih0503
