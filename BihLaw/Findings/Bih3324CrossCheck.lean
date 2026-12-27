import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3324, cross-check (MH-2498): the fine for a weapon at a peaceful assembly in Tuzlanski kanton

Written from the claim and the articles in `corpus/`, before the first module was opened.

Zakon o javnom okupljanju (Službene novine Tuzlanskog kantona 1/12, 11/15) čl. 41: 'Novčanom kaznom od 150 KM do 450 KM kaznit će se za
prekršaj fizička osoba, ako: a) kao učesnik mirnog okupljanja, kao i osoba koje se kreće prema mjestu održavanja mirnog okupljanja,
nosi oružje ili predmete pogodne za nanošenje tjelesnih povreda ili alkoholna pića (članak 22. stavak (1))'.
Zakon o oružju i municiji (Službene novine Tuzlanskog kantona 3/25, 10/26) čl. 74 st. 1: 'Novčanom kaznom od 1.000,00 KM do 1.500,00 KM
kaznit će se fizička osoba za prekršaj, ako: … j) nosi oružje na javnim, vjerskim i sportskim okupljanjima u školama i školskim
dvorištima, zdravstvenim i javnim ustanovama …, kao i na drugim mjestima ili objektima gdje je znakom javno istaknuta zabrana nošenja
oružja (članak 36. stavak (5))'.

Modelling choices.
* **One misdemeanour.** Both laws are the canton's. Čl. 22 st. 1 and čl. 36 st. 5 forbid the same person the same carrying of the same
  weapon at the same gathering: one rule stated twice, so FBiH Zakon o prekršajima čl. 24 (a fine for each of several misdemeanours)
  has nothing to join, and both ranges bound one fine. If they were two, nothing would collide (`no_collision_if_two`).
* **Item j as a list.** The item has no comma or 'te' between 'okupljanjima' and 'u školama'. It punishes the breach of čl. 36 st. 5, which
  has 'na javnim, vjerskim i sportskim okupljanjima, …, te u odgojno-obrazovnim ustanovama …': gatherings and places are separate cases.
  Read as gatherings in those places only, the conditions would cross and the later law would prevail (`settled_if_only_in_listed_places`).
* **Public gathering.** A peaceful assembly is one kind of 'javno okupljanje' (Zakon o javnom okupljanju čl. 2, 8).
* **'Oružje'** is a class, compared whole: čl. 36 st. 5 bans every weapon, as čl. 22 st. 1 does (čl. 3 st. 1: 'svako vatreno oružje i oružje
  koje nije vatreno').
* **Which case of čl. 41 tač. a.** The participant and the person on the way to the assembly are different facts, joined by 'kao i', as are
  weapons, other objects and alcohol. They are compared one by one: the norm below is the case of the participant with a weapon.
  Taken together with the person on the way, who is not yet at a gathering, the conditions would cross and the later law would
  prevail (`settled_if_compared_whole`).
* **Priority.** The participant's case is strictly narrower (public gatherings are also events and other forms, and item j has places
  besides) and in force since 25. 2. 2012 (published 17. 2. 2012, čl. 45; 11/15 left čl. 41 alone); the weapons law is in force since
  19. 3. 2025 (published 17. 2. 2025, čl. 91; 10/26 left čl. 74 alone). *Specialis* and *posterior* point opposite ways. The weapons law
  ended only the older weapons law (čl. 90).
* Čl. 5 st. 1 of the gathering law ('Samo ovim zakonom mogu se propisati ograničenja …') speaks to lawmakers. Read as a clause of priority
  it would not settle the pair either (`conflict_with_clause`).
* Weapons of the army, the police and other state bodies are outside the weapons law (čl. 4 st. 3), and carrying for a shooting
  competition outside the ban (čl. 36 st. 5): exceptions.
* Kind: one law allows the court a fine from 1.000 to 1.500 KM, the other keeps it between 150 and 450 KM. The ranges have no common
  amount, so they also collide as two duties (`conflict_as_duties`). Mitigation (FBiH Zakon o prekršajima čl. 19) lowers a floor, never
  lifts the ceiling of 450 KM.
-/

namespace BihLaw.Findings.Bih3324CrossCheck

/-- The kinds of public gathering (Zakon o javnom okupljanju čl. 2). -/
inductive Kind where
  /-- 'mirna okupljanja i javni protesti' (čl. 8) -/
  | peacefulAssembly
  /-- 'javne priredbe' (čl. 29) -/
  | publicEvent
  /-- 'drugi oblici okupljanja': religious, sports and other (čl. 35) -/
  | otherForm
  deriving DecidableEq, Repr

/-- What the person has to do with the gathering. -/
inductive Role where
  | participant
  | onTheWay
  | none
  deriving DecidableEq, Repr

/-- A person who may be carrying a weapon. -/
structure Case where
  naturalPerson : Bool
  /-- The person carries a weapon. -/
  weapon : Bool
  /-- The person's part in the gathering `kind`. -/
  role : Role
  kind : Kind
  /-- The person is in a school, institution, place of worship, restaurant or another place listed in item j. -/
  listedPlace : Bool
  /-- The weapon is for the needs of the army, the police or another state body (čl. 4 st. 3). -/
  officialWeapon : Bool
  /-- It is carried for a sports shooting competition (čl. 36 st. 5). -/
  shootingCompetition : Bool
  deriving Repr

/-- The fine the court imposes, in KM. -/
abbrev FineKM := Nat

def gatheringLaw (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o javnom okupljanju",
    gazette := "Službene novine Tuzlanskog kantona 1/12, 11/15", article }

def weaponsLaw (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o oružju i municiji",
    gazette := "Službene novine Tuzlanskog kantona 3/25, 10/26", article }

/-- Čl. 74 st. 1 tač. j (quoted above) with čl. 36 st. 5: 'Zabranjeno je nošenje oružja na javnim, vjerskim i sportskim okupljanjima, osim
u svrhu sportskog streljačkog natjecanja, te u odgojno-obrazovnim ustanovama …'. Conditions: a natural person carrying a weapon at a public
gathering, or in a listed place. Exceptions: čl. 4 st. 3 and the shooting competition. Allowed: a fine from 1.000 to 1.500 KM. -/
def weaponsFine : Norm Case FineKM :=
  { source := weaponsLaw "čl. 74 st. 1 tač. j, čl. 36 st. 5"
    enacted := 20250319
    scope := fun s => s.naturalPerson = true ∧ s.weapon = true ∧ (s.role = .participant ∨ s.listedPlace = true)
    exceptions := [
      { source := weaponsLaw "čl. 4 st. 3", holds := fun s => s.officialWeapon = true },
      { source := weaponsLaw "čl. 36 st. 5", holds := fun s => s.shootingCompetition = true }]
    deontic := .permission fun _ c => 1000 ≤ c ∧ c ≤ 1500 }

/-- Čl. 41 tač. a (quoted above) with čl. 22 st. 1: 'Učesnicima mirnog okupljanja, kao i osobama koje se kreću prema mjestu održavanja mirnog
okupljanja, zabranjeno je nositi oružje …'. Conditions: a natural person, participant of a peaceful assembly, carrying a weapon.
Compliant: a fine from 150 to 450 KM. -/
def gatheringFine : Norm Case FineKM :=
  { source := gatheringLaw "čl. 41 tač. a, čl. 22 st. 1"
    enacted := 20120225
    scope := fun s => s.naturalPerson = true ∧ s.weapon = true ∧ s.role = .participant ∧ s.kind = .peacefulAssembly
    deontic := .duty fun _ c => 150 ≤ c ∧ c ≤ 450 }

/-- A protester with a pistol in a town square. -/
def witness : Case :=
  { naturalPerson := true, weapon := true, role := .participant, kind := .peacefulAssembly, listedPlace := false,
    officialWeapon := false, shootingCompetition := false }

/-- A visitor with a pistol at a concert: only item j. -/
def concert : Case := { witness with kind := .publicEvent }

/-- A person with a pistol walking towards the assembly: only čl. 41. -/
def walker : Case := { witness with role := .onTheWay }

theorem weapons_applies : weaponsFine.applies witness := by
  refine ⟨⟨rfl, rfl, Or.inl rfl⟩, ?_⟩
  intro e he
  simp only [weaponsFine, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl <;> simp [witness]

theorem gathering_applies : gatheringFine.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩

theorem collide : Collide weaponsFine gatheringFine witness :=
  ⟨weapons_applies, gathering_applies, 1000, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩

theorem gathering_special : PrevailsBy .specialis gatheringFine weaponsFine :=
  ⟨rfl, rfl, fun _ ⟨hn, hw, hr, _⟩ => ⟨hn, hw, Or.inl hr⟩,
    concert, ⟨rfl, rfl, Or.inl rfl⟩, fun h => Kind.noConfusion h.2.2.2⟩

theorem weapons_later : PrevailsBy .posterior weaponsFine gatheringFine :=
  ⟨rfl, rfl, by simp [weaponsFine, gatheringFine, weaponsLaw, gatheringLaw], by decide, by decide⟩

/-- The witness: a participant of a peaceful protest in a town square of the canton carries a pistol. The weapons law lets the court fine
the participant 1.000 KM, the gathering law no more than 450 KM. The gathering law's rule is the narrower and the older one, so the two
rules of priority point opposite ways. -/
theorem conflict : GenuineConflict weaponsFine gatheringFine :=
  ⟨witness, collide, (unsettled_specialis_posterior gathering_special weapons_later).symm⟩

/-! ## Other readings -/

/-- Item j as a duty to keep the fine within its range. -/
def weaponsRange : Norm Case FineKM :=
  { weaponsFine with deontic := .duty fun _ c => 1000 ≤ c ∧ c ≤ 1500 }

/-- The two ranges have no amount in common. -/
theorem conflict_as_duties : GenuineConflict weaponsRange gatheringFine := by
  refine ⟨witness, ⟨weapons_applies, gathering_applies, ?_⟩,
    (unsettled_specialis_posterior (a := gatheringFine) (b := weaponsRange) gathering_special weapons_later).symm⟩
  intro c ⟨h, h'⟩
  exact absurd (Nat.le_trans h.1 h'.2) (by decide)

/-- Čl. 5 st. 1 of the gathering law read as a clause of priority over other laws. -/
def gatheringWithClause : Norm Case FineKM := { gatheringFine with overrides := fun _ => True }

theorem conflict_with_clause : GenuineConflict weaponsFine gatheringWithClause :=
  ⟨witness, collide,
    (unsettled_specialis_posterior (a := gatheringWithClause) (b := weaponsFine) gathering_special weapons_later).symm⟩

/-- A later norm whose conditions cross with an earlier one of the same legal order and rank, no clause given, prevails. -/
theorem later_settles {a b : Norm Case FineKM} (hpost : PrevailsBy .posterior a b) (hba : ¬ MoreSpecific b a)
    (hsup : ¬ PrevailsBy .superior b a) (hex : ¬ PrevailsBy .express b a) : Settled a b := by
  refine ⟨⟨.posterior, rfl, hpost⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact hba h.2.2
  | posterior => exact Nat.lt_asymm h.2.2.2.2 hpost.2.2.2.2
  | superior => exact hsup h
  | express => exact hex h

/-- Čl. 41 tač. a with the person on the way to the assembly in the same norm. -/
def gatheringWhole : Norm Case FineKM :=
  { gatheringFine with
    scope := fun s => s.naturalPerson = true ∧ s.weapon = true ∧ (s.role = .participant ∨ s.role = .onTheWay) ∧
      s.kind = .peacefulAssembly }

/-- Compared whole, čl. 41 tač. a also covers the person on the way; it is then not narrower, and the later law prevails. -/
theorem settled_if_compared_whole : Settled weaponsFine gatheringWhole := by
  refine later_settles weapons_later ?_ ?_ ?_
  · refine not_moreSpecific_of (t := walker) ⟨rfl, rfl, Or.inr rfl, rfl⟩ ?_
    simp [weaponsFine, walker, witness]
  · simp [PrevailsBy, StateConstitutionOver, gatheringWhole, gatheringFine, weaponsFine, gatheringLaw, weaponsLaw,
      Rank.Above, Rank.level]
  · simp [PrevailsBy, gatheringWhole, gatheringFine, weaponsFine]

/-- Item j read as gatherings held in the listed places only. -/
def weaponsNarrow : Norm Case FineKM :=
  { weaponsFine with
    scope := fun s => s.naturalPerson = true ∧ s.weapon = true ∧ s.role = .participant ∧ s.listedPlace = true }

/-- So read, the protest in the square is outside item j, the conditions cross, and the later law prevails where both apply. -/
theorem settled_if_only_in_listed_places : Settled weaponsNarrow gatheringFine := by
  refine later_settles weapons_later ?_ ?_ ?_
  · refine not_moreSpecific_of (t := witness) ⟨rfl, rfl, rfl, rfl⟩ ?_
    simp [weaponsNarrow, witness]
  · simp [PrevailsBy, StateConstitutionOver, gatheringFine, weaponsNarrow, weaponsFine, gatheringLaw, weaponsLaw,
      Rank.Above, Rank.level]
  · simp [PrevailsBy, gatheringFine, weaponsNarrow, weaponsFine]

/-- A fine fixed for one of two misdemeanours (FBiH Zakon o prekršajima čl. 24 st. 1). -/
structure Fixing where
  underWeaponsLaw : Bool
  amount : FineKM
  deriving Repr

def weaponsFineIfTwo : Norm Case Fixing :=
  { source := weaponsFine.source, enacted := weaponsFine.enacted, scope := weaponsFine.scope, exceptions := weaponsFine.exceptions
    deontic := .permission fun _ f => f.underWeaponsLaw = true ∧ 1000 ≤ f.amount ∧ f.amount ≤ 1500 }

def gatheringFineIfTwo : Norm Case Fixing :=
  { source := gatheringFine.source, enacted := gatheringFine.enacted, scope := gatheringFine.scope
    deontic := .duty fun _ f => f.underWeaponsLaw = false → 150 ≤ f.amount ∧ f.amount ≤ 450 }

/-- Were they two misdemeanours, each range would bound its own fine. -/
theorem no_collision_if_two (s : Case) : ¬ Collide weaponsFineIfTwo gatheringFineIfTwo s := by
  intro ⟨_, _, f, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3324CrossCheck
