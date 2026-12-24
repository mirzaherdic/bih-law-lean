import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-1325 (rejected): the gap between fixed-term contracts that is no interruption, in Kanton 10: up to 60 days unless a collective agreement sets a different period (K10 čl. 23) vs a longer one (FBiH čl. 23)

Formalized in MH-1001. Acts: Kanton 10 Zakon o radu (Narodne novine Hercegbosanske županije 10/22; "K10"); FBiH Zakon o radu (Službene novine Federacije BiH
26/16, 89/18, 23/20, 44/22, 39/24; "FBiH").

* K10 čl. 23 item g: 'vremenskog razdoblja do 60 dana između ugovora o radu s istim poslodavcem, ako kolektivnim ugovorom nije utvrđeno
  drugačije vremensko razdoblje.'
* FBiH čl. 23 item g: 'vremenskog perioda do 60 dana između ugovora o radu sa istim poslodavcem, osim ako kolektivnim ugovorom nije
  utvrđen duži vremenski period.'
* Čl. 19 st. 1 of both: 'Kolektivnim ugovorom, pravilnikom o radu ili ugovorom o radu ne mogu se utvrditi nepovoljnija prava od prava
  utvrđenih ovim zakonom.'

**Why the finding is rejected.** The candidate read the cantonal 'drugačije' as allowing also a period shorter than 60 days. The act does
not carry that reading.
* A shorter period is less favourable to the worker: more gaps then interrupt the contracts, and the worker loses the indefinite term of
  čl. 22 st. 6, which comes only from contracts of over three years 'bez prekida'. K10 čl. 19 st. 1 forbids a collective agreement to set
  that, without a reservation for čl. 23.
* The two articles of one act can both be given effect: 'drugačije' then means another period that is not less favourable, so a longer
  one, which is what the federal text says. Read as the candidate does, the cantonal law would allow in čl. 23 what it forbids in čl. 19
  (`unbounded_against_own_act`), and čl. 23 has no words ('bez obzira na', 'izuzetno') that lift čl. 19.
* On the reading taken, the cantonal law allows only what the federal law allows (`no_collision`, `not_genuine`).
The candidate's reading is kept to show what the rejection rests on (`collide_unbounded`).

Modelling choices.
* Situation: the parties to a collective agreement in Kanton 10 set a period for čl. 23. Conduct: that period, in calendar days.
-/

namespace BihLaw.Findings.Bih1325

open BihLaw.Patterns

/-- The parties to a collective agreement in Kanton 10. -/
structure Case where
  /-- The agreement sets a period between contracts with the same employer (čl. 23 item g). -/
  setsPeriod : Bool
  deriving Repr

def k10Src (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o radu",
    gazette := "Narodne novine Hercegbosanske županije 10/22", article }

def fbihSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o radu",
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24", article }

/-- FBiH čl. 23 item g with čl. 19 st. 1 (quoted above): the period may only be a longer one; the 60 days of the law may be repeated.

Conditions encoded: the agreement sets a period. -/
def federalNotShorter : Norm Case (Qty .calendarDay) :=
  { source := fbihSrc "čl. 23"
    scope := fun s => s.setsPeriod = true
    deontic := atLeast fun _ => days 60 }

/-- K10 čl. 19 st. 1 (quoted above), for the period of čl. 23: not less favourable, so not shorter than 60 days. -/
def cantonalFloor : Norm Case (Qty .calendarDay) :=
  { source := k10Src "čl. 19 st. 1"
    enacted := 20220921
    scope := fun s => s.setsPeriod = true
    deontic := atLeast fun _ => days 60 }

/-- K10 čl. 23 item g read with čl. 19 st. 1 (quoted above): another period, not less favourable than that of the law.

Conditions encoded: the agreement sets a period. -/
def cantonalOther : Norm Case (Qty .calendarDay) :=
  { source := k10Src "čl. 23"
    enacted := 20220921
    scope := fun s => s.setsPeriod = true
    deontic := .permission fun _ c => c ≠ days 60 ∧ days 60 ≤ c }

/-- The candidate's reading of 'drugačije', not taken: any other period. -/
def cantonalUnbounded : Norm Case (Qty .calendarDay) :=
  { cantonalOther with deontic := .permission fun _ c => c ≠ days 60 }

/-- On the reading taken the cantonal law allows only periods the federal law allows. -/
theorem no_collision (s : Case) : ¬ Collide cantonalOther federalNotShorter s :=
  fun ⟨_, _, _, hc, hn⟩ => hn hc.2

/-- So no situation is a genuine conflict: the rejection of BIH-1325, proved on that reading. -/
theorem not_genuine : ¬ GenuineConflict cantonalOther federalNotShorter :=
  not_genuine_of_no_collide no_collision

/-- Both norms govern one situation (the theorem above is not vacuous). -/
theorem both_apply : cantonalOther.applies ⟨true⟩ ∧ federalNotShorter.applies ⟨true⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl⟩

/-- On the candidate's reading the cantonal law would allow a period of 20 days, which its own čl. 19 st. 1 forbids. -/
theorem unbounded_against_own_act : Collide cantonalUnbounded cantonalFloor ⟨true⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, days 20, Qty.ne_of_val_ne (by decide),
    by show ¬ (60 ≤ 20); decide⟩

/-- What the rejection rests on: on the candidate's reading the federal law would forbid the 20 days the cantonal law allows. -/
theorem collide_unbounded : Collide cantonalUnbounded federalNotShorter ⟨true⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, days 20, Qty.ne_of_val_ne (by decide),
    by show ¬ (60 ≤ 20); decide⟩

end BihLaw.Findings.Bih1325
