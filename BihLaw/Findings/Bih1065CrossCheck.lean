import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1065, cross-check (MH-1220)

Second formalization, written without reading `BihLaw.Findings.Bih1065` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1220 and the text in
`corpus/canton-srednjobosanski/zakon-o-osnovnoj-skoli/` (11/01 with 17/04 applied; 17/04 touched neither čl. 33 nor čl. 90).

**The texts.**

* čl. 33 st. 3: "Upis u specijalnu osnovnu školu obavlja se na osnovu nalaza i mišljenja komisije za ocjenjivanje sposobnosti i
  razvrstavanje djece s teškoćama u psihičkom i tjelesnom razvoju i rješenja o kategorizaciji djeteta, koje donosi općinska služba za
  socijalnu zaštitu."
* čl. 33 st. 4: "Upis iz prethodnoga stava traje od početka maja do kraja septembra."
* čl. 90 st. 1 item 5: "Novčanom kaznom u iznosu od 1.000,00 do 5.000,00 KM kaznit će se za prekršaj osnovna škola: … ako redovna
  osnovna škola u mjesecu aprilu, a specijalna osnovna škola u mjesecu maju, ne upišu odraslu djecu sa svog školskog područja (član 33
  ovoga zakona)". 'odraslu djecu' is read as children who have reached school age (so also the corpus notes): adults have čl. 33 st. 6.
* čl. 90 st. 2: for the same misdemeanours the responsible person in the school is fined 200 to 500 KM.
* čl. 3 st. 1, 2 and 4: who is of compulsory school age; the Ministry may let schooling begin a year earlier or later.

**Readings.**

* St. 4 is the act's only rule on when a special school enrols. It fixes no last day of a duty, it says how long enrolment lasts; an
  enrolment on any day in it is lawful. That is the permission.
* Item 5 makes it a misdemeanour of the special school that a child of its area is not enrolled in May. The duty it presupposes is to
  have the child enrolled by the end of May.
* The bracket '(član 33 ovoga zakona)' names the provision breached. It cannot remove the collision, because item 5 states the month
  itself: to measure the offence by the period of st. 4 one would have to strike 'u mjesecu maju'. For the regular school the two months
  agree (čl. 33 st. 2 'tokom mjeseca aprila'), which shows that item 5 means to repeat the enrolment period and misstates it for the
  special school.
* Without the finding and the decision of st. 3 the school may not enrol at all, so a child who has them only after May is taken out of
  item 5 by an exception (`noPapers`), and the finding does not rest on such a child.

**Priority.** One act, so no *lex posterior*. The conditions cross: st. 3 and 4 need the papers and know no school area nor compulsory
age (a child of another area, or one admitted a year early under čl. 3 st. 4, is enrolled in the same period); item 5 names the area and
the age and no papers. Nor is either a special rule in substance: item 5 sanctions the very article it departs from.
-/

namespace BihLaw.Findings.Bih1065CrossCheck

open BihLaw

/-- A child and a primary school in one calendar year. Months are 1 to 12. -/
structure Situation where
  /-- the school is a 'specijalna osnovna škola' (čl. 2 st. 1, čl. 17 st. 2) -/
  specialSchool : Bool
  /-- the month in which the commission's finding and the decision on categorisation (čl. 33 st. 3) are both there; `none`: they are not -/
  papers : Option Nat
  /-- the child lives in the school's area ('sa svog školskog područja') -/
  ownArea : Bool
  /-- the child has reached compulsory school age (čl. 3 st. 1 and 2) -/
  schoolAge : Bool
  /-- the Ministry has let the child's schooling begin a year later (čl. 3 st. 4) -/
  postponed : Bool

/-- The month in which the school enrols the child; `none`: it does not. -/
abbrev Conduct := Option Nat

def src (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law
    act := "Zakon o osnovnoj školi"
    gazette := "Službene novine Srednjobosanskog kantona 11/01, 17/04"
    article }

/-- čl. 33 st. 3 and 4. Conditions: a special primary school; the finding and the decision are there at some time before the period
ends. Allows: enrolling the child, once they are there, in any month from May to September. -/
def period : Norm Situation Conduct where
  source := src "čl. 33 st. 3, 4"
  scope s := s.specialSchool = true ∧ ∃ p, s.papers = some p ∧ p ≤ 9
  deontic := .permission fun s c => ∃ m p, c = some m ∧ s.papers = some p ∧ p ≤ m ∧ 5 ≤ m ∧ m ≤ 9

/-- čl. 33 st. 3: enrolment is made on the basis of the finding and the decision, so a child who has none by the end of May cannot be
enrolled in May. -/
def noPapers : Exception Situation where
  source := src "čl. 33 st. 3"
  holds s := ∀ p, s.papers = some p → 5 < p

/-- čl. 3 st. 4: the Ministry has postponed the start of schooling. -/
def startPostponed : Exception Situation where
  source := src "čl. 3 st. 4"
  holds s := s.postponed = true

/-- čl. 90 st. 1 item 5 for the special school (st. 2 for its responsible person, `article`). Conditions: a special primary school, a
child of school age, of its area. Duty: the child is enrolled by the end of May. -/
def offence (article : String) : Norm Situation Conduct where
  source := src article
  scope s := s.specialSchool = true ∧ s.schoolAge = true ∧ s.ownArea = true
  exceptions := [noPapers, startPostponed]
  deontic := .duty fun _ c => ∃ m, c = some m ∧ m ≤ 5

/-- A child of school age from the area of a special school, whose finding and decision are there in May. -/
def witness : Situation :=
  { specialSchool := true, papers := some 5, ownArea := true, schoolAge := true, postponed := false }

theorem offence_applies (article : String) : (offence article).applies witness := by
  refine ⟨⟨rfl, rfl, rfl⟩, ?_⟩
  intro e he
  simp only [offence, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · intro h
    exact absurd (h 5 rfl) (by decide)
  · intro h
    cases h

/-- The school enrols the child in June. -/
theorem collide (article : String) : Collide period (offence article) witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, 5, rfl, by decide⟩, offence_applies article, some 6, ?_, ?_⟩
  · exact ⟨6, 5, rfl, rfl, by decide, by decide, by decide⟩
  · intro ⟨m, hm, h⟩
    cases hm
    exact absurd h (by decide)

/-- st. 3 and 4 also cover a child of another area; item 5 does not. -/
theorem period_not_narrower (article : String) : ¬ MoreSpecific period (offence article) :=
  not_moreSpecific_of
    (t := { specialSchool := true, papers := some 5, ownArea := false, schoolAge := true, postponed := false })
    ⟨rfl, 5, rfl, by decide⟩ (fun h => by cases h.2.2)

/-- Item 5 names no papers. -/
theorem offence_not_narrower (article : String) : ¬ MoreSpecific (offence article) period :=
  not_moreSpecific_of
    (t := { specialSchool := true, papers := none, ownArea := true, schoolAge := true, postponed := false })
    ⟨rfl, rfl, rfl⟩ (fun h => by obtain ⟨_, _, h, _⟩ := h; cases h)

theorem genuine (article : String) : GenuineConflict period (offence article) :=
  ⟨witness, collide article,
    unsettled_within_act_of_incomparable rfl (period_not_narrower article) (offence_not_narrower article)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- A special school enrols in June a child of school age from its area whose finding and decision were there in May. Čl. 33 st. 4 lets
enrolment last to the end of September, so the enrolment is lawful; čl. 90 st. 1 item 5 fines the school because it did not enrol the
child in May. -/
theorem conflict : GenuineConflict period (offence "čl. 90 st. 1") :=
  genuine _

/-- The same for the responsible person in the school (čl. 90 st. 2). -/
theorem conflict_responsible_person : GenuineConflict period (offence "čl. 90 st. 2") :=
  genuine _

/-- Control: a child whose papers come only after May is outside item 5, so nothing collides. -/
theorem no_collision_late_papers (article : String) (s : Situation) (p : Nat) (h : s.papers = some p) (hp : 5 < p) :
    ¬ Collide period (offence article) s := by
  refine not_collide_of_defeated_right ⟨noPapers, List.Mem.head _, ?_⟩
  intro q hq
  rw [h] at hq
  cases hq
  exact hp

end BihLaw.Findings.Bih1065CrossCheck
