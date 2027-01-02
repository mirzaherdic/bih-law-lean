import BihLaw.Patterns.Numeric

/-!
# BIH-4067: a shooting organisation that issues no document for a sports weapon on loan: 10.000–15.000 KM (RS Zakon o oružju i municiji čl. 73 st. 1 tač. 12) vs 5.000–10.000 KM (čl. 74 st. 1 tač. 10)

Formalized in MH-3549.

**The law**: Zakon o oružju i municiji, Službeni glasnik Republike Srpske 26/16, 18/17, 31/18, 58/19, 86/24, 62/25, 67/26 (amendments applied in the corpus). Both items and čl. 49 stand as in 26/16. Transliterated:
* čl. 73 st. 1: 'Novčanom kaznom od 10.000 KM do 15.000 KM kazniće se za prekršaj pravno lice ako: … 12) streljačka organizacija ne izda ispravu licu koje prenosi sportsko oružje (član 49. stav 2)'
* čl. 74 st. 1: 'Novčanom kaznom od 5.000 do 10.000 KM kazniće se za prekršaj pravno lice ako: … 10) streljačka organizacija ili lovačko udruženje ne izda potvrdu za nošenje oružja do strelišta (član 48. stav 2. i član 49. stav 2)'
* čl. 49 st. 2: 'Licu koje koristi sportsko oružje streljačka organizacija izdaje ispravu.' St. 1: the loan is to persons in training and to members.
* čl. 42 st. 2: a sports weapon may not be used outside civilian ranges. Čl. 45 st. 2: a weapon may be transported for a move, a repair, a competition or training and in other justified cases.
* RS Zakon o prekršajima (63/14 to 90/23) čl. 2 st. 1, 46, 48.

**How the words are read.**
* 'Isprava' and 'potvrda' are one paper: čl. 49 st. 2 knows one only, and both items cite it.
* One misdemeanour, described twice: one omission of one person against one rule. An inference; `no_collision_if_two` shows the other reading.
* Each item is compared whole. Tač. 12 covers every transport of the sports weapon, also to a repairer; tač. 10 names two offenders, and only the way to a range. The conditions cross.
* A range allows the court every amount in it and forbids every other. Read as two duties only, 10.000 KM honours both (`shared_amount`).
* Mitigation (ZoP čl. 46) lowers a minimum, never a ceiling: the witness fine is above the lower ceiling.

**The open doubt.** Two offenders joined by 'ili' are different facts, which are often compared one by one. Then for a shooting organisation tač. 10 is the narrower rule, by its words 'do strelišta', and its lighter fine prevails
(`settled_if_offender_alone`). If those words only describe the breach of čl. 49 st. 2, without narrowing it (the weapon may be used on ranges only), the conditions are equal and the conflict stays
(`conflict_if_range_describes`). No clause decides.

**Left out**: that čl. 48 st. 2, cited for hunting associations, has another subject since 67/26 (the paper is now in st. 4); it does not bear on the shooting organisation.
-/

namespace BihLaw.Findings.Bih4067

open BihLaw BihLaw.Patterns

inductive Lender where
  /-- 'streljačka organizacija' -/
  | shooting
  /-- 'lovačko udruženje' -/
  | hunting
  | other
  deriving Repr, DecidableEq

/-- A weapon on loan, carried by the borrower. -/
structure Loan where
  lender : Lender
  /-- The lender is a legal person. -/
  legalPerson : Bool
  /-- The weapon is a sports weapon (otherwise a hunting weapon). -/
  sports : Bool
  /-- The borrower carries or transports the weapon. -/
  carried : Bool
  /-- The way is to a range ('do strelišta'); otherwise, for instance, to a repairer. -/
  toRange : Bool
  /-- The lender issued the document for it. -/
  document : Bool
  deriving Repr, DecidableEq

/-- The fine imposed, in KM. -/
abbrev FineKM := Nat

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Закон о оружју и муницији",
    gazette := "Službeni glasnik Republike Srpske 26/16, 18/17, 31/18, 58/19, 86/24 (odluka Ustavnog suda), 62/25, 67/26", article }

/-- čl. 73 st. 1 tač. 12 (quoted above). Conditions: a legal person; a shooting organisation; a sports weapon that is transported; no document issued. Allowed: 10.000 to 15.000 KM. -/
def heavier : Norm Loan FineKM :=
  { source := src "čl. 73 st. 1 tač. 12"
    enacted := 20160412
    scope := fun s => s.legalPerson = true ∧ s.lender = .shooting ∧ s.sports = true ∧ s.carried = true ∧ s.document = false
    deontic := .permission fun _ c => 10000 ≤ c ∧ c ≤ 15000 }

/-- čl. 74 st. 1 tač. 10 (quoted above). Conditions: a legal person; a shooting organisation with a sports weapon (čl. 49) or a hunting association with a hunting weapon (čl. 48); a weapon carried to a range; no certificate issued.
Compliant: 5.000 to 10.000 KM. -/
def lighter : Norm Loan FineKM :=
  { source := src "čl. 74 st. 1 tač. 10"
    enacted := 20160412
    scope := fun s => s.legalPerson = true ∧ ((s.lender = .shooting ∧ s.sports = true) ∨ (s.lender = .hunting ∧ s.sports = false)) ∧
      s.carried = true ∧ s.toRange = true ∧ s.document = false
    deontic := .duty fun _ c => 5000 ≤ c ∧ c ≤ 10000 }

/-- A shooting club lends a member a sports rifle to take to the range and issues no document. -/
def clubRifle : Loan := { lender := .shooting, legalPerson := true, sports := true, carried := true, toRange := true, document := false }

/-- The same rifle on the way to a repairer: tač. 12 only. -/
def toRepairer : Loan := { clubRifle with toRange := false }

/-- A hunting association and a hunting rifle on the way to a range: tač. 10 only. -/
def huntingRifle : Loan := { clubRifle with lender := .hunting, sports := false }

theorem collide : Collide heavier lighter clubRifle :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl ⟨rfl, rfl⟩, rfl, rfl, rfl⟩,
    12000, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩

/-- The witness in words: the club above is a shooting organisation that issued no document to a member carrying a sports rifle, and the way is to a range, so it falls under both items. Čl. 73 allows a fine of 12.000 KM; čl. 74
forbids every fine above 10.000 KM. Each item has cases the other lacks, in one act, without a clause between them. -/
theorem conflict : GenuineConflict heavier lighter :=
  genuine_of_one_act (s := clubRifle) collide rfl (t₁ := toRepairer) (t₂ := huntingRifle)
    ⟨rfl, rfl, rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.2.2.1)
    ⟨rfl, Or.inr ⟨rfl, rfl⟩, rfl, rfl, rfl⟩ (fun h => Lender.noConfusion h.2.1)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Controls -/

/-- čl. 74 st. 1 tač. 10 for the shooting organisation alone. -/
def lighterShooting : Norm Loan FineKM :=
  { lighter with scope := fun s => lighter.scope s ∧ s.lender = .shooting }

/-- Control: offender by offender, with 'do strelišta' as a condition, the lighter item is the special one and prevails. -/
theorem settled_if_offender_alone : Settled lighterShooting heavier :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ ⟨⟨hl, hk, hc, _, hd⟩, hs⟩ => ⟨hl, hs, hk.elim (fun h => h.2) (fun h => Lender.noConfusion (hs.symm.trans h.1)), hc, hd⟩,
      toRepairer, ⟨rfl, rfl, rfl, rfl, rfl⟩, fun h => Bool.noConfusion h.1.2.2.2.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- čl. 74 st. 1 tač. 10 for the shooting organisation, 'do strelišta' only describing the breach of čl. 49 st. 2. -/
def lighterDescribed : Norm Loan FineKM := { lighter with scope := heavier.scope }

/-- Control: then both items have the same conditions and the conflict stays. -/
theorem conflict_if_range_describes : GenuineConflict heavier lighterDescribed :=
  ⟨clubRifle, ⟨collide.1, Norm.applies_of_no_exceptions rfl collide.1.1, collide.2.2⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Read as duties only, the two ranges share exactly 10.000 KM. -/
theorem shared_amount (c : Nat) : ((10000 ≤ c ∧ c ≤ 15000) ∧ (5000 ≤ c ∧ c ≤ 10000)) ↔ c = 10000 := by omega

/-- The fines fixed for each of two misdemeanours (ZoP čl. 48 st. 1). -/
structure Fixings where
  underArt73 : FineKM
  underArt74 : FineKM
  deriving Repr, DecidableEq

def heavierIfTwo : Norm Loan Fixings :=
  { source := heavier.source, scope := heavier.scope, deontic := .duty fun _ f => 10000 ≤ f.underArt73 ∧ f.underArt73 ≤ 15000 }

def lighterIfTwo : Norm Loan Fixings :=
  { source := lighter.source, scope := lighter.scope, deontic := .duty fun _ f => 5000 ≤ f.underArt74 ∧ f.underArt74 ≤ 10000 }

theorem no_collision_if_two (s : Loan) : ¬ Collide heavierIfTwo lighterIfTwo s :=
  fun ⟨_, _, h⟩ => h ⟨12000, 6000⟩ ⟨⟨by decide, by decide⟩, by decide, by decide⟩

end BihLaw.Findings.Bih4067
