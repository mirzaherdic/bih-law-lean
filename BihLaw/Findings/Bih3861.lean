import BihLaw.Defeasible

/-!
# BIH-3861 (rejected): RS Закон о кривичном поступку: no compensation where the prosecutor did not prosecute (čl. 408 st. 1 tač. b), and the claim decided exactly in that case (čl. 409 st. 3)

* Čl. 408 st. 1: 'Право на накнаду штете због неоправдане осуде има лице …, осим у случајевима ако: … б) је у новом поступку пресудом оптужба одбачена због ненадлежности суда, а овлашћени
  тужилац није предузео гоњење пред надлежним судом.'
* Čl. 409 st. 3: 'У случају из члана 408. став 1. тачка б) овог закона, о захтјеву се може рјешавати само ако овлашћени тужилац није предузео гоњење пред надлежним судом у року од три
  мјесеца од дана пријема правоснажне пресуде.'

Rejected in MH-97. The word 'није' in tač. b was compared with the second copy of the text of 53/12, that of the Prosecutor's Office of BiH: it stands there too. (The FBiH, state and Brčko laws say the opposite,
'je preduzeo'. The word may be an error of the legislator; it is the text.)

**Čl. 409 st. 3 is the rule for some of the cases of tač. b and prevails** (`settled`). It names its case by that item, so every case of it is a case of the exclusion, narrowed by the three months.
If the exclusion held there too, no claim that st. 3 lets be decided could ever succeed (`always_collides_otherwise`). Read as the special rule, both keep a use: while the three months run
the right stays excluded (`exclusion_keeps_a_use`). That čl. 409 st. 3 is an exception is an inference: it does not say so.

**The readings not taken.**
* 'О захтјеву се може рјешавати' as leave to decide, not to award: the claim is decided and refused, and nothing collides (`no_collision_if_decide_only`).
* 'Случај из … тачка б)' as the rejection for lack of jurisdiction alone, without the second half of the item: then the conditions cross (a prosecution begun after the three months) and the
  conflict would be genuine (`conflict_if_only_rejection_meant`). The item has both halves, and the words refer to the whole item.
-/

namespace BihLaw.Findings.Bih3861

open BihLaw

/-- An article of the code (53/12 as amended to 15/21; these two articles were not amended). -/
def law (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Закон о кривичном поступку Републике Српске",
    gazette := "Službeni glasnik Republike Srpske 53/12, 91/17, 66/18, 15/21", article }

/-- A claim for compensation for an unjustified conviction has been filed and is to be decided. Times are full months from the receipt of the final judgment that rejected the charge. -/
structure Situation where
  /-- a criminal sanction was finally imposed, or the person found guilty and released from penalty (čl. 408 st. 1) -/
  convicted : Bool
  /-- new proceedings followed on an extraordinary legal remedy -/
  newProceedings : Bool
  /-- in them the charge was rejected by a final judgment for lack of jurisdiction -/
  rejectedForJurisdiction : Bool
  /-- when the prosecutor prosecuted before the competent court, if ever -/
  prosecuted : Option Nat
  /-- when the claim is to be decided -/
  now : Nat
  deriving Repr

/-- What the Ministry of Justice or the court does with the claim. -/
inductive Decision where
  | award
  | refuse
  | none
  deriving DecidableEq, Repr

/-- An unjustified conviction whose charge was then rejected for lack of jurisdiction. -/
def rejected (s : Situation) : Prop := s.convicted = true ∧ s.newProceedings = true ∧ s.rejectedForJurisdiction = true

/-- No prosecution before the competent court so far. -/
def notYet (s : Situation) : Prop := ∀ m, s.prosecuted = some m → s.now < m

/-- Three months have passed, and in them there was no prosecution. -/
def threeMonthsWithout (s : Situation) : Prop := 3 ≤ s.now ∧ ∀ m, s.prosecuted = some m → 3 ≤ m

/-- The whole case of čl. 408 st. 1 tač. b. -/
def itemB (s : Situation) : Prop := rejected s ∧ notYet s

/-- Čl. 408 st. 1 tač. b (quoted above): in its case there is no right to compensation, so none may be awarded. -/
def excluded : Norm Situation Decision :=
  { source := law "čl. 408 st. 1"
    scope := itemB
    deontic := .duty fun _ d => d ≠ .award }

/-- Čl. 409 st. 3 (quoted above). Conditions: the case of tač. b, and no prosecution within three months. The claim may be decided on its merits, so also granted. -/
def decidable : Norm Situation Decision :=
  { source := law "čl. 409 st. 3"
    scope := fun s => itemB s ∧ threeMonthsWithout s
    deontic := .permission fun _ d => d ≠ .none }

/-- One month after the judgment, no prosecution yet. -/
def early : Situation := ⟨true, true, true, none, 1⟩

theorem early_itemB : itemB early := ⟨⟨rfl, rfl, rfl⟩, fun _ h => Option.noConfusion h⟩

/-- Čl. 409 st. 3 is strictly narrower. The other case: a claim in the first three months. -/
theorem st3_specific : MoreSpecific decidable excluded :=
  ⟨fun _ h => h.1, early, early_itemB, fun h => absurd h.2.1 (by decide)⟩

/-- **Čl. 409 st. 3 prevails over the exclusion**: one act, the narrower rule, no clause the other way. -/
theorem settled : Settled decidable excluded :=
  settled_specialis_within_act rfl rfl rfl st3_specific (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- **BIH-3861 is no genuine conflict.** -/
theorem not_genuine : ¬ GenuineConflict decidable excluded :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-- The ground of the reading: wherever čl. 409 st. 3 applies, the exclusion, if it held there, would forbid every award. -/
theorem always_collides_otherwise (s : Situation) (h : decidable.applies s) : Collide decidable excluded s :=
  ⟨h, Norm.applies_of_no_exceptions rfl h.1.1, .award, fun h => Decision.noConfusion h, fun h => h rfl⟩

/-- With čl. 409 st. 3 as the special rule, the exclusion still governs the first three months. -/
theorem exclusion_keeps_a_use : ∃ s, excluded.applies s ∧ ¬ decidable.applies s :=
  ⟨early, Norm.applies_of_no_exceptions rfl early_itemB, fun h => absurd h.1.2.1 (by decide)⟩

/-! ## The readings not taken -/

/-- Čl. 409 st. 3 as leave to decide that says nothing on the result: where there is no right, the decision it allows is a refusal. -/
def decideOnly : Norm Situation Decision := { decidable with deontic := .permission fun _ d => d = .refuse }

theorem no_collision_if_decide_only (s : Situation) : ¬ Collide decideOnly excluded s := by
  intro ⟨_, _, d, hp, hn⟩
  have hp : d = .refuse := hp
  subst hp
  exact hn (fun h => Decision.noConfusion h)

/-- Čl. 409 st. 3 for every rejection for lack of jurisdiction, whether or not the prosecutor prosecuted after the three months. -/
def decidableWide : Norm Situation Decision :=
  { decidable with scope := fun s => rejected s ∧ threeMonthsWithout s }

/-- Four months after the judgment, no prosecution. -/
def fourMonths : Situation := ⟨true, true, true, none, 4⟩

/-- Prosecuted in the fifth month, the claim decided in the sixth. -/
def lateProsecution : Situation := ⟨true, true, true, some 5, 6⟩

/-- On that reading the conditions cross and the collision after four months is genuine. -/
theorem conflict_if_only_rejection_meant : GenuineConflict decidableWide excluded :=
  ⟨fourMonths,
    ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, rfl⟩, by decide, fun _ h => Option.noConfusion h⟩,
      Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, rfl⟩, fun _ h => Option.noConfusion h⟩,
      .award, fun h => Decision.noConfusion h, fun h => h rfl⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := lateProsecution)
        ⟨⟨rfl, rfl, rfl⟩, by decide, fun m h => by injection h with h; omega⟩
        (fun h => absurd (h.2 5 rfl) (by decide)))
      (not_moreSpecific_of (t := early) early_itemB (fun h => absurd h.2.1 (by decide)))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih3861
