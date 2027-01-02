import BihLaw.Defeasible

/-!
# BIH-4358: benefit due to a civilian victim of war and not paid before their death, Srednjobosanski kanton

Formalized in MH-3774.

* "SZ": Srednjobosanski kanton, Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodica s djecom (10/05 to 4/26).
* "FZ": FBiH Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine (60/23; in force 17. 8. 2023, applied from 1. 1. 2024, čl. 58).

* SZ čl. 124: 'Dospjeli a neisplaćeni iznosi novčanih primanja utvrđenih na osnovu ovoga zakona isplaćuju se članovima porodice koji su s korisnikom do dana
  njegove smrti živjeli u zajedničkom domaćinstvu.'
* FZ čl. 15 st. 2: 'Dospjeli, a neisplaćeni iznosi novčanih primanja utvrđenih na osnovu ovog zakona za civilne žrtve rata, čine dio ostavinske mase i
  isplaćuju se u skladu sa odlukom koja je donesena u ostavinskom postupku.'

**The witness does not rest on who is 'član porodice'.** The mother is one under SZ čl. 6 st. 1 ('majka') and st. 2 ('roditelji') alike; a sister is one only
under st. 1. Beside a daughter of the deceased the mother is no heir by law: children and the spouse inherit before all others (FBiH Zakon o nasljeđivanju
čl. 10 st. 1), parents only where there is no descendant (čl. 12 st. 1).

**'Isplaćuju se članovima porodice'** is read as naming whose the money is. An inference: if the household only collected it for the estate, nothing would
collide (`no_collision_if_collected_for_estate`), but čl. 124 has no word on passing it on. Where the probate decision gives all of it to members of the
household, both are honoured (`no_collision_if_household_inherits`); as soon as it gives a part to someone outside, they collide (`clash_of_outsider`).

**One right, not two (the reading taken).** SZ speaks of the benefits FZ gives. For it: SZ čl. 1 'bliže' regulates 'osnovna prava civilnih žrtava rata', so
rights that exist; the benefits have the same names and grounds (SZ čl. 107, FZ čl. 11 st. 1); the same centre decides (SZ čl. 130, FZ čl. 12 st. 6, 38); FZ
čl. 4 has the cantons secure and widen 'prava utvrđenih ovim zakonom', and čl. 56 has them align their rules. Against it: FZ čl. 11 st. 2 has its benefits
exercised 'po ovom zakonu', and SZ čl. 122 st. 1 gives no right to whoever meets the conditions 'prema nekim drugim propisima'. No clause decides; on the
other reading nothing collides (`no_collision_if_separate`).

**Priority.** Two legal orders and no clause by which one norm yields. FZ čl. 56 says which law was to follow, not that SZ gives way.

**Text.** The amending law 2/06 of SZ was not found; no later law replaced the provision. The proof is about the text as it stands in `corpus/`.
-/

namespace BihLaw.Findings.Bih4358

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
  /-- a cash benefit that was due and not paid -/
  due : Bool
  /-- it is one of FZ čl. 11 st. 1 a to e, not a benefit the canton gives of its own -/
  federalBenefit : Bool
  /-- a member of the family who lived in one household with the deceased to the day of the death -/
  household : Person → Bool
  /-- what the final probate decision gives this person of the amount, in fening -/
  awarded : Person → Nat

/-- What each person is handed, and what each has in the end, in fening. -/
structure Payout where
  handed : Person → Nat
  kept : Person → Nat

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodica s djecom"
    gazette := "Službene novine Srednjobosanskog kantona 10/05 (prečišćeni tekst), 2/06, 3/18, 9/22, 4/23, 9/25, 1/26, 4/26", article := article }

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 60/23", article := article }

/-- SZ čl. 124 (quoted above). Conditions: a benefit due and unpaid, and a family member of the common household. Compliant: nobody outside the household is
paid, and what is handed over is kept. -/
def toHousehold : Norm Unpaid Payout :=
  { source := cantonal "čl. 124"
    scope := fun u => u.due = true ∧ ∃ p, u.household p = true
    deontic := .duty fun u a => ∀ p, (u.household p = false → a.handed p = 0) ∧ a.kept p = a.handed p }

/-- FZ čl. 15 st. 2 with čl. 11 st. 2 and 58 (quoted above). Conditions: such a benefit under FZ, a death since the law is applied. Compliant: each person is
paid, and has, what the probate decision gives. -/
def toHeirs : Norm Unpaid Payout :=
  { source := federal "čl. 15 st. 2"
    enacted := 20230817
    scope := fun u => u.due = true ∧ u.federalBenefit = true ∧ 20240101 ≤ u.died
    deontic := .duty fun u a => ∀ p, a.handed p = u.awarded p ∧ a.kept p = a.handed p }

/-- The laws collide in every case under both where the decision gives something to a person outside the household. -/
theorem clash_of_outsider (u : Unpaid) (ha : toHousehold.applies u) (hb : toHeirs.applies u) (p : Person) (h1 : u.household p = false)
    (h2 : 0 < u.awarded p) : GenuineConflictAt toHousehold toHeirs u :=
  ⟨⟨ha, hb, fun _ ⟨f, g⟩ => Nat.ne_of_gt h2 ((g p).1.symm.trans ((f p).1 h1))⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- A beneficiary who lived with the mother dies on 20 March 2024, before the 151 KM for February are paid. The only heir by the probate decision is the
daughter, who lives elsewhere. -/
def witness : Unpaid :=
  { died := 20240320, due := true, federalBenefit := true, household := fun p => decide (p = .mother)
    awarded := fun p => match p with
      | .mother => 0
      | .daughter => 15100 }

/-- SZ has the amount paid to the mother, FZ to the daughter. -/
theorem conflict : GenuineConflict toHousehold toHeirs :=
  ⟨witness, clash_of_outsider witness (Norm.applies_of_no_exceptions rfl ⟨rfl, .mother, rfl⟩)
    (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, (by decide : 20240101 ≤ 20240320)⟩) .daughter rfl (by decide : 0 < 15100)⟩

/-- Control: nothing collides where the decision gives nothing to anyone outside the household. -/
theorem no_collision_if_household_inherits (u : Unpaid) (h : ∀ p, u.household p = false → u.awarded p = 0) : ¬ Collide toHousehold toHeirs u :=
  fun ⟨_, _, hc⟩ => hc ⟨u.awarded, u.awarded⟩ ⟨fun p => ⟨h p, rfl⟩, fun _ => ⟨rfl, rfl⟩⟩

/-- The readings not taken, together: the household only collects the amount, and FZ only says whose it is in the end. -/
def householdCollects : Norm Unpaid Payout :=
  { toHousehold with deontic := .duty fun u a => ∀ p, u.household p = false → a.handed p = 0 }

def heirsKeep : Norm Unpaid Payout :=
  { toHeirs with deontic := .duty fun u a => ∀ p, a.kept p = u.awarded p }

/-- Control: then the household may collect and pass on to the heirs. -/
theorem no_collision_if_collected_for_estate (u : Unpaid) : ¬ Collide householdCollects heirsKeep u :=
  fun ⟨_, _, hc⟩ => hc ⟨fun p => if u.household p = false then 0 else 15100, u.awarded⟩ ⟨fun _ h => if_pos h, fun _ => rfl⟩

/-- The other reading not taken: SZ speaks only of benefits of the canton's own. -/
def toHouseholdSeparate : Norm Unpaid Payout :=
  { toHousehold with scope := fun u => toHousehold.scope u ∧ u.federalBenefit = false }

/-- Control: then no amount falls under both. -/
theorem no_collision_if_separate (u : Unpaid) : ¬ Collide toHouseholdSeparate toHeirs u :=
  fun ⟨ha, hb, _⟩ => Bool.noConfusion (hb.1.2.1.symm.trans ha.1.2)

end BihLaw.Findings.Bih4358
