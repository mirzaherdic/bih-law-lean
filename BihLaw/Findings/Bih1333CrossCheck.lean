import BihLaw.Defeasible

/-!
# BIH-1333, cross-check (MH-1287)

Second formalization, written without reading `BihLaw.Findings.Bih1333` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1287 and the texts in
`corpus/canton-sarajevo/zakon-o-studentskom-organizovanju-na-podrucju-kantona-sarajevo/` and
`corpus/canton-sarajevo/zakon-o-visokom-obrazovanju/` (čl. 92, 100).

**The text.**

* čl. 38 st. 1: "Skupština je najviši organ studentskog vijeća SPVU-e kojeg čine predstavnici studenata sa svake studijske godine koji
  su izabrani na tajnim, neposrednim izborima, između kandidata predloženih na izbornoj listi."
* čl. 39 st. 2: "Za članstvo u studentskoj organizaciji ne može se kandidovati student koji ne ispunjava uslove iz čl. 8. i 9. ovog
  Zakona."
* čl. 8 st. 1: "… studenta koji su u posljednje dvije studijske godine skupili minimalno šezdeset ECTS kredita odnosno pet studenata
  koji nisu obnovili dva puta jednu godinu studija (studenti koji studiraju po starom nastavnom planu i programu)."
* čl. 9 st. 3 and 4: the membership fee and the conditions of čl. 8 st. 1 give the right 'da bude biran'.
* čl. 13 st. 1: the union, the parliaments and the faculties' councils are all student organizations.
* čl. 40 st. 1: "Izbori … održavaju se, u pravilu između 15. i 30. aprila u tekućoj akademskoj godini."

**Why first-year students are the case.** A semester carries 30 credits (higher education law čl. 92 st. 1) and credits are recognised
once a course is passed (čl. 100 st. 2). In April a student who enrolled in October has one semester behind them. Some first-year
students can have sixty (credits recognised from other studies, čl. 92 st. 3; a repeated year), so the situation is
the one in which none of the year's students has them, and the model takes each student's credits as a fact. 'U pravilu' lets the
election be held later; the situation is an election held in its regular term, whose credits are those at the candidacy.

**Reading.** 'Predstavnici studenata sa svake studijske godine' are chosen from the students of each year: a year without a member of
its own is not represented. Čl. 9 st. 1 agrees (membership 'bez obzira na … godinu studija'). The number of years is that of the years
with enrolled students. Čl. 38 st. 3 leaves the assembly's composition to the council's general act, which cannot set aside st. 1.

**Priority.** One act. Čl. 38 st. 1 speaks of one body, whoever its voters are; čl. 39 st. 2 of all student organizations, but only
where some student lacks the conditions. Neither is narrower.
-/

namespace BihLaw.Findings.Bih1333CrossCheck

open BihLaw

/-- The student organizations of čl. 13. -/
inductive Organization where
  | union
  | parliament
  | facultyCouncil
  | other
  deriving DecidableEq, Repr

structure Student where
  /-- the study year in which the student is enrolled -/
  year : Nat
  /-- ECTS credits collected in the last two study years, at the candidacy -/
  creditsLastTwoYears : Nat
  /-- studies under the old curriculum -/
  oldCurriculum : Bool
  /-- repeated one study year twice -/
  repeatedTwice : Bool
  /-- paid the membership fee (čl. 9 st. 3) -/
  feePaid : Bool
  deriving DecidableEq, Repr

/-- The conditions of čl. 8 st. 1 and čl. 9 st. 3 and 4. -/
def Student.Qualified (x : Student) : Prop :=
  (60 ≤ x.creditsLastTwoYears ∨ (x.oldCurriculum = true ∧ x.repeatedTwice = false)) ∧ x.feePaid = true

/-- An election for the assembly of a student organization, with the students it represents. -/
structure Election where
  organization : Organization
  students : List Student
  deriving DecidableEq, Repr

/-- Who stands and who is elected. -/
structure Outcome where
  candidates : List Student
  elected : List Student

def src (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law
    act := "Zakon o studentskom organizovanju na području Kantona Sarajevo"
    gazette := "Službene novine Kantona Sarajevo 11/10"
    article := article }

/-- Čl. 38 st. 1: the council's assembly is elected from among the candidates, with a representative from every study year. -/
def everyYear : Norm Election Outcome where
  source := src "čl. 38 st. 1"
  enacted := 20100515
  scope e := e.organization = .facultyCouncil
  deontic := .duty fun e o =>
    (∀ m ∈ o.elected, m ∈ o.candidates ∧ m ∈ e.students) ∧
      ∀ x ∈ e.students, ∃ m ∈ o.elected, m.year = x.year

/-- Čl. 39 st. 2 with čl. 8 st. 1 and čl. 9: in the election of any student organization, a student without the conditions does not
stand. -/
def onlyQualified : Norm Election Outcome where
  source := src "čl. 39 st. 2"
  enacted := 20100515
  scope e := ∃ x ∈ e.students, ¬ x.Qualified
  deontic := .duty fun _ o => ∀ x ∈ o.candidates, x.Qualified

/-- A student who enrolled in October, passed the whole first semester and paid the fee. -/
def freshman : Student := ⟨1, 30, false, false, true⟩

/-- A second-year student with a full first year and winter semester. -/
def sophomore : Student := ⟨2, 90, false, false, true⟩

theorem freshman_not_qualified : ¬ freshman.Qualified := by
  rintro ⟨h | h, _⟩
  · exact absurd h (by decide)
  · exact absurd h.1 (by decide)

theorem sophomore_qualified : sophomore.Qualified := ⟨Or.inl (by decide), rfl⟩

theorem unsettled : ¬ Settled everyYear onlyQualified ∧ ¬ Settled onlyQualified everyYear := by
  refine unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := ⟨.facultyCouncil, [sophomore]⟩) rfl ?_)
    (not_moreSpecific_of (t := ⟨.parliament, [freshman]⟩) ⟨freshman, by simp, freshman_not_qualified⟩ (fun h => by cases h))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)
  rintro ⟨x, hx, hn⟩
  simp only [List.mem_singleton] at hx
  subst hx
  exact hn sophomore_qualified

/-- Wherever a study year has students and none of them is qualified, no election honours both paragraphs. -/
theorem conflict_at (e : Election) (hc : e.organization = .facultyCouncil) (x : Student) (hx : x ∈ e.students)
    (hy : ∀ m ∈ e.students, m.year = x.year → ¬ m.Qualified) : GenuineConflictAt everyYear onlyQualified e := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl hc, Norm.applies_of_no_exceptions rfl ⟨x, hx, hy x hx rfl⟩, ?_⟩, unsettled⟩
  rintro o ⟨⟨hel, hall⟩, hq⟩
  obtain ⟨m, hm, hmy⟩ := hall x hx
  exact hy m (hel m hm).2 hmy (hq m (hel m hm).1)

/-- April, a faculty with two study years; the first-year students have the 30 credits of one semester and have paid the fee. The
assembly must have a representative from the first year (čl. 38 st. 1), and none of its students may stand (čl. 39 st. 2). -/
theorem conflict : GenuineConflict everyYear onlyQualified := by
  refine ⟨⟨.facultyCouncil, [freshman, sophomore]⟩, conflict_at _ rfl freshman (by simp) ?_⟩
  intro m hm hy
  simp only [List.mem_cons, List.mem_nil_iff, or_false] at hm
  rcases hm with rfl | rfl
  · exact freshman_not_qualified
  · exact absurd hy (by decide)

/-- Control: when every year has a qualified student, both can be honoured. -/
theorem no_collision_if_each_year_qualified (e : Election)
    (h : ∀ x ∈ e.students, ∃ m ∈ e.students, m.year = x.year ∧ m.Qualified) : ¬ Collide everyYear onlyQualified e := by
  classical
  intro hc
  refine hc.2.2 ⟨e.students.filter (fun m => decide m.Qualified), e.students.filter (fun m => decide m.Qualified)⟩
    ⟨⟨fun m hm => ⟨hm, (List.mem_filter.1 hm).1⟩, ?_⟩, ?_⟩
  · intro x hx
    obtain ⟨m, hm, hy, hq⟩ := h x hx
    exact ⟨m, List.mem_filter.2 ⟨hm, by simpa using hq⟩, hy⟩
  · intro m hm
    simpa using (List.mem_filter.1 hm).2

end BihLaw.Findings.Bih1333CrossCheck
