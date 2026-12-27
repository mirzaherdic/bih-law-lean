import BihLaw.Defeasible

/-!
# BIH-3297, cross-check (MH-2424): two articles of one law on the rest of a union officer's employment

Second, independent formalization, written from the claim and the articles in `corpus/` only.

Zakon o radu of Zapadnohercegovački kanton:

* čl. 164 st. 1: "Radniku izabranom na profesionalnu funkciju u sindikatu, prava i obveze iz radnog odnosa, na njegov zahtjev, miruju, a najdulje
  četiri godine od dana izbora, odnosno imenovanja."
* čl. 165 st. 1: "Radniku izabranom, odnosno imenovanom na neku od javnih dužnosti, u tijela … i radniku izabranom na profesionalnu funkciju u
  sindikatu, prava i obveze iz radnog odnosa, na njegov zahtjev, miruju, a najduže na razdoblje koliko traje obavljanje te funkcije, od dana
  izbora odnosno imenovanja."

**Lex specialis does not decide.** Čl. 165 st. 1 names two groups joined by 'i': holders of a public office, and workers elected to a professional
union office. The second is, word for word, the whole group of čl. 164. The norm compared here is that second rule (`unionLimb`), whose conditions
equal those of čl. 164 (`same_scope`). Taking the paragraph as one norm would make čl. 164 look narrower (`narrower_than_the_whole_paragraph`) only
because the paragraph also deals with other people; to let čl. 164 prevail for that reason would leave the words 'i radniku izabranom na
profesionalnu funkciju u sindikatu' without any effect. *Lex posterior* does not order provisions of one act; neither article refers to the other.

**Not two ceilings.** 'Na njegov zahtjev, miruju': within the limit the rest follows from the request, and the employer has no choice.
A request for the whole office is met in full (čl. 165) or cut at four years (čl. 164).

**One term.** Čl. 164 counts from 'dana izbora', so a second election may start a new count. The witness has one term of five years.

Čl. 1 ('ako drugim zakonom … nije drukčije određeno') is about other laws: an exception to both norms alike.
-/

namespace BihLaw.Findings.Bih3297CrossCheck

inductive Office where
  /-- 'profesionalnu funkciju u sindikatu' -/
  | union
  /-- 'neku od javnih dužnosti' -/
  | publicOffice
  deriving Repr, DecidableEq

/-- One worker in the canton, one uninterrupted term of office. -/
structure Situation where
  /-- employed under a contract of employment (čl. 6) -/
  worker : Bool
  office : Office
  /-- elected (for a public office: or appointed) -/
  elected : Bool
  /-- 'na njegov zahtjev' -/
  requested : Bool
  /-- the months, from the day of election, for which the worker asks -/
  requestedMonths : Nat
  /-- the months the office lasts, from the day of election -/
  officeMonths : Nat
  /-- another law or a treaty in force has its own rule (čl. 1) -/
  otherLawOtherwise : Bool
  deriving Repr

def law (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o radu"
    gazette := "Narodne novine Županije Zapadnohercegovačke 11/17, 23/25", article }

def otherLaw : Exception Situation :=
  { source := law "čl. 1", holds := fun s => s.otherLawOtherwise = true }

/-- Čl. 164 st. 1. Conduct: the months for which the employer treats the rights and duties as resting: as long as asked, within the office
('nakon završenog mandata', st. 2) and four years. -/
def fourYears : Norm Situation Nat :=
  { source := law "čl. 164 st. 1"
    scope := fun s => s.worker = true ∧ s.office = .union ∧ s.elected = true ∧ s.requested = true
    exceptions := [otherLaw]
    deontic := .duty fun s c => c = min (min s.requestedMonths s.officeMonths) 48 }

/-- Čl. 165 st. 1, its rule for the 'radniku izabranom na profesionalnu funkciju u sindikatu': as long as asked, within the time of the office. -/
def unionLimb : Norm Situation Nat :=
  { source := law "čl. 165 st. 1"
    scope := fun s => s.worker = true ∧ s.office = .union ∧ s.elected = true ∧ s.requested = true
    exceptions := [otherLaw]
    deontic := .duty fun s c => c = min s.requestedMonths s.officeMonths }

/-- Čl. 165 st. 1 with both of its groups in one norm; only for the remark on *lex specialis*. -/
def wholeParagraph : Norm Situation Nat :=
  { unionLimb with scope := fun s => s.worker = true ∧ s.elected = true ∧ s.requested = true }

theorem same_scope (s : Situation) : fourYears.scope s ↔ unionLimb.scope s := Iff.rfl

/-- A worker elected to a professional union office for five years, who asks for the rest for the whole term. -/
def witness : Situation :=
  { worker := true, office := .union, elected := true, requested := true
    requestedMonths := 60, officeMonths := 60, otherLawOtherwise := false }

theorem collide : Collide fourYears unionLimb witness := by
  refine ⟨⟨⟨rfl, rfl, rfl, rfl⟩, ?_⟩, ⟨⟨rfl, rfl, rfl, rfl⟩, ?_⟩, ?_⟩
  · simp [fourYears, otherLaw, witness]
  · simp [unionLimb, otherLaw, witness]
  · intro c h
    exact absurd (h.1.symm.trans h.2) (by decide)

/-- **The conflict.** In the fifth year of the term the employment of the witness still rests under čl. 165 and no longer rests under čl. 164. Both
articles name exactly this worker, and nothing in the law orders them. -/
theorem conflict : GenuineConflict fourYears unionLimb :=
  ⟨witness, collide, unsettled_within_act rfl rfl same_scope (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The remark above: against the paragraph as one norm, čl. 164 is the narrower one, for the holders of a public office alone. -/
theorem narrower_than_the_whole_paragraph : MoreSpecific fourYears wholeParagraph :=
  ⟨fun _ h => ⟨h.1, h.2.2.1, h.2.2.2⟩, { witness with office := .publicOffice }, ⟨rfl, rfl, rfl⟩,
    fun h => Office.noConfusion h.2.1⟩

/-- Control: an office or a request of four years or less meets both articles. -/
theorem no_collision_within_four_years (s : Situation) (h : min s.requestedMonths s.officeMonths ≤ 48) :
    ¬ Collide fourYears unionLimb s :=
  fun hc => hc.2.2 (min s.requestedMonths s.officeMonths) ⟨(Nat.min_eq_left h).symm, rfl⟩

end BihLaw.Findings.Bih3297CrossCheck
