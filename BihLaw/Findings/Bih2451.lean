import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-2451: probation of a BPK police officer absent through illness: prolonged by the days of absence (KU čl. 9) vs 12 months in all (ZPS čl. 69 st. 1)

Formalized in MH-1839.

Kolektivni ugovor za uposlenike u Ministarstvu za unutrašnje poslove Bosansko-podrinjskog kantona Goražde (Službene novine Bosansko-podrinjskog kantona
Goražde 2/26; "KU"), in force from 4. 2. 2026, applied from 1. 2. 2026 to 31. 12. 2026 and at most 90 days more (čl. 71, 73):
* čl. 9: 'Ako policijski službenik u toku probnog rada mora odsustvovati sa posla zbog bolesti ili drugog opravdanog razloga, trajanje probnog rada će se produžiti za onoliko dana koliko
  je bio opravdano odsutan.'
* čl. 8: probation 'vršit će se u skladu sa propisima koji regulišu ovo pitanje i ovim Kolektivnim ugovorom'.

Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde (Službene novine Bosansko-podrinjskog kantona Goražde 13/19, 7/20 – ispravka,
2/21 – ispravka, 11/21; amendments applied in `corpus/`, not an official consolidation; "ZPS"):
* čl. 69 st. 1: 'Po raspoređivanju na radno mjesto, policijski službenik je na probnom radu, koji obuhvata uvođenje u posao i radni period koji traje ukupno 12 mjeseci, osim ako nije
  drugačije određeno ovim Zakonom.'
* čl. 69 st. 3: at its end the commissioner confirms the employment, or ends it on the assessment 'ne zadovoljava'.
* 'Osim ako … ovim Zakonom': the law was searched for probation (čl. 58, 69, 81, 87, 136); no provision prolongs it. The clause keeps exceptions to the law itself, so none is encoded.

Readings the proof rests on.
* 'Ukupno 12 mjeseci' is calendar time from the assignment to the post. 'Ukupno' leaves no additions, and where the law takes absence out of a period it says so (čl. 87 st. 3: unpaid leave and
  suspension do not count into the time in a rank). If 'radni period' meant time actually worked, absence would not run and the texts would agree (`no_collision_if_time_worked`).
* KU čl. 8 names the regulations and the agreement side by side; it does not put čl. 9 behind the law. Read as such a clause it would settle the pair for the law (`settled_if_yields`).

Modelling choices.
* Situation: an officer on probation while KU applies, by the days of absence through illness. The 'other justified reason' of čl. 9 is a judgment and is not needed; the witness is ill.
* Conduct: by how many calendar days the probation goes on after its twelfth month.

Priority (`docs/method/conflicts.md`, "A collective agreement against a law").
* An agreement regulates rights 'u skladu sa zakonom i drugim propisima' (FBiH Zakon o radu čl. 141 st. 1): it stands below the law.
* ZPS čl. 108: 'Zakon o radu Federacije, ostali zakoni, drug propisi i kolektivni ugovori … primjenjuju se na policijskog službenika ukoliko nije drugačije
  određeno ovim Zakonom.' It names the law's rule as the one to apply and leaves the lower rule in the text as one that collides. Read as an exception that takes the
  case out of the agreement, nothing collides (`not_genuine_if_excluded`).
* KU čl. 3 st. 2 (the most favourable right) stands in the lower act and settles nothing against a law.
-/

namespace BihLaw.Findings.Bih2451

open BihLaw BihLaw.Patterns

/-- A police officer on probation, assigned to a post. -/
structure Officer where
  /-- days of absence 'zbog bolesti' during the probation -/
  sickDays : Nat
  deriving DecidableEq, Repr

def lawAct : String := "Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde"

def kuSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .bylaw,
    act := "Kolektivni ugovor za uposlenike u Ministarstvu za unutrašnje poslove Bosansko-podrinjskog kantona Goražde",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 2/26", article }

def zpsSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := lawAct,
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 13/19, 7/20 – ispravka, 2/21 – ispravka, 11/21", article }

/-- KU čl. 9 (quoted above).

Conditions: on probation (the situation type); absent through illness. Compliant: the probation is prolonged by exactly the days of absence. -/
def agreement : Norm Officer (Qty .calendarDay) :=
  { source := kuSource "čl. 9"
    enacted := 20260204
    scope := fun o => 0 < o.sickDays
    deontic := exactly fun o => days o.sickDays }

/-- ZPS čl. 69 st. 1 (quoted above).

Conditions: on probation (the situation type). Compliant: it lasts 12 months in all, no day more. -/
def law : Norm Officer (Qty .calendarDay) :=
  { source := zpsSource "čl. 69 st. 1"
    enacted := 20191113
    scope := fun _ => True
    deontic := exactly fun _ => days 0 }

def witness : Officer := { sickDays := 60 }

theorem collide_of_absence (o : Officer) (h : 0 < o.sickDays) : Collide agreement law o :=
  ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl trivial,
    clash_exactly (Qty.ne_of_val_ne (by show o.sickDays ≠ 0; omega))⟩

/-- An officer is on sick leave for 60 days during the probation: by the law it ends after 12 months in all and the assessment is due, by the agreement it goes on for 60 days more.
The agreement stands below the law, so no reconciling rule decides. -/
theorem conflict : GenuineConflict agreement law :=
  ⟨witness, collide_of_absence witness (by decide), unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control, the other reading of 'radni period': 12 months of work done, so absence does not run. -/
def lawTimeWorked : Norm Officer (Qty .calendarDay) :=
  { law with deontic := exactly fun o => days o.sickDays }

theorem no_collision_if_time_worked (o : Officer) : ¬ Collide agreement lawTimeWorked o := fun h => h.2.2 _ ⟨rfl, rfl⟩

/-- Control, the other reading of KU čl. 8: čl. 9 gives way to the regulations on probation. -/
def agreementYields : Norm Officer (Qty .calendarDay) :=
  { agreement with yields := fun src => src.act = lawAct }

theorem settled_if_yields : Settled law agreementYields := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.2.1 (by show Rank.bylaw ≠ Rank.law; decide)
  | posterior => exact absurd hp.2.1 (by show Rank.bylaw ≠ Rank.law; decide)
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by decide)
    · exact Jurisdiction.noConfusion h
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

/-- Control, the other reading of ZPS čl. 108: it takes what the law regulates out of the agreement. -/
def agreementExcluded : Norm Officer (Qty .calendarDay) :=
  { agreement with exceptions := [{ source := zpsSource "čl. 108", holds := fun _ => True }] }

theorem not_genuine_if_excluded : ¬ GenuineConflict agreementExcluded law :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inl ⟨_, List.mem_singleton.2 rfl, trivial⟩) h

end BihLaw.Findings.Bih2451
