import BihLaw.Defeasible

/-!
# BIH-1919, second formalization (MH-1742): may the seal touch the name of the signatory's function?

Written without sight of the first module. Read in `corpus/`: Pravilnik o kancelarijskom poslovanju u Federaciji Bosne i
Hercegovine (96/19, 91/23), čl. 1–5, 50–52, 59, 93, 97–100; Pravilnik o sadržaju i načinu obavljanja uredskog poslovanja u
Županiji Zapadnohercegovačkoj (1/21), čl. 1–5, 58–60, 63–67, 72, 101, 105–109; Zakon o organizaciji organa uprave u Federaciji
Bosne i Hercegovine (35/05), čl. 1, 2, 145, 153, 154; Zakon o organizaciji tijela uprave u Županiji Zapadnohercegovačkoj
(9/06, 6/20), čl. 1, 2, 131.

* **FBiH čl. 51 st. 7**: "Na svakom službenom aktu koji se otprema stavlja se s lijeve strane potpisa ovlaštene službene osobe
  otisak pečata organa iz člana 1. ovog pravilnika i to tako da otisak pečata ne zahvati tekst naziva funkcije potpisnika akta."
* **ŽZH čl. 65 st. 1, 2**: "Na svakom aktu, s lijeve strane potpisa osobe ovlaštene za potpisivanje, stavlja se, otisak pečata
  obveznika vođenja uredskog poslovanja." "Otisak pečata se stavlja tako da manjim dijelom zahvati naziv službene dužnosti i potpis
  osobe ovlaštene za potpisivanje, ako posebnim propisima nije drukčije određeno."

**Both bind the canton's bodies.** FBiH čl. 1 names 'kantonalnim organima uprave', on the ground of čl. 153 st. 1 of 35/05; ŽZH
čl. 1 names 'tijelima uprave … županije'. Whether the Federation may regulate this for a canton is not decided here.

**The same text.** 'Naziv funkcije' (FBiH čl. 51 st. 6) and 'naziv dužnosti' (ŽZH čl. 64 st. 1) are both the line printed to the
right below the text, above the signatory's name.

**'Ako posebnim propisima nije drukčije određeno'** (ŽZH čl. 65 st. 2) is written as an exception: a special rule places the seal
otherwise on this kind of act. The FBiH rulebook is not such a rule: it is the general rule for the same acts of the same bodies,
and read as special it would leave the canton's rule nothing to say on any act that is sent out. `settled_if_special` shows what
that other reading would give. No act on seals is in `corpus/`, so none was read.

A situation is an act on paper: a seal is not pressed on an electronic one.
-/

namespace BihLaw.Findings.Bih1919CrossCheck

/-- Whose act it is, as FBiH čl. 1 and ŽZH čl. 1 and 2 list the bodies. -/
inductive Body where
  /-- federalni organ uprave -/
  | federal
  /-- tijelo uprave ili upravna organizacija županije -/
  | cantonal
  /-- gradska ili općinska služba za upravu -/
  | municipal
  /-- tijelo zakonodavne ili izvršne vlasti u županiji -/
  | legislativeOrExecutive
  /-- pravna osoba s javnim ovlastima, javno poduzeće, institucija osnovana županijskim propisom -/
  | publicLegalPerson
  /-- anyone else -/
  | other
  deriving DecidableEq

/-- One official act on paper. The body's seat is in the canton unless it is `federal`. -/
structure Act where
  body : Body
  /-- 'koji se otprema': it is sent out -/
  dispatched : Bool
  /-- it bears a facsimile put on it against the rules (FBiH čl. 59, ŽZH čl. 72) -/
  irregularFacsimile : Bool
  /-- a special rule places the seal otherwise on this kind of act -/
  specialRuleOnSeal : Bool

/-- Where the one imprint of the body's seal goes. -/
structure Imprint where
  /-- a seal is put on the act -/
  placed : Bool
  leftOfSignature : Bool
  touchesFunctionName : Bool
  touchesSignature : Bool
  /-- only the smaller part of the imprint lies over them -/
  bySmallerPart : Bool

def fbihSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Pravilnik o kancelarijskom poslovanju u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 96/19, 91/23"
    article := article }

def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .bylaw
    act := "Pravilnik o sadržaju i načinu obavljanja uredskog poslovanja u Županiji Zapadnohercegovačkoj"
    gazette := "Narodne novine Županije Zapadnohercegovačke 1/21"
    article := article }

/-- FBiH čl. 59 st. 2: 'takav akt neće ovjeriti pečatom'. -/
def fbihNoSeal : Exception Act :=
  { source := fbihSource "čl. 59 st. 2", holds := fun s => s.irregularFacsimile = true }

/-- ŽZH čl. 72 st. 2: 'na takav akt neće staviti otisak pečata'. -/
def cantonNoSeal : Exception Act :=
  { source := cantonSource "čl. 72 st. 2", holds := fun s => s.irregularFacsimile = true }

/-- ŽZH čl. 65 st. 2: 'ako posebnim propisima nije drukčije određeno'. -/
def cantonSpecialRule : Exception Act :=
  { source := cantonSource "čl. 65 st. 2", holds := fun s => s.specialRuleOnSeal = true }

/-- FBiH čl. 51 st. 7, for every body of čl. 1 and every official act sent out. In force 28. 12. 2019 (čl. 100). -/
def mustNotTouch : Norm Act Imprint :=
  { source := fbihSource "čl. 51 st. 7"
    enacted := 20191228
    scope := fun s => s.body ≠ .other ∧ s.dispatched = true
    exceptions := [fbihNoSeal]
    deontic := .duty fun _ c => c.placed = true ∧ c.leftOfSignature = true ∧ c.touchesFunctionName = false }

/-- ŽZH čl. 65 st. 2 with st. 1, for every body of čl. 1 and 2 and every act. In force 14. 2. 2021 (čl. 109). -/
def mustPartlyCover : Norm Act Imprint :=
  { source := cantonSource "čl. 65 st. 2"
    enacted := 20210214
    scope := fun s => s.body ≠ .other ∧ s.body ≠ .federal
    exceptions := [cantonNoSeal, cantonSpecialRule]
    deontic := .duty fun _ c => c.placed = true ∧ c.leftOfSignature = true ∧
      c.touchesFunctionName = true ∧ c.touchesSignature = true ∧ c.bySmallerPart = true }

/-- Two legal orders, neither norm yielding to the other. -/
theorem unsettled : ¬ Settled mustNotTouch mustPartlyCover ∧ ¬ Settled mustPartlyCover mustNotTouch :=
  unsettled_of_order_ne (by intro h; cases h) (fun h => h) (fun h => h)

/-- A letter a ministry of the canton sends to a citizen, signed by hand by the minister. -/
def witness : Act :=
  { body := .cantonal, dispatched := true, irregularFacsimile := false, specialRuleOnSeal := false }

theorem fbih_applies : mustNotTouch.applies witness := by
  refine ⟨⟨by decide, rfl⟩, ?_⟩
  intro e he
  simp only [mustNotTouch, List.mem_singleton] at he
  subst he
  intro h; cases h

theorem canton_applies : mustPartlyCover.applies witness := by
  refine ⟨⟨by decide, by decide⟩, ?_⟩
  intro e he
  simp only [mustPartlyCover, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl <;> (intro h; cases h)

/-- **FBiH čl. 51 st. 7 against ŽZH čl. 65 st. 2.** On the witness's letter the seal must leave the name of the minister's function
free and must partly cover it; without a seal the ministry breaks both rules. -/
theorem conflict : GenuineConflict mustNotTouch mustPartlyCover := by
  refine ⟨witness, ⟨fbih_applies, canton_applies, ?_⟩, unsettled⟩
  intro c ⟨h1, h2⟩
  exact Bool.noConfusion (h1.2.2.symm.trans h2.2.2.1)

/-! ## Controls -/

/-- An act that stays in the house falls outside the FBiH rule. -/
theorem no_collision_if_not_dispatched (s : Act) (h : s.dispatched = false) :
    ¬ Collide mustNotTouch mustPartlyCover s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.1.1.2)

/-- Where a special rule places the seal otherwise, the canton's rule gives way. -/
theorem no_collision_if_special_rule (s : Act) (h : s.specialRuleOnSeal = true) :
    ¬ Collide mustNotTouch mustPartlyCover s :=
  not_collide_of_defeated_right ⟨cantonSpecialRule, by simp [mustPartlyCover], h⟩

/-- The reading not taken: the FBiH rulebook itself as one of the 'posebni propisi'. -/
def mustPartlyCoverYielding : Norm Act Imprint :=
  { mustPartlyCover with yields := fun src => src.act = (fbihSource "").act }

/-- On that reading the canton's own clause would settle the pair. -/
theorem settled_if_special : Settled mustNotTouch mustPartlyCoverYielding := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.1 (by intro h; cases h)
  | posterior => exact absurd hp.1 (by intro h; cases h)
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.1 (by intro h; cases h)
    · exact absurd h.1 (by intro h; cases h)
    · exact h

end BihLaw.Findings.Bih1919CrossCheck
