import BihLaw.Defeasible

/-!
# BIH-3528, blind cross-check (MH-2549)

Independent second formalization, from the claim and the corpus text only. Čl. 132 st. 1 punishes an intended grievous bodily injury,
čl. 190 st. 3 domestic violence against a child. The court keeps to the range of the offence (čl. 52 st. 1). The sentence used lies above a
ceiling, so mitigation does not matter. The conflict stands only if the beating is one offence; čl. 34 speaks for two (last control).
-/

namespace BihLaw.Findings.Bih3528CrossCheck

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
  deontic := .permission fun _ p => Prison 24 120 p

/-- Čl. 132 st. 1: 'Ko drugog teško tjelesno povrijedi ili mu zdravlje teško naruši, kazniće se kaznom zatvora od jedne do pet godina.'
Intent: st. 4 punishes negligence apart. St. 2, 3 and 5 have ranges of their own. -/
def grievousInjury : Norm Situation Penalty where
  source := kz "čl. 132 st. 1, čl. 52 st. 1"
  scope s := s.injury = .grievous ∧ s.intended = true
  exceptions :=
    [{ source := kz "čl. 132 st. 2", holds := fun s => s.hatred = true },
     { source := kz "čl. 132 st. 3", holds := fun s => s.death = true },
     { source := kz "čl. 132 st. 5", holds := fun s => s.provoked = true }]
  deontic := .duty fun _ p => Prison 12 60 p

/-- A parent beats their ten-year-old child and breaks its arm, as intended. -/
def witness : Situation :=
  { injury := .grievous, intended := true, domesticAct := true, family := true, age := 10, childPresent := false, weapon := false
    hatred := false, provoked := false, death := false }

/-- Only čl. 132: a stranger is injured. -/
def stranger : Situation := { witness with family := false }

/-- Only čl. 190: the child is threatened or struck without injury. -/
def noInjury : Situation := { witness with injury := .none, intended := false }

theorem unsettled : ¬ Settled domesticViolence grievousInjury ∧ ¬ Settled grievousInjury domesticViolence :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := noInjury)
      (by simp [domesticViolence, noInjury, witness]) (by simp [grievousInjury, noInjury, witness]))
    (not_moreSpecific_of (t := stranger)
      (by simp [grievousInjury, stranger, witness]) (by simp [domesticViolence, stranger, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The parent injured the child grievously (čl. 132 st. 1) by violence against a child of the family (čl. 190 st. 3, ground of the child).
Seven years lie in the range of čl. 190 st. 3 and above that of čl. 132 st. 1. Rests on the reading that this is one offence. -/
theorem conflict : GenuineConflict domesticViolence grievousInjury := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, .prison 84, ?_, ?_⟩, unsettled⟩ <;>
    simp [domesticViolence, grievousInjury, witness, Prison]

/-- Control: with no child as victim or present, čl. 34 keeps an intended grievous injury out of čl. 190 st. 3, so nothing collides. -/
theorem no_conflict_without_child (s : Situation) (ha : ¬ s.age < 18) (hp : s.childPresent = false) :
    ¬ GenuineConflictAt domesticViolence grievousInjury s := by
  rintro ⟨⟨hd, hg, _⟩, _⟩
  rcases hd.1.2.2 with h | h | h
  · exact ha h
  · rw [hp] at h; cases h
  · rw [hg.1.2] at h; exact absurd h.2 (by decide)

/-- Control, and the weak point: the ground of the child does not take in the grievous injury, and čl. 34 leaves an intended one to its own
offence. If the act is therefore two offences (čl. 56 st. 1), a sentence in each range honours both. -/
theorem no_collision_if_two : ∃ a b : Penalty, Prison 24 120 a ∧ Prison 12 60 b :=
  ⟨.prison 84, .prison 36, by simp [Prison], by simp [Prison]⟩

end BihLaw.Findings.Bih3528CrossCheck
