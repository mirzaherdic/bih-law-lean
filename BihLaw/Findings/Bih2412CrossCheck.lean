import BihLaw.Defeasible

/-!
# BIH-2412, cross-check (MH-2267)

Second formalization, written without reading `BihLaw.Findings.Bih2412` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2267 and the texts in `corpus/`.

**The texts.**
* USK police agreement 13/24 čl. 27 st. 3: "Osnovna plaća ne može biti manja od 70% od prosječne neto plaće isplaćene u Federaciji
  Bosne i Hercegovine …, prema posljednjem objavljenom statističkom podatku." St. 4: where base times coefficient gives less,
  "policijskom službeniku će se isplatiti plaća u navedenom postotku". St. 5: part-time pay is in proportion to the time worked.
* FBiH law 45/10 čl. 33 st. 1: "Kanton će svojim propisom uz saglasnost sindikata propisati koeficijente za radna mjesta, s tim da
  osnovna plaća za ista ili slična radna mjesta u kantonu ne može prijeći 90% od plaće za takva radna mjesta na federalnom nivou."
* The same law čl. 31 st. 1: the cantonal rule on pay must be "usklađen sa članom 3. stav 2. i čl. 6., 7. i 9. ovog zakona"; čl. 6
  st. 3 and 4 hold the same floor of 70% in the same words.

**Readings.** 'Plaća za takva radna mjesta' at the federal level is compared as the basic salary, like with like. The federal
salary is itself at least 70% of the average (čl. 6 st. 3), so the floor passes the ceiling only between 70% and 7/9 of the average.

**Open.** The federal law asks the canton for the floor too (čl. 31 with čl. 6). Whether the floor is an exception to its own ceiling,
or the ceiling speaks only of the coefficients the canton prescribes and not of the payment up to the floor, no clause says. On
either reading nothing collides (`not_genuine_if_floor_is_exception`, `compatible_if_ceiling_on_product`).
-/

namespace BihLaw.Findings.Bih2412CrossCheck

open BihLaw

/-- A month's basic salary to be set for an officer. Amounts in fening. -/
structure Situation where
  /-- a police officer of the Uprava policije of Unsko-sanski kanton (agreement čl. 9 tač. d; 45/10 čl. 31 st. 1) -/
  officer : Bool
  /-- the agreement is applied: from 2. 4. 2024 for three years (čl. 73), at most three months longer (čl. 70) -/
  agreementApplied : Bool
  /-- there is the same or a similar post at the federal level (45/10 čl. 33 st. 1) -/
  federalPost : Bool
  /-- the officer works part time (agreement čl. 27 st. 5) -/
  partTime : Bool
  /-- average net salary in the Federation, last published figure -/
  average : Nat
  /-- basic salary for that post at the federal level -/
  federalSalary : Nat
  /-- the canton's base times the coefficient of the rank (agreement čl. 27 st. 1) -/
  product : Nat
  deriving DecidableEq, Repr

/-- The agreement; rank `bylaw` because the schema has none for it (FBiH Zakon o radu čl. 141 st. 1: 'u skladu sa zakonom i drugim
propisima'). -/
def kuSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .bylaw
    act := "Kolektivni ugovor između Vlade Unsko-sanskog kantona, Sindikata policije Unsko-sanskog kantona i Sindikata policijskih službenika Ministarstva unutrašnjih poslova Unsko-sanskog kantona"
    gazette := "Službeni glasnik Unsko-sanskog kantona 13/24"
    article := article }

def fbihSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 45/10"
    article := article }

/-- Agreement čl. 27 st. 3 and 4, with the part-time rule of st. 5 as its exception. -/
def floor : Norm Situation Nat where
  source := kuSource "čl. 27 st. 3, 4"
  scope s := s.officer = true ∧ s.agreementApplied = true
  exceptions := [⟨kuSource "čl. 27 st. 5", fun s => s.partTime = true⟩]
  deontic := .duty fun s c => 70 * s.average ≤ 100 * c

/-- 45/10 čl. 33 st. 1, for the cantons (čl. 31 st. 1). -/
def ceiling : Norm Situation Nat where
  source := fbihSource "čl. 33 st. 1"
  scope s := s.officer = true ∧ s.federalPost = true
  deontic := .duty fun s c => 100 * c ≤ 90 * s.federalSalary

/-- Every full-time case in which 90% of the federal salary is below 70% of the average. The two norms are of different legal orders
and neither has a clause that gives way. -/
theorem conflict_at (s : Situation) (ho : s.officer = true) (ha : s.agreementApplied = true) (hp : s.federalPost = true)
    (ht : s.partTime = false) (hlt : 90 * s.federalSalary < 70 * s.average) : GenuineConflictAt floor ceiling s := by
  refine ⟨⟨⟨⟨ho, ha⟩, ?_⟩, ⟨⟨ho, hp⟩, ?_⟩, ?_⟩, unsettled_of_order_ne (by decide) id id⟩
  · intro e he
    simp only [floor, List.mem_singleton] at he
    subst he
    intro h
    exact absurd (ht.symm.trans h) (by decide)
  · intro e he; cases he
  · intro c h
    have h₁ : 70 * s.average ≤ 100 * c := h.1
    have h₂ : 100 * c ≤ 90 * s.federalSalary := h.2
    omega

/-- Average 1.500,00 KM, federal basic salary 1.100,00 KM (above its own floor of 1.050,00), cantonal product 950,00 KM: the agreement
asks for at least 1.050,00 KM, the federal law for at most 990,00 KM. -/
def witness : Situation := ⟨true, true, true, false, 150000, 110000, 95000⟩

theorem conflict : GenuineConflict floor ceiling :=
  ⟨witness, conflict_at witness rfl rfl rfl rfl (by decide)⟩

/-- The witness respects the federal law's own floor (čl. 6 st. 3). -/
theorem witness_keeps_federal_floor : 70 * witness.average ≤ 100 * witness.federalSalary := by decide

/-- Control: from 7/9 of the average on, the floor itself honours both. -/
theorem compatible_above (s : Situation) (h : 70 * s.average ≤ 90 * s.federalSalary) (hd : 100 ∣ 90 * s.federalSalary) :
    ∃ c, 70 * s.average ≤ 100 * c ∧ 100 * c ≤ 90 * s.federalSalary := by
  obtain ⟨c, hc⟩ := hd
  exact ⟨c, by omega, by omega⟩

/-- Control: the ceiling with the federal law's own floor for the cantons (čl. 31 st. 1 with čl. 6 st. 3, 4) as its exception. -/
def ceilingWithFloor : Norm Situation Nat :=
  { ceiling with exceptions := [⟨fbihSource "čl. 31 st. 1, 6 st. 3, 4", fun s => 90 * s.federalSalary < 70 * s.average⟩] }

theorem not_genuine_if_floor_is_exception (s : Situation) (hlt : 90 * s.federalSalary < 70 * s.average) :
    ¬ GenuineConflictAt floor ceilingWithFloor s :=
  not_genuine_of_defeated (Or.inr ⟨_, List.mem_singleton.2 rfl, hlt⟩)

/-- Control: if the ceiling limits only what the prescribed coefficients give, and st. 4 pays the rest, the witness honours both. -/
theorem compatible_if_ceiling_on_product :
    100 * witness.product ≤ 90 * witness.federalSalary ∧ ∃ c, witness.product ≤ c ∧ 70 * witness.average ≤ 100 * c :=
  ⟨by decide, 105000, by decide, by decide⟩

end BihLaw.Findings.Bih2412CrossCheck
