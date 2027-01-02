import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2947 (rejected): craftsman in Srednjobosanski kanton who sells ammunition to a buyer without a weapon document: 100–1.000 KM (čl. 71 st. 1 tač. d) vs 100–500 KM (čl. 75 st. 3 with st. 1 tač. u, čl. 58 st. 3)

Formalized in MH-3880. Zakon o nabavci, držanju i nošenju oružja i municije, Službene novine Srednjobosanskog kantona 12/14, 9/15, 10/22 (the
amendments are applied in `corpus/`).

**The text.**
* čl. 71 st. 1 tač. d: 'Novčanom kaznom u iznosu od 100,00 KM do 1.000,00 KM kaznit će se fizičko lice, odgovorno lice u pravnom licu i obrtnik za
  prekršaj: … ako municiju za oružje B kategorije proda, pokloni ili preda fizičkom ili pravnom licu koje nema važeću ispravu o oružju [stav (2)
  člana 29. i stav (1) člana 58. ovoga zakona]'
* čl. 75 st. 1 tač. u: 'ako postupi protivno odredbama stavova (2) i (3) člana 58. ovoga zakona'; st. 3: 'Za prekršaje iz stava (1) ovoga člana kaznit
  će se, novčanom kaznom u iznosu od 100,00 KM do 500,00 KM, odgovorno lice u pravnom licu i obrtnik.'
* čl. 58 st. 3: 'Pravno lice i obrtnik mogu prodati municiju samo licu koje ima važeću ispravu o oružju …'
* čl. 29 st. 2: 'Municiju se može prodati ili predati samo licu koje ima važeću ispravu o oružju.'

**One misdemeanour.** Čl. 29 st. 2 and čl. 58 st. 3 forbid a dealer the same sale to the same buyer: one prohibition stated twice. So both ranges bound
the one fine and a fine of 700 KM collides (`collide`). As two misdemeanours nothing would (`no_collision_if_two`).

**What is compared.** Tač. d names three acts ('proda, pokloni ili preda') and three offenders by 'ili' and 'i'. Selling, giving away and handing over are
different facts, and alternatives that are different facts are compared one by one (`docs/method/conflicts--fines-and-penalties.md`, 'Two fine ranges
for one act', MH-1247; applied to acts in BIH-1687), and so are the persons. Of čl. 58 st. 3 only the ban on the sale meets tač. d; the report within
eight days is another duty. So a dealer's sale is compared with a dealer's sale. 'Municija' in čl. 58 st. 3 is a class, compared whole; tač. d takes
from it the ammunition for category B weapons. Every sale under tač. d is then one under tač. u, and not the reverse: ammunition is also sold for
category C firearms (čl. 7 tač. c; čl. 3 tač. b item 1). Čl. 71 is the special rule and prevails (`settled`, `not_genuine`). Each keeps a use:
čl. 75 st. 3 the sale of other ammunition, the missing report and the duties of čl. 58 st. 2.

**The reading not taken.** Compared whole, tač. d also reaches gifts, so the conditions cross and the conflict would be genuine
(`genuine_if_compared_whole`). That division lets an act that is no part of the case (a gift) decide which rule governs a sale.

The craftsman stands for both offenders: the responsible person of a dealer company is named in both articles with the same ranges.
-/

namespace BihLaw.Findings.Bih2947

inductive Act where
  | sells
  /-- Gives away or hands over ('pokloni ili preda'). -/
  | givesAway
  deriving DecidableEq, Repr

/-- A craftsman with an approval to trade in weapons (or the responsible person of such a company) who passes on ammunition. -/
structure Case where
  act : Act
  /-- The ammunition is for a category B weapon; if not, for another firearm, as one of category C. -/
  forCategoryB : Bool
  /-- The recipient has a valid weapon document. -/
  hasDocument : Bool
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o nabavci, držanju i nošenju oružja i municije",
    gazette := "Službene novine Srednjobosanskog kantona 12/14, 9/15, 10/22", article }

/-- čl. 71 st. 1 tač. d, for a sale (quoted above). Conditions encoded: a sale, ammunition for a category B weapon, a buyer without a valid document.
Allowed: a fine of 100 to 1.000 KM. -/
def range71 : Norm Case Nat :=
  { source := src "čl. 71 st. 1 tač. d"
    scope := fun s => s.act = .sells ∧ s.forCategoryB = true ∧ s.hasDocument = false
    deontic := .permission fun _ c => 100 ≤ c ∧ c ≤ 1000 }

/-- čl. 75 st. 3 with st. 1 tač. u and čl. 58 st. 3 (quoted above). Conditions encoded: a sale, any ammunition, a buyer without a valid document.
Compliant: a fine of 100 to 500 KM. -/
def range75 : Norm Case Nat :=
  { source := src "čl. 75 st. 3, st. 1 tač. u, čl. 58 st. 3"
    scope := fun s => s.act = .sells ∧ s.hasDocument = false
    deontic := .duty fun _ c => 100 ≤ c ∧ c ≤ 500 }

/-- A gunsmith sells pistol ammunition to a customer without a document. -/
def witness : Case := { act := .sells, forCategoryB := true, hasDocument := false }

/-- The literal collision: 700 KM is allowed by čl. 71 and above the ceiling of čl. 75 st. 3. -/
theorem collide : Collide range71 range75 witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    700, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩

/-- Every sale under čl. 71 tač. d is one under čl. 75 tač. u; the sale of ammunition for a category C firearm is under čl. 75 alone. -/
theorem more_specific : MoreSpecific range71 range75 :=
  ⟨fun _ h => ⟨h.1, h.2.2⟩, { witness with forCategoryB := false }, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h.2.1⟩

/-- Čl. 71 st. 1 tač. d prevails as the special rule. -/
theorem settled : Settled range71 range75 :=
  settled_specialis_within_act rfl rfl rfl more_specific (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine : ¬ GenuineConflict range71 range75 :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-! ## Readings not taken -/

/-- čl. 71 st. 1 tač. d with all the acts it names. -/
def range71Whole : Norm Case Nat :=
  { range71 with scope := fun s => s.forCategoryB = true ∧ s.hasDocument = false }

/-- Compared whole, the conditions cross (a gift; ammunition for category C) and the conflict would be genuine. -/
theorem genuine_if_compared_whole : GenuineConflict range71Whole range75 :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      700, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { witness with act := .givesAway }) ⟨rfl, rfl⟩ (fun h => Act.noConfusion h.1))
      (not_moreSpecific_of (t := { witness with forCategoryB := false }) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- A fine fixed for one of two misdemeanours: `under71` tells which article it is fixed under. -/
structure Fixing where
  under71 : Bool
  amount : Nat

def range71IfTwo : Norm Case Fixing :=
  { source := range71.source, scope := range71.scope
    deontic := .permission fun _ f => f.under71 = true ∧ 100 ≤ f.amount ∧ f.amount ≤ 1000 }

def range75IfTwo : Norm Case Fixing :=
  { source := range75.source, scope := range75.scope
    deontic := .duty fun _ f => f.under71 = false → 100 ≤ f.amount ∧ f.amount ≤ 500 }

/-- As two misdemeanours (FBiH Zakon o prekršajima čl. 24 st. 1), each with its own fine, nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide range71IfTwo range75IfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih2947
