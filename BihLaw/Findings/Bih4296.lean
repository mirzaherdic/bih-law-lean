import BihLaw.Patterns.Numeric

/-!
# BIH-4296: the supplement for a war honour and the permanent allowance in Unsko-sanski kanton

Formalized in MH-3739; the same question as BIH-4406 (Kanton Sarajevo).

FBiH Zakon o posebnim pravima dobitnika ratnih priznanja i odlikovanja i članova njihovih porodica (ZPD; 70/05 to 6/26; paragraphs by position):
* čl. 11 st. 2: 'Mjesečni novčani dodatak iz čl. 5. i 6. ovog Zakona ne utječe na korištenje prava na novčanu naknadu za vrijeme nezaposlenosti, … kao ni
  na ostala prava koja lica iz člana 2. ovog Zakona ostvaruju po drugim propisima.'

Unsko-sanski kanton, Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom (USK; 9/26, 13/26):
* čl. 13: 'Stalna novčana pomoć utvrđuje se u mjesečnom iznosu u visini razlike između najnižeg primanja dovoljnog za izdržavanje u smislu člana 12. ovog
  Zakona i ukupnog prihoda domaćinstva.'
* čl. 14 st. 1 item 5: the income includes 'primanja po propisima o boračko-invalidskoj zaštiti i zaštiti civilnih žrtava rata'. ZPD counts itself among those
  rules (čl. 3 st. 1: 'i drugim propisima iz oblasti boračko-invalidske zaštite'); if it were not one, item 8 ('te drugih prihoda') would cover it.
* čl. 14 st. 4, the receipts that are no income, does not name the supplement.

**What 'ne utječe' means.** Taken: the amount and the grant of another right are the same with the supplement as without it. The other reading: the supplement does
not take a right away as such, while income tests go on counting it (`no_collision_if_only_no_bar`). For it speaks that the permanent allowance is for those
without means, and that the right the paragraph names, the unemployment benefit, does not depend on income. The words decide neither; BIH-4406 was left a
candidate for this after two proofs, and this finding has no text of its own that decides.

**FBiH social protection law (36/99) čl. 27 st. 1** leaves to the canton the 'prihodi koji se uzimaju u obzir'; its st. 3 does not name the supplement, and čl. 22 and 25
themselves go by the whole income. If ZPD gave way to that choice, the pair would be settled for the canton (`settled_if_choice_is_cantonal`). ZPD is later
and speaks of this one receipt, so the choice is read within it.

**Amounts.** The sufficient amount is a share of a base the Government sets (USK čl. 7, 12), which is not in the corpus; the collision is proved for every such amount
(`collides_whatever_is_sufficient`).
-/

namespace BihLaw.Findings.Bih4296

open BihLaw BihLaw.Patterns

/-- A person living alone who claims the permanent allowance. Amounts per month, in fening. -/
structure Case where
  /-- a holder of a war honour (ZPD čl. 2) who receives the supplement -/
  holder : Bool
  /-- every condition of the allowance other than income: unfit for work, no relatives able to maintain the person (FBiH law čl. 22),
  six months in the canton, no dwelling beyond the need, no vehicle (USK čl. 8, 10, 11, 15, 111) -/
  otherConditions : Bool
  /-- the supplement of ZPD čl. 5 -/
  supplement : Nat
  /-- all other income that counts under USK čl. 14 -/
  otherIncome : Nat
  /-- the amount held sufficient (USK čl. 12) -/
  enough : Nat
  deriving Repr

inductive Effect where
  /-- the other right is as it would be without the supplement -/
  | none
  /-- the supplement is no bar as such; an income test may count it -/
  | noBar
  deriving DecidableEq, Repr

def fedSrc : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o posebnim pravima dobitnika ratnih priznanja i odlikovanja i članova njihovih porodica"
    gazette := "Službene novine Federacije BiH 70/05, 61/06, 9/10, 90/17, 29/22, 60/24, 6/26", article := "čl. 11 st. 2" }

def cantonSrc : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom"
    gazette := "Službeni glasnik Unsko-sanskog kantona 9/26 – prečišćeni tekst, 13/26"
    article := "čl. 13, čl. 14 st. 1 tač. 5" }

/-- The difference to the sufficient amount without the supplement (0 where there is none). -/
def without (s : Case) : Nat := s.enough - s.otherIncome

/-- The difference with the supplement counted. -/
def withIt (s : Case) : Nat := s.enough - (s.otherIncome + s.supplement)

/-- ZPD čl. 11 st. 2 (quoted above), for the permanent allowance. Conditions encoded: a holder who receives the supplement and meets the other conditions of
the allowance. Compliant: the allowance (0: refused) is what it would be without the supplement. -/
def noEffect (e : Effect) : Norm Case (Qty .fening) :=
  { source := fedSrc
    scope := fun s => s.holder = true ∧ s.otherConditions = true
    deontic := .duty fun s c =>
      match e with
      | .none => c.val = without s
      | .noBar => c.val = without s ∨ c.val = withIt s }

/-- USK čl. 13 with čl. 14 st. 1 item 5 (quoted above). Condition encoded: the other conditions of the allowance. Compliant: the allowance is the
difference between the sufficient amount and the whole income, the supplement included. -/
def difference : Norm Case (Qty .fening) :=
  { source := cantonSrc
    scope := fun s => s.otherConditions = true
    deontic := exactly fun s => ⟨withIt s⟩ }

/-- A holder of 66, without work or a pension, alone, unable to work; the supplement of 365 KM (50 % of 730 KM, ZPD čl. 5) is the only income. -/
def holder (enough : Nat) : Case := { holder := true, otherConditions := true, supplement := 36500, otherIncome := 0, enough := enough }

/-- Whatever amount the canton holds sufficient, the supplement lowers the allowance or ends it. -/
theorem collides_whatever_is_sufficient (e : Nat) (he : 0 < e) : Collide (noEffect .none) difference (holder e) := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl, ?_⟩
  intro c ⟨h₁, h₂⟩
  have a : c.val = e - 0 := h₁
  have b : c.val = e - (0 + 36500) := congrArg Qty.val h₂
  omega

/-- The witness in words, with 200 KM as the sufficient amount (a figure for the example): the federal law has the supplement leave the allowance as it is, 200 KM;
the cantonal law counts it, so that no difference is left. -/
theorem conflict : GenuineConflict (noEffect .none) difference :=
  ⟨holder 20000, collides_whatever_is_sufficient 20000 (by decide),
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control, the reading not taken: if the supplement is only no bar as such, the canton's difference honours both. -/
theorem no_collision_if_only_no_bar (s : Case) : ¬ Collide (noEffect .noBar) difference s :=
  fun h => h.2.2 ⟨withIt s⟩ ⟨Or.inr rfl, rfl⟩

/-- Control, the reading not taken: if ZPD gave way to the income the canton chooses to count, the pair would be settled for the canton. -/
theorem settled_if_choice_is_cantonal :
    Settled difference { noEffect .none with yields := fun src => src = cantonSrc } := by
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

/-- Control: without a supplement nothing collides. -/
theorem no_collision_without_supplement (e : Effect) (s : Case) (h : s.supplement = 0) : ¬ Collide (noEffect e) difference s := by
  intro hc
  have hw : withIt s = without s := by simp [withIt, without, h]
  cases e
  · exact hc.2.2 ⟨withIt s⟩ ⟨hw, rfl⟩
  · exact hc.2.2 ⟨withIt s⟩ ⟨Or.inr rfl, rfl⟩

end BihLaw.Findings.Bih4296
