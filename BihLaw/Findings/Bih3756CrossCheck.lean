import BihLaw.Defeasible

/-!
# BIH-3756, second formalization (MH-2562)

Written from the claim and the articles alone. The criminal procedure law of Republika Srpska lets the prosecutor order
the seizure of a suspect's post when delay is dangerous; a judge decides on it afterwards (čl. 131 st. 4). The
Constitution lets a law provide for a departure from the freedom and secrecy of correspondence only on the basis of a
court decision (čl. 22 st. 2).

Readings the result rests on, each with a control below:
* a decision taken up to 48 hours after the seizure is not the decision on whose basis the letter was seized. If it
  were, the collision would remain wherever the judge refuses to confirm (`conflict_if_confirmation_counts`);
* taking a letter out of the post is already a departure from the *freedom* of correspondence, also unopened
  (`no_collision_if_only_opening_counts`);
* čl. 49 st. 5 and 6 (exercise in line with čl. 8 to 11 of the European Convention) does not take away what čl. 22 gives
  beyond the Convention (`no_genuine_conflict_if_convention_suffices`).

The norms are of different rank, so dates decide nothing and `enacted` is left out.
-/

namespace BihLaw.Findings.Bih3756CrossCheck

/-- Post that may be seized in criminal proceedings. -/
structure Situation where
  /-- 'упућене осумњиченом, односно оптуженом или које он одашиље' (čl. 131 st. 1) -/
  toOrFromSuspect : Bool
  /-- 'које се налазе код предузећа и лица која врше послове поште и телекомуникација' (čl. 131 st. 1) -/
  heldByPost : Bool
  /-- 'размијењене између осумњиченог, односно оптуженог и његовог браниоца' (čl. 131 st. 6) -/
  exchangedWithCounsel : Bool
  deriving Repr, DecidableEq

/-- What is done with the post. -/
structure Conduct where
  seized : Bool
  orderedByProsecutor : Bool
  /-- A court decision existed when the post was seized. -/
  priorCourtDecision : Bool
  /-- The judge confirmed the prosecutor's order afterwards, within 48 hours. -/
  confirmedLater : Bool
  /-- The post was opened before any court decision. -/
  openedBeforeCourt : Bool
  deriving Repr, DecidableEq

def lawSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Закон о кривичном поступку Републике Српске"
    gazette := "Službeni glasnik Republike Srpske 53/12, 91/17, 66/18, 15/21"
    article := article }

def constitutionSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .constitution, act := "Ustav Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 21/92 – prečišćeni tekst, 28/94, 8/96, 13/96, 15/96, 16/96, 21/96, 21/02, 26/02, 30/02, 31/02, 69/02, 31/03, 98/03, 115/05, 117/05"
    article := article }

/-- Čl. 131 st. 4: 'ако постоји опасност од одгађања'. -/
def dangerOfDelay : OpenTerm Situation :=
  { term := "опасност од одгађања", source := lawSource "čl. 131 st. 4"
    decidedBy := "the prosecutor, then the preliminary procedure judge who decides on confirming the order"
    why := "The law gives no measure of the danger; it depends on the circumstances of the case." }

/-- Čl. 131 st. 2: the ground for any seizure of post, also the prosecutor's. -/
def evidenceExpected : OpenTerm Situation :=
  { term := "постоје околности због којих се са основом може очекивати да ће ове пошиљке послужити као доказ у поступку"
    source := lawSource "čl. 131 st. 2"
    decidedBy := "the prosecutor, then the preliminary procedure judge who decides on confirming the order"
    why := "Whether an expectation is well founded is a judgment on the circumstances of the case." }

/-- Čl. 131 st. 4: "Наредбу за привремено одузимање пошиљки може издати и тужилац, ако постоји опасност од одгађања, с
тим да о њеном потврђивању одлучује судија за претходни поступак у року од 48 часова од привременог одузимања пошиљки."
The post is that of st. 1 and the ground that of st. 2. St. 6 takes out post exchanged with counsel. The seizure comes
before the judge's decision, and st. 5 says only that post under an unconfirmed order is no evidence, so the permission
covers the seizure whether or not it is confirmed. Opening (st. 9) is left out of what is allowed, which only narrows
the permission. -/
def prosecutorMayOrder : Norm Situation Conduct :=
  { source := lawSource "čl. 131 st. 4"
    scope := fun s => s.toOrFromSuspect = true ∧ s.heldByPost = true ∧ evidenceExpected.Holds s ∧ dangerOfDelay.Holds s
    exceptions := [{ source := lawSource "čl. 131 st. 6", holds := fun s => s.exchangedWithCounsel = true }]
    deontic := .permission fun _ c =>
      c.seized = true ∧ c.orderedByProsecutor = true ∧ c.priorCourtDecision = false ∧ c.openedBeforeCourt = false }

/-- Čl. 22 st. 1: "Sloboda i tajnost dopisivanja i drugih oblika opštenja su nepovredivi."; st. 2: "Zakonom se može
propisati da se samo na osnovu odluke suda može odstupiti od načela nepovredivosti slobode i tajnosti dopisivanja i
drugih oblika opštenja, ako je to neophodno radi provođenja krivičnog postupka ili radi bezbjednosti Republike." It
protects all correspondence, so no condition is added. Of the two conditions of a departure only the court decision is
encoded: the necessity would only make the duty stricter. No exception for urgency is written here, unlike čl. 15 st. 4
and čl. 24 st. 3 of the same Constitution. -/
def onlyOnCourtDecision : Norm Situation Conduct :=
  { source := constitutionSource "čl. 22 st. 1, 2"
    scope := fun _ => True
    deontic := .duty fun _ c => c.seized = true ∨ c.openedBeforeCourt = true → c.priorCourtDecision = true }

/-- A letter from an accomplice to the suspect lies at the post office and is about to be delivered. -/
def witness : Situation := { toOrFromSuspect := true, heldByPost := true, exchangedWithCounsel := false }

/-- The prosecutor orders the seizure; the judge later refuses to confirm it. -/
def seizedThenRefused : Conduct :=
  { seized := true, orderedByProsecutor := true, priorCourtDecision := false, confirmedLater := false
    openedBeforeCourt := false }

theorem permission_applies (h : Determined [evidenceExpected, dangerOfDelay] witness) :
    prosecutorMayOrder.applies witness := by
  refine ⟨⟨rfl, rfl, h _ (by simp), h _ (by simp)⟩, ?_⟩
  intro e he hh
  simp [prosecutorMayOrder] at he
  subst he
  exact absurd hh (by decide)

theorem duty_applies (s : Situation) : onlyOnCourtDecision.applies s := Norm.applies_of_no_exceptions rfl trivial

/-- **BIH-3756.** A letter to the suspect is at the post office, it can be expected to serve as evidence, and waiting for
the judge is dangerous. The law lets the prosecutor have it seized; the Constitution asks for a court decision on whose
basis that is done. The law ranks below the Constitution, which decides which norm to apply and does not settle. -/
theorem conflict (h : Determined [evidenceExpected, dangerOfDelay] witness) :
    GenuineConflict prosecutorMayOrder onlyOnCourtDecision :=
  ⟨witness, ⟨permission_applies h, duty_applies _, seizedThenRefused, ⟨rfl, rfl, rfl, rfl⟩,
      fun hd => absurd (hd (Or.inl rfl)) (by decide)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The Constitution is the norm to apply. -/
theorem constitution_prevails (h : Determined [evidenceExpected, dangerOfDelay] witness) :
    Prevails onlyOnCourtDecision prosecutorMayOrder witness :=
  (superior_beats_posterior (a := onlyOnCourtDecision) (b := prosecutorMayOrder) rfl (by decide) (fun h => h) (fun h => h) (duty_applies _) (permission_applies h)).2

/-- Other reading: a confirmation given afterwards is also a court decision in the sense of čl. 22 st. 2. -/
def laterConfirmationCounts : Norm Situation Conduct :=
  { onlyOnCourtDecision with
    deontic := .duty fun _ c => c.seized = true → c.priorCourtDecision = true ∨ c.confirmedLater = true }

/-- On that reading the norms still collide: the seizure the judge refuses to confirm has already taken place. -/
theorem conflict_if_confirmation_counts (h : Determined [evidenceExpected, dangerOfDelay] witness) :
    GenuineConflict prosecutorMayOrder laterConfirmationCounts :=
  ⟨witness, ⟨permission_applies h, Norm.applies_of_no_exceptions rfl trivial, seizedThenRefused, ⟨rfl, rfl, rfl, rfl⟩,
      fun hd => absurd (hd rfl) (by decide)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Other reading: only opening the letter departs from čl. 22. -/
def onlyOpeningCounts : Norm Situation Conduct :=
  { onlyOnCourtDecision with deontic := .duty fun _ c => c.openedBeforeCourt = true → c.priorCourtDecision = true }

/-- Control: then the seizure alone collides with nothing. -/
theorem no_collision_if_only_opening_counts : ¬ GenuineConflict prosecutorMayOrder onlyOpeningCounts := by
  intro ⟨_, hc, _⟩
  obtain ⟨c, hp, hn⟩ := hc.2.2
  apply hn
  intro ho
  have h' : c.openedBeforeCourt = false := hp.2.2.2
  rw [ho] at h'; cases h'

/-- Control: if a measure that meets čl. 8 st. 2 of the Convention (`ok`) were by čl. 49 st. 5 and 6 outside čl. 22 st. 2,
nothing would collide where it does. -/
theorem no_genuine_conflict_if_convention_suffices (ok : Situation → Prop) (s : Situation) (h : ok s) :
    ¬ GenuineConflictAt prosecutorMayOrder
      { onlyOnCourtDecision with exceptions := [{ source := constitutionSource "čl. 49 st. 5, 6", holds := ok }] } s :=
  not_genuine_of_defeated (Or.inr ⟨_, List.Mem.head _, h⟩)

/-- Control: post exchanged with counsel is outside the permission. -/
theorem no_conflict_for_counsel (s : Situation) (h : s.exchangedWithCounsel = true) :
    ¬ GenuineConflictAt prosecutorMayOrder onlyOnCourtDecision s :=
  not_genuine_of_defeated (Or.inl ⟨_, List.Mem.head _, h⟩)

end BihLaw.Findings.Bih3756CrossCheck
