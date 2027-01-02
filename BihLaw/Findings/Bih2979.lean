import BihLaw.Patterns.Numeric

/-!
# BIH-2979 (rejected): the supplement for a war honour does not affect other rights (FBiH honours law čl. 11 st. 2) vs veterans' benefits count in the income for the child allowance (FBiH law on support to families with children čl. 5 st. 3 tač. c, čl. 13 st. 1 tač. a)

Decided in MH-3083, as BIH-2819 in MH-3081: the same paragraph against a later federal income limit. Both laws are consolidated by the project.

* Zakon o posebnim pravima dobitnika ratnih priznanja i odlikovanja … čl. 11 st. 2: 'Mjesečni novčani dodatak iz čl. 5. i 6. ovog Zakona ne utječe na korištenje prava na novčanu naknadu za vrijeme nezaposlenosti … kao ni na ostala prava
  koja lica iz člana 2. ovog Zakona ostvaruju po drugim propisima.' No amendment touched it. In force on 23. 12. 2005.
* Zakon o materijalnoj podršci porodicama s djecom … čl. 5 st. 3: 'Prilikom obračuna prihoda po članu porodice u obzir se uzimaju: … c) primanja po propisima o boračko-invalidskoj zaštiti …'; čl. 13 st. 1 tač. a: the allowance if the income per
  member does 'ne prelaze 40% … najniže plate'. The law is of 52/22; both articles were written again by 58/24 (26. 7. 2024), in force on 3. 8. 2024. Either date is later than 2005.
* The supplement is a benefit 'po propisima o boračko-invalidskoj zaštiti': čl. 3 st. 1 of the honours law speaks of 'drugim propisima iz oblasti boračko-invalidske zaštite'.

**The later law prevails** (`settled`). One legal order, one rank, no clause on priority. The conditions cross: čl. 11 st. 2 covers every right under other rules, čl. 5 and 13 every family over the limit, also one without a supplement.

**The reading not taken**: čl. 11 st. 2 cut down to the child allowance and to the cases in which the supplement alone passes the limit. It is then special and earlier and the conflict genuine (`genuine_if_cut_down`). Čl. 11 st. 2 does not name the
child allowance. This is an inference. If 'ne utječe' did not speak of income tests, or the allowance, a right of the child (čl. 12 st. 1), were no right of a person of čl. 2, nothing would collide at all; neither answer leaves a finding.

The witness is a child of a killed holder, who is a person of čl. 2 (st. 2, 3) and has the supplement under čl. 6 st. 2. Amounts are in KM per family member a month.
-/

namespace BihLaw.Findings.Bih2979

open BihLaw BihLaw.Patterns

/-- A person of čl. 2 of the honours law, or a child of another family, whose right to a benefit is decided. Every condition of the child allowance other than income is met. -/
structure Case where
  /-- the supplement, per family member; 0 if none -/
  supplement : Nat
  /-- other income of čl. 5 st. 3, per family member -/
  other : Nat
  /-- 40 % of the lowest wage -/
  limit : Nat
  /-- the decision is on the child allowance -/
  childAllowance : Bool
  /-- the decision is on some other right under other rules -/
  otherRight : Bool
  deriving Repr

inductive Decision where
  | grant
  | refuse
  deriving DecidableEq, Repr

def honoursLaw : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o posebnim pravima dobitnika ratnih priznanja i odlikovanja i članova njihovih porodica"
    gazette := "Službene novine Federacije BiH 70/05, 61/06, 9/10, 90/17, 29/22, 60/24, 6/26", article := "čl. 11 st. 2" }

def familiesLaw : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o materijalnoj podršci porodicama s djecom u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 52/22, 58/24", article := "čl. 5 st. 3 tač. c, čl. 13 st. 1 tač. a" }

/-- Čl. 11 st. 2: a recipient of the supplement and a right under other rules. Compliant: what is granted without the supplement is granted with it. -/
def noEffect : Norm Case Decision :=
  { source := honoursLaw, enacted := 20051223
    scope := fun s => 0 < s.supplement ∧ (s.childAllowance = true ∨ s.otherRight = true)
    deontic := .duty fun s c => s.other ≤ s.limit → c = .grant }

/-- Čl. 5 st. 3 tač. c, čl. 13 st. 1 tač. a: the child allowance, and an income, the supplement included, over the limit. Compliant: no allowance. -/
def incomeLimit : Norm Case Decision :=
  { source := familiesLaw, enacted := 20240803
    scope := fun s => s.childAllowance = true ∧ s.limit < s.other + s.supplement
    deontic := .duty fun _ c => c = .refuse }

/-- 300 KM of other income and 180 KM of supplement per member, with a limit of 400 KM (invented sums). -/
def witness : Case := { supplement := 180, other := 300, limit := 400, childAllowance := true, otherRight := false }

theorem collide : Collide noEffect incomeLimit witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, Or.inl rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩,
    fun _ ⟨h1, h2⟩ => Decision.noConfusion ((h1 (by decide)).symm.trans h2)⟩

/-- A recipient of the supplement and another right. -/
def otherRightOnly : Case := { witness with childAllowance := false, otherRight := true }

/-- A family over the limit without a supplement. -/
def noSupplement : Case := { witness with supplement := 0, other := 500 }

theorem not_narrower : ¬ MoreSpecific noEffect incomeLimit ∧ ¬ MoreSpecific incomeLimit noEffect :=
  ⟨not_moreSpecific_of (t := otherRightOnly) ⟨by decide, Or.inr rfl⟩ (fun h => Bool.noConfusion h.1),
    not_moreSpecific_of (t := noSupplement) ⟨rfl, by decide⟩ (fun h => absurd h.1 (by decide))⟩

theorem posterior : PrevailsBy .posterior incomeLimit noEffect := ⟨rfl, rfl, by decide, by decide, by decide⟩

/-- **The law on support to families prevails**: it is later, and no rule points to the law of 2005. -/
theorem settled : Settled incomeLimit noEffect := by
  refine ⟨⟨.posterior, rfl, posterior⟩, fun β h => ?_⟩
  cases β with
  | specialis => exact not_narrower.1 h.2.2
  | posterior => exact absurd h.2.2.2.2 (by decide)
  | express => exact h.elim id (fun h => h.1)
  | superior =>
    rcases h.1 with h | h | h
    · exact Rank.above_ne h.2 rfl
    · exact Rank.noConfusion h.2.1
    · exact h

/-- **BIH-2979 is no genuine conflict.** -/
theorem not_genuine : ¬ GenuineConflict noEffect incomeLimit :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inr settled) h

/-- Čl. 11 st. 2 cut down to the child allowance that the supplement alone carries over the limit. -/
def noEffectCutDown : Norm Case Decision :=
  { noEffect with scope := fun s => 0 < s.supplement ∧ s.childAllowance = true ∧ s.other ≤ s.limit ∧ s.limit < s.other + s.supplement }

/-- Control, the reading not taken: cut down so, the earlier rule is the narrower one and the rules of priority disagree. -/
theorem genuine_if_cut_down : GenuineConflict noEffectCutDown incomeLimit := by
  have hs : PrevailsBy .specialis noEffectCutDown incomeLimit :=
    ⟨rfl, rfl, fun _ h => ⟨h.2.1, h.2.2.2⟩, noSupplement, ⟨rfl, by decide⟩, fun h => absurd h.1 (by decide)⟩
  have hu := unsettled_specialis_posterior hs (show PrevailsBy .posterior incomeLimit noEffectCutDown from posterior)
  exact ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, by decide, by decide⟩, collide.2.1, collide.2.2⟩, hu.1, hu.2⟩

end BihLaw.Findings.Bih2979
