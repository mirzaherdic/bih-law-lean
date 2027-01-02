import BihLaw.Defeasible

/-!
# BIH-2483, cross-check (MH-2289)

Second formalization, made from the claim and the articles alone. What happens to a civil servant of
an institution of BiH who was appointed and, without a justified reason, refuses the oath.
-/

namespace BihLaw.Findings.Bih2483CrossCheck

/-- What the appointed person gives as the reason for not taking up the duty. -/
structure Reason where
  text : String

structure Case where
  /-- appointed by an administrative act (čl. 1 st. 2, čl. 28 st. 1, 2, 6) -/
  appointed : Bool
  /-- took the oath; under čl. 28 st. 8 this is how the duty is taken up -/
  swore : Bool
  /-- refused to take the oath; `swore` is then false -/
  refusedOath : Bool
  /-- refused to sign the text of the oath -/
  refusedToSign : Bool
  reason : Reason

/-- Čl. 28 st. 8: 'Postavljeni državni službenik preuzima dužnost polaganjem zakletve vjernosti.' -/
def Case.tookUpDuty (s : Case) : Prop := s.swore = true

/-- How the body that appointed the person brings the appointment to an end. -/
inductive Ending where
  /-- 'poništit će rješenje o postavljenju' -/
  | annulled
  /-- 'razriješen dužnosti', 'prestaje radni odnos' -/
  | dismissed
  deriving DecidableEq

/-- The decision: one act has one ending. Annulment also undoes the legal effects of the appointment
(Zakon o upravnom postupku čl. 258 st. 1: 'Poništavanjem rješenja … poništavaju se i pravne posljedice
koje je takvo rješenje proizvelo'), dismissal leaves them until its day. `years`: how long the person
is kept out of the civil service. -/
structure Decision where
  ending : Ending
  years : Nat

def law (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o državnoj službi u institucijama Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 12/02, 19/02, 8/03, 35/03, 4/04, 17/04, 26/04, 37/04, 48/05, 2/06, 32/07, 43/09, 8/10, 40/12, 93/17, 18/24"
    article := article }

/-- 'neopravdano' (čl. 28 st. 9). -/
def unjustified : OpenTerm Reason :=
  { term := "neopravdano"
    source := law "čl. 28 st. 9"
    decidedBy := "the body that made the appointment; on appeal the Civil Service Appeals Board (čl. 63)"
    why := "the law does not say which reasons for not taking up the duty are justified" }

/-- Čl. 28 st. 9: 'Ako postavljeni državni službenik neopravdano ne preuzme dužnost, organ koji je
izvršio postavljenje poništit će rješenje o postavljenju … i u tom slučaju se to lice suspendira od
učešća na javnim konkursima … u periodu od dvije godine'. The two years are a floor here, so that the
bans do not carry the conflict. -/
def annul : Norm Case Decision :=
  { source := law "čl. 28 st. 9"
    scope := fun s => s.appointed = true ∧ ¬ s.tookUpDuty ∧ unjustified.Holds s.reason
    deontic := .duty fun _ d => d.ending = .annulled ∧ 2 ≤ d.years }

/-- Čl. 50 st. 1 tač. h: 'Državnom službeniku prestaje radni odnos … odbijanja polaganja zakletve i/ili
potpisivanja teksta zakletve'; st. 2: 'razriješen dužnosti u skladu sa stavom 1. tač. h) … ne može biti
primljen u državnu službu tri godine od dana razrješenja'. Who dismisses: čl. 51 st. 1, 2. A civil
servant is who was appointed (čl. 1 st. 2), not only who took up the duty. -/
def dismiss : Norm Case Decision :=
  { source := law "čl. 50 st. 1 tač. h, st. 2"
    scope := fun s => s.appointed = true ∧ (s.refusedOath = true ∨ s.refusedToSign = true)
    deontic := .duty fun _ d => d.ending = .dismissed ∧ 3 ≤ d.years }

/-- Appointed, then refuses the oath because of a better offer elsewhere. -/
def witness : Case :=
  { appointed := true, swore := false, refusedOath := true, refusedToSign := false
    reason := ⟨"a better paid job elsewhere"⟩ }

/-- If the body finds the reason unjustified, čl. 28 st. 9 has the appointment annulled and čl. 50 has
the employment ended by dismissal. The conditions cross: who stays away without refusing falls only
under čl. 28 st. 9, who swears and does not sign only under čl. 50. -/
theorem conflict (h : Determined [unjustified] witness.reason) :
    GenuineConflict annul dismiss := by
  have hu : unjustified.Holds witness.reason := h _ (List.Mem.head _)
  refine ⟨witness, ⟨?_, ?_, ?_⟩, ?_⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, fun e => Bool.noConfusion e, hu⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl⟩
  · intro d ⟨h1, h2⟩
    exact Ending.noConfusion (h1.1.symm.trans h2.1)
  · refine unsettled_within_act_of_incomparable rfl ?_ ?_ (fun _ => id) (fun _ => id)
      (fun _ => id) (fun _ => id)
    · exact not_moreSpecific_of (t := { witness with refusedOath := false })
        ⟨rfl, fun e => Bool.noConfusion e, hu⟩
        (fun h => h.2.elim (fun e => Bool.noConfusion e) (fun e => Bool.noConfusion e))
    · exact not_moreSpecific_of
        (t := { witness with swore := true, refusedOath := false, refusedToSign := true })
        ⟨rfl, Or.inr rfl⟩ (fun h => h.2.1 rfl)

/-! ## Controls -/

/-- The two bans alone can be kept together: three years out also covers the two. -/
theorem bans_compatible : ∃ years : Nat, 2 ≤ years ∧ 3 ≤ years := ⟨3, by decide, by decide⟩

/-- Čl. 50 read as being only about servants who have taken up the duty. -/
def dismissInDuty : Norm Case Decision :=
  { dismiss with scope := fun s => dismiss.scope s ∧ s.tookUpDuty }

/-- Then nothing collides. Not taken: under čl. 28 st. 8 the duty is taken up by the oath, so refusal
of the oath, which tač. h and čl. 22 st. 1 tač. f name, would then never lead to dismissal. -/
theorem no_conflict_if_only_in_duty : ¬ GenuineConflict annul dismissInDuty := by
  intro ⟨_, ⟨ha, hb, _⟩, _⟩
  exact ha.1.2.1 hb.1.2

/-- That reading leaves refusal of the oath no case, when who refuses has not sworn. -/
theorem refusal_empty_if_only_in_duty (s : Case) (hr : s.refusedOath = true → s.swore = false)
    (h : dismissInDuty.scope s) : s.refusedOath = false := by
  cases hs : s.refusedOath with
  | false => rfl
  | true =>
    have h1 := hr hs
    have h2 : s.swore = true := h.2
    rw [h1] at h2; exact Bool.noConfusion h2

/-- Čl. 50 tač. h compared by the unjustified refusal of the oath alone, apart from the signature. -/
def dismissRefusal : Norm Case Decision :=
  { dismiss with
    scope := fun s => s.appointed = true ∧ ¬ s.tookUpDuty ∧ unjustified.Holds s.reason ∧
      s.refusedOath = true }

/-- On that comparison refusal is a case of not taking up the duty, and dismissal prevails. Not taken:
tač. h is one ground, covers the signature and does not ask whether the reason is justified. -/
theorem settled_if_refusal_apart (h : Determined [unjustified] witness.reason) :
    Settled dismissRefusal annul :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, h.2.1, h.2.2.1⟩, { witness with refusedOath := false },
      ⟨rfl, fun e => Bool.noConfusion e, h _ (List.Mem.head _)⟩, fun h => Bool.noConfusion h.2.2.2⟩
    (fun _ => id) (fun _ => id) (fun _ => id)

/-- The limb of tač. h on the oath alone, with the conditions its words have: no 'neopravdano'. -/
def dismissForOath : Norm Case Decision :=
  { dismiss with scope := fun s => s.appointed = true ∧ s.refusedOath = true }

/-- Added after the comparison with the first module: also the limb on the oath alone is not the special
rule, as soon as one reason `r` for refusing can be justified. Who refuses for `r` falls under tač. h and
not under čl. 28 st. 9. -/
theorem conflict_oath_limb (h : Determined [unjustified] witness.reason) (r : Reason)
    (hr : ¬ unjustified.Holds r) : GenuineConflict annul dismissForOath := by
  have hu : unjustified.Holds witness.reason := h _ (List.Mem.head _)
  refine ⟨witness, ⟨?_, ?_, ?_⟩, ?_⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, fun e => Bool.noConfusion e, hu⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩
  · intro d ⟨h1, h2⟩
    exact Ending.noConfusion (h1.1.symm.trans h2.1)
  · refine unsettled_within_act_of_incomparable rfl ?_ ?_ (fun _ => id) (fun _ => id)
      (fun _ => id) (fun _ => id)
    · exact not_moreSpecific_of (t := { witness with refusedOath := false })
        ⟨rfl, fun e => Bool.noConfusion e, hu⟩ (fun h => Bool.noConfusion h.2)
    · exact not_moreSpecific_of (t := { witness with reason := r }) ⟨rfl, rfl⟩ (fun h => hr h.2.2)

end BihLaw.Findings.Bih2483CrossCheck
