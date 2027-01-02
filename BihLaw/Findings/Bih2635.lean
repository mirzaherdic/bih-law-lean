import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-2635: probation of a police officer of the institutions of BiH absent with good reason: prolonged by the days of absence (KU čl. 11 st. 6) vs 12 months in all (PS čl. 63 st. 1)

Formalized in MH-1922.

Kolektivni ugovor za zaposlene u institucijama Bosne i Hercegovine (Službeni glasnik BiH 14/25; "KU"), in force from 26. 2. 2025; čl. 1 counts 'policijskih službenika' among the 'zaposleni':
* čl. 11 st. 1: 'Prilikom zasnivanja radnog odnosa, poslodavac i zaposleni mogu ugovoriti probni rad …'
* čl. 11 st. 6: 'Zaposlenom koji bude opravdano odsutan za vrijeme probnog rada, osim u slučaju korištenja godišnjeg odmora, plaćenog odsustva, odsustva u dane državnih praznika i druge dane u
  koje institucija ne radi, probni rad se produžava za onoliko dana koliko je zaposleni bio opravdano odsutan.'
* čl. 5 st. 1: 'Odredbe Ugovora primjenjuju se na sva pitanja iz radnih odnosa koja nisu uređena posebnim propisima.'

Zakon o policijskim službenicima Bosne i Hercegovine (Službeni glasnik BiH 27/04, 63/04, 5/06, 33/06, 58/06, 15/08, 63/08, 35/09, 7/12; the Parliamentary Assembly's unofficial consolidated text; "PS"):
* čl. 63 st. 1: 'Po stupanju na dužnost, kadet koji je raspoređen na radno mjesto policijskog službenika u činu policajca ili mlađeg inspektora je na probnom radu. Probni rad obuhvata uvođenje u
  posao i radni period, te ukupno traje 12 mjeseci.'
* čl. 63 st. 3: after it the police body confirms the employment or dismisses the officer. No provision of the law prolongs probation.

Readings the proof rests on, each with the other one as a control.
* KU čl. 5 st. 1 is not read as giving way to PS. This is the main doubt: PS is the special law of one service (`settled_if_yields`).
* KU čl. 11 st. 6 reaches every probation of a 'zaposleni', also one the law itself orders, not only the agreed one of st. 1 (`no_collision_if_only_agreed`).
* 'Ukupno traje 12 mjeseci' is calendar time (`no_collision_if_time_worked`).

Modelling choices.
* Situation: an officer on the probation of PS čl. 63 st. 1. Absence is that through illness, the plain case of a justified one and none of the kinds st. 6 leaves out.
* Conduct: by how many calendar days the probation goes on after its twelfth month.

Priority (`docs/method/conflicts.md`, "A collective agreement against a law"): an agreement regulates rights 'u skladu sa zakonom i drugim propisima' (Zakon o radu u institucijama BiH čl. 91 st. 1), so it stands below the law.
-/

namespace BihLaw.Findings.Bih2635

open BihLaw BihLaw.Patterns

/-- A police officer on the probation of PS čl. 63 st. 1. -/
structure Officer where
  /-- days of absence through illness during it -/
  sickDays : Nat
  deriving DecidableEq, Repr

def lawAct : String := "Zakon o policijskim službenicima Bosne i Hercegovine"

def kuSource (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Kolektivni ugovor za zaposlene u institucijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 14/25", article }

def psSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := lawAct,
    gazette := "Službeni glasnik BiH 27/04, 63/04, 5/06, 33/06, 58/06, 15/08, 63/08, 35/09, 7/12", article }

/-- KU čl. 11 st. 6 (quoted above).

Conditions: on probation (the situation type); a justified absence that is not annual leave, paid leave or a day off (illness). Compliant: as many days more as the absence lasted. -/
def agreement : Norm Officer (Qty .calendarDay) :=
  { source := kuSource "čl. 11 st. 6"
    scope := fun o => 0 < o.sickDays
    deontic := exactly fun o => days o.sickDays }

/-- PS čl. 63 st. 1 (quoted above).

Conditions: on probation (the situation type). Compliant: it lasts 12 months in all, no day more. -/
def law : Norm Officer (Qty .calendarDay) :=
  { source := psSource "čl. 63 st. 1"
    scope := fun _ => True
    deontic := exactly fun _ => days 0 }

theorem collide_of_absence (o : Officer) (h : 0 < o.sickDays) : Collide agreement law o :=
  ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl trivial,
    clash_exactly (Qty.ne_of_val_ne (by show o.sickDays ≠ 0; omega))⟩

def witness : Officer := { sickDays := 60 }

/-- An officer on probation is on sick leave for 60 days: by the law the probation ends after 12 months in all and the appraisal is due, by the agreement it goes on for 60 days more.
The agreement stands below the law and, as read here, neither gives way to the other, so no reconciling rule decides. -/
theorem conflict : GenuineConflict agreement law :=
  ⟨witness, collide_of_absence witness (by decide), unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control, the other reading of the 12 months: time worked, so absence does not run. -/
def lawTimeWorked : Norm Officer (Qty .calendarDay) :=
  { law with deontic := exactly fun o => days o.sickDays }

theorem no_collision_if_time_worked (o : Officer) : ¬ Collide agreement lawTimeWorked o := fun h => h.2.2 _ ⟨rfl, rfl⟩

/-- Control, the other reading of KU čl. 11 st. 6: it speaks of the agreed probation of st. 1 only, and this one is ordered by the law. -/
def agreementOnlyAgreed : Norm Officer (Qty .calendarDay) :=
  { agreement with exceptions := [{ source := kuSource "čl. 11 st. 1", holds := fun _ => True }] }

theorem no_collision_if_only_agreed (o : Officer) : ¬ Collide agreementOnlyAgreed law o :=
  not_collide_of_defeated_left ⟨_, List.mem_singleton.2 rfl, trivial⟩

/-- Control, the other reading of KU čl. 5 st. 1: PS is a 'poseban propis', and the agreement gives way where it has a rule. -/
def agreementYields : Norm Officer (Qty .calendarDay) :=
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

end BihLaw.Findings.Bih2635
