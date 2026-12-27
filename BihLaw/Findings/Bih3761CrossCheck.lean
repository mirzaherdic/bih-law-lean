import BihLaw.Defeasible

/-!
# BIH-3761, cross-check (MH-2563)

Written without sight of the first module. RS code of criminal procedure čl. 383a st. 2 (with čl. 20 b, 382, 383 and
383b) against the Constitution of Republika Srpska čl. 18 st. 3 and 4: the main hearing on compulsory psychiatric
treatment when the accused is too ill to attend.

Changed after the comparison: as first committed, 'nije dostupan sudu' (čl. 18 st. 4) was a plain fact of the situation,
false in the witness, so `conflict` had no hypothesis. That hid a question the texts leave open. It is now an open term,
as in the first module; everything else is as written blind.
-/

namespace BihLaw.Findings.Bih3761CrossCheck

open BihLaw

/-- The code of criminal procedure (53/12 with 91/17, 66/18 and 15/21 applied). -/
def zkp (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Закон о кривичном поступку Републике Српске",
    gazette := "Službeni glasnik Republike Srpske 53/12, 91/17, 66/18, 15/21", article }

/-- The Constitution of Republika Srpska. -/
def ustav (article : String) : Source :=
  { jurisdiction := .rs, rank := .constitution, act := "Ustav Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 21/92 – prečišćeni tekst, 28/94, 8/96, 13/96, 15/96, 16/96, 21/96, 21/02, 26/02, 30/02, 31/02, 69/02, 31/03, 98/03, 115/05, 117/05",
    article }

/-- Criminal proceedings against one person, at the point where the main hearing is to be held. -/
structure Situation where
  /-- 'лице за које је поводом приједлога за изрицање мјере безбједности обавезног психијатријског лијечења одређен
  главни претрес' (čl. 20 b): a main hearing on the prosecutor's proposal is ordered. -/
  hearingOnTreatmentProposal : Bool
  /-- One or more counts of an indictment against them are confirmed (čl. 20 b, the other accused). -/
  indictmentConfirmed : Bool
  /-- 'његово стање такво да може присуствовати главном претресу' (čl. 383a st. 2). -/
  ableToAttend : Bool
  /-- The mental illness that makes them unfit set in after the offence (čl. 382 st. 1). -/
  illnessAfterOffence : Bool
  /-- The court knows where they are and can reach them. -/
  withinReach : Bool

/-- What the court does. -/
structure Conduct where
  /-- It calls the accused to the main hearing. -/
  callsAccused : Bool
  /-- It holds the main hearing and decides on the act and the measure. -/
  triesCase : Bool
  /-- The accused is present. -/
  accusedPresent : Bool

/-- The accused person of čl. 20 b, in both its cases. -/
def Accused (s : Situation) : Prop :=
  s.hearingOnTreatmentProposal = true ∨ s.indictmentConfirmed = true

/-- Čl. 382 st. 1: when the illness came after the offence and the accused cannot take part, the court 'ће … прекинути
поступак'. No main hearing is then held. -/
def interruption : Exception Situation :=
  { source := zkp "čl. 382 st. 1"
    holds := fun s => s.illnessAfterOffence = true ∧ s.ableToAttend = false }

/-- Čl. 383a st. 2: 'Оптужени ће бити позван ако је његово стање такво да може присуствовати главном претресу. … а
оптужени ће бити саслушан ако то његово стање дозвољава.' If the condition is not met, the court need not call or hear
them, and by čl. 383 st. 6 and 383b st. 1 it decides after the main hearing: it may try the case without them. The
permission is read from the condition, as the article has no other sense for an accused who cannot attend. -/
def hearingWithoutAccused : Norm Situation Conduct :=
  { source := zkp "čl. 383a st. 2"
    scope := fun s => s.hearingOnTreatmentProposal = true ∧ s.ableToAttend = false
    exceptions := [interruption]
    deontic := .permission fun _ c =>
      c.callsAccused = false ∧ c.triesCase = true ∧ c.accusedPresent = false }

/-- 'nije dostupan sudu' (Ustav čl. 18 st. 4). -/
def notAvailable : OpenTerm Situation :=
  { term := "nije dostupan sudu"
    source := ustav "čl. 18 st. 4"
    decidedBy := "the court holding the main hearing, and the Constitutional Court of Republika Srpska"
    why := "the texts do not say whether a person the court can reach but who is too ill to attend is available to it" }

/-- Ustav čl. 18 st. 4: 'Optuženom koji nije dostupan sudu može se suditi u odsutnosti samo u zakonom određenim
slučajevima.' -/
def unavailable : Exception Situation :=
  { source := ustav "čl. 18 st. 4"
    holds := notAvailable.Holds }

/-- Ustav čl. 18 st. 3: 'Optuženom licu ne može se suditi u njegovoj odsutnosti.' -/
def noTrialInAbsence : Norm Situation Conduct :=
  { source := ustav "čl. 18 st. 3"
    scope := Accused
    exceptions := [unavailable]
    deontic := .duty fun _ c => c.triesCase = true → c.accusedPresent = true }

/-- A person who was not accountable at the time of the act and has been ill since, held in a health institution on the
court's order (čl. 383 st. 2) and too ill to come to the hearing. -/
def witness : Situation :=
  { hearingOnTreatmentProposal := true, indictmentConfirmed := false, ableToAttend := false,
    illnessAfterOffence := false, withinReach := true }

/-- In the witness the code lets the court hold the main hearing and decide without calling the accused. The
Constitution forbids trying an accused in their absence. If a person who is ill but within the court's reach is not
'nije dostupan sudu', st. 4 does not open the way; the illness is as old as the act, so čl. 382 does not stop the proceedings. The two norms have different
ranks, so nothing settles the pair. -/
theorem conflict (h : ¬ notAvailable.Holds witness) : GenuineConflict hearingWithoutAccused noTrialInAbsence := by
  refine ⟨witness, ⟨⟨⟨rfl, rfl⟩, ?_⟩, ⟨Or.inl rfl, ?_⟩, ⟨false, true, false⟩, ⟨rfl, rfl, rfl⟩, ?_⟩, ?_⟩
  · intro e he
    have : e = interruption := by simpa [hearingWithoutAccused] using he
    subst this
    simp [interruption, witness]
  · intro e he
    have : e = unavailable := by simpa [noTrialInAbsence] using he
    subst this
    exact h
  · intro h
    exact Bool.noConfusion (h rfl)
  · exact unsettled_of_rank_ne (by decide) id id

/-- Control: where the accused is 'nije dostupan sudu', st. 4 leaves the case to the law and nothing collides. -/
theorem no_collision_if_unavailable (s : Situation) (h : notAvailable.Holds s) :
    ¬ Collide hearingWithoutAccused noTrialInAbsence s :=
  not_collide_of_defeated_right ⟨_, List.Mem.head _, h⟩

/-- The reading not taken: 'suditi' means only a trial on an indictment, not one on a treatment measure. -/
def noTrialInAbsenceIndictmentOnly : Norm Situation Conduct :=
  { noTrialInAbsence with
    scope := fun s => s.indictmentConfirmed = true ∧ s.hearingOnTreatmentProposal = false }

/-- Control: on that reading nothing collides. Against it: the code calls this person 'оптужени' (čl. 20 b), decides
after a main hearing whether they committed the act (čl. 383b st. 1) and may acquit them (čl. 383b st. 4). -/
theorem no_collision_if_indictment_only :
    ¬ GenuineConflict hearingWithoutAccused noTrialInAbsenceIndictmentOnly := by
  intro ⟨s, hc, _⟩
  have h1 : s.hearingOnTreatmentProposal = true := hc.1.1.1
  have h2 : s.hearingOnTreatmentProposal = false := hc.2.1.1.2
  exact Bool.noConfusion (h1.symm.trans h2)

end BihLaw.Findings.Bih3761CrossCheck
