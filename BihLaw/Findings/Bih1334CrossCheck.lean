import BihLaw.Defeasible

/-!
# BIH-1334, cross-check (MH-1287)

Second formalization, written without reading `BihLaw.Findings.Bih1334` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1287 and the texts in
`corpus/state/okvirni-zakon-o-visokom-obrazovanju-u-bosni-i-hercegovini/` (the framework law) and
`corpus/canton-sarajevo/zakon-o-studentskom-organizovanju-na-podrucju-kantona-sarajevo/` (the cantonal law).

**The framework law.**

* čl. 36 st. 1: students 'primljeni i upisani' in an institution. St. 2: "Studenti imaju sljedeća prava, koja mogu biti dodatno
  razrađena u statutu ustanove: … - učestvovati na izborima za studentska mjesta u studentskim predstavničkim i drugim tijelima
  ustanovljenim u skladu sa statutom ustanove, …"
* čl. 40 st. 1: the institution's statute provides for the student representative body.
* čl. 65: the law does not apply to theological faculties, schools and academies.
* čl. 63 st. 1: cantonal laws on higher education are brought into line with it within six months.

**The cantonal law.**

* čl. 39 st. 2: "Za članstvo u studentskoj organizaciji ne može se kandidovati student koji ne ispunjava uslove iz čl. 8. i 9. ovog
  Zakona."
* čl. 8 st. 1: sixty ECTS credits in the last two study years or, under the old curriculum, no year repeated twice.
* čl. 9 st. 3 and 4: the membership fee; with it and the conditions of čl. 8 st. 1 the student gains the right 'da bude biran'.
* čl. 13 st. 1 tač. b and c, čl. 25 st. 1: the students' parliament of an institution and its faculty councils are student
  organizations, set up also under the institution's general act.

**Reading.** To take part in elections 'za studentska mjesta' is to vote and to stand: the text gives the right to 'studenti', with
no condition, and does not limit it to voting. That the statute may 'dodatno razraditi' the right lets the institution arrange its
exercise; it is no power to take it from some students, and none for a cantonal law. The cantonal union is left out: it is not a
body set up under an institution's statute.

**Priority.** Two legal orders; the framework law binds the canton, and neither text gives way to the other.
-/

namespace BihLaw.Findings.Bih1334CrossCheck

open BihLaw

/-- The body whose student seats are filled. -/
inductive Body where
  /-- the students' parliament of the institution, or the council of a faculty (cantonal law čl. 13 st. 1 tač. b, c) -/
  | parliamentOrCouncil
  /-- the cantonal union of students (čl. 13 st. 1 tač. a), an association of parliaments -/
  | cantonalUnion
  deriving DecidableEq, Repr

/-- A person who wants to stand for a student seat. -/
structure Situation where
  /-- admitted to and enrolled in a higher education institution -/
  enrolled : Bool
  /-- the institution is in Kanton Sarajevo -/
  inCantonSarajevo : Bool
  /-- a theological faculty, school or academy (framework law čl. 65) -/
  theological : Bool
  body : Body
  /-- the body was set up in accordance with the institution's statute -/
  underStatute : Bool
  /-- ECTS credits collected in the last two study years -/
  creditsLastTwoYears : Nat
  /-- studies under the old curriculum -/
  oldCurriculum : Bool
  /-- repeated one study year twice -/
  repeatedTwice : Bool
  /-- paid the membership fee -/
  feePaid : Bool
  deriving DecidableEq, Repr

/-- The conduct: whether the student stands as a candidate. -/
abbrev Stands := Bool

/-- The conditions of čl. 8 st. 1 and čl. 9 st. 3 and 4 of the cantonal law. -/
def Qualified (s : Situation) : Prop :=
  (60 ≤ s.creditsLastTwoYears ∨ (s.oldCurriculum = true ∧ s.repeatedTwice = false)) ∧ s.feePaid = true

/-- Framework law čl. 36 st. 2: an enrolled student may take part, so also stand, in elections for student seats. -/
def mayStand : Norm Situation Stands where
  source :=
    { jurisdiction := .state, rank := .law
      act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini"
      gazette := "Službeni glasnik BiH 59/07, 59/09"
      article := "čl. 36 st. 2" }
  enacted := 20070815
  scope s := s.enrolled = true ∧ s.body = .parliamentOrCouncil ∧ s.underStatute = true
  exceptions :=
    [{ source :=
        { jurisdiction := .state, rank := .law
          act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini"
          gazette := "Službeni glasnik BiH 59/07, 59/09"
          article := "čl. 65" }
       holds := fun s => s.theological = true }]
  deontic := .permission fun _ stands => stands = true

/-- Cantonal law čl. 39 st. 2: a student without the conditions of čl. 8 and 9 may not stand for a student organization. -/
def mayNotStand : Norm Situation Stands where
  source :=
    { jurisdiction := .canton "Sarajevo", rank := .law
      act := "Zakon o studentskom organizovanju na području Kantona Sarajevo"
      gazette := "Službene novine Kantona Sarajevo 11/10"
      article := "čl. 39 st. 2" }
  enacted := 20100515
  scope s := s.enrolled = true ∧ s.inCantonSarajevo = true ∧ ¬ Qualified s
  deontic := .duty fun _ stands => stands = false

/-- Every student of a non-theological institution in the canton who lacks the credits or the fee is a case of the conflict. -/
theorem conflict_at (s : Situation) (he : s.enrolled = true) (hc : s.inCantonSarajevo = true) (ht : s.theological = false)
    (hb : s.body = .parliamentOrCouncil) (hu : s.underStatute = true) (hq : ¬ Qualified s) :
    GenuineConflictAt mayStand mayNotStand s := by
  refine ⟨⟨⟨⟨he, hb, hu⟩, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨he, hc, hq⟩, true, rfl, fun h => by cases h⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro e hm
  simp only [mayStand, List.mem_singleton] at hm
  subst hm
  simp [ht]

/-- A first-year student in April with 30 credits and the fee paid wants to stand for the faculty's students' council: the framework
law gives the right to take part in the election, the cantonal law forbids the candidacy. -/
theorem conflict : GenuineConflict mayStand mayNotStand := by
  refine ⟨⟨true, true, false, .parliamentOrCouncil, true, 30, false, false, true⟩,
    conflict_at _ rfl rfl rfl rfl rfl ?_⟩
  rintro ⟨h | h, _⟩
  · exact absurd h (by decide)
  · exact absurd h.1 (by decide)

/-- The fee alone is enough: a student with all the credits who did not pay it. -/
theorem conflict_fee_only :
    GenuineConflictAt mayStand mayNotStand ⟨true, true, false, .parliamentOrCouncil, true, 120, false, false, false⟩ :=
  conflict_at _ rfl rfl rfl rfl rfl (fun h => absurd h.2 (by decide))

end BihLaw.Findings.Bih1334CrossCheck
