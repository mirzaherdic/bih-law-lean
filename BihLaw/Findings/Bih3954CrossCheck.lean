import BihLaw.Defeasible

/-!
# BIH-3954, cross-check (MH-2643): enforcement at home discontinued because a foreign state does not recognise the judgment

Written from the articles, before the first module was opened.

* RS Закон о извршном поступку čl. 23 st. 2 (118/07): 'Ако је извршну исправу (правоснажну судску одлуку) домаћих судова потребно истовремено извршити у
  Републици Српској и некој страној држави, суд ће обуставити извршење такве одлуке уколико страна држава не призна одлуку домаћих судова.'
* Čl. 31 st. 4 (118/07): 'Тражилац извршења из члана 1. овог закона дужан је уз приједлог за дозволу извршења доставити доказ да је одлука домаћих судова
  призната у страној држави, те да је у цијелости извршио своју обавезу, у супротном, суд ће обуставити извршење.' 'Члан 1. овог закона' is čl. 1 of 118/07, which
  wrote čl. 23 st. 2: so it is the same creditor. The two proofs are joined ('те'): without recognition the enforcement ends though the creditor has performed.
* Protokol uz Konvenciju čl. 1 and Konvencija čl. 6 st. 1, applied by the courts (Ustav BiH čl. II st. 2, 6), as in BIH-3953: a final judgment is a possession and is to be
  carried out. An inference from the European Court's judgments (Burdov v. Russia, 59498/00, §§ 34, 40; Jeličić v. Bosnia and Herzegovina, 41183/02, §§ 38, 48; read on HUDOC).

**What the rule may be for.** Čl. 31 is headed 'Условна и узајамна обавеза': the rule may guard a debtor whose own claim lies abroad. St. 2 has no such words. The
witness is chosen so that the answer does not matter: the judgment binds both sides and the creditor has performed in full (`conflict_if_mutual_only`).

**'Потребно'** is a need, not the creditor's wish: here the property in Republika Srpska does not cover the claim. If the creditor could simply ask for
enforcement at home alone, the rule would not be met (`no_collision_if_only_home`).

**Open term**: whether the end of the enforcement is justified in the public interest.
-/

namespace BihLaw.Findings.Bih3954CrossCheck

/-- An enforcement in Republika Srpska under a judgment of a court in BiH. -/
structure Case where
  /-- 'правоснажна судска одлука домаћих судова', enforceable. -/
  finalDomesticJudgment : Bool
  /-- 'потребно истовремено извршити у Републици Српској и некој страној држави'. -/
  neededInBoth : Bool
  /-- The foreign state has recognised the judgment. -/
  recognisedAbroad : Bool
  /-- The judgment also lays an obligation on the creditor. -/
  twoSided : Bool
  /-- The creditor has performed whatever it owes. -/
  creditorPerformed : Bool
  /-- The debtor has property in Republika Srpska on which enforcement is possible. -/
  propertyAtHome : Bool
  /-- The debtor has paid. -/
  paid : Bool

/-- What the court does with the enforcement at home. -/
inductive Act where
  | carryOn | discontinue
  deriving DecidableEq

def rsSource : Source :=
  { jurisdiction := .rs, rank := .law, act := "Закон о извршном поступку"
    gazette := "Službeni glasnik Republike Srpske 59/03, 85/03, 64/05, 118/07, 29/10, 57/12, 67/13, 98/14, 5/17 (odluka Ustavnog suda), 66/18, 119/26"
    article := "čl. 23 st. 2 (and čl. 31 st. 4)" }

def protocolSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Protokol uz Konvenciju za zaštitu ljudskih prava i osnovnih sloboda (Protokol broj 1)"
    gazette := "Službeni glasnik BiH 6/99; text read: Council of Europe / European Court of Human Rights, Bosnian translation"
    article := "čl. 1 (and Konvencija čl. 6 st. 1; Ustav BiH čl. II st. 2, 6)" }

def justified : OpenTerm Case :=
  { term := "u javnom interesu i pod uvjetima predviđenim zakonom"
    source := protocolSource
    decidedBy := "the courts of BiH, the Constitutional Court and the European Court of Human Rights"
    why := "the texts do not say when the public interest outweighs the creditor's right under a final judgment" }

/-- Čl. 23 st. 2 with čl. 31 st. 4. Conditions: a final judgment of the domestic courts; needed in Republika Srpska and a foreign state at once; not recognised
there. Content: discontinue. -/
def discontinuance : Norm Case Act :=
  { source := rsSource
    scope := fun s => s.finalDomesticJudgment = true ∧ s.neededInBoth = true ∧ s.recognisedAbroad = false
    deontic := .duty fun _ c => c = .discontinue }

/-- Protocol čl. 1 with Convention čl. 6 st. 1, for the court. Conditions: a final judgment not yet paid, whose creditor owes nothing back, and property at home
to enforce it on. Exception: a justified interference. Content: carry on. -/
def execution : Norm Case Act :=
  { source := protocolSource
    scope := fun s => s.finalDomesticJudgment = true ∧ s.paid = false ∧ s.propertyAtHome = true ∧ (s.twoSided = false ∨ s.creditorPerformed = true)
    exceptions := [{ source := protocolSource, holds := justified.Holds }]
    outranks := fun src => src.jurisdiction = .rs
    deontic := .duty fun _ c => c = .carryOn }

/-- A seller has delivered the goods as a court in Banja Luka ordered and is owed the price. The buyer has some property in Republika Srpska and the rest
abroad; the foreign state does not recognise the judgment. -/
def witness : Case := ⟨true, true, false, true, true, true, false⟩

theorem genuineAt {a : Norm Case Act} (ha : a.applies witness) (hsrc : a.source.jurisdiction = .rs) (hy : ∀ src, ¬ a.yields src)
    (hd : a.deontic = .duty fun _ c => c = .discontinue) (hj : ¬ justified.Holds witness) : GenuineConflictAt a execution witness := by
  refine ⟨⟨ha, ⟨⟨rfl, rfl, rfl, Or.inr rfl⟩, ?_⟩, ?_⟩, unsettled_of_order_ne (by rw [hsrc]; decide) (hy _) (fun h => h)⟩
  · intro e hm
    cases hm with
    | head => exact hj
    | tail _ h => cases h
  · rw [hd]
    intro c ⟨h1, h2⟩
    exact absurd (h1.symm.trans h2) (by decide)

/-- **BIH-3954.** If the public interest does not justify it in the seller's case, the court must both end the enforcement at home and carry it on. -/
theorem conflict (hj : ¬ justified.Holds witness) : GenuineConflict discontinuance execution :=
  ⟨witness, genuineAt (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩) rfl (fun _ h => h) rfl hj⟩

/-- The narrower reading: the rule covers judgments that bind both sides only. -/
def discontinuanceMutual : Norm Case Act :=
  { discontinuance with scope := fun s => discontinuance.scope s ∧ s.twoSided = true }

/-- The conflict stays on the narrower reading, since a creditor who has performed is no exception to čl. 31 st. 4. -/
theorem conflict_if_mutual_only (hj : ¬ justified.Holds witness) : GenuineConflict discontinuanceMutual execution :=
  ⟨witness, genuineAt (Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, rfl⟩, rfl⟩) rfl (fun _ h => h) rfl hj⟩

/-- Reading not taken: the rule only guards a debtor to whom the creditor still owes something. -/
def discontinuanceUnperformed : Norm Case Act :=
  { discontinuance with scope := fun s => discontinuance.scope s ∧ s.twoSided = true ∧ s.creditorPerformed = false }

/-- Control: on that reading nothing collides. Čl. 31 st. 4 speaks against it: it asks for recognition besides the performance. -/
theorem no_collision_if_unperformed_only (s : Case) : ¬ Collide discontinuanceUnperformed execution s := by
  intro hc
  have h1 := hc.1.1.2
  rcases hc.2.1.1.2.2.2 with h | h
  · exact absurd (h1.1.symm.trans h) (by decide)
  · exact absurd (h1.2.symm.trans h) (by decide)

/-- Control: where enforcement is needed at home alone the rule does not apply. -/
theorem no_collision_if_only_home (s : Case) (h : s.neededInBoth = false) : ¬ Collide discontinuance execution s :=
  fun hc => absurd (hc.1.1.2.1.symm.trans h) (by decide)

/-- Control: nor where the foreign state recognises the judgment. -/
theorem no_collision_if_recognised (s : Case) (h : s.recognisedAbroad = true) : ¬ Collide discontinuance execution s :=
  fun hc => absurd (hc.1.1.2.2.symm.trans h) (by decide)

/-- Control: where the interference is justified nothing collides. -/
theorem no_collision_if_justified (s : Case) (h : justified.Holds s) : ¬ Collide discontinuance execution s :=
  not_collide_of_defeated_right ⟨_, List.Mem.head _, h⟩

/-- Reading not taken: the two texts do not protect the execution of a judgment. -/
theorem no_collision_if_judgment_unprotected (s : Case) :
    ¬ Collide discontinuance { execution with deontic := .duty fun _ _ => True } s :=
  fun hc => hc.2.2 .discontinue ⟨rfl, trivial⟩

end BihLaw.Findings.Bih3954CrossCheck
