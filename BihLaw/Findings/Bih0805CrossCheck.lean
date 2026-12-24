import BihLaw.Defeasible

/-!
# BIH-0805, blind cross-check (MH-1138)

Severance of a surplus police officer of the Županija Zapadnohercegovačka with exactly 15 years of service, all as a
police officer: nine monthly salaries (čl. 92 st. 2) and twelve (čl. 92 st. 3). Written from the claim and the
articles in `corpus/` before the first formalization was opened.
-/

namespace BihLaw.Findings.Bih0805CrossCheck

open BihLaw

/-- A police officer whose employment ends. Lengths of service are full years and the days beyond them. -/
structure Dismissal where
  /-- čl. 2 st. 1 and 2: a police officer employed in the canton's police administration -/
  policeOfficer : Bool
  /-- čl. 68 st. 5, čl. 92 st. 1: 'otpust zbog viška policijskih službenika sukladno odredbama ovoga Zakona' -/
  dismissedAsSurplus : Bool
  /-- the day of the dismissal, `YYYYMMDD` -/
  day : Nat
  /-- the procedure for the severance began before 1 June 2026 (čl. 36 of the pay law 14/26) -/
  procedureBegunBefore : Bool
  /-- 'radni staž': full years, and days beyond them -/
  years : Nat
  daysOver : Nat
  /-- full years of 'radni staž kao policijski službenici', a part of the whole -/
  policeYears : Nat
  part_le_whole : policeYears ≤ years

/-- The severance paid, in monthly salaries (those of čl. 92 st. 1, received when declared surplus). -/
abbrev MonthlySalaries := Nat

def source (paragraph : String) : Source where
  jurisdiction := .canton "Zapadnohercegovački"
  rank := .law
  act := "Zakon o policijskim službenicima Županije Zapadnohercegovačke"
  gazette := "Narodne novine Županije Zapadnohercegovačke 8/07, 16/07, 13/08, 17/08, 12/15, 4/18, 21/21, 29/21, 27/23, 2/25"
  article := paragraph

/-- The pay law of 14/26 ends čl. 92 from 1 June 2026. Čl. 35 tač. a: 'Danom početka primjene ovoga Zakona prestaju
važiti: a) odredbe Zakona o policijskim službenicima … koje se odnose na plaće, dodatke i ostale naknade ako su
drugačije uređene ovim Zakonom' (its čl. 19 sets five and ten salaries); čl. 37: 'primjenjivati će se od 1. lipnja
2026.godine'; čl. 36: procedures begun before that day 'okončat će se po odredbama propisa po kojim su započeti'.

Source note, added after the comparison with the first module: only čl. 37 and the last line of čl. 36 were read in the
gazette; čl. 19, 35 and the rest of 36 are the words of the Government's bill (pp. 847–851 of 14/26 were not found).
`conflict` uses only the day of čl. 37; `none_after_pay_law` holds for the law only if those articles were adopted as in
the bill. -/
def displaced : Exception Dismissal where
  source := { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
              act := "Zakon o plaćama i naknadama policijskih službenika Županije Zapadnohercegovačke",
              gazette := "Narodne novine Županije Zapadnohercegovačke 14/26",
              article := "čl. 35 tač. a, čl. 36, čl. 37" }
  holds := fun s => 20260601 ≤ s.day ∧ s.procedureBegunBefore = false

/-- Čl. 92 st. 2: 'Policijski službenik koji ima 10-15 godina radnog staža ima pravo na otpremninu u iznosu od 9
mjesečnih plaća.' The dismissal as surplus is the case of the whole article (its title, st. 1). '10-15' is read with
both figures included, as a range of figures is; `daysOver = 0` at 15 is the narrowest such reading. -/
def st2 : Norm Dismissal MonthlySalaries where
  source := source "čl. 92 st. 2"
  scope := fun s => s.policeOfficer = true ∧ s.dismissedAsSurplus = true ∧
    10 ≤ s.years ∧ (s.years < 15 ∨ (s.years = 15 ∧ s.daysOver = 0))
  exceptions := [displaced]
  deontic := .duty fun _ m => m = 9

/-- Čl. 92 st. 3: 'Otpremnina iz stavka 1. ovoga članka iznosi 12 mjesečnih plaća za policijske službenike koji imaju
najmanje 15 godina radnoga staža kao policijski službenici.' It refers to the severance of st. 1 and says nothing of
st. 2. No clause of the law gives the officer the more favourable of two rights; čl. 97 sends to labour law only where
this law does not provide otherwise. -/
def st3 : Norm Dismissal MonthlySalaries where
  source := source "čl. 92 st. 3"
  scope := fun s => s.policeOfficer = true ∧ s.dismissedAsSurplus = true ∧ 15 ≤ s.policeYears
  exceptions := [displaced]
  deontic := .duty fun _ m => m = 12

/-- An officer dismissed as surplus on 15 January 2026 with `y` full years and `d` days, all in the police. -/
def officer (y d : Nat) : Dismissal := ⟨true, true, 20260115, false, y, d, y, Nat.le_refl _⟩

/-- **BIH-0805.** Witness: a police officer dismissed as surplus on 15 January 2026 with exactly 15 years of service,
all as a police officer. St. 2 fixes nine salaries, st. 3 twelve. Neither is the narrower rule: ten years fall only
under st. 2, twenty years only under st. 3. -/
theorem conflict : GenuineConflict st2 st3 := by
  have hx : ∀ e ∈ [displaced], ¬ e.holds (officer 15 0) := by
    intro e he h
    cases List.mem_singleton.1 he
    exact absurd h.1 (by decide)
  refine ⟨officer 15 0, ⟨⟨⟨rfl, rfl, by decide, by decide⟩, hx⟩, ⟨⟨rfl, rfl, by decide⟩, hx⟩, ?_⟩, ?_⟩
  · intro c hc
    exact absurd (hc.1.symm.trans hc.2) (by decide)
  · refine unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := officer 10 0) ⟨rfl, rfl, by decide, by decide⟩ ?_)
      (not_moreSpecific_of (t := officer 20 0) ⟨rfl, rfl, by decide⟩ ?_)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)
    · intro h; exact absurd h.2.2 (by decide)
    · intro h; exact absurd h.2.2 (by decide)

/-- The overlap is only that case: under both paragraphs the whole service is 15 years to the day and all of it is
in the police. -/
theorem only_exactly_fifteen {s : Dismissal} (h₂ : st2.scope s) (h₃ : st3.scope s) :
    s.years = 15 ∧ s.daysOver = 0 ∧ s.policeYears = 15 := by
  have a := h₂.2.2.2
  have b : 15 ≤ s.policeYears := h₃.2.2
  have c := s.part_le_whole
  omega

/-- From 1 June 2026 the pair is gone, unless the procedure began earlier (if the pay law was adopted as in the bill:
see `displaced`). -/
theorem none_after_pay_law {s : Dismissal} (hd : 20260601 ≤ s.day) (hp : s.procedureBegunBefore = false) :
    ¬ GenuineConflictAt st2 st3 s :=
  not_genuine_of_defeated (Or.inl ⟨displaced, List.mem_singleton.2 rfl, hd, hp⟩)

end BihLaw.Findings.Bih0805CrossCheck
