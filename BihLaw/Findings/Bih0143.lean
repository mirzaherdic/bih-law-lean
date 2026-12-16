import BihLaw.Defects

/-!
# BIH-0143: the annual-leave decision due by 30 May, for a worker hired later in the year

Brčko District, Zakon o radu Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH
12/25, prečišćeni tekst), čl. 65 st. 2: the employer must inform the worker of the duration and period of
annual leave by written decision "najkasnije do 30. maja tekuće godine". A worker whose employment begins
after 30 May has annual leave for that year (čl. 61 st. 1, čl. 62 st. 3), but no decision can reach that
worker by 30 May: before the employment began the person was not the employer's worker (čl. 2 tač. b, c).
-/

namespace BihLaw.Findings.Bih0143

open BihLaw

/-- One employer and one worker in one calendar year: the day of that year (1 = 1 January) on which the
worker's employment relationship began (`startDay`; 0 when it began in an earlier year), and whether the
year is a leap year. -/
structure Situation where
  startDay : Nat
  leap : Bool

/-- 30 May as a day of the year: day 150 of a common year, 151 of a leap year. -/
def may30 (s : Situation) : Nat := if s.leap then 151 else 150

/-- The last day of the year. -/
def lastDay (s : Situation) : Nat := if s.leap then 366 else 365

def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law,
    act := "Zakon o radu Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 12/25 (prečišćeni tekst: 34/19, 2/21, 6/21, 15/22)",
    article }

/-- čl. 2 tač. b: "„radnik” je fizičko lice koje je zaposleno kod poslodavca na osnovu ugovora o radu,
odnosno drugog ugovora po osnovu kojeg se ostvaruje pravo na rad"; čl. 2 tač. c: "„radni odnos” je odnos
između poslodavca i radnika, koji se zasniva zaključivanjem ugovora o radu i stupanjem radnika na rad".
On day `d` the person is the employer's worker only if the employment had begun by then. (Taking the
person to be a worker from the first day of employment, and not later, only helps compliance.) -/
def WorkerOn (s : Situation) (d : Nat) : Prop := s.startDay ≤ d

/-- čl. 65 st. 2: "Poslodavac je dužan pisanom odlukom obavijestiti radnika o trajanju godišnjeg odmora i
periodu njegovog korištenja najkasnije do 30. maja tekuće godine."

Conditions encoded: an employer and its worker (čl. 2 tač. a, b) in the current calendar year, i.e. the
employment began no later than the last day of the year. The article sets no other condition (no
minimum length of service, no exception elsewhere in the act; čl. 173 st. 1 tač. aaa fines an employer
that "ne donese pisanu odluku u skladu s članom 65 stavom 2"). Complying means informing the worker by
written decision on a day of the current year no later than 30 May, on which the addressee is the
employer's worker (čl. 2 tač. b, c). -/
def decision : Norm Situation Nat :=
  { source := src "čl. 65 st. 2",
    enacted := 20200101,
    scope := fun s => s.startDay ≤ lastDay s,
    -- conduct: the day of the year on which the employer informs the worker by written decision
    deontic := .duty fun s d => 1 ≤ d ∧ d ≤ may30 s ∧ WorkerOn s d }

/-- The witness: a worker whose employment begins on 1 July of a common year (day 182). The worker is
the employer's worker in the current year, so čl. 65 st. 2 governs (and the worker has annual leave for
that year: at least one day for each completed month of work in it, čl. 62 st. 3, six days by the end of
the year). A decision would have to reach the worker by day 150 (30 May), but the person is the
employer's worker only from day 182: no notice day complies. -/
theorem defect : ImpossibleDuty decision :=
  ⟨⟨182, false⟩, Norm.applies_of_no_exceptions rfl (show (182 : Nat) ≤ 365 by decide),
    fun d ⟨_, hmay, hworker⟩ => by
      have h1 : d ≤ 150 := hmay
      have h2 : 182 ≤ d := hworker
      omega⟩

/-- Control: for a worker employed by 30 May the duty can be met (a decision on 30 May itself), so the
defect is confined to workers whose employment begins after 30 May. -/
theorem meetable_of_employed_by_may30 (s : Situation) (h : s.startDay ≤ may30 s) :
    ∃ d, 1 ≤ d ∧ d ≤ may30 s ∧ WorkerOn s d :=
  ⟨may30 s, by unfold may30; split <;> omega, Nat.le_refl _, h⟩

end BihLaw.Findings.Bih0143
