import BihLaw.Defeasible
import BihLaw.Temporal

/-!
# BIH-3754 (rejected): the last day to elect delegates to the Federation's House of Peoples, 'mjesec dana' (Izborni zakon BiH čl. 10.13) or thirty days (Ustav FBiH, Amendment CXIII)

Decided in MH-2476.

* Izborni zakon čl. 10.13 st. 1: the election takes place 'odmah po sazivanju kantonalne skupštine …, a najkasnije mjesec dana nakon ovjere izbora'. St. 2: if the assembly
  does not elect 'u roku predviđenom u stavu (1)', the seats are reallotted under čl. 10.16.
* Amendment CXIII (čl. IV.A.10): 'Skupštine kantona biraju svoje delegate u Dom naroda u roku od trideset (30) dana od dana ovjere rezultata izbora. Zakonom će se
  precizirati način preraspodjele mjesta …, ukoliko kantonalna skupština … ne izabere delegate … u roku predviđenom ovim članom.'

**What 'mjesec dana' means.** A calendar month: it ends on the day of the next month with the same number, or on that month's last day. The law writes '30 dana' in the
neighbouring terms (čl. 5.32, 9.12b, 9.13) and 'mjesec dana' only in čl. 10.13 and 11.15. The decision on the Constitution knows both terms too: thirty days in Amendment CXIII,
'mjesec dana' in Amendment CXVIII st. 7. Against it: the drafters may have used the words loosely. The way to count a term set in months is that of the state Zakon o upravnom postupku čl. 91 st. 2, taken as the usual one; the election law has none of its own.
So the two last days differ (`last_days`): for results certified on 30 October they are 30 and 29 November.

**Why it is no defect.** Both are duties to elect by a last day, and electing by the earlier day honours both (`not_genuine`, for any two last days, so whatever 'mjesec dana'
means). A time for performing a duty is no permission to use all of it against a shorter one (so BIH-0845, BIH-2554).

**The consequence of the 31st day.** The candidate placed the clash there: seats reallotted under the Constitution, not under the law. But the Constitution does not reallot; it
tells the legislature to lay down how ('Zakonom će se precizirati način'). Its second sentence is thus no norm for the Central Election Commission. Read as an order to reallot
it would collide with čl. 10.13 st. 2 read a contrario (`conflict_if_constitution_reallots`), and only because a month can be longer than thirty days
(`no_conflict_if_month_is_thirty_days`). What is left is that the law does not lay down the consequence for an election on the 31st day: incomplete execution, not a collision.
-/

namespace BihLaw.Findings.Bih3754

def electionLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Izborni zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24",
    article }

def amendment : Source :=
  { jurisdiction := .fbih, rank := .constitution,
    act := "Odluka kojom se donose amandmani na Ustav Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 79/22, 80/22",
    article := "Amandman CXIII" }

/-- The last day of a term of one month: the same number in the next month, or that month's last day. -/
def monthAfter (d : Date) : Date :=
  if d.month = 12 then ⟨d.year + 1, 1, d.day⟩
  else ⟨d.year, d.month + 1, min d.day (Date.daysIn d.year (d.month + 1))⟩

/-- The last day of a term of thirty days. -/
def thirtyDaysAfter (d : Date) : Date := d.addDays 30

/-- Results certified on 30 October 2026. -/
def certified : Date := ⟨2026, 10, 30⟩

theorem last_days : monthAfter certified = ⟨2026, 11, 30⟩ ∧ thirtyDaysAfter certified = ⟨2026, 11, 29⟩ := by decide

/-- A duty of the cantonal assembly to elect by a last day reckoned from the day the results were certified (the situation). Conduct: the day of the election. The words 'odmah po
sazivanju' only ask for an earlier day and are left out of both. -/
def electBy (src : Source) (last : Date → Date) : Norm Date Date :=
  { source := src
    scope := Date.Valid
    deontic := .duty fun certified day => day ≤ last certified }

/-- Čl. 10.13 st. 1 (quoted above). -/
def underLaw : Norm Date Date := electBy (electionLaw "čl. 10.13 st. 1") monthAfter

/-- Amendment CXIII, first sentence (quoted above). -/
def underConstitution : Norm Date Date := electBy amendment thirtyDaysAfter

/-- Two last days never collide: the earlier one meets both. -/
theorem not_genuine_of_last_days (a b : Source) (f g : Date → Date) : ¬ GenuineConflict (electBy a f) (electBy b g) := by
  rintro ⟨s, ⟨_, _, h⟩, _⟩
  by_cases hle : (f s).key ≤ (g s).key
  · exact h (f s) ⟨Nat.le_refl _, hle⟩
  · exact h (g s) ⟨Nat.le_of_lt (Nat.lt_of_not_le hle), Nat.le_refl _⟩

/-- The rejection. -/
theorem not_genuine : ¬ GenuineConflict underLaw underConstitution := not_genuine_of_last_days _ _ _ _

set_option maxRecDepth 4000 in
/-- In the witness of the candidate an election on 29 November is in time under both. -/
theorem in_time_under_both : (⟨2026, 11, 29⟩ : Date) ≤ monthAfter certified ∧ (⟨2026, 11, 29⟩ : Date) ≤ thirtyDaysAfter certified := by decide

/-! ## The reading not taken: the Constitution itself has late seats reallotted -/

/-- An election, for the Commission. -/
structure Election where
  certified : Date
  held : Date

/-- Čl. 10.13 st. 2 a contrario: held in the term of st. 1, the seats stay with the canton. Conduct: whether they are reallotted. -/
def keptIfInTime (last : Date → Date) : Norm Election Bool :=
  { source := electionLaw "čl. 10.13 st. 2 (a contrario)"
    scope := fun e => e.held ≤ last e.certified
    deontic := .duty fun _ reallotted => reallotted = false }

/-- Amendment CXIII, second sentence, as an order to reallot. -/
def reallotIfLate : Norm Election Bool :=
  { source := amendment
    scope := fun e => thirtyDaysAfter e.certified < e.held
    deontic := .duty fun _ reallotted => reallotted = true }

set_option maxRecDepth 4000 in
/-- With a calendar month, an election on 30 November would keep the seats under the one and lose them under the other. -/
theorem conflict_if_constitution_reallots : GenuineConflict (keptIfInTime monthAfter) reallotIfLate :=
  ⟨⟨certified, ⟨2026, 11, 30⟩⟩,
    ⟨Norm.applies_of_no_exceptions rfl (show (⟨2026, 11, 30⟩ : Date) ≤ monthAfter certified by decide),
      Norm.applies_of_no_exceptions rfl (show thirtyDaysAfter certified < (⟨2026, 11, 30⟩ : Date) by decide),
      fun _ h => Bool.noConfusion (h.1.symm.trans h.2)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

theorem not_before_and_after {a b : Date} (h : a ≤ b) : ¬ b < a := Nat.not_lt_of_le h

/-- With 'mjesec dana' as thirty days even that reading gives no collision. -/
theorem no_conflict_if_month_is_thirty_days : ¬ GenuineConflict (keptIfInTime thirtyDaysAfter) reallotIfLate := by
  rintro ⟨_, ⟨h₁, h₂, _⟩, _⟩
  exact not_before_and_after h₁.1 h₂.1

end BihLaw.Findings.Bih3754
