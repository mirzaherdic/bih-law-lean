import BihLaw.Patterns.Numeric

/-!
# BIH-4405: the supplement for a war honour and the end of the subsistence allowance in Kanton Sarajevo

Formalized in MH-3755.

FBiH Zakon o posebnim pravima dobitnika ratnih priznanja i odlikovanja i članova njihovih porodica (70/05 to 6/26; paragraphs by position):
* čl. 11 st. 2: 'Mjesečni novčani dodatak iz čl. 5. i 6. ovog Zakona ne utječe na korištenje prava na novčanu naknadu za vrijeme nezaposlenosti, … kao ni na ostala prava koja lica iz člana 2. ovog Zakona ostvaruju po drugim propisima.'
* čl. 5: 50 % of the base of 730 KM for most honours (365 KM), also 'za vrijeme nezaposlenosti'.

Kanton Sarajevo, Zakon o dopunskim pravima boraca – branitelja Bosne i Hercegovine (31/22 with 8/24 and 13/25, consolidated by the project):
* čl. 60 st. 2 tač. b: the right to the subsistence allowance ends 'ostvarivanjem prava na mjesečnu naknadu po federalnom propisu, ostvarivanjem prihoda po osnovu izdavanja u zakup nekretnina, ukoliko po navedenom demobilizirani branioc … ostvaruje
  mjesečne prihode u većem iznosu od 50% minimalne penzije'.
* čl. 57 st. 2: on entry, 'ako ostvaruje mjesečne prihode u iznosu manjem od 50% minimalne penzije'. St. 4 leaves only a care allowance out of the income.

**BIH-2819 does not decide this pair.** There both laws are federal and the later one prevails. Here the norms are of two legal orders, where neither date nor specialty orders them.

**What the words leave open**, each proved below:
* 'Ne utječe' may mean that the supplement is no bar as such, while income tests go on counting it (`no_collision_if_only_no_bar`). Taken: the other right is the same with the supplement as without it. The same question stands in BIH-4406.
* The federal law on demobilised veterans (54/19 čl. 20) has the cantons set 'uslove, način i postupak' of this allowance for veterans outside its čl. 19. If that federal law of 2019 lets them count the supplement too, the cantonal rule is the one to
  apply (`settled_if_conditions_are_cantonal`). It does not mention the supplement.
* 'Mjesečna naknada' may not take in a 'mjesečni novčani dodatak' (`no_collision_if_dodatak_is_no_naknada`). The same supplement still counts on entry, where every income does (`conflict_on_entry`).

**The witness** has lived in the canton for ten years (čl. 4 st. 2), so may also claim the canton's own monthly receipt for the honour (čl. 51), which is given on a claim; the witness has not claimed it. It would be no benefit under a federal rule.
The lowest pension is not in the corpus: the limit of 300 KM is invented.
-/

namespace BihLaw.Findings.Bih4405

open BihLaw BihLaw.Patterns

/-- An unemployed demobilised veteran under 57 in a month for which the municipal service decides on the allowance. Amounts per month, in KM. -/
structure Case where
  /-- holder of a war honour (honours law čl. 2) -/
  holder : Bool
  /-- meets the conditions of čl. 4 and 57 other than the income -/
  otherConditions : Bool
  /-- the supplement of the honours law čl. 5; 0 if none -/
  supplement : Nat
  /-- income from the sources of čl. 60 st. 2 tač. b other than the supplement -/
  listed : Nat
  /-- income from any other source -/
  unlisted : Nat
  /-- 50 % of the lowest pension -/
  limit : Nat
  deriving Repr

inductive Step where
  /-- the right is recognised or goes on -/
  | stands
  /-- the claim is refused or the right ends -/
  | none
  deriving DecidableEq, Repr

def fedSrc : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o posebnim pravima dobitnika ratnih priznanja i odlikovanja i članova njihovih porodica"
    gazette := "Službene novine Federacije BiH 70/05, 61/06, 9/10, 90/17, 29/22, 60/24, 6/26", article := "čl. 11 st. 2" }

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o dopunskim pravima boraca – branitelja Bosne i Hercegovine"
    gazette := "Službene novine Kantona Sarajevo 31/22, 8/24, 13/25", article }

/-- Čl. 11 st. 2 of the honours law (quoted above), for this allowance. Conditions: a holder with the supplement who meets the other conditions and whose income without the supplement is under the limit. Compliant: the right stands, as it would without
the supplement. -/
def noEffect : Norm Case Step :=
  { source := fedSrc, enacted := 20051223
    scope := fun s => s.holder = true ∧ s.otherConditions = true ∧ 0 < s.supplement ∧ s.listed + s.unlisted < s.limit
    deontic := .duty fun _ c => c = .stands }

/-- Čl. 60 st. 2 tač. b (quoted above). Conditions: the other conditions, and income from the listed sources, the supplement as a monthly benefit under a federal rule among them, over the limit. Compliant: the right ends. -/
def incomeEnd : Norm Case Step :=
  { source := cantonSrc "čl. 60 st. 2 tač. b"
    scope := fun s => s.otherConditions = true ∧ s.limit < s.listed + s.supplement
    deontic := .duty fun _ c => c = .none }

/-- An unemployed veteran of 50 with the allowance and 100 KM of rent, to whom the supplement of 365 KM is awarded; invented limit of 300 KM. -/
def witness : Case := { holder := true, otherConditions := true, supplement := 365, listed := 100, unlisted := 0, limit := 300 }

theorem fed_governs : noEffect.applies witness := Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide, by decide⟩

/-- The witness in words: without the supplement the income is 100 KM and the right stands, and the federal law has it stand with the supplement too; the cantonal law counts 465 KM and ends it. Two legal orders: no reconciling rule decides. -/
theorem conflict : GenuineConflict noEffect incomeEnd :=
  ⟨witness, ⟨fed_governs, Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, fun _ ⟨h1, h2⟩ => Step.noConfusion (h1.symm.trans h2)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Čl. 57 st. 2 with st. 4 on entry: whoever has an income of the limit or more, from any source but a care allowance, has no right. -/
def entryBar : Norm Case Step :=
  { source := cantonSrc "čl. 57 st. 2"
    scope := fun s => s.otherConditions = true ∧ s.limit ≤ s.listed + s.unlisted + s.supplement
    deontic := .duty fun _ c => c = .none }

/-- The same clash on entry, where the kind of income does not matter. -/
theorem conflict_on_entry : GenuineConflict noEffect entryBar :=
  ⟨witness, ⟨fed_governs, Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, fun _ ⟨h1, h2⟩ => Step.noConfusion (h1.symm.trans h2)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-! ## Controls: the readings not taken -/

/-- The supplement is no bar as such, and an income test may count it: ending the right over the limit keeps both. -/
def onlyNoBar : Norm Case Step :=
  { noEffect with deontic := .duty fun s c => c = .stands ∨ (s.limit < s.listed + s.supplement ∧ c = .none) }

theorem no_collision_if_only_no_bar (s : Case) : ¬ Collide onlyNoBar incomeEnd s :=
  fun h => h.2.2 .none ⟨Or.inr ⟨h.2.1.1.2, rfl⟩, rfl⟩

/-- If the honours law gave way to the conditions the later federal law leaves to the cantons, the pair would be settled for the canton. -/
theorem settled_if_conditions_are_cantonal :
    Settled incomeEnd { noEffect with yields := fun src => src = incomeEnd.source } := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Jurisdiction.noConfusion hp.1
  | posterior => exact Jurisdiction.noConfusion hp.1
  | superior =>
    rcases hp.1 with h | h | h
    · exact Jurisdiction.noConfusion h.1
    · exact Jurisdiction.noConfusion h.1
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

/-- If a 'dodatak' is no 'mjesečna naknada', čl. 60 does not count it and nothing collides there. -/
theorem no_collision_if_dodatak_is_no_naknada (s : Case) :
    ¬ Collide noEffect { incomeEnd with scope := fun s => s.otherConditions = true ∧ s.limit < s.listed } s := by
  intro ⟨⟨h1, _⟩, ⟨h2, _⟩, _⟩
  have h3 : s.listed + s.unlisted < s.limit := h1.2.2.2
  have h4 : s.limit < s.listed := h2.2
  omega

end BihLaw.Findings.Bih4405
