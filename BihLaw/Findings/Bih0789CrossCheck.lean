import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0789, cross-check (MH-1136)

Second formalization, written without reading `BihLaw.Findings.Bih0789` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim in MH-1136 and the text in `corpus/`: OZOSO = Okvirni zakon o
osnovnom i srednjem obrazovanju u BiH (18/03), ZSŠ = Zakon o odgoju i obrazovanju u srednjoj školi of
Zapadnohercegovački kanton (20/17, 11/24).

**The state's rule.** OZOSO čl. 9 st. 2: "Imajući na umu različitost ubjeđenja/vjerovanja u BiH, učenici će pohađati časove
vjeronauke samo ako su u skladu s njihovim ubjeđenjem ili ubjeđenjima njihovih roditelja." The condition is on
attending the classes, in the present tense and with no date: it must hold when the pupil attends, not only at
enrolment. A pupil whose convictions, and whose parents', the classes do not accord with may stay away (st. 4: pupils
who do not wish to attend are not to be put at a disadvantage). 'Ili' leaves open whose conviction decides when the two
differ; the norm below applies only where the classes accord with neither, so the reading does not matter.

**The canton's rule.** ZSŠ čl. 13 st. 2: "Za učenika koji izabere određeni vjeronauk nastava tog vjeronauka postaje obvezan
predmet do kraja srednjoškolskog obrazovanja, osim ako učenik, odnosno roditelj/ skrbnik na početku školske godine ne
zatraži prekid pohađanja nastave vjeronauka ili promjenu vrste vjeronauka." Čl. 55 st. 3 tač. a makes attending the
compulsory part of the programme a duty of the pupil. A request later in the year has no effect: the only way out
is at the start of a school year.

**Open term.** Whether the classes accord with the convictions is for the pupil and the parents to say; the theorems take
it as a hypothesis. The module as committed before the comparison (eb7d99a60) had it as two `Bool` fields, one for the
pupil and one for the parents, both false in the witness; changed after the comparison, as the method asks for open terms.
-/

namespace BihLaw.Findings.Bih0789CrossCheck

open BihLaw

/-- A pupil on a day with a class of the religious education chosen. -/
structure Situation where
  /-- a pupil of a secondary school in the canton, secondary education not finished -/
  inCanton : Bool
  /-- the pupil or a parent chose this religious education (ZSŠ čl. 13 st. 1) -/
  chosen : Bool
  /-- at the start of this school year a stop, or a change to another religious education, was requested -/
  requestedAtStart : Bool
  /-- a stop was requested later in this school year -/
  requestedLater : Bool
  /-- the pupil need not come for a reason unrelated to religion (illness, čl. 63 st. 3; completing school by
  examinations, čl. 58 st. 3) -/
  otherwiseExcused : Bool
  deriving DecidableEq, Repr

inductive Conduct where
  | attend | stayAway
  deriving DecidableEq, Repr

def ozoso (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 18/03", article }

def zss (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o odgoju i obrazovanju u srednjoj školi"
    gazette := "Narodne novine Županije Zapadnohercegovačke 20/17, 11/24", article }

/-- The classes accord now with the pupil's or with the parents' convictions. -/
def accords : OpenTerm Situation :=
  { term := "u skladu s njihovim ubjeđenjem ili ubjeđenjima njihovih roditelja"
    source := ozoso "čl. 9 st. 2"
    decidedBy := "the pupil and the parents"
    why := "a conviction is their own; the law gives no test for it" }

/-- ZSŠ čl. 13 st. 2: "osim ako učenik, odnosno roditelj/ skrbnik na početku školske godine ne zatraži prekid …". -/
def startOfYear : Exception Situation :=
  { source := zss "čl. 13 st. 2", holds := fun s => s.requestedAtStart = true }

def excused : Exception Situation :=
  { source := zss "čl. 58 st. 3; čl. 63 st. 3", holds := fun s => s.otherwiseExcused = true }

/-- OZOSO čl. 9 st. 2 (quoted above), binding the canton and its schools by čl. 1 st. 16. Condition: the classes accord
neither with the pupil's nor with the parents' convictions. The pupil may stay away. -/
def stateNorm : Norm Situation Conduct :=
  { source := ozoso "čl. 9 st. 2; čl. 1 st. 16"
    enacted := 20030701
    scope := fun s => ¬ accords.Holds s
    deontic := .permission fun _ c => c = .stayAway }

/-- The same provision as its words put it, a limit on attendance: the pupil attends only if the classes accord with
one or the other's conviction. -/
def stateLimit : Norm Situation Conduct :=
  { source := ozoso "čl. 9 st. 2; čl. 1 st. 16"
    enacted := 20030701
    scope := fun _ => True
    deontic := .duty fun s c => c = .attend → accords.Holds s }

/-- ZSŠ čl. 13 st. 2 with čl. 55 st. 3 tač. a (quoted above). Conditions: a pupil in the canton, religious education chosen,
until the end of secondary education. Exceptions: a request at the start of the school year; absence excused on
other grounds. The pupil attends. -/
def cantonNorm : Norm Situation Conduct :=
  { source := zss "čl. 13 st. 2"
    enacted := 20171124
    scope := fun s => s.inCanton = true ∧ s.chosen = true
    exceptions := [startOfYear, excused]
    deontic := .duty fun _ c => c = .attend }

theorem canton_applies {s : Situation} (h : cantonNorm.scope s) (hr : s.requestedAtStart = false)
    (he : s.otherwiseExcused = false) : cantonNorm.applies s := by
  refine ⟨h, ?_⟩
  intro e hm
  have : e = startOfYear ∨ e = excused := by simpa [cantonNorm] using hm
  rcases this with rfl | rfl
  · simp [startOfYear, hr]
  · simp [excused, he]

/-- A pupil who chose Catholic religious education on enrolment. In January the classes no longer accord with the pupil's
or the parents' convictions, and they ask to stop. None of them asked at the start of the year. -/
def witness : Situation :=
  { inCanton := true, chosen := true, requestedAtStart := false, requestedLater := true
    otherwiseExcused := false }

/-- Until the next school year the canton requires the pupil to attend, the state law lets them stay away. Two legal
orders, neither norm yields: genuine. -/
theorem conflict (h : ¬ accords.Holds witness) : GenuineConflict stateNorm cantonNorm :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl h, canton_applies ⟨rfl, rfl⟩ rfl rfl, .stayAway, rfl,
      fun h => nomatch h⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same collision with the state's rule read as a limit on attendance: two duties no conduct meets. -/
theorem conflict_as_duty (h : ¬ accords.Holds witness) : GenuineConflict stateLimit cantonNorm := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl trivial, canton_applies ⟨rfl, rfl⟩ rfl rfl, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c ⟨h1, h2⟩
  exact h (h1 h2)

/-- Control: a request at the start of the year removes the collision. -/
theorem no_collide_requested (s : Situation) (h : s.requestedAtStart = true) : ¬ Collide stateNorm cantonNorm s :=
  not_collide_of_defeated_right ⟨startOfYear, by simp [cantonNorm], h⟩

/-- Control: while the classes accord with the pupil's or the parents' convictions, nothing collides. -/
theorem no_collide_accord (s : Situation) (h : accords.Holds s) : ¬ Collide stateNorm cantonNorm s :=
  fun hc => hc.1.1 h

end BihLaw.Findings.Bih0789CrossCheck
