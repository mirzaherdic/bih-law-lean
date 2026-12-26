import BihLaw.Defeasible

/-!
# BIH-2230, blind cross-check (MH-1958)

Independent second formalization, from the claim and the corpus text only. Čl. 219 st. 2 (a parent, guardian or other person
forces a child to beg, the punishment of st. 1) and čl. 210a st. 2 (transporting, inducing, receiving … a child for exploitation by
forced begging) have bands that do not meet. The code keeps forcing and inducing apart ('prisili … ili … navodi' in čl. 219 st. 2
itself, 'prisili ili navede' in čl. 210g st. 4), so 'prisili' is not read into čl. 210a st. 2; the witness meets both articles by
their own words. It has no 'naročito olakšavajuće okolnosti' (čl. 50, 51); even with them the floor of čl. 210a st. 2 falls only
to five years, still above the three years of čl. 219 (`even_when_mitigated`).
-/

namespace BihLaw.Findings.Bih2230CrossCheck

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

/-- One person's dealing with one child. -/
structure Situation where
  /-- the victim's age in years; a child is under 18 (čl. 2 st. 12) -/
  age : Nat
  /-- the offender knew the age, or thought it possible and accepted it (čl. 37) -/
  intentAsToAge : Bool
  /-- 'prisili … na prosjačenje' -/
  forcesToBeg : Bool
  /-- 'zlostavi dijete' -/
  mistreats : Bool
  /-- 'prisili ga na rad koji ne odgovara njegovoj životnoj dobi ili na pretjerani rad' -/
  forcesToUnfitWork : Bool
  /-- 'iz koristoljublja navodi na ponašanje koje je štetno za njegov razvoj' -/
  inducesToHarmfulConduct : Bool
  /-- 'navodi' (čl. 210a) -/
  induces : Bool
  /-- 'preveze' -/
  transports : Bool
  /-- 'vrbuje, preda, sakrije ili primi' -/
  recruitsHandsOverOrHarbours : Bool
  /-- 'u svrhu iskorištavanja … prisilnim prosjačenjem' -/
  forForcedBegging : Bool
  /-- 'u svrhu iskorištavanja' in one of the other ways of čl. 210a st. 2 -/
  forOtherExploitation : Bool
  /-- because of the offence the child was gravely hurt, or took to begging, prostitution or delinquency (čl. 219 st. 3) -/
  graverForm : Bool
  /-- an official on duty (čl. 210a st. 4) -/
  official : Bool
  /-- serious injury to health or body, or death (čl. 210a st. 7) -/
  graveOutcome : Bool
  /-- within a group (čl. 210b) -/
  inGroup : Bool

/-- 'dijete', 'osoba koja nije navršila 18 godina života' -/
def Situation.Child (s : Situation) : Prop := s.age < 18

/-- Čl. 219 st. 2 with st. 1: 'Kaznom iz stava (1) ovog člana kaznit će se roditelj, usvojitelj, staratelj ili druga osoba koja
zlostavi dijete, prisili ga na rad … ili na prosjačenje ili ga iz koristoljublja navodi na ponašanje koje je štetno za njegov
razvoj'; st. 1: 'kaznom zatvora od tri mjeseca do tri godine'. Any person can be the offender ('ili druga osoba'), so the
offender's tie to the child is no condition. The graver form of st. 3 has its own band. -/
def childAbuse : Norm Situation Months where
  source := kz "čl. 219 st. 2 i 1, čl. 49 st. 1"
  scope s := s.Child ∧ s.intentAsToAge = true ∧ (s.mistreats = true ∨ s.forcesToUnfitWork = true ∨ s.forcesToBeg = true ∨
    s.inducesToHarmfulConduct = true)
  exceptions := [{ source := kz "čl. 219 st. 3", holds := fun s => s.graverForm = true }]
  deontic := .duty fun _ m => Band 3 36 m

/-- Čl. 210a st. 2: 'Ko vrbuje, navodi, preveze, preda, sakrije ili primi osobu koja nije navršila 18 godina života u svrhu
iskorištavanja … prisilnim prosjačenjem … bit će kažnjen kaznom zatvora najmanje 10 godina'. Forced begging is exploitation by
definition (st. 3). A parent is not excepted. -/
def trafficking : Norm Situation Months where
  source := kz "čl. 210a st. 2, čl. 49 st. 1"
  scope s := s.Child ∧ s.intentAsToAge = true ∧
    (s.induces = true ∨ s.transports = true ∨ s.recruitsHandsOverOrHarbours = true) ∧
    (s.forForcedBegging = true ∨ s.forOtherExploitation = true)
  exceptions :=
    [{ source := kz "čl. 210a st. 4", holds := fun s => s.official = true },
     { source := kz "čl. 210a st. 7", holds := fun s => s.graveOutcome = true },
     { source := kz "čl. 210b st. 1 i 2", holds := fun s => s.inGroup = true }]
  deontic := .duty fun _ m => Band 120 240 m

/-- A father drives his son of ten to the city, forces him to beg there and keeps the money. -/
def witness : Situation :=
  { age := 10, intentAsToAge := true, forcesToBeg := true, mistreats := false, forcesToUnfitWork := false
    inducesToHarmfulConduct := false, induces := false, transports := true, recruitsHandsOverOrHarbours := false
    forForcedBegging := true, forOtherExploitation := false, graverForm := false, official := false
    graveOutcome := false, inGroup := false }

/-- Only čl. 219 st. 2: the father forces the boy to beg in front of their own house, without transporting or inducing him. -/
def forcedAtHome : Situation := { witness with transports := false }

/-- Only čl. 210a st. 2: a driver takes the child to those who will force it to beg, and forces nobody. -/
def driver : Situation := { witness with forcesToBeg := false }

/-- The conditions cross, also when only the begging limb of each article is compared. -/
theorem unsettled : ¬ Settled childAbuse trafficking ∧ ¬ Settled trafficking childAbuse :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := forcedAtHome)
      (by simp [childAbuse, Situation.Child, forcedAtHome, witness])
      (by simp [trafficking, forcedAtHome, witness]))
    (not_moreSpecific_of (t := driver)
      (by simp [trafficking, Situation.Child, driver, witness])
      (by simp [childAbuse, driver, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- A father drives his son of ten to the city, forces him to beg there and keeps the money. He is a 'roditelj … koji … prisili ga …
na prosjačenje', and he 'preveze … osobu koja nije navršila 18 godina … u svrhu iskorištavanja … prisilnim prosjačenjem'. A sentence
of at most 36 months is never one of at least 120. -/
theorem conflict : GenuineConflict childAbuse trafficking := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ?_⟩, unsettled⟩
  · simp [childAbuse, Situation.Child, witness]
  · simp [childAbuse, witness]
  · simp [trafficking, Situation.Child, witness]
  · simp [trafficking, witness]
  · intro m ⟨h, h'⟩
    exact absurd (Nat.le_trans h'.1 h.2) (by decide)

/-- The bands stay apart when the floor of ten years is lowered to five (čl. 51 st. 1 tač. a). -/
theorem even_when_mitigated : ∀ m, ¬ (Band 3 36 m ∧ Band 60 240 m) := by
  intro m ⟨h, h'⟩
  exact absurd (Nat.le_trans h'.1 h.2) (by decide)

/-- The begging limb of čl. 219 st. 2, if every forcing to beg were also an inducing for forced begging. -/
def beggingLimbForcingIsInducing : Norm Situation Months :=
  { childAbuse with scope := fun s => s.Child ∧ s.intentAsToAge = true ∧ s.forcesToBeg = true ∧ s.induces = true ∧
      s.forForcedBegging = true }

/-- Control: if 'prisili' were always 'navodi' and the begging limb were compared alone, čl. 219 st. 2 would be the narrower rule and
prevail. The words of the code, which name the two side by side, speak against it. -/
theorem settled_if_forcing_is_inducing : Settled beggingLimbForcingIsInducing trafficking :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, h.2.1, Or.inl h.2.2.2.1, Or.inl h.2.2.2.2⟩,
     driver, by simp [trafficking, Situation.Child, driver, witness],
     by simp [beggingLimbForcingIsInducing, driver, witness]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: were the one act two offences (čl. 54 st. 1), each would have its own sentence and both bands could be honoured. -/
theorem no_collision_if_two : ∃ a b : Months, Band 3 36 a ∧ Band 120 240 b :=
  ⟨36, 120, by simp [Band], by simp [Band]⟩

end BihLaw.Findings.Bih2230CrossCheck
