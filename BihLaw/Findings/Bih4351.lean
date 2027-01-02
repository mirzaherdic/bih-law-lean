import BihLaw.Defeasible

/-!
# BIH-4351: the care supplement of a victim with 80 % damage, Srednjobosanski kanton (39 of 151 against at least 50 %)

Formalized in MH-3772.

* "FZ": FBiH Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine (60/23), applied from 1. 1. 2024 (čl. 58).
* "SZ": Srednjobosanski kanton, Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodica s djecom (10/05 to 4/26).

* FZ čl. 24: 'Pravo na dodatak za njegu i pomoć od druge osobe ostvaruju osobe kod kojih je procenat oštećenja organizma utvrđen u visini od I do IV grupe …,
  a koji su nesposobni za vršenje osnovnih životnih potreba bez pomoći druge osobe.' Čl. 25: the amount goes by the degree of care: 'I stepen - 100%', 'II
  stepen - 70%', 'III stepen - 50% od osnovice'. Čl. 19: group IV is 80 %.
* SZ čl. 109: 'Pravo na doplatak za njegu i pomoć drugog lica imaju invalidi od I do IV grupe …, koji su nesposobni udovoljiti osnovnim životnim potrebama
  bez pomoći drugog lica, i to: I grupa 151,00 KM … III grupa 69,00 KM, IV grupa 39,00 KM': the amount goes by the group. Čl. 125: not paid for a month
  spent in an institution that gives the care. Čl. 122 st. 2: who meets the conditions under other rules has the difference, 'ako razlika postoji'.

**Degrees.** The federal law has no amount below the third degree, so the theorem needs only that the person has one of the three (čl. 24 gives the right to
everyone it describes, čl. 25 has three amounts). Which one, a medical body says; `conflict_at_every_degree`.

**The care supplement of the veterans' law** was set anew in 2022 (its čl. 14, by 29/22: 200, 140 and 100 % of their base), apart from that base. If the index
of SZ followed that change too, 39 KM could reach 50 %: it does once group I gets about 194 % of the federal base (`meets_from`). The second degree stays out of
reach even at twice the base (`conflict_second_degree_if_doubled`).
* FZ čl. 16: 'Osnovica … iznosi 70% od osnovice utvrđene federalnim propisima o pravima branilaca'; čl. 49 st. 2: a coefficient when the funds are short.
* SZ čl. 138 st. 1: the monthly amounts 'usklađuje se s kretanjem odgovarajućih vojnih invalidnina prema propisima o vojnim invalidima'; st. 2: the Ministry
  'utvrđuje iznose … na osnovu odgovarajućih podataka o iznosima novčanih primanja vojnih invalida'.

**The index.** The sums printed in SZ may long have been raised under čl. 138; no decision of the Ministry is in the corpus. The model multiplies them by
one index ('s kretanjem'), since the shares of the veterans' law are all taken of one base (its čl. 12 st. 2). That keeps the proportions of SZ. The
witness has the index that lifts group I to the federal level; on the printed sums the gap is wider (`conflict_on_printed_sums`). `meets_from` says from
which index the amounts would meet; group I would then be above its federal amount. If st. 2 let the Ministry set each amount freely, it could keep both
laws: the control `no_collision_if_ministry_sets_freely`. Against it: st. 2 names the amounts 'iz stava 1.', which are brought into line, not set anew.

**A floor.** The federal amount is read as a least one, as cantons may widen the rights (čl. 4). SZ leaves no higher sum than its own.

**The reading taken**, as for BIH-4354 to 4356 and 4364: SZ sets the benefit both laws name, as the canton regulates it. For it: SZ čl. 1 'bliže' regulates
'osnovna prava civilnih žrtava rata'; čl. 104 gives persons recognised under the rules applied in the Federation their rights 'u obimu i pod uvjetima
propisanim ovim zakonom'; names, grounds and deciding body are the same; FZ čl. 3, 4 and 56. Against it: FZ čl. 11 st. 2 has these benefits exercised 'po ovom
zakonu', and SZ čl. 122 st. 1 denies its rights to whoever 'zadovoljava kriterije … prema nekim drugim propisima', which by its words takes in FZ. No clause
decides; both are controls (`no_collision_if_separate`, `no_collision_if_federal_law_is_other_rule`).

**Priority.** Two legal orders and no clause by which one yields. The federal law is the one to apply; that does not settle the pair.

**Text.** The amending law 2/06 of SZ was not found; no later law replaced these provisions. The proof is about the text as it stands in `corpus/`.
-/

namespace BihLaw.Findings.Bih4351

/-- One month's payment of the benefit to a civilian victim of war or the family. The conduct is the sum set for the month, in thousandths of a fening. -/
structure Month where
  /-- the month, `YYYYMM` -/
  month : Nat
  /-- recognised as entitled under both laws: a civilian hurt or killed by a war event that both name (FZ čl. 10 st. 1, 54; SZ čl. 103, 104) -/
  recognised : Bool
  /-- citizens of BiH with residence in the canton (FZ čl. 12 st. 1; SZ čl. 106 st. 1) -/
  resident : Bool
  /-- the benefit is the one of FZ čl. 11 st. 1, not a further one of the canton's own -/
  federalBenefit : Bool
  /-- established damage of the body, percent -/
  damage : Nat
  /-- cannot meet the basic needs of life without another person's help (the words of both laws) -/
  needsCare : Bool
  /-- degree of care found for the person: 1, 2 or 3 (FZ čl. 25) -/
  degree : Nat
  /-- the whole month in an institution that gives the care (SZ čl. 125) -/
  inInstitution : Bool
  /-- has the same right under rules on other persons, such as the veterans' law (FZ čl. 6 st. 1; SZ čl. 122 st. 1) -/
  otherGround : Bool
  /-- convicted of, or on trial for, a crime named in FZ čl. 13 st. 1 and SZ čl. 127 -/
  listedCrime : Bool
  /-- serving a prison sentence of six months or more -/
  servingSentence : Bool
  /-- in custody -/
  inCustody : Bool
  /-- the coefficient for short funds is in force (FZ čl. 49 st. 2) -/
  reduced : Bool
  /-- index by which the sums of SZ have been raised under čl. 138, per thousand (1000: the printed sums) -/
  index : Nat
  /-- base of the federal rules on veterans, in fening -/
  veteransBase : Nat

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodica s djecom"
    gazette := "Službene novine Srednjobosanskog kantona 10/05 (prečišćeni tekst), 2/06, 3/18, 9/22, 4/23, 9/25, 1/26, 4/26", article := article }

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 60/23", article := article }

/-- FZ čl. 25, per cent of the base. -/
def careShare : Nat → Nat
  | 1 => 100
  | 2 => 70
  | _ => 50

theorem careShare_ge (d : Nat) : 50 ≤ careShare d := by
  unfold careShare; split <;> decide

/-- SZ čl. 109 with čl. 103, 105, 106, 138 (quoted above): group IV, 39 KM, times the index. Exceptions: čl. 122 st. 1, čl. 126 st. 1, čl. 126 st. 2, čl.
127, čl. 125. -/
def byCanton : Norm Month Nat :=
  { source := cantonal "čl. 109"
    scope := fun m => 202401 ≤ m.month ∧ m.recognised = true ∧ m.resident = true ∧ m.federalBenefit = true ∧ m.damage = 80 ∧ m.needsCare = true
    exceptions :=
      [ { source := cantonal "čl. 122 st. 1", holds := fun m => m.otherGround = true },
        { source := cantonal "čl. 126 st. 1", holds := fun m => m.servingSentence = true },
        { source := cantonal "čl. 126 st. 2", holds := fun m => m.inCustody = true },
        { source := cantonal "čl. 127", holds := fun m => m.listedCrime = true },
        { source := cantonal "čl. 125", holds := fun m => m.inInstitution = true } ]
    deontic := .duty fun m a => a = 3900 * m.index }

/-- FZ čl. 24 and 25 with čl. 11 st. 2, 12, 16, 18, 19, 54 and 58: at least that share of 70 % of the veterans' base. Exceptions: čl. 6 st. 1, čl. 13 st. 1,
4, čl. 14 st. 1, čl. 14 st. 2, čl. 49 st. 2. -/
def byFederation : Norm Month Nat :=
  { source := federal "čl. 24, čl. 25"
    enacted := 20230817
    scope := fun m => 202401 ≤ m.month ∧ m.recognised = true ∧ m.resident = true ∧ m.federalBenefit = true ∧ m.damage = 80 ∧ m.needsCare = true ∧ 1 ≤
      m.degree ∧ m.degree ≤ 3
    exceptions :=
      [ { source := federal "čl. 6 st. 1", holds := fun m => m.otherGround = true },
        { source := federal "čl. 13 st. 1, 4", holds := fun m => m.listedCrime = true },
        { source := federal "čl. 14 st. 1", holds := fun m => m.servingSentence = true },
        { source := federal "čl. 14 st. 2", holds := fun m => m.inCustody = true },
        { source := federal "čl. 49 st. 2", holds := fun m => m.reduced = true } ]
    deontic := .duty fun m a => careShare m.degree * 7 * m.veteransBase ≤ a }

/-- A resident of Travnik with 80 % damage from a shell in 1993, who needs care of the third degree and lives at home; the right was recognised in 2002 and
continued under FZ čl. 54. The month is May 2025; the index `i` and the veterans' base `v` are left open. -/
def paid (i v : Nat) : Month :=
  { month := 202505, recognised := true, resident := true, federalBenefit := true, damage := 80, needsCare := true, degree := 3, inInstitution := false,
    otherGround := false, listedCrime := false, servingSentence := false, inCustody := false, reduced := false, index := i, veteransBase := v }

theorem canton_applies (i v : Nat) : byCanton.applies (paid i v) := by
  refine ⟨⟨by simp [paid], rfl, rfl, rfl, ⟨rfl, rfl⟩⟩, ?_⟩
  intro e he
  simp [byCanton] at he
  rcases he with he | he | he | he | he <;> subst he <;> simp [paid]

theorem federation_applies (i v : Nat) : byFederation.applies (paid i v) := by
  refine ⟨⟨by simp [paid], rfl, rfl, rfl, ⟨rfl, rfl, by simp [paid], by simp [paid]⟩⟩, ?_⟩
  intro e he
  simp [byFederation] at he
  rcases he with he | he | he | he | he <;> subst he <;> simp [paid]

theorem unsettled : ¬ Settled byCanton byFederation ∧ ¬ Settled byFederation byCanton :=
  unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)

/-- The collision is exactly that the sum of SZ is below the federal share. -/
theorem collide_iff (i v : Nat) : Collide byCanton byFederation (paid i v) ↔ 3900 * i < 350 * v := by
  constructor
  · intro h
    refine Nat.lt_of_not_le fun hle => h.2.2 (3900 * i) ⟨rfl, ?_⟩
    show 50 * 7 * v ≤ 3900 * i
    omega
  · intro h
    refine ⟨canton_applies i v, federation_applies i v, fun a ⟨ha, hb⟩ => ?_⟩
    have ha' : a ≤ 3900 * i := Nat.le_of_eq ha
    have hb' : 50 * 7 * v ≤ a := hb
    omega

/-- At every index that does not lift group I of SZ above its federal amount, the sum of SZ is too low. -/
theorem conflict_at (i v : Nat) (hv : 0 < v) (hi : 15100 * i ≤ 700 * v) : GenuineConflictAt byCanton byFederation (paid i v) :=
  ⟨(collide_iff i v).2 (by omega), unsettled⟩

/-- The witness: the veterans' base is taken as 910 KM (čl. 12 st. 2 of their law, adjusted yearly) and the index as 4.218, which lifts group I of SZ
to its federal amount. The person falls under both articles and gets 164,50 KM against 318,50 KM. -/
theorem conflict : GenuineConflict byCanton byFederation :=
  ⟨paid 4218 91000, conflict_at 4218 91000 (by decide) (by decide)⟩

/-- On the sums as printed: 39 KM against 318,50 KM. -/
theorem conflict_on_printed_sums : GenuineConflictAt byCanton byFederation (paid 1000 91000) :=
  conflict_at 1000 91000 (by decide) (by decide)

/-- The same person with degree of care `d`: the collision is that 39 KM times the index is below the share of the degree. -/
theorem conflict_of_degree (d i v : Nat) (h1 : 1 ≤ d) (h3 : d ≤ 3) (h : 3900 * i < careShare d * 7 * v) :
    GenuineConflictAt byCanton byFederation { paid i v with degree := d } := by
  refine ⟨⟨⟨⟨by simp [paid], rfl, rfl, rfl, rfl, rfl⟩, ?_⟩, ⟨⟨by simp [paid], rfl, rfl, rfl, rfl, rfl, h1, h3⟩, ?_⟩, ?_⟩, unsettled⟩
  · intro e he
    simp [byCanton] at he
    rcases he with he | he | he | he | he <;> subst he <;> simp [paid]
  · intro e he
    simp [byFederation] at he
    rcases he with he | he | he | he | he <;> subst he <;> simp [paid]
  · rintro a ⟨ha, hb⟩
    exact Nat.not_le_of_lt h (Nat.le_trans hb (Nat.le_of_eq ha))

/-- At every degree of care the person gets less from SZ, at any index that does not lift group I above the base. -/
theorem conflict_at_every_degree (d i v : Nat) (h1 : 1 ≤ d) (h3 : d ≤ 3) (hv : 0 < v) (hi : 15100 * i ≤ 700 * v) :
    GenuineConflictAt byCanton byFederation { paid i v with degree := d } := by
  refine conflict_of_degree d i v h1 h3 ?_
  have h := Nat.mul_le_mul_right (7 * v) (careShare_ge d)
  rw [Nat.mul_assoc]
  omega

/-- Even an index that lifts group I to twice the base leaves the person below the federal amount of the second degree (70 %). -/
theorem conflict_second_degree_if_doubled (i v : Nat) (hv : 0 < v) (hi : 15100 * i ≤ 1400 * v) :
    GenuineConflictAt byCanton byFederation { paid i v with degree := 2 } := by
  refine conflict_of_degree 2 i v (by decide) (by decide) ?_
  show 3900 * i < 70 * 7 * v
  omega

/-- Control: from this index on the amounts meet; group I of SZ is then above its federal amount (`conflict_at`). -/
theorem meets_from (i v : Nat) (h : 350 * v ≤ 3900 * i) : ¬ Collide byCanton byFederation (paid i v) :=
  fun hc => Nat.not_le_of_lt ((collide_iff i v).1 hc) h

/-- SZ if čl. 138 st. 2 let the Ministry set each amount freely (`set`). -/
def byMinistry (set : Month → Nat) : Norm Month Nat :=
  { byCanton with source := cantonal "čl. 138 st. 2", deontic := .duty fun m a => a = set m }

/-- Control, a reading not taken: then an amount at the federal level keeps both laws. -/
theorem no_collision_if_ministry_sets_freely (m : Month) :
    ¬ Collide (byMinistry fun m => careShare m.degree * 7 * m.veteransBase) byFederation m :=
  fun ⟨_, _, hn⟩ => hn _ ⟨rfl, Nat.le_refl _⟩

/-- SZ if it spoke only of a benefit of the canton's own, beside the federal one. -/
def byCantonSeparate : Norm Month Nat :=
  { byCanton with scope := fun m => m.federalBenefit = false }

/-- Control, a reading not taken: then no payment falls under both. -/
theorem no_collision_if_separate (m : Month) : ¬ Collide byCantonSeparate byFederation m :=
  fun ⟨ha, hb, _⟩ => Bool.noConfusion (ha.1.symm.trans hb.1.2.2.2.1)

/-- SZ if FZ were itself one of the 'drugi propisi' of its čl. 122 st. 1. -/
def byCantonAfterFederation : Norm Month Nat :=
  { byCanton with exceptions := [{ source := cantonal "čl. 122 st. 1", holds := fun m => byFederation.scope m }] }

/-- Control, a reading not taken: then SZ leaves every beneficiary of FZ to it. -/
theorem no_collision_if_federal_law_is_other_rule (m : Month) : ¬ Collide byCantonAfterFederation byFederation m :=
  fun ⟨ha, hb, _⟩ => ha.2 _ (List.Mem.head _) hb.1

end BihLaw.Findings.Bih4351
