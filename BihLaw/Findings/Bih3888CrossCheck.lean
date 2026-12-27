import BihLaw.Defeasible

/-!
# Bih3888, cross-check (MH-2633)

Second formalization, written from the articles without opening the first. State law on enforcement before the Court of BiH:

* čl. 135 st. 1 limits enforcement on salary, compensation for salary and pension: one half for maintenance and the like
  claims, one third for others.
* čl. 135 st. 2: 'Ograničenje izvršenja na novčanim potraživanjima dužnika iz stava 1. ovog člana primjenjuje se samo ako potraživanja ne prelaze 1.000 KM mjesečno. Ako su potraživanja veća od 1.000 KM mjesečno, ograničenja se primjenjuju od iznosa potraživanja od 1.000 KM mjesečno, a na preostalom dijelu potraživanja može se provesti izvršenje bez ograničenja.'
* čl. 135 st. 3: 'Ako dužnik prima zagarantiranu plaću u skladu s kolektivnim ugovorom ili zakonom, izvršenje radi naplate potraživanja iz stava 1. ovog člana može se provesti do iznosa od jedne trećine, odnosno do iznosa od jedne četvrtine takve plaće.'

St. 4 extends 'odredbe st. 1. i 2.' to soldiers' salaries and leaves st. 3 out; no clause orders st. 2 and 3.
-/

namespace BihLaw.Findings.Bih3888CrossCheck

/-- The debtor's monthly income. -/
inductive Income where
  | salary
  /-- Compensation instead of salary, for short hours or for a reduced salary, and pension (st. 1). -/
  | compensationOrPension
  | other
  deriving DecidableEq

structure Situation where
  income : Income
  /-- The salary is a guaranteed one under a collective agreement or a law ('zagarantiranu plaću'). -/
  guaranteed : Bool
  /-- The claim is for statutory maintenance, for harm to health or capacity to work, or for lost maintenance; otherwise
  it has another ground. -/
  maintenanceLike : Bool
  /-- The month's income, in fening. -/
  monthly : Nat
  /-- What the creditor still has to be paid, in fening (čl. 137 st. 1: no more may be taken). -/
  owed : Nat

/-- The conduct: the fening taken from the month's income by enforcement. -/
abbrev Taken := Nat

/-- 1.000 KM. -/
def threshold : Nat := 100000

/-- st. 1: one half, or one third. -/
def share (s : Situation) : Nat := if s.maintenanceLike then 2 else 3

/-- st. 3: one third 'odnosno' one fourth, in the order of the two groups of claims in st. 1. -/
def guaranteedShare (s : Situation) : Nat := if s.maintenanceLike then 3 else 4

/-- The income st. 1 names. -/
def FromSt1 (s : Situation) : Prop := s.income = .salary ∨ s.income = .compensationOrPension

/-- The most st. 2 lets be taken above 1.000 KM a month: the share of st. 1 on one part, everything on the other.
The text says the limits apply 'od iznosa … od 1.000 KM', where 'do' would be expected. Only what both readings allow
(the limit on the first 1.000 KM, or on the part above it) is taken as allowed, so the result does not depend on it. -/
def AboveThreshold (s : Situation) (c : Taken) : Prop :=
  share s * c ≤ threshold + share s * (s.monthly - threshold) ∧
  share s * c ≤ share s * threshold + (s.monthly - threshold)

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o izvršnom postupku pred Sudom Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 18/03", article }

/-- čl. 135 st. 2. Conditions: income named in st. 1, above 1.000 KM a month. The words name no kind of salary they leave
out. No more may be taken than is owed (čl. 137 st. 1). -/
def withoutLimit : Norm Situation Taken where
  source := src "čl. 135 st. 2"
  scope s := FromSt1 s ∧ threshold < s.monthly
  deontic := .permission fun s c => c ≤ s.owed ∧ AboveThreshold s c

/-- čl. 135 st. 3. Conditions: the income is a guaranteed salary; no condition on its amount. At most one third, or one
fourth, of it may be taken. -/
def guaranteedLimit : Norm Situation Taken where
  source := src "čl. 135 st. 3"
  scope s := s.income = .salary ∧ s.guaranteed = true
  deontic := .duty fun s c => guaranteedShare s * c ≤ s.monthly

/-- A guaranteed salary of 1.600 KM; 1.000 KM of statutory maintenance is owed. -/
def witness : Situation := ⟨.salary, true, true, 160000, 100000⟩

theorem collide : Collide withoutLimit guaranteedLimit witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, by decide⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, 100000, ?_, by decide⟩
  exact ⟨by decide, by unfold AboveThreshold; decide⟩

/-- Witness: a salary, so income of st. 1, above 1.000 KM (st. 2), and guaranteed (st. 3). St. 2 lets the 1.000 KM owed
be taken (up to 1.100 KM: half of 1.000 KM and the 600 KM above it), st. 3 at most a third, 533,33 KM. The conditions cross:
st. 2 also covers ordinary salaries and pensions, st. 3 also guaranteed salaries up to 1.000 KM. -/
theorem conflict : GenuineConflict withoutLimit guaranteedLimit := by
  refine ⟨witness, collide, unsettled_within_act_of_incomparable rfl ?_ ?_ ?_ ?_ ?_ ?_⟩
  · exact not_moreSpecific_of (t := ⟨.salary, false, true, 160000, 1⟩) ⟨Or.inl rfl, by decide⟩
      (fun h => Bool.noConfusion h.2)
  · exact not_moreSpecific_of (t := ⟨.salary, true, true, 1, 1⟩) ⟨rfl, rfl⟩ (fun h => absurd h.2 (by decide))
  all_goals exact fun _ h => h

/-! ## Controls: the readings that remove the conflict -/

/-- St. 1 and 2 as one rule on the income of st. 1: st. 2 only says how far 'ograničenje … iz stava 1' reaches. -/
def st1WithSt2 : Norm Situation Taken where
  source := src "čl. 135 st. 1 i 2"
  scope := FromSt1
  deontic := .permission fun s c =>
    c ≤ s.owed ∧ (s.monthly ≤ threshold → share s * c ≤ s.monthly) ∧ (threshold < s.monthly → AboveThreshold s c)

/-- Then st. 3, on guaranteed salaries only, is the narrower rule and prevails, also above 1.000 KM. -/
theorem settled_if_one_rule : Settled guaranteedLimit st1WithSt2 := by
  refine settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => Or.inl h.1, ⟨.compensationOrPension, false, true, 1, 1⟩, Or.inr rfl, ?_⟩ ?_ ?_ ?_
  · exact fun h => Bool.noConfusion h.2
  all_goals exact fun _ h => h

/-- St. 2 read as lifting only the limits of st. 1, which it names; a limit another paragraph sets stays. -/
def liftsOnlySt1 : Norm Situation Taken :=
  { withoutLimit with
    deontic := .permission fun s c =>
      c ≤ s.owed ∧ AboveThreshold s c ∧ (guaranteedLimit.scope s → guaranteedShare s * c ≤ s.monthly) }

/-- Then st. 2 allows nothing st. 3 forbids. -/
theorem no_conflict_if_lifts_only_st1 : ¬ GenuineConflict liftsOnlySt1 guaranteedLimit :=
  fun ⟨_, ⟨_, hb, _, hp, hn⟩, _⟩ => hn (hp.2.2 hb.1)

end BihLaw.Findings.Bih3888CrossCheck
