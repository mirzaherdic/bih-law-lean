import BihLaw.Defeasible
import BihLaw.Temporal

/-!
# BIH-1535 (rejected): who sets the meal and annual leave allowances of staff paid from the Zapadnohercegovački kanton budget in 2026: the budget execution law puts its own rule first

Formalized in MH-1064.

Zakon o izvršavanju Proračuna Županije Zapadnohercegovačke za 2026. godinu ('ZIP', Narodne novine ŽZH 28/25, 14/26):
* čl. 29 st. 10: 'Visinu naknade za topli obrok i visinu naknade za korištenje godišnjeg odmora (regres) utvrđuje Vlada na prijedlog
  Ministarstva financija.' No percentage, no limit.
* čl. 29 st. 1: the funds for 'Bruto plaće' and 'Naknade troškova uposlenih' are transferred to the budget users under the rules on the pay
  and allowances of their employees, 'osim ako ovim Zakonom nije drugačije određeno'.
* čl. 63 st. 1: 'U slučaju da drugi zakoni i propisi sadrže odredbe o načinu izvršavanja Proračuna i pravima i obvezama korisnika
  proračunskih sredstava, koje su u suprotnosti s ovim Zakonom, primjenjivat će se odredbe ovog Zakona.'
* čl. 65: applied to the fiscal year 2026. Čl. 29 st. 10 in this wording is from 14/26 čl. 7, in force 18 June 2026.

Zakon o plaćama i naknadama korisnika Proračuna Županije Zapadnohercegovačke (14/26, in force 18 June 2026, applied from 1 June 2026):
* čl. 29 st. 1: a civil servant or employee has the right to a meal allowance 'u visini od 1% prosječne neto plaće isplaćene u Federaciji';
  st. 2: not for days of absence.
* čl. 30 st. 1: annual leave allowance 'u visini od 50%' of the same average; st. 2: whoever has a right to annual leave in the year; st. 3:
  in proportion for a part of the leave.
* čl. 15 st. 1, 16 st. 1: the same amounts for officials and advisers; čl. 49 st. 1: čl. 27 to 39 apply to school staff.
The police pay law (14/26) čl. 23 st. 1, 24 st. 1 has the same amounts, in `corpus/` in the words of the bill only.

**Does čl. 63 st. 1 reach employees' allowances?** Read alone, 'korisnici proračunskih sredstava' are the bodies financed from the budget
(čl. 1, 2 st. 1), not their employees. But the clause has a first limb too, 'načinu izvršavanja Proračuna', and the law shows what it
counts there:
* čl. 1 names the subject of the law in the same words: the budget and 'njegovo izvršavanje …, prava i obveze korisnika proračunskih
  sredstava'. Čl. 29 stands in chapter IV, 'Izvršavanje Proračuna'. So the law sets the amount of the allowances as a matter of executing the
  budget; a provision of another law that sets the same amount differently is on the same matter.
* An allowance due to an employee is owed by the budget user and paid from its appropriation, so its amount is an obligation of the budget
  user as well (second limb).
* Čl. 29 st. 1 says it for these very items: the rules on pay and allowances are followed unless this law provides otherwise. St. 10 does.
So the clause reaches the allowances, and it is encoded as `overrides`. Nothing points back: pay law čl. 57 st. 2 ends other provisions only
on 'pitanja obračuna plaća'; both texts entered into force on the same day; neither rule is the narrower one (the Government's covers all
staff but one year, the pay law's one group in every year).

**What the rejection rests on.** That reading of čl. 63 st. 1. Without the clause the pair would be genuine (`genuine_without_clause`). If st. 10
only lets the Government work out the statutory percentages in KM, there is no collision at all (`no_collision_if_declaratory`).

Modelling choices. Situation: one allowance of one member of staff on a day. Conduct: the amount set, in fening. The percentage is met by an
amount within one fening of it, so that rounding plays no part.
-/

namespace BihLaw.Findings.Bih1535

open BihLaw

/-- Groups of staff paid from the cantonal budget. -/
inductive Group where
  /-- pay law čl. 15, 16: officials, executive office holders, advisers, attorneys, the institute's director and counsel -/
  | official
  /-- pay law čl. 29, 30: 'državni službenik i namještenik' -/
  | civilServant
  /-- pay law čl. 49 -/
  | school
  /-- police pay law čl. 23, 24 -/
  | police
  /-- staff of other budget users -/
  | other
  deriving DecidableEq, Repr

inductive Allowance where
  | meal
  | annualLeave
  deriving DecidableEq, Repr

structure Situation where
  day : Date
  group : Group
  allowance : Allowance
  /-- Absent from work on the day (pay law čl. 29 st. 2). -/
  absent : Bool
  /-- Has a right to annual leave in the calendar year (čl. 30 st. 2). -/
  leaveRight : Bool
  /-- Has a right to a part of the annual leave only (čl. 30 st. 3). -/
  partLeave : Bool
  /-- The average net pay in the Federation, last published figure, in fening. -/
  average : Nat

def zipAct : String := "Zakon o izvršavanju Proračuna Županije Zapadnohercegovačke za 2026. godinu"

def order : Jurisdiction := .canton "Zapadnohercegovački"

/-- The percentage of the average net pay. -/
def percent : Allowance → Nat
  | .meal => 1
  | .annualLeave => 50

/-- The amount is the percentage of the average, to the fening. -/
def AtPercent (s : Situation) (amount : Nat) : Prop :=
  100 * amount ≤ percent s.allowance * s.average ∧ percent s.allowance * s.average < 100 * amount + 100

/-- ZIP čl. 29 st. 10 (quoted above). Conditions encoded: staff paid from the cantonal budget (the situation type); the fiscal year 2026
(čl. 65), from the day the wording is in force. Allows: any amount the Government sets. Overrides other laws of the canton by čl. 63
st. 1. -/
def government : Norm Situation Nat :=
  { source :=
      { jurisdiction := order, rank := .law, act := zipAct,
        gazette := "Narodne novine Županije Zapadnohercegovačke 28/25, 14/26", article := "čl. 29 st. 10" }
    enacted := 20260618
    scope := fun s => (⟨2026, 6, 18⟩ : Date) ≤ s.day ∧ s.day ≤ (⟨2026, 12, 31⟩ : Date)
    overrides := fun src => src.act ≠ zipAct
    deontic := .permission fun _ _ => True }

/-- The pay law's rule for one group (quoted above). Conditions encoded: from 1 June 2026; staff of the group; for the meal allowance a
day of work; for the annual leave allowance a right to the whole annual leave. Compliant: 1 % or 50 % of the average net pay. -/
def payRule (g : Group) (act article : String) : Norm Situation Nat :=
  { source :=
      { jurisdiction := order, rank := .law, act, gazette := "Narodne novine Županije Zapadnohercegovačke 14/26", article }
    enacted := 20260618
    scope := fun s => (⟨2026, 6, 1⟩ : Date) ≤ s.day ∧ s.group = g ∧
      (s.allowance = .meal → s.absent = false) ∧ (s.allowance = .annualLeave → s.leaveRight = true ∧ s.partLeave = false)
    deontic := .duty AtPercent }

def payAct : String := "Zakon o plaćama i naknadama korisnika Proračuna Županije Zapadnohercegovačke"
def policePayAct : String := "Zakon o plaćama i naknadama policijskih službenika Županije Zapadnohercegovačke"

/-- Pay law čl. 29 st. 1 and 30 st. 1. -/
def civilServants : Norm Situation Nat := payRule .civilServant payAct "čl. 29 st. 1, čl. 30 st. 1"

/-- A day's work in 2027, after the budget execution law has ended: only the pay law governs. -/
def later (g : Group) : Situation :=
  { day := ⟨2027, 3, 1⟩, group := g, allowance := .meal, absent := false, leaveRight := true, partLeave := false, average := 170000 }

theorem later_in_payRule (g : Group) (act article : String) : (payRule g act article).scope (later g) :=
  ⟨show (⟨2026, 6, 1⟩ : Date) ≤ ⟨2027, 3, 1⟩ by decide, rfl, fun _ => rfl, fun h => Allowance.noConfusion h⟩

theorem later_not_in_government (g : Group) : ¬ government.scope (later g) := by
  intro h
  exact absurd (show (⟨2027, 3, 1⟩ : Date) ≤ ⟨2026, 12, 31⟩ from h.2) (by decide)

/-- For every group, whichever pay law sets the percentage, čl. 63 st. 1 settles the pair for the Government's amount. -/
theorem settled_group (g : Group) (act article : String) (h : act ≠ zipAct) : Settled government (payRule g act article) := by
  refine ⟨⟨.express, rfl, Or.inr ⟨h, rfl, rfl⟩⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact not_moreSpecific_of (later_in_payRule g act article) (later_not_in_government g) hp.2.2
  | posterior => exact Nat.lt_irrefl _ hp.2.2.2.2
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact Nat.lt_irrefl _ h
    · exact Jurisdiction.noConfusion h
    · exact h

/-- The rejection. -/
theorem settled : Settled government civilServants := settled_group _ _ _ (by decide)

/-- The same for the police pay law (its words as in the bill). -/
theorem settled_police : Settled government (payRule .police policePayAct "čl. 23 st. 1, čl. 24 st. 1") :=
  settled_group _ _ _ (by decide)

theorem no_genuine : ¬ GenuineConflict government civilServants :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-- A civil servant at work on 1 October 2026; average net pay 1.700 KM (an invented figure). -/
def witness : Situation :=
  { day := ⟨2026, 10, 1⟩, group := .civilServant, allowance := .meal, absent := false, leaveRight := true, partLeave := false,
    average := 170000 }

/-- The two rules do collide: st. 10 lets the Government set 10 KM a day, the pay law gives 17 KM. -/
theorem collide : Collide government civilServants witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ?_, Norm.applies_of_no_exceptions rfl ?_, 1000, True.intro, ?_⟩
  · exact ⟨show (⟨2026, 6, 18⟩ : Date) ≤ ⟨2026, 10, 1⟩ by decide, show (⟨2026, 10, 1⟩ : Date) ≤ ⟨2026, 12, 31⟩ by decide⟩
  · exact ⟨show (⟨2026, 6, 1⟩ : Date) ≤ ⟨2026, 10, 1⟩ by decide, rfl, fun _ => rfl, fun h => Allowance.noConfusion h⟩
  · intro h
    exact absurd (show 1 * 170000 < 100 * 1000 + 100 from h.2) (by decide)

/-- St. 10 without čl. 63 st. 1. -/
def governmentNoClause : Norm Situation Nat := { government with overrides := fun _ => False }

/-- A police officer's allowance: under st. 10, not under the rule for civil servants. -/
def policeCase : Situation := { witness with group := .police }

/-- What the rejection rests on: without the clause no rule orders the two. -/
theorem genuine_without_clause : GenuineConflict governmentNoClause civilServants := by
  refine ⟨witness, collide, ?_, ?_⟩
  · intro ⟨⟨β, hr, hp⟩, _⟩
    cases β with
    | specialis =>
      refine not_moreSpecific_of (a := governmentNoClause) (b := civilServants) (t := policeCase) ?_ ?_ hp.2.2
      · exact collide.1.1
      · exact fun h => Group.noConfusion h.2.1
    | posterior => exact Nat.lt_irrefl _ hp.2.2.2.2
    | superior => cases hr
    | express =>
      cases hp with
      | inl h => exact h
      | inr h => exact h.1
  · intro ⟨⟨β, hr, hp⟩, _⟩
    cases β with
    | specialis =>
      exact not_moreSpecific_of (later_in_payRule _ _ _) (later_not_in_government .civilServant) hp.2.2
    | posterior => exact Nat.lt_irrefl _ hp.2.2.2.2
    | superior => cases hr
    | express =>
      cases hp with
      | inl h => exact h
      | inr h => exact h.1

/-- The other reading of st. 10: the Government only works out the statutory percentage in KM. -/
def governmentDeclaratory : Norm Situation Nat := { governmentNoClause with deontic := .permission AtPercent }

theorem no_collision_if_declaratory (s : Situation) : ¬ Collide governmentDeclaratory civilServants s :=
  fun ⟨_, _, _, h, hn⟩ => hn h

end BihLaw.Findings.Bih1535
