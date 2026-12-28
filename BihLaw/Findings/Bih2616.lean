import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-2616: probation of an employee of the institutions of BiH absent with good reason: prolonged by the days of absence (KU čl. 11 st. 6) vs six months at most (ZoR čl. 18 st. 2)

Formalized in MH-2664.

Kolektivni ugovor za zaposlene u institucijama Bosne i Hercegovine (Službeni glasnik BiH 14/25; "KU"), in force from 26. 2. 2025 for three years and until a new one is concluded (čl. 51 st. 2, čl. 57):
* čl. 11 st. 1: 'Prilikom zasnivanja radnog odnosa, poslodavac i zaposleni mogu ugovoriti probni rad …'
* čl. 11 st. 6: 'Zaposlenom koji bude opravdano odsutan za vrijeme probnog rada, osim u slučaju korištenja godišnjeg odmora, plaćenog odsustva, odsustva u dane državnih praznika i druge dane u
  koje institucija ne radi, probni rad se produžava za onoliko dana koliko je zaposleni bio opravdano odsutan.'
* čl. 5 st. 1: 'Odredbe Ugovora primjenjuju se na sva pitanja iz radnih odnosa koja nisu uređena posebnim propisima.'

Zakon o radu u institucijama Bosne i Hercegovine (Službeni glasnik BiH 26/04, 7/05, 48/05, 60/10, 32/13, 93/17, 59/22, 88/23; unofficial consolidated text; "ZoR"):
* čl. 18 st. 1: 'Prilikom zaključivanja ugovora o radu može se ugovoriti probni rad.' St. 2: 'Probni rad iz stava 1. ovog člana ne može trajati duže od šest mjeseci.'
* The law was searched for probation and temporary incapacity (čl. 8, 17, 18, 26, 27, 44, 45, 71): no provision prolongs probation or stops it from running.

Modelling choices.
* Situation: an employee with a contract of employment ('zaposlenik', ZoR čl. 2 b) and an agreed probation. Civil servants and police officers, whom KU also covers, have laws of their own (BIH-2617, BIH-2635).
* Absence is that through illness, the plain case of a justified one, and is none of the kinds st. 6 leaves out. Another 'opravdano' absence is a judgment and is not needed.
* Conduct: how many calendar days the probation lasts from its first day. The length of six months from that day (181 to 184 days) is a field.

Priority (`docs/method/conflicts.md`, "A collective agreement against a law"): an agreement regulates rights 'u skladu sa zakonom i drugim propisima' (ZoR čl. 91 st. 1), so it stands below the law.
KU čl. 5 st. 1 is not read as giving way to ZoR: 'posebni propisi' are the special ones, and ZoR is the general law on these employment relations. The other reading is a control.
-/

namespace BihLaw.Findings.Bih2616

open BihLaw BihLaw.Patterns

/-- The agreed probation of an employee, in calendar days. -/
structure Probation where
  /-- the length of six months from the first day of the probation -/
  sixMonths : Nat
  /-- the probation agreed in the contract -/
  agreed : Nat
  /-- days of absence through illness during it -/
  sickDays : Nat
  deriving DecidableEq, Repr

def lawAct : String := "Zakon o radu u institucijama Bosne i Hercegovine"

def kuSource (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Kolektivni ugovor za zaposlene u institucijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 14/25", article }

def zorSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := lawAct,
    gazette := "Službeni glasnik BiH 26/04, 7/05, 48/05, 60/10, 32/13, 93/17, 59/22, 88/23", article }

/-- KU čl. 11 st. 6 (quoted above).

Conditions: an agreed probation (the situation type); a justified absence that is not annual leave, paid leave or a day off (illness). Compliant: the agreed time and as many days more as the absence lasted. -/
def agreement : Norm Probation (Qty .calendarDay) :=
  { source := kuSource "čl. 11 st. 6"
    scope := fun p => 0 < p.sickDays
    deontic := exactly fun p => days (p.agreed + p.sickDays) }

/-- ZoR čl. 18 st. 2 (quoted above).

Conditions: an agreed probation (the situation type). Compliant: it lasts six months at most. -/
def law : Norm Probation (Qty .calendarDay) :=
  { source := zorSource "čl. 18 st. 2"
    scope := fun _ => True
    deontic := atMost fun p => days p.sixMonths }

/-- The two collide exactly when there is an absence and the prolonged probation passes six months: with a shorter agreed probation both can be met. -/
theorem collide_iff (p : Probation) : Collide agreement law p ↔ 0 < p.sickDays ∧ p.sixMonths < p.agreed + p.sickDays := by
  constructor
  · intro ⟨ha, _, hc⟩
    refine ⟨ha.1, Nat.lt_of_not_le fun hle => ?_⟩
    exact hc (days (p.agreed + p.sickDays)) ⟨rfl, hle⟩
  · intro ⟨h, hlt⟩
    refine ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl trivial, ?_⟩
    intro c ⟨hc, hle⟩
    have hle' : c.val ≤ p.sixMonths := hle
    have hv : c.val = p.agreed + p.sickDays := congrArg Qty.val hc
    omega

/-- A probation of six months from 1 March (184 days), 30 of them on sick leave. -/
def witness : Probation := { sixMonths := 184, agreed := 184, sickDays := 30 }

/-- An employee with an agreed probation of six months is on sick leave for 30 days of it: by the law the probation ends after six months, by the agreement it goes on for 30 days more.
The agreement stands below the law and neither gives way to the other, so no reconciling rule decides. -/
theorem conflict : GenuineConflict agreement law :=
  ⟨witness, (collide_iff witness).2 ⟨by decide, by decide⟩, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control, the other reading of 'trajati': only time worked counts towards the six months. Then nothing collides while the agreed time is within them. -/
def lawTimeWorked : Norm Probation (Qty .calendarDay) :=
  { law with deontic := atMost fun p => days (p.sixMonths + p.sickDays) }

theorem no_collision_if_time_worked (p : Probation) (h : p.agreed ≤ p.sixMonths) : ¬ Collide agreement lawTimeWorked p :=
  fun hc => hc.2.2 (days (p.agreed + p.sickDays)) ⟨rfl, Nat.add_le_add_right h _⟩

/-- Control, the other reading of KU čl. 5 st. 1: the agreement gives way wherever the law has a rule. -/
def agreementYields : Norm Probation (Qty .calendarDay) :=
  { agreement with yields := fun src => src.act = lawAct }

theorem settled_if_yields : Settled law agreementYields := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.2.1 (by show Rank.bylaw ≠ Rank.law; decide)
  | posterior => exact absurd hp.2.1 (by show Rank.bylaw ≠ Rank.law; decide)
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨_, h, _⟩ | h
    · exact absurd h (by decide)
    · exact Rank.noConfusion h
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih2616
