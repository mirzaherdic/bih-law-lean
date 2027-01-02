import BihLaw.Findings.Bih4367

/-!
# BIH-4370: help on the way to work as a condition of the care allowance in Srednjobosanski kanton

FZ and SBK are the two laws of `BihLaw/Findings/Bih4367.lean`.

* FZ čl. 26 st. 1: 'Novčanu naknadu za pomoć i njegu od drugog lica mogu ostvariti lica iznad 65 godina života, ako su stara i nemoćna lica kojima je zbog
  trajnih promjena u zdravstvenom stanju prijeko potrebna pomoć i njega od drugog lica za zadovoljavanje njihovih osnovnih životnih potreba.'
  St. 3: 'Uvjeti i postupak u vezi sa ostvarivanjem prava iz stava 1. ovog člana uređuju se propisom kantona.'
* SBK čl. 34 st. 1: 'Novčanu naknadu za njegu i pomoć drugog lica može ostvariti lice pod sljedećim uvjetima: – ako nije smješteno u socijalno-medicinsku ili
  drugu ustanovu – ako mu je za odlazak na posao i povratak s posla prijeko potrebna stalna pomoć drugog lica – ako ukupni prihodi po članu porodice prema
  članu 31. ovoga zakona iznose do 15%, a za lica sa 100%-tnim invaliditetom do 17% … – ako ne ostvaruje pravo na kućnu njegu i pomoć u kući – ako mu je
  liječnička komisija … utvrdila stepen invalidnosti od najmanje 70%, s potrebom za njegom i pomoći drugog lica – ako su lični prihodi korisnika do 35%, a
  licima sa 100%-tnim invaliditetom do 38% … – ako ovo pravo ne koristi prema drugom propisu, odnosno ako ne ispunjava uvjete za ostvarivanje prava prema
  nekom drugom propisu.'

**What FZ st. 3 leaves to the canton.** Conditions, and not few: until 14/09 čl. 26 listed some itself (no placement in an institution, an income limit, no home
care, no other ground), and 14/09 gave them to the cantons. So all other conditions of SBK čl. 34 are granted to the canton here (`others`), and the federal
right is taken to belong only to those who meet them. The one on work is different. St. 3 speaks of conditions for exercising 'prava iz stava 1', and st. 1 itself
says what the help must be needed for: the basic needs of life of an old and frail person. The canton puts another need in its place, which nobody who has
stopped working can have (`never_met_without_work`). Hardly anyone in the federal group, over 65, frail and in need of care, still goes to work. This is an inference, not a clause:

* if st. 3 let the canton add any condition at all, nothing would collide (`no_collision_if_any_condition`);
* if the indents of SBK čl. 34 were alternatives, the work condition would not be needed (`no_collision_if_alternatives`). They are not: limits of income and the
  bar on a double right make sense only together with the others.

**Priority.** Two legal orders. Whether st. 3 is a clause by which the federal law gives way to this condition is the same question. The amending law 2/06 was
not found.
-/

namespace BihLaw.Findings.Bih4370

open BihLaw
open BihLaw.Findings.Bih4367 (federal cantonal)

/-- A person who claims the allowance for care by another person in the canton. -/
structure Claimant where
  /-- A citizen of BiH (FZ čl. 7 st. 4). -/
  citizen : Bool
  /-- Finally convicted of one of the crimes named in FZ čl. 7 st. 1. -/
  convictedOfListedCrime : Bool
  /-- Uses, or meets the conditions for, this right under another regulation (FZ čl. 7 st. 2; SBK čl. 34, last indent). -/
  sameRightElsewhere : Bool
  resident : Bool
  age : Nat
  /-- Old and frail ('stara i nemoćna lica'). -/
  frail : Bool
  /-- Needs another's help and care for the basic needs of life, because of lasting changes of health. -/
  needsCareForLife : Bool
  /-- Goes to work. -/
  goesToWork : Bool
  /-- Needs another's constant help on the way to work and back. -/
  needsHelpOnTheWay : Bool
  /-- Placed in a social, medical or other institution. -/
  inInstitution : Bool
  /-- Income for each member of the family, in per cent of the average net pay in the canton. -/
  incomePerMember : Nat
  /-- Own income, in per cent of the same pay. -/
  ownIncome : Nat
  /-- Has the right to home care and help in the home. -/
  homeCare : Bool
  /-- Degree of disability found by the medical commission, with a need for care and help. -/
  disability : Nat

inductive Act where
  /-- The care allowance is recognised and paid. -/
  | exercise
  | goWithout
  deriving DecidableEq

/-- SBK čl. 34 st. 1, second indent: help needed to go to work and back. Who does not go to work does not need help for it. -/
def workCondition (s : Claimant) : Prop := s.goesToWork = true ∧ s.needsHelpOnTheWay = true

/-- SBK čl. 34 st. 1, the other six indents. -/
def others (s : Claimant) : Prop :=
  s.inInstitution = false ∧ s.incomePerMember ≤ (if s.disability = 100 then 17 else 15) ∧ s.homeCare = false ∧ 70 ≤ s.disability ∧
    s.ownIncome ≤ (if s.disability = 100 then 38 else 35) ∧ s.sameRightElsewhere = false

/-- FZ čl. 26 st. 1 with st. 3 (quoted above). `canton`: the conditions st. 3 lets the canton add. Exceptions: FZ čl. 7. -/
def careAllowanceWith (canton : Claimant → Prop) : Norm Claimant Act :=
  { source := federal "čl. 26 st. 1, 3"
    scope := fun s => (s.resident = true ∧ 65 < s.age ∧ s.frail = true ∧ s.needsCareForLife = true) ∧ canton s
    exceptions :=
      [ { source := federal "čl. 7 st. 1", holds := fun s => s.convictedOfListedCrime = true },
        { source := federal "čl. 7 st. 2", holds := fun s => s.sameRightElsewhere = true },
        { source := federal "čl. 7 st. 4", holds := fun s => s.citizen = false } ]
    deontic := .permission fun _ a => a = .exercise }

/-- The reading adopted: the canton may set all its other conditions, but not replace the need st. 1 names. -/
def careAllowance : Norm Claimant Act := careAllowanceWith others

/-- SBK čl. 34 st. 1: the allowance only on the conditions `c`. -/
def cantonalWith (c : Claimant → Prop) : Norm Claimant Act :=
  { source := cantonal "čl. 34 st. 1"
    scope := fun s => s.resident = true
    deontic := .duty fun s a => a = .exercise → c s }

/-- The reading adopted: all indents together. -/
def cantonalConditions : Norm Claimant Act := cantonalWith fun s => others s ∧ workCondition s

/-- A bedridden pensioner of 80 in Jajce, wholly disabled by a stroke, living alone on a pension of 15 % of the average pay. -/
def witness : Claimant :=
  { citizen := true, convictedOfListedCrime := false, sameRightElsewhere := false, resident := true, age := 80, frail := true, needsCareForLife := true
    goesToWork := false, needsHelpOnTheWay := false, inInstitution := false, incomePerMember := 15, ownIncome := 15, homeCare := false, disability := 100 }

theorem others_witness : others witness := by simp [others, witness]

/-- Nobody who has stopped working meets the cantonal condition. -/
theorem never_met_without_work (s : Claimant) (h : s.goesToWork = false) : ¬ workCondition s :=
  fun hw => Bool.false_ne_true (h.symm.trans hw.1)

/-- The pensioner is within the federal group and meets every other condition of the canton, yet the canton refuses the allowance because they do not go to
work. -/
theorem conflict : GenuineConflict careAllowance cantonalConditions := by
  refine ⟨witness, ⟨⟨⟨⟨rfl, by decide, rfl, rfl⟩, others_witness⟩, ?_⟩, Norm.applies_of_no_exceptions rfl rfl,
      .exercise, rfl, fun h => never_met_without_work witness rfl (h rfl).2⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  intro e h
  simp only [careAllowance, careAllowanceWith, List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with h | h | h <;> subst h <;> simp [witness]

/-! ## Other readings and controls -/

/-- If FZ st. 3 let the canton add any condition, the one on work included, nothing would collide. -/
theorem no_collision_if_any_condition (s : Claimant) :
    ¬ Collide (careAllowanceWith fun s => others s ∧ workCondition s) cantonalConditions s :=
  fun ⟨ha, _, _, _, hn⟩ => hn fun _ => ha.1.2

/-- If the indents were alternatives, nothing would collide. -/
theorem no_collision_if_alternatives (s : Claimant) :
    ¬ Collide careAllowance (cantonalWith fun s => s.inInstitution = false ∨ others s ∨ workCondition s) s :=
  fun ⟨ha, _, _, _, hn⟩ => hn fun _ => .inl ha.1.2.1

/-- An old person who still goes to work and needs help on the way has both rights. -/
theorem no_collision_if_works (s : Claimant) (h : workCondition s) : ¬ Collide careAllowance cantonalConditions s :=
  fun ⟨ha, _, _, _, hn⟩ => hn fun _ => ⟨ha.1.2, h⟩

end BihLaw.Findings.Bih4370
