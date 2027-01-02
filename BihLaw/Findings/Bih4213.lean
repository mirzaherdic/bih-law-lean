import BihLaw.Defeasible

/-!
# BIH-4213 (rejected): the bar on benefits withdrawn as discipline reaches only what the law lets be withdrawn (RS house rules of the correctional home 31/12 čl. 110 with čl. 93 st. 1; RS law on children and juveniles in criminal proceedings čl. 155 st. 1, 2)

Decided in MH-3678.

* **House rules** čl. 110: 'Малољетник којем је изречена дисциплинска мјера одузимања погодности – погодности не може користити у периоду који је изречен одлуком дисциплинске комисије, а који не може бити краћи од 30 дана нити
  дужи од шест мјесеци.' Čl. 104 st. 1 tač. г: weekend visits home are a benefit.
* **House rules** čl. 93 st. 1: 'За одржавање реда и дисциплине према малољетницима могу се примјењивати само мјере предвиђене Законом …'.
* **Law** čl. 155 st. 1: 'дисциплинске мјере опомене и одузимања додијељених погодности'. St. 2: 'Погодности предвиђене чланом 152. став 1. тачка г) овог закона могу се ограничити само ако би посјета породици … угрозила
  физичко и ментално здравље малољетника или би се на други начин ометало извршење васпитне мјере, о чему руководилац установе доноси рјешење са разлозима …'.

Why nothing collides. Čl. 110 does not say what the measure takes away; it says what follows from a measure already imposed, and for how long. The measure is the law's (čl. 155 st. 1), and st. 2 lets it reach the visits home only on
two grounds and by a reasoned ruling. House rules čl. 93 st. 1 admits only the measures 'предвиђене Законом', and čl. 75 st. 1 knows a withdrawal of one class of benefits only ('одузимања додијељених погодности ван круга
Одјељења'), so 'погодности' in čl. 110 are those the measure has lawfully taken. This is an inference, not a clause: on the reading that the measure stops every benefit, whatever was withdrawn, the two collide
(`conflict_if_every_benefit`). Čl. 110 keeps its field: every other benefit, and the visits home where the head has so ruled (`still_bars`).
-/

namespace BihLaw.Findings.Bih4213

open BihLaw

inductive Benefit where
  /-- visits to the family, relatives and other close persons at weekends and on holidays -/
  | visitHome
  | other
  deriving Repr, DecidableEq

/-- A juvenile in the correctional home who wants to use a benefit granted to them. -/
structure Use where
  benefit : Benefit
  /-- The disciplinary measure of withdrawal of benefits has been imposed and its time is running. -/
  measureRuns : Bool
  /-- The head has ruled, with reasons, that the visit would endanger the juvenile's health or otherwise disturb the measure (law čl. 155 st. 2). -/
  headRuled : Bool
  deriving Repr

inductive Act where
  | letsUse
  | bars
  deriving Repr, DecidableEq

/-- Which benefits čl. 110 bars. -/
inductive Barred where
  /-- those the law lets the measure take (taken) -/
  | lawfullyWithdrawn
  /-- every benefit, whatever the measure could take -/
  | everyBenefit
  deriving Repr, DecidableEq

/-- The house rules of the correctional home (a bylaw). Read from the page of the prison in Banja Luka, not from the gazette page; paragraphs are counted by position. -/
def rules (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw, act := "Правилник о кућном реду за извршење васпитне мјере упућивања у васпитно-поправни дом",
    gazette := "Službeni glasnik Republike Srpske 31/12", article }

/-- The law on children and juveniles in criminal proceedings, 13/10 with 61/13 and 68/20 applied in this project. -/
def law (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku",
    gazette := "Službeni glasnik Republike Srpske 13/10, 61/13, 68/20", article }

/-- House rules čl. 110 with čl. 93 st. 1 (quoted above). Conditions encoded: the measure is imposed and its time runs; on `.lawfullyWithdrawn`, a visit home is among the withdrawn benefits only after the head's ruling of
čl. 155 st. 2. Complying: the benefit is not used. -/
def barBenefits (b : Barred) : Norm Use Act :=
  { source := rules "čl. 110, čl. 104 st. 1, čl. 93 st. 1"
    scope := fun s => s.measureRuns = true ∧ (b = .lawfullyWithdrawn → s.benefit = .visitHome → s.headRuled = true)
    deontic := .duty fun _ c => c = .bars }

/-- Law čl. 155 st. 2 (quoted above). Conditions encoded: the benefit is the visit home; the head has made no such ruling. Complying: the granted visit is not limited. -/
def visitsHomeKept : Norm Use Act :=
  { source := law "čl. 155 st. 2"
    scope := fun s => s.benefit = .visitHome ∧ s.headRuled = false
    deontic := .duty fun _ c => c = .letsUse }

/-- Where čl. 110 bars a visit home the head has ruled, and there the law lets it be limited: no situation falls under both. -/
theorem not_genuine : ¬ GenuineConflict (barBenefits .lawfullyWithdrawn) visitsHomeKept := by
  intro ⟨_, ⟨ha, hb, _⟩, _⟩
  exact Bool.noConfusion ((ha.1.2 rfl hb.1.1).symm.trans hb.1.2)

/-- Čl. 110 keeps its field: other benefits without a ruling, and visits home with one. -/
theorem still_bars : (barBenefits .lawfullyWithdrawn).applies ⟨.other, true, false⟩ ∧
    (barBenefits .lawfullyWithdrawn).applies ⟨.visitHome, true, true⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, fun _ h => Benefit.noConfusion h⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, fun _ _ => rfl⟩⟩

/-- Control, the reading not taken: a juvenile who smoked in the dormitory is given the measure for two months; nobody has ruled that the visits home endanger or disturb anything. If čl. 110 stopped every benefit, it would
bar the visit that the law keeps. -/
theorem conflict_if_every_benefit : GenuineConflict (barBenefits .everyBenefit) visitsHomeKept :=
  ⟨⟨.visitHome, true, false⟩,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, fun h => Barred.noConfusion h⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      fun _ ⟨h, h'⟩ => Act.noConfusion (h.symm.trans h')⟩,
    unsettled_of_rank_ne (by decide) id id⟩

end BihLaw.Findings.Bih4213
