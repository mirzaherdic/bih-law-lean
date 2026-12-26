import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2461: pay of a suspended employee of the Indirect Taxation Authority: 70% or 60% (rulebook čl. 84 st. 2, čl. 85 st. 2) vs the amount set in each decision (Zakon o Upravi za indirektno oporezivanje čl. 63 st. 5)

Formalized in MH-1851. P = the rulebook (Službeni glasnik BiH 6/20), ZU = the law on the Authority (89/05).

* ZU čl. 63 st. 5: 'Prilikom donošenja odluke o suspenziji uzimaju se u obzir sve okolnosti konkretnog slučaja. Odlukom se određuje trajanje
  suspenzije i visina plaće koju zaposleni prima za vrijeme njenog trajanja.' St. 7: the director decides.
* P čl. 84 st. 2: 'Za vrijeme trajanja fakultativne suspenzije zaposleni ima pravo na 70% plate koju je ostvario u mjesecu koji je prethodio
  suspenziji.' Čl. 85 st. 2: the same with 60% for 'obavezna suspenzija'.
* P čl. 88, ZU čl. 63 st. 6: an employee who is cleared has the right to 'razlike do pune plate za vrijeme trajanja suspenzije'.

Readings.
* `Amount.exact` (taken): the percentage is the pay. The text has no 'najmanje', and the difference to full pay is due only afterwards. Were it a
  minimum, a higher amount would meet both (`no_collision_if_minimum`).
* `Power.discretion` (taken): the law has the director set the amount after weighing the case. On `Power.formal`, 'određuje' would only mean that the
  decision states an amount fixed elsewhere, and nothing would collide (`no_collision_if_formal`); then the first sentence of st. 5 would do
  nothing for the amount, which the second puts beside the duration.
* **Delegation.** ZU čl. 57 st. 4 leaves 'ostala pitanja disciplinske i materijalne odgovornosti' to the rulebook: what the law has not settled. Who sets
  the pay, and how, it has.
* **Other laws.** Zakon o radu u institucijama BiH čl. 63 st. 3 and čl. 66 st. 3 have the same 70% and 60%, but apply only 'osim ako nije drugačije
  propisano ovim zakonom' (ZU čl. 34 st. 4). Chapter VIII of the civil service law (full pay, čl. 58 st. 5) does not apply to the Authority's staff (Zakon o
  sistemu indirektnog oporezivanja čl. 12).
-/

namespace BihLaw.Findings.Bih2461

open BihLaw

def rulebook (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravilnik o disciplinskoj i materijalnoj odgovornosti zaposlenih u Upravi za indirektno oporezivanje",
    gazette := "Službeni glasnik BiH 6/20", article }

def authorityLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o Upravi za indirektno oporezivanje",
    gazette := "Službeni glasnik BiH 89/05", article }

/-- A suspension the director orders. -/
structure Suspension where
  /-- 'obavezna' (P čl. 85, ZU čl. 63 st. 3); otherwise 'fakultativna' (P čl. 84, ZU čl. 63 st. 2) -/
  mandatory : Bool

inductive Amount where
  | exact
  | minimum

inductive Power where
  /-- the director sets the amount after weighing the case -/
  | discretion
  /-- the decision only states the amount another provision fixes -/
  | formal

/-- The figure of the rulebook for each kind of suspension. -/
def percent (s : Suspension) : Nat := if s.mandatory then 60 else 70

/-- P čl. 84 st. 2 (`mandatory = false`) and čl. 85 st. 2 (`mandatory = true`), quoted above. Condition: a suspension of that kind. Conduct: the pay
the decision sets, in percent of the pay of the month before the suspension. -/
def fixedPay (mandatory : Bool) (r : Amount) : Norm Suspension Nat :=
  { source := rulebook (if mandatory then "čl. 85 st. 2" else "čl. 84 st. 2")
    enacted := 20200205
    scope := fun s => s.mandatory = mandatory
    deontic := .duty fun s pct => match r with
      | .exact => pct = percent s
      | .minimum => percent s ≤ pct ∧ pct ≤ 100 }

/-- ZU čl. 63 st. 5 (quoted above). Condition: any suspension, of st. 2 or st. 3. The law permits every amount up to the full pay ('razlika do pune
plaće', st. 6). -/
def setInDecision (p : Power) : Norm Suspension Nat :=
  { source := authorityLaw "čl. 63 st. 5"
    enacted := 20051224
    scope := fun _ => True
    deontic := .permission fun s pct => match p with
      | .discretion => pct ≤ 100
      | .formal => pct = percent s }

theorem collide (m : Bool) : Collide (setInDecision .discretion) (fixedPay m .exact) ⟨m⟩ := by
  refine ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl rfl, 85, (by decide : 85 ≤ 100), ?_⟩
  intro h
  have h : 85 = percent ⟨m⟩ := h
  cases m <;> revert h <;> decide

theorem genuine (m : Bool) : GenuineConflict (setInDecision .discretion) (fixedPay m .exact) :=
  ⟨⟨m⟩, collide m, unsettled_of_rank_ne (by cases m <;> decide) (fun h => h) (fun h => h)⟩

/-- Witness: a serious breach is alleged against an employee, the director suspends them and, having weighed the case, wants to leave them 85% of
their pay. The law lets the director set that amount; the rulebook allows only 70%. A bylaw against its law. -/
theorem conflict : GenuineConflict (setInDecision .discretion) (fixedPay false .exact) := genuine false

/-- The same for a mandatory suspension and its 60%. -/
theorem conflict_mandatory : GenuineConflict (setInDecision .discretion) (fixedPay true .exact) := genuine true

/-- If the percentages were a minimum, every amount from there to full pay would meet the rulebook. -/
theorem no_collision_if_minimum (m : Bool) (s : Suspension) (pct : Nat) (hs : s.mandatory = m) (h : 70 ≤ pct) (h' : pct ≤ 100) :
    (fixedPay m .minimum).applies s ∧ percent s ≤ pct ∧ pct ≤ 100 := by
  refine ⟨Norm.applies_of_no_exceptions rfl hs, ?_, h'⟩
  unfold percent
  split <;> omega

/-- If the decision only stated the amount fixed elsewhere, nothing would collide. -/
theorem no_collision_if_formal (m : Bool) (s : Suspension) : ¬ Collide (setInDecision .formal) (fixedPay m .exact) s :=
  fun ⟨_, _, _, h, h'⟩ => h' h

end BihLaw.Findings.Bih2461
