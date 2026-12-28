import BihLaw.Defeasible

/-!
# BIH-3630, blind cross-check (MH-2722)

Independent second formalization, from the claim and the corpus text only. Čl. 170 st. 1 punishes whoever lightly injures another person;
čl. 218 st. 4 punishes domestic violence (st. 1 to 3) against a child.

Čl. 49 st. 1 binds the court to 'granicama koje su zakonom propisane za to krivično djelo': each provision allows every sentence of its
range and forbids every other. Prison lasts from 30 days to 20 years (čl. 43 st. 1); 30 days are written as one month. Čl. 50 and 51 lower
a minimum and never lift a maximum.
-/

namespace BihLaw.Findings.Bih3630CrossCheck

/-- Krivični zakon Brčko distrikta BiH, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law
    act := "Krivični zakon Brčko distrikta Bosne i Hercegovine"
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24"
    article }

/-- The least prison sentence once čl. 51 st. 1 is applied to a minimum of `m` months: from ten years down to five years (a), from three
years to one (b), from two years to six months (c), from one year to three months (d), below one year to 30 days (e). A minimum between
these steps goes with the step below it. -/
def mitigatedFloor (m : Nat) : Nat :=
  if 120 ≤ m then 60 else if 36 ≤ m then 12 else if 24 ≤ m then 6 else if 12 ≤ m then 3 else 1

/-- What the court imposes: a fine in daily amounts (čl. 47) or prison in months. -/
inductive Sentence where
  | fine (days : Nat)
  | prison (months : Nat)

/-- The sentence lies in the range of the provision: a fine of 5 to 360 daily amounts (čl. 47 st. 2) only where `fine` says that the provision
lays one down, prison from `lo` to `hi` months, with the minimum lowered where čl. 50 is met. Čl. 51 st. 1 puts a fine in the place of
prison only where no minimum is laid down (f), so never where a provision asks for prison 'od …'. -/
def InRange (mitigating fine : Bool) (lo hi : Nat) : Sentence → Prop
  | .fine d => fine = true ∧ 5 ≤ d ∧ d ≤ 360
  | .prison p => (if mitigating then mitigatedFloor lo else lo) ≤ p ∧ p ≤ hi

/-- How the act of čl. 218 st. 1 is done. -/
inductive Manner where
  /-- 'nasiljem' -/
  | violence
  /-- 'drskim ili bezobzirnim ponašanjem' -/
  | insolent
  /-- none of these -/
  | other
  deriving DecidableEq

/-- One intended act of one adult against one person. -/
structure Situation where
  /-- the victim's age in full years -/
  victimAge : Nat
  /-- the victim is a 'član porodice' of the offender (čl. 2 st. 26: 'krvni srodnik u pravoj liniji', …) -/
  familyMember : Bool
  /-- spouse, unmarried partner or parent of the offender's child (čl. 170 st. 2) -/
  partner : Bool
  manner : Manner
  /-- 'lako tjelesno povrijedi ili mu zdravlje lako naruši' -/
  lightInjury : Bool
  /-- 'ugrožava mir, tjelesnu cjelovitost ili duševno zdravlje' -/
  endangers : Bool
  /-- 'nanosi ekonomsku štetu' -/
  economicHarm : Bool
  /-- 'teško tjelesno ozlijeđen ili mu je zdravlje teško narušeno' (čl. 169, čl. 218 st. 4, first ground) -/
  graveInjury : Bool
  /-- the act caused the death of the family member (čl. 218 st. 5) -/
  death : Bool
  /-- 'naročito olakšavajuće okolnosti' (čl. 50) -/
  mitigating : Bool

/-- A child: 'lice koje nije navršilo 18 godina života' (čl. 2 st. 13). -/
def Situation.child (s : Situation) : Prop := s.victimAge < 18

/-- Čl. 218 st. 1: 'Ko nasiljem, drskim ili bezobzirnim ponašanjem ugrožava mir, tjelesnu cjelovitost ili duševno zdravlje člana svoje
porodice, ili mu nanosi ekonomsku štetu'. St. 2 (common household) and 3 (weapon, before a child) are cases of it. -/
def Situation.domesticViolence (s : Situation) : Prop :=
  s.familyMember = true ∧ ((s.manner ≠ .other ∧ s.endangers = true) ∨ s.economicHarm = true)

/-- Čl. 170 st. 1: 'Ko drugog lako tjelesno povrijedi ili mu zdravlje lako naruši, kaznit će se novčanom kaznom ili kaznom zatvora do jedne
godine.' St. 2 has a range of its own for a partner. St. 3 (release from punishment on provocation) leaves the range as it is. -/
def lightInjury : Norm Situation Sentence where
  source := kz "čl. 170 st. 1, čl. 47 st. 2, čl. 49 st. 1"
  scope s := s.lightInjury = true
  exceptions := [{ source := kz "čl. 170 st. 2", holds := fun s => s.partner = true }]
  deontic := .permission fun s => InRange s.mitigating true 1 12

/-- Čl. 218 st. 4: 'Ako je krivičnim djelom iz stavova od 1 do 3 ovoga člana član porodice teško tjelesno ozlijeđen ili mu je zdravlje teško
narušeno, ili ako je krivično djelo iz stavova od 1 do 3 ovoga člana počinjeno prema djetetu, učinilac će se kazniti kaznom zatvora od jedne
do pet godina.' Death has st. 5. -/
def violenceAgainstChild : Norm Situation Sentence where
  source := kz "čl. 218 st. 4 u vezi sa st. 1, čl. 2 st. 13 i 26, čl. 49 st. 1"
  scope s := s.domesticViolence ∧ (s.graveInjury = true ∨ s.child)
  exceptions := [{ source := kz "čl. 218 st. 5", holds := fun s => s.death = true }]
  deontic := .duty fun s => InRange s.mitigating false 12 60

/-- A father beats his daughter of ten with his hand and leaves bruises: a light injury, inflicted by violence that endangers the bodily
integrity of a blood relative in the direct line who is a child. -/
def witness : Situation :=
  { victimAge := 10, familyMember := true, partner := false, manner := .violence, lightInjury := true, endangers := true
    economicHarm := false, graveInjury := false, death := false, mitigating := false }

/-- Only čl. 170: the injured person is a stranger. -/
def stranger : Situation := { witness with familyMember := false }

/-- Only čl. 218: the violence endangers the child and leaves no injury. -/
def noInjury : Situation := { witness with lightInjury := false }

/-- The conditions cross within one act, with no clause on priority. -/
theorem unsettled : ¬ Settled lightInjury violenceAgainstChild ∧ ¬ Settled violenceAgainstChild lightInjury :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := stranger) (by simp [lightInjury, stranger, witness])
      (by simp [violenceAgainstChild, Situation.domesticViolence, stranger, witness]))
    (not_moreSpecific_of (t := noInjury)
      (by simp [violenceAgainstChild, Situation.domesticViolence, Situation.child, noInjury, witness])
      (by simp [lightInjury, noInjury, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem applies_both (m : Bool) : lightInjury.applies { witness with mitigating := m } ∧
    violenceAgainstChild.applies { witness with mitigating := m } := by
  simp [Norm.applies, lightInjury, violenceAgainstChild, Situation.domesticViolence, Situation.child, witness]

/-- The father who bruises his daughter: čl. 170 st. 1 lets the court impose a fine, čl. 218 st. 4 asks for at least a year of prison.
Mitigating circumstances (`m`) change nothing: they lower the year to three months and never to a fine. -/
theorem genuine_at (m : Bool) : GenuineConflictAt lightInjury violenceAgainstChild { witness with mitigating := m } :=
  ⟨⟨(applies_both m).1, (applies_both m).2, .fine 100, by simp [InRange], by simp [InRange]⟩, unsettled⟩

theorem conflict : GenuineConflict lightInjury violenceAgainstChild := ⟨_, genuine_at false⟩

/-- Control: the two ranges touch at exactly one year, so the pair is a permission against a duty and not two duties. -/
theorem one_year_honours_both : InRange false true 1 12 (.prison 12) ∧ InRange false false 12 60 (.prison 12) := by simp [InRange]

/-- Control: a partner's injury has čl. 170 st. 2, and čl. 170 st. 1 then meets nothing. -/
theorem no_collision_if_partner (s : Situation) (h : s.partner = true) : ¬ Collide lightInjury violenceAgainstChild s :=
  not_collide_of_defeated_left ⟨_, List.mem_singleton.2 rfl, h⟩

/-- Control: were the one act two offences (čl. 54 st. 1), each range would bound its own sentence. -/
theorem no_collision_if_two : ∃ a b, InRange false true 1 12 a ∧ InRange false false 12 60 b :=
  ⟨.fine 100, .prison 18, by simp [InRange]⟩

end BihLaw.Findings.Bih3630CrossCheck
