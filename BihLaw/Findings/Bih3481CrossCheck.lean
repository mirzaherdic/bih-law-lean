import BihLaw.Defeasible

/-!
# BIH-3481, blind cross-check (MH-2553)

Independent second formalization, from the claim and the corpus text only. Čl. 392 st. 3 punishes unauthorised hunting in an established
hunting ground, st. 5 (among other things) hunting without the permit that the species needs, in ranges that share only two to three
years. Neither paragraph refers to the other. Čl. 52 st. 1 binds the court to 'granicama koje su zakonom propisane za to krivično djelo'.
One act, so no continued offence (čl. 57 st. 5). The witness sentence lies above a ceiling, so mitigation (čl. 53, 54) does not matter.
Which species need a permit is laid down by the hunting law, which is not in `corpus/`: the witness is a case where one is needed.
-/

namespace BihLaw.Findings.Bih3481CrossCheck

/-- The Krivični zakonik Republike Srpske, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .rs, rank := .law
    act := "Krivični zakonik Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23"
    article }

/-- One person's hunting of one animal. -/
structure Situation where
  hunts : Bool
  /-- 'neovlašteno': without a right to hunt there -/
  unauthorised : Bool
  /-- 'u ustanovljenom lovištu' -/
  inEstablishedGround : Bool
  /-- 'ubije ili rani divljač ili je uhvati živu' -/
  killsWoundsOrCatches : Bool
  /-- 'određenu vrstu divljači za čiji je lov potrebna takva dozvola' -/
  speciesNeedsPermit : Bool
  hasSpeciesPermit : Bool
  /-- 'stalno zaštićenu ili privremeno zaštićenu divljač čiji lov je zabranjen' -/
  protectedGame : Bool
  /-- 'na način ili sredstvima kojima se divljač masovno uništava' -/
  massDestruction : Bool

/-- Two readings of 'Ko neovlašteno lovi u ustanovljenom lovištu, ubije ili rani divljač ili je uhvati živu' (st. 3). -/
inductive Reading where
  /-- hunting is enough; so is killing, wounding or catching game there -/
  | eachAct
  /-- the hunting must end in game killed, wounded or caught -/
  | withResult
  deriving DecidableEq

/-- The acts of st. 3 on each reading. -/
def GroundAct (r : Reading) (s : Situation) : Prop :=
  match r with
  | .eachAct => s.hunts = true ∨ s.killsWoundsOrCatches = true
  | .withResult => s.hunts = true ∧ s.killsWoundsOrCatches = true

/-- Čl. 392 st. 3: 'kaznom zatvora od šest mjeseci do tri godine', in months. -/
def GroundBand (m : Nat) : Prop := 6 ≤ m ∧ m ≤ 36

/-- Čl. 392 st. 5: 'kaznom zatvora od dvije do osam godina', in months. -/
def PermitBand (m : Nat) : Prop := 24 ≤ m ∧ m ≤ 96

/-- Čl. 392 st. 3, as a limit on the sentence. -/
def ground (r : Reading) : Norm Situation Nat where
  source := kz "čl. 392 st. 3, čl. 52 st. 1"
  scope s := s.unauthorised = true ∧ s.inEstablishedGround = true ∧ GroundAct r s
  deontic := .duty fun _ m => GroundBand m

/-- The second alternative of st. 5: 'ko lovi bez dozvole za lov određenu vrstu divljači za čiji je lov potrebna takva dozvola'. -/
def WithoutPermit (s : Situation) : Prop :=
  s.hunts = true ∧ s.speciesNeedsPermit = true ∧ s.hasSpeciesPermit = false

/-- Čl. 392 st. 5, all three alternatives; none asks where the hunting takes place. -/
def permit : Norm Situation Nat where
  source := kz "čl. 392 st. 5, čl. 52 st. 1"
  scope s := (s.hunts = true ∧ s.protectedGame = true) ∨ WithoutPermit s ∨ (s.hunts = true ∧ s.massDestruction = true)
  deontic := .permission fun _ m => PermitBand m

/-- Čl. 392 st. 5 for its second alternative alone. -/
def permitOnly : Norm Situation Nat := { permit with scope := WithoutPermit }

/-- A person with no right to hunt shoots, in an established hunting ground, an animal whose species needs a permit. -/
def witness : Situation :=
  { hunts := true, unauthorised := true, inEstablishedGround := true, killsWoundsOrCatches := true
    speciesNeedsPermit := true, hasSpeciesPermit := false, protectedGame := false, massDestruction := false }

/-- Only st. 5: the same outside an established hunting ground. -/
def outsideGround : Situation := { witness with inEstablishedGround := false }

/-- Only st. 3: the species needs no permit of its own. -/
def noPermitNeeded : Situation := { witness with speciesNeedsPermit := false }

/-- The conflict on each reading of st. 3, with the whole of st. 5. -/
theorem conflict_on_each_reading (r : Reading) : GenuineConflict permit (ground r) := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, 60, ?_, ?_⟩, ?_⟩
  · simp [permit, WithoutPermit, witness]
  · simp [permit]
  · cases r <;> simp [ground, GroundAct, witness]
  · simp [ground]
  · simp [PermitBand]
  · simp [GroundBand]
  · exact unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := outsideGround)
        (by simp [permit, WithoutPermit, outsideGround, witness]) (by simp [ground, outsideGround]))
      (not_moreSpecific_of (t := noPermitNeeded)
        (by cases r <;> simp [ground, GroundAct, noPermitNeeded, witness])
        (by simp [permit, WithoutPermit, noPermitNeeded, witness]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- A person with no right to hunt shoots, in an established hunting ground, an animal of a species whose hunting needs a permit. It is
unauthorised hunting there with game killed (st. 3, on both readings) and hunting without that permit (st. 5). Five years lie in the
range of st. 5 and above the ceiling of st. 3. -/
theorem conflict : GenuineConflict permit (ground .eachAct) := conflict_on_each_reading .eachAct

/-- The same if the alternatives of st. 5 are compared one by one: the permit alternative alone still crosses with st. 3. -/
theorem conflict_permit_alternative (r : Reading) : GenuineConflict permitOnly (ground r) := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, 60, ?_, ?_⟩, ?_⟩
  · simp [permitOnly, WithoutPermit, witness]
  · simp [permitOnly, permit]
  · cases r <;> simp [ground, GroundAct, witness]
  · simp [ground]
  · simp [permitOnly, permit, PermitBand]
  · simp [GroundBand]
  · exact unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := outsideGround)
        (by simp [permitOnly, WithoutPermit, outsideGround, witness]) (by simp [ground, outsideGround]))
      (not_moreSpecific_of (t := noPermitNeeded)
        (by cases r <;> simp [ground, GroundAct, noPermitNeeded, witness])
        (by simp [permitOnly, WithoutPermit, noPermitNeeded]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The permit alternative, only for hunting without any right in an established ground. -/
def permitInGround : Norm Situation Nat :=
  { permit with scope := fun s => WithoutPermit s ∧ s.unauthorised = true ∧ s.inEstablishedGround = true }

/-- Control: if st. 5 reached only hunting in established grounds, whoever lacks the permit hunted without authorisation, and hunting
alone were enough for st. 3, st. 5 would be the special rule and prevail. Its words have no such limit. -/
theorem settled_if_only_in_grounds : Settled permitInGround (ground .eachAct) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.2.1, h.2.2, Or.inl h.1.1⟩,
      noPermitNeeded, by simp [ground, GroundAct, noPermitNeeded, witness],
      by simp [permitInGround, WithoutPermit, noPermitNeeded]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: were the one act two offences (čl. 56 st. 1), a sentence for each in its own range would honour both. The finding rests on
one offence described twice: the same person, the same hunting, the same animal. -/
theorem no_collision_if_two : ∃ a b : Nat, PermitBand a ∧ GroundBand b :=
  ⟨60, 12, by simp [PermitBand], by simp [GroundBand]⟩

end BihLaw.Findings.Bih3481CrossCheck
