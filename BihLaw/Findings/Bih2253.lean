import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2253: forcing a judge by a threat of murder to an official act: six months to five years (čl. 359a st. 2) vs one to ten years (čl. 358 st. 3). Rejected: čl. 358 is special

Krivični zakon Federacije Bosne i Hercegovine (Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25;
36/03 with every amending act applied in corpus/, no official consolidated text). Formalized in MH-1622.

The law: 'Ko sudiju ili tužioca silom ili ozbiljnom prijetnjom prinudi da nešto učini, ne učini ili trpi …' (čl. 359a st. 1); 'Ko djelo iz stava (1) ovog člana učini
prijetnjom ubistvom, teškom tjelesnom povredom, otmicom ili u sastavu grupe za organizirani kriminal, bit će kažnjen kaznom zatvora od šest mjeseci do pet godina.' (st. 2).
'Ko silom ili prijetnjom da će izravno upotrijebiti silu spriječi službenu osobu u vršenju službene radnje koju je poduzela u okviru svojih ovlasti ili je na isti način
prisili na obavljanje službene radnje …' (čl. 358 st. 1); 'Ko krivično djelo iz st. 1. i 2. ovog člana učini prema sudiji ili tužiocu, ili službenoj osobi pri obavljanju
poslova javne sigurnosti … kaznit će se kaznom zatvora od jedne do deset godina.' (st. 3).

Modelling choices.
* 'Sudiji ili tužiocu, ili službenoj osobi pri …' (čl. 358 st. 3) lists different persons, so the alternative the case meets, a judge or prosecutor, is compared by itself
  (`docs/method/conflicts.md`, "Two fine ranges for one act").
* Against a judge every case of čl. 358 st. 3 is a case of čl. 359a st. 1: who by force or a threat to use it directly brings a judge to an official act, or keeps them from
  one, forces them to do or not do something. A threat to use force at once to which the judge gives in is a serious one (`SeriousThreat`), not assumed of the witness.
  Čl. 359a also reaches private acts (`privateAct`) and threats for later.
* St. 2 of čl. 359a is no offence of its own: it grades 'djelo iz stava (1) ovog člana' by the kind of threat or the group. So čl. 359a is one rule with a band
  that rises, and čl. 358 st. 3, strictly narrower than its st. 1, displaces it whatever the threat. BIH-2255 and BIH-2261 are decided the same way. The result agrees with
  the bands: the forced act of office is punished more severely (st. 1: up to two years against one to ten).
* Not taken: st. 2 compared alone, as if it did not build on st. 1. Then the conditions would cross: `conflict_if_st2_alone`.
* A threat to use a weapon is also the form of čl. 358 st. 2; st. 3 takes in 'st. 1. i 2.' with one band, so nothing turns on it.
* Mitigation (čl. 50, 51) lowers a floor and never lifts a ceiling: the witness sentence is above a ceiling.
* One offence described twice, or two? The test is in `docs/method/conflicts.md`, "Two penalty bands for one act". Here there is one: the same person forces
  the same judge by the same threat to the same act, and the harm is the same, the forced will of the holder of a judicial office. Čl. 359a is headed 'Prinuda prema
  osobi koja vrši pravosudnu funkciju' and stands in the same chapter. Neither article names a harm the other leaves out: čl. 358 names the kind of act
  forced, čl. 359a st. 2 the kind of threat. Were they two, nothing would collide either: `no_collision_if_two`.
* Conduct: the punishment the court determines for the act. A statutory band bounds the court and leaves the choice within it to the court
  (čl. 49 st. 1: 'Sud će učinitelju krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'): as in
  BIH-0096, one band is the permission to choose within it, the other the duty to stay within it. As two duties only, overlapping bands
  would not collide. Prison has the general minimum of 30 days (čl. 43 st. 1), written as one month; terms counted in days are not modelled.
* Priority: one act, so posterior does not order the two; neither article names the other or gives way to a graver offence.
-/

namespace BihLaw.Findings.Bih2253

/-- Conduct: the punishment determined for the act. -/
inductive Punishment where
  | fine
  | prison (months : Nat)
  deriving DecidableEq, Repr

/-- 'Kaznom zatvora od … do …': prison from `lo` to `hi` months, no fine. -/
def prisonFromTo (lo hi : Nat) : Punishment → Prop
  | .fine => False
  | .prison m => lo ≤ m ∧ m ≤ hi

/-- 'Novčanom kaznom ili kaznom zatvora do …': a fine, or prison from the general minimum to `hi` months. -/
def fineOrPrisonTo (hi : Nat) : Punishment → Prop
  | .fine => True
  | .prison m => 1 ≤ m ∧ m ≤ hi

def kzSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25", article }

/-- Whom the offender coerces. -/
inductive Victim where
  | judgeOrProsecutor
  /-- An official at work on public security, arrest or guard (čl. 358 st. 3). -/
  | securityOfficial
  | other
  deriving DecidableEq, Repr

/-- What the victim is brought to. -/
inductive Result where
  /-- Forced to perform an official act (čl. 358 st. 1). -/
  | officialActForced
  /-- Prevented from an official act undertaken within their powers (čl. 358 st. 1). -/
  | officialActPrevented
  /-- Anything else done, not done or suffered (čl. 359a st. 1). -/
  | other
  deriving DecidableEq, Repr

/-- A person coerces another, who gives in. -/
structure Case where
  victim : Victim
  result : Result
  force : Bool
  /-- A threat to use force directly ('izravno', čl. 358 st. 1). -/
  threatOfDirectForce : Bool
  /-- Another serious threat, for later or not of force (čl. 359a st. 1). -/
  otherSeriousThreat : Bool
  /-- A threat of murder, grievous bodily injury or kidnapping (čl. 359a st. 2). -/
  graverThreat : Bool
  /-- Done within a group for organised crime (čl. 359a st. 2; čl. 2 st. 25). -/
  inOrganisedGroup : Bool
  deriving Repr

/-- 'Ozbiljnom prijetnjom' (čl. 359a st. 1): a threat to use force directly, to which the victim gives in, or another serious threat. -/
def SeriousThreat (s : Case) : Prop := s.threatOfDirectForce = true ∨ s.otherSeriousThreat = true

/-- The graver form of čl. 359a st. 2. -/
def Graver (s : Case) : Prop := s.graverThreat = true ∨ s.inOrganisedGroup = true

/-- Čl. 359a st. 1 and 2, quoted above: forcing a judge or prosecutor, with a band that rises in the cases of st. 2. The court must stay within it. -/
def judicialCoercion : Norm Case Punishment :=
  { source := kzSource "čl. 359a st. 1, st. 2"
    scope := fun s => s.victim = .judgeOrProsecutor ∧ (s.force = true ∨ SeriousThreat s)
    deontic := .duty fun s p => (Graver s → prisonFromTo 6 60 p) ∧ (¬ Graver s → prisonFromTo 1 24 p) }

/-- Čl. 358 st. 3 with st. 1, quoted above, against a judge or prosecutor. The court may impose one to ten years. -/
def officialCoercion : Norm Case Punishment :=
  { source := kzSource "čl. 358 st. 1, st. 3"
    scope := fun s => s.victim = .judgeOrProsecutor ∧ s.result ≠ .other ∧ (s.force = true ∨ s.threatOfDirectForce = true)
    deontic := .permission fun _ p => prisonFromTo 12 120 p }

/-- Witness: a pistol is drawn on a judge, who under the threat of being shot signs an order of release. -/
def witness : Case :=
  { victim := .judgeOrProsecutor, result := .officialActForced, force := false, threatOfDirectForce := true,
    otherSeriousThreat := false, graverThreat := true, inOrganisedGroup := false }

/-- The same threat makes the judge sell a plot of land: čl. 359a only. -/
def privateAct : Case := { witness with result := .other }

/-- The judge signs under the threat of a slap: čl. 358 st. 3 and čl. 359a st. 1, not its st. 2. -/
def lighterThreat : Case := { witness with graverThreat := false }

/-- Both articles govern the witness and their bands differ: eight years are within čl. 358 st. 3 and above čl. 359a st. 2. -/
theorem collide : Collide officialCoercion judicialCoercion witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, fun h => Result.noConfusion h, Or.inr rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr (Or.inl rfl)⟩,
    .prison 96, ⟨by decide, by decide⟩, fun h => absurd (h.1 (Or.inl rfl)).2 (by decide)⟩

/-- Every case of čl. 358 st. 3 against a judge is a case of čl. 359a st. 1, and the forced sale falls under čl. 359a alone: čl. 358 st. 3 is the special rule and prevails. -/
theorem settled : Settled officialCoercion judicialCoercion :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, h.2.2.elim Or.inl (fun h => Or.inr (Or.inl h))⟩,
      privateAct, ⟨rfl, Or.inr (Or.inl rfl)⟩, fun h => h.2.1 rfl⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- So the two bands are no genuine conflict in any situation. -/
theorem no_conflict : ¬ GenuineConflict officialCoercion judicialCoercion :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-! ## The reading not taken: st. 2 compared alone -/

/-- Čl. 359a st. 2 as a rule of its own, apart from the offence it grades. -/
def graverCoercion : Norm Case Punishment :=
  { source := kzSource "čl. 359a st. 2"
    scope := fun s => judicialCoercion.scope s ∧ Graver s
    deontic := .duty fun _ p => prisonFromTo 6 60 p }

/-- Then the conditions would cross (a slap threatened; a sale forced) and nothing would order the bands. -/
theorem conflict_if_st2_alone : GenuineConflict officialCoercion graverCoercion :=
  ⟨witness,
    ⟨collide.1, Norm.applies_of_no_exceptions rfl ⟨⟨rfl, Or.inr (Or.inl rfl)⟩, Or.inl rfl⟩,
      .prison 96, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := lighterThreat) ⟨rfl, fun h => Result.noConfusion h, Or.inr rfl⟩
        (fun h => h.2.elim (fun h => Bool.noConfusion h) (fun h => Bool.noConfusion h)))
      (not_moreSpecific_of (t := privateAct) ⟨⟨rfl, Or.inr (Or.inl rfl)⟩, Or.inl rfl⟩ (fun h => h.2.1 rfl))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Were they two offences

Čl. 54 st. 1: 'Ako je počinitelj jednom radnjom ili s više radnji počinio više krivičnih djela za koja mu se istovremeno sudi, sud će najprije
utvrditi kazne za svako od tih krivičnih djela …'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for čl. 358 st. 3. -/
structure Fixing where
  first : Bool
  punishment : Punishment

/-- The band of čl. 358 st. 3, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := officialCoercion.source
    scope := officialCoercion.scope
    deontic := .permission fun _ f => f.first = true ∧ prisonFromTo 12 120 f.punishment }

/-- The band of čl. 359a, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := judicialCoercion.source
    scope := judicialCoercion.scope
    deontic := .duty fun s f => f.first = false → (Graver s → prisonFromTo 6 60 f.punishment) ∧ (¬ Graver s → prisonFromTo 1 24 f.punishment) }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih2253
