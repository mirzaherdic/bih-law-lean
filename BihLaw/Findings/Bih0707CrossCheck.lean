import BihLaw.Defects

/-!
# BIH-0707, cross-check (MH-1115)

Second formalization, written without reading `BihLaw.Findings.Bih0707` or the finding's explanation
(`docs/method/cross-check.md`). From the claim and the texts in
`corpus/state/okvirni-zakon-o-visokom-obrazovanju-u-bosni-i-hercegovini/` (Službeni glasnik BiH 59/07, 59/09) and
`corpus/canton-zenicko-dobojski/zakon-o-visokom-obrazovanju/` (12/22 with the amendments up to 19/26 applied).

All articles are of the cantonal law.

**The duty.** čl. 55 st. 3: "Najmanje 15% članova senata su studenti, predstavnici sva tri studijska ciklusa, koje bira
studentski predstavnički organ." It speaks of the senate of a "visokoškolska ustanova" (st. 1, 2), which is a
university or a college (čl. 14 st. 1); a college has a senate (čl. 49 st. 2 tač. b). A private institution settles the
composition of its bodies in its statute (čl. 50); the law does not cover theological institutions (čl. 154 st. 1).

**What makes it impossible.** čl. 14 st. 4: "Visoka škola je visokoškolska ustanova koja je akreditovana za davanje
diploma i stepena prvog ciklusa"; čl. 14 st. 2 gives "akademske stepene sva tri ciklusa" to the university. A student is
in a cycle's programme "na licenciranoj i akreditovanoj visokoškolskoj ustanovi" (čl. 2 tač. o), and only an accredited
institution gives the degrees its accreditation names (čl. 34 st. 1). The student members are chosen by the college's
student body (čl. 55 st. 3, čl. 110 st. 1), made of its students "iz svih studijskih programa i svih studijskih godina"
(čl. 109 st. 3), where the university's body is made of students "iz sva tri studijska ciklusa" (st. 2).

**Readings.**

* "studenti, predstavnici sva tri studijska ciklusa": the student members include a student of each of the three cycles.
  (The state law, čl. 16 st. 4, says it so: "predstavnici studenata iz svakog ciklusa".) A student member represents
  the cycle in which the student studies: a body of first-cycle students has nobody of the third cycle to represent.
  Read as 'of the cycles the institution has', the duty could be met; the words say three.
* A student member is a student of the same institution: čl. 109 st. 1 to 3 build the body from its students.
* čl. 123 allows a programme run jointly by several institutions. It widens no accreditation, and the witness is a
  college without one; the field `joint` leaves open whether such a programme brings students of another cycle.
-/

namespace BihLaw.Findings.Bih0707CrossCheck

open BihLaw

inductive Cycle where
  | first
  | second
  | third
  deriving Repr, DecidableEq

inductive Kind where
  | university
  | college
  deriving Repr, DecidableEq

/-- A higher education institution constituting its senate. -/
structure Institution where
  inCanton : Bool
  isPublic : Bool
  theological : Bool
  kind : Kind
  /-- cycles in which it takes part in a joint programme with another institution (čl. 123) -/
  joint : List Cycle
  deriving Repr, DecidableEq

/-- The cycles in which the institution has students: a university all three (čl. 14 st. 2), a college the first
(čl. 14 st. 4), and those of a joint programme (čl. 123), if any. -/
def HasStudents (s : Institution) (c : Cycle) : Prop :=
  match s.kind with
  | .university => True
  | .college => c = .first ∨ c ∈ s.joint

/-- The senate as constituted: its other members, and the cycle in which each student member studies. -/
structure Senate where
  others : Nat
  students : List Cycle
  deriving Repr, DecidableEq

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o visokom obrazovanju",
    gazette := "Službene novine Zeničko-dobojskog kantona 12/22, 15/24 – autentično tumačenje, 5/25, 12/26, 19/26",
    article }

/-- The student members are at least 15 % of the members. -/
def Quota (c : Senate) : Prop := 15 * (c.others + c.students.length) ≤ 100 * c.students.length

/-- čl. 55 st. 3. Conditions: a public institution of the canton, university or college. Exception: čl. 154 st. 1.
Compliance: the quota; a student of each cycle among the student members; and, as the student body elects its own
students (čl. 109 st. 2, 3, čl. 110 st. 1), each of them from a cycle in which the institution has students. -/
def senateStudents : Norm Institution Senate :=
  { source := cantonSrc "čl. 55 st. 3",
    scope := fun s => s.inCanton = true ∧ s.isPublic = true,
    exceptions := [{ source := cantonSrc "čl. 154 st. 1", holds := fun s => s.theological = true }],
    deontic := .duty fun s c =>
      Quota c ∧ (∀ y : Cycle, y ∈ c.students) ∧ ∀ y ∈ c.students, HasStudents s y }

/-- No public college without a joint third-cycle programme can compose its senate as čl. 55 st. 3 asks. -/
theorem impossible_for_college (s : Institution) (hc : s.inCanton = true) (hp : s.isPublic = true)
    (ht : s.theological = false) (hk : s.kind = .college) (hj : Cycle.third ∉ s.joint) :
    ImpossibleDutyAt senateStudents s := by
  refine ⟨⟨⟨hc, hp⟩, ?_⟩, ?_⟩
  · intro e he
    cases List.mem_singleton.1 he
    intro h
    have h' : s.theological = true := h
    rw [ht] at h'
    cases h'
  · intro c h
    have h3 : HasStudents s .third := h.2.2 _ (h.2.1 .third)
    simp only [HasStudents, hk] at h3
    cases h3 with
    | inl h => cases h
    | inr h => exact hj h

/-- A public college in the canton with first-cycle programmes of its own only. -/
def witness : Institution :=
  { inCanton := true, isPublic := true, theological := false, kind := .college, joint := [] }

/-- The senate of `witness` must hold a student of the third cycle, whom the college does not have. -/
theorem defect : ImpossibleDuty senateStudents :=
  ⟨witness, impossible_for_college witness rfl rfl rfl rfl (by intro h; cases h)⟩

/-- Control: a university can comply, for instance with three students, one of each cycle, among twenty members. -/
theorem university_can_comply (s : Institution) (hk : s.kind = .university) :
    ¬ ImpossibleDutyAt senateStudents s := by
  intro ⟨_, hno⟩
  refine hno ⟨17, [.first, .second, .third]⟩ ⟨by unfold Quota; decide, fun y => by cases y <;> decide, ?_⟩
  intro y _
  simp only [HasStudents, hk]

end BihLaw.Findings.Bih0707CrossCheck
