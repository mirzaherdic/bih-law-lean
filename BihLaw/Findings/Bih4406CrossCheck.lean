import BihLaw.Defeasible

/-!
# BIH-4406, cross-check (MH-3953)

Second formalization, written without reading `BihLaw.Findings.Bih4406` or the finding's explanation (`docs/method/cross-check.md`).

* FBiH law on holders of war honours čl. 11 st. 2: "Mjesečni novčani dodatak iz čl. 5. i 6. ovog Zakona ne utječe na korištenje prava na novčanu
  naknadu za vrijeme nezaposlenosti, … kao ni na ostala prava koja lica iz člana 2. ovog Zakona ostvaruju po drugim propisima."
* KS law on social protection čl. 9 st. 1: "Ukupan prihod domaćinstva kao uvjet za ostvarivanje prava po ovom zakonu, čine prihodi koje članovi
  domaćinstva ostvaruju po osnovu: … 4. primanja po propisima iz invalidsko-boračke zaštite i zaštite civilnih žrtava rata". Items 1, 5 and 6 have
  exceptions, item 4 none. Čl. 19 st. 1: the permanent allowance is the difference between "ukupnih prihoda članova domaćinstva" and the
  sufficient amount; čl. 18 st. 1: 30 % of the average pay, 20 % of that more for each further member (240 and 48 KM, instruction 20/26 čl. 2).
* FBiH law on the basis of social protection čl. 27 st. 1 leaves to the canton which income counts for the allowance, and st. 3 lists what never
  counts, without this supplement. It does not say that the canton may count what another federal law leaves out.

The situations are those of a household that applies for the permanent allowance and has no member with an allowance for care (čl. 18 st. 2, 19 st. 2
raise the amounts for them). Amounts in fening a month.
-/

namespace BihLaw.Findings.Bih4406CrossCheck

open BihLaw

structure Case where
  /-- members besides the first -/
  furtherMembers : Nat
  /-- a member is a person of čl. 2 of the war honours law who receives the supplement and claims the allowance -/
  recipient : Bool
  /-- meets the other conditions: federal čl. 22 and 23, cantonal čl. 6, 7, 21 and 22 -/
  eligible : Bool
  supplement : Nat
  otherIncome : Nat

/-- čl. 18 st. 1. -/
def sufficient (s : Case) : Nat := 24000 + 4800 * s.furtherMembers

/-- The conduct: the monthly allowance awarded (0: none). Čl. 11 st. 2: as if there were no supplement. -/
def noEffect : Norm Case Nat :=
  { source := { jurisdiction := .fbih, rank := .law,
                act := "Zakon o posebnim pravima dobitnika ratnih priznanja i odlikovanja i članova njihovih porodica",
                gazette := "Službene novine Federacije BiH 70/05, 61/06, 9/10, 90/17, 29/22, 60/24, 6/26", article := "čl. 11 st. 2" },
    enacted := 20051223,
    scope := fun s => s.recipient = true ∧ s.eligible = true,
    deontic := .duty fun s award => award = sufficient s - s.otherIncome }

/-- čl. 9 st. 1 tač. 4 with čl. 19 st. 1: the supplement is part of the income. -/
def counted : Norm Case Nat :=
  { source := { jurisdiction := .canton "Sarajevo", rank := .law,
                act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom",
                gazette := "Službene novine Kantona Sarajevo 38/14 (prečišćeni tekst), 38/16, 44/17, 28/18, 52/21, 40/22, 13/25",
                article := "čl. 9 st. 1 tač. 4, čl. 19 st. 1" },
    scope := fun s => s.eligible = true,
    deontic := .duty fun s award => award = sufficient s - (s.otherIncome + s.supplement) }

/-- They collide whenever there is a supplement and the other income is under the sufficient amount. -/
theorem collide (s : Case) (hr : s.recipient = true) (he : s.eligible = true) (hs : 0 < s.supplement) (ho : s.otherIncome < sufficient s) :
    Collide noEffect counted s := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨hr, he⟩, Norm.applies_of_no_exceptions rfl he, ?_⟩
  intro c ⟨h1, h2⟩
  have h1' : c = sufficient s - s.otherIncome := h1
  have h2' : c = sufficient s - (s.otherIncome + s.supplement) := h2
  omega

/-- A holder of the 'Srebreni štit' who lives alone: 25 % of 730 KM, 182.50 KM, is the only income. -/
def witness : Case := ⟨0, true, true, 18250, 0⟩

/-- 240 KM under čl. 11 st. 2, 57.50 KM under the cantonal law. Two legal orders, neither gives way. -/
theorem conflict : GenuineConflict noEffect counted :=
  ⟨witness, collide witness rfl rfl (by decide) (by decide), unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- Without a supplement nothing collides. -/
theorem no_collision_without_supplement (s : Case) (h : s.supplement = 0) : ¬ Collide noEffect counted s := by
  intro ⟨_, _, hc⟩
  apply hc (sufficient s - s.otherIncome)
  refine ⟨rfl, ?_⟩
  show sufficient s - s.otherIncome = sufficient s - (s.otherIncome + s.supplement)
  rw [h, Nat.add_zero]

/-- The weaker reading: the supplement may lower the allowance, only not take it away from who would have it. -/
def notLost : Norm Case Nat :=
  { noEffect with deontic := .duty fun s award => s.otherIncome < sufficient s → 0 < award }

/-- A supplement of 50 % (365 KM) takes the whole allowance away, so the two collide under the weaker reading too. -/
theorem conflict_on_weaker_reading : GenuineConflict notLost counted := by
  refine ⟨⟨0, true, true, 36500, 0⟩, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c ⟨h1, h2⟩
  have h1' : 0 < c := h1 (by decide)
  have h2' : c = 0 := h2
  omega

end BihLaw.Findings.Bih4406CrossCheck
