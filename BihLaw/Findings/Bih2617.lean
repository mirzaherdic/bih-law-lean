import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-2617: probation of a civil servant of the institutions of BiH absent with good reason: prolonged by the days of absence (KU čl. 11 st. 6) vs twelve months in all (ZDS čl. 29 st. 1)

Formalized in MH-1914.

Kolektivni ugovor za zaposlene u institucijama Bosne i Hercegovine (Službeni glasnik BiH 14/25; "KU"), in force from 26. 2. 2025 for three years and until a new one is concluded (čl. 51 st. 2, čl. 57):
* čl. 1 counts 'državnih službenika' among the 'zaposleni'; čl. 4 st. 2: a 'zaposleni' is employed on any act of employment ('rješenje, ugovor o radu, ugovor o službi i sl.').
* čl. 11 st. 1: 'Prilikom zasnivanja radnog odnosa, poslodavac i zaposleni mogu ugovoriti probni rad …'
* čl. 11 st. 6: 'Zaposlenom koji bude opravdano odsutan za vrijeme probnog rada, osim u slučaju korištenja godišnjeg odmora, plaćenog odsustva, odsustva u dane državnih praznika i druge dane u
  koje institucija ne radi, probni rad se produžava za onoliko dana koliko je zaposleni bio opravdano odsutan.'
* čl. 5 st. 1: 'Odredbe Ugovora primjenjuju se na sva pitanja iz radnih odnosa koja nisu uređena posebnim propisima.'

Zakon o državnoj službi u institucijama Bosne i Hercegovine (Službeni glasnik BiH 12/02 to 18/24, all listed in `zdsSource`; the Parliamentary Assembly's unofficial consolidated text with 18/24 applied by the project; "ZDS"):
* čl. 29 st. 1: 'Nakon preuzimanja dužnosti, državni službenik prolazi period probnog rada. Period probnog rada državnog službenika obuhvata period uvođenja u posao i period obavljanja dužnosti i
  ukupno traje dvanaest mjeseci, osim ako ovim zakonom nije drugačije utvrđeno.'
* čl. 29 st. 3: on the appraisal the institution confirms the appointment or relieves the civil servant of duty.
* čl. 29 st. 4: 'Izuzetno od stava 3. ovog člana, rukovodilac institucije na obrazložen zahtjev državnog službenika može produžiti probni rad za još šest mjeseci.'
* čl. 29 st. 6: no probation for a person who was a civil servant of an institution when appointed, save for a managing one.
* The law was searched for probation and absence (čl. 15, 17, 28, 28a, 29, 30, 45 to 47, 50): only čl. 29 st. 4 prolongs probation. Čl. 30 st. 6 deals with sick leave of over six months, for the yearly rating only.

Readings the proof rests on, each with the other one as a control.
* KU čl. 5 st. 1 is not read as giving way to ZDS. This is the main doubt: ZDS is the special law of the civil service (`settled_if_yields`).
* KU čl. 11 st. 6 reaches every probation of a 'zaposleni', also one the law itself orders, not only the agreed one of st. 1 (`no_collision_if_only_agreed`).
* The twelve months are calendar time, not time worked (`no_collision_if_time_worked`).

Modelling choices.
* Situation: a civil servant who has taken up duty and is subject to probation (čl. 29 st. 1, 6). Absence is that through illness, the plain case of a justified one and none of the kinds st. 6 leaves out.
* Conduct: by how many calendar days the probation goes on after its twelfth month.

Priority (`docs/method/conflicts.md`, "A collective agreement against a law"): an agreement regulates rights 'u skladu sa zakonom i drugim propisima' (Zakon o radu u institucijama BiH čl. 91 st. 1), so it stands below the law.
-/

namespace BihLaw.Findings.Bih2617

open BihLaw BihLaw.Patterns

/-- A civil servant on the probation of ZDS čl. 29 st. 1. -/
structure Servant where
  /-- days of absence through illness during its twelve months -/
  sickDays : Nat
  /-- the head of the institution prolonged the probation for six months on the civil servant's reasoned request (čl. 29 st. 4) -/
  prolongedOnRequest : Bool
  deriving DecidableEq, Repr

def lawAct : String := "Zakon o državnoj službi u institucijama Bosne i Hercegovine"

def kuSource (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Kolektivni ugovor za zaposlene u institucijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 14/25", article }

def zdsSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := lawAct,
    gazette := "Službeni glasnik BiH 12/02, 19/02, 8/03, 35/03, 4/04, 17/04, 26/04, 37/04, 48/05, 2/06, 32/07, 43/09, 8/10, 40/12, 93/17, 18/24", article }

/-- KU čl. 11 st. 6 (quoted above).

Conditions: on probation (the situation type); a justified absence that is not annual leave, paid leave or a day off (illness). Compliant: as many days more as the absence lasted. -/
def agreement : Norm Servant (Qty .calendarDay) :=
  { source := kuSource "čl. 11 st. 6"
    scope := fun o => 0 < o.sickDays
    deontic := exactly fun o => days o.sickDays }

/-- ZDS čl. 29 st. 1 (quoted above).

Conditions: on probation (the situation type). Exception, 'osim ako ovim zakonom nije drugačije utvrđeno': the head prolonged it on request (st. 4). Compliant: twelve months in all, no day more. -/
def law : Norm Servant (Qty .calendarDay) :=
  { source := zdsSource "čl. 29 st. 1"
    scope := fun _ => True
    exceptions := [{ source := zdsSource "čl. 29 st. 4", holds := fun o => o.prolongedOnRequest = true }]
    deontic := exactly fun _ => days 0 }

theorem law_applies (o : Servant) (h : o.prolongedOnRequest = false) : law.applies o := by
  refine ⟨trivial, ?_⟩
  intro e he hh
  cases List.mem_singleton.1 he
  exact absurd (h.symm.trans hh) (by decide)

/-- Without a prolongation on request, any absence through illness makes the two collide. -/
theorem collide_of_absence (o : Servant) (h : 0 < o.sickDays) (hr : o.prolongedOnRequest = false) : Collide agreement law o :=
  ⟨Norm.applies_of_no_exceptions rfl h, law_applies o hr,
    clash_exactly (Qty.ne_of_val_ne (by show o.sickDays ≠ 0; omega))⟩

def witness : Servant := { sickDays := 60, prolongedOnRequest := false }

/-- A civil servant on probation is on sick leave for 60 days and does not ask for a longer probation: by the law it ends after twelve months in all and the appraisal is due, by the agreement it goes on for 60 days more.
The agreement stands below the law and, as read here, neither gives way to the other, so no reconciling rule decides. -/
theorem conflict : GenuineConflict agreement law :=
  ⟨witness, collide_of_absence witness (by decide) rfl, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: where the head prolonged the probation on request, st. 1 gives way to st. 4 and does not collide with the agreement. -/
theorem no_collision_if_prolonged_on_request (o : Servant) (h : o.prolongedOnRequest = true) : ¬ Collide agreement law o :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.2 rfl, h⟩

/-- Control, the other reading of the twelve months: time worked, so absence does not run. -/
def lawTimeWorked : Norm Servant (Qty .calendarDay) :=
  { law with deontic := exactly fun o => days o.sickDays }

theorem no_collision_if_time_worked (o : Servant) : ¬ Collide agreement lawTimeWorked o := fun h => h.2.2 _ ⟨rfl, rfl⟩

/-- Control, the other reading of KU čl. 11 st. 6: it speaks of the agreed probation of st. 1 only, and this one is ordered by the law. -/
def agreementOnlyAgreed : Norm Servant (Qty .calendarDay) :=
  { agreement with exceptions := [{ source := kuSource "čl. 11 st. 1", holds := fun _ => True }] }

theorem no_collision_if_only_agreed (o : Servant) : ¬ Collide agreementOnlyAgreed law o :=
  not_collide_of_defeated_left ⟨_, List.mem_singleton.2 rfl, trivial⟩

/-- Control, the other reading of KU čl. 5 st. 1: ZDS is a 'poseban propis', and the agreement gives way where it has a rule. -/
def agreementYields : Norm Servant (Qty .calendarDay) :=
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

end BihLaw.Findings.Bih2617
