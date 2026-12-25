import BihLaw.Defects

/-!
# BIH-2022: the report on an injury at work, due within seven days of the injury (FBiH Zakon o zaštiti na radu čl. 62 st. 1), where it must contain an inspector's opinion given later

Formalized in MH-1444. "ZZNR": Zakon o zaštiti na radu, Službene novine Federacije BiH 79/20, in force 7. 11. 2020. "Rulebook": Pravilnik o sadržaju i načinu
podnošenja izvještaja o povredi na radu i profesionalnom oboljenju, Službene novine Federacije BiH 9/23.

* ZZNR čl. 62 st. 1: 'Izvještaj o povredi na radu koja se dogodi … na radnom mjestu, poslodavac je dužan dostaviti radniku … nadležnom zavodu zdravstvenog
  osiguranja … ovlaštenoj zdravstvenoj ustanovi … kao i nadležnoj inspekciji rada, u roku od sedam dana od dana pretrpljene povrede …'
* ZZNR čl. 62 st. 2: 'Izvještaj iz stava (1) ovog člana podnosi se na obrascu čiji sadržaj i način podnošenja propisuje federalni ministar …'
* Rulebook čl. 4 st. 1: the report 'sadrži' tač. g 'mišljenje inspektora rada, odnosno zaštite na radu iz člana 6. stav (5) ovog pravilnika i' tač. h 'nalaz i
  mišljenje doktora …'.
* Rulebook čl. 6 st. 2: the employer fills it in 'odmah, a najkasnije u roku od tri dana od saznanja da je došlo do povrede na radu'; st. 3: then sends it to the
  health institution; st. 4: the doctor enters the finding 'u roku od dva dana od dana njegovog prijema' and returns it.
* Rulebook čl. 6 st. 5: 'Po zaprimanju izvještaja popunjenog na način propisan u stavu (4) … poslodavac je dužan da izvještaj dostavi nadležnoj inspekciji rada
  … radi unošenja mišljenja inspektora … u slučajevima teške povrede na radu, kolektivne povrede i smrtnih slučajeva.'
* Rulebook čl. 7: 'Izvještaj u koji su upisani svi podaci propisani ovim pravilnikom poslodavac je dužan odmah, bez odlaganja, dostaviti …'

**What makes the duty impossible.** St. 2 of the law makes the prescribed form the report of st. 1. In the three cases of čl. 6 st. 5 the form contains the
inspector's opinion, and the inspector gets it only after the doctor. No provision read gives the inspector a time for the opinion: not the rulebook, not
ZZNR čl. 77 to 82 (čl. 79 st. 2 orders an investigation of every fatal case, without a time), not the Zakon o inspekcijama FBiH (čl. 111 st. 2 has three days for the
record, counted from the end of the inspection). `impossible_iff` gives the exact line, for the fastest possible employer: the duty is impossible where the day the
employer learned of the injury, the doctor's days and the inspector's days together pass the seventh day. Nothing assumes that this is always so.

**Not taken: an incomplete report in time, the complete one later.** Then the duty could be met (`meetable_without_opinion`). But st. 1 asks for the report
that st. 2 describes, and čl. 7 of the rulebook has the report delivered 'u koji su upisani svi podaci'. An immediate notice to the inspection is another duty (ZZNR čl. 63).

Modelling choices. The witness is a fatal injury, a case named in čl. 6 st. 5 that no body has to determine; for a severe one ('teška povreda') the same holds where the
injury is severe. The conduct is the employer's days. The day of delivery is one for all recipients; the duty to three of them stands also where the worker has died
(BIH-2023), so the witness does not rest on the delivery to the worker. Occupational diseases have their own content (čl. 5) and are BIH-1993. The conflict sits
in the law's own duty (st. 1 with st. 2), so it is recorded as an impossible duty and not as a conflict of čl. 62 st. 1 with čl. 7 of the rulebook.
-/

namespace BihLaw.Findings.Bih2022

open BihLaw

/-- Injuries as rulebook čl. 6 st. 5 divides them. -/
inductive Injury where
  /-- none of the cases of čl. 6 st. 5 -/
  | other
  /-- 'teška povreda na radu' -/
  | severe
  /-- 'kolektivna povreda' -/
  | collective
  /-- 'smrtni slučaj' -/
  | fatal
  deriving DecidableEq, Repr

/-- An injury at work. Days are calendar days from any common start. The doctor's and the inspector's days are facts for the employer. -/
structure Case where
  injury : Injury
  /-- 'na radnom mjestu' -/
  atWorkplace : Bool
  /-- 'dan pretrpljene povrede' -/
  injured : Nat
  /-- the day the employer learned of it -/
  learned : Nat
  /-- days from the doctor's receipt of the form to its return with the finding -/
  doctorDays : Nat
  /-- days from the inspector's receipt of the form to its return with the opinion -/
  inspectorDays : Nat
  deriving Repr

/-- The form needs the inspector's opinion (rulebook čl. 4 st. 1 tač. g, čl. 6 st. 5). -/
def Case.needsOpinion (s : Case) : Prop := s.injury ≠ .other

/-- The employer's steps: the day the form goes to the doctor, the day it goes to the inspector (where it must), the day it is delivered to the recipients. -/
structure Steps where
  toDoctor : Nat
  toInspector : Nat
  delivered : Nat
  deriving Repr

/-- The report delivered is the one the form prescribes: filled in after the employer learned of the injury, with the doctor's finding and, if `opinion`,
the inspector's opinion, entered in the order of rulebook čl. 6 st. 2 to 5. -/
def Complete (opinion : Prop) (s : Case) (c : Steps) : Prop :=
  s.learned ≤ c.toDoctor ∧ c.toDoctor + s.doctorDays ≤ c.delivered ∧
    (opinion → c.toDoctor + s.doctorDays ≤ c.toInspector ∧ c.toInspector + s.inspectorDays ≤ c.delivered)

/-- ZZNR čl. 62 st. 1 with st. 2 (quoted above). Conditions: an injury at the workplace, of which the employer learns on the day it happens or later.
Compliant: delivered within seven days of the injury, on the prescribed form with its content. `opinion s` says whether that content includes the opinion. -/
def report (opinion : Case → Prop) : Norm Case Steps :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti na radu",
        gazette := "Službene novine Federacije BiH 79/20", article := "čl. 62 st. 1" }
    enacted := 20201107
    scope := fun s => s.atWorkplace = true ∧ s.injured ≤ s.learned
    deontic := .duty fun s c => c.delivered ≤ s.injured + 7 ∧ Complete (opinion s) s c }

/-- The duty as the articles write it. -/
def duty : Norm Case Steps := report Case.needsOpinion

/-- In the cases of čl. 6 st. 5 no conduct complies exactly where the chain, run without any delay by the employer, ends after the seventh day. -/
theorem impossible_iff (s : Case) (hs : duty.scope s) (ho : s.needsOpinion) :
    ImpossibleDutyAt duty s ↔ s.injured + 7 < s.learned + s.doctorDays + s.inspectorDays := by
  constructor
  · intro ⟨_, h⟩
    apply Classical.byContradiction
    intro hn
    exact h ⟨s.learned, s.learned + s.doctorDays, s.learned + s.doctorDays + s.inspectorDays⟩
      ⟨Nat.le_of_not_lt hn, Nat.le_refl _, Nat.le_add_right _ _, fun _ => ⟨Nat.le_refl _, Nat.le_refl _⟩⟩
  · intro h
    refine ⟨Norm.applies_of_no_exceptions rfl hs, fun c hc => ?_⟩
    obtain ⟨h1, h2, _, h4⟩ := hc
    obtain ⟨h5, h6⟩ := h4 ho
    omega

/-- The witness in words: a worker falls from a scaffold on day 0 and dies the same day in hospital. The employer learns of it at once and sends the form to the
doctor, who keeps to the two days of čl. 6 st. 4. The inspector, who must first investigate, enters the opinion seven days after receiving the form. The report is
complete on day 9 at the earliest; the seven days ended on day 7. -/
theorem defect : ImpossibleDuty duty :=
  ⟨⟨.fatal, true, 0, 0, 2, 7⟩, (impossible_iff ⟨.fatal, true, 0, 0, 2, 7⟩ ⟨rfl, Nat.le_refl _⟩ (by simp [Case.needsOpinion])).2 (by decide)⟩

/-- Control: a quick inspector leaves the duty possible in the same case. -/
theorem possible_with_quick_opinion : ¬ ImpossibleDutyAt duty ⟨.fatal, true, 0, 0, 2, 3⟩ :=
  fun h => absurd ((impossible_iff ⟨.fatal, true, 0, 0, 2, 3⟩ ⟨rfl, Nat.le_refl _⟩ (by simp [Case.needsOpinion])).1 h) (by decide)

/-- Control, the reading not taken: were a report without the opinion enough, the duty could be met whenever the employer learns of the injury and the doctor
enters the finding in time, however long the inspector takes. -/
theorem meetable_without_opinion (s : Case) (h : s.learned + s.doctorDays ≤ s.injured + 7) :
    ¬ ImpossibleDutyAt (report fun _ => False) s :=
  fun hi => hi.2 ⟨s.learned, 0, s.learned + s.doctorDays⟩ ⟨h, Nat.le_refl _, Nat.le_refl _, fun hf => hf.elim⟩

end BihLaw.Findings.Bih2022
