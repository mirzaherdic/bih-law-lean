import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0065: increased annual leave capped at thirty working days (čl. 61 st. 3) vs one extra day for every three years of service on the leave of st. 1 (čl. 61 st. 6)

Zakon o radu Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH 12/25, official
consolidated text of 34/19, 2/21, 6/21, 15/22). Rejected candidate, proved here (MH-72).

A worker on ordinary jobs (leave of st. 1, at least 20 working days) has 33 completed years of service.
St. 6 increases the leave of st. 1 by one day for every three completed years: at least 31 days. St. 3
lets leave be increased for service, complexity of work and other criteria, 'ali ne duže od trideset
(30) radnih dana': at most 30. No number of days meets both (`collide`).

The cases are nested. St. 3 speaks of every worker ('Radnik ima pravo na uvećanje godišnjeg odmora …'),
whatever the base leave: st. 1 (20 days), st. 2 (hazardous jobs, 30 to 35 days) or st. 4 (minors, 24
days). St. 6 speaks only of 'Godišnji odmor iz stava 1' and only of the increase for service. It is
strictly narrower, in the same act; st. 3's reservation is for a 'poseban zakon', not for another
paragraph of this law, and st. 6 has none. So *lex specialis* settles the collision for st. 6
(`settled`): a worker on the leave of st. 1 gets the day per three years even beyond thirty days, and
st. 3's cap governs the other increases. The opposite reading, st. 6 as a rate that works inside st. 3's
cap, would need st. 3 to say it prevails ('bez obzira na', 'izuzetno od stava 6'), which it does not.

Modelling choices. The situation type is a worker's annual leave for one calendar year, with the
paragraph that sets its base and the completed years of service; other criteria of st. 3 (complexity
of work, the general act) are left at nothing, which only lowers the leave st. 3 and st. 6 require.
Conduct: the working days of leave granted.
-/

namespace BihLaw.Findings.Bih0065

/-- The paragraph of čl. 61 that sets the base leave. -/
inductive Base where
  /-- St. 1: at least 20 working days. -/
  | ordinary
  /-- St. 2: hazardous jobs, poisons of categories I–III, protection against disasters: 30 to 35. -/
  | hazardous
  /-- St. 4: a minor, at least 24. -/
  | minor
  deriving Repr, DecidableEq

/-- A worker's annual leave for one calendar year. -/
structure Leave where
  base : Base
  /-- 'navršenog radnog staža', in completed years. -/
  serviceYears : Nat
  deriving Repr

def actTitle : String := "Zakon o radu Brčko distrikta Bosne i Hercegovine"

def source (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := actTitle,
    gazette := "Službeni glasnik Brčko distrikta BiH 12/25 (prečišćeni tekst: 34/19, 2/21, 6/21, 15/22)",
    article }

/-- čl. 61 st. 3: "Radnik ima pravo na uvećanje godišnjeg odmora po osnovu radnog staža, složenosti
poslova, drugih kriterija u skladu sa zakonom ili općim aktom, ali ne duže od trideset (30) radnih
dana, ukoliko posebnim zakonom nije drugačije utvrđeno."

Priority: 'ukoliko posebnim zakonom nije drugačije utvrđeno': st. 3 yields to another law.

Conditions encoded: every worker. Compliant: at most 30 working days. -/
def cap : Norm Leave Nat :=
  { source := source "čl. 61 st. 3"
    scope := fun _ => True
    yields := fun src => src.rank = .law ∧ src.act ≠ actTitle
    deontic := .duty fun _ days => days ≤ 30 }

/-- čl. 61 st. 6: "Godišnji odmor iz stava 1 ovoga člana uvećava se po osnovu radnoga staža za po jedan
dan na tri godine navršenog radnog staža." Read with st. 1: "Za svaku kalendarsku godinu radnik ima
pravo na plaćeni godišnji odmor u trajanju od najmanje (dvadeset) 20 radnih dana."

Conditions encoded: a worker whose leave is that of st. 1. Compliant: at least 20 working days plus
one for every three completed years of service. -/
def perThreeYears : Norm Leave Nat :=
  { source := source "čl. 61 st. 6"
    scope := fun s => s.base = .ordinary
    deontic := .duty fun s days => 20 + s.serviceYears / 3 ≤ days }

/-- Witness of the collision: a worker on ordinary jobs with 33 completed years of service. St. 6
requires at least 20 + 11 = 31 days; st. 3 allows at most 30. -/
def witness : Leave := { base := .ordinary, serviceYears := 33 }

theorem collide : Collide perThreeYears cap witness :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial,
    fun days h => by
      have h₁ : 31 ≤ days := h.1
      have h₂ : days ≤ 30 := h.2
      omega⟩

/-- St. 6 is strictly narrower: a worker on hazardous jobs (st. 2) falls under st. 3 only. -/
theorem more_specific : MoreSpecific perThreeYears cap :=
  ⟨fun _ _ => trivial, ⟨{ base := .hazardous, serviceYears := 33 }, trivial, fun h => by cases h⟩⟩

/-- Same act, rank and legal order, st. 6 strictly narrower, st. 6 yielding to nothing, st. 3
overriding nothing: *lex specialis* settles the collision for st. 6. The rejection of BIH-0065,
proved. -/
theorem settled : Settled perThreeYears cap :=
  settled_specialis_within_act rfl rfl rfl more_specific (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine : ∀ s, ¬ GenuineConflictAt perThreeYears cap s :=
  fun _ => not_genuine_of_settled (.inl settled)

end BihLaw.Findings.Bih0065
