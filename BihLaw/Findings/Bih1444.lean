import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1444 (rejected): the day a Posavina civil servant's employment ends for false documents or a prison sentence (čl. 48 tač. h, j) and the appeal that delays the execution of the decision (čl. 49 st. 2)

Zakon o državnim službenicima i namještenicima u tijelima državne službe u Županiji Posavskoj (Narodne novine Županije Posavske 9/13,
11/13, 2/14, 6/17). Formalized in MH-1032. The counterpart for Zapadnohercegovački kanton is BIH-1307, rejected on the same ground.

* Čl. 48: 'Državnom službeniku prestaje radni odnos … u sljedećim slučajevima: … h) ako je pravomoćno osuđen na izdržavanje kazne zatvora u
  trajanju dužem od šest mjeseca - danom stupanja na izdržavanje kazne; … j) predajom dokumenta ili izjave …, za koje se pokaže da su
  lažni – na dan kada se utvrdi da su te isprave lažne;'
* Čl. 49: '(1) Državnom službeniku prestaje radni odnos, po prethodno pribavljenom mišljenju Povjerenstva za državnu službu, o čemu
  rukovoditelj tijela državne službe donosi rješenje. (2) … ima pravo, u roku od 15 dana od dana prijema rješenja …, podnijeti priziv
  Povjerenstvu za prizive. Priziv odlaže izvršenje rješenja osim u slučaju prestanka radnog odnosa na temelju članka 48.b).'

**Two questions, two answers.** Čl. 48 says as of which day the employment ends. Čl. 49 st. 2 says when the decision that establishes
the end may be carried out. The head keeps both: the decision names the day of čl. 48 and is carried out once the appeal is decided; if the
appeal fails the end counts from that day, if it succeeds there was none (`compatible`).

**Why the act reads so.** The gap between the two days does not come from the appeal. Čl. 49 st. 1 asks for a decision on every ground,
after an opinion of the Commission, so for tač. h and j it can only follow the event that fixes the day. If the employment could not end as
of a day before the decision is carried out, tač. j could not be followed even where nobody appeals (`one_day_fails_without_appeal`).
Where the act wants the end to wait for finality it says so (tač. c to g, i, k: 'na dan konačnosti rješenja'). That čl. 49 st. 2 names tač. b as
the only exception settles that it covers tač. h and j; it does not turn the delay of execution into a rule on the day of the end.

**The reading not taken** has one day for both, the end and the execution. Then the provisions collide (`one_day_collides`). What is
owed for work done while the appeal is pending neither provision regulates.

BIH-1443 differs: there čl. 48 tač. f itself ties the end to finality, and čl. 34 says that an appeal does not delay the execution.
-/

namespace BihLaw.Findings.Bih1444

open BihLaw

/-- An employment that ends under tač. h or j. Days are counted on one calendar. -/
structure Ending where
  /-- the day the falsity is established, or the prison sentence begins -/
  event : Nat
  /-- the day the decision of čl. 49 st. 1 is delivered -/
  delivered : Nat
  /-- the day the appeal is decided, if one is lodged -/
  appealDecided : Option Nat

/-- What the head does. -/
structure Handling where
  /-- the day as of which the decision says the employment ended -/
  endsAsOf : Nat
  /-- the day the decision is carried out -/
  carriedOut : Nat

def src (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law,
    act := "Zakon o državnim službenicima i namještenicima u tijelima državne službe u Županiji Posavskoj",
    gazette := "Narodne novine Županije Posavske 9/13, 11/13, 2/14, 6/17", article }

/-- Čl. 48 tač. h, j (quoted above; the ground is the situation type). Compliant: the employment ends as of the day of the event. -/
def endDay : Norm Ending Handling :=
  { source := src "čl. 48 tač. h, j"
    scope := fun _ => True
    deontic := .duty fun e h => h.endsAsOf = e.event }

/-- Čl. 49 st. 1 and 2 (quoted above; the exception, tač. b, is outside the situation type): nothing is carried out before a decision is
delivered, nor, if an appeal is lodged, before it is decided. -/
def execution : Norm Ending Handling :=
  { source := src "čl. 49 st. 1, 2"
    scope := fun _ => True
    deontic := .duty fun e h => e.delivered ≤ h.carriedOut ∧ ∀ d, e.appealDecided = some d → d ≤ h.carriedOut }

/-- In every case the head can keep both. -/
theorem compatible (e : Ending) : ¬ Collide endDay execution e := by
  intro ⟨_, _, h⟩
  refine h ⟨e.event, e.delivered + e.appealDecided.getD 0⟩ ⟨rfl, Nat.le_add_right _ _, ?_⟩
  intro d hd
  show d ≤ e.delivered + e.appealDecided.getD 0
  rw [hd]
  exact Nat.le_add_left _ _

theorem not_genuine : ¬ GenuineConflict endDay execution :=
  fun ⟨e, h⟩ => compatible e h.1

/-- The reading not taken: the employment ends on the day the decision is carried out, so one day must meet both. -/
def OneDayMeets (e : Ending) (day : Nat) : Prop :=
  day = e.event ∧ e.delivered ≤ day ∧ ∀ d, e.appealDecided = some d → d ≤ day

/-- On it no day meets both when an appeal is decided after the event: falsity established on day 0, decision delivered on
day 5, appeal decided on day 45. -/
theorem one_day_collides : ∀ day, ¬ OneDayMeets ⟨0, 5, some 45⟩ day := by
  intro day ⟨h1, h2, _⟩
  have h1 : day = 0 := h1
  have h2 : 5 ≤ day := h2
  omega

/-- But on it no day meets both in any case where the decision is delivered after the event, appealed or not. -/
theorem one_day_fails_without_appeal (e : Ending) (_ : e.appealDecided = none) (hd : e.event < e.delivered) :
    ∀ day, ¬ OneDayMeets e day := by
  intro day ⟨h1, h2, _⟩
  omega

end BihLaw.Findings.Bih1444
