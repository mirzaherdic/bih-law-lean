import BihLaw.Defeasible
import BihLaw.Temporal

/-!
# BIH-1065: enrolment in a special primary school lasts from the beginning of May to the end of September (čl. 33 st. 4), but a special school that does not enrol the children of its area "u mjesecu maju" commits a misdemeanour (čl. 90 st. 1 item 5)

Formalized in MH-919.

Srednjobosanski kanton, Zakon o osnovnoj školi (Službene novine Srednjobosanskog kantona 11/01, 17/04; 17/04 applied in
`corpus/`, no official consolidated text; both provisions stand as in 11/01). Čl. 6 to 12 and 92 to 99 are missing from the
source, so a rule there that bears on the pair is not excluded.

* čl. 33 st. 3 and 4: the enrolment in a special school is done "na osnovu nalaza i mišljenja komisije … i rješenja o
  kategorizaciji djeteta" and "traje od početka maja do kraja septembra".
* čl. 90 st. 1 item 5: a fine of 1.000 to 5.000 KM for the school "ako redovna osnovna škola u mjesecu aprilu, a specijalna
  osnovna škola u mjesecu maju, ne upišu odraslu djecu sa svog školskog područja (član 33 ovoga zakona)".

**The readings the finding rests on.**
* St. 4 gives the enrolment itself five months: a child who comes with the documents in June is enrolled in time, and the
  school may enrol it. It is not only a period for a duty the school could always perform in May: the enrolment waits for the
  documents of st. 3, which a municipal service issues, and for the parents, who answer for it (čl. 37 st. 1).
* Item 5 is read by its words: it names the month itself, "u mjesecu maju". The reference "(član 33 ovoga zakona)" may be
  taken as the measure instead (`itemByReference`): only a school that breaches čl. 33 is fined, and nothing collides
  (`no_collision_by_reference`). That reading puts "by the end of September" where the item says "in May".
  The federal Zakon o prekršajima (Službene novine Federacije BiH 63/14, 19/25) čl. 2 st. 3 ("Nema prekršaja ukoliko je
  isključena protivpravnost ili krivica …") may lead a court to the same result; it would then acquit because čl. 33 allows
  what item 5 describes as an offence, which is the contradiction, not its absence from the text.

Modelling choices.
* Situation: one child of school age ("odraslu djecu", read as children who have reached school age, `meta.json`), the
  school, the enrolment year, and the day the papers the enrolment is based on reach the school (st. 1: the list; st. 3:
  the finding and the decision). Conduct: the day the school enrols the child, or `none`.
* Item 5 is one offence for both kinds of school, each with its month, and is written as one norm.
-/

namespace BihLaw.Findings.Bih1065

inductive SchoolKind where
  /-- "redovna osnovna škola" -/
  | regular
  /-- "specijalna osnovna škola" -/
  | special
  deriving Repr, DecidableEq

/-- The enrolment of a child of school age in one year. -/
structure Case where
  school : SchoolKind
  /-- the child is from the school's area ("sa svog školskog područja"; čl. 10a st. 1: every public school has one) -/
  fromArea : Bool
  /-- the calendar year of the enrolment -/
  year : Nat
  /-- the day the school has the papers the enrolment is based on (čl. 33 st. 1 or 3) -/
  papersOn : Date

/-- The day the school enrols the child; `none` when it does not. -/
abbrev Enrolled := Option Date

/-- Enrolled on a calendar day of the case's year, in a month from `first` to `last`. -/
def EnrolledIn (s : Case) (first last : Nat) (c : Enrolled) : Prop :=
  ∃ d, c = some d ∧ d.Valid ∧ d.year = s.year ∧ first ≤ d.month ∧ d.month ≤ last

/-- The enrolment has its basis: the papers are there on the day of enrolment. -/
def HasBasis (s : Case) (c : Enrolled) : Prop := ∀ d, c = some d → s.papersOn ≤ d

def src (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o osnovnoj školi",
    gazette := "Službene novine Srednjobosanskog kantona 11/01, 17/04", article }

/-- čl. 33 st. 4: "Upis iz prethodnoga stava traje od početka maja do kraja septembra.", with st. 3: "Upis u specijalnu
osnovnu školu obavlja se na osnovu nalaza i mišljenja komisije za ocjenjivanje sposobnosti i razvrstavanje djece s teškoćama
u psihičkom i tjelesnom razvoju i rješenja o kategorizaciji djeteta, koje donosi općinska služba za socijalnu zaštitu."

Conditions encoded: enrolment in a special school. Allows: enrolling the child on any day from 1 May to 30 September on
which the finding and the decision are there. -/
def enrolmentPeriod : Norm Case Enrolled :=
  { source := src "čl. 33 st. 4"
    enacted := 20010901
    scope := fun s => s.school = .special
    deontic := .permission fun s c => EnrolledIn s 5 9 c ∧ HasBasis s c }

/-- čl. 90 st. 1 item 5: "Novčanom kaznom u iznosu od 1.000,00 do 5.000,00 KM kaznit će se za prekršaj osnovna škola: … ako
redovna osnovna škola u mjesecu aprilu, a specijalna osnovna škola u mjesecu maju, ne upišu odraslu djecu sa svog školskog
područja (član 33 ovoga zakona)".

Conditions encoded: a regular or a special school, and a child from its area. Compliant (the conduct not fined): the child
is enrolled in April by a regular school, in May by a special one. -/
def fineItem : Norm Case Enrolled :=
  { source := src "čl. 90 st. 1 tač. 5"
    enacted := 20010901
    scope := fun s => s.fromArea = true
    deontic := .duty fun s c =>
      match s.school with
      | .regular => EnrolledIn s 4 4 c
      | .special => EnrolledIn s 5 5 c }

/-- Witness: a special school and a child of its area whose decision on categorisation reaches the school on 10 June. -/
def witness : Case := { school := .special, fromArea := true, year := 2026, papersOn := ⟨2026, 6, 10⟩ }

/-- Enrolled on 20 June. -/
def on20June : Enrolled := some ⟨2026, 6, 20⟩

/-- An enrolment on 20 June is no enrolment in May. -/
theorem june_not_may (s : Case) : ¬ EnrolledIn s 5 5 on20June := by
  intro ⟨d, hd, _, _, _, h⟩
  cases hd
  exact absurd h (by decide)

theorem collide : Collide enrolmentPeriod fineItem witness :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    on20June,
    ⟨⟨_, rfl, by decide, rfl, by decide, by decide⟩, by intro d hd; cases hd; decide⟩,
    june_not_may witness⟩

/-- The witness in words: a special school enrols a child of its area on 20 June, ten days after the decision on the child's
categorisation arrived. The enrolment "traje … do kraja septembra", so it is in time; the school has not enrolled the child
"u mjesecu maju", so it is fined. One act; the conditions cross (item 5 also covers regular schools, st. 4 also children from
outside the area) and no clause orders them. -/
theorem conflict : GenuineConflict enrolmentPeriod fineItem :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { witness with fromArea := false }) rfl (fun h => nomatch h))
      (not_moreSpecific_of (t := { witness with school := .regular }) rfl (fun h => nomatch h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The collision does not depend on late papers: with the papers there since March, a child brought in June collides too. -/
theorem collide_early_papers :
    Collide enrolmentPeriod fineItem { witness with papersOn := ⟨2026, 3, 10⟩ } :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    on20June,
    ⟨⟨_, rfl, by decide, rfl, by decide, by decide⟩, by intro d hd; cases hd; decide⟩,
    june_not_may _⟩

/-- With the papers on 10 June the school cannot avoid the fine at all: no enrolment is both in May and based on them. -/
theorem no_day_honours_both (c : Enrolled) : ¬ (EnrolledIn witness 5 5 c ∧ HasBasis witness c) := by
  intro ⟨⟨d, hd, hv, hy, h1, h2⟩, hb⟩
  have h := hb d hd
  rw [Date.le_def] at h
  have hdays := hv.2.2.2
  have hle := Date.daysIn_le d.year d.month
  simp only [Date.key, witness] at h hy
  omega

/-- Control: an enrolment in May honours both. -/
theorem may_honours_both :
    (EnrolledIn { witness with papersOn := ⟨2026, 3, 10⟩ } 5 5 (some ⟨2026, 5, 15⟩)) ∧
      HasBasis { witness with papersOn := ⟨2026, 3, 10⟩ } (some ⟨2026, 5, 15⟩) :=
  ⟨⟨_, rfl, by decide, rfl, by decide, by decide⟩, by intro d hd; cases hd; decide⟩

/-- The reading not taken: item 5 measured by the article it cites, so that a special school is fined only when it has not
enrolled the child within the period of čl. 33 st. 4. -/
def itemByReference : Norm Case Enrolled :=
  { fineItem with
    deontic := .duty fun s c =>
      match s.school with
      | .regular => EnrolledIn s 4 4 c
      | .special => EnrolledIn s 5 9 c }

/-- On that reading nothing collides, so the finding depends on reading item 5 by its words. -/
theorem no_collision_by_reference (s : Case) : ¬ Collide enrolmentPeriod itemByReference s := by
  intro ⟨ha, _, c, hp, hn⟩
  have hs : s.school = .special := ha.1
  apply hn
  simp only [hs]
  exact hp.1

end BihLaw.Findings.Bih1065
