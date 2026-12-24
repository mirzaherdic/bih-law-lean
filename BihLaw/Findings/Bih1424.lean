import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1424 (rejected): the day employment ends for permanent incapacity (USK Zakon o državnoj službi čl. 52 tač. m) and the appeal that delays the execution of the decision (čl. 53 st. 2)

Zakon o državnoj službi u Unsko-sanskom kantonu (Službeni glasnik Unsko-sanskog kantona 14/17, 15/20, 27/25). Formalized in MH-1029;
decided as its counterpart BIH-1307 (Zapadnohercegovački kanton, MH-989).

* Čl. 52 tač. m: 'kad nadležni organ penzijskoinvalidskog osiguranja utvrdi da je trajno i potpuno nesposoban za rad, danom konačnosti akta o
  trajnoj nesposobnosti'.
* Čl. 53 st. 1: 'Državnom službeniku prestaje radni odnos, po prethodno pribavljenom mišljenju Agencije, o čemu rukovodilac organa državne
  službe donosi rješenje.'
* Čl. 53 st. 2: '… U slučaju prestanka radnog odnosa žalba odlaže izvršenje rješenja, izuzev u slučajevima iz člana 52. tačka b), c), d),
  j) i lj).'

**Two questions, two answers.** Čl. 52 tač. m says as of which day the employment ends; čl. 53 st. 2 says when the decision establishing it
may be carried out. The head keeps both: the decision names the day the act on incapacity became final, and is carried out once the
appeal is decided; if the appeal fails the end counts from that day, if it succeeds there was none (`compatible`).

**Why the act reads so.** The decision needs the final act on incapacity and the Agency's opinion first, so it always comes after the day
čl. 52 names. If the end could not count from a day before the decision is carried out, tač. m could not be followed even where nobody
appeals (`one_day_fails_without_appeal`). So the act itself has a decision that reaches back.

**The list of čl. 53 st. 2** has the two other grounds with a fixed day (tač. j, lj) and not tač. m. That makes a difference to when the
decision is carried out, which is all the list is about, not to the day of the end.

**The reading not taken** has one day for both the end and the execution; then the provisions collide (`one_day_collides`). What the
civil servant is owed while the appeal is pending is regulated by neither provision and is no part of the claim.
-/

namespace BihLaw.Findings.Bih1424

open BihLaw

/-- An employment that ends under tač. m. Days are counted on one calendar. -/
structure Ending where
  /-- the day the act on permanent incapacity became final -/
  incapacityFinal : Nat
  /-- the day the decision of čl. 53 st. 1 is received -/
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
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o državnoj službi u Unsko-sanskom kantonu",
    gazette := "Službeni glasnik Unsko-sanskog kantona 14/17, 15/20, 27/25", article }

/-- Čl. 52 tač. m (quoted above; the ground is the situation type). Compliant: the employment ends as of the day of finality. -/
def endDay : Norm Ending Handling :=
  { source := src "čl. 52 tač. m"
    scope := fun _ => True
    deontic := .duty fun e h => h.endsAsOf = e.incapacityFinal }

/-- Čl. 53 st. 1, 2 (quoted above; tač. m is not among the exceptions): nothing is carried out before the decision is received, nor, if an
appeal is lodged, before it is decided. -/
def execution : Norm Ending Handling :=
  { source := src "čl. 53 st. 1, 2"
    scope := fun _ => True
    deontic := .duty fun e h => e.delivered ≤ h.carriedOut ∧ ∀ d, e.appealDecided = some d → d ≤ h.carriedOut }

/-- In every case the head can keep both. -/
theorem compatible (e : Ending) : ¬ Collide endDay execution e := by
  intro ⟨_, _, h⟩
  refine h ⟨e.incapacityFinal, e.delivered + e.appealDecided.getD 0⟩ ⟨rfl, Nat.le_add_right _ _, ?_⟩
  intro d hd
  show d ≤ e.delivered + e.appealDecided.getD 0
  rw [hd]
  exact Nat.le_add_left _ _

theorem not_genuine : ¬ GenuineConflict endDay execution :=
  fun ⟨e, h⟩ => compatible e h.1

/-- The reading not taken: the employment ends on the day the decision is carried out, so one day must meet both. -/
def OneDayMeets (e : Ending) (day : Nat) : Prop :=
  day = e.incapacityFinal ∧ e.delivered ≤ day ∧ ∀ d, e.appealDecided = some d → d ≤ day

/-- On it no day meets both in the recorded case: finality on day 0, decision received on day 10, appeal decided on day 60. -/
theorem one_day_collides : ∀ day, ¬ OneDayMeets ⟨0, 10, some 60⟩ day := by
  intro day ⟨h1, h2, _⟩
  have h1 : day = 0 := h1
  have h2 : 10 ≤ day := h2
  omega

/-- But on it no day meets both in any case where the decision is received after the day of finality, appealed or not. -/
theorem one_day_fails_without_appeal (e : Ending) (_ : e.appealDecided = none) (hd : e.incapacityFinal < e.delivered) :
    ∀ day, ¬ OneDayMeets e day := by
  intro day ⟨h1, h2, _⟩
  omega

end BihLaw.Findings.Bih1424
