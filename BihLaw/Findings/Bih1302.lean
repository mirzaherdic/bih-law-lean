import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1302: pay of a civil servant suspended in disciplinary and in criminal proceedings on the same facts: 70% (ŽZH Zakon o državnim službenicima čl. 65 st. 3 tač. a) and the full salary (čl. 65a st. 3)

Zakon o državnim službenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj (Narodne novine Županije
Zapadnohercegovačke 16/08, 7/09, 8/12, 8/13; amendments applied in `corpus/`; čl. 65a inserted by 8/13). Formalized in MH-989.

* Čl. 64 st. 1: criminal proceedings 'na temelju istih činjenica koje se razmatraju u stegovnom postupku' stay the disciplinary ones
  ('se suspendiraju').
* Čl. 65 st. 1: 'Ako se pokrene kazneni postupak sukladno članku 64. ovog Zakona, rukovoditelj tijela državne službe, dužan je
  državnog službenika odmah suspendirati u slučaju: a) … za kazneno djelo počinjeno u vršenju službene dužnosti, i/ili b) ako se
  državni službenik nalazi u pritvoru.' St. 2: the head may suspend in two further cases.
* Čl. 65 st. 3: 'U slučaju preventivne suspenzije: a) državni službenik koji je suspendiran ili koji se nalazi u pritvoru ima pravo na
  70% plaće, a ako bude oslobođen odgovornosti ima pravo na razliku do pune plaće za period u kojem je bio suspendiran; b) stegovni
  postupak se suspendira sve dok se ne donese pravomoćna presuda nadležnog suda.'
* Čl. 65a st. 1: a servant 'može biti suspendiran ako je protiv njega pokrenut stegovni postupak' for a breach punishable by
  termination. St. 3: 'Suspenzija traje do okončanja stegovnog postupka za koje vrijeme državni službenik prima puni iznos plaće.'

**The overlap.** Čl. 65 presupposes disciplinary proceedings on the same facts (čl. 64). If the servant was already suspended under
čl. 65a, the criminal proceedings do not end that suspension: it lasts until the disciplinary proceedings end, and they are only stayed.

**Readings.**
* `Amount.exact` (taken): '70% plaće' is the pay during the suspension. The second half of the item shows it: the difference to the
  full salary is due only after an acquittal, for the period of the suspension, so it was not paid in it. If 70% were only a minimum
  the full salary would meet both (`no_collision_if_minimum`).
* `Duration.untilEnd` (taken): what čl. 65a st. 3 says. If the suspension of čl. 65 replaced the earlier one, nothing would collide
  (`no_collision_if_replaced`); no provision says so.

**Priority.** One act; each suspension can exist without the other, so the conditions cross; no clause.

The pay law of 2026 (Narodne novine Županije Zapadnohercegovačke 14/26, čl. 57 st. 1 tač. f) ended the provisions of this act on pay
in the *cantonal* bodies without listing them. The corpus reads this as čl. 43 to 53 and 41 st. 3. If čl. 65 and 65a were
meant too, the finding stands for the municipal and city bodies (čl. 1 st. 1), where the witness is, and for the time before 1 June 2026.
-/

namespace BihLaw.Findings.Bih1302

open BihLaw

/-- A civil servant in a month for which the body pays. -/
structure Month where
  /-- criminal proceedings on the facts of the disciplinary case are pending (čl. 64 st. 1, 65 st. 1, 2) -/
  criminalPending : Bool
  /-- suspended on a ground of čl. 65 st. 1 or 2 -/
  suspended65 : Bool
  /-- in detention -/
  detained : Bool
  /-- a suspension under čl. 65a was ordered -/
  ordered65a : Bool
  /-- the disciplinary proceedings have ended (a stay is not an end) -/
  disciplinaryEnded : Bool

inductive Amount where
  | exact
  | minimum

inductive Duration where
  /-- čl. 65a st. 3: until the disciplinary proceedings end -/
  | untilEnd
  /-- also ended by a suspension under čl. 65 -/
  | replaced

def src (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o državnim službenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 16/08, 7/09, 8/12, 8/13", article }

/-- Čl. 65 st. 3 tač. a (quoted above). Conditions: criminal proceedings of čl. 64 pending, the servant suspended or in detention.
Conduct: the pay of the month in percent of the salary. -/
def criminalPay (r : Amount) : Norm Month Nat :=
  { source := src "čl. 65 st. 3 tač. a"
    scope := fun m => m.criminalPending = true ∧ (m.suspended65 = true ∨ m.detained = true)
    deontic := .duty fun _ pct => match r with
      | .exact => pct = 70
      | .minimum => 70 ≤ pct }

/-- Čl. 65a st. 3 (quoted above). Conditions: a suspension under čl. 65a, the disciplinary proceedings not ended. -/
def disciplinaryPay (d : Duration) : Norm Month Nat :=
  { source := src "čl. 65a st. 3"
    scope := fun m => m.ordered65a = true ∧ m.disciplinaryEnded = false ∧ match d with
      | .untilEnd => True
      | .replaced => ¬ (m.criminalPending = true ∧ (m.suspended65 = true ∨ m.detained = true))
    deontic := .duty fun _ pct => pct = 100 }

/-- Both suspensions in force, no detention. -/
def witness : Month := ⟨true, true, false, true, false⟩

theorem unsettled : ¬ Settled (criminalPay .exact) (disciplinaryPay .untilEnd) ∧
    ¬ Settled (disciplinaryPay .untilEnd) (criminalPay .exact) :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := ⟨true, true, false, false, false⟩) ⟨rfl, Or.inl rfl⟩ fun h => Bool.noConfusion h.1)
    (not_moreSpecific_of (t := ⟨false, false, false, true, false⟩) ⟨rfl, rfl, trivial⟩ fun h => Bool.noConfusion h.1)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The witness in words: a civil servant of a municipality is suspended under čl. 65a while disciplinary proceedings for a serious
breach run. Criminal proceedings for an offence in the performance of official duty start on the same facts; the head must suspend the
servant under čl. 65 st. 1 a, and the disciplinary proceedings are stayed. For the next month the body owes 70% of the salary under čl. 65
st. 3 a and the full salary under čl. 65a st. 3. -/
theorem conflict : GenuineConflict (criminalPay .exact) (disciplinaryPay .untilEnd) := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, trivial⟩, ?_⟩, unsettled⟩
  intro pct ⟨h1, h2⟩
  have h1 : pct = 70 := h1
  have h2 : pct = 100 := h2
  omega

/-- If 70% were a minimum, the full salary would meet both. -/
theorem no_collision_if_minimum (d : Duration) (m : Month) : ¬ Collide (criminalPay .minimum) (disciplinaryPay d) m :=
  fun h => h.2.2 100 ⟨(by decide : 70 ≤ 100), rfl⟩

/-- If the suspension of čl. 65 replaced that of čl. 65a, the two would never govern one month. -/
theorem no_collision_if_replaced (r : Amount) (m : Month) : ¬ Collide (criminalPay r) (disciplinaryPay .replaced) m :=
  fun h => h.2.1.1.2.2 h.1.1

end BihLaw.Findings.Bih1302
