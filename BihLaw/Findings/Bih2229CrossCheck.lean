import BihLaw.Defeasible

/-!
# BIH-2229, blind cross-check (MH-1958)

Independent second formalization, from the claim and the corpus text only. Čl. 210a st. 2 (trafficking, at least ten years) and
čl. 210g st. 4 (forcing or inducing a child to sexual services by force, threat or deceit, three to 15 years) punish the same act.
Čl. 49 st. 1 binds the court to the limits laid down for the offence. The witness sentence lies above the ceiling of čl. 210g
st. 4, so mitigation (čl. 50, 51), which only lowers floors, does not touch it.
-/

namespace BihLaw.Findings.Bih2229CrossCheck

/-- The Krivični zakon FBiH, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Krivični zakon Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
    article }

/-- A sentence of prison in full months ('kazna zatvora', čl. 43). Every band below is of prison only. -/
abbrev Months := Nat

/-- 'kaznom zatvora' from `lo` to `hi` months. Where an article names no ceiling, `hi` is the 20 years of čl. 43 st. 1. -/
def Band (lo hi : Nat) (m : Months) : Prop := lo ≤ m ∧ m ≤ hi

/-- What the offender knew of the victim's age. -/
inductive AgeAwareness where
  /-- knew that it is a child -/
  | knew
  /-- thought it possible and accepted it (čl. 37 st. 3) -/
  | accepted
  /-- did not know, but 'bio dužan i mogao znati' -/
  | shouldAndCould
  /-- did not know and could not have known -/
  | couldNot
  deriving DecidableEq

/-- Intent as to age. A mistake out of negligence leaves an offence only where the law punishes negligence (čl. 39 st. 3), and
čl. 210a does not. -/
def AgeAwareness.Intent (a : AgeAwareness) : Prop := a = .knew ∨ a = .accepted

/-- 'znao je ili je bio dužan i mogao znati da se radi o djetetu' (čl. 210g). -/
def AgeAwareness.KnewOrShould (a : AgeAwareness) : Prop := a ≠ .couldNot

/-- One person's dealing with one victim in connection with sexual services. -/
structure Situation where
  /-- the victim's age in years; a child is under 18 (čl. 2 st. 12) -/
  age : Nat
  ageAwareness : AgeAwareness
  /-- 'navodi', 'navede' -/
  induces : Bool
  /-- 'prisili' -/
  forces : Bool
  /-- 'vrbuje, preveze, preda, sakrije ili primi' -/
  recruitsMovesOrHarbours : Bool
  /-- 'silom ili prijetnjom, obmanom, prijevarom, zloupotrebom ovlašćenja ili teškog položaja ili odnosa zavisnosti' -/
  byForceOrDeceit : Bool
  /-- the services the child is to give are sexual services -/
  toSexualServices : Bool
  /-- 'u svrhu iskorištavanja prostitucijom ili drugim oblikom seksualnog iskorištavanja' -/
  forSexualExploitation : Bool
  /-- 'u svrhu iskorištavanja' in one of the other ways of čl. 210a st. 2 -/
  forOtherExploitation : Bool
  /-- 'radi zarade' -/
  forGain : Bool
  /-- 'koristi seksualne usluge tog djeteta uz naplatu' -/
  usesServicesForPayment : Bool
  /-- 'znao je ili je morao i mogao znati za navedene okolnosti' (the force or deceit used on the child) -/
  knewOrShouldKnowOfForce : Bool
  /-- an official on duty (čl. 210a st. 4) -/
  official : Bool
  /-- serious injury to health or body, or death (čl. 210a st. 7) -/
  graveOutcome : Bool
  /-- within a group (čl. 210b) -/
  inGroup : Bool

/-- 'dijete', 'osoba koja nije navršila 18 godina života' -/
def Situation.Child (s : Situation) : Prop := s.age < 18

/-- Čl. 210a st. 2: 'Ko vrbuje, navodi, preveze, preda, sakrije ili primi osobu koja nije navršila 18 godina života u svrhu
iskorištavanja prostitucijom … bit će kažnjen kaznom zatvora najmanje 10 godina'. 'prisili' is not in the list, so forcing alone
is not counted. As the band of the sentence the court may choose from: ten to 20 years (čl. 43 st. 1). -/
def trafficking : Norm Situation Months where
  source := kz "čl. 210a st. 2, čl. 43 st. 1, čl. 49 st. 1"
  scope s := s.Child ∧ s.ageAwareness.Intent ∧ (s.induces = true ∨ s.recruitsMovesOrHarbours = true) ∧
    (s.forSexualExploitation = true ∨ s.forOtherExploitation = true)
  exceptions :=
    [{ source := kz "čl. 210a st. 4", holds := fun s => s.official = true },
     { source := kz "čl. 210a st. 7", holds := fun s => s.graveOutcome = true },
     { source := kz "čl. 210b st. 1 i 2", holds := fun s => s.inGroup = true }]
  deontic := .permission fun _ m => Band 120 240 m

/-- Čl. 210g st. 4: 'Ko osobu za koju je znao ili bio dužan i mogao znati da je dijete, radi zarade silom ili prijetnjom, obmanom,
prijevarom, zloupotrebom ovlašćenja ili teškog položaja ili odnosa zavisnosti, prisili ili navede na pružanje seksualnih usluga ili
ko koristi seksualne usluge tog djeteta uz naplatu, a znao je ili je morao i mogao znati za navedene okolnosti, kaznit će se kaznom
zatvora od tri do 15 godina'. -/
def forcedProstitution : Norm Situation Months where
  source := kz "čl. 210g st. 4, čl. 49 st. 1"
  scope s := s.Child ∧ s.ageAwareness.KnewOrShould ∧ s.toSexualServices = true ∧
    ((s.forGain = true ∧ s.byForceOrDeceit = true ∧ (s.forces = true ∨ s.induces = true)) ∨
      (s.usesServicesForPayment = true ∧ s.knewOrShouldKnowOfForce = true))
  deontic := .duty fun _ m => Band 36 180 m

/-- A person takes in a boy of 16, whose age they know, and by threats induces and forces him to prostitution, keeping the
earnings. -/
def witness : Situation :=
  { age := 16, ageAwareness := .knew, induces := true, forces := true, recruitsMovesOrHarbours := true
    byForceOrDeceit := true, toSexualServices := true, forSexualExploitation := true, forOtherExploitation := false
    forGain := true, usesServicesForPayment := false, knewOrShouldKnowOfForce := true, official := false
    graveOutcome := false, inGroup := false }

/-- Only čl. 210a st. 2: the child is induced to prostitution without force, threat, deceit or abuse. -/
def noForce : Situation := { witness with byForceOrDeceit := false, forces := false, knewOrShouldKnowOfForce := false }

/-- Only čl. 210g st. 4: the same act by a person who did not know the age but should and could have known it. -/
def ageNotKnown : Situation := { witness with ageAwareness := .shouldAndCould }

/-- The conditions cross, also when only the first limb of čl. 210g st. 4 (forcing or inducing) is compared. -/
theorem unsettled : ¬ Settled trafficking forcedProstitution ∧ ¬ Settled forcedProstitution trafficking :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := noForce)
      (by simp [trafficking, Situation.Child, AgeAwareness.Intent, noForce, witness])
      (by simp [forcedProstitution, noForce, witness]))
    (not_moreSpecific_of (t := ageNotKnown)
      (by simp [forcedProstitution, Situation.Child, AgeAwareness.KnewOrShould, ageNotKnown, witness])
      (by simp [trafficking, AgeAwareness.Intent, ageNotKnown]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem trafficking_applies : trafficking.applies witness :=
  ⟨by simp [trafficking, Situation.Child, AgeAwareness.Intent, witness], by simp [trafficking, witness]⟩

theorem forcedProstitution_applies : forcedProstitution.applies witness :=
  ⟨by simp [forcedProstitution, Situation.Child, AgeAwareness.KnewOrShould, witness], by simp [forcedProstitution]⟩

/-- A person takes in a boy of 16, whose age they know, and by threats induces and forces him to prostitution, keeping the earnings.
Čl. 210a st. 2 allows 200 months of prison; čl. 210g st. 4 stops at 180. -/
theorem conflict : GenuineConflict trafficking forcedProstitution :=
  ⟨witness, ⟨trafficking_applies, forcedProstitution_applies, 200, by simp [Band], by simp [Band]⟩, unsettled⟩

/-- The bands also part at the bottom: five years are within čl. 210g st. 4 and below the floor of čl. 210a st. 2. -/
theorem also_below_the_floor : Band 36 180 60 ∧ ¬ Band 120 240 60 := by simp [Band]

/-- Čl. 210g st. 4 cut down to inducing a child known (or accepted) to be one, for sexual exploitation. -/
def knownAgeInducementOnly : Norm Situation Months :=
  { forcedProstitution with scope := fun s => forcedProstitution.scope s ∧ s.ageAwareness.Intent ∧ s.induces = true ∧
      s.byForceOrDeceit = true ∧ s.forSexualExploitation = true }

/-- Control: were knowledge of the age, and 'navede' without 'prisili', a rule of their own, that rule would be the narrower one and
čl. 210g st. 4 would prevail. The finding reads 'znao ili bio dužan i mogao znati' as one standard of guilt. -/
theorem settled_if_known_age_is_its_own_rule : Settled knownAgeInducementOnly trafficking :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1.1, h.2.1, Or.inl h.2.2.1, Or.inl h.2.2.2.2⟩,
     noForce, by simp [trafficking, Situation.Child, AgeAwareness.Intent, noForce, witness],
     by simp [knownAgeInducementOnly, noForce]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: were the one act two offences (čl. 54 st. 1), each would have its own sentence and both bands could be honoured. -/
theorem no_collision_if_two : ∃ a b : Months, Band 120 240 a ∧ Band 36 180 b :=
  ⟨200, 60, by simp [Band], by simp [Band]⟩

end BihLaw.Findings.Bih2229CrossCheck
