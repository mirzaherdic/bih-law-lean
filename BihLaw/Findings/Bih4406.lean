import BihLaw.Patterns.Numeric

/-!
# BIH-4406: the supplement for a war honour and the permanent allowance in Kanton Sarajevo

Formalized in MH-3756.

FBiH Zakon o posebnim pravima dobitnika ratnih priznanja i odlikovanja i članova njihovih porodica (ZPD; 70/05 to 6/26; paragraphs by position):
* čl. 11 st. 2: 'Mjesečni novčani dodatak iz čl. 5. i 6. ovog Zakona ne utječe na korištenje prava na novčanu naknadu za vrijeme nezaposlenosti, … kao ni
  na ostala prava koja lica iz člana 2. ovog Zakona ostvaruju po drugim propisima.'
* čl. 5: base 730 KM, 50 % for most honours (365 KM), also 'za vrijeme nezaposlenosti'.

Kanton Sarajevo, Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom (KSS; 38/14 to 13/25):
* čl. 19 st. 1: 'Stalna novčana pomoć utvrđuje se u mjesečnom iznosu u visini razlike ukupnih prihoda članova domaćinstva i iznosa najnižeg primanja
  domaćinstva koji se smatra dovoljnim za izdržavanje u smislu člana 18. ovog zakona.'
* čl. 9 st. 1 item 4: the income includes 'primanja po propisima iz invalidsko-boračke zaštite i zaštite civilnih žrtava rata'. ZPD counts itself among those
  rules (čl. 3 st. 1: 'i drugim propisima iz oblasti boračko-invalidske zaštite').

**What 'ne utječe' means.** Taken: the amount and the grant of another right are the same with the supplement as without it. A means test that counts it
makes it affect that right, and čl. 11 st. 2 names 'ostala prava … po drugim propisima' with no exception for rights that depend on income. The other
reading: the supplement does not take a right away as such, while income tests go on counting it (`no_collision_if_only_no_bar`). For it speaks that
the permanent allowance is for those without means, and that the right the paragraph names, the unemployment benefit, does not depend on income. The
words decide neither; the same question stands in BIH-2819, BIH-2979 and BIH-4405.

**FBiH social protection law čl. 27 st. 1** leaves to the canton the 'prihodi koji se uzimaju u obzir', and st. 3 does not name the supplement. It is of 1999; ZPD
is later and speaks of this one receipt, so the canton's choice is read within it. If ZPD gave way to it, the pair would be settled for the canton
(`settled_if_choice_is_cantonal`).

**BIH-2819 and BIH-2979** set the same paragraph against later federal laws, where the later date may settle the pair. That does not arise here: the
norm against it is a canton's, another legal order.

**The witness** is resident for four years: after ten the holder would also have a monthly receipt of the canton (KSV čl. 4 st. 2, čl. 51), which counts
on any reading.
-/

namespace BihLaw.Findings.Bih4406

open BihLaw BihLaw.Patterns

/-- A person living alone who claims the permanent allowance. Amounts per month, in fening. -/
structure Case where
  /-- a holder of a war honour (ZPD čl. 2) who receives the supplement -/
  holder : Bool
  /-- every condition of the allowance other than income: unfit for work, no relatives able to maintain the person (FBiH law čl. 22), citizenship, a year of
  residence, no excess property or business, not the same right elsewhere (KSS čl. 6, 7, 8, 21, 22) -/
  otherConditions : Bool
  /-- the supplement of ZPD čl. 5 -/
  supplement : Nat
  /-- all other income that counts under KSS čl. 9 -/
  otherIncome : Nat
  /-- the amount held sufficient (KSS čl. 18) -/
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
  { jurisdiction := .canton "Sarajevo", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom"
    gazette := "Službene novine Kantona Sarajevo 38/14 (prečišćeni tekst), 38/16, 44/17, 28/18, 52/21, 40/22, 13/25"
    article := "čl. 9 st. 1 tač. 4, čl. 19 st. 1" }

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

/-- KSS čl. 19 st. 1 with čl. 9 st. 1 item 4 (quoted above). Condition encoded: the other conditions of the allowance. Compliant: the allowance is the
difference between the sufficient amount and the whole income, the supplement included. -/
def difference : Norm Case (Qty .fening) :=
  { source := cantonSrc
    scope := fun s => s.otherConditions = true
    deontic := exactly fun s => ⟨withIt s⟩ }

/-- A holder of 66, without work or a pension, alone, four years in the canton; 365 KM of supplement, 240 KM sufficient in 2026. -/
def witness : Case := { holder := true, otherConditions := true, supplement := 36500, otherIncome := 0, enough := 24000 }

/-- The witness in words: the supplement is the holder's only income. The federal law has it leave the allowance as it is, 240 KM; the cantonal law counts
it, so that no difference is left and the allowance is refused. -/
theorem conflict : GenuineConflict (noEffect .none) difference := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl, ?_⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  intro c ⟨h₁, h₂⟩
  have a : c.val = 24000 := h₁
  have b : c.val = 0 := congrArg Qty.val h₂
  omega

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

end BihLaw.Findings.Bih4406
