import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0048: pregnant employee: reassignment to other work forbidden except in the cases of čl. 36 st. 1 (čl. 34) vs reassignment allowed in the interest of her health found by an authorised doctor (čl. 35 st. 1)

Zakon o radu u institucijama Bosne i Hercegovine (Službeni glasnik BiH 26/04, 7/05, 48/05, 60/10,
32/13, 93/17, 59/22, 88/23; the Parliamentary Assembly's unofficial consolidated text). Rejected
candidate, proved here (MH-279).

Čl. 34 forbids the employer to reassign a pregnant woman to other work, 'osim u slučajevima iz člana 36.
stav 1.'; čl. 36 st. 1 grants twelve months of maternity leave and names no case of reassignment, so read
as printed the exception is empty. Čl. 35 st. 1 allows a woman to be reassigned during pregnancy (or
breastfeeding) 'ako je to u interesu njenog zdravstvenog stanja koje je utvrdio ovlašteni ljekar'. A
pregnant employee whose doctor finds her post harmful to her health falls under both: čl. 35 st. 1 allows
the reassignment, čl. 34 forbids it (`collide`).

The cases are nested. Within the pregnancy case, čl. 35 st. 1 has every condition of čl. 34 (a pregnant
employee, reassigned to other work) and one more: the authorised doctor's finding that the reassignment is
in the interest of her health. It is strictly narrower, in the same act, and neither article says it
prevails over the other. So *lex specialis* settles the collision for čl. 35 st. 1 (`settled`): a
pregnant employee may be reassigned on the doctor's finding, and čl. 34 forbids every other reassignment.
Read as the evident slip for 'člana 35. stav 1.' (the article that follows, the only one on reassignment
during pregnancy), the exception of čl. 34 itself takes the doctor's case out, and nothing collides at all
(`not_genuine_intended`). Either way the legal order settles it. The wrong reference is a drafting slip,
not a conflict; the cross-reference linter cannot see it because čl. 36 st. 1 exists.

Modelling choices.
* The situation type is a reassignment of a pregnant employee to other work at the same place of work
  (moving her to another place needs her written consent, čl. 35 st. 4, and is left out). The
  breastfeeding case of čl. 35 st. 1 ('odnosno dojenja djeteta') is outside the type: čl. 34 does not speak
  of it, so it can collide with nothing here. This is a restriction of the situation type, the same for
  both norms, as `docs/method.md` asks.
* Čl. 34 is read with its reassignment clause unqualified ('ili je, osim u slučajevima iz člana 36. stav
  1. ovog zakona, rasporediti na druge poslove'): that clause carries its own qualifier, and 'zbog toga
  stanja' belongs to the dismissal clause before it. Read with 'zbog toga stanja' carried over (only
  reassignment because of the pregnancy is forbidden), čl. 34 is narrower and covers no reassignment on
  other grounds; a reassignment on a doctor's finding about the health of a pregnant woman is still one
  because of her state, so the result does not change for the cases where both apply.
* The cases of čl. 36 st. 1 are an `Exception` of čl. 34, kept as a field (`maternityLeaveCase`) which the
  witness sets false.
* Conduct: whether she is reassigned.
-/

namespace BihLaw.Findings.Bih0048

/-- A reassignment of a pregnant employee to other work at the same place of work. -/
structure Reassignment where
  /-- An authorised doctor has found it in the interest of her health (čl. 35 st. 1). -/
  doctorFoundHealthInterest : Bool
  /-- A case of čl. 36 st. 1 (maternity leave), the exception of čl. 34 as printed. -/
  maternityLeaveCase : Bool
  deriving Repr

def actTitle : String := "Zakon o radu u institucijama Bosne i Hercegovine"

def source (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := actTitle,
    gazette := "Službeni glasnik BiH 26/04, 7/05, 48/05, 60/10, 32/13, 93/17, 59/22, 88/23", article }

/-- Čl. 34: "Poslodavac ne može odbiti zaposliti ženu zbog njene trudnoće ili joj zbog toga stanja otkazati
ugovor o radu, ili je, osim u slučajevima iz člana 36. stav 1. ovog zakona, rasporediti na druge poslove."
Čl. 36 st. 1: "Za vrijeme trudnoće, porođaja i njege djeteta, žena ima pravo na porođajno odsustvo od
dvanaest mjeseci neprekidno."

Conditions encoded: a pregnant employee (the situation type). Exception: the cases of čl. 36 st. 1.
Compliant: she is not reassigned. -/
def noReassignment : Norm Reassignment Bool :=
  { source := source "čl. 34"
    scope := fun _ => True
    exceptions := [{ source := source "čl. 36 st. 1", holds := fun r => r.maternityLeaveCase = true }]
    deontic := .duty fun _ reassigned => reassigned = false }

/-- Čl. 35 st. 1: "Žena za vrijeme trudnoće, odnosno dojenja djeteta, može biti raspoređena na druge
poslove ako je to u interesu njenog zdravstvenog stanja koje je utvrdio ovlašteni ljekar."

Conditions encoded: a pregnant employee (the situation type) and the doctor's finding. Allowed: she is
reassigned. -/
def healthReassignment : Norm Reassignment Bool :=
  { source := source "čl. 35 st. 1"
    scope := fun r => r.doctorFoundHealthInterest = true
    deontic := .permission fun _ reassigned => reassigned = true }

/-- Witness of the collision: the doctor finds her post harmful; not a case of maternity leave. -/
def witness : Reassignment := { doctorFoundHealthInterest := true, maternityLeaveCase := false }

theorem collide : Collide healthReassignment noReassignment witness :=
  ⟨Norm.applies_of_no_exceptions rfl rfl,
    ⟨trivial, by
      intro e he
      simp [noReassignment] at he
      subst he
      decide⟩,
    true, rfl, fun h => Bool.noConfusion h⟩

/-- Čl. 35 st. 1 is strictly narrower: a reassignment without the doctor's finding falls under čl. 34
only. -/
theorem more_specific : MoreSpecific healthReassignment noReassignment :=
  ⟨fun _ _ => trivial,
    ⟨{ doctorFoundHealthInterest := false, maternityLeaveCase := false }, trivial,
      fun h => Bool.noConfusion h⟩⟩

/-- Same act, rank and legal order, čl. 35 st. 1 strictly narrower, yielding to nothing, čl. 34 overriding
nothing: *lex specialis* settles the collision for čl. 35 st. 1. The rejection of BIH-0048, proved. -/
theorem settled : Settled healthReassignment noReassignment :=
  settled_specialis_within_act rfl rfl rfl more_specific (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine : ∀ r, ¬ GenuineConflictAt healthReassignment noReassignment r :=
  fun _ => not_genuine_of_settled (.inl settled)

/-- Čl. 34 with its exception read as the evident 'člana 35. stav 1.': the doctor's case is taken out of
the prohibition. -/
def noReassignmentIntended : Norm Reassignment Bool :=
  { noReassignment with
    exceptions := [{ source := source "čl. 35 st. 1", holds := fun r => r.doctorFoundHealthInterest = true }] }

/-- On that reading the two never collide: where čl. 35 st. 1 applies, the exception defeats čl. 34. -/
theorem not_genuine_intended : ∀ r, ¬ GenuineConflictAt healthReassignment noReassignmentIntended r := by
  intro r h
  apply not_genuine_of_defeated (.inr ⟨_, List.Mem.head _, h.1.1.1⟩) h

end BihLaw.Findings.Bih0048
