import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Temporal
import BihLaw.Patterns.Numeric

/-!
# BIH-2489 (rejected): severance at exactly five and ten years of insurance service (state Zakon o državnoj službi čl. 65 st. 2), a table that no longer meets such a case

Zakon o državnoj službi u institucijama Bosne i Hercegovine (Službeni glasnik BiH 12/02, 19/02 to 18/24; an unofficial consolidation to
93/17, with 18/24 applied in `corpus/`). Formalized in MH-1858.

* Čl. 64 st. 1: 'Zakonski status radnika u postojećim institucijama ostaje isti danom stupanja na snagu ovog zakona, sve dok Agencija za
  njihova radna mjesta ne obavi kompletan postupak revizije u skladu s ovim članom.' St. 2 and 5: whose employment ends in the revision.
* Čl. 65 st. 1: 'Radnik, kojem u smislu člana 64. ovog zakona prestane radni odnos, ima pravo na otpremninu u visini prosječne mjesečne
  plaće isplaćene u instituciji u mjesecu koji je prethodio mjesecu u kojem stupi na snagu ovaj zakon.'
* Čl. 65 st. 2: 'Otpremnina iz stava 1. ovog člana isplaćuje se radniku za ukupan radni staž osiguranja, a utvrđuje se tako da se prosječna
  plaća … pomnoži s koeficijentom, i to za: … a) do 5 godina 1,33 b) od 5 do 10 godina 2,00 c) od 10 do 20 godina 2,66 d) preko 20 godina 3,00'.

**Does it still govern a case?** The text is in force and sets no last day for the revision. But it covers only the workers the law found in
the institutions on 2 August 2002 (19/02 published on 25 July 2002, čl. 70), and the service counted is the whole of it, up to the end of
the employment. A worker employed since that day has at least as much service as has passed since. So nobody whose employment ended from
2 September 2007 on had five years, and nobody from 2 September 2012 on had ten (`not_genuine_five_since`, `not_genuine_since`). Any
case left today is under row d. The collision was real in the first years (`genuine_before`, `genuine_before_at_ten`).

**What this rests on.** Čl. 64 st. 1 read as the workers in employment on that day (čl. 65 st. 1 fixes the salary of the month before it), and
insurance through the whole employment. Unpaid leave (čl. 47) may leave months out: `uninsured`. A collision today would need more
than eleven years of it (`collision_needs_gap`).

Modelling choices as in BIH-1308: whole months of service; coefficients in hundredths; 'do' and 'od' include the end point.
-/

namespace BihLaw.Findings.Bih2489

open BihLaw BihLaw.Patterns

/-- 19/02: published on 25 July 2002, in force on the eighth day (čl. 70). -/
def inForce : Date := (⟨2002, 7, 25⟩ : Date).addDays 8
theorem inForce_eq : inForce = ⟨2002, 8, 2⟩ := by decide +kernel

/-- Full months from 2 August 2002 to `d`. -/
def monthsSince (d : Date) : Nat := (12 * d.year + d.month) - (12 * 2002 + 8) - (if d.day < 2 then 1 else 0)

/-- A worker the law found in an institution on 2 August 2002 (čl. 64 st. 1), whose severance is being fixed. -/
structure Worker where
  /-- the employment ended 'u smislu člana 64.' (čl. 65 st. 1) -/
  endedInRevision : Bool
  /-- the day the employment ended -/
  ended : Date
  /-- full months of insurance service in all ('ukupan radni staž osiguranja') -/
  service : Qty .month
  /-- months of the employment since 2 August 2002 without insurance -/
  uninsured : Nat
  ended_valid : ended.Valid
  /-- in employment from 2 August 2002 to the end -/
  employed_throughout : monthsSince ended ≤ service.val + uninsured

/-- `n` years, in months. -/
def years (n : Nat) : Qty .month := ⟨12 * n⟩

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državnoj službi u institucijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 12/02, 19/02, 8/03, 35/03, 4/04, 17/04, 26/04, 37/04, 48/05, 2/06, 32/07, 43/09, 8/10, 40/12, 93/17, 18/24",
    article }

/-- A row of the table of čl. 65 st. 2.

Conditions encoded: the employment ended in the revision of čl. 64; the length of insurance service. Compliant: the severance is fixed with
the coefficient of the row. -/
def row (item : String) (band : Band .month) (coefficient : Nat) : Norm Worker Nat :=
  { source := src ("čl. 65 st. 2 tač. " ++ item)
    enacted := 20020802
    scope := fun s => s.endedInRevision = true ∧ band.Contains s.service
    deontic := .duty fun _ c => c = coefficient }

/-- "do 5 godina 1,33". -/
def upToFive : Norm Worker Nat := row "a" { lower := .none, upper := .atMost (years 5) } 133
/-- "od 5 do 10 godina 2,00". -/
def fiveToTen : Norm Worker Nat := row "b" { lower := .atLeast (years 5), upper := .atMost (years 10) } 200
/-- "od 10 do 20 godina 2,66". -/
def tenToTwenty : Norm Worker Nat := row "c" { lower := .atLeast (years 10), upper := .atMost (years 20) } 266

theorem months_after_ten {d : Date} (hv : d.Valid) (h : (⟨2012, 9, 2⟩ : Date) ≤ d) : 121 ≤ monthsSince d := by
  obtain ⟨_, _, _, _⟩ := hv
  have := Date.daysIn_le d.year d.month
  simp only [Date.le_def, Date.key] at h
  unfold monthsSince
  split <;> omega

theorem months_after_five {d : Date} (hv : d.Valid) (h : (⟨2007, 9, 2⟩ : Date) ≤ d) : 61 ≤ monthsSince d := by
  obtain ⟨_, _, _, _⟩ := hv
  have := Date.daysIn_le d.year d.month
  simp only [Date.le_def, Date.key] at h
  unfold monthsSince
  split <;> omega

/-- Row a) has not applied to a worker insured throughout since 2 September 2007, so it collides with nothing. -/
theorem not_genuine_five_since (s : Worker) (hu : s.uninsured = 0) (h : (⟨2007, 9, 2⟩ : Date) ≤ s.ended) :
    ¬ GenuineConflictAt upToFive fiveToTen s := by
  intro hg
  have h1 : s.service.val ≤ 12 * 5 := hg.1.1.1.2.2
  have h2 := months_after_five s.ended_valid h
  have h3 := s.employed_throughout
  omega

/-- The rejection: since 2 September 2012 neither pair of rows collides for a worker insured throughout; such a worker has more than ten
years of service. -/
theorem not_genuine_since (s : Worker) (hu : s.uninsured = 0) (h : (⟨2012, 9, 2⟩ : Date) ≤ s.ended) :
    ¬ GenuineConflictAt upToFive fiveToTen s ∧ ¬ GenuineConflictAt fiveToTen tenToTwenty s := by
  have h2 := months_after_ten s.ended_valid h
  have h3 := s.employed_throughout
  constructor <;> intro hg
  · have h1 : s.service.val ≤ 12 * 5 := hg.1.1.1.2.2
    omega
  · have h1 : s.service.val ≤ 12 * 10 := hg.1.1.1.2.2
    omega

/-- For an employment that ended since 18/24 came into force (23 March 2024), either collision needs more than eleven years without
insurance during the employment. -/
theorem collision_needs_gap (s : Worker) (h : (⟨2024, 3, 23⟩ : Date) ≤ s.ended)
    (hc : Collide upToFive fiveToTen s ∨ Collide fiveToTen tenToTwenty s) : 12 * 11 < s.uninsured := by
  have h3 := s.employed_throughout
  have hs : s.service.val ≤ 12 * 10 := by
    rcases hc with hc | hc
    · have h1 : s.service.val ≤ 12 * 5 := hc.1.1.2.2
      omega
    · exact hc.1.1.2.2
  have hm : 259 ≤ monthsSince s.ended := by
    obtain ⟨_, _, _, _⟩ := s.ended_valid
    have := Date.daysIn_le s.ended.year s.ended.month
    simp only [Date.le_def, Date.key] at h
    unfold monthsSince
    split <;> omega
  omega

/-- A worker whose employment ended in the revision on 1 June 2004, 21 full months after 2 August 2002, with `n` years of service. -/
def in2004 (n : Nat) (h : 21 ≤ 12 * n) : Worker :=
  { endedInRevision := true, ended := ⟨2004, 6, 1⟩, service := years n, uninsured := 0, ended_valid := by decide,
    employed_throughout := h }

/-- What the rejection rests on: in the first years the collision at exactly five years was genuine. -/
theorem genuine_before : GenuineConflict upToFive fiveToTen :=
  genuine_of_one_act (s := in2004 5 (by decide))
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, trivial, by decide⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, by decide⟩,
      fun _ h => absurd (h.1.symm.trans h.2) (by decide)⟩ rfl
    (t₁ := in2004 4 (by decide)) (t₂ := in2004 6 (by decide))
    ⟨rfl, trivial, by decide⟩ (fun h => absurd h.2.1 (by decide))
    ⟨rfl, by decide, by decide⟩ (fun h => absurd h.2.2 (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The same at exactly ten years. -/
theorem genuine_before_at_ten : GenuineConflict fiveToTen tenToTwenty :=
  genuine_of_one_act (s := in2004 10 (by decide))
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, by decide⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, by decide⟩,
      fun _ h => absurd (h.1.symm.trans h.2) (by decide)⟩ rfl
    (t₁ := in2004 6 (by decide)) (t₂ := in2004 15 (by decide))
    ⟨rfl, by decide, by decide⟩ (fun h => absurd h.2.1 (by decide))
    ⟨rfl, by decide, by decide⟩ (fun h => absurd h.2.2 (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih2489
