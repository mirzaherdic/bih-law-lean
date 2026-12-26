import BihLaw.Defeasible

/-!
# BIH-2073, cross-check (MH-1830)

Second formalization, written without reading `BihLaw.Findings.Bih2073` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1830 and the text in `corpus/`.

**The cantonal law** (Zakon o prostornom uređenju i građenju Županije Posavske). Čl. 62 st. 3: the investor pays the development
fee once all other conditions for the permit are met. St. 4: "Izuzetno, nadležna gradska/općinska služba i investitor mogu
ugovorom regulirati plaćanje iznosa u obrocima, pri čemu cjelokupni iznos mora biti uplaćen prije izdavanje odobrenja za uporabu
i početka korištenja objekta, ali ne duže od tri godine od dana izdavanja odobrenja za građenje." Čl. 127 st. 7: in the permit
procedure "Investitor je dužan da u roku od 10 dana po prijemu rješenja dostavi dokaze da su plaćeni troškovi uređenja
građevinskog zemljišta, naknada za pogodnost i naknada za korištenje građevinskog zemljišta ili kopiju ugovora sa gradom/općinom
o plaćanju iznosa na rate do završetka gradnje građevine, ukoliko postoji takva mogućnost." The contract stands in place of the
proof of payment, and its term runs from the permit, so the permit precedes payment; st. 2 has it issued when the conditions are
met. 'Ukoliko postoji takva mogućnost' is read of the possibility čl. 62 st. 4 gives, which the contract itself shows. Čl. 125 st. 2
i) lists proof of payment only 'po pravilu'; čl. 127 st. 7 says what may replace it.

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
cantonal law of 2016 itself still speaks of land to be allotted 'na korištenje radi građenja' (čl. 73 st. 1) and accepts the
right of use as proof of the right to build (čl. 126 st. 1).
The allottee loses the right if no permit is requested within a year of the allotment becoming final (čl. 49 st. 1), which a
decision establishes (čl. 50 st. 1): the witness asks in time.

**Priority.** Cantonal law against federal law: two legal orders, so neither the special nor the later norm settles it.
Čl. 62 st. 1 says the fee 'regulirana je Zakonom o građevinskom zemljištu'. That names the law the fee rests on; it is no
clause giving way to it ('ako … nije drugačije određeno'), and st. 4 states its own exception on when the fee is paid. The general
item 'drugi prilozi određeni posebnim zakonom' (čl. 125 st. 2 l) is about further attachments, not the fee, which the act settles itself.
So no `yields` is set.
-/

namespace BihLaw.Findings.Bih2073CrossCheck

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
  /-- the other fees the article names (benefit and use of building land, čl. 127 st. 7) are paid -/
  otherFeesPaid : Bool
  /-- the investor submits an instalment contract for the development fee with the city or municipal service -/
  contract : Bool
  /-- under the contract the whole sum is due before the use permit and the first use of the building -/
  dueBeforeUse : Bool
  /-- under the contract the last instalment is due so many years after the permit is issued -/
  lastDueYears : Nat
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

/-- Čl. 62 st. 4 and čl. 127 st. 7: an investor in an urban area who has met every other condition, paid the other fees, and submits an
instalment contract whose whole sum is due before use and within three years of the permit. The permit may be issued. -/
def permitOnContract : Norm Situation Conduct where
  source :=
    { jurisdiction := .canton "Posavski", rank := .law
      act := "Zakon o prostornom uređenju i građenju Županije Posavske"
      gazette := "Narodne novine Županije Posavske 6/16, 10/19, 9/24"
      article := "čl. 62 st. 4; čl. 127 st. 7" }
  enacted := 20160726
  scope s := s.urbanArea = true ∧ s.otherConditions = true ∧ s.otherFeesPaid = true ∧ s.contract = true ∧
    s.dueBeforeUse = true ∧ s.lastDueYears ≤ 3 ∧ 20160726 ≤ s.day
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

/-- An allotment that became final at the end of 2015, after proceedings begun under the old rules; the investor asked for the
permit in the summer of 2016. On 1. 10. 2016 the fee for the land and the other fees are paid, every other condition is met, and for
the development fee the investor submits a contract with instalments over two years, all due before use. Nothing of it is paid. -/
def witness : Situation := ⟨true, true, true, true, true, false, true, true, true, 2, true, 20161001⟩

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

end BihLaw.Findings.Bih2073CrossCheck
