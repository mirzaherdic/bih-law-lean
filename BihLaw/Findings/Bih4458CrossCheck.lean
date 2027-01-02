import BihLaw.Defeasible

/-!
# BIH-4458, cross-check (MH-3968)

Second formalization, written without reading `BihLaw.Findings.Bih4458` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-3968 and the texts in `corpus/`.

**Canton.** Čl. 150: "Tjelesno oštećenje invalida … utvrđuje se na temelju nalaza i mišljenja komisije nadležne za pregled invalida u
postupku i na način koji propiše Ministarstvo" (the cantonal one, čl. 9). Čl. 153: in the review the Ministry "dužno je pribaviti
nalaz i mišljenje drugostupanjske liječničke komisije o tjelesnom oštećenju".

**Federation.** Čl. 21: "Oštećenje organizma civilne žrtve rata … utvrđuju se na osnovu nalaza i mišljenja nadležne institucije …,
određene propisom federalnog ministra". Rulebook 27/24 čl. 2: the finding "donosi Institut za medicinsko vještačenje zdravstvenog
stanja", in first instance and in the review (čl. 3, 4). In force 13. 4. 2024. The text of its amendment 7/25 (31. 1. 2025) is not
available, so the norm is stated only up to that day.

**What čl. 150 does not say.** It names no body: the commission is the one "nadležna". Nothing in the article says that it is not a
commission of the Institut, whose own law gives it the examinations "zaštite civilnih žrtava rata" (čl. 8) and speaks of its
"ljekara vještaka i komisija" (čl. 5). A rule of the cantonal Ministry was not found in the corpus. `conflict` is about a
commission other than the Institut; `none_if_commission_is_institut` is the other case.
-/

namespace BihLaw.Findings.Bih4458CrossCheck

open BihLaw

def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti obitelji sa djecom",
    gazette := "Narodne novine Županije Zapadnohercegovačke 16/01, 11/02, 4/04, 9/05, 21/12, 13/14, 14/16, 9/22, 22/22, 8/26",
    article := article }

def federalSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 60/23", article := article }

/-- The degree of bodily damage of one civilian victim of war, to be fixed in a decision. -/
structure Situation where
  /-- a civilian victim of war whose damage is being established (canton čl. 128, 148; federal čl. 10, 38) -/
  victim : Bool
  /-- day of the decision, `YYYYMMDD` -/
  decided : Nat
  /-- percentage found by the commission of canton čl. 150 (in the review that of čl. 153), if it has made a finding -/
  commission : Option Nat
  /-- percentage found by the Institut, if it has made a finding -/
  institut : Option Nat

/-- Canton čl. 150, 153: the percentage is that of the commission's finding. The conduct is the percentage in the decision. -/
def byCommission : Norm Situation Nat :=
  { source := cantonSource "čl. 150, 153", enacted := 20020105,
    scope := fun s => s.victim = true ∧ 20020105 ≤ s.decided ∧ s.commission.isSome = true,
    deontic := .duty fun s p => s.commission = some p }

/-- Federal čl. 21 with čl. 2 of the rulebook 27/24 (rank and date of the law; the rulebook only names the institution): the
percentage is that of the Institut's finding. -/
def byInstitut : Norm Situation Nat :=
  { source := federalSource "čl. 21 (with the rulebook 27/24 čl. 2)", enacted := 20230817,
    scope := fun s => s.victim = true ∧ 20240413 ≤ s.decided ∧ s.decided ≤ 20250131 ∧ s.institut.isSome = true,
    deontic := .duty fun s p => s.institut = some p }

/-- September 2024: the commission finds 70 %, the Institut 60 %. -/
def witness : Situation := ⟨true, 20240916, some 70, some 60⟩

/-- One decision has one percentage; the two laws tie it to two findings that differ. -/
theorem conflict : GenuineConflict byCommission byInstitut := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ?_, Norm.applies_of_no_exceptions rfl ?_, ?_⟩,
    unsettled_of_order_ne ?_ (fun h => h) (fun h => h)⟩
  · simp [byCommission, witness]
  · simp [byInstitut, witness]
  · intro p h
    have h1 : some 70 = some p := h.1
    have h2 : some 60 = some p := h.2
    rw [← h1] at h2
    exact absurd h2 (by decide)
  · simp [byCommission, byInstitut, cantonSource, federalSource]

/-! ## Controls -/

/-- If the commission "nadležna za pregled invalida" is one of the Institut, there is one finding, and the decision that follows it
keeps both laws. Čl. 150 and 153 allow this. -/
theorem none_if_commission_is_institut (s : Situation) (h : s.commission = s.institut) :
    ¬ Collide byCommission byInstitut s := by
  intro hc
  obtain ⟨p, hp⟩ := Option.isSome_iff_exists.mp hc.1.1.2.2
  exact hc.2.2 p ⟨hp, show s.institut = some p from h ▸ hp⟩

/-- If no commission of the canton has made a finding (the Ministry has prescribed nothing), the Institut's alone counts. -/
theorem none_without_commission (s : Situation) (h : s.commission = none) : ¬ Collide byCommission byInstitut s := by
  intro hc
  have h1 : s.commission.isSome = true := hc.1.1.2.2
  rw [h] at h1
  cases h1

end BihLaw.Findings.Bih4458CrossCheck
