import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0503, cross-check (MH-566)

Second formalization, written without reading `BihLaw.Findings.Bih0503` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-566 and the texts in
`corpus/state/zakon-o-porezu-na-dodatu-vrijednost/` and
`corpus/state/pravilnik-o-primjeni-zakona-o-porezu-na-dodatu-vrijednost/`.

**The texts.**

* Zakon o porezu na dodatu vrijednost čl. 54a (inserted by 20/25):
  st. 1 "Punoljetno fizičko lice koje je državljanin Bosne i Hercegovine sa stalnim mjestom prebivališta u Bosni i
  Hercegovini, koje je kupac stambenog objekta, ima pravo na povrat PDV-a prilikom kupovine prvog stambenog
  objekta."; st. 2 "Stambenim objektom iz stava 1. ovog člana smatraju se novoizgrađeni individualni stambeni
  objekat i/ili ekonomski djeljiva cjelina u okviru novoizgrađenog kolektivnog stambenog objekta na teritoriji
  Bosne i Hercegovine namijenjeni za stanovanje."; st. 3 certificates proving "ispunjavanje uslova iz st. 1. i 2."
  come from the competent bodies; st. 4 subsequent assessment where the article was breached; st. 5 "Propise kojima
  će se bliže regulirati uslovi i način povrata PDV-a donosi Upravni odbor UIO." The article sets no limit of area,
  price or amount.
* Pravilnik o primjeni Zakona o PDV čl. 105a: st. 1 the right "iz člana 54a. Zakona o PDV-u" for the buyer of a
  first flat whose supply is subject to VAT; st. 2 "prvi stan" (first acquisition, or none owned in the past seven
  years); st. 3 "Pravo iz stava (1) ovog člana kupac može ostvariti za površinu stana do 40 m², a ukoliko se odluči
  da to pravo koristi i za članove njegovog porodičnog domaćinstva tada se površina može uvećati za 15 m² po
  članu."; st. 5 "Ukoliko kupac kupuje stan čija površina je veća od površine za koju, prema stavu (3) ovog člana
  ima pravo na povrat PDV-a, pravo na povrat PDV-a može da ostvari srazmjerno do iznosa PDV-a koji odgovara
  površini stana iz stava (3) ovog člana …"; st. 6 conditions (no other flat in seven years, the seller reported
  and paid the VAT, the price paid in full, …); st. 9 exclusions; st. 17 a maximum price (the average price of the
  statistics agency's last quarterly bulletin) and st. 18 a maximum refund (14,5299 % of that price times 55 m²).

**Readings.**

* *The law's right is a refund of the VAT on the purchase*, all of it: "pravo na povrat PDV-a prilikom kupovine".
  The UIO's correlative duty is to refund that VAT (`lawRefund`).
* *st. 5 of the law* lets the Governing Board regulate "bliže … uslovi i način povrata": the conditions the law sets
  and the procedure. It is not read as leave to narrow the right by area or amount, and it does not make the law's
  norm yield to the Pravilnik ('ako … nije drugačije određeno' is not written). On the other reading (the
  delegation covers caps) there would be no conflict; that is a question of the delegation's reach, not of the
  formalization.
* *Pravilnik st. 3 and 5* bound the refund by the share of the VAT that the allowed area bears to the flat's area
  (`refund · area ≤ VAT · allowed area`); st. 17 and 18 add two further ceilings, here amounts given with the
  situation (`capSt17`, `capSt18`), which the witness does not reach.
* The Pravilnik's conditions (st. 1, 2, 6, no exclusion of st. 9) are all put in its norm; the witness meets
  every one, and the law's, so no condition of either removes the case.

**The witness.** An adult citizen resident in BiH, who has never owned a home, buys a new 60 m² flat with
no household members claimed, pays the price in full, and the seller reports and pays VAT of
30.000 KM. The law gives a refund of 30.000 KM; the Pravilnik at most 20.000 KM (40/60 of it).
-/

namespace BihLaw.Findings.Bih0503CrossCheck

open BihLaw

/-- A purchase of a home and its buyer. Amounts in fening, areas in whole m². -/
structure Situation where
  /-- "punoljetno fizičko lice" -/
  adult : Bool
  /-- "državljanin Bosne i Hercegovine" -/
  citizen : Bool
  /-- "sa stalnim mjestom prebivališta u Bosni i Hercegovini" -/
  residentBiH : Bool
  /-- the person is the buyer ("kupac stambenog objekta") -/
  buyer : Bool
  /-- a newly built individual home or economically divisible unit of a newly built collective building, in BiH,
  for housing (law st. 2, Pravilnik st. 2) -/
  newBuiltHome : Bool
  /-- the buyer's first home: owned no home before (law "prvog"; Pravilnik st. 2 and st. 6 a, d) -/
  firstHome : Bool
  /-- the supply is subject to VAT, and the seller reported and paid it (Pravilnik st. 1, st. 6 b) -/
  vatChargedAndPaid : Bool
  /-- the agreed price with VAT was paid in full (Pravilnik st. 6 c) -/
  pricePaid : Bool
  /-- an exclusion of Pravilnik st. 9 holds (earlier refund, fraud, …) -/
  excludedSt9 : Bool
  /-- the flat's area in m² -/
  area : Nat
  /-- household members for whom the buyer uses the right (Pravilnik st. 3) -/
  members : Nat
  /-- the VAT on the purchase -/
  vat : Nat
  /-- the ceiling that follows from st. 17's maximum price -/
  capSt17 : Nat
  /-- st. 18's maximum refund -/
  capSt18 : Nat

/-- The UIO's decision: the VAT refunded. -/
structure Conduct where
  refund : Nat

def zpdv (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25", article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 93/05, 21/06, 60/06, 6/07, 100/07, 35/08, 65/10, 85/17, 44/20, 47/22, 87/22, 62/23, 25/25, 45/26",
    article }

/-- The law's conditions (čl. 54a st. 1 and 2), and that VAT was charged on the purchase. -/
def LawCase (s : Situation) : Prop :=
  s.adult = true ∧ s.citizen = true ∧ s.residentBiH = true ∧ s.buyer = true ∧ s.newBuiltHome = true ∧
    s.firstHome = true ∧ s.vatChargedAndPaid = true

/-- The area st. 3 allows: 40 m² and 15 m² per household member claimed. -/
def allowedArea (s : Situation) : Nat := 40 + 15 * s.members

/-- čl. 54a st. 1 and 2: the buyer "ima pravo na povrat PDV-a prilikom kupovine prvog stambenog objekta".
Conditions: adult, BiH citizen, permanent residence in BiH, buyer, a newly built home in BiH for housing, the
first; VAT charged on it. The UIO refunds the VAT. -/
def lawRefund : Duty Situation Conduct :=
  { source := zpdv "čl. 54a st. 1"
    applies := LawCase
    compliant := fun s c => c.refund = s.vat }

/-- Pravilnik čl. 105a st. 3 and 5 (with st. 17 and 18): where the flat is larger than the allowed area, the
refund is at most the VAT share of the allowed area, and within the two ceilings. Conditions: the law's, the
price paid (st. 6 c), no exclusion of st. 9, and an area above the allowed one (st. 5). -/
def bylawCap : Duty Situation Conduct :=
  { source := pravilnik "čl. 105a st. 5"
    applies := fun s => LawCase s ∧ s.pricePaid = true ∧ s.excludedSt9 = false ∧ allowedArea s < s.area
    compliant := fun s c => c.refund * s.area ≤ s.vat * allowedArea s ∧ c.refund ≤ s.capSt17 ∧
      c.refund ≤ s.capSt18 }

def a : Norm Situation Conduct := lawRefund.toNorm
def b : Norm Situation Conduct := bylawCap.toNorm

/-- A first-time buyer alone, a new 60 m² flat, VAT 30.000 KM, both bulletin ceilings at 100.000 KM. -/
def witness : Situation :=
  { adult := true, citizen := true, residentBiH := true, buyer := true, newBuiltHome := true,
    firstHome := true, vatChargedAndPaid := true, pricePaid := true, excludedSt9 := false,
    area := 60, members := 0, vat := 3000000, capSt17 := 10000000, capSt18 := 10000000 }

/-- Wherever both govern and VAT was charged, no refund meets both: the full VAT exceeds the area share. -/
theorem clash_of (s : Situation) (hv : 0 < s.vat) (ha : allowedArea s < s.area) :
    ∀ c : Conduct, ¬ (c.refund = s.vat ∧ c.refund * s.area ≤ s.vat * allowedArea s) := by
  intro c ⟨h1, h2⟩
  rw [h1] at h2
  exact absurd h2 (Nat.not_le_of_lt (Nat.mul_lt_mul_of_pos_left ha hv))

theorem collision : DutyConflict lawRefund bylawCap :=
  ⟨witness, ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩, ⟨⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩, rfl, rfl, by decide⟩,
    fun c ⟨h1, h2, _⟩ => clash_of witness (by decide) (by decide) c ⟨h1, h2⟩⟩

theorem rank_ne : a.source.rank ≠ b.source.rank := by decide

/-- A law against its bylaw, neither yielding: the conflict is genuine. -/
theorem conflict : GenuineConflict a b := by
  obtain ⟨s, hc⟩ := (dutyConflict_iff _ _).mp collision
  exact ⟨s, hc, unsettled_of_rank_ne rank_ne (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0503CrossCheck
