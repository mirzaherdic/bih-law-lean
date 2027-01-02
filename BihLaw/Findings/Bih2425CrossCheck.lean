import BihLaw.Defeasible

/-!
# BIH-2425, second formalization (MH-2271)

Written from the claim and the articles alone. The police officers law of Županija Posavska has the basic salary computed as
the base times the coefficient of the rank, which the Government sets by a bylaw (čl. 93 st. 5, 94 st. 1 tač. a); that bylaw
gives a chief inspector 12,0 (decree 11/14 čl. 3). The collective agreement applies the decree's coefficients 'uvećani za 0,5
za svaki platni razred' (čl. 31 st. 5).

All situations lie after 28. 12. 2025, when the law entered into force, and within the 36 months of the agreement (čl. 74).
The decree was made under the earlier law. Čl. 139 st. 1 of the new one ends only the bylaws contrary to it, and st. 2 has the
existing ones aligned; čl. 3 of the decree, one coefficient for each of ten grades, is what čl. 93 st. 2 and 5 ask for.
-/

namespace BihLaw.Findings.Bih2425CrossCheck

/-- The ten ranks, each a pay grade of its own (decree čl. 3; law čl. 78 st. 3, 93 st. 2). -/
inductive Cin where
  | generalniInspektor | glavniInspektor | samostalniInspektor | visiInspektor | inspektor
  | mladiInspektor | starijiNarednik | narednik | starijiPolicajac | policajac
  deriving Repr, DecidableEq

/-- The coefficient of decree čl. 3, in tenths ("Glavni inspektor | 12,0" is 120). -/
def decreeCoefficient : Cin → Nat
  | .generalniInspektor => 150
  | .glavniInspektor => 120
  | .samostalniInspektor => 110
  | .visiInspektor => 100
  | .inspektor => 90
  | .mladiInspektor => 80
  | .starijiNarednik => 70
  | .narednik => 65
  | .starijiPolicajac => 60
  | .policajac => 55

/-- The basic salary of one person for one month. -/
structure Situation where
  /-- An officer of the Uprava policije with police powers (law čl. 2 st. 1, 2; agreement čl. 1, 6 tač. b). -/
  policeOfficer : Bool
  cin : Cin
  /-- "Osnovica za obračun plaće", in fening. -/
  base : Nat
  /-- The last published average net salary in the Federation, in fening. -/
  averageNet : Nat
  /-- A "Zakon o plaćama policijskih službenika" of the canton has been enacted (agreement čl. 31 st. 4, 5). -/
  payLawEnacted : Bool
  deriving Repr, DecidableEq

/-! Conduct is a number: the basic salary paid, in tenths of a fening, the unit of base times coefficient in tenths. -/

/-- Base times coefficient, and 70 % of the average net salary where the product is lower (law čl. 93 st. 4; agreement čl. 31
st. 3). Seventy per cent of `averageNet` fening is `7 * averageNet` tenths of a fening. -/
def basicSalary (s : Situation) (coefficient : Nat) : Nat :=
  max (s.base * coefficient) (7 * s.averageNet)

/-- Čl. 94 st. 1 tač. a: "temeljna plaća: određuje se tako što se osnovica za obračun plaće određena sukladno članku 93. stavak
(1) ovog Zakona pomnoži sa koeficijentom čina iz članka 93. stavak (2) i (5) ovog Zakona". Čl. 93 st. 5: "Koeficijente činova
podzakonskim aktom utvrđuje Vlada." The law itself orders this figure, so the norm has the law's rank. In force 28. 12. 2025
(čl. 140, published 20. 12. 2025). -/
def law : Norm Situation Nat :=
  { source :=
      { jurisdiction := .canton "Posavski", rank := .law
        act := "Zakon o policijskim službenicima Županije Posavske"
        gazette := "Narodne novine Županije Posavske 17/25"
        article := "čl. 93 st. 4, 5, čl. 94 st. 1 tač. a (with Uredba 11/14 čl. 3)" }
    enacted := 20251228
    scope := fun s => s.policeOfficer = true
    deontic := .duty fun s c => c = basicSalary s (decreeCoefficient s.cin) }

/-- Čl. 31 st. 5: "Do donošenja Zakona o plaćama policijskih službenika primjenjivat će se platni razredi i koeficijenti iz
Uredbe, uvećani za 0,5 za svaki platni razred", with st. 1 (coefficient times base) and st. 3 (the 70 %). Read as 0,5 added in
each grade. Čl. 2 st. 1: "… drugim pravnim propisima ne mogu se utvrditi manja prava … od prava utvrđenih ovim Ugovorom", and
st. 2, "primjenjuje se za uposlenike najpovoljnije pravo" (`overrides`; it reaches only norms of the agreement's own rank).
The agreement stands below the law: FBiH Zakon o radu čl. 141 st. 1, "u skladu sa zakonom i drugim propisima". In force on
signing, 30. 5. 2025 (čl. 78). -/
def agreement : Norm Situation Nat :=
  { source :=
      { jurisdiction := .canton "Posavski", rank := .bylaw
        act := "Kolektivni ugovor za policijske službenike u Ministarstvu unutarnjih poslova Županije Posavske"
        gazette := "Narodne novine Županije Posavske 7/25"
        article := "čl. 31 st. 1, 3, 5" }
    enacted := 20250530
    scope := fun s => s.policeOfficer = true ∧ s.payLawEnacted = false
    overrides := fun _ => True
    deontic := .duty fun s c => c = basicSalary s (decreeCoefficient s.cin + 5) }

/-- A chief inspector; the base is 185,00 KM and the average net salary is taken as 1.600,00 KM, so the 70 % play no part. -/
def witness : Situation :=
  { policeOfficer := true, cin := .glavniInspektor, base := 18500, averageNet := 160000, payLawEnacted := false }

/-- **BIH-2425.** The law gives the chief inspector 185 × 12,0 = 2.220,00 KM and the agreement 185 × 12,5 = 2.312,50 KM. The
agreement is the lower act, and the law does not give way to it. -/
theorem conflict : GenuineConflict agreement law := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl, ?_⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c h
  have h1 : c = basicSalary witness 125 := h.1
  have h2 : c = basicSalary witness 120 := h.2
  rw [h1] at h2
  exact absurd h2 (by decide)

/-- The law is the norm to apply. -/
theorem law_prevails : Prevails law agreement witness :=
  (superior_beats_posterior (s := witness) (a := law) (b := agreement) rfl (by decide) (fun h => h) (fun h => h)
    (Norm.applies_of_no_exceptions rfl rfl) (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩)).2

/-- It is so for every rank, and for any reading of the increase (0,5 in each grade, or 0,5 more with each grade): whatever
raises the coefficient changes the salary, unless the 70 % fix it. -/
theorem any_increase_differs (s : Situation) (k : Nat) (hk : 0 < k) (hb : 0 < s.base)
    (h70 : 7 * s.averageNet ≤ s.base * decreeCoefficient s.cin) :
    basicSalary s (decreeCoefficient s.cin + k) ≠ basicSalary s (decreeCoefficient s.cin) := by
  have h := Nat.mul_pos hb hk
  have e : s.base * (decreeCoefficient s.cin + k) = s.base * decreeCoefficient s.cin + s.base * k := Nat.mul_add _ _ _
  unfold basicSalary
  rw [e]
  omega

/-- Control: were the agreement, which the Government signed, itself the bylaw of čl. 93 st. 5 that sets the coefficients, the
law would order the increased coefficient too. Not the reading taken: an agreement of two parties is no act by which the
Government alone 'utvrđuje', and čl. 136 tač. e has it issue 'propise'. -/
theorem no_conflict_if_agreement_sets_coefficient :
    ¬ GenuineConflict agreement
      { law with deontic := .duty fun s c => c = basicSalary s (decreeCoefficient s.cin + 5) } :=
  fun ⟨_, hc, _⟩ => hc.2.2 _ ⟨rfl, rfl⟩

/-- Control: if the law gave way to a more favourable agreement, the agreement would prevail. The law has no such clause:
čl. 76 st. 3 names the agreement only for an officer posted to another rank's post, and čl. 104 brings in the Zakon o radu
(with its čl. 19) only 'ukoliko nije drugačije određeno ovim Zakonom'. -/
theorem settled_if_law_yields : Settled agreement { law with yields := fun _ => True } := by
  refine ⟨⟨.express, rfl, Or.inl trivial⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.2.1 (show Rank.law ≠ .bylaw by decide)
  | posterior => exact absurd hp.2.1 (show Rank.law ≠ .bylaw by decide)
  | superior => exact hp.2 trivial
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1

end BihLaw.Findings.Bih2425CrossCheck
