import BihLaw.Defeasible

/-!
# BIH-4460: allowance due to a civilian victim of war and not paid before their death, West Herzegovina Canton

Formalized in MH-3788.

ZZH: Županija Zapadnohercegovačka, Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti obitelji sa djecom (16/01 to 8/26). FZ: FBiH Zakon o
zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine (60/23; in force 17. 8. 2023, applied from 1. 1. 2024, čl. 58).

* ZZH čl. 162: 'Dospjeli a neisplaćeni iznosi novčanih primanja utvrđenih na osnovu ovog Zakona isplaćuju se članovima obitelji koji su s korisnikom do dana
  njegove smrti živjeli u zajedničkom kućanstvu.' Čl. 131 st. 1: members of the family of a victim are the spouse, children and parents, step- and adoptive
  parents. Čl. 8 st. 2: the rights cannot be inherited.
* FZ čl. 15 st. 2: 'Dospjeli, a neisplaćeni iznosi novčanih primanja utvrđenih na osnovu ovog zakona za civilne žrtve rata, čine dio ostavinske mase i
  isplaćuju se u skladu sa odlukom koja je donesena u ostavinskom postupku.'

**The witness does not rest on who is 'član obitelji'.** The mother is one under čl. 5 st. 2 and čl. 131 st. 1 alike. She is no heir by law beside a daughter of
the deceased: children and the spouse inherit before all others (FBiH Zakon o nasljeđivanju čl. 10 st. 1), parents only where there is no descendant (čl. 12 st. 1).

**'Isplaćuju se članovima obitelji'** names whose the money is. An inference: if the household only collected it for the estate, nothing would collide
(`no_collision_if_collected_for_estate`); the article has no word on passing it on, and ZZH čl. 8 st. 2 keeps the rights out of the inheritance. Where a
member of the household is also the heir, paying that person honours both (`no_collision_if_shared`).

**One right, not two.** FZ čl. 11 st. 2: the allowances of st. 1 a to e 'ostvaruju se po ovom zakonu', paid 70 % from the federal and 30 % from the
cantonal budgets. ZZH čl. 135 names the personal and family disability allowance and the care allowance too, and regulates 'prava civilnih žrtava rata'
(čl. 1) without a word on a right beside the federal one; both laws exclude drawing one right twice (ZZH čl. 8 st. 1, FZ čl. 6 st. 1). So ZZH speaks
of the same allowance. An inference: FZ čl. 4 lets a canton widen the rights, and if the allowances of ZZH were further rights of its own, nothing would
collide (`no_collision_if_separate`).

**Priority.** Two legal orders. FZ čl. 56 tells the cantons to align their rules within six months; it is no clause by which one norm yields.
-/

namespace BihLaw.Findings.Bih4460

open BihLaw

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti obitelji sa djecom"
    gazette := "Narodne novine Županije Zapadnohercegovačke 16/01, 11/02, 4/04, 9/05, 21/12, 13/14, 14/16, 9/22, 22/22, 8/26", article }

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 60/23", article }

/-- The two persons who may be paid. -/
inductive Person where
  /-- the mother of the deceased -/
  | mother
  /-- the daughter of the deceased -/
  | daughter
  deriving DecidableEq, Repr

/-- An amount due to a victim and not paid before the death. -/
structure Unpaid where
  /-- day of the death, `YYYYMMDD` -/
  died : Nat
  /-- the amount is a cash allowance that was due and not paid -/
  due : Bool
  /-- it is one of FZ čl. 11 st. 1 a to e -/
  federalAllowance : Bool
  /-- a member of the family who lived in one household with the deceased to the day of the death -/
  household : Person → Bool
  /-- the amount goes to this person by the final decision in the probate proceedings -/
  heir : Person → Bool

/-- Who is handed the amount, and whose it is in the end. -/
structure Payout where
  paidTo : Person
  keptBy : Person

/-- ZZH čl. 162: where there is such a member of the household, the amount is paid to them and is theirs. -/
def toHousehold : Norm Unpaid Payout :=
  { source := cantonal "čl. 162"
    scope := fun u => u.due = true ∧ ∃ p, u.household p = true
    deontic := .duty fun u a => u.household a.paidTo = true ∧ a.keptBy = a.paidTo }

/-- FZ čl. 15 st. 2 with čl. 11 st. 2 and 58: the amount is paid to the person the probate decision names. -/
def toHeirs : Norm Unpaid Payout :=
  { source := federal "čl. 15 st. 2"
    enacted := 20230817
    scope := fun u => u.due = true ∧ u.federalAllowance = true ∧ 20240101 ≤ u.died ∧ ∃ p, u.heir p = true
    deontic := .duty fun u a => u.heir a.paidTo = true ∧ a.keptBy = a.paidTo }

/-- A beneficiary who lived with the mother dies on 20 March 2024, before the allowance for February is paid. The only heir by the probate decision is the
daughter, who lives elsewhere. -/
def witness : Unpaid := ⟨20240320, true, true, fun p => decide (p = .mother), fun p => decide (p = .daughter)⟩

theorem household_applies : toHousehold.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, .mother, rfl⟩

theorem heirs_applies : toHeirs.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, (by decide : 20240101 ≤ 20240320), .daughter, rfl⟩

/-- ZZH has the amount paid to the mother, FZ to the daughter; no recipient is both. -/
theorem conflict : GenuineConflict toHousehold toHeirs := by
  refine ⟨witness, ⟨household_applies, heirs_applies, ?_⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  intro ⟨p, _⟩ ⟨h1, h2⟩
  cases p
  · exact Bool.noConfusion (h2.1 : false = true)
  · exact Bool.noConfusion (h1.1 : false = true)

/-- Control: nothing collides where a member of the household is the heir. -/
theorem no_collision_if_shared (u : Unpaid) (p : Person) (h1 : u.household p = true) (h2 : u.heir p = true) :
    ¬ Collide toHousehold toHeirs u :=
  fun ⟨_, _, h⟩ => h ⟨p, p⟩ ⟨⟨h1, rfl⟩, ⟨h2, rfl⟩⟩

/-- The readings not taken, together: the household only collects the amount, and FZ only says whose it is in the end. -/
def householdCollects : Norm Unpaid Payout :=
  { toHousehold with deontic := .duty fun u a => u.household a.paidTo = true }

def heirsKeep : Norm Unpaid Payout :=
  { toHeirs with deontic := .duty fun u a => u.heir a.keptBy = true }

/-- Control: then the mother may collect and pass on to the daughter. -/
theorem no_collision_if_collected_for_estate (u : Unpaid) : ¬ Collide householdCollects heirsKeep u := by
  intro ⟨ha, hb, h⟩
  obtain ⟨p, hp⟩ := ha.1.2
  obtain ⟨q, hq⟩ := hb.1.2.2.2
  exact h ⟨p, q⟩ ⟨hp, hq⟩

/-- The other reading not taken: ZZH speaks of further allowances of the canton's own. -/
def toHouseholdSeparate : Norm Unpaid Payout :=
  { toHousehold with scope := fun u => toHousehold.scope u ∧ u.federalAllowance = false }

/-- Control: then no amount falls under both. -/
theorem no_collision_if_separate (u : Unpaid) : ¬ Collide toHouseholdSeparate toHeirs u :=
  fun ⟨ha, hb, _⟩ => Bool.noConfusion (hb.1.2.1.symm.trans ha.1.2)

end BihLaw.Findings.Bih4460
