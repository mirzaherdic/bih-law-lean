import BihLaw.Defeasible

/-!
# BIH-4362: which budget bears the cash benefits of civilian victims of war, Srednjobosanski kanton (rejected)

Formalized in MH-3774.

* "SZ": Srednjobosanski kanton, Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodica s djecom (10/05 to 4/26).
* "FZ": FBiH Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine (60/23; in force 17. 8. 2023, applied from 1. 1. 2024, čl. 58).

* SZ čl. 162 st. 1: 'Iz kantonalnog budžeta finansiraju se svi oblici socijalne zaštite, zaštite civilnih žrtava rata i zaštite porodica s djecom u skladu s
  ovim zakonom, a isplate korisnicima i davaocima usluga obavljaju se preko centra.'
* SZ čl. 161: 'Sredstva za finansiranje socijalne zaštite, zaštite civilnih žrtava rata i zaštite porodica s djecom osiguravaju se: – iz kantonalnog budžeta –
  iz općinskih budžeta … – iz drugih izvora u skladu s propisima Kantona i Federacije'.
* FZ čl. 11 st. 2: the benefits of st. 1 a to e 'finanisiraju iz federalnog i kantonalnih budžeta, i to u omjeru 70% iz federalnog i 30% iz kantonalnih
  budžeta'. Čl. 46 st. 2: the federal part 'doznačiće se nadležnom kantonalnom organu uprave'.

**No collision (`not_genuine`).** SZ itself lists, for the protection of civilian victims by name, funds 'iz drugih izvora u skladu s propisima … Federacije'. FZ
čl. 11 st. 2 is such a rule and the federal budget such a source. Čl. 162 st. 1 has the forms financed 'u skladu s ovim zakonom', so with čl. 161, and has no
'samo' or 'isključivo'; čl. 163 st. 1 at once lets the municipal budget finance wider forms of the same protection. So the cantonal budget bears what no
such rule puts on another source: 30 % of these benefits, and all of a benefit for which there is no such rule. Both laws are then honoured by one plan.

**An inference**, no clause 'osim ako'. Čl. 162 st. 1 read alone, as putting the whole on the canton, collides (`conflict_if_read_alone`). Even on a third
reading, that it names only the budget through which the money is paid, nothing collides (`no_collision_if_paid_through`): the federal part is sent to the
cantonal body first.
-/

namespace BihLaw.Findings.Bih4362

/-- A monthly cash benefit of a civilian victim of war in the canton. -/
structure Benefit where
  /-- the month, `YYYYMM` -/
  month : Nat
  /-- one of FZ čl. 11 st. 1 a to e -/
  federalBenefit : Bool

/-- How it is financed, in percent of the benefit. -/
structure Financing where
  /-- borne by the federal budget -/
  federalShare : Nat
  /-- borne by the cantonal budget -/
  cantonalShare : Nat
  /-- paid out through the cantonal budget, whoever bears it -/
  throughCantonalBudget : Nat

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodica s djecom"
    gazette := "Službene novine Srednjobosanskog kantona 10/05 (prečišćeni tekst), 2/06, 3/18, 9/22, 4/23, 9/25, 1/26, 4/26", article := article }

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 60/23", article := article }

/-- What a rule of the Federation puts on the federal budget (the source SZ čl. 161 lets in): 70 % of these benefits since FZ is applied. -/
def otherSource (b : Benefit) : Nat :=
  if b.federalBenefit = true ∧ 202401 ≤ b.month then 70 else 0

/-- SZ čl. 162 st. 1 with čl. 161 (quoted above). Condition: any benefit of a civilian victim. Compliant: the canton bears what no other source under a
rule of the Federation bears. -/
def cantonBears : Norm Benefit Financing :=
  { source := cantonal "čl. 162 st. 1, čl. 161"
    scope := fun _ => True
    deontic := .duty fun b f => f.federalShare = otherSource b ∧ f.cantonalShare = 100 - otherSource b }

/-- FZ čl. 11 st. 2 with čl. 58 (quoted above). -/
def sharedBudgets : Norm Benefit Financing :=
  { source := federal "čl. 11 st. 2"
    enacted := 20230817
    scope := fun b => b.federalBenefit = true ∧ 202401 ≤ b.month
    deontic := .duty fun _ f => f.federalShare = 70 ∧ f.cantonalShare = 30 }

/-- 70 % from the federal and 30 % from the cantonal budget honours both laws for every benefit. -/
theorem no_collision (b : Benefit) : ¬ Collide cantonBears sharedBudgets b := by
  intro ⟨_, hb, hc⟩
  have h : otherSource b = 70 := if_pos hb.1
  exact hc ⟨70, 30, 100⟩ ⟨⟨h.symm, by rw [h]⟩, rfl, rfl⟩

theorem not_genuine : ¬ GenuineConflict cantonBears sharedBudgets :=
  fun ⟨b, h⟩ => no_collision b h.1

/-- The reading not taken: čl. 162 st. 1 alone, the whole on the cantonal budget. -/
def cantonBearsAll : Norm Benefit Financing :=
  { cantonBears with deontic := .duty fun _ f => f.cantonalShare = 100 }

/-- Control: read so, it collides with FZ (the personal benefit for March 2024). -/
theorem conflict_if_read_alone : GenuineConflict cantonBearsAll sharedBudgets :=
  ⟨⟨202403, true⟩, ⟨Norm.applies_of_no_exceptions rfl trivial,
      Norm.applies_of_no_exceptions rfl ⟨rfl, (by decide : 202401 ≤ 202403)⟩, fun _ ⟨h1, _, h2⟩ => absurd (h1.symm.trans h2) (by decide)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- A third reading: čl. 162 st. 1 names only the budget through which the benefit is paid. -/
def paidThroughCanton : Norm Benefit Financing :=
  { cantonBears with deontic := .duty fun _ f => f.throughCantonalBudget = 100 }

/-- Control: then too nothing collides. -/
theorem no_collision_if_paid_through (b : Benefit) : ¬ Collide paidThroughCanton sharedBudgets b :=
  fun ⟨_, _, hc⟩ => hc ⟨70, 30, 100⟩ ⟨rfl, rfl, rfl⟩

end BihLaw.Findings.Bih4362
