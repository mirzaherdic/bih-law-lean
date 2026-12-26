import BihLaw.Defeasible

/-!
# BIH-2228, blind cross-check (MH-1958)

Independent second formalization, from the claim and the corpus text only. Čl. 210a st. 2 (trafficking) and čl. 210g st. 1
(inducing a child to prostitution) both punish the person who, for gain, induces a child to prostitution, in bands that do not
meet. Čl. 49 st. 1 binds the court to 'granicama koje su zakonom propisane za to krivično djelo'. The witness has no
'naročito olakšavajuće okolnosti' (čl. 50, 51), which could lower the floor of čl. 210a st. 2 to five years.
-/

namespace BihLaw.Findings.Bih2228CrossCheck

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
  /-- 'navodi' -/
  induces : Bool
  /-- 'podstiče ili namamljuje' -/
  encouragesOrLures : Bool
  /-- 'vrbuje, preveze, preda, sakrije ili primi' -/
  recruitsMovesOrHarbours : Bool
  /-- 'na drugi način omogući njegovu predaju drugome' -/
  enablesHandingOver : Bool
  /-- 'na bilo koji način učestvuje u organiziranju ili vođenju pružanja seksualnih usluga' -/
  helpsOrganise : Bool
  /-- the services the child is to give are sexual services -/
  toSexualServices : Bool
  /-- 'u svrhu iskorištavanja prostitucijom ili drugim oblikom seksualnog iskorištavanja' -/
  forSexualExploitation : Bool
  /-- 'u svrhu iskorištavanja' in one of the other ways of čl. 210a st. 2 -/
  forOtherExploitation : Bool
  /-- 'radi zarade ili druge koristi' -/
  forGain : Bool
  /-- towards 'više osoba' (čl. 210g st. 3; at least two, čl. 2 st. 21) -/
  severalVictims : Bool
  /-- by force, threat, deceit or abuse (čl. 210g st. 4) -/
  byForceOrDeceit : Bool
  /-- an official on duty (čl. 210a st. 4) -/
  official : Bool
  /-- serious injury to health or body, or death (čl. 210a st. 7) -/
  graveOutcome : Bool
  /-- within a group (čl. 210b) -/
  inGroup : Bool

/-- 'dijete', 'osoba koja nije navršila 18 godina života' -/
def Situation.Child (s : Situation) : Prop := s.age < 18

/-- Čl. 210a st. 2: 'Ko vrbuje, navodi, preveze, preda, sakrije ili primi osobu koja nije navršila 18 godina života u svrhu
iskorištavanja prostitucijom ili drugim oblikom seksualnog iskorištavanja, prisilnim radom … ili kakvim drugim iskorištavanjem,
bit će kažnjen kaznom zatvora najmanje 10 godina'. Consent does not matter (st. 9) and no means are needed, unlike in st. 1. -/
def trafficking : Norm Situation Months where
  source := kz "čl. 210a st. 2, čl. 49 st. 1"
  scope s := s.Child ∧ s.ageAwareness.Intent ∧ (s.induces = true ∨ s.recruitsMovesOrHarbours = true) ∧
    (s.forSexualExploitation = true ∨ s.forOtherExploitation = true)
  exceptions :=
    [{ source := kz "čl. 210a st. 4", holds := fun s => s.official = true },
     { source := kz "čl. 210a st. 7", holds := fun s => s.graveOutcome = true },
     { source := kz "čl. 210b st. 1 i 2", holds := fun s => s.inGroup = true }]
  deontic := .duty fun _ m => Band 120 240 m

/-- Čl. 210g st. 1: 'Ko radi zarade ili druge koristi dijete navodi, podstiče ili namamljuje na pružanje seksualnih usluga ili na
drugi način omogući njegovu predaju drugome … ili na bilo koji način učestvuje u organiziranju ili vođenju pružanja seksualnih
usluga, a znao je ili je bio dužan i mogao znati da se radi o djetetu, kaznit će se kaznom zatvora od jedne do osam godina'. An
earlier life in prostitution does not matter (st. 6). -/
def inducement : Norm Situation Months where
  source := kz "čl. 210g st. 1, čl. 49 st. 1"
  scope s := s.Child ∧ s.ageAwareness.KnewOrShould ∧ s.forGain = true ∧ s.toSexualServices = true ∧
    (s.induces = true ∨ s.encouragesOrLures = true ∨ s.enablesHandingOver = true ∨ s.helpsOrganise = true)
  exceptions :=
    [{ source := kz "čl. 210g st. 3", holds := fun s => s.severalVictims = true },
     { source := kz "čl. 210g st. 4", holds := fun s => s.byForceOrDeceit = true }]
  deontic := .duty fun _ m => Band 12 96 m

/-- A person talks a girl of 16, whose age they know, into prostitution in order to keep the earnings. -/
def witness : Situation :=
  { age := 16, ageAwareness := .knew, induces := true, encouragesOrLures := false, recruitsMovesOrHarbours := false
    enablesHandingOver := false, helpsOrganise := false, toSexualServices := true, forSexualExploitation := true
    forOtherExploitation := false, forGain := true, severalVictims := false, byForceOrDeceit := false
    official := false, graveOutcome := false, inGroup := false }

/-- Only čl. 210a st. 2: the child is induced to prostitution, but not for gain. -/
def noGain : Situation := { witness with forGain := false }

/-- Only čl. 210g st. 1: the same inducement, by a person who did not know the age but should and could have known it. -/
def ageNotKnown : Situation := { witness with ageAwareness := .shouldAndCould }

/-- The conditions cross, also when only inducing ('navodi') to prostitution is compared: both cases below are inducement. -/
theorem unsettled : ¬ Settled trafficking inducement ∧ ¬ Settled inducement trafficking :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := noGain)
      (by simp [trafficking, Situation.Child, AgeAwareness.Intent, noGain, witness])
      (by simp [inducement, noGain]))
    (not_moreSpecific_of (t := ageNotKnown)
      (by simp [inducement, Situation.Child, AgeAwareness.KnewOrShould, ageNotKnown, witness])
      (by simp [trafficking, AgeAwareness.Intent, ageNotKnown]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- A person talks a girl of 16, whose age they know, into prostitution in order to keep the earnings. That is 'navodi … osobu koja
nije navršila 18 godina … u svrhu iskorištavanja prostitucijom' and 'radi zarade … dijete navodi … na pružanje seksualnih usluga'.
A sentence of at least 120 months is never one of at most 96. -/
theorem conflict : GenuineConflict trafficking inducement := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ?_⟩, unsettled⟩
  · simp [trafficking, Situation.Child, AgeAwareness.Intent, witness]
  · simp [trafficking, witness]
  · simp [inducement, Situation.Child, AgeAwareness.KnewOrShould, witness]
  · simp [inducement, witness]
  · intro m ⟨h, h'⟩
    exact absurd (Nat.le_trans h.1 h'.2) (by decide)

/-- Čl. 210g st. 1 cut down to inducing a child known (or accepted) to be one, for sexual exploitation. -/
def knownAgeInducementOnly : Norm Situation Months :=
  { inducement with scope := fun s => inducement.scope s ∧ s.ageAwareness.Intent ∧ s.induces = true ∧
      s.forSexualExploitation = true }

/-- Control: were 'znao' and 'bio dužan i mogao znati' two alternatives to be compared one by one, the limb with knowledge would be
the narrower rule (it adds the gain) and čl. 210g st. 1 would prevail. The finding reads them as one standard of guilt. -/
theorem settled_if_known_age_is_its_own_rule : Settled knownAgeInducementOnly trafficking :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1.1, h.2.1, Or.inl h.2.2.1, Or.inl h.2.2.2⟩,
     noGain, by simp [trafficking, Situation.Child, AgeAwareness.Intent, noGain, witness],
     by simp [knownAgeInducementOnly, inducement, noGain]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: were the one act two offences (čl. 54 st. 1), each would have its own sentence and both bands could be honoured. -/
theorem no_collision_if_two : ∃ a b : Months, Band 120 240 a ∧ Band 12 96 b :=
  ⟨120, 96, by simp [Band], by simp [Band]⟩

end BihLaw.Findings.Bih2228CrossCheck
