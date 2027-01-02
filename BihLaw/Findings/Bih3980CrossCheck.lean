import BihLaw.Defeasible

/-!
# BIH-3980, blind cross-check (MH-3717)

Zakon o srednjem obrazovanju (Službeni glasnik Unsko-sanskog kantona 29/25): an employee who serves up to three months of
prison keeps a resting employment (čl. 137 st. 4, 5); the school must end the employment of staff finally convicted of an
offence of čl. 135 st. 5 (čl. 135 st. 7).
-/

namespace BihLaw.Findings.Bih3980CrossCheck

structure Case where
  /-- Still employed by the secondary school ('uposlenik'). -/
  employee : Bool
  /-- One of the persons of čl. 135 st. 1: 'Nosioci rukovodnih pozicija …, nastavno, stručno i drugo osoblje'. -/
  staff : Bool
  /-- The indictment was confirmed (čl. 135 st. 5). -/
  indictmentConfirmed : Bool
  /-- An offence under the criminal code of the Federation. -/
  federalOffence : Bool
  /-- The longest prison term, in days (a month as 30), that can be imposed for the offence. -/
  maxPrisonDays : Nat
  /-- An offence against marriage, family and youth, or a grave offence. -/
  namedOffence : Bool
  /-- A final judgment of conviction. -/
  finalConviction : Bool
  /-- The employee is serving a prison sentence. -/
  serving : Bool
  /-- Length of the sentence in days (a month as 30). -/
  sentenceDays : Nat

/-- When the school's decision ends the employment. -/
inductive Ending where
  | onConviction
  | afterServing
  | never
  deriving DecidableEq

structure Conduct where
  /-- A ruling that the rights rest (čl. 137 st. 5). -/
  restingRuling : Bool
  ending : Ending

def src (article : String) : Source where
  jurisdiction := .canton "Unsko-sanski"
  rank := .law
  act := "Zakon o srednjem obrazovanju"
  gazette := "Službeni glasnik Unsko-sanskog kantona 29/25"
  article := article

/-- čl. 137 st. 4: 'Uposlenicima koji izdržavaju kaznu zatvora do tri mjeseca, za vrijeme trajanja izdržavanja kazne
zatvora, prava iz radnog odnosa miruju.' St. 5: 'O mirovanju prava uposlenika iz stava (3) i (4) ovog člana donosi se
rješenje u roku od 15 dana …'. Rights that rest 'za vrijeme trajanja' of the sentence are not ended in that time. -/
def rest : Norm Case Conduct where
  source := src "čl. 137 st. 4"
  enacted := 20260101
  scope s := s.employee = true ∧ s.serving = true ∧ s.sentenceDays ≤ 90
  deontic := .duty fun _ c => c.restingRuling = true ∧ c.ending ≠ .onConviction

/-- čl. 135 st. 7: 'Licima iz stava (5) ovog člana kojima je izrečena osuđujuća pravosnažna presuda ili mjera zbog
počinjenog jednog ili više krivičnih djela iz stava (5) ovog člana škola je obavezna donijeti rješenje o prestanku radnog
odnosa …'. St. 5: a person of st. 1 against whom 'potvrđena optužnica za krivična djela za koja se odredbama važećeg
Krivičnog zakona Federacije Bosne i Hercegovine, a posebno za krivična djela protiv braka, porodice i mladeži te sve
vidove teških krivičnih djela, kao i djela za koje se može izreći kazna zatvora u trajanju od tri mjeseca i više', is
suspended 'do okončanja krivičnog postupka'. The suspension ends with the proceedings, so the decision of st. 7 is due
on the final conviction. -/
def terminate : Norm Case Conduct where
  source := src "čl. 135 st. 7"
  enacted := 20260101
  scope s := s.employee = true ∧ s.staff = true ∧ s.indictmentConfirmed = true ∧ s.federalOffence = true ∧
    (s.namedOffence = true ∨ 90 ≤ s.maxPrisonDays) ∧ s.finalConviction = true
  deontic := .duty fun _ c => c.ending = .onConviction

/-- A teacher, finally convicted of an offence punishable with up to one year and sentenced to exactly three months, who
has begun to serve the sentence before the school has ended the employment. Three months is within 'do tri mjeseca' and
within 'tri mjeseca i više', also if the latter meant the sentence imposed. -/
def witness : Case := ⟨true, true, true, true, 360, false, true, true, 90⟩

/-- Serving a short sentence for an offence outside the criminal code of the Federation: only čl. 137 st. 4. -/
def otherCode : Case := { witness with federalOffence := false }

/-- A conviction to a year of prison: only čl. 135 st. 7. -/
def longer : Case := { witness with sentenceDays := 360 }

theorem collide : Collide rest terminate witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ?_, Norm.applies_of_no_exceptions rfl ?_, ?_⟩
  · simp [rest, witness]
  · simp [terminate, witness]
  · intro c ⟨h, h'⟩
    exact h.2 h'

/-- Neither article is the special one: each covers cases the other does not. -/
theorem unsettled : ¬ Settled rest terminate ∧ ¬ Settled terminate rest := by
  refine unsettled_within_act_of_incomparable rfl ?_ ?_ (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · intro h
    have := h.1 otherCode (by simp [rest, otherCode, witness])
    simp [terminate, otherCode, witness] at this
  · intro h
    have := h.1 longer (by simp [terminate, longer, witness])
    simp [rest, longer, witness] at this

/-- While the witness serves the three months, the school must let the employment rest and must end it. -/
theorem conflict : GenuineConflict rest terminate := ⟨witness, collide, unsettled⟩

/-- The reading not taken: čl. 135 st. 7 sets no time limit, so the school may end the employment after the sentence. -/
def terminateAnyTime : Norm Case Conduct :=
  { terminate with deontic := .duty fun _ c => c.ending ≠ .never }

/-- Control: on that reading the school can let the rights rest and end the employment afterwards. -/
theorem no_conflict_if_termination_may_wait : ¬ GenuineConflict rest terminateAnyTime := by
  intro ⟨_, ⟨_, _, h⟩, _⟩
  exact h ⟨true, .afterServing⟩ ⟨⟨rfl, show Ending.afterServing ≠ .onConviction by decide⟩,
    show Ending.afterServing ≠ .never by decide⟩

/-- Control: once the school has ended the employment, čl. 137 st. 4 has no 'uposlenik' to govern. The collision needs an
employee whose employment has not yet been ended when the sentence begins. -/
theorem no_collision_if_already_ended (s : Case) (h : s.employee = false) : ¬ Collide rest terminate s := by
  intro hc
  have := hc.1.1.1
  rw [h] at this
  cases this

end BihLaw.Findings.Bih3980CrossCheck
