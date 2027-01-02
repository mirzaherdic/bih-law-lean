import BihLaw.Defeasible

/-!
# BIH-4353: the family benefit of the only member of the family of a killed civilian, Srednjobosanski kanton (25 % against 43 %)

Formalized in MH-3772.

* "FZ": FBiH Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine (60/23), applied from 1. 1. 2024 (čl. 58).
* "SZ": Srednjobosanski kanton, Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodica s djecom (10/05 to 4/26).

* FZ čl. 35: 'a) za jednog člana porodice u visini 43% od osnovice; b) za dva člana porodice u visini 55% od osnovice'. Čl. 31, 33 c), 34 f): a parent has the
  right without further conditions. Čl. 34 k), l): halves for several victims. Čl. 23: the personal benefit of group I is '100 % od osnovice'.
* SZ čl. 114 st. 1: 'Osnovica za određivanje visine porodične invalidnine je mjesečni iznos lične invalidnine invalida I grupe.' (151 KM, čl. 108.) St. 2:
  'Porodična invalidnina za jednoga člana porodice iznosi mjesečno 25% od osnovice'. St. 3: 80 % for a child without both parents. St. 4: with more
  members the amount 'povećava se za 50% za svakog sljedećeg sauživaoca'. Čl. 111, 113 st. 1: a parent has the right. Čl. 116: halves for several victims.

**Shares.** The two bases are built alike, the benefit of group I, so the index enters through it and cannot change the share.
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

namespace BihLaw.Findings.Bih4353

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
  /-- number of family members of one killed civilian who draw the benefit, each meeting the conditions of both laws -/
  members : Nat
  /-- the right is derived from one victim only, and nobody draws a personal benefit beside it (SZ čl. 116; FZ čl. 34 k, l) -/
  oneVictim : Bool
  /-- a child without both parents is among them (SZ čl. 114 st. 3) -/
  fullOrphan : Bool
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

/-- SZ čl. 114 st. 2 and 4 of 151 KM, in fening: 25 % for one member, half of that more for each further one (whole fening). -/
def familySum : Nat → Nat
  | 0 => 0
  | 1 => 3775
  | 2 => 5662
  | 3 => 7550
  | _ => 9437

/-- FZ čl. 35, per cent of the base. -/
def familyShare : Nat → Nat
  | 0 => 0
  | 1 => 43
  | 2 => 55
  | 3 => 60
  | _ => 65

/-- SZ čl. 114 with čl. 106, 108, 111 to 113, 138 (quoted above): 25 % of the benefit of group I, half of that more for each further member (up to four, the
classes of FZ), times the index. Exceptions: čl. 122 st. 1, čl. 126 st. 1, čl. 126 st. 2, čl. 127. -/
def byCanton : Norm Month Nat :=
  { source := cantonal "čl. 114 st. 1, 2, 4"
    scope := fun m => 202401 ≤ m.month ∧ m.recognised = true ∧ m.resident = true ∧ m.federalBenefit = true ∧ 1 ≤ m.members ∧ m.members ≤ 4 ∧ m.oneVictim =
      true ∧ m.fullOrphan = false
    exceptions :=
      [ { source := cantonal "čl. 122 st. 1", holds := fun m => m.otherGround = true },
        { source := cantonal "čl. 126 st. 1", holds := fun m => m.servingSentence = true },
        { source := cantonal "čl. 126 st. 2", holds := fun m => m.inCustody = true },
        { source := cantonal "čl. 127", holds := fun m => m.listedCrime = true } ]
    deontic := .duty fun m a => a = familySum m.members * m.index }

/-- FZ čl. 35 with čl. 11 st. 2, 12, 16, 31, 33, 34, 54 and 58: at least that share of 70 % of the veterans' base. Exceptions: čl. 6 st. 1, čl. 13 st. 1, 4,
čl. 14 st. 1, čl. 14 st. 2, čl. 49 st. 2. -/
def byFederation : Norm Month Nat :=
  { source := federal "čl. 35"
    enacted := 20230817
    scope := fun m => 202401 ≤ m.month ∧ m.recognised = true ∧ m.resident = true ∧ m.federalBenefit = true ∧ 1 ≤ m.members ∧ m.oneVictim = true
    exceptions :=
      [ { source := federal "čl. 6 st. 1", holds := fun m => m.otherGround = true },
        { source := federal "čl. 13 st. 1, 4", holds := fun m => m.listedCrime = true },
        { source := federal "čl. 14 st. 1", holds := fun m => m.servingSentence = true },
        { source := federal "čl. 14 st. 2", holds := fun m => m.inCustody = true },
        { source := federal "čl. 49 st. 2", holds := fun m => m.reduced = true } ]
    deontic := .duty fun m a => familyShare m.members * 7 * m.veteransBase ≤ a }

/-- The mother of a civilian killed by a shell in 1993, a resident of Travnik and the only member of the family with the right. The month is May 2025; the
index `i` and the veterans' base `v` are left open. -/
def paid (i v : Nat) : Month :=
  { month := 202505, recognised := true, resident := true, federalBenefit := true, members := 1, oneVictim := true, fullOrphan := false,
    otherGround := false, listedCrime := false, servingSentence := false, inCustody := false, reduced := false, index := i, veteransBase := v }

theorem canton_applies (i v : Nat) : byCanton.applies (paid i v) := by
  refine ⟨⟨by simp [paid], rfl, rfl, rfl, ⟨by simp [paid], by simp [paid], rfl, rfl⟩⟩, ?_⟩
  intro e he
  simp [byCanton] at he
  rcases he with he | he | he | he <;> subst he <;> simp [paid]

theorem federation_applies (i v : Nat) : byFederation.applies (paid i v) := by
  refine ⟨⟨by simp [paid], rfl, rfl, rfl, ⟨by simp [paid], rfl⟩⟩, ?_⟩
  intro e he
  simp [byFederation] at he
  rcases he with he | he | he | he | he <;> subst he <;> simp [paid]

theorem unsettled : ¬ Settled byCanton byFederation ∧ ¬ Settled byFederation byCanton :=
  unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)

/-- The collision is exactly that the sum of SZ is below the federal share. -/
theorem collide_iff (i v : Nat) : Collide byCanton byFederation (paid i v) ↔ 3775 * i < 301 * v := by
  constructor
  · intro h
    refine Nat.lt_of_not_le fun hle => h.2.2 (3775 * i) ⟨rfl, ?_⟩
    show 43 * 7 * v ≤ 3775 * i
    omega
  · intro h
    refine ⟨canton_applies i v, federation_applies i v, fun a ⟨ha, hb⟩ => ?_⟩
    have ha' : a ≤ 3775 * i := Nat.le_of_eq ha
    have hb' : 43 * 7 * v ≤ a := hb
    omega

/-- At every index that does not lift group I of SZ above its federal amount, the sum of SZ is too low. -/
theorem conflict_at (i v : Nat) (hv : 0 < v) (hi : 15100 * i ≤ 700 * v) : GenuineConflictAt byCanton byFederation (paid i v) :=
  ⟨(collide_iff i v).2 (by omega), unsettled⟩

/-- The witness: the veterans' base is taken as 910 KM (čl. 12 st. 2 of their law, adjusted yearly) and the index as 4.218, which lifts group I of SZ
to its federal amount. The person falls under both articles and gets 159,23 KM against 273,91 KM. -/
theorem conflict : GenuineConflict byCanton byFederation :=
  ⟨paid 4218 91000, conflict_at 4218 91000 (by decide) (by decide)⟩

/-- On the sums as printed: 37,75 KM against 273,91 KM. -/
theorem conflict_on_printed_sums : GenuineConflictAt byCanton byFederation (paid 1000 91000) :=
  conflict_at 1000 91000 (by decide) (by decide)

/-- Two members (the parents): 37,5 % against 55 %, at any index that does not lift group I above the base. -/
theorem conflict_two_members (i v : Nat) (hv : 0 < v) (hi : 15100 * i ≤ 700 * v) :
    GenuineConflictAt byCanton byFederation { paid i v with members := 2 } := by
  refine ⟨⟨⟨⟨by simp [paid], rfl, rfl, rfl, by simp, by simp, rfl, rfl⟩, ?_⟩, ⟨⟨by simp [paid], rfl, rfl, rfl, by simp, rfl⟩, ?_⟩, ?_⟩, unsettled⟩
  · intro e he
    simp [byCanton] at he
    rcases he with he | he | he | he <;> subst he <;> simp [paid]
  · intro e he
    simp [byFederation] at he
    rcases he with he | he | he | he | he <;> subst he <;> simp [paid]
  · rintro a ⟨ha, hb⟩
    have ha' : a ≤ 5662 * i := Nat.le_of_eq ha
    have hb' : 55 * 7 * v ≤ a := hb
    omega

/-- Control: from this index on the amounts meet; group I of SZ is then above its federal amount (`conflict_at`). -/
theorem meets_from (i v : Nat) (h : 301 * v ≤ 3775 * i) : ¬ Collide byCanton byFederation (paid i v) :=
  fun hc => Nat.not_le_of_lt ((collide_iff i v).1 hc) h

/-- SZ if čl. 138 st. 2 let the Ministry set each amount freely (`set`). -/
def byMinistry (set : Month → Nat) : Norm Month Nat :=
  { byCanton with source := cantonal "čl. 138 st. 2", deontic := .duty fun m a => a = set m }

/-- Control, a reading not taken: then an amount at the federal level keeps both laws. -/
theorem no_collision_if_ministry_sets_freely (m : Month) :
    ¬ Collide (byMinistry fun m => familyShare m.members * 7 * m.veteransBase) byFederation m :=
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

end BihLaw.Findings.Bih4353
