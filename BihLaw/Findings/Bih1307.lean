import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1307 (rejected): the day an employee's employment ends for false documents or a prison sentence (ŽZH Zakon o namještenicima čl. 53 tač. i, l) and the appeal that delays the execution of the decision (čl. 54 st. 4)

Zakon o namještenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj (Narodne novine Županije
Zapadnohercegovačke 6/21 – pročišćeni tekst (16/08, 14/13, 6/20)). Formalized in MH-989.

* Čl. 53: 'Namješteniku prestaje radni odnos … u sljedećim slučajevima i to: … i) ako je osuđen za kazneno djelo i zbog izdržavanja
  kazne zatvora mora biti odsutan s rada duže od šest mjeseci - na dan stupanja na izvršenje kazne zatvora; … l) kada se utvrdi da je …
  podnio lažne ili falsificirane javne isprave, ili dao lažne izjave – na dan kada se utvrdi da su te isprave lažne …'.
* Čl. 54: '(1) O prestanku radnog odnosa iz bilo kog razloga navedenog u članku 53. ovog Zakona donosi se rješenje.' '(3) … u roku od
  15 dana od dana prijema rješenja izjaviti priziv Odboru za prizive. (4) Izjavljeni priziv odlaže izvršenje rješenja.'

**Two questions, two answers.** Čl. 53 says as of which day the employment ends. Čl. 54 st. 4 says when the decision that establishes the end
may be carried out. The head keeps both: the decision names the day of čl. 53, and it is carried out only once the appeal is decided; if the
appeal fails the end counts from that day, if it succeeds there was none (`compatible`).

**Why the act reads so.** The gap between the two days does not come from the appeal. For tač. i and l the act always needs a decision (st. 1),
which can only follow the event that fixes the day, and must be delivered. If the employment could not end as of a day before the decision
is carried out, tač. l could not be followed even where nobody appeals (`one_day_fails_without_appeal`). So the act itself has a decision
that reaches back to an earlier day. Where it wants the end to wait for finality it says so (tač. g, h, j: 'na dan konačnog rješenja',
'postane konačno').

**The reading not taken** has one day for both, the end and the execution. Then the provisions collide (`one_day_collides`). What
the employee is owed for work done while the appeal is pending is not regulated by either provision and is no part of the claim.

BIH-0964 (Kanton 10) differs: there čl. 66 itself ties the end to the 'pravomoćno' decision, and čl. 67 st. 2 says that an appeal does
not delay the execution.
-/

namespace BihLaw.Findings.Bih1307

open BihLaw

/-- An employment that ends under tač. i or l. Days are counted on one calendar. -/
structure Ending where
  /-- the day the falsity is established, or the prison sentence begins -/
  event : Nat
  /-- the day the decision of čl. 54 st. 1 is delivered -/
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
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o namještenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 6/21 – pročišćeni tekst (16/08, 14/13, 6/20)", article }

/-- Čl. 53 tač. i, l (quoted above; the ground is the situation type). Compliant: the employment ends as of the day of the event. -/
def endDay : Norm Ending Handling :=
  { source := src "čl. 53 tač. i, l"
    scope := fun _ => True
    deontic := .duty fun e h => h.endsAsOf = e.event }

/-- Čl. 54 st. 1 and 4 (quoted above): nothing is carried out before a decision is delivered, nor, if an appeal is lodged, before it is
decided. -/
def execution : Norm Ending Handling :=
  { source := src "čl. 54 st. 1, 4"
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

end BihLaw.Findings.Bih1307
