import BihLaw.Defeasible

/-!
# BIH-4055, cross-check (MH-3937)

Second formalization, made from the claim and the two acts alone (`docs/method/cross-check.md`).

RS Zakon o oduzimanju imovine koja je proistekla izvršenjem krivičnog djela, čl. 30 to 33: where a person against whom
criminal proceedings were begun cannot take part because of a mental illness, a hearing is held without them and the court
finds whether they committed the unlawful act. Ustav Republike Srpske čl. 18 st. 3 and 4: an accused may not be tried in
their absence, save one who is not available to the court, in cases laid down by law.

'Nije dostupan sudu' is an open term here as in BIH-3761, a certified finding on the same paragraph that was read before
this module was written (not one of this issue's findings).
-/

namespace BihLaw.Findings.Bih4055CrossCheck

/-- A request for a finding on the act and for confiscation against one person (čl. 31 st. 1). -/
structure Situation where
  /-- 'лице против којег је покренут кривични поступак' (čl. 30 st. 1 tač. 1). -/
  proceedingsBegun : Bool
  /-- At least one count of an indictment is confirmed: 'оптужени' (code of criminal procedure čl. 20 tač. b). -/
  indictmentConfirmed : Bool
  /-- The prosecutor filed the request, and it was neither dismissed, refused nor withdrawn (čl. 31 st. 4, 6). -/
  requestBeforeCourt : Bool
  /-- Mental illness that set in ('наступања душевне болести'). -/
  mentalIllness : Bool
  /-- The court, having heard the expert, found them unable to take part (čl. 32 st. 5). -/
  foundUnable : Bool

/-- What the court does. -/
structure Conduct where
  holdsHearing : Bool
  personPresent : Bool
  /-- It decides whether the person committed the unlawful act (čl. 33 st. 1, 3). -/
  decidesOnAct : Bool
  /-- It decides on guilt and a criminal sanction. Used only by the reading not taken. -/
  decidesOnGuilt : Bool

def law : Source where
  jurisdiction := .rs
  rank := .law
  act := "Zakon o oduzimanju imovine koja je proistekla izvršenjem krivičnog djela"
  gazette := "Službeni glasnik Republike Srpske 65/18"
  article := "čl. 32 st. 5, čl. 33 st. 1, čl. 30 st. 1 tač. 1"

def ustav (article : String) : Source where
  jurisdiction := .rs
  rank := .constitution
  act := "Ustav Republike Srpske"
  gazette := "Službeni glasnik Republike Srpske 21/92 – prečišćeni tekst, 28/94, 8/96, 13/96, 15/96, 16/96, 21/96, 21/02, 26/02, 30/02, 31/02, 69/02, 31/03, 98/03, 115/05, 117/05, 48/11"
  article := article

/-- Čl. 32 st. 5: 'Ако суд након испитивања вјештака утврди да је лице из члана 30. став 1. тачка 1) овог закона
неспособно да учествује у поступку, рочиште ће се одржати у његовом одсуству.' Čl. 32 st. 1: the court decides the
request after the hearing; čl. 33 st. 1: if it finds 'да је лице … починило противправно дјело и да је тим дјелом стекло
имовину, доноси рјешење којим се утврђује' just that; st. 3: otherwise it refuses. So it decides on the act either way. -/
def hearingInAbsence : Norm Situation Conduct where
  source := law
  enacted := 20180724
  scope := fun s => s.proceedingsBegun = true ∧ s.requestBeforeCourt = true ∧ s.mentalIllness = true ∧
    s.foundUnable = true
  deontic := .duty fun _ c => c.holdsHearing = true ∧ c.personPresent = false ∧ c.decidesOnAct = true

/-- 'nije dostupan sudu' (Ustav čl. 18 st. 4). -/
def notAvailable : OpenTerm Situation where
  term := "nije dostupan sudu"
  source := ustav "čl. 18 st. 4"
  decidedBy := "the court that decides on the request, and the Constitutional Court of Republika Srpska"
  why := "the Constitution does not say whether a person the court can reach but who is too ill to take part is available to it"

/-- Čl. 18 st. 4: 'Optuženom koji nije dostupan sudu može se suditi u odsutnosti samo u zakonom određenim slučajevima.' -/
def unavailable : Exception Situation where
  source := ustav "čl. 18 st. 4"
  holds := notAvailable.Holds

/-- Čl. 18 st. 3: 'Optuženom licu ne može se suditi u njegovoj odsutnosti.' The accused is taken in the narrow sense, with
a confirmed indictment. 'Suditi' is read as deciding at a hearing whether the accused committed the act charged. -/
def noTrialInAbsence : Norm Situation Conduct where
  source := ustav "čl. 18 st. 3"
  scope := fun s => s.indictmentConfirmed = true
  exceptions := [unavailable]
  deontic := .duty fun _ c => c.holdsHearing = true ∧ c.decidesOnAct = true → c.personPresent = true

/-- A person indicted for taking bribes falls mentally ill after the indictment is confirmed and lies in a hospital the
court knows. The criminal proceedings are interrupted, not ended (code čl. 382 st. 1), so they are still the accused. The
prosecutor files the request; the expert is heard and the court finds them unable to take part. -/
def witness : Situation where
  proceedingsBegun := true
  indictmentConfirmed := true
  requestBeforeCourt := true
  mentalIllness := true
  foundUnable := true

/-- The court must hold the hearing without the accused and find whether they committed the act; the Constitution forbids
trying an accused in their absence. This needs that a person ill in a known hospital is not 'nije dostupan sudu'. The law
itself keeps the ill (čl. 30 st. 1 tač. 1) apart from those 'недоступно органима гоњења и суду' (tač. 2). -/
theorem conflict (h : ¬ notAvailable.Holds witness) : GenuineConflict hearingInAbsence noTrialInAbsence := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, ⟨rfl, ?_⟩, ?_⟩,
    unsettled_of_rank_ne (by decide) id id⟩
  · intro e he
    have : e = unavailable := by simpa [noTrialInAbsence] using he
    subst this
    exact h
  · intro c ⟨⟨h1, h2, h3⟩, h4⟩
    exact Bool.noConfusion (h2.symm.trans (h4 ⟨h1, h3⟩))

/-! ## Controls -/

/-- If the ill person is 'nije dostupan sudu', st. 4 leaves the case to the law and nothing collides. -/
theorem no_collision_if_unavailable (s : Situation) (h : notAvailable.Holds s) :
    ¬ Collide hearingInAbsence noTrialInAbsence s :=
  not_collide_of_defeated_right ⟨unavailable, List.Mem.head _, h⟩

/-- A person only suspected, with no confirmed indictment, is outside st. 3 as read here. -/
theorem no_collision_if_not_indicted (s : Situation) (h : s.indictmentConfirmed = false) :
    ¬ Collide hearingInAbsence noTrialInAbsence s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1)

/-- The reading not taken: 'suditi' means only to decide on guilt and a sanction. This law applies where criminal
proceedings cannot be conducted (čl. 30 st. 1) and its ruling speaks of an unlawful act, not of guilt. Then nothing
collides. Against it: the court finds at a hearing that this person did the act charged (čl. 33 st. 1), defence counsel is
mandatory (čl. 30 st. 4), another holder of the property has the rights 'осумњиченом, односно оптуженом' (čl. 30 st. 5),
and the ruling is appealed by whoever may appeal a judgment (čl. 34 st. 2). -/
theorem no_clash_if_guilt_only (s : Situation) :
    ¬ Collide hearingInAbsence
      { noTrialInAbsence with deontic := .duty fun _ c => c.decidesOnGuilt = true → c.personPresent = true } s :=
  fun hc => hc.2.2 ⟨true, false, true, false⟩ ⟨⟨rfl, rfl, rfl⟩, fun h => Bool.noConfusion h⟩

end BihLaw.Findings.Bih4055CrossCheck
