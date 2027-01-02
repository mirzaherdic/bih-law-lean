import BihLaw.Findings.Bih4104

/-!
# BIH-4106: a new institution in Kanton Sarajevo with four-year first-cycle programmes only: accreditation over within four years of the work ruling (Zakon o visokom obrazovanju čl. 78 st. 1) vs a procedure only once a whole generation has gone through the study (accreditation rulebook 48/23 čl. 9)

Formalized in MH-3649.

* Law čl. 78 st. 1: 'dužna je okončati postupak institucionalne akreditacije najkasnije četiri godine od dobivanja rješenja.' The four years run from the ruling.
* Rulebook čl. 9: 'Postupak akreditacije visokoškolske ustanove se provodi za visokoškolsku ustanovu koja je od svog osnivanja izvela barem jednu generaciju studenata trogodišnjeg ili
  četverogodišnjeg studija od prve godine studija' on five programmes (a university) or one (a college).
* Law čl. 47 st. 4: students are enrolled only after the entry in the Register, which the ruling comes before. Čl. 89 st. 1: the first cycle lasts three or four study years.

**The reading taken.** Čl. 9 is a condition of the procedure, not a description: it stands under the title 'Predmet akreditacije', and čl. 10 leaves room for it with a last day after
five years. A generation is 'izvedena' when it has gone through the last year of the study; the law speaks of the first generation that 'okončala studijski program' (čl. 80 st. 5).
The witness's ruling is older than the law of 2022; čl. 78 st. 1 speaks of every institution 'kojoj je izdato rješenje' (as in BIH-4105). These are inferences.

**Controls**: an institution with a three-year programme can honour both (`no_collision_three_year_programme`); nothing collides if čl. 9 only describes
(`no_collision_if_only_described`); the collision stays if the generation counts as out at the end of June, before the study year ends (`conflict_if_out_in_june`).
-/

namespace BihLaw.Findings.Bih4106

open BihLaw Bih4104

/-- An institution not yet accredited. Months as in `Bih4104.ym`. -/
structure Institution where
  /-- The month of the ruling on the conditions for work. -/
  ruling : Nat
  /-- The month its first students begin on the programmes čl. 9 counts: one for a college, five from three fields for a university. -/
  firstStudents : Nat
  /-- How many months later the first generation of as many programmes as čl. 9 asks for is out. -/
  monthsToGeneration : Nat
  /-- A procedure began before 17. 11. 2023 and goes on under the earlier rulebook (rulebook čl. 35 st. 1). -/
  underEarlierRulebook : Bool

/-- When the accreditation procedure begins and when it is over. -/
structure Procedure where
  begun : Nat
  over : Nat

/-- Law čl. 78 st. 1. Condition: the ruling was given, and the four years end while the law is in force. Compliant: over within four years of it. -/
def overInFourYears : Norm Institution Procedure :=
  { source := lawSource "čl. 78 st. 1"
    enacted := 20220916
    scope := fun s => ym 2022 10 ≤ s.ruling + 48
    deontic := .duty fun s c => c.begun ≤ c.over ∧ c.over ≤ s.ruling + 48 }

/-- Rulebook čl. 9. Conditions: no procedure under the earlier rulebook, and the law's last day falls in the time for which the rulebook's text is known. Compliant: a procedure
is carried out only when the first generation is out. -/
def afterGeneration : Norm Institution Procedure :=
  { source := rulebookSource "čl. 9"
    enacted := 20231117
    scope := fun s => s.underEarlierRulebook = false ∧ rulebookFrom ≤ s.ruling + 48 ∧ s.ruling + 48 ≤ knownUntil
    deontic := .duty fun s c => s.firstStudents + s.monthsToGeneration ≤ c.begun }

/-- Wherever both apply and the generation is out only after the four years, nothing honours both. -/
theorem collide_of_late_generation {s : Institution} (ha : overInFourYears.applies s) (hb : afterGeneration.applies s)
    (h : s.ruling + 48 < s.firstStudents + s.monthsToGeneration) : Collide overInFourYears afterGeneration s := by
  refine ⟨ha, hb, ?_⟩
  rintro c ⟨⟨h1, h2⟩, h3⟩
  have h3' : s.firstStudents + s.monthsToGeneration ≤ c.begun := h3
  omega

/-- A college whose only programme lasts four years: ruling of 1. 6. 2020, first students on 1. 10. 2020, fourth study year over on 30. 9. 2024. -/
def college : Institution :=
  { ruling := ym 2020 6, firstStudents := ym 2020 10, monthsToGeneration := 48, underEarlierRulebook := false }

theorem genuine_of_collide {s : Institution} (h : Collide overInFourYears afterGeneration s) : GenuineConflict overInFourYears afterGeneration :=
  ⟨s, h, unsettled_of_rank_ne (fun h => Rank.noConfusion h) id id⟩

/-- **Witness**: under the law the college's accreditation is to be over by 1. 6. 2024; under the rulebook no procedure is carried out for it before its first generation is out in
the autumn of 2024. -/
theorem conflict : GenuineConflict overInFourYears afterGeneration :=
  genuine_of_collide (s := college) (collide_of_late_generation (Norm.applies_of_no_exceptions rfl (by simp [overInFourYears, college, ym]))
    (Norm.applies_of_no_exceptions rfl (by simp [afterGeneration, college, ym, rulebookFrom, knownUntil])) (by decide))

/-- The law is the higher norm and the one to apply; that does not remove the collision. -/
theorem law_superior : PrevailsBy .superior overInFourYears afterGeneration :=
  ⟨Or.inl ⟨rfl, by decide⟩, id⟩

/-! ## Controls -/

/-- The generation counts as out on 1. 7. 2024, when the teaching of the fourth year is over: still after 1. 6. 2024. -/
theorem conflict_if_out_in_june : GenuineConflict overInFourYears afterGeneration :=
  genuine_of_collide (s := { college with monthsToGeneration := 45 })
    (collide_of_late_generation (Norm.applies_of_no_exceptions rfl (by simp [overInFourYears, college, ym]))
      (Norm.applies_of_no_exceptions rfl (by simp [afterGeneration, college, ym, rulebookFrom, knownUntil])) (by decide))

/-- The same college with a three-year programme: a procedure from 1. 12. 2023 to 1. 6. 2024 honours both. -/
theorem no_collision_three_year_programme :
    ¬ Collide overInFourYears afterGeneration { college with monthsToGeneration := 36 } :=
  fun h => h.2.2 ⟨ym 2023 12, ym 2024 6⟩ ⟨by simp [college, ym], by simp [college, ym]⟩

/-- Čl. 9 as a description of the institutions usually accredited: it forbids nothing. -/
def onlyDescribed : Norm Institution Procedure := { afterGeneration with deontic := .duty fun _ _ => True }

theorem no_collision_if_only_described (s : Institution) : ¬ Collide overInFourYears onlyDescribed s :=
  fun h => h.2.2 ⟨s.ruling, s.ruling⟩ ⟨⟨Nat.le_refl _, Nat.le_add_right _ _⟩, trivial⟩

end BihLaw.Findings.Bih4106
