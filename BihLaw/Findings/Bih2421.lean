import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2421: floor of a Bosansko-podrinjski police officer's basic salary: 50 % of the average net salary is paid (decree čl. 7 st. 2–3) vs 70 %, with which the cantonal rule must be aligned (FBiH čl. 31 st. 1, 6 st. 3–4)

Formalized in MH-1833. The conflict rests on the open term of BIH-1310, BIH-1410 and BIH-1742: what 'usklađen' asks of a figure.

Uredba o plaćama, naknadama i platnoj listi policijskih službenika (Službene novine Bosansko-podrinjskog kantona Goražde 6/22, 16/23; "decree"), čl. 7:
* st. 1: the basic salary 'utvrđuje se množenjem osnovice za obračun plaće i boda za obračun plaće iz člana 6. ove Uredbe sa vrijednosti koeficijenta
  platnog razreda u koji je razvrstan čin policijskog službenika.'
* st. 2: 'Osnovna plaća ne može biti manja od 50% prosječne neto plaće isplaćene u Federaciji Bosne i Hercegovine … prema posljednjem objavljenom
  statističkom podatku.'
* st. 3: 'U slučaju da množenjem utvrđene osnovice za obračun plaće i pripadajućeg koeficijenta platnog razreda osnovna plaća iznosi manje od 50%
  prosječne plaće iz stava (2) ovog člana, policijskom službeniku se isplaćuje plaća u skladu sa osnovnom plaćom utvrđenom u navedenom postotku.'

Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine (Službene novine Federacije BiH 45/10; "FBiH"):
* čl. 31 st. 1: the pay of cantonal police officers 'utvrdit će se kantonalnim propisom koji će … biti usklađen sa članom 3. stav 2. i čl. 6., 7. i 9.
  ovog zakona.'
* čl. 6 st. 3: 'Osnovna plaća ne može biti manja od 70 % od prosječne netoplaće isplaćene u Federaciji Bosne i Hercegovine …'
* čl. 6 st. 4: 'U slučaju da množenjem utvrđene osnovice i pripadajućeg koeficijenta osnovna plaća iznosi manje od 70 % od prosječne plaće,
  policijskom službeniku će se isplatiti plaća u navedenom postotku.'

**Not BIH-1411.** That law gave only the way to calculate and was silent on a floor. This decree says when something else than the product is paid, and
how much: below 50 % the 50 % (st. 3). An order to pay 50 % leaves no room for 70 %. Where the product lies between the two floors, st. 3 is not reached and
st. 1 makes the product the basic salary; that the product is then what is paid follows from st. 1 and 3 together (`collide_2025`), a step weaker than st. 3.
St. 2 alone collides with nothing: two floors (`floors_alone_compatible`).

**Why an open term.** As in BIH-1410: čl. 31 st. 1 names the articles with which the cantonal rule must be 'usklađen', and čl. 6 st. 3–4 states one figure;
but it leaves the 'visina' of the pay to the canton, and the Constitutional Court of FBiH upheld čl. 31 to 35 as a frame of principles (U-36/11, which
does not settle the point: MH-1577). If only a floor is asked for, whatever its height, nothing collides (`compatible_if_elements_only`).

Modelling choices.
* Situation: one month's pay data of a full-time officer without a year of service, on a post of the officer's own rank (so čl. 7 st. 5–6 of the decree do not
  apply). The figure in both rules is the same published average.
* Nats are in 1/10 000 KM, so that base (KM) x point (hundredths) x coefficient (hundredths) and the percentages are exact.
* Conduct: the amount paid as basic salary.
* The federal rule is transposed: the product of čl. 6 st. 4 is the canton's own product, since the canton pays by its own base (FBiH čl. 31, 32).
* The cap of FBiH čl. 33 st. 1 (90 % of the federal salary) is left out. With a federal base of 350 KM or more it is above 700 KM for the witness.
-/

namespace BihLaw.Findings.Bih2421

open BihLaw

/-- One month's pay data of a full-time officer without a year of service, on a post of the own rank. -/
structure Month where
  /-- the latest published average net salary in the Federation, in KM -/
  average : Nat
  /-- 'osnovica za obračun plaće', in KM -/
  base : Nat
  /-- 'bod za obračun plaće', in hundredths -/
  point : Nat
  /-- the coefficient of the rank, in hundredths (decree čl. 8) -/
  coefficient : Nat
  deriving Repr

/-- Base times point times coefficient, in 1/10 000 KM. -/
def product (m : Month) : Nat := m.base * m.point * m.coefficient

/-- `p` % of the average net salary, in 1/10 000 KM. -/
def percent (p : Nat) (m : Month) : Nat := p * 100 * m.average

def decreeSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .bylaw,
    act := "Uredba o plaćama, naknadama i platnoj listi policijskih službenika",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 6/22, 16/23", article }

def fbihSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 45/10", article }

/-- FBiH čl. 31 st. 1: held to be met when the alignment with čl. 6 covers the figure of 70 %, not only the element (a floor tied to the average). -/
def alignedInFloor : OpenTerm Month :=
  { term := "biti usklađen sa članom 3. stav 2. i čl. 6., 7. i 9. ovog zakona"
    source := fbihSource "čl. 31 st. 1"
    decidedBy := "the Constitutional Court of FBiH or the court deciding a dispute on the officer's salary"
    why := "the law does not say whether a cantonal rule is aligned only when it keeps the floor of 70 % of the average, or also with the same elements and another floor" }

/-- Decree čl. 7 st. 3 (quoted above): the 50 % is paid.

Condition encoded: the product is below 50 % of the average. -/
def cantonalFloorPaid : Norm Month Nat :=
  { source := decreeSource "čl. 7 st. 3"
    enacted := 20220716
    scope := fun m => product m < percent 50 m
    deontic := .duty fun m c => c = percent 50 m }

/-- Decree čl. 7 st. 1 (quoted above): the basic salary is the product. St. 3 is its exception. -/
def cantonalProduct : Norm Month Nat :=
  { source := decreeSource "čl. 7 st. 1"
    enacted := 20220716
    scope := fun _ => True
    exceptions := [{ source := decreeSource "čl. 7 st. 3", holds := fun m => product m < percent 50 m }]
    deontic := .duty fun m c => c = product m }

/-- FBiH čl. 6 st. 4 with čl. 31 st. 1 (quoted above): the 70 % is paid.

Conditions encoded: the product is below 70 % of the average; 'usklađen' covers the figure (open term). -/
def federalFloorPaid : Norm Month Nat :=
  { source := fbihSource "čl. 31 st. 1"
    enacted := 20100730
    scope := fun m => alignedInFloor.Holds m ∧ product m < percent 70 m
    deontic := .duty fun m c => c = percent 70 m }

/-- Figures for illustration: average 1.000 KM, base 180 KM, point 1, rank policajac (2,70): a product of 486 KM. -/
def witness : Month := { average := 1000, base := 180, point := 100, coefficient := 270 }

theorem unsettled {a b : Norm Month Nat} (h : a.source.jurisdiction ≠ b.source.jurisdiction)
    (ha : ¬ a.yields b.source) (hb : ¬ b.yields a.source) : ¬ Settled a b ∧ ¬ Settled b a :=
  unsettled_of_order_ne h ha hb

/-- Whenever the product is below 50 % of the average, the two orders to pay collide, if 'usklađen' covers the figure. -/
theorem collide_of_low (m : Month) (h : Determined [alignedInFloor] m) (hp : product m < percent 50 m) :
    Collide cantonalFloorPaid federalFloorPaid m := by
  have hlt : percent 50 m < percent 70 m := by
    unfold percent at hp ⊢
    omega
  refine ⟨Norm.applies_of_no_exceptions rfl hp,
    Norm.applies_of_no_exceptions rfl ⟨h alignedInFloor (List.mem_singleton.2 rfl), Nat.lt_trans hp hlt⟩, ?_⟩
  intro c ⟨h₁, h₂⟩
  have e₁ : c = percent 50 m := h₁
  have e₂ : c = percent 70 m := h₂
  omega

/-- A policajac whose product is 486 KM with an average of 1.000 KM: the decree orders 500 KM to be paid, the federal law, **if** 'usklađen' covers the
figure, 700 KM. No rule of either legal order makes one give way. -/
theorem conflict (h : Determined [alignedInFloor] witness) : GenuineConflict cantonalFloorPaid federalFloorPaid :=
  ⟨witness, collide_of_low witness h (by decide), unsettled (by decide) (fun h => h) (fun h => h)⟩

/-- Between the two floors the decree makes the product the basic salary and the federal rule again asks for 70 %. -/
theorem collide_between (m : Month) (h : Determined [alignedInFloor] m) (h₁ : percent 50 m ≤ product m) (h₂ : product m < percent 70 m) :
    Collide cantonalProduct federalFloorPaid m := by
  refine ⟨⟨trivial, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨h alignedInFloor (List.mem_singleton.2 rfl), h₂⟩, ?_⟩
  · intro e he hh
    have e' := List.mem_singleton.1 he
    subst e'
    exact Nat.not_lt.2 h₁ hh
  · intro c ⟨h₃, h₄⟩
    have e₁ : c = product m := h₃
    have e₂ : c = percent 70 m := h₄
    omega

/-- The figures of 2025: base 400 KM and point 1 (budget law 1/25 čl. 35 st. 2), policajac, the highest monthly average of the year 1.664 KM (Federal
Institute for Statistics, as `documentation/leads/mh-1836-federal-police-pay-base.md` reports it; not in `corpus/`). -/
def month2025 : Month := { average := 1664, base := 400, point := 100, coefficient := 270 }

/-- 1.080 KM by the decree, 1.164,80 KM by the federal rule: the case is a real one. -/
theorem conflict_2025 (h : Determined [alignedInFloor] month2025) : GenuineConflict cantonalProduct federalFloorPaid :=
  ⟨month2025, collide_between month2025 h (by decide) (by decide), unsettled (by decide) (fun h => h) (fun h => h)⟩

/-- Control: where the product reaches 70 % of the average, the federal order is not triggered. -/
theorem no_collision_high (m : Month) (h : percent 70 m ≤ product m) : ¬ Collide cantonalProduct federalFloorPaid m :=
  fun hc => Nat.not_lt.2 h hc.2.1.1.2

/-- Control, the other reading: where 'usklađen' does not cover the figure, nothing collides. -/
theorem compatible_if_elements_only (m : Month) (h : ¬ alignedInFloor.Holds m) : ¬ Collide cantonalFloorPaid federalFloorPaid m :=
  fun hc => h hc.2.1.1.1

/-- Control: the two floors as mere minimums (decree čl. 7 st. 2, FBiH čl. 6 st. 3) do not clash; the finding rests on what is ordered to be paid. -/
theorem floors_alone_compatible (m : Month) :
    ¬ Deontic.Clash (S := Month) (C := Nat) (.duty fun m c => percent 50 m ≤ c) (.duty fun m c => percent 70 m ≤ c) m := by
  intro hc
  refine hc (percent 70 m) ⟨?_, Nat.le_refl _⟩
  show percent 50 m ≤ percent 70 m
  unfold percent
  omega

end BihLaw.Findings.Bih2421
