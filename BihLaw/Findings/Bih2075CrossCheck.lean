import BihLaw.Defeasible

/-!
# BIH-2075, cross-check (MH-1830)

Second formalization, written without reading `BihLaw.Findings.Bih2075` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1830 and the text in `corpus/`.

**The cantonal law** (Zakon o prostornom uređenju Kantona Sarajevo). Čl. 46 st. 3: the investor pays the development fee once all
other conditions for the permit are met. St. 5: "Izuzetno, nadležna služba i investitor mogu ugovorom regulisati plaćanje iznosa u
ratama u skladu sa odlukom o građevinskom zemljištu općine." St. 6: "Ugovor iz stava (5) ovog člana smatra se dokazom za donošenje
odobrenja za građenje." The contract is thus the proof the permit needs for this fee (čl. 73 st. 2 j with čl. 59 st. 1 i), and the
permit may be issued before it is paid. St. 6 makes the contract count as proof for the cantonal procedure; it cannot make it the
proof 'da je platilo' that the federal law asks for, since a contract to pay later shows that the fee is not yet paid.

**The federal law** (Zakon o građevinskom zemljištu FBiH). Čl. 62 st. 4: "Licu kome je dodijeljeno gradsko građevinsko zemljište ne
može se izdati odobrenje za građenje, niti se može izvršiti uknjižba prava korišćenja zemljišta radi građenja u katastru
nekretnina, odnosno u zemljišnoj knjizi, dok ne podnese dokaz da je platilo naknadu za zemljište i naknadu za uređenje zemljišta."
The land is town building land (čl. 2 st. 1, čl. 12), and by čl. 78 the rules on it reach other building land too. The person is
one to whom land was allotted; a former owner building on the priority right (čl. 62 st. 2) is not named in st. 4. A fee that
is not owed needs no proof: an allottee who develops the land pays no development fee (čl. 72 st. 2), and an allotment under
čl. 90 is free of the fee in the case of čl. 91. The law has no instalments; čl. 63 st. 6 allows no other release and puts
contrary regulations out of force.

**Allotment and the Zakon o stvarnim pravima (66/13, 100/13).** From the start of its application rules that dispose of
state-owned land differently no longer apply (čl. 370 st. 1), so new land is not allotted in this way. That does not empty the
claim: čl. 62 st. 4 speaks of a person to whom land *was* allotted and of the permit, not of disposal of land; no provision of
the property law regulates proof of the fees, so čl. 371 st. 3 is not triggered; and proceedings on acquiring rights begun
before are finished under the old rules (čl. 372). The
cantonal law of 2017 still lists 'pravosnažna odluka o dodjeli zemljišta investitoru na korištenje radi građenja' among the proofs
of the right to build (čl. 74 st. 1 c). It governs requests made after it entered into force (čl. 178 st. 3).
The allottee loses the right if no permit is requested within a year of the allotment becoming final (čl. 49 st. 1), which a
decision establishes (čl. 50 st. 1): the witness asks in time.

**Priority.** Cantonal law against federal law: two legal orders, so neither the special nor the later norm settles it.
Čl. 46 names no law it gives way to. Čl. 68 st. 1 (permits agree with 'posebnim zakonima') and čl. 73 st. 2 k ('dokazi određeni
posebnim propisima') are general; for this fee st. 6 says itself what counts as proof. So no `yields` is set.
-/

namespace BihLaw.Findings.Bih2075CrossCheck

open BihLaw

/-- An investor's request for a building permit in the canton. Days are `YYYYMMDD`. -/
structure Situation where
  /-- building land, town or other, was allotted to the investor for building (federal law čl. 62 st. 1 and 4, čl. 78) -/
  allotted : Bool
  /-- the land is in an urban area, where the cantonal chapter on developing building land applies -/
  urbanArea : Bool
  /-- the investor owes the fee for the allotted land (not in the case of federal law čl. 91) -/
  landFeeOwed : Bool
  /-- proof that the fee for the allotted land was paid is submitted -/
  landFeePaid : Bool
  /-- the investor owes the fee for developing the land (not in the case of federal law čl. 72 st. 2) -/
  devFeeOwed : Bool
  /-- proof that the whole fee for developing the land was paid is submitted -/
  devFeePaid : Bool
  /-- the investor submits an instalment contract for the development fee with the competent service -/
  contract : Bool
  /-- the municipality's decision on building land provides for such instalments (čl. 46 st. 5) -/
  municipalDecision : Bool
  /-- the day the permit was requested (čl. 178) -/
  requested : Nat
  /-- every other condition for the permit is met -/
  otherConditions : Bool
  /-- the day the request is decided -/
  day : Nat
  deriving DecidableEq, Repr

/-- What the authority does with the request. -/
inductive Conduct where
  | issuePermit
  | withholdPermit
  deriving DecidableEq, Repr

/-- Čl. 46 st. 5 and 6: an investor in an urban area who has met every other condition and submits an instalment contract made
in line with the municipal decision; the request was made after the law entered into force (čl. 178 st. 3). The contract is the
proof for the permit, which may be issued. -/
def permitOnContract : Norm Situation Conduct where
  source :=
    { jurisdiction := .canton "Sarajevo", rank := .law
      act := "Zakon o prostornom uređenju Kantona Sarajevo"
      gazette := "Službene novine Kantona Sarajevo 24/17, 1/18"
      article := "čl. 46 st. 6; čl. 46 st. 5" }
  enacted := 20170630
  scope s := s.urbanArea = true ∧ s.otherConditions = true ∧ s.contract = true ∧ s.municipalDecision = true ∧
    20170630 ≤ s.requested ∧ s.requested ≤ s.day
  deontic := .permission fun _ c => c = .issuePermit

/-- Čl. 62 st. 4: the investor was allotted the land. No permit until proof that both fees, where owed, were paid. -/
def noPermitBeforePayment : Norm Situation Conduct where
  source :=
    { jurisdiction := .fbih, rank := .law
      act := "Zakon o građevinskom zemljištu Federacije Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 67/05, 94/18 (presuda Ustavnog suda FBiH)"
      article := "čl. 62 st. 4" }
  enacted := 20051130
  scope s := s.allotted = true ∧ 20051130 ≤ s.day
  deontic := .duty fun s c => c = .issuePermit →
    (s.landFeeOwed = true → s.landFeePaid = true) ∧ (s.devFeeOwed = true → s.devFeePaid = true)

/-- An allotment that became final early in 2017, after proceedings begun under the old rules. The investor asks for the permit on
1. 9. 2017. On 25. 9. 2017 the fee for the land is paid, every other condition is met, and for the development fee the investor
submits an instalment contract made under the municipal decision. Nothing of it is paid. -/
def witness : Situation := ⟨true, true, true, true, true, false, true, true, 20170901, true, 20170925⟩

theorem unsettled : ¬ Settled permitOnContract noPermitBeforePayment ∧ ¬ Settled noPermitBeforePayment permitOnContract :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- For the investor of `witness` the cantonal law lets the authority issue the permit on the contract; the federal law forbids
it, since the development fee is owed and has not been paid. -/
theorem conflict : GenuineConflict permitOnContract noPermitBeforePayment :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl (by simp [permitOnContract, witness]),
      Norm.applies_of_no_exceptions rfl (by simp [noPermitBeforePayment, witness]),
      .issuePermit, rfl, fun hc => by have := (hc rfl).2 rfl; cases this⟩,
    unsettled⟩

/-- Once every fee owed is paid, the two do not collide: the clash is only the permit before payment. -/
theorem no_collision_when_paid {s : Situation} (hl : s.landFeePaid = true) (hd : s.devFeePaid = true) :
    ¬ Collide permitOnContract noPermitBeforePayment s :=
  fun ⟨_, _, _, _, hn⟩ => hn (fun _ => ⟨fun _ => hl, fun _ => hd⟩)

/-- An investor building on land that was not allotted is outside the federal ban, so there the contract is no defect. -/
theorem no_collision_without_allotment {s : Situation} (h : s.allotted = false) :
    ¬ Collide permitOnContract noPermitBeforePayment s := by
  intro ⟨_, hb, _⟩
  have := hb.1.1
  rw [h] at this
  cases this

end BihLaw.Findings.Bih2075CrossCheck
