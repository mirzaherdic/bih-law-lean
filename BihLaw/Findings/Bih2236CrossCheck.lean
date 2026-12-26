import BihLaw.Defeasible

/-!
# BIH-2236, blind cross-check (MH-1958)

Independent second formalization, from the claim and the corpus text only. Čl. 180 st. 1 (kidnapping: six months to five years) has
no graver form for a long or fatal kidnapping; čl. 179 st. 2 punishes an unlawful deprivation of liberty of over 30 days with two to
eight years, and st. 3 one that ends in death with at least five. Čl. 49 st. 1 binds the court to the limits laid down for the
offence. The witness sentences lie above the ceiling of čl. 180 st. 1, so mitigation (čl. 50, 51) does not touch them.

The two graver paragraphs are not alike. St. 2 names the fact ('protupravno lišenje slobode'), so it is compared on its own
(`conflict`). St. 3 grades 'krivično djelo iz stava 1. ovog člana'; where kidnapping takes the place of that offence, st. 3 goes
with it (`death_settled_if_grades_the_offence`), and the collision stands only on the literal reading (`death_conflict_literal`).
-/

namespace BihLaw.Findings.Bih2236CrossCheck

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

/-- One person's holding of one other person. -/
structure Situation where
  /-- 'protupravno' -/
  unlawful : Bool
  /-- 'zatvori, drži zatvorena ili ga na drugi način liši slobode kretanja' (čl. 179), 'oduzme' (čl. 180) -/
  deprived : Bool
  /-- 'ograniči slobodu kretanja' without taking it away (only čl. 180) -/
  onlyRestricted : Bool
  /-- 's ciljem da njega ili koga drugog prisili da što učini, ne učini ili trpi' -/
  aimToCoerce : Bool
  /-- how long it lasted, in full days -/
  days : Nat
  /-- 'učinjeno na okrutan način' -/
  cruel : Bool
  /-- 'teško narušeno zdravlje ili su nastupile druge teške posljedice', short of death -/
  graveConsequences : Bool
  /-- 'izgubila život' because of it -/
  died : Bool
  /-- the victim is a child (čl. 180 st. 2) -/
  child : Bool
  /-- threat to kill or gravely injure the hostage (čl. 180 st. 2) -/
  threatToKill : Bool
  /-- within a group of people (čl. 180 st. 2) -/
  inGroup : Bool

/-- Čl. 180 st. 1: 'Ko drugog protupravno zatvori, drži zatvorena ili mu na drugi način oduzme ili ograniči slobodu kretanja s ciljem
da njega ili koga drugog prisili da što učini, ne učini ili trpi, kaznit će se kaznom zatvora od šest mjeseci do pet godina'. Release
before the demand is met (st. 3) only lets the court remit the punishment ('može se'), so it is no exception. -/
def kidnapping : Norm Situation Months where
  source := kz "čl. 180 st. 1, čl. 49 st. 1"
  scope s := s.unlawful = true ∧ (s.deprived = true ∨ s.onlyRestricted = true) ∧ s.aimToCoerce = true
  exceptions := [{ source := kz "čl. 180 st. 2"
                   holds := fun s => s.child = true ∨ s.threatToKill = true ∨ s.inGroup = true }]
  deontic := .duty fun _ m => Band 6 60 m

/-- Čl. 179 st. 2: 'Ako je protupravno lišenje slobode trajalo duže od trideset dana ili je učinjeno na okrutan način ili je osobi …
teško narušeno zdravlje ili su nastupile druge teške posljedice, učinitelj će se kazniti kaznom zatvora od dvije do osam godina'.
If the victim died, st. 3 is the graver form. -/
def longDeprivation : Norm Situation Months where
  source := kz "čl. 179 st. 2, čl. 49 st. 1"
  scope s := s.unlawful = true ∧ s.deprived = true ∧ (30 < s.days ∨ s.cruel = true ∨ s.graveConsequences = true)
  exceptions := [{ source := kz "čl. 179 st. 3", holds := fun s => s.died = true }]
  deontic := .permission fun _ m => Band 24 96 m

/-- Čl. 179 st. 3, by its letter: 'Ako je zbog krivičnog djela iz stava 1. ovog člana osoba kojoj je protupravno lišena slobode
izgubila život, učinitelj će se kazniti kaznom zatvora najmanje pet godina'. -/
def fatalDeprivation : Norm Situation Months where
  source := kz "čl. 179 st. 3 i 1, čl. 43 st. 1, čl. 49 st. 1"
  scope s := s.unlawful = true ∧ s.deprived = true ∧ s.died = true
  deontic := .permission fun _ m => Band 60 240 m

/-- A person locks up a debtor, an adult, for 40 days to make them pay. No threat of death, no group, no cruelty. -/
def witness : Situation :=
  { unlawful := true, deprived := true, onlyRestricted := false, aimToCoerce := true, days := 40, cruel := false
    graveConsequences := false, died := false, child := false, threatToKill := false, inGroup := false }

/-- Only čl. 180: the same for two days. -/
def shortKidnapping : Situation := { witness with days := 2 }

/-- Only čl. 179: 40 days without the aim to force anybody to anything. -/
def noAim : Situation := { witness with aimToCoerce := false }

/-- The conditions cross: the aim against the length or the grave form. Restriction short of deprivation plays no part. -/
theorem unsettled : ¬ Settled kidnapping longDeprivation ∧ ¬ Settled longDeprivation kidnapping :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := shortKidnapping)
      (by simp [kidnapping, shortKidnapping, witness])
      (by simp [longDeprivation, shortKidnapping, witness]))
    (not_moreSpecific_of (t := noAim)
      (by simp [longDeprivation, noAim, witness])
      (by simp [kidnapping, noAim]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- A person locks up an adult debtor for 40 days to make them pay. It is a kidnapping (the aim) and an unlawful deprivation of liberty
of over 30 days. Čl. 179 st. 2 allows 84 months of prison; čl. 180 st. 1 stops at 60. -/
theorem conflict : GenuineConflict kidnapping longDeprivation := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, 84, ?_, ?_⟩, unsettled⟩
  · simp [kidnapping, witness]
  · simp [kidnapping, witness]
  · simp [longDeprivation, witness]
  · simp [longDeprivation, witness]
  · simp [Band]
  · simp [Band]

/-- The bands also part at the bottom: one year is within čl. 180 st. 1 and below the floor of čl. 179 st. 2. -/
theorem also_below_the_floor : Band 6 60 12 ∧ ¬ Band 24 96 12 := by simp [Band]

/-- The debtor dies in the cell because of it. -/
def fatal : Situation := { witness with died := true }

/-- Čl. 179 st. 3 read by its letter: the kidnapper who causes a death may get at least five years, up to 20, under čl. 179 and at
most five under čl. 180. The weaker of the two readings; `conflict` does not rest on it. -/
theorem death_conflict_literal : GenuineConflict kidnapping fatalDeprivation := by
  refine ⟨fatal, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, 84, ?_, ?_⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := witness) (by simp [kidnapping, witness]) (by simp [fatalDeprivation, witness]))
      (not_moreSpecific_of (t := { fatal with aimToCoerce := false })
        (by simp [fatalDeprivation, fatal, witness]) (by simp [kidnapping]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · simp [kidnapping, fatal, witness]
  · simp [kidnapping, fatal, witness]
  · simp [fatalDeprivation, fatal, witness]
  · simp [fatalDeprivation]
  · simp [Band]
  · simp [Band]

/-- Čl. 179 as a whole, st. 3 being only a grade of the offence of st. 1: the article's conditions are those of st. 1. -/
def deprivationArticle : Norm Situation Months :=
  { fatalDeprivation with
    scope := fun s => s.unlawful = true ∧ s.deprived = true
    deontic := .permission fun s m => if s.died = true then Band 60 240 m else m ≤ 36 }

/-- Kidnapping by taking away liberty: every such case is a case of čl. 179 st. 1, with the aim added. -/
def kidnappingByDeprivation : Norm Situation Months :=
  { kidnapping with scope := fun s => s.unlawful = true ∧ s.deprived = true ∧ s.aimToCoerce = true }

/-- Control: if st. 3 only grades the offence of st. 1, kidnapping, the special offence, displaces the article with it, and a death
is no collision. -/
theorem death_settled_if_grades_the_offence : Settled kidnappingByDeprivation deprivationArticle :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, h.2.1⟩, noAim, by simp [deprivationArticle, noAim, witness],
     by simp [kidnappingByDeprivation, noAim]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: were the one act two offences (čl. 54 st. 1), each would have its own sentence and both bands could be honoured. -/
theorem no_collision_if_two : ∃ a b : Months, Band 6 60 a ∧ Band 24 96 b :=
  ⟨12, 84, by simp [Band], by simp [Band]⟩

end BihLaw.Findings.Bih2236CrossCheck
