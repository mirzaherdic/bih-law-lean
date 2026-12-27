import BihLaw.Findings.Bih3756

/-!
# BIH-3761: the main hearing on compulsory psychiatric treatment held without an accused who is too ill to attend (RS Zakon o krivičnom postupku čl. 383a st. 2) vs an accused may not be tried in their absence (Ustav Republike Srpske čl. 18 st. 3)

Formalized in MH-2479; the exception of čl. 382 added in the cross-check (MH-2563): where the illness set in after the offence the court interrupts the proceedings and holds no hearing.

**The code**: čl. 383 st. 6: the court decides on the proposal 'послије одржаног главног претреса'. Čl. 383a st. 2 (91/17): 'Оптужени ће бити позван ако је његово стање такво да може присуствовати главном претресу. … а оптужени ће бити саслушан ако то
његово стање дозвољава.' So an accused whose state does not allow it is not called, and nothing tells the court to wait: the hearing is held without them. Čl. 383b st. 1: the court then finds 'да је оптужени учинио одређено противправно дјело' and orders
the measure. Counsel is mandatory (čl. 383 st. 4), which does not make the accused present.

**The Constitution**, čl. 18: st. 3 'Optuženom licu ne može se suditi u njegovoj odsutnosti.' St. 4 'Optuženom koji nije dostupan sudu može se suditi u odsutnosti samo u zakonom određenim slučajevima.' St. 4 is an exception of st. 3; čl. 383a is such a
law, so everything turns on its first condition.

**An open term**: 'nije dostupan sudu'. The words fit a person the court cannot reach. Whether they also cover one whose whereabouts it knows but who is too ill to come, the texts do not say. The theorem takes as a hypothesis that they do not;
`no_collision_if_unavailable` is the control.

**Readings of 'suditi'** (`Reading`): `.accused`, the theorem's: proceedings with an accused and a main hearing that establish whether they did the act. The code calls the person 'оптужени' by definition (čl. 20 tač. b) and lets the hearing end in a
judgment of acquittal (čl. 383b st. 4). `.guilt`: only proceedings that can end in a conviction; then nothing collides (`no_collision_if_guilt_only`).
-/

namespace BihLaw.Findings.Bih3761

open Bih3756 (zkpSource ustavSource unsettled prevails)

/-- A case against an accused (ZKP čl. 20 tač. b) in which a main hearing has been ordered. -/
structure Case where
  /-- on the prosecutor's proposal for compulsory psychiatric treatment (čl. 383 st. 1) -/
  psychiatricProposal : Bool
  /-- the state of the accused allows them to attend the main hearing (čl. 383a st. 2) -/
  ableToAttend : Bool
  /-- the court knows where the accused is -/
  whereaboutsKnown : Bool
  /-- the mental illness that makes them unfit set in after the offence (čl. 382 st. 1) -/
  illnessAfterOffence : Bool
  deriving Repr

/-- Whether the main hearing is held and the case decided without the accused. -/
abbrev InAbsence := Bool

inductive Reading where
  | accused
  | guilt
  deriving Repr, DecidableEq

/-- 'nije dostupan sudu' (Constitution čl. 18 st. 4). -/
def unavailable : OpenTerm Case :=
  { term := "nije dostupan sudu", source := ustavSource "čl. 18 st. 4"
    decidedBy := "the court holding the main hearing, and the Constitutional Court of Republika Srpska"
    why := "neither the Constitution nor the code says whether a person whose whereabouts are known but who is too ill to attend is available to the court" }

/-- ZKP čl. 382 st. 1: 'Ако је код оптуженог након извршења кривичног дјела наступила таква душевна болест да није способан да учествовује у поступку, суд ће рјешењем, …, прекинути поступак'. -/
def interruption : Exception Case :=
  { source := zkpSource "čl. 382 st. 1"
    holds := fun s => s.illnessAfterOffence = true ∧ s.ableToAttend = false }

/-- ZKP čl. 383a st. 2 with čl. 383 st. 6 (quoted above). Allowed: to hold the hearing without the accused. -/
def mayHoldWithout : Norm Case InAbsence :=
  { source := zkpSource "čl. 383a st. 2"
    scope := fun s => s.psychiatricProposal = true ∧ s.ableToAttend = false
    exceptions := [interruption]
    deontic := .permission fun _ c => c = true }

/-- Constitution čl. 18 st. 3 (quoted above), with st. 4 as its exception: the accused is not available to the court, and a law provides for the case, as čl. 383a does. On the narrower reading a case that can end only in a measure is no trial. -/
def notInAbsence (r : Reading) : Norm Case InAbsence :=
  { source := ustavSource "čl. 18 st. 3"
    scope := fun s => r = .guilt → s.psychiatricProposal = false
    exceptions := [{ source := ustavSource "čl. 18 st. 4", holds := fun s => unavailable.Holds s }]
    deontic := .duty fun _ c => c = false }

/-- The accused, ill since before the act, lies in a psychiatric ward of the town and cannot attend. -/
def witness : Case := ⟨true, false, true, false⟩

theorem law_applies : mayHoldWithout.applies witness := ⟨⟨rfl, rfl⟩, by simp [mayHoldWithout, interruption, witness]⟩

theorem const_applies (h : ¬ unavailable.Holds witness) : (notInAbsence .accused).applies witness :=
  ⟨fun hr => Reading.noConfusion hr, by
    intro e he
    have : e = { source := ustavSource "čl. 18 st. 4", holds := fun s => unavailable.Holds s } := by simpa [notInAbsence] using he
    subst this
    exact h⟩

/-- The witness in words: a person accused of a violent act, ill since before it, lies in a psychiatric ward in the town of the court, too ill to attend. The court does not call them, holds the main hearing, finds that they did the act and orders placement in an institution.
ZKP čl. 383a st. 2 lets it do so. If a person lying in a known ward is not 'nije dostupan sudu', the Constitution forbids trying them in their absence. -/
theorem conflict (h : ¬ unavailable.Holds witness) : GenuineConflict mayHoldWithout (notInAbsence .accused) :=
  ⟨witness, ⟨law_applies, const_applies h, true, rfl, fun hc => Bool.noConfusion hc⟩, unsettled rfl rfl id id⟩

theorem constitution_prevails (h : ¬ unavailable.Holds witness) : Prevails (notInAbsence .accused) mayHoldWithout witness :=
  prevails rfl rfl rfl id id (const_applies h) law_applies

/-! ## Controls -/

/-- If the accused is 'nije dostupan sudu', st. 4 lets the law provide for the case and nothing collides. -/
theorem no_collision_if_unavailable (r : Reading) (s : Case) (h : unavailable.Holds s) : ¬ Collide mayHoldWithout (notInAbsence r) s :=
  not_collide_of_defeated_right ⟨_, List.Mem.head _, h⟩

/-- If only proceedings that can end in a conviction are a trial, nothing collides. -/
theorem no_collision_if_guilt_only (s : Case) : ¬ Collide mayHoldWithout (notInAbsence .guilt) s :=
  fun h => Bool.noConfusion ((h.2.1.1 rfl).symm.trans h.1.1.1)

end BihLaw.Findings.Bih3761
