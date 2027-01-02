import BihLaw.Defects

/-!
# BIH-2720: a worker with secondary education on a post that needs a degree of 240 ECTS must enrol in and complete the schooling within two years at most (čl. 99 st. 2)

Formalized in MH-3069. FBiH Pravilnik o minimalnim standardima za pružanje usluga socijalnog zbrinjavanja i socijalne podrške u ustanovama socijalne zaštite Federacije Bosne i Hercegovine, Službene novine
Federacije BiH 96/23; state Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini, Službeni glasnik BiH 59/07, 59/09.

**The text.**
* Rulebook čl. 99 st. 1: workers found who on the day of entry into force 'ne budu ispunjavali uslove utvrđene odredbama ovoga Pravilnika za poslove koje obavljaju' are offered other work, 'ukoliko takvih poslova ima'.
* Čl. 99 st. 2: 'Ukoliko nema poslova na koje se može izvršiti raspoređivanje …, zatečeni radnici će nastaviti obavljati poslove koje su obavljali do početka primjene ovoga Pravilnika s obavezom da u roku ne dužem
  od dvije godine upišu i uspješno završe adekvatan program školovanja ili doškolavanja, odnosno prekvalifikacije ili dokvalifikacije.'
* Čl. 69 tač. a: 'socijalni radnik koji mora posjedovati visoku stručnu spremu - VII stepen stručne spreme, odnosno visoko obrazovanje prvog ciklusa (koji se vrednuje s 240 ECTS bodova) ili drugog ili trećeg ciklusa'.
* Framework law čl. 5 st. 1: the first cycle leads to a degree 'stečenog nakon najmanje tri i najviše četiri godine redovnog studija nakon sticanja svjedočanstva o završenoj srednjoj školi, koji se vrednuje sa najmanje
  180 odnosno 240 ECTS bodova'; st. 2: 'Jedan semestar studija nosi 30 ECTS bodova u svakom ciklusu.'

**Modelling choices.**
* Three years for 180 and four for 240 ECTS, at 30 a semester, make a semester six months: 5 ECTS for each month of study. So 240 ECTS take 48 months. Čl. 5 st. 2 holds for every study, also one 'vanredno' (čl. 9).
* **'Adekvatan program' is one that gives the qualification the post asks for.** An inference: čl. 99 is on workers 'koji ne ispunjavaju propisane uslove', and its st. 5 calls the aim 'uspješno usklađivanje s uslovima utvrđenim
  ovim Pravilnikom'. If any shorter course would do, the duty can be met: `possible_if_any_programme`.
* The second and third cycle and the old VII degree do not come sooner: a cycle follows the first (čl. 5 st. 1), and the old studies take no new students (čl. 58, 59).
* The two years have no stated first day; whichever it is, both enrolment and completion fall inside them. Čl. 99 st. 5 leaves the time limits to a contract, within those of st. 2.
* The result does not rest on the semester count: with the floor of three years for any first cycle it is the same (`defect_by_three_year_floor`).
-/

namespace BihLaw.Findings.Bih2720

open BihLaw

/-- A worker found on the post when the rulebook entered into force. -/
structure Worker where
  /-- on that day the worker already did this work -/
  found : Bool
  /-- there is other work in the institution for which the worker meets the conditions (čl. 99 st. 1) -/
  otherPost : Bool
  /-- ECTS credits the worker has -/
  credits : Nat
  /-- ECTS credits of the degree the post asks for -/
  required : Nat
  deriving DecidableEq, Repr

/-- A programme: months from the start of the two years to enrolment and to completion, and the credits it gives. -/
structure Programme where
  enrolled : Nat
  completed : Nat
  gained : Nat
  deriving Repr

def bylaw : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Pravilnik o minimalnim standardima za pružanje usluga socijalnog zbrinjavanja i socijalne podrške u ustanovama socijalne zaštite Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 96/23", article := "čl. 99 st. 2" }

/-- 'u roku ne dužem od dvije godine upišu i uspješno završe' -/
def WithinTwoYears (p : Programme) : Prop := p.enrolled ≤ p.completed ∧ p.completed ≤ 24

/-- Framework law čl. 5 st. 1 and 2: 30 ECTS a semester of six months. -/
def LawfulPace (p : Programme) : Prop := p.gained ≤ 5 * (p.completed - p.enrolled)

/-- The programme gives the credits the worker lacks for the post. -/
def Qualifies (s : Worker) (p : Programme) : Prop := s.required ≤ s.credits + p.gained

/-- Conditions of čl. 99 st. 1 and 2: found on the post, below its conditions, no other post. -/
def Scope (s : Worker) : Prop := s.found = true ∧ s.otherPost = false ∧ s.credits < s.required

/-- Čl. 99 st. 2 (quoted above). Compliant: an adequate programme, enrolled in and completed within two years, at the pace the framework law sets. -/
def schooling : Norm Worker Programme :=
  { source := bylaw, enacted := 20231214, scope := Scope
    deontic := .duty fun s p => WithinTwoYears p ∧ LawfulPace p ∧ Qualifies s p }

/-- A worker with secondary education who does the work of a social worker (čl. 69 tač. a), with no other post to go to. -/
def worker : Worker := { found := true, otherPost := false, credits := 0, required := 240 }

theorem worker_governed : Scope worker := ⟨rfl, rfl, by decide⟩

/-- **BIH-2720.** The worker owes the schooling and needs 240 ECTS. Two years hold at most 120. -/
theorem defect : ImpossibleDuty schooling := by
  refine ⟨worker, Norm.applies_of_no_exceptions rfl worker_governed, fun p hp => ?_⟩
  obtain ⟨⟨_, h2⟩, h3, h4⟩ := hp
  have h3 : p.gained ≤ 5 * (p.completed - p.enrolled) := h3
  have h4 : 240 ≤ 0 + p.gained := h4
  omega

/-- The same duty with only the floor of čl. 5 st. 1: whoever starts from secondary school gets a first cycle degree after three years of study at the least. -/
def schoolingByFloor : Norm Worker Programme :=
  { schooling with deontic := .duty fun s p => WithinTwoYears p ∧ (s.credits = 0 → p.enrolled + 36 ≤ p.completed) ∧ Qualifies s p }

theorem defect_by_three_year_floor : ImpossibleDuty schoolingByFloor := by
  refine ⟨worker, Norm.applies_of_no_exceptions rfl worker_governed, fun p hp => ?_⟩
  obtain ⟨⟨_, h2⟩, h3, _⟩ := hp
  have h3 : p.enrolled + 36 ≤ p.completed := h3 rfl
  omega

/-- Control: who lacks 120 ECTS or less can comply, so the duty is not impossible for every worker. -/
theorem possible_with_half_the_credits (s : Worker) (h : s.required ≤ s.credits + 120) :
    ∃ p, WithinTwoYears p ∧ LawfulPace p ∧ Qualifies s p :=
  ⟨⟨0, 24, 120⟩, ⟨by decide, by decide⟩, by show 120 ≤ 5 * (24 - 0); decide, h⟩

/-- 'Adekvatan program' read as any suitable course, whether or not it gives the qualification. -/
def anyProgramme : Norm Worker Programme :=
  { schooling with deontic := .duty fun _ p => WithinTwoYears p ∧ LawfulPace p }

/-- Control: then every worker can comply. -/
theorem possible_if_any_programme : ¬ ImpossibleDuty anyProgramme :=
  not_impossibleDuty_of_meetable (n := anyProgramme) rfl fun _ _ => ⟨⟨0, 24, 60⟩, ⟨by decide, by decide⟩, by show 60 ≤ 5 * (24 - 0); decide⟩

end BihLaw.Findings.Bih2720
