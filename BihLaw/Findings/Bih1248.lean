import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1248 (rejected): Child who comes to Kanton 10 from a school abroad during the school year: no enrolment in a higher class on an unrecognised document (Zakon o nostrifikaciji i ekvivalenciji obrazovnih isprava čl. 30 st. 1) vs compulsory education without interruption (state Okvirni zakon o osnovnom i srednjem obrazovanju čl. 12 st. 1, čl. 16 st. 1–2)

Formalized in MH-964. Cantonal laws: the recognition law ("REC", Narodne novine Hercegbosanske županije 11/06 with 5/09 applied, paragraphs
counted by position) and the Zakon o osnovnom školstvu ("PRI", 12/04, 12/08). State law: the framework law ("FWO", Službeni glasnik BiH 18/03).

* REC čl. 30 st. 1: 'Obrazovne županijske ustanove ne mogu upisivati kandidate u viši razred odnosno stupanj obrazovanja temeljem stečene
  obrazovne isprave, a koja podliježe postupku nostrifikacije i ekvivalencije, sukladno odredbama ovoga Zakona.'
* FWO čl. 12 st. 1: 'Svi učenici u dobi obaveznog pohađanja nastave upisuju se u školu u upisnom području u kojem su nastanjeni.' čl. 16
  st. 1: 'Osnovno obrazovanje obavezno je za svu djecu.' st. 2: it 'traje bez prekida tokom perioda koji ne može biti kraći od osam godina'.

**Why there is no collision.** This is not the rule of BIH-1090. There the canton's law forbids to enrol pupils in the primary school at all
('ne mogu upisivati učenike u osnovnu i srednju školu … bez konačnog rješenja'). REC čl. 30 st. 1 forbids one thing: to enrol in a *higher
class* on the strength of the unrecognised document. The school may take the child in at once, in the class the document already shows
finished, and move it up when the decision comes. FWO asks that the child be enrolled and schooled without a break; neither čl. 12 nor čl. 16
says in which class. A school that does so honours both (`compatible`). The canton's own law points the same way: PRI čl. 42 st. 3 obliges
the school to enrol a pupil who moves into its area, and names no class.

This is not a good result for the child, who repeats matter for up to 60 days (REC čl. 20 st. 1); it is no clash of the two texts.

**The reading not taken** (`Placement.nextClassOnDocument`): FWO čl. 4 ('jednakih uslova i prilika za sve, za početak i nastavak daljeg
obrazovanja') read into 'bez prekida', so that the school owes the child the next class at once, on the foreign document. Then the norms collide
until the decision or the certificate for conditional enrolment of REC čl. 20 st. 2 (`collide_if_next_class`). Čl. 4 speaks of equal access and
opportunities and čl. 16 of the length of schooling; neither gives a right to a class before the document is recognised.

**The canton's own pair**, kept in this finding by MH-883: PRI čl. 28 st. 1 ('omogućit će se nastavak obrazovanja na temelju uvjerenja o
obrazovanju stečenom u inozemstvu') does not meet REC čl. 30 st. 1 either. Its st. 2 has foreign certificates recognised 'prema zakonu koji
regulira pitanja nostrifikacije i ekvivalencije stranih obrazovnih isprava', so the education goes on on a certificate recognised under REC
(`primary_law_apart`).
-/

namespace BihLaw.Findings.Bih1248

/-- What FWO čl. 12 and 16 ask of the school for a child who comes from abroad. -/
inductive Placement where
  | anyClass
  | nextClassOnDocument
  deriving DecidableEq, Repr

/-- A child of compulsory age living in the school's area, on a school day after a request for recognition. -/
structure Child where
  /-- The class the foreign document shows finished. -/
  finishedClass : Nat
  /-- The document is subject to recognition (REC čl. 2, 3) and there is no decision. -/
  unrecognised : Bool
  daysSinceRequest : Nat
  /-- A school year has begun and the procedure is late for justified reasons (REC čl. 20 st. 2). -/
  yearBegunAndDelayJustified : Bool
  deriving Repr

/-- What the school does on the day: the class the child is enrolled in, if any, and whether on the strength of the foreign document. -/
structure Enrolment where
  inClass : Option Nat
  onDocument : Bool
  deriving Repr

def recSource (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o nostrifikaciji i ekvivalenciji obrazovnih isprava",
    gazette := "Narodne novine Hercegbosanske županije 11/06, 5/09", article }

def fwoSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 18/03", article := "čl. 12 st. 1, čl. 16 st. 1, 2" }

def priSource : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o osnovnom školstvu",
    gazette := "Narodne novine Hercegbosanske županije 12/04, 12/08", article := "čl. 28" }

/-- REC čl. 20 st. 2: 'Ako se postupak iz opravdanih razloga ne okonča u predviđenom roku, a školska, odnosno akademska godina počne s radom
… podnositelju zahtjeva će se izdati potvrda za uvjetni upis'; čl. 22: it serves 'kao pravni temelj za nastavak obrazovanja'. -/
def conditionalEnrolment : Exception Child :=
  { source := recSource "čl. 20 st. 2, čl. 22"
    holds := fun s => 60 < s.daysSinceRequest ∧ s.yearBegunAndDelayJustified = true }

/-- REC čl. 30 st. 1 (quoted above). Condition: the document is subject to recognition and not recognised. Compliant: the child is not
enrolled, on the strength of the document, in a class above the one it shows finished. -/
def noHigherClass : Norm Child Enrolment :=
  { source := recSource "čl. 30 st. 1"
    scope := fun s => s.unrecognised = true
    exceptions := [conditionalEnrolment]
    deontic := .duty fun s c => ∀ k, c.inClass = some k → c.onDocument = true → k ≤ s.finishedClass }

/-- FWO čl. 12 st. 1 with čl. 16 st. 1 and 2 (quoted above), for a child of compulsory age living in the area on a school day (the situation
type). Compliant: the child is enrolled; on the reading not taken, in the next class on the foreign document. -/
def schooling (r : Placement) : Norm Child Enrolment :=
  { source := fwoSource
    scope := fun _ => True
    deontic := .duty fun s c => (∃ k, c.inClass = some k) ∧
      (r = .nextClassOnDocument → c.inClass = some (s.finishedClass + 1) ∧ c.onDocument = true) }

/-- For every child the school honours both by enrolling it in the class already finished until the decision. -/
theorem compatible (s : Child) : ¬ Collide noHigherClass (schooling .anyClass) s := by
  intro ⟨_, _, h⟩
  refine h { inClass := some s.finishedClass, onDocument := true } ⟨?_, ⟨_, rfl⟩, fun h => Placement.noConfusion h⟩
  intro k hk _
  cases hk
  exact Nat.le_refl _

theorem not_genuine : ¬ GenuineConflict noHigherClass (schooling .anyClass) :=
  fun ⟨s, h⟩ => compatible s h.1

/-- The candidate's witness: a child of ten who finished the fourth class in Germany comes to Livno in October; tenth day after the request. -/
def tenthDay : Child :=
  { finishedClass := 4, unrecognised := true, daysSinceRequest := 10, yearBegunAndDelayJustified := false }

/-- The reading not taken: a right to the fifth class at once collides with REC čl. 30 st. 1. -/
theorem collide_if_next_class : Collide noHigherClass (schooling .nextClassOnDocument) tenthDay := by
  refine ⟨⟨rfl, ?_⟩, Norm.applies_of_no_exceptions rfl trivial, ?_⟩
  · intro e he hh
    have he' : e = conditionalEnrolment := by simpa [noHigherClass] using he
    subst he'
    exact Bool.noConfusion hh.2
  · intro c ⟨h1, _, h2⟩
    obtain ⟨hk, hd⟩ := h2 rfl
    exact absurd (h1 _ hk hd) (by decide)

/-- PRI čl. 28 st. 1 with st. 2 (quoted above): education goes on in the next class on a foreign certificate recognised under REC. -/
def continuation : Norm Child Enrolment :=
  { source := priSource
    scope := fun s => s.unrecognised = false
    deontic := .duty fun s c => c.inClass = some (s.finishedClass + 1) }

/-- The two cantonal norms govern different children. -/
theorem primary_law_apart (s : Child) : ¬ Collide noHigherClass continuation s :=
  fun ⟨ha, hb, _⟩ => Bool.noConfusion (ha.1.symm.trans hb.1)

end BihLaw.Findings.Bih1248
