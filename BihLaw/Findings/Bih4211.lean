import BihLaw.Defeasible

/-!
# BIH-4211: annual leave earned only by six months of unbroken work (RS house rules of the correctional home 31/12 čl. 74 st. 2), and the right of every juvenile in an institution (RS law on children and juveniles in criminal proceedings čl. 151 st. 1 tač. о)

Formalized in MH-3678.

* **House rules** čl. 74 st. 2: 'Малољетници који су на раду у Одјељењу провели непрекидно шест мјесеци стичу право на годишњи одмор у трајању од 18 до 30 дана у току једне године.'
* **Law** čl. 151 st. 1 tač. о: 'Малољетник према коме се извршава заводска мјера има права на: … годишњи одмор у трајању од 18 до 30 дана, а који се користи изван установе или у оквиру установе, с тим да о дужини,
  начину и мјесту коришћења одлучује руководилац установе на приједлог васпитача'.

**Readings**, each a parameter with a control for the other side:
* `Leave`: the law gives the leave to every juvenile under an institutional measure (taken: tač. о names no condition and leaves the head only length, manner and place, while tač. њ just before it gives daily and weekly rest 'у
  складу са општим прописима'), or it means the workers' annual leave, which the RS Zakon o radu čl. 79 st. 2 also lets a new worker earn by 'šest mjeseci neprekidnog rada'. On the second nothing collides
  (`no_collision_if_workers_leave`).
* `Clause`: house rules čl. 5 ('само она ограничења … у складу са Законом') repeats the order of ranks (taken: otherwise the six months of čl. 74 st. 2 would never matter to anyone who has a right under the law), or it takes the
  condition away (`no_collision_if_within_law`).
* Čl. 74 st. 2 says who earns the right; that the others have none follows a contrario ('стичу право'). Vocational training counts as work (čl. 69 st. 1), ordinary schooling (čl. 78) does not; if it did, a pupil would have
  the six months (`no_collision_after_six_months`).
-/

namespace BihLaw.Findings.Bih4211

open BihLaw

/-- A juvenile under the measure of committal to the correctional home, at the end of a year of it. -/
structure Juvenile where
  /-- Full months spent in the home. -/
  monthsInHome : Nat
  /-- The longest unbroken time at work in the home, in full months. -/
  monthsAtWork : Nat
  deriving Repr

inductive Leave where
  | everyJuvenile
  | workersLeave
  deriving Repr, DecidableEq

inductive Clause where
  | repeatsHierarchy
  | boundsRule
  deriving Repr, DecidableEq

/-- The house rules of the correctional home (a bylaw). Read from the page of the prison in Banja Luka, not from the gazette page; paragraphs are counted by position. -/
def rules (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw, act := "Правилник о кућном реду за извршење васпитне мјере упућивања у васпитно-поправни дом",
    gazette := "Službeni glasnik Republike Srpske 31/12", article }

/-- The law on children and juveniles in criminal proceedings, 13/10 with 61/13 and 68/20 applied in this project. -/
def law (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku",
    gazette := "Službeni glasnik Republike Srpske 13/10, 61/13, 68/20", article }

/-- Who has the right of tač. о. A full year in the home is asked for because the leave is 'годишњи'; the law names no waiting time, so this favours the house rules. -/
def Entitled (l : Leave) (s : Juvenile) : Prop :=
  12 ≤ s.monthsInHome ∧ (l = .workersLeave → 6 ≤ s.monthsAtWork)

/-- Law čl. 151 st. 1 tač. о (quoted above). The conduct is the number of days of leave the head gives for the year. Complying: 18 to 30. -/
def annualLeave (l : Leave) : Norm Juvenile Nat :=
  { source := law "čl. 151 st. 1"
    scope := Entitled l
    deontic := .duty fun _ days => 18 ≤ days ∧ days ≤ 30 }

/-- House rules čl. 74 st. 2, a contrario (quoted above). Condition encoded: no six months of unbroken work. Allowed: giving no annual leave. -/
def notEarned (cl : Clause) (l : Leave) : Norm Juvenile Nat :=
  { source := rules "čl. 74 st. 2"
    scope := fun s => s.monthsAtWork < 6
    deontic := .permission fun s days => days = 0 ∧ (cl = .boundsRule → ¬ Entitled l s) }

/-- A juvenile goes to school in the home for fourteen months and works only now and then, never longer than a month on end. Under the house rules no annual leave is earned, so the head may give none; the law gives 18 to 30
days. The house rules rank below the law, so no reconciling rule decides. -/
theorem conflict : GenuineConflict (notEarned .repeatsHierarchy .everyJuvenile) (annualLeave .everyJuvenile) :=
  ⟨⟨14, 1⟩,
    ⟨Norm.applies_of_no_exceptions rfl (show 1 < 6 by decide),
      Norm.applies_of_no_exceptions rfl ⟨by decide, fun h => Leave.noConfusion h⟩,
      0, ⟨rfl, fun h => Clause.noConfusion h⟩, fun h => absurd h.1 (by decide)⟩,
    unsettled_of_rank_ne (by decide) id id⟩

/-- The law is the norm to apply. -/
theorem law_prevails : PrevailsBy .superior (annualLeave .everyJuvenile) (notEarned .repeatsHierarchy .everyJuvenile) :=
  ⟨.inl ⟨rfl, by decide⟩, id⟩

/-- Control: if the law means the annual leave workers earn by six months of work, nothing collides. -/
theorem no_collision_if_workers_leave (cl : Clause) (s : Juvenile) :
    ¬ Collide (notEarned cl .workersLeave) (annualLeave .workersLeave) s :=
  fun ⟨ha, hb, _⟩ => Nat.not_lt.mpr (hb.1.2 rfl) ha.1

/-- Control: if čl. 5 takes the condition away where the law gives the leave, nothing collides. -/
theorem no_collision_if_within_law (l : Leave) (s : Juvenile) : ¬ Collide (notEarned .boundsRule l) (annualLeave l) s :=
  fun ⟨_, hb, _, ⟨_, hp⟩, _⟩ => hp rfl hb.1

/-- Control: after six months of unbroken work both give the leave. -/
theorem no_collision_after_six_months (cl : Clause) (l : Leave) (s : Juvenile) (h : 6 ≤ s.monthsAtWork) :
    ¬ Collide (notEarned cl l) (annualLeave l) s :=
  fun hc => Nat.not_lt.mpr h hc.1.1

end BihLaw.Findings.Bih4211
