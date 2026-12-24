import BihLaw.Defeasible
import BihLaw.Temporal

/-!
# BIH-1587: paying from the 2026 budget reserve of Zapadnohercegovački kanton an expense known before the year began

Formalized in MH-1110.

Zakon o proračunima u Županiji Zapadnohercegovačkoj (30/20, 41/23, 12/25, 8/26; "ZP"):
* čl. 58 st. 1, as replaced by 8/26 čl. 3 (in force 17 April 2026): 'Sredstva tekuće zalihe, planirana u proračunu, koriste se za nepredviđene
  namjene, za koje u proračunu nisu planirana sredstva ili za namjene za koje se tijekom godine pokaže da za njih nisu utvrđena dovoljna sredstva,
  jer ih pri planiranju proračuna nije bilo moguće predvidjeti te u drugim slučajevima kada o tome odluči Vlada.'
* čl. 58 st. 4: not for lending. Čl. 59 st. 1: the Government approves the use on the proposal of the Ministry of Finance.
* čl. 102: 'U slučaju da su odredbe drugih zakona i propisa u suprotnosti s ovim Zakonom, primjenjivat će se ovaj Zakon.'

Zakon o izvršavanju Proračuna Županije Zapadnohercegovačke za 2026. godinu (28/25, 14/26; "ZIP"):
* čl. 15 st. 2: 'Iz tekuće zalihe podmiruju se hitni i nepredviđeni izdaci koji se pojave u tijeku proračunske godine.'
* čl. 15 st. 1: 'O korištenju sredstava tekuće zalihe odlučuje Vlada, uz mišljenje Ministarstva financija o stanju tekuće zalihe.'
* čl. 16 st. 1: the costs of a user whose staff or competence a regulation increases during the year, or of a new user, also come from the reserve.
* čl. 63 st. 1: 'U slučaju da drugi zakoni i propisi sadrže odredbe o načinu izvršavanja Proračuna i pravima i obvezama korisnika proračunskih
  sredstava, koje su u suprotnosti s ovim Zakonom, primjenjivat će se odredbe ovog Zakona.'

**St. 2 limits the use.** It has no 'samo'. It is read as a limit because it states the purpose of an item of the budget, and budget money is spent
for its purpose (ZP čl. 44 st. 1); because its three conditions (urgent, unforeseen, arisen during the year) would say nothing if any other
expense could be paid too; and because the budget law words its purposes the same way ('koriste se za') and needed an express addition for 'other
cases'. St. 1 names who decides, not on what. If st. 2 only names the usual use, nothing collides (`compatible_if_usual_use`).

**Priority (the same in BIH-1582, 1584 and 1587).** Each law says that it applies where another law is contrary to it. Both clauses are encoded as
`overrides`, both reach this pair (the reserve is a matter of executing the budget), and they point opposite ways. So nothing is settled. Here ZP's
rule is the later one (8/26), so without čl. 63 st. 1 it would prevail (`settled_without_63`).

Modelling choices. Situation: one expense, on a day of 2026 or later, for which the Government has decided to use the reserve on the Ministry's
proposal. Conduct: whether it is paid from the reserve. The witness fails the condition that the expense arose during the year, a fact, so the
theorem does not depend on the open terms 'hitni' and 'nepredviđeni'.
-/

namespace BihLaw.Findings.Bih1587

open BihLaw

structure Expense where
  /-- the day of the payment -/
  day : Date
  /-- it arose during the budget year -/
  aroseDuringYear : Bool
  /-- costs of ZIP čl. 16 st. 1 -/
  newCompetence : Bool
  /-- a loan (ZP čl. 58 st. 4) -/
  lending : Bool
  /-- the Government has decided to pay it from the reserve, on the Ministry's proposal and with its opinion -/
  governmentDecided : Bool

def order : Jurisdiction := .canton "Zapadnohercegovački"
def zipAct : String := "Zakon o izvršavanju Proračuna Županije Zapadnohercegovačke za 2026. godinu"
def zpAct : String := "Zakon o proračunima u Županiji Zapadnohercegovačkoj"

def zipSource (article : String) : Source :=
  { jurisdiction := order, rank := .law, act := zipAct, gazette := "Narodne novine Županije Zapadnohercegovačke 28/25, 14/26", article }
def zpSource (article : String) : Source :=
  { jurisdiction := order, rank := .law, act := zpAct,
    gazette := "Narodne novine Županije Zapadnohercegovačke 30/20, 41/23, 12/25, 8/26", article }

def urgentUnforeseen : OpenTerm Expense :=
  { term := "hitni i nepredviđeni izdaci"
    source := zipSource "čl. 15 st. 2"
    decidedBy := "the Government, when it decides on the use of the reserve"
    why := "the law does not say when an expense is urgent and unforeseen" }

/-- ZP čl. 58 st. 1 with čl. 59 st. 1 and 102 (quoted above).

Conditions: from 17 April 2026; the Government has decided so on the Ministry's proposal. Exception: lending. Allows: payment from the reserve. -/
def zp : Norm Expense Bool :=
  { source := zpSource "čl. 58 st. 1"
    enacted := 20260417
    scope := fun e => (⟨2026, 4, 17⟩ : Date) ≤ e.day ∧ e.governmentDecided = true
    exceptions := [{ source := zpSource "čl. 58 st. 4", holds := fun e => e.lending = true }]
    overrides := fun src => src.act ≠ zpAct
    deontic := .permission fun _ fromReserve => fromReserve = true }

/-- ZIP čl. 15 st. 2 with čl. 63 st. 1 and 65 (quoted above).

Conditions: the fiscal year 2026. Exception: čl. 16 st. 1. Compliant: from the reserve only what is urgent, unforeseen and arose during the year. -/
def zip : Norm Expense Bool :=
  { source := zipSource "čl. 15 st. 2"
    enacted := 20251223
    scope := fun e => e.day.year = 2026
    exceptions := [{ source := zipSource "čl. 16 st. 1", holds := fun e => e.newCompetence = true }]
    overrides := fun src => src.act ≠ zipAct
    deontic := .duty fun e fromReserve => fromReserve = true → e.aroseDuringYear = true ∧ urgentUnforeseen.Holds e }

/-- An expense known since 2025 and left out of the budget; the Government decides on 1 October 2026 to pay it from the reserve. -/
def witness : Expense :=
  { day := ⟨2026, 10, 1⟩, aroseDuringYear := false, newCompetence := false, lending := false, governmentDecided := true }

theorem collide : Collide zp zip witness := by
  refine ⟨⟨⟨by decide, rfl⟩, ?_⟩, ⟨rfl, ?_⟩, true, rfl, fun h => Bool.noConfusion (h rfl).1⟩
  · intro e he h
    cases List.mem_singleton.1 he
    exact Bool.noConfusion h
  · intro e he h
    cases List.mem_singleton.1 he
    exact Bool.noConfusion h

theorem acts_ne : zipAct ≠ zpAct := by decide

/-- Each law's clause puts that law first. -/
theorem unsettled : ¬ Settled zp zip ∧ ¬ Settled zip zp :=
  ⟨fun h => h.2 .express (Or.inr ⟨Ne.symm acts_ne, rfl, rfl⟩), fun h => h.2 .express (Or.inr ⟨acts_ne, rfl, rfl⟩)⟩

/-- The canton knew of an expense in 2025 and did not plan it. In October 2026 the Government decides to pay it from the reserve. ZP allows that as one
of the 'other cases'; ZIP keeps the reserve for urgent and unforeseen expenses that arise during the year. -/
theorem conflict : GenuineConflict zp zip := ⟨witness, collide, unsettled⟩

/-- Control: if čl. 15 st. 2 only names the usual use of the reserve, it forbids nothing. -/
theorem compatible_if_usual_use (e : Expense) : ¬ Collide zp { zip with deontic := .duty fun _ _ => True } e :=
  fun ⟨_, _, _, _, h⟩ => h trivial

/-- An expense of January 2026: only ZIP's rule governs. -/
def early : Expense := { witness with day := ⟨2026, 1, 10⟩ }

/-- An expense of 2027: only ZP governs. -/
def later : Expense := { witness with day := ⟨2027, 5, 1⟩ }

/-- Neither rule is the narrower one. -/
theorem not_special : ¬ MoreSpecific zp zip ∧ ¬ MoreSpecific zip zp :=
  ⟨not_moreSpecific_of (t := later) ⟨by decide, rfl⟩ (show ¬ (2027 = 2026) by decide),
    not_moreSpecific_of (t := early) rfl (fun h => absurd (show (⟨2026, 4, 17⟩ : Date) ≤ ⟨2026, 1, 10⟩ from h.1) (by decide))⟩

/-- Control: without ZIP čl. 63 st. 1 the later rule of ZP would prevail. -/
theorem settled_without_63 : Settled zp { zip with overrides := fun _ => False } := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact not_special.2 hp.2.2
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact Nat.lt_irrefl _ h
    · exact Jurisdiction.noConfusion h
    · exact h

end BihLaw.Findings.Bih1587
