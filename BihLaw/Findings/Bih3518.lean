import BihLaw.Defeasible

/-!
# BIH-3518: monthly flat payment of the deputies of the Assembly of Bosansko-podrinjski kanton: amount set by a decision of an Assembly committee (Zakon o plaćama i naknadama u organima vlasti čl. 8 st. 2) vs compensation of deputies set by a law of the canton (Constitution of the canton čl. 26)

Formalized in MH-2428.

Modelling choices.
* Situation: a monthly payment to the deputies of the Assembly whose amount is to be laid down. Conduct: the act that lays the amount down. One amount
  is laid down by one act.
* **The flat payment is 'naknada' in the sense of čl. 26.** The law calls it 'na ime povećanih materijalnih troškova', but it is fixed, monthly and due without
  proof of any cost (čl. 8 st. 1), falls by 10 % for each unexcused absence from a session (st. 5) and may be lower for a deputy who draws a salary (st. 3).
  A deputy who does not serve professionally has no salary (čl. 7 st. 1), and real costs of travel have their own refund (čl. 17, 18). So it pays for
  the office. An inference from the law's rules: read as a mere refund of costs, it is outside čl. 26 (`no_collision_if_refund`).
* **'Utvrđena Zakonom Kantona' means the amount.** The same sentence goes on 'i neće se povećavati niti smanjivati', which can be said only of an amount.
  Read as satisfied by a law that founds the right and names who sets the figure, čl. 26 collides with nothing (`no_collision_if_law_may_delegate`).
* The professional deputies' salary (čl. 9, a coefficient in the law) is outside čl. 8 st. 2.
* One legal order, a law against the constitution: not settled (`unsettled_of_rank_ne`); the Constitution is the norm to apply (`constitution_prevails`).
-/

namespace BihLaw.Findings.Bih3518

open BihLaw

/-- What is paid to the deputies each month. -/
inductive Payment where
  /-- the flat payment of čl. 8 st. 1 -/
  | flat
  /-- the salary of a professional deputy, čl. 7 and 9 -/
  | salary
  deriving Repr, DecidableEq

/-- The act that lays down the amount. -/
inductive Act where
  | lawOfTheCanton
  | committeeDecision
  deriving Repr, DecidableEq

/-- Pay law čl. 8 st. 2: 'Visinu paušala iz stava (1) ovog člana utvrđuje odlukom Komisija.' St. 1: 'Izabrani zvaničnici imaju pravo na stalno mjesečno
novčano primanje (paušal) na ime povećanih materijalnih troškova u obavljanju svoje dužnosti.' The 'Komisija' is the Assembly's committee for budget,
finance and administrative questions (čl. 7 st. 2), the 'izabrani zvaničnici' are the members of the Assembly (čl. 2 tač. a). Condition: the flat payment. -/
def committeeSetsAmount : Norm Payment Act :=
  { source := { jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
                act := "Zakon o plaćama i naknadama u organima vlasti Bosansko-podrinjskog kantona Goražde",
                gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 12/21, 13/23, 5/24", article := "čl. 8 st. 2" }
    enacted := 20220101
    scope := fun p => p = .flat
    deontic := .duty fun _ a => a = .committeeDecision }

/-- Constitution of the canton čl. 26: 'Naknada poslanicima Skupštine biće utvrđena Zakonom Kantona i neće se povećavati niti smanjivati tokom izbornog
mandata, osim za prilagođavanje troškova života.' No condition beyond a compensation of deputies: every monthly payment for the office. -/
def lawSetsAmount : Norm Payment Act :=
  { source := { jurisdiction := .canton "Bosansko-podrinjski", rank := .constitution, act := "Ustav Bosansko-podrinjskog kantona Goražde",
                gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 8/98 (prečišćeni tekst), 10/00, 5/03, 8/04", article := "čl. 26" }
    scope := fun _ => True
    deontic := .duty fun _ a => a = .lawOfTheCanton }

theorem applies_flat : committeeSetsAmount.applies .flat ∧ lawSetsAmount.applies .flat :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial⟩

/-- The witness in words: the monthly flat payment of the deputies is to be fixed. The law has a committee of the Assembly fix it by a decision, the
Constitution wants a law of the canton. -/
theorem conflict : GenuineConflict committeeSetsAmount lawSetsAmount :=
  ⟨.flat, ⟨applies_flat.1, applies_flat.2, fun _ h => Act.noConfusion (h.1.symm.trans h.2)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The Constitution is the norm to apply, though the law is later and special. -/
theorem constitution_prevails : Prevails lawSetsAmount committeeSetsAmount .flat :=
  (superior_beats_posterior (a := lawSetsAmount) (b := committeeSetsAmount) (s := .flat) rfl (by decide) (fun h => h) (fun h => h)
    applies_flat.2 applies_flat.1).2

/-- The reading not taken: the flat payment only refunds costs and is no 'naknada' of čl. 26. -/
def lawSetsPayOnly : Norm Payment Act :=
  { lawSetsAmount with scope := fun p => p ≠ .flat }

/-- Control: on that reading no payment falls under both texts. -/
theorem no_collision_if_refund (p : Payment) : ¬ Collide committeeSetsAmount lawSetsPayOnly p :=
  fun h => h.2.1.1 h.1.1

/-- The second reading not taken: it is enough that a law founds the right and names who sets the figure. -/
def lawMayDelegate : Norm Payment Act :=
  { lawSetsAmount with deontic := .duty fun _ _ => True }

/-- Control: on that reading nothing collides. -/
theorem no_collision_if_law_may_delegate (p : Payment) : ¬ Collide committeeSetsAmount lawMayDelegate p :=
  fun h => h.2.2 .committeeDecision ⟨rfl, trivial⟩

end BihLaw.Findings.Bih3518
