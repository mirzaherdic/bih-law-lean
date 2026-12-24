import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-1546: overtime of a Kanton Sarajevo police officer: 50 %, with 35 % more at night (KU čl. 37 st. 1–2) vs 30 % by day and 40 % between 22 and 7 hours (KS 25/06 čl. 90)

Formalized in MH-1070.

Kolektivni ugovor između Vlade Kantona Sarajevo i Sindikata policije Kantona Sarajevo (Službene novine Kantona Sarajevo 13/26; "KU"), čl. 37:
* st. 1: 'U slučaju prekovremenog rada, noćnog rada, … policijski službenik ima pravo na naknadu srazmjerno vremenu trajanja tog rada, uvećanu:
  a) za prekovremeni rad 50%, b) za noćni rad između 22,00 sata uveče i 06,00 sati ujutro idućeg dana 35%, …'
* st. 2: 'Uvećanja iz stava (1) ovog člana se međusobno ne isključuju.'
* st. 3: 'Obračun naknade iz stava (1) ovog člana vrši se od osnovne plate uvećane sa dodatkom na platu iz člana 30. Kolektivnog ugovora.'

Zakon o policijskim službenicima Kantona Sarajevo (Službene novine Kantona Sarajevo 25/06, 4/08; "25/06"), čl. 90: 'Osnovna plaća policijskog
službenika koji radi prekovremeno uvećat će se za: a) 40% ukoliko je prekovremeni rad bio u periodu između 22 sata i 7 sati, b) 30% ukoliko je
prekovremeni rad bio u periodu između 7 sati i 22 sata.'

Zakon o policijskim službenicima Kantona Sarajevo (Službene novine Kantona Sarajevo 38/18, 26/19, 39/20, 18/26; "38/18"): čl. 133 st. 2 keeps
čl. 84–96 of 25/06 applied; by čl. 93 the Zakon o radu and collective agreements apply 'ukoliko nije drugačije određeno ovim zakonom'.

**The law's percentages are fixed figures.** 'uvećat će se za' states the increase. The same chapter writes a limit where it means one ('do 30%' in
čl. 87 and 88, 'ne može biti veće od 20%' in čl. 86) and nowhere 'najmanje'. Read as a minimum, they leave room for the agreement and nothing collides
(`compatible_if_minimum`). The Government's power to set 'iznose naknada iz Odjeljka D.' by a bylaw (čl. 95) covers the payments whose amount the law
leaves open (čl. 91, 94), not a percentage it states itself.

**The two clauses.** KU čl. 3 st. 3 (the most favourable right) and 38/18 čl. 93 are decided as in BIH-1543: neither settles the pair. Read as an
exception, čl. 93 would remove it (`not_genuine_if_excluded`). FBiH Zakon o radu čl. 76 leaves increases to collective agreements, but reaches police
officers only through čl. 93.

Modelling choices.
* Situation: one hour of overtime of a police officer of the canton between 1. 1. 2026 and 31. 12. 2027 (KU čl. 81), on a day that is neither a
  weekly rest day nor a holiday: for those the agreement adds further increases the law's čl. 90 does not speak of.
* Conduct: the increase paid for the hour, in basis points of the basic salary for an hour. The agreement counts from the basic salary with the
  supplement of čl. 30, so the supplement is a field; the collision holds whatever it is (`collide_all`).
-/

namespace BihLaw.Findings.Bih1546

open BihLaw BihLaw.Patterns

/-- An hour of overtime on an ordinary working day in the period of KU čl. 81. -/
structure OvertimeHour where
  /-- the hour of the day at which it begins, 0 to 23 -/
  start : Fin 24
  /-- the supplement of KU čl. 30, in basis points of the basic salary -/
  supplement : Nat
  deriving Repr

def lawAct : String := "Zakon o policijskim službenicima Kantona Sarajevo (25/06)"

/-- KU čl. 37 st. 1 tač. a–b, st. 2: 50 %, and 35 % more between 22 and 6 hours. -/
def agreementRate (h : OvertimeHour) : Nat :=
  if 22 ≤ h.start.val ∨ h.start.val < 6 then 8500 else 5000

/-- 25/06 čl. 90: 40 % between 22 and 7 hours, 30 % between 7 and 22 hours. -/
def lawRate (h : OvertimeHour) : Nat :=
  if 22 ≤ h.start.val ∨ h.start.val < 7 then 4000 else 3000

/-- KU čl. 37 st. 1–3 (quoted above): the increase, counted from the basic salary with the supplement.

Conditions: overtime of a police officer in the period of application (the situation type). -/
def agreement : Norm OvertimeHour (Qty .basisPoint) :=
  { source := { jurisdiction := .canton "Sarajevo", rank := .bylaw,
                act := "Kolektivni ugovor između Vlade Kantona Sarajevo i Sindikata policije Kantona Sarajevo",
                gazette := "Službene novine Kantona Sarajevo 13/26", article := "čl. 37 st. 1 tač. a–b, st. 2–3" }
    enacted := 20260325
    scope := fun _ => True
    overrides := fun src => src.act = lawAct
    deontic := exactly fun h => ⟨agreementRate h * (10000 + h.supplement) / 10000⟩ }

/-- 25/06 čl. 90, kept applied by 38/18 čl. 133 st. 2 (quoted above): the increase of the basic salary.

Conditions: overtime of a police officer (the situation type). -/
def law : Norm OvertimeHour (Qty .basisPoint) :=
  { source := { jurisdiction := .canton "Sarajevo", rank := .law, act := lawAct,
                gazette := "Službene novine Kantona Sarajevo 25/06, 4/08", article := "čl. 90" }
    enacted := 20180921
    scope := fun _ => True
    deontic := exactly fun h => ⟨lawRate h⟩ }

/-- In every hour the agreement's increase is above the law's. -/
theorem law_lt_agreement (h : OvertimeHour) : lawRate h < agreementRate h * (10000 + h.supplement) / 10000 := by
  unfold lawRate agreementRate
  split <;> split <;> omega

/-- Every hour of overtime is a case of the collision, whatever the supplement. -/
theorem collide_all (h : OvertimeHour) : Collide agreement law h :=
  ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial,
    clash_exactly (Qty.ne_of_val_ne (Nat.ne_of_gt (law_lt_agreement h)))⟩

/-- Overtime from 10 to 11 hours of an officer with the supplement of 45 %. -/
def witness : OvertimeHour := { start := 10, supplement := 4500 }

theorem unsettled : ¬ Settled agreement law ∧ ¬ Settled law agreement :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- An hour of overtime from 10 to 11: the agreement increases the pay by 50 % (72,5 % of the basic salary, since the supplement is in the base), the
law by 30 %. One amount is paid. The agreement stands below the law, so no reconciling rule decides. -/
theorem conflict : GenuineConflict agreement law := ⟨witness, collide_all witness, unsettled⟩

/-- *Lex superior*: where they collide the law is the norm to apply. -/
theorem law_prevails : Prevails law agreement witness :=
  (superior_beats_posterior (a := law) (b := agreement) rfl (by decide) (fun h => h) (fun h => h)
    (Norm.applies_of_no_exceptions rfl trivial) (Norm.applies_of_no_exceptions rfl trivial)).2

/-- The law's percentages read as a minimum. -/
def lawMinimum : Norm OvertimeHour (Qty .basisPoint) :=
  { law with deontic := atLeast fun h => ⟨lawRate h⟩ }

/-- Control: against a minimum the agreement's increase never collides. -/
theorem compatible_if_minimum (h : OvertimeHour) : ¬ Collide agreement lawMinimum h :=
  fun hc => hc.2.2 _ ⟨rfl, Nat.le_of_lt (law_lt_agreement h)⟩

/-- Control, the other reading of 38/18 čl. 93: it takes what the police law regulates out of the agreement. -/
def agreementExcluded : Norm OvertimeHour (Qty .basisPoint) :=
  { agreement with exceptions := [
      { source := { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o policijskim službenicima Kantona Sarajevo",
                    gazette := "Službene novine Kantona Sarajevo 38/18, 26/19, 39/20, 18/26", article := "čl. 93" }
        holds := fun _ => True }] }

theorem not_genuine_if_excluded : ¬ GenuineConflict agreementExcluded law :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inl ⟨_, List.mem_singleton.2 rfl, trivial⟩) h

end BihLaw.Findings.Bih1546
