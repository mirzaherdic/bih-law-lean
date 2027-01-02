import BihLaw.Defeasible

/-!
# BIH-4364, cross-check (MH-3962)

Second formalization, written without reading `BihLaw.Findings.Bih4364` or the finding's explanation (`docs/method/cross-check.md`).
Written from the claim, `corpus/canton-srednjobosanski/zakon-o-socijalnoj-zastiti-zastiti-civilnih-zrtava-rata-i-zastiti-porodica-s-djecom/` and
`corpus/fbih/zakon-o-zastiti-civilnih-zrtava-rata/`.

* SBK čl. 122 st. 1: "Pravo utvrđeno ovim zakonom ne može ostvariti lice koje takvo pravo koristi prema drugim propisima ili zadovoljava kriterije za
  ostvarenje prava prema nekim drugim propisima." St. 2 excepts the care allowance: the difference is paid.
* 60/23 čl. 6 st. 1 is the same bar; st. 2 tač. b takes out of it, with "pravo izbora povoljnijeg prava", a person who by damage of the body from
  leftover war material meets the conditions of a more favourable right under this law, "u odnosu na sva prava koja koristi ili može
  koristiti po ovom ili drugom propisu". The cantonal law has no such exception.
* Giving up the other benefit does not help in the canton: whoever only "zadovoljava kriterije" for it is barred too. The person chooses, so
  the two are never drawn together: the conduct is the recognition of the chosen right in place of the other.
* The right at stake is the personal disability benefit ("lična invalidnina", SBK čl. 107 tač. 1, 60/23 čl. 11 st. 1 tač. a), not the care allowance.
  It needs 60 % (60/23 čl. 18). Čl. 20 st. 2: no time limit for victims of leftover war material.
* One right or two: the canton's chapter III has the federal rights under the same names, protection of civilian victims is a shared competence
  (60/23 čl. 3), the canton may "utvrđuju, osiguravaju i proširuju obim prava utvrđenih ovim zakonom" (čl. 4) and had six months to bring
  its rules into line (čl. 56). So the cantonal rule is read as one on who gets the right in the canton at all. That is an inference, no
  clause says it; `no_collision_if_separate` is the reading of a right of the canton's own beside the federal one.
* Neither law has a clause that gives way to the other; čl. 57 of 60/23 ends only provisions of the federal law 36/99.
* The amending law 2/06 of the canton was not found: the cantonal text is that of 10/05 with the later amendments.
-/

namespace BihLaw.Findings.Bih4364CrossCheck

open BihLaw

/-- A person who asks for a right of a civilian victim of war, resident in the canton. -/
structure Applicant where
  /-- percentage of damage of the body -/
  percent : Nat
  /-- a civilian hurt by the explosion of leftover war material -/
  leftoverMaterial : Bool
  /-- draws such a right under another law -/
  drawsOther : Bool
  /-- meets the conditions of such a right under another law -/
  couldDrawOther : Bool
  /-- the right asked for is more favourable than every other one drawn or open -/
  moreFavourable : Bool
  /-- the right asked for is the care allowance, and only the difference (SBK čl. 122 st. 2) -/
  careAllowanceDifference : Bool
  citizenBiH : Bool
  residenceMonths : Nat
  /-- convicted of an offence of 60/23 čl. 13 st. 1, or such proceedings are pending (st. 4) -/
  convictedOrAccused : Bool
  /-- serving a prison sentence of six months or more (60/23 čl. 14 st. 1) -/
  serving : Bool

/-- What the authority recognises: the right under the federal law, and a right under the cantonal law. -/
structure Award where
  federal : Bool
  cantonal : Bool

def cantonSource : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law,
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodica s djecom",
    gazette := "Službene novine Srednjobosanskog kantona 10/05 (prečišćeni tekst), 2/06, 3/18, 9/22, 4/23, 9/25, 1/26, 4/26",
    article := "čl. 122 st. 1" }

def federalSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 60/23",
    article := article }

/-- čl. 122 st. 1: no right for whoever draws such a right under another law or meets its conditions. -/
def cantonDenies : Norm Applicant Award :=
  { source := cantonSource,
    scope := fun p => p.drawsOther = true ∨ p.couldDrawOther = true,
    exceptions := [
      /- "Izuzetno, korisnik doplatka za njegu i pomoć drugog lica … ima pravo na razliku iznosa" -/
      { source := { cantonSource with article := "čl. 122 st. 2" }, holds := fun p => p.careAllowanceDifference = true } ],
    deontic := .duty fun _ a => a.federal = false ∧ a.cantonal = false }

/-- čl. 6 st. 2 tač. b with čl. 8 st. 2, 10 st. 1 tač. a, 12 and 18. The bar of st. 1 is no exception here: st. 2 is "Izuzetno od stava (1)". -/
def federalGives : Norm Applicant Award :=
  { source := federalSource "čl. 6 st. 2 tač. b",
    enacted := 20230817,
    scope := fun p => p.leftoverMaterial = true ∧ 60 ≤ p.percent ∧ p.moreFavourable = true ∧ p.citizenBiH = true ∧
      6 ≤ p.residenceMonths,
    exceptions := [ { source := federalSource "čl. 13 st. 1, 4", holds := fun p => p.convictedOrAccused = true },
      { source := federalSource "čl. 14 st. 1", holds := fun p => p.serving = true } ],
    deontic := .permission fun _ a => a.federal = true ∧ a.cantonal = false }

/-- A civilian hurt by a mine after the war, 90 %, who draws a lower benefit for the same damage under another law and asks for the personal
disability benefit in its place. -/
def witness : Applicant := ⟨90, true, true, true, true, false, true, 120, false, false⟩

theorem canton_applies : cantonDenies.applies witness := by
  refine ⟨by simp [cantonDenies, witness], ?_⟩
  intro e he
  simp only [cantonDenies, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  simp [witness]

theorem federal_applies : federalGives.applies witness := by
  refine ⟨by simp [federalGives, witness], ?_⟩
  intro e he
  simp only [federalGives, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl <;> simp [witness]

/-- A victim of a mine draws a lower disability benefit under another law. The federal law lets them choose the personal disability benefit of
civilian victims instead; the cantonal law refuses it to whoever has such a right elsewhere. -/
theorem conflict : GenuineConflict cantonDenies federalGives :=
  ⟨witness, ⟨canton_applies, federal_applies, ⟨true, false⟩, ⟨rfl, rfl⟩, fun h => nomatch h.1⟩,
    unsettled_of_order_ne (fun h => nomatch h) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- The cantonal rule if it spoke only of a right of the canton's own, beside the federal one. -/
def cantonDeniesSeparate : Norm Applicant Award :=
  { cantonDenies with deontic := .duty fun _ a => a.cantonal = false }

/-- Then nothing collides: the federal right is recognised and the cantonal one is not. -/
theorem no_collision_if_separate (p) : ¬ Collide cantonDeniesSeparate federalGives p := by
  intro ⟨_, _, a, ha, hn⟩
  exact hn ha.2

/-- The same person after giving the other benefit up: its conditions are still met, and the canton still refuses. -/
def afterGivingUp : Applicant := { witness with drawsOther := false }

theorem giving_up_does_not_help : Collide cantonDenies federalGives afterGivingUp := by
  refine ⟨⟨by simp [cantonDenies, afterGivingUp, witness], ?_⟩, ⟨by simp [federalGives, afterGivingUp, witness], ?_⟩,
    ⟨true, false⟩, ⟨rfl, rfl⟩, fun h => nomatch h.1⟩
  · intro e he
    simp only [cantonDenies, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    simp [afterGivingUp, witness]
  · intro e he
    simp only [federalGives, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl <;> simp [afterGivingUp, witness]

/-- Without any such right elsewhere the cantonal bar does not apply, and nothing collides. -/
theorem no_collision_without_other (p : Applicant) (h1 : p.drawsOther = false) (h2 : p.couldDrawOther = false) :
    ¬ Collide cantonDenies federalGives p := by
  intro hc
  rcases hc.1.1 with h | h
  · rw [h1] at h; cases h
  · rw [h2] at h; cases h

end BihLaw.Findings.Bih4364CrossCheck
