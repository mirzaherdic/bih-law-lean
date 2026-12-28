import BihLaw.Defeasible

/-!
# BIH-3631: light bodily injury of a spouse with a weapon or before a child: up to one year (Brčko Krivični zakon čl. 170 st. 2) vs three months to three years (čl. 218 st. 3). Rejected: čl. 170 st. 2 is special

Krivični zakon Brčko distrikta (19/20, consolidated text, with 3/24 and 14/24 applied in corpus/). Formalized in MH-2650.

Modelling choices.
* **St. 3 of čl. 218 is no offence of its own.** It grades 'krivičnog djela iz stavova 1 i 2 ovoga člana' by the tool or by the child who is present. So čl. 218 is one rule
  with a range that rises, as in BIH-2253, BIH-2255 and BIH-2261 (`docs/method/conflicts--fines-and-penalties.md`, "Two penalty bands for one act").
* **Every intended light injury of a spouse or partner is a case of čl. 218 st. 1.** Who intentionally injures them or harms their health endangers, by violence or reckless
  conduct, the 'tjelesnu cjelovitost ili duševno zdravlje' of a member of the family (čl. 2 st. 26). No article asks for repetition. An inference: the words do not say so.
  Čl. 218 also covers threats, insolence and economic harm. So čl. 170 st. 2 is strictly narrower than čl. 218 and displaces it, whatever the tool (`settled`).
* **The persons of čl. 170 st. 2** are different facts: a spouse, a partner one lives with, the other parent of one's child with whom one does not live. The case meets the
  first, which is compared by itself. A co-parent who never was a partner is not in the list of čl. 2 st. 26. With the persons compared whole the conditions would cross:
  `conflict_if_persons_whole`.
* Not taken either: st. 3 compared alone, apart from the offence it grades (`conflict_if_st3_alone`).
* One offence or two: the same body and the same act. Were they two, nothing would collide either (`no_collision_if_two`).
* Outside the situation: a grievous injury, a death or a child as the victim (čl. 218 st. 4, 5, 6).
* Conduct: the punishment determined. Prison has the general minimum of 30 days (čl. 43 st. 1), written as one month.
-/

namespace BihLaw.Findings.Bih3631

/-- Conduct: the punishment determined for the act. -/
inductive Punishment where
  | fine
  | prison (months : Nat)
  deriving DecidableEq, Repr

def prisonFromTo (lo hi : Nat) : Punishment → Prop
  | .fine => False
  | .prison m => lo ≤ m ∧ m ≤ hi

def fineOrPrisonTo (hi : Nat) : Punishment → Prop
  | .fine => True
  | .prison m => 1 ≤ m ∧ m ≤ hi

def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Krivični zakon Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24", article }

/-- The adult victim, as seen from the perpetrator. -/
inductive Victim where
  /-- 'bračnom partneru' -/
  | spouse
  /-- 'licu s kojom živi u vanbračnoj zajednici' -/
  | cohabitingPartner
  /-- 'roditelju svog djeteta s kojim ne živi u zajednici', who never was a spouse or partner -/
  | coParent
  /-- Another member of the family (čl. 2 st. 26). -/
  | otherFamily
  | stranger
  deriving DecidableEq, Repr

/-- Čl. 2 st. 26: 'bračni i vanbračni partner, … bivši bračni i vanbračni partner, … krvni srodnik u pravoj liniji, … životni partner …'. A parent of one's child is not named. -/
def Victim.family : Victim → Bool
  | .spouse | .cohabitingPartner | .otherFamily => true
  | .coParent | .stranger => false

/-- An intended act against one adult that causes no grievous injury and no death. -/
structure Case where
  victim : Victim
  /-- Lightly injured, or health lightly harmed (čl. 170 st. 1). -/
  injured : Bool
  /-- Peace, bodily integrity or mental health endangered by violence, insolent or reckless conduct in another way, or economic harm (čl. 218 st. 1). -/
  otherwiseEndangered : Bool
  /-- A weapon, a dangerous tool or another means fit to injure grievously (čl. 218 st. 3). -/
  weapon : Bool
  /-- Before a child (čl. 218 st. 3). -/
  beforeChild : Bool
  deriving Repr

def Graver (s : Case) : Prop := s.weapon = true ∨ s.beforeChild = true

/-- Čl. 218 st. 1: 'Ko nasiljem, drskim ili bezobzirnim ponašanjem ugrožava mir, tjelesnu cjelovitost ili duševno zdravlje člana svoje porodice, ili mu nanosi ekonomsku
štetu, kaznit će se novčanom kaznom ili kaznom zatvora do tri godine.' St. 2 has the same for a common household. St. 3: 'Ako je pri učinjenju krivičnog djela iz stavova 1
i 2 ovoga člana upotrijebljeno oružje, opasno oruđe ili drugo sredstvo … ili je krivično djelo iz stavova 1 i 2 učinjeno pred djetetom, … od tri mjeseca do tri godine.'

Conditions: a member of the family; an injury, or another act of st. 1. The range rises in the cases of st. 3. -/
def domestic : Norm Case Punishment :=
  { source := src "čl. 218 st. 1, 2, 3"
    scope := fun s => s.victim.family = true ∧ (s.injured = true ∨ s.otherwiseEndangered = true)
    deontic := .permission fun s p => (Graver s ∧ prisonFromTo 3 36 p) ∨ (¬ Graver s ∧ fineOrPrisonTo 36 p) }

/-- Čl. 170 st. 2: 'Ko krivično djelo iz stava 1 ovoga člana učini prema bračnom partneru ili licu s kojom živi u vanbračnoj zajednici ili roditelju svog djeteta s kojim ne
živi u zajednici, kaznit će se kaznom zatvora do jedne godine.' St. 1: 'Ko drugog lako tjelesno povrijedi ili mu zdravlje lako naruši'.

Conditions: an injury, and a victim for whom `p` holds. -/
def injuryOf (p : Victim → Prop) : Norm Case Punishment :=
  { source := src "čl. 170 st. 2"
    scope := fun s => p s.victim ∧ s.injured = true
    deontic := .duty fun _ x => prisonFromTo 1 12 x }

/-- The alternative the case meets: a spouse. -/
def spouseInjury : Norm Case Punishment := injuryOf (· = .spouse)

/-- All the persons of čl. 170 st. 2. -/
def partnerInjury : Norm Case Punishment := injuryOf fun v => v = .spouse ∨ v = .cohabitingPartner ∨ v = .coParent

/-- A husband cuts his wife's hand with a kitchen knife before their child; the injury is slight. -/
def witness : Case := ⟨.spouse, true, false, true, true⟩

/-- He threatens her with the knife and does not touch her: čl. 218 only. -/
def threatened : Case := ⟨.spouse, false, true, true, true⟩

/-- He hits her with his hand and no child is there: not st. 3. -/
def slap : Case := ⟨.spouse, true, false, false, false⟩

/-- He slightly injures the mother of his child, who never was his partner: čl. 170 st. 2 only. -/
def notFamily : Case := ⟨.coParent, true, false, true, true⟩

/-- Both articles have the witness in their conditions and the ranges differ: two years are within čl. 218 st. 3 and above čl. 170 st. 2. -/
theorem collide : Collide domestic spouseInjury witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    .prison 24, Or.inl ⟨Or.inl rfl, by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩

/-- Every light injury of a spouse is a case of čl. 218, and the threat falls under čl. 218 alone: čl. 170 st. 2 is the special rule and prevails. -/
theorem settled : Settled spouseInjury domestic :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun s h => ⟨by have h1 : s.victim = .spouse := h.1; rw [h1]; rfl, Or.inl h.2⟩, threatened, ⟨rfl, Or.inr rfl⟩, fun h => Bool.noConfusion h.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- So the two ranges are no genuine conflict in any situation. -/
theorem no_conflict : ¬ GenuineConflict domestic spouseInjury :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inr settled) h

/-- The same for a partner the perpetrator lives with. -/
theorem no_conflict_partner : ¬ GenuineConflict domestic (injuryOf (· = .cohabitingPartner)) := by
  have hs : Settled (injuryOf (· = .cohabitingPartner)) domestic :=
    settled_specialis_within_act rfl rfl rfl
      ⟨fun s h => ⟨by have h1 : s.victim = .cohabitingPartner := h.1; rw [h1]; rfl, Or.inl h.2⟩, threatened, ⟨rfl, Or.inr rfl⟩, fun h => Bool.noConfusion h.2⟩
      (fun _ h => h) (fun _ h => h) (fun _ h => h)
  exact fun ⟨_, h⟩ => not_genuine_of_settled (Or.inr hs) h

/-! ## Controls: the readings not taken -/

/-- Čl. 218 st. 3 as a rule of its own, apart from the offence it grades. -/
def graverDomestic : Norm Case Punishment :=
  { source := src "čl. 218 st. 3"
    scope := fun s => domestic.scope s ∧ Graver s
    deontic := .permission fun _ p => prisonFromTo 3 36 p }

/-- Then the conditions would cross (a slap without a child; a threat with a knife) and nothing would order the ranges. -/
theorem conflict_if_st3_alone : GenuineConflict graverDomestic spouseInjury :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, Or.inl rfl⟩, Or.inl rfl⟩, collide.2.1, .prison 24, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := threatened) ⟨⟨rfl, Or.inr rfl⟩, Or.inl rfl⟩ (fun h => Bool.noConfusion h.2))
      (not_moreSpecific_of (t := slap) ⟨rfl, rfl⟩ (fun h => h.2.elim (fun h => Bool.noConfusion h) (fun h => Bool.noConfusion h)))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- With all the persons of čl. 170 st. 2 compared at once, the parent of one's child who is no member of the family makes the conditions cross. -/
theorem conflict_if_persons_whole : GenuineConflict domestic partnerInjury :=
  ⟨witness,
    ⟨collide.1, Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl⟩, .prison 24, Or.inl ⟨Or.inl rfl, by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := threatened) ⟨rfl, Or.inr rfl⟩ (fun h => Bool.noConfusion h.2))
      (not_moreSpecific_of (t := notFamily) ⟨Or.inr (Or.inr rfl), rfl⟩ (fun h => Bool.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- A sentence determined for one of two offences in concurrence (čl. 54 st. 1): `domestic` tells whether it is the one for čl. 218. -/
structure Fixing where
  domestic : Bool
  punishment : Punishment

def domesticIfTwo : Norm Case Fixing :=
  { source := src "čl. 218 st. 3", scope := graverDomestic.scope
    deontic := .permission fun _ f => f.domestic = true ∧ prisonFromTo 3 36 f.punishment }

def injuryIfTwo : Norm Case Fixing :=
  { source := src "čl. 170 st. 2", scope := spouseInjury.scope
    deontic := .duty fun _ f => f.domestic = false → prisonFromTo 1 12 f.punishment }

theorem no_collision_if_two (s : Case) : ¬ Collide domesticIfTwo injuryIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3631
