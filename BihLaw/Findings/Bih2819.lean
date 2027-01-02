import BihLaw.Patterns.Numeric

/-!
# BIH-2819 (rejected): the supplement for a war honour does not affect other rights (FBiH law on holders of war honours čl. 11 st. 2) vs a monthly benefit that brings the income over the limit ends the subsistence allowance (FBiH law on demobilised veterans čl. 26 st. 1 tač. b)

Decided in MH-3081. Both laws are consolidated by the project.

* Zakon o posebnim pravima dobitnika ratnih priznanja i odlikovanja … (70/05) čl. 11 st. 2: 'Mjesečni novčani dodatak iz čl. 5. i 6. ovog Zakona ne utječe na korištenje prava na novčanu naknadu za vrijeme nezaposlenosti … kao
  ni na ostala prava koja lica iz člana 2. ovog Zakona ostvaruju po drugim propisima.' No amendment touched it. In force on 23. 12. 2005 (published 15. 12., the eighth day).
* Zakon o pravima demobiliziranih branilaca … (54/19) čl. 26 st. 1 tač. b: the right to the allowance ends 'ostvarivanjem prava na mjesečnu naknadu po federalnim … propisima …, ukoliko po navedenom demobilizirani branilac
  ostvaruje mjesečne prihode u iznosu većem od 50% minimalne penzije …'. In force on 8. 8. 2019 (published 31. 7., the eighth day).

**The later law prevails** (`settled`). One legal order, one rank, no clause on priority.
* *The conditions cross.* Čl. 11 st. 2 covers every right under other rules, not only the allowance (`honourOnly`); čl. 26 covers every recipient over the limit, also one without an honour (`allowanceOnly`).
  So *specialis* points to neither law, and *posterior* points to the law of 2019.
* *The later law dealt with the question.* Its čl. 21 st. 2 (81/23) says what is not counted in the income: a care allowance under 36/99. The supplement is not named.

**The reading not taken**: čl. 11 st. 2 cut down to this allowance and to the cases in which the supplement alone carries the income over the limit. It is then strictly narrower and earlier, the rules disagree, and the conflict is
genuine (`genuine_if_cut_down`). Čl. 11 st. 2 does not name the allowance (it came fourteen years later), so that would add a condition the article does not have. This is an inference.

If the supplement were no 'mjesečna naknada', or 'ne utječe' did not speak of income tests, nothing would collide at all; neither answer leaves a finding.

Amounts are in KM; the limit is not in the corpus, so it is a field.
-/

namespace BihLaw.Findings.Bih2819

open BihLaw BihLaw.Patterns

/-- A person in a month in which the body decides whether a right goes on. -/
structure Person where
  /-- receives the supplement for a war honour (čl. 5 of the honours law); 0 if none -/
  supplement : Nat
  /-- other monthly income from the sources of čl. 26 st. 1 tač. b -/
  other : Nat
  /-- 50 % of the lowest pension of December 2024 as adjusted -/
  limit : Nat
  /-- uses the subsistence allowance -/
  allowance : Bool
  /-- uses some other right under other rules -/
  otherRight : Bool
  deriving Repr

inductive Step where
  | goesOn
  | ends
  deriving DecidableEq, Repr

def honoursLaw : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o posebnim pravima dobitnika ratnih priznanja i odlikovanja i članova njihovih porodica"
    gazette := "Službene novine Federacije BiH 70/05, 61/06, 9/10, 90/17, 29/22, 60/24, 6/26", article := "čl. 11 st. 2" }

def veteransLaw : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o pravima demobiliziranih branilaca i članova njihovih porodica"
    gazette := "Službene novine Federacije BiH 54/19, 29/22, 81/23, 60/24, 59/26", article := "čl. 26 st. 1 tač. b" }

/-- Čl. 11 st. 2: a recipient of the supplement who uses a right under other rules. Compliant: a right that goes on without the supplement goes on with it. -/
def noEffect : Norm Person Step :=
  { source := honoursLaw, enacted := 20051223
    scope := fun s => 0 < s.supplement ∧ (s.allowance = true ∨ s.otherRight = true)
    deontic := .duty fun s c => s.other ≤ s.limit → c = .goesOn }

/-- Čl. 26 st. 1 tač. b: a recipient of the allowance whose monthly income, the supplement included, is over the limit. Compliant: the right ends. -/
def incomeEnd : Norm Person Step :=
  { source := veteransLaw, enacted := 20190808
    scope := fun s => s.allowance = true ∧ s.limit < s.other + s.supplement
    deontic := .duty fun _ c => c = .ends }

/-- A recipient with 100 KM of other income and a supplement of 365 KM, with a limit of 300 KM (an invented limit). -/
def witness : Person := { supplement := 365, other := 100, limit := 300, allowance := true, otherRight := false }

theorem collide : Collide noEffect incomeEnd witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, Or.inl rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩,
    fun _ ⟨h1, h2⟩ => Step.noConfusion ((h1 (by decide)).symm.trans h2)⟩

/-- A holder of an honour who uses another right, not the allowance. -/
def honourOnly : Person := { witness with allowance := false, otherRight := true }

/-- A recipient over the limit without an honour. -/
def allowanceOnly : Person := { witness with supplement := 0, other := 400 }

theorem not_narrower : ¬ MoreSpecific noEffect incomeEnd ∧ ¬ MoreSpecific incomeEnd noEffect :=
  ⟨not_moreSpecific_of (t := honourOnly) ⟨by decide, Or.inr rfl⟩ (fun h => Bool.noConfusion h.1),
    not_moreSpecific_of (t := allowanceOnly) ⟨rfl, by decide⟩ (fun h => absurd h.1 (by decide))⟩

theorem posterior : PrevailsBy .posterior incomeEnd noEffect := ⟨rfl, rfl, by decide, by decide, by decide⟩

/-- **The law of 2019 prevails**: it is later, and no rule points to the law of 2005. -/
theorem settled : Settled incomeEnd noEffect := by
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

/-- **BIH-2819 is no genuine conflict.** -/
theorem not_genuine : ¬ GenuineConflict noEffect incomeEnd :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inr settled) h

/-- Čl. 11 st. 2 cut down to the allowance that the supplement alone carries over the limit. -/
def noEffectCutDown : Norm Person Step :=
  { noEffect with scope := fun s => 0 < s.supplement ∧ s.allowance = true ∧ s.other ≤ s.limit ∧ s.limit < s.other + s.supplement }

/-- Control, the reading not taken: cut down so, the earlier rule is the narrower one and the two rules of priority disagree. -/
theorem genuine_if_cut_down : GenuineConflict noEffectCutDown incomeEnd := by
  have hs : PrevailsBy .specialis noEffectCutDown incomeEnd :=
    ⟨rfl, rfl, fun _ h => ⟨h.2.1, h.2.2.2⟩, allowanceOnly, ⟨rfl, by decide⟩, fun h => absurd h.1 (by decide)⟩
  have hu := unsettled_specialis_posterior hs (show PrevailsBy .posterior incomeEnd noEffectCutDown from posterior)
  exact ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, by decide, by decide⟩, collide.2.1, collide.2.2⟩, hu.1, hu.2⟩

end BihLaw.Findings.Bih2819
