import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3857: costs of an expert the defence engaged, on acquittal: borne by whoever engaged the expert (BiH ZKP čl. 269 st. 2) vs by the budget (čl. 189 st. 1)

Formalized in MH-2589. Act: Zakon o krivičnom postupku Bosne i Hercegovine (Službeni glasnik BiH 3/03, 32/03 (ispr.), 36/03, 26/04, 63/04, 13/05, 48/05, 46/06, 76/06, 29/07, 32/07, 53/07, 76/07, 15/08, 58/08, 12/09, 16/09, 93/09, 72/13, 65/18; an unofficial consolidated text).

* Čl. 269 st. 1: 'Vještaka mogu angažovati stranke, branitelj i Sud.' St. 2: 'Troškove vještaka iz stava 1. ovog člana snosi onaj koji ga je angažovao.'
* Čl. 189 st. 1: 'Kad se obustavi krivični postupak ili kad se donese presuda kojom se optuženi oslobađa optužbe ili kojom se optužba odbija', 'troškovi krivičnog postupka iz člana 185. stava 2. tačke a) do f) ovog zakona, kao i nužni izdaci optuženog i nužni izdaci i nagrada branitelja padaju na teret budžetskih sredstava'. St. 2: whoever knowingly filed a false report bears the costs. St. 3: on dismissal of the
  charge for want of jurisdiction, the competent court decides on the costs.
* Čl. 185 st. 2, first item: the costs of the proceedings include 'troškove za svjedoke, vještake, tumače i stručne osobe i troškove uviđaja'.
* Čl. 188 st. 1: 'Kad Sud optuženog oglasi krivim, izreći će u presudi da je dužan da naknadi troškove krivičnog postupka.'

The parties are the prosecutor and the suspect or accused (čl. 20).

**Does čl. 269 st. 2 say only who pays first?** Its verb is 'snositi', which the chapter on costs uses for the final burden: the judgment decides
'ko snosi troškove postupka' (čl. 186 st. 1), and čl. 190 tells 'platiti' from 'snositi' when it has the client pay counsel whoever must bear the
costs under the decision. Čl. 185 st. 4, on what is advanced, says 'isplaćuju se unaprijed'. An inference; the other reading is
`no_collision_if_who_pays_first`.

**Is čl. 269 st. 2 the special rule?** Compared with čl. 189 st. 1 alone, no: it covers experts only but every outcome, čl. 189 st. 1 covers every cost of
the first six items but only proceedings that end without a conviction. The conditions cross. Compared with čl. 188 and 189 taken together
as one rule for every outcome, it is narrower and prevails (`settled_if_chapter_is_one_rule`). Where the act wants a rule on costs to hold whatever the
outcome it says so ('bez obzira na ishod krivičnog postupka', čl. 187 st. 1; 'bez obzira na to ko je …', čl. 190); čl. 269 has no such words. This
speaks for the comparison article by article, and is an inference.

Modelling choices.
* One accused, one offence: čl. 188 st. 2 and 3 (partial acquittal, several accused) are outside the situations.
* Conduct: who advances the cost and who bears it in the end. The prosecution's and the court's money is the budget's.
* If the expert's costs are 'nužni izdaci optuženog' instead, čl. 189 st. 1 puts them on the budget too: the collision is the same.
-/

namespace BihLaw.Findings.Bih3857

open BihLaw

/-- Who can engage an expert for the main trial (čl. 269 st. 1). -/
inductive Engager where
  | prosecutor
  | accused
  | counsel
  | court
  deriving DecidableEq, Repr

inductive Item where
  /-- costs of an expert engaged under čl. 269 st. 1 -/
  | engagedExpert (by_ : Engager)
  /-- any other cost of the first six items of čl. 185 st. 2, an expert ordered in the investigation included -/
  | otherListed
  /-- the later items: flat amount, counsel, the injured party -/
  | laterItem
  deriving DecidableEq, Repr

inductive Outcome where
  | convicted
  | acquitted
  | chargeDismissed
  | discontinued
  deriving DecidableEq, Repr

structure Cost where
  item : Item
  outcome : Outcome
  /-- The proceedings rest on a knowingly false report (čl. 189 st. 2). -/
  falseReport : Bool
  /-- The charge was dismissed for want of jurisdiction (čl. 189 st. 3). -/
  noJurisdiction : Bool
  /-- Caused by the fault of a participant named in čl. 187 st. 1. -/
  ownFault : Bool
  /-- The court released the convicted person from the costs (čl. 188 st. 4). -/
  released : Bool
  deriving DecidableEq, Repr

inductive Bearer where
  | budget
  | accused
  | counsel
  /-- the person who filed the false report, or another participant at fault -/
  | other
  deriving DecidableEq, Repr

structure Burden where
  advancedBy : Bearer
  finallyBorneBy : Bearer
  deriving DecidableEq, Repr

def Engager.purse : Engager → Bearer
  | .prosecutor => .budget
  | .court => .budget
  | .accused => .accused
  | .counsel => .counsel

def zkp (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o krivičnom postupku Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 36/03, 26/04, 63/04, 13/05, 48/05, 46/06, 76/06, 29/07, 32/07, 53/07, 76/07, 15/08, 58/08, 12/09, 16/09, 93/09, 72/13, 65/18", article }

def engagedScope (s : Cost) : Prop := ∃ e, s.item = .engagedExpert e

/-- Čl. 269 st. 2 (quoted above). Condition encoded: the cost is that of an expert whom a party, counsel or the court engaged under st. 1. No outcome is
named. Compliant: whoever engaged the expert bears the cost. -/
def engagerBears : Norm Cost Burden :=
  { source := zkp "čl. 269 st. 2"
    scope := engagedScope
    deontic := .duty fun s b => ∀ e, s.item = .engagedExpert e → b.finallyBorneBy = e.purse }

/-- Čl. 189 st. 2, which st. 1 itself excepts ('osim u slučajevima određenim u stavu 2'). -/
def falseReportRule : Exception Cost := { source := zkp "čl. 189 st. 2", holds := fun s => s.falseReport = true }

/-- Čl. 189 st. 3: the competent court decides on the costs. -/
def jurisdictionRule : Exception Cost :=
  { source := zkp "čl. 189 st. 3", holds := fun s => s.outcome = .chargeDismissed ∧ s.noJurisdiction = true }

/-- Čl. 187 st. 1: costs caused by one's own fault, 'bez obzira na ishod krivičnog postupka'. -/
def ownFaultRule : Exception Cost := { source := zkp "čl. 187 st. 1", holds := fun s => s.ownFault = true }

/-- Čl. 188 st. 4: release from the costs where paying them would endanger the maintenance of the convicted person or their dependants. -/
def releaseRule : Exception Cost := { source := zkp "čl. 188 st. 4", holds := fun s => s.released = true }

/-- Čl. 189 st. 1 (quoted above). Conditions encoded: the proceedings were discontinued, or the judgment acquits or dismisses the charge; the cost is in
the first six items of čl. 185 st. 2. Compliant: the budget bears it. -/
def budgetBears : Norm Cost Burden :=
  { source := zkp "čl. 189 st. 1"
    scope := fun s => s.outcome ≠ .convicted ∧ s.item ≠ .laterItem
    exceptions := [falseReportRule, jurisdictionRule, ownFaultRule]
    deontic := .duty fun _ b => b.finallyBorneBy = .budget }

/-- Čl. 188 st. 1 (quoted above). Condition encoded: the accused was found guilty. Compliant: the convicted person bears the costs of the proceedings. -/
def convictedBears : Norm Cost Burden :=
  { source := zkp "čl. 188 st. 1"
    scope := fun s => s.outcome = .convicted
    exceptions := [ownFaultRule, releaseRule]
    deontic := .duty fun _ b => b.finallyBorneBy = .accused }

/-- The accused engaged an expert for the main trial, and was acquitted. -/
def acquittedWithOwnExpert : Cost := ⟨.engagedExpert .accused, .acquitted, false, false, false, false⟩

/-- Witness: `acquittedWithOwnExpert`. Čl. 269 st. 2 leaves the cost with the accused, who engaged the expert; it is a cost for experts (čl. 185 st. 2) in
proceedings that ended with an acquittal, so čl. 189 st. 1 has the judgment put it on the budget. -/
theorem conflict : GenuineConflict engagerBears budgetBears := by
  refine ⟨acquittedWithOwnExpert, ⟨⟨⟨.accused, rfl⟩, ?_⟩, ⟨⟨fun e => Outcome.noConfusion e, fun e => Item.noConfusion e⟩, ?_⟩, ?_⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨.engagedExpert .accused, .convicted, false, false, false, false⟩) ⟨.accused, rfl⟩ (fun h => h.1 rfl))
      (not_moreSpecific_of (t := ⟨.otherListed, .acquitted, false, false, false, false⟩)
        ⟨fun e => Outcome.noConfusion e, fun e => Item.noConfusion e⟩ (fun ⟨_, e⟩ => Item.noConfusion e))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · simp [engagerBears]
  · simp [budgetBears, falseReportRule, jurisdictionRule, ownFaultRule, acquittedWithOwnExpert]
  · intro b ⟨h₁, h₂⟩
    exact Bearer.noConfusion ((h₁ .accused rfl).symm.trans h₂)

/-- The mirror case: the prosecutor engaged the expert and the accused is convicted. Čl. 269 st. 2 leaves the cost with the prosecution, čl. 188 st. 1
puts it on the convicted person. -/
theorem conflict_on_conviction : GenuineConflict engagerBears convictedBears := by
  refine ⟨⟨.engagedExpert .prosecutor, .convicted, false, false, false, false⟩, ⟨⟨⟨.prosecutor, rfl⟩, ?_⟩, ⟨rfl, ?_⟩, ?_⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := acquittedWithOwnExpert) ⟨.accused, rfl⟩ (fun h => Outcome.noConfusion h))
      (not_moreSpecific_of (t := ⟨.otherListed, .convicted, false, false, false, false⟩) rfl (fun ⟨_, e⟩ => Item.noConfusion e))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · simp [engagerBears]
  · simp [convictedBears, ownFaultRule, releaseRule]
  · intro b ⟨h₁, h₂⟩
    exact Bearer.noConfusion ((h₁ .prosecutor rfl).symm.trans h₂)

/-- Control: on an acquittal nothing collides for an expert whom the prosecutor or the court engaged: both rules name the budget. -/
theorem no_collision_if_public_expert (s : Cost) (e : Engager) (hi : s.item = .engagedExpert e) (hp : e.purse = .budget) :
    ¬ Collide engagerBears budgetBears s := by
  rintro ⟨_, _, h⟩
  refine h ⟨.budget, .budget⟩ ⟨fun e' he => ?_, rfl⟩
  have : e = e' := Item.engagedExpert.inj (hi.symm.trans he)
  exact this ▸ hp.symm

/-- The reading not taken: čl. 269 st. 2 only says who advances the cost. -/
def engagerAdvances : Norm Cost Burden :=
  { engagerBears with deontic := .duty fun s b => ∀ e, s.item = .engagedExpert e → b.advancedBy = e.purse }

/-- Control: then the engager pays first and the judgment decides who bears the cost; nothing collides with either rule. -/
theorem no_collision_if_who_pays_first (s : Cost) :
    ¬ Collide engagerAdvances budgetBears s ∧ ¬ Collide engagerAdvances convictedBears s := by
  constructor <;>
  · rintro ⟨⟨⟨e, he⟩, _⟩, _, h⟩
    exact h ⟨e.purse, _⟩ ⟨fun e' he' => congrArg Engager.purse (Item.engagedExpert.inj (he.symm.trans he')), rfl⟩

/-- Čl. 188 st. 1 and 189 st. 1 taken as one rule on the listed costs for every outcome. -/
def costsChapter : Norm Cost Burden :=
  { source := zkp "čl. 188 st. 1, čl. 189 st. 1"
    scope := fun s => s.item ≠ .laterItem
    exceptions := [falseReportRule, jurisdictionRule, ownFaultRule, releaseRule]
    deontic := .duty fun s b => b.finallyBorneBy = if s.outcome = .convicted then .accused else .budget }

/-- The other reading not taken: against the chapter as one rule, čl. 269 st. 2 is the narrower rule and prevails; the accused keeps the cost. -/
theorem settled_if_chapter_is_one_rule : Settled engagerBears costsChapter :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ ⟨_, h⟩ h' => Item.noConfusion (h.symm.trans h'),
      ⟨.otherListed, .acquitted, false, false, false, false⟩, fun e => Item.noConfusion e, fun ⟨_, e⟩ => Item.noConfusion e⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih3857
