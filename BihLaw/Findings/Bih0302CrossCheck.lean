import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0302, cross-check (MH-485)

Second formalization, written without reading `BihLaw.Findings.Bih0302` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the text in
`corpus/rs/pravilnik-o-ocjenjivanju-ucenika-u-nastavi-i-polaganju-ispita-u-srednjoj-skoli/` (24/19,
the Ministry's copy; no amending act) and `corpus/rs/zakon-o-srednjem-obrazovanju-i-vaspitanju/`.

**The rulebook.** Правилник о оцјењивању ученика у настави и полагању испита у средњој школи
(Službeni glasnik Republike Srpske 24/19), čl. 26 st. 1:

* lead-in: "Оцјена из владања се смањује у случају када је ученику изречена васпитнодисциплинска мјера
  за повреду обавезе ученика и неоправданог изостајања са наставе и других облика васпитно-образовног
  рада, и то:"
* tač. 3: "за укор директора или наставничког вијећа школе или неоправдано изостајање са наставе од 16
  до 21 часа и за теже повреде обавеза, владање се оцјењује описном оцјеном задовољава,"
* tač. 4: "за укор директора или наставничког вијећа школе или неоправдано изостајање са наставе од 21
  до 26 часова и за теже повреде обавеза, владање се оцјењује описном оцјеном лоше,"
* tač. 5: "ако ученик неоправдано изостане са наставе више од 26 часова, престаје му статус редовног
  ученика."

čl. 26 st. 2: "У случају да ученик направи тежу повреду обавезе, наставничко вијеће школе изриче
васпитно-дисциплинску мјеру искључење ученика из школе." čl. 26 st. 3: "Оцјена из владања се поправља
када дође до позитивних промјена у понашању ученика." čl. 24 st. 1 lists the five grades
(примјерно, врлодобро, добро, задовољава, лоше), as the law does (Zakon o srednjem obrazovanju i
vaspitanju čl. 75 st. 9); čl. 75 st. 10: "Zaključnu ocjenu vladanja na prijedlog odjeljenskog
starješine utvrđuje odjeljensko vijeće, a verifikuje nastavničko vijeće." The law's čl. 82 st. 2 lists
"ukor direktora" and "ukor nastavničkog vijeća" among the measures.

**The collision.** A pupil on whom the director has imposed a reprimand (укор директора), with 21
unexcused lessons, and no positive change in behaviour since. Tač. 3 makes the conduct grade
"задовољава", tač. 4 "лоше": the same words "за укор директора или наставничког вијећа школе" open both
points, and 21 lies in both "од 16 до 21" and "од 21 до 26". One grade cannot be both. Both points are
of one bylaw; their conditions cross (16 hours only under tač. 3, 22 only under tač. 4); no priority
clause: genuine (`conflict`).

**Readings.**

* Each point lists grounds for its grade: the measure, the band of unexcused lessons, the kind of
  breach (as tač. 1 and 2 do, which join the measure and the band with "и"). So a director's reprimand,
  or 16 to 21 lessons, or a more serious breach, each lead to "задовољава" (`gradeSatisfies`), and the
  same holds for tač. 4. This is the reading of `conflict`.
* Read instead as "(reprimand or band) and a more serious breach" (`conflict_conjunctive`), the pair
  still collides, on a witness with a more serious breach. That witness also meets st. 2 (expulsion for
  a more serious breach); whether an expelled pupil still gets a conduct grade is not settled by the
  text, so `conflict` uses the witness without one.
* The lead-in's "изречена васпитнодисциплинска мјера" holds in both witnesses (the reprimand is such a
  measure, law čl. 82 st. 2), and 21 lessons also meets any reading that wants unexcused absence too.
* St. 3 (grade improved after positive change) is modelled as an exception to both points; the witness
  has no such change. Tač. 5 (more than 26 lessons) does not reach 21.
* Both norms have the same addressee (the class council, which fixes the final grade under law čl. 75
  st. 10, verified by the teachers' council) and fix one value of one grade.
-/

namespace BihLaw.Findings.Bih0302CrossCheck

open BihLaw

/-- The educational-disciplinary measure imposed on the pupil (law čl. 82 st. 2). -/
inductive Measure where
  | none
  | classTeacher
  | classCouncil
  | director
  | teachersCouncil
  | expulsion
  deriving Repr, DecidableEq

/-- A pupil at the time the conduct grade is fixed. -/
structure Situation where
  measure : Measure
  /-- unexcused lessons ("неоправдано изостајање са наставе", in lessons) -/
  unexcusedLessons : Nat
  /-- the pupil committed a more serious breach of duty ("теже повреде обавеза") -/
  seriousBreach : Bool
  /-- positive changes in the pupil's behaviour (čl. 26 st. 3) -/
  positiveChange : Bool
  deriving Repr, DecidableEq

/-- The conduct grade (čl. 24 st. 1). -/
inductive Grade where
  | primjerno
  | vrloDobro
  | dobro
  | zadovoljava
  | lose
  deriving Repr, DecidableEq

/-- The grade the class council fixes. -/
structure Conduct where
  grade : Grade
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о оцјењивању ученика у настави и полагању испита у средњој школи",
    gazette := "Službeni glasnik Republike Srpske 24/19", article }

/-- čl. 26 st. 3: "Оцјена из владања се поправља када дође до позитивних промјена у понашању ученика." -/
def improved : Exception Situation :=
  { source := src "čl. 26 st. 3", holds := fun s => s.positiveChange = true }

/-- "укор директора или наставничког вијећа школе" -/
def DirectorOrCouncil (s : Situation) : Prop :=
  s.measure = .director ∨ s.measure = .teachersCouncil

/-- The lead-in of čl. 26 st. 1: "када је ученику изречена васпитнодисциплинска мјера". -/
def MeasureImposed (s : Situation) : Prop := s.measure ≠ .none

/-- čl. 26 st. 1 tač. 3 (each item a ground): "за укор директора или наставничког вијећа школе или
неоправдано изостајање са наставе од 16 до 21 часа и за теже повреде обавеза, владање се оцјењује
описном оцјеном задовољава". Duty: the grade is задовољава. Exception: st. 3. -/
def gradeSatisfies : Norm Situation Conduct :=
  { source := src "čl. 26 st. 1 tač. 3",
    scope := fun s => MeasureImposed s ∧ (DirectorOrCouncil s ∨
      (16 ≤ s.unexcusedLessons ∧ s.unexcusedLessons ≤ 21) ∨ s.seriousBreach = true),
    exceptions := [improved],
    deontic := .duty fun _ c => c.grade = .zadovoljava }

/-- čl. 26 st. 1 tač. 4 (each item a ground): "за укор директора или наставничког вијећа школе или
неоправдано изостајање са наставе од 21 до 26 часова и за теже повреде обавеза, владање се оцјењује
описном оцјеном лоше". Duty: the grade is лоше. Exception: st. 3. -/
def gradePoor : Norm Situation Conduct :=
  { source := src "čl. 26 st. 1 tač. 4",
    scope := fun s => MeasureImposed s ∧ (DirectorOrCouncil s ∨
      (21 ≤ s.unexcusedLessons ∧ s.unexcusedLessons ≤ 26) ∨ s.seriousBreach = true),
    exceptions := [improved],
    deontic := .duty fun _ c => c.grade = .lose }

/-- tač. 3 read as "(reprimand or 16 to 21 lessons) and a more serious breach". -/
def gradeSatisfiesConj : Norm Situation Conduct :=
  { gradeSatisfies with
    scope := fun s => MeasureImposed s ∧ (DirectorOrCouncil s ∨
      (16 ≤ s.unexcusedLessons ∧ s.unexcusedLessons ≤ 21)) ∧ s.seriousBreach = true }

/-- tač. 4 read as "(reprimand or 21 to 26 lessons) and a more serious breach". -/
def gradePoorConj : Norm Situation Conduct :=
  { gradePoor with
    scope := fun s => MeasureImposed s ∧ (DirectorOrCouncil s ∨
      (21 ≤ s.unexcusedLessons ∧ s.unexcusedLessons ≤ 26)) ∧ s.seriousBreach = true }

/-- The witness: a director's reprimand, 21 unexcused lessons, no more serious breach recorded apart
from it, no positive change. -/
def witness : Situation :=
  { measure := .director, unexcusedLessons := 21, seriousBreach := false, positiveChange := false }

/-- The witness of the conjunctive reading: the same, with a more serious breach. -/
def witnessSerious : Situation := { witness with seriousBreach := true }

/-- A class council's reprimand with 16 lessons: under tač. 3 only. -/
def sixteen : Situation :=
  { measure := .classCouncil, unexcusedLessons := 16, seriousBreach := false, positiveChange := false }

/-- A class council's reprimand with 22 lessons: under tač. 4 only. -/
def twentyTwo : Situation := { sixteen with unexcusedLessons := 22 }

theorem notImproved {n : Norm Situation Conduct} (hn : n.exceptions = [improved]) (s : Situation)
    (hs : s.positiveChange = false) : ∀ e ∈ n.exceptions, ¬ e.holds s := by
  intro e he
  rw [hn] at he
  simp at he
  subst he
  simp [improved, hs]

theorem collide : Collide gradeSatisfies gradePoor witness := by
  refine ⟨⟨⟨by simp [MeasureImposed, witness], Or.inl (Or.inl rfl)⟩, notImproved rfl _ rfl⟩,
    ⟨⟨by simp [MeasureImposed, witness], Or.inl (Or.inl rfl)⟩, notImproved rfl _ rfl⟩, ?_⟩
  intro c ⟨h1, h2⟩
  have : Grade.zadovoljava = Grade.lose := h1.symm.trans h2
  cases this

theorem unsettled : ¬ Settled gradeSatisfies gradePoor ∧ ¬ Settled gradePoor gradeSatisfies :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := sixteen)
      ⟨by simp [MeasureImposed, sixteen], Or.inr (Or.inl ⟨by decide, by decide⟩)⟩
      (by simp [gradePoor, DirectorOrCouncil, sixteen]))
    (not_moreSpecific_of (t := twentyTwo)
      ⟨by simp [MeasureImposed, twentyTwo, sixteen], Or.inr (Or.inl ⟨by decide, by decide⟩)⟩
      (by simp [gradeSatisfies, DirectorOrCouncil, twentyTwo, sixteen]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- A pupil with a director's reprimand and 21 unexcused lessons, with no positive change since:
čl. 26 st. 1 tač. 3 grades the conduct "задовољава", tač. 4 "лоше", each on both grounds. -/
theorem conflict : GenuineConflict gradeSatisfies gradePoor :=
  ⟨witness, collide, unsettled⟩

/-- The same pair on the conjunctive reading, with a more serious breach. -/
theorem conflict_conjunctive : GenuineConflict gradeSatisfiesConj gradePoorConj := by
  refine ⟨witnessSerious, ⟨⟨⟨by simp [MeasureImposed, witnessSerious, witness], Or.inl (Or.inl rfl), rfl⟩,
      notImproved rfl _ rfl⟩,
    ⟨⟨by simp [MeasureImposed, witnessSerious, witness], Or.inl (Or.inl rfl), rfl⟩,
      notImproved rfl _ rfl⟩, ?_⟩, ?_⟩
  · intro c ⟨h1, h2⟩
    have : Grade.zadovoljava = Grade.lose := h1.symm.trans h2
    cases this
  · exact unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { sixteen with seriousBreach := true })
        ⟨by simp [MeasureImposed, sixteen], Or.inr ⟨by decide, by decide⟩, rfl⟩
        (by simp [gradePoorConj, gradePoor, DirectorOrCouncil, sixteen]))
      (not_moreSpecific_of (t := { twentyTwo with seriousBreach := true })
        ⟨by simp [MeasureImposed, twentyTwo, sixteen], Or.inr ⟨by decide, by decide⟩, rfl⟩
        (by simp [gradeSatisfiesConj, gradeSatisfies, DirectorOrCouncil, twentyTwo, sixteen]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih0302CrossCheck
