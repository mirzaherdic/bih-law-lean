import BihLaw.Defeasible

/-!
# BIH-3530, blind cross-check (MH-2546)

Independent second formalization, from the claim and the corpus text only. Čl. 187 st. 2 and čl. 190 st. 3 both punish the parent who
ill-treats the own child by violence. The court must keep to the range of the offence (čl. 52 st. 1). The sentence used lies above a ceiling,
so mitigation (čl. 53, 54) does not matter; it is also above seven and a half years, the most a continued offence of čl. 187 st. 2 allows
(čl. 57 st. 5).
-/

namespace BihLaw.Findings.Bih3530CrossCheck

/-- The Krivični zakonik Republike Srpske, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .rs, rank := .law
    act := "Krivični zakonik Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23"
    article }

/-- The main punishment for the one offence (čl. 44 st. 1, 2 and 4). -/
inductive Penalty where
  /-- 'novčana kazna' as the main punishment -/
  | fine
  /-- 'kazna zatvora', in months -/
  | prison (months : Nat)
  deriving DecidableEq

/-- Prison alone, between two limits in months. -/
def Prison (lo hi : Nat) : Penalty → Prop
  | .fine => False
  | .prison m => lo ≤ m ∧ m ≤ hi

/-- What the offender does. -/
inductive Act where
  /-- 'primjena nasilja' that is ill-treatment ('zlostavlja') of the one it is used on, as repeated beating -/
  | violentIllTreatment
  /-- threat to attack life or body, or impudent or ruthless behaviour (čl. 190 st. 1), that is ill-treatment too -/
  | otherIllTreatmentOf190
  /-- violence, threat or behaviour of čl. 190 st. 1 that does not reach ill-treatment -/
  | domesticViolenceOnly
  /-- the other acts of čl. 187 st. 2: excessive or unfit work, begging, harmful acts for gain -/
  | exploitation
  deriving DecidableEq

/-- The act is one of čl. 190 st. 1. -/
def Act.of190 (a : Act) : Prop := a ≠ .exploitation

/-- The act is one of čl. 187 st. 2. -/
def Act.of187 (a : Act) : Prop := a ≠ .domesticViolenceOnly

/-- No death, and no grave bodily injury or grave damage to health, comes of the act: those are čl. 187 st. 3 and čl. 190 st. 4, and the
ground of čl. 190 st. 3 they would give is not used. -/
structure Situation where
  act : Act
  /-- the one the act is done to is under eighteen (čl. 123 st. 1 tač. 7) -/
  victimChild : Bool
  /-- the act is done 'u prisustvu djeteta' -/
  childPresent : Bool
  /-- the victim is a 'član porodice ili porodične zajednice' of the offender in the sense of čl. 190 st. 6 -/
  family : Bool
  /-- tranquillity, bodily integrity or mental health of the victim is endangered (čl. 190 st. 1) -/
  endangers : Bool

/-- Čl. 187 st. 2: 'Roditelj, usvojilac, staralac ili drugo lice koje zlostavlja dijete ili ga prinuđava na pretjeran rad … ili na
prosjačenje, ili ga iz koristoljublja navodi na vršenje drugih radnji koje su štetne za njegov razvoj, kazniće se kaznom zatvora od šest
mjeseci do pet godina.' 'Drugo lice' lets in every offender, so the tie to the child is no condition. -/
def childIllTreatment : Norm Situation Penalty where
  source := kz "čl. 187 st. 2, čl. 52 st. 1"
  scope s := s.act.of187 ∧ s.victimChild = true
  deontic := .duty fun _ p => Prison 6 60 p

/-- Čl. 190 st. 3: 'Ako je usljed djela iz st. 1. i 2. ovog člana nastupila teška tjelesna povreda ili teško narušavanje zdravlja ili su djela
učinjena prema djetetu ili u prisustvu djeteta, učinilac će se kazniti kaznom zatvora od dvije do deset godina.' St. 1: 'Ko primjenom
nasilja, prijetnjom da će napasti na život ili tijelo, drskim ili bezobzirnim ponašanjem ugrožava spokojstvo, tjelesni integritet ili duševno
zdravlje člana svoje porodice ili porodične zajednice'. St. 6 counts the children of spouses and partners and those living in one household. -/
def domesticViolence : Norm Situation Penalty where
  source := kz "čl. 190 st. 3, čl. 190 st. 1, čl. 190 st. 6, čl. 52 st. 1"
  scope s := s.act.of190 ∧ s.family = true ∧ s.endangers = true ∧ (s.victimChild = true ∨ s.childPresent = true)
  deontic := .permission fun _ p => Prison 24 120 p

/-- A father living with his wife and their ten-year-old daughter beats the child with a belt; no grave injury follows. -/
def witness : Situation :=
  { act := .violentIllTreatment, victimChild := true, childPresent := true, family := true, endangers := true }

/-- Only čl. 190: the husband beats his wife before the child. -/
def wifeBeaten : Situation := { witness with victimChild := false }

/-- Only čl. 187: a child who is no relative and not of the household is ill-treated by the one who minds it. -/
def childOfOthers : Situation := { witness with family := false }

/-- The conditions cross, and no clause gives one article priority. -/
theorem unsettled : ¬ Settled domesticViolence childIllTreatment ∧ ¬ Settled childIllTreatment domesticViolence :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := wifeBeaten)
      (by simp [domesticViolence, wifeBeaten, witness, Act.of190, Act.of187]) (by simp [childIllTreatment, wifeBeaten, witness, Act.of190, Act.of187]))
    (not_moreSpecific_of (t := childOfOthers)
      (by simp [childIllTreatment, childOfOthers, witness, Act.of190, Act.of187]) (by simp [domesticViolence, childOfOthers, witness, Act.of190, Act.of187]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The father ill-treats a child (čl. 187 st. 2) by violence that endangers the bodily integrity of a member of his family, a child
(čl. 190 st. 1 and 3). Eight years of prison lie in the range of čl. 190 st. 3 and above that of čl. 187 st. 2. -/
theorem conflict : GenuineConflict domesticViolence childIllTreatment := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ?_, Norm.applies_of_no_exceptions rfl ?_, .prison 96, ?_, ?_⟩, unsettled⟩
  · simp [domesticViolence, witness, Act.of190, Act.of187]
  · simp [childIllTreatment, witness, Act.of190, Act.of187]
  · simp [Prison]
  · simp [Prison]

/-- Below, the ranges part too: one year of prison keeps to čl. 187 st. 2 and falls short of čl. 190 st. 3 (without grounds of čl. 53). -/
theorem one_year_too_low : Prison 6 60 (.prison 12) ∧ ¬ Prison 24 120 (.prison 12) := by simp [Prison]

/-- Čl. 190 st. 3 cut down to acts towards a child that are ill-treatment: every such case is one of čl. 187 st. 2. -/
def domesticViolenceChildOnly : Norm Situation Penalty :=
  { domesticViolence with scope := fun s => domesticViolence.scope s ∧ s.victimChild = true ∧ s.act.of187 }

/-- Control: compared on that part alone, čl. 190 st. 3 would be the special rule and prevail. The paragraph has one range for all its grounds
and the two articles are compared whole, so the finding does not take this reading. -/
theorem settled_if_child_part_alone : Settled domesticViolenceChildOnly childIllTreatment :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.2.2, h.2.1⟩, childOfOthers,
      by simp [childIllTreatment, childOfOthers, witness, Act.of187],
      by simp [domesticViolenceChildOnly, domesticViolence, childOfOthers, witness]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Even so, violence towards a child of the family that is no ill-treatment keeps the child ground outside čl. 187 st. 2. -/
theorem child_ground_not_narrower :
    ¬ ∀ s, domesticViolence.scope s ∧ s.victimChild = true → childIllTreatment.scope s := by
  intro h
  exact (h { witness with act := .domesticViolenceOnly } (by simp [domesticViolence, witness, Act.of190])).1 rfl

/-- Control: were the act two offences (čl. 56 st. 1), a sentence in each range would honour both. The finding reads it as one: the same
beating, the same child and the same harm; both offences stand in the chapter on marriage and family. -/
theorem no_collision_if_two : ∃ a b : Penalty, Prison 24 120 a ∧ Prison 6 60 b :=
  ⟨.prison 96, .prison 60, by simp [Prison], by simp [Prison]⟩

end BihLaw.Findings.Bih3530CrossCheck
