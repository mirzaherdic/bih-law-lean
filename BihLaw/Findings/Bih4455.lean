import BihLaw.Defeasible

/-!
# BIH-4455: family disability allowance of the members of the family of a civilian killed in the war, West Herzegovina Canton (25 % against 43 %)

Formalized in MH-3788.

ZZH: Županija Zapadnohercegovačka, Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti obitelji sa djecom (16/01 to 8/26). FZ: FBiH Zakon o
zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine (60/23; in force 17. 8. 2023, applied from 1. 1. 2024, čl. 58).

* ZZH čl. 142 st. 1: 'Mjesečni iznos obiteljske invalidnine određuje se u postotku od osnovice iz članka 136. ovog Zakona.' St. 2: 'Obiteljska
  invalidnina za jednog člana obitelji iznosi 25% mjesečno od osnovice'. St. 3: 80 % for a child without both parents. St. 4: with more members the amount
  'povećava se za 50% za svakog narednog suuživatelja'. Čl. 136 st. 2: 'Osnovicu utvrđuje Vlada Županije'. Čl. 141 st. 1: parents have the right.
* FZ čl. 35: 'za jednog člana porodice u visini 43% od osnovice', 'za dva člana porodice u visini 55%'. Čl. 16: the base is '70% od osnovice utvrđene
  federalnim propisima o pravima branilaca i članova njihovih porodica'. Čl. 31, 33 c, 34 f: parents have the right. Čl. 49 st. 2, 3: a coefficient the
  Government of the Federation sets when the funds are short.

**What each law fixes.** The share; the base is left to the cantonal Government (see BIH-4456), so the amounts are compared. The witness gives the
Government's base the very level of FZ čl. 16: then 25 % and 43 % are two amounts. For one member they are equal only at a base 1,204 times the
veterans' base (`one_member_meets_iff`), and then those for two members are not: whatever base is set, one of the two families gets another amount than
FZ gives (`conflict_at_every_base`). No decision on this base is in the corpus; the Odluka 8/08 sets those of the social support only.

**Units.** Amounts are in thousandths of a fening, so that every share of a base in fening is a whole number.

**One right, not two.** FZ čl. 11 st. 2: the allowances of st. 1 a to e 'ostvaruju se po ovom zakonu', paid 70 % from the federal and 30 % from the
cantonal budgets. ZZH čl. 135 names the personal and family disability allowance and the care allowance too, and regulates 'prava civilnih žrtava rata'
(čl. 1) without a word on a right beside the federal one; both laws exclude drawing one right twice (ZZH čl. 8 st. 1, FZ čl. 6 st. 1). So ZZH speaks
of the same allowance. An inference: FZ čl. 4 lets a canton widen the rights, and if the allowances of ZZH were further rights of its own, nothing would
collide (`no_collision_if_separate`).

**Priority.** Two legal orders. FZ čl. 56 tells the cantons to align their rules within six months; it is no clause by which one norm yields.
-/

namespace BihLaw.Findings.Bih4455

open BihLaw

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti obitelji sa djecom"
    gazette := "Narodne novine Županije Zapadnohercegovačke 16/01, 11/02, 4/04, 9/05, 21/12, 13/14, 14/16, 9/22, 22/22, 8/26", article }

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 60/23", article }

/-- A month's family disability allowance for one killed civilian. -/
structure Month where
  /-- the month, `YYYYMM` -/
  month : Nat
  /-- the members are family of a civilian killed in the circumstances of both laws and meet the conditions of both -/
  entitled : Bool
  /-- citizens of BiH with residence in the canton (ZZH čl. 132 st. 1, FZ čl. 12 st. 1) -/
  resident : Bool
  /-- the allowance is the one of FZ čl. 11 st. 1 e -/
  federalAllowance : Bool
  /-- number of members who draw it together -/
  members : Nat
  /-- a child without both parents is among them (ZZH čl. 142 st. 3) -/
  fullOrphan : Bool
  /-- a member draws the same right under rules on another ground, such as the veterans' law -/
  otherGround : Bool
  /-- the coefficient for short funds is in force (FZ čl. 49 st. 2) -/
  reduced : Bool
  /-- base the cantonal Government has set, in fening -/
  cantonalBase : Nat
  /-- base of the federal rules on veterans, in fening -/
  veteransBase : Nat

/-- The total set for the month, in thousandths of a fening. -/
abbrev Amount := Nat

/-- ZZH čl. 142 st. 2 and 4, per thousand of the base: 250 for one member, half of that more for each further one. -/
def cantonalShare (n : Nat) : Nat := 250 + 125 * (n - 1)

/-- FZ čl. 35, per cent of the base. -/
def federalShare : Nat → Nat
  | 0 => 0
  | 1 => 43
  | 2 => 55
  | 3 => 60
  | _ => 65

/-- ZZH čl. 142 st. 1, 2, 4 with čl. 132 st. 1, 136 st. 2 and 139 to 141. Exception: čl. 8 st. 1, 'ne mogu ostvarivati osobe koje takvo pravo koriste po
drugim propisima'. -/
def byCanton : Norm Month Amount :=
  { source := cantonal "čl. 142 st. 1, 2, 4"
    scope := fun m => m.entitled = true ∧ m.resident = true ∧ 1 ≤ m.members ∧ m.fullOrphan = false
    exceptions := [{ source := cantonal "čl. 8 st. 1", holds := fun m => m.otherGround = true }]
    deontic := .duty fun m a => a = cantonalShare m.members * m.cantonalBase }

/-- FZ čl. 35 with čl. 11 st. 2, 12 st. 1, 16, 31, 33, 34 and 58: the share, of 70 % of the veterans' base. Exceptions: čl. 6 st. 1 ('isto pravo koristi ili
može koristiti po osnovu drugih propisa') and čl. 49 st. 2. -/
def byFederation : Norm Month Amount :=
  { source := federal "čl. 35"
    enacted := 20230817
    scope := fun m => m.entitled = true ∧ m.resident = true ∧ m.federalAllowance = true ∧ 1 ≤ m.members ∧ 202401 ≤ m.month
    exceptions :=
      [{ source := federal "čl. 6 st. 1", holds := fun m => m.otherGround = true },
       { source := federal "čl. 49 st. 2", holds := fun m => m.reduced = true }]
    deontic := .duty fun m a => a = federalShare m.members * 7 * m.veteransBase }

/-- A family of `n` in the canton in March 2024, with the two bases. -/
def family (n k v : Nat) : Month := ⟨202403, true, true, true, n, false, false, false, k, v⟩

theorem canton_applies (n k v : Nat) (h : 1 ≤ n) : byCanton.applies (family n k v) := by
  refine ⟨⟨rfl, rfl, h, rfl⟩, ?_⟩
  intro e he
  simp [byCanton] at he
  subst he
  simp [family]

theorem federation_applies (n k v : Nat) (h : 1 ≤ n) : byFederation.applies (family n k v) := by
  refine ⟨⟨rfl, rfl, rfl, h, (by decide : 202401 ≤ 202403)⟩, ?_⟩
  intro e he
  simp [byFederation] at he
  rcases he with he | he <;> subst he <;> simp [family]

theorem unsettled : ¬ Settled byCanton byFederation ∧ ¬ Settled byFederation byCanton :=
  unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)

/-- The collision is exactly that the two amounts differ. -/
theorem collide_of_ne {n k v : Nat} (h : 1 ≤ n) (hne : cantonalShare n * k ≠ federalShare n * 7 * v) :
    Collide byCanton byFederation (family n k v) :=
  ⟨canton_applies n k v h, federation_applies n k v h, fun _ ⟨ha, hb⟩ => hne (ha.symm.trans hb)⟩

/-- The mother of a civilian killed in 1993, the only beneficiary, lives in the canton. The veterans' base is taken as 910 KM (the figure of čl. 12 st. 2 of
their law) and the cantonal Government has set its base at 70 % of it, 637 KM, as FZ čl. 16 has it. ZZH gives her 159,25 KM a month, FZ 273,91 KM. -/
theorem conflict : GenuineConflict byCanton byFederation :=
  ⟨family 1 63700 91000, collide_of_ne (Nat.le_refl 1) (by decide), unsettled⟩

/-- For one member the two laws agree only where the cantonal base is 301/250 of the veterans' base. -/
theorem one_member_meets_iff (k v : Nat) :
    cantonalShare 1 * k = federalShare 1 * 7 * v ↔ 250 * k = 301 * v := Iff.rfl

/-- Whatever base the cantonal Government sets, the amount for one member or the amount for two differs from that of FZ. -/
theorem conflict_at_every_base (k v : Nat) (hv : 0 < v) :
    GenuineConflictAt byCanton byFederation (family 1 k v) ∨ GenuineConflictAt byCanton byFederation (family 2 k v) := by
  by_cases h : cantonalShare 1 * k = federalShare 1 * 7 * v
  · refine .inr ⟨collide_of_ne (by decide) ?_, unsettled⟩
    simp only [cantonalShare, federalShare] at h ⊢
    omega
  · exact .inl ⟨collide_of_ne (by decide) h, unsettled⟩

/-- The reading not taken: the allowance of ZZH is a further right, beside that of FZ. -/
def byCantonSeparate : Norm Month Amount :=
  { byCanton with scope := fun m => byCanton.scope m ∧ m.federalAllowance = false }

/-- Control: then no payment falls under both. -/
theorem no_collision_if_separate (m : Month) : ¬ Collide byCantonSeparate byFederation m :=
  fun ⟨ha, hb, _⟩ => Bool.noConfusion (hb.1.2.2.1.symm.trans ha.1.2)

/-- Another reading not taken: ZZH itself is one of the 'drugi propisi' of FZ čl. 6 st. 1, so that whoever can draw its allowance has none under FZ. It
would switch FZ off in every canton with a law of its own, against its čl. 11 st. 2 and 56. -/
def byFederationAfterCanton : Norm Month Amount :=
  { byFederation with
    exceptions := [{ source := federal "čl. 6 st. 1", holds := fun m => byCanton.scope m }] }

/-- Control: then FZ does not govern where ZZH does. -/
theorem no_collision_if_canton_is_other_rule (m : Month) : ¬ Collide byCanton byFederationAfterCanton m :=
  fun ⟨ha, hb, _⟩ => hb.2 _ (List.Mem.head _) ha.1

end BihLaw.Findings.Bih4455
