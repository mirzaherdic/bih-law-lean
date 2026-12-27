import BihLaw.Defeasible

/-!
# BIH-3529, blind cross-check (MH-2549)

Independent second formalization, from the claim and the corpus text only. Čl. 131 st. 1 punishes a light bodily injury, čl. 190 st. 3
domestic violence against a child. The court keeps to the range of the offence (čl. 52 st. 1). At most one year against at least two: no
sentence meets both, unless the minimum is mitigated (čl. 53, čl. 54 st. 1 tač. 5), so the case has no ground for that.
-/

namespace BihLaw.Findings.Bih3529CrossCheck

/-- The Krivični zakonik Republike Srpske, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .rs, rank := .law
    act := "Krivični zakonik Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23"
    article }

/-- The main punishment for one offence (čl. 44 st. 4). -/
inductive Penalty where
  /-- 'novčana kazna' -/
  | fine
  /-- 'kazna zatvora', in months -/
  | prison (months : Nat)
  deriving DecidableEq

/-- A range of prison, in months. A limit the article does not name is that of čl. 46 st. 1: 'Kazna zatvora ne može biti kraća od tri
mjeseca, ni duža od trideset godina.' -/
def Prison (lo hi : Nat) : Penalty → Prop
  | .fine => False
  | .prison m => lo ≤ m ∧ m ≤ hi

/-- The bodily harm done. -/
inductive Injury where
  | none
  /-- 'tjelesno povrijedi ili mu naruši zdravlje' (čl. 131 st. 1) -/
  | light
  /-- 'teško tjelesno povrijedi ili mu zdravlje teško naruši' (čl. 132 st. 1) -/
  | grievous
  /-- the consequences of čl. 132 st. 2: danger to life, loss of an important organ, … -/
  | gravest
  deriving DecidableEq

structure Situation where
  injury : Injury
  /-- the injury was intended -/
  intended : Bool
  /-- the act endangers the victim's peace, bodily integrity or mental health by violence, a threat to life or body, or insolent or
  ruthless conduct (čl. 190 st. 1) -/
  domesticAct : Bool
  /-- the victim is a member of the perpetrator's family or family community (čl. 190 st. 6) -/
  family : Bool
  /-- completed years of the victim; a 'dijete' as victim has not completed eighteen (čl. 123 st. 1 tač. 7) -/
  age : Nat
  /-- done 'u prisustvu djeteta' -/
  childPresent : Bool
  /-- done with a weapon, dangerous tool or other means fit to injure gravely (čl. 131 st. 2) -/
  weapon : Bool
  /-- done from hatred (čl. 132 st. 2) -/
  hatred : Bool
  /-- done 'na mah', provoked by the injured person (čl. 132 st. 5) -/
  provoked : Bool
  /-- the victim died of the act (čl. 132 st. 3, čl. 190 st. 4) -/
  death : Bool
  /-- grounds for a sentence below the range (čl. 53): 'osobito olakšavajuće okolnosti', … -/
  mitigated : Bool

/-- Čl. 190 st. 3 with st. 1: 'Ko primjenom nasilja, … ugrožava spokojstvo, tjelesni integritet ili duševno zdravlje člana svoje porodice …';
'Ako je usljed djela iz st. 1. i 2. ovog člana nastupila teška tjelesna povreda ili teško narušavanje zdravlja ili su djela učinjena prema
djetetu ili u prisustvu djeteta, učinilac će se kazniti kaznom zatvora od dvije do deset godina.' The ground of the grievous injury is
limited by čl. 34: for an intended consequence the graver penalty may be imposed only 'ako time nisu ostvarena obilježja nekog drugog
krivičnog djela', and an intended grievous injury is čl. 132. The ground of the child stands apart from it. -/
def domesticViolence : Norm Situation Penalty where
  source := kz "čl. 190 st. 3 (st. 1, 6), čl. 34, čl. 52 st. 1"
  scope s := s.domesticAct = true ∧ s.family = true ∧
    (s.age < 18 ∨ s.childPresent = true ∨ ((s.injury = .grievous ∨ s.injury = .gravest) ∧ s.intended = false))
  exceptions := [{ source := kz "čl. 190 st. 4", holds := fun s => s.death = true }]
  deontic := .duty fun s p => Prison (if s.mitigated then 12 else 24) 120 p

/-- Čl. 131 st. 1: 'Ko drugoga tjelesno povrijedi ili mu naruši zdravlje, kazniće se novčanom kaznom ili kaznom zatvora do jedne godine.'
Intent is needed: no paragraph punishes negligence. St. 2 takes the use of a weapon. St. 3 (prosecution on a motion) does not touch the
range; the motion is taken as made. -/
def lightInjury : Norm Situation Penalty where
  source := kz "čl. 131 st. 1, čl. 52 st. 1"
  scope s := s.injury = .light ∧ s.intended = true
  exceptions := [{ source := kz "čl. 131 st. 2", holds := fun s => s.weapon = true }]
  deontic := .duty fun _ p => p = .fine ∨ Prison 3 12 p

/-- A parent beats their ten-year-old child with bare hands and bruises it. -/
def witness : Situation :=
  { injury := .light, intended := true, domesticAct := true, family := true, age := 10, childPresent := false, weapon := false
    hatred := false, provoked := false, death := false, mitigated := false }

/-- Only čl. 131: a stranger is injured. -/
def stranger : Situation := { witness with family := false }

/-- Only čl. 190: the child is threatened or struck without injury. -/
def noInjury : Situation := { witness with injury := .none, intended := false }

theorem unsettled : ¬ Settled lightInjury domesticViolence ∧ ¬ Settled domesticViolence lightInjury :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := stranger)
      (by simp [lightInjury, stranger, witness]) (by simp [domesticViolence, stranger, witness]))
    (not_moreSpecific_of (t := noInjury)
      (by simp [domesticViolence, noInjury, witness]) (by simp [lightInjury, noInjury, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The parent injured the child lightly (čl. 131 st. 1) by violence against a child of the family (čl. 190 st. 3). A fine or at most one
year against at least two years: no sentence meets both. -/
theorem conflict : GenuineConflict lightInjury domesticViolence := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ?_⟩, unsettled⟩
  · simp [lightInjury, witness]
  · simp [lightInjury, witness]
  · simp [domesticViolence, witness]
  · simp [domesticViolence, witness]
  · intro p
    cases p with
    | fine => simp [Prison]
    | prison m => simp [Prison, witness]; omega

/-- Control: with grounds for mitigation one year of prison meets both. -/
theorem compatible_if_mitigated : Prison 3 12 (.prison 12) ∧ Prison 12 120 (.prison 12) := by
  simp [Prison]

/-- Control: were the act two offences (čl. 56 st. 1), a sentence in each range would honour both. The bodily integrity čl. 190 st. 1 names
is the good čl. 131 protects, and čl. 34 has no part here: čl. 190 does not name a light injury as a graver consequence. -/
theorem no_collision_if_two : ∃ a b : Penalty, (a = .fine ∨ Prison 3 12 a) ∧ Prison 24 120 b :=
  ⟨.prison 6, .prison 30, by simp [Prison], by simp [Prison]⟩

end BihLaw.Findings.Bih3529CrossCheck
