import BihLaw.Findings.Bih3696

/-!
# BIH-3697 (rejected): Brčko liquidation, the liquidator's costs and fee: after the creditors (Zakon o preduzećima čl. 332 st. 2) vs first (Zakon o likvidacionom postupku čl. 43 st. 1)

Rejected in MH-2448: settled by *lex posterior*.

* Zakon o preduzećima čl. 332 st. 1: 'Likvidator ima pravo na naknadu opravdanih troškova i nadoknadu za izvršene usluge, iz imovine društva.' St. 2: 'Naknada troškova i nadoknada
  usluga, izvršavaju se, nakon što se namire potraživanja povjerilaca, ali prije raspodjele preostale imovine između dioničara.' For the joint-stock company; čl. 101 st. 2
  and 389 carry it to the unlimited and the limited liability company.
* Zakon o likvidacionom postupku čl. 43 st. 1: 'Iz likvidacione mase likvidacioni upravnik je dužan prvo izmiriti troškove likvidacionog
  postupka.' Čl. 16 st. 1: 'Likvidacioni upravnik, izuzev člana uprave društva, ima pravo na primjerenu naknadu troškova i nagradu za rad.'
* Zakon o stečaju čl. 100 st. 1 tač. b, applied through čl. 4 st. 1 of the liquidation law: costs are 'nagrade i izdaci … stečajnog upravnika'.

**Which law governs a company's liquidation.** The liquidation law governs every liquidation of a legal person before the Basic Court (čl. 1). A voluntary one rests on
a decision of the body named 'posebnim zakonom' and is carried out in the regular or shortened procedure 'koji je propisan ovim zakonom' (čl. 7 st. 1, 2); čl. 8 names the company
law. Čl. 5 tač. d lists 'likvidacioni postupci utvrđeni drugim zakonima', but čl. 9 leaves those laws only the persons who propose
them. So a company's liquidation falls under both laws, and čl. 5 tač. d does not keep them apart (an inference; the other reading:
`no_collision_if_apart`). Čl. 60 repeals only the law 1/02, so no clause orders the two.

**Priority.** The conditions cross. The company law pays every liquidator of a company, also one from its management, the usual case (čl. 317 st. 2); the
liquidation law gives that one nothing (čl. 16 st. 1). The liquidation law pays every cost of the procedure first and covers every legal person. So neither is special
and the later law prevails. If only the fee of an outside liquidator is compared, the company law is narrower and earlier and the conflict
genuine (`genuine_if_only_outside_fee`): the reading not taken, because čl. 332 and 43 are each one rule on their whole class.
-/

namespace BihLaw.Findings.Bih3697

open BihLaw.Findings.Bih3696 (companyLaw settled_of_later)

def liquidationLaw (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o likvidacionom postupku",
    gazette := "Službeni glasnik Brčko distrikta BiH 16/19", article }

/-- A sum to be paid out of the property in a regular liquidation before the Basic Court, with creditors still unpaid. -/
structure Item where
  /-- The legal person is a company (dioničko društvo; through čl. 101 st. 2 and 389 also d.n.o. and d.o.o.). -/
  company : Bool
  /-- The liquidator's own costs and fee; otherwise another cost of the procedure (court costs, publication). -/
  liquidatorsDue : Bool
  /-- The liquidator is a member of the company's management. -/
  fromManagement : Bool
  /-- The procedure began before the liquidation law entered into force. -/
  begunBefore : Bool
  deriving Repr, DecidableEq

inductive Order where
  | beforeCreditors
  | afterCreditors
  deriving Repr, DecidableEq

/-- Čl. 332 st. 2 (quoted above). Conditions encoded: a company; the liquidator's costs and fee. Dated by the day the consolidated text 49/11 was
established, the latest day possible; 11/20 did not touch the article. Compliant: paid after the creditors. -/
def afterCreditors : Norm Item Order :=
  { source := companyLaw "čl. 332 st. 2"
    enacted := 20111129
    scope := fun i => i.company = true ∧ i.liquidatorsDue = true
    deontic := .duty fun _ o => o = .afterCreditors }

/-- Čl. 59: 'Likvidacioni postupci koji su započeti do dana stupanja na snagu ovog zakona, okončat će se po odredbama zakona koji je bio na snazi u
vrijeme njihovog pokretanja.' -/
def pending : Exception Item :=
  { source := liquidationLaw "čl. 59", holds := fun c => c.begunBefore = true }

/-- Čl. 43 st. 1 with čl. 16 st. 1 and 4 st. 1 (quoted above). In force on the eighth day after publication (čl. 61), as the Zakon o
stečaju of the same issue 16/19: 29 June 2019. Conditions encoded: a cost of the procedure, which the
liquidator's own costs and fee are only when the liquidator is not from the management. Compliant: paid first. -/
def costsFirst : Norm Item Order :=
  { source := liquidationLaw "čl. 43 st. 1"
    enacted := 20190629
    scope := fun i => i.liquidatorsDue = true → i.fromManagement = false
    exceptions := [pending]
    deontic := .duty fun _ o => o = .beforeCreditors }

/-- The fee of an outside liquidator of a company, procedure begun after June 2019. -/
def witness : Item :=
  { company := true, liquidatorsDue := true, fromManagement := false, begunBefore := false }

theorem not_pending {i : Item} (h : i.begunBefore = false) : ∀ e ∈ [pending], ¬ e.holds i := by
  intro e he hh
  have : e = pending := List.mem_singleton.1 he
  subst this
  exact Bool.noConfusion (h.symm.trans hh)

/-- The rules do collide: the fee cannot be paid both before and after the creditors. -/
theorem collide : Collide afterCreditors costsFirst witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ⟨fun _ => rfl, not_pending rfl⟩,
   fun _ ⟨h1, h2⟩ => Order.noConfusion (h1.symm.trans h2)⟩

/-- Čl. 332 covers the fee of a liquidator from the management, čl. 43 does not; čl. 43 covers court costs, čl. 332 does not. -/
theorem conditions_cross : ¬ MoreSpecific afterCreditors costsFirst ∧ ¬ MoreSpecific costsFirst afterCreditors :=
  ⟨not_moreSpecific_of (t := { witness with fromManagement := true }) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion (h rfl)),
   not_moreSpecific_of (t := { witness with liquidatorsDue := false }) (fun _ => rfl) (fun h => Bool.noConfusion h.2)⟩

/-- The later liquidation law prevails. -/
theorem settled : Settled costsFirst afterCreditors :=
  settled_of_later rfl rfl ⟨rfl, rfl, by decide, by decide, by decide⟩ conditions_cross.1 (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine : ¬ GenuineConflict afterCreditors costsFirst :=
  fun ⟨_, h⟩ => not_genuine_of_settled (.inr settled) h

/-- Both rules cut down to the costs and fee of a liquidator who is not from the management. -/
def afterCreditorsOutside : Norm Item Order :=
  { afterCreditors with scope := fun i => i.company = true ∧ i.liquidatorsDue = true ∧ i.fromManagement = false }

def costsFirstOutside : Norm Item Order :=
  { costsFirst with scope := fun i => i.liquidatorsDue = true ∧ i.fromManagement = false }

/-- Control, the reading not taken: the company law is then the narrower and earlier rule and the conflict genuine. -/
theorem genuine_if_only_outside_fee : GenuineConflict afterCreditorsOutside costsFirstOutside :=
  ⟨witness,
   ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, ⟨⟨rfl, rfl⟩, not_pending rfl⟩,
    fun _ ⟨h1, h2⟩ => Order.noConfusion (h1.symm.trans h2)⟩,
   unsettled_specialis_posterior
     ⟨rfl, rfl, fun _ h => h.2, { witness with company := false }, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h.1⟩
     ⟨rfl, rfl, by decide, by decide, by decide⟩⟩

/-- Čl. 5 tač. d read as leaving a company's liquidation to the company law. -/
def ownProcedure : Exception Item :=
  { source := liquidationLaw "čl. 5 tač. d", holds := fun i => i.company = true }

/-- Control: on that reading nothing collides either. -/
theorem no_collision_if_apart (i : Item) :
    ¬ Collide afterCreditors { costsFirst with exceptions := [pending, ownProcedure] } i :=
  fun h => not_collide_of_defeated_right
    ⟨ownProcedure, List.mem_cons_of_mem _ (List.mem_singleton_self _), h.1.1.1⟩ h

end BihLaw.Findings.Bih3697
