import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3716, cross-check: is the liquidator of a company liable to a creditor for ordinary negligence?

Written in MH-2545 from the claim and the articles only.

* Company law (RS Закон о привредним друштвима) čl. 354 st. 1: 'Ликвидациони управник одговара ортацима, члановима и акционарима привредног друштва као и повјериоцима привредног
  друштва за штету коју им проузрокује у извршењу својих дужности, у складу са чл. 32. до 34. и чл. 36. и 37. овог закона.' Čl. 32 st. 1 (with čl. 31 st. 1 tač. ђ, the liquidator):
  'дужна су да у том својству извршавају своје послове савјесно, са пажњом доброг привредника, …'. Čl. 354 st. 2: no liability for losses from 'савјесних и разумних пословних
  одлука'.
* Liquidation law (RS Zakon o likvidacionom postupku) čl. 19 st. 2: 'Likvidacioni upravnik odgovara za štetu prouzrokovanu u toku likvidacionog postupka namjerno ili iz krajnje
  nepažnje, do visine petorostrukog iznosa nagrade koju je primio za svoj rad.' St. 1 gives the claim to the creditors. Čl. 18 st. 1: the liquidator is liable to the owners 'za
  štetu koju je pričinio u vršenju svojih dužnosti', without a limit.

**Čl. 19 st. 2 is a limit.** It names two degrees of fault and a ceiling; if ordinary negligence were enough, both would be idle. For creditors it is the rule on fault.

**What the liquidation law itself takes out of it.** Čl. 46 makes the liquidator liable 'za skrivljenu povredu' of the duty to realise the assets as well as possible and to divide
the proceeds; čl. 42 st. 2 for not applying for bankruptcy in time; čl. 39 st. 2 for deliberate delay in realising pledged things. These have no limit to gross fault, so they are
exceptions of čl. 19 st. 2, and the witness touches none of them. Čl. 19 st. 4 (a claim lodged late) is an exception too.

**Both groups of claimants.** Čl. 354 st. 1 covers owners and creditors in one sentence, the liquidation law in čl. 18 and 19. Its norm below is both. Read against čl. 19 st. 2 for
creditors alone, the conditions would cross and the later law would prevail (`settled_if_creditors_only`). Whether čl. 19 st. 2 also limits the owners' claims does not matter for
the witness, a creditor.

**Priority.** The company law was published on 31 December 2008 (127/08) and entered into force on 8 January 2009 (čl. 446: eighth day after publication; applied from
1 January 2010). The amending laws changed nothing in the articles used here but the name of the register (67/13 čl. 3). The liquidation law was published on 4 October 2019 and entered into force on 12 October 2019
(čl. 62). The company law's rule is the narrower one (companies only, voluntary liquidation only), the liquidation law's rule the later one, so *specialis* and *posterior*
point opposite ways. Neither act has a clause that names the prevailing one: čl. 61 of the liquidation law repeals only the liquidation law of 2002 (64/02), and its čl. 4
sends open questions to the bankruptcy law only.

The situation type holds only regular proceedings (čl. 20 to 50) opened after 12 October 2019 before a court in Republika Srpska. Older ones end under the older law
(čl. 60). In the shortened procedure (čl. 51 to 56) one ruling opens and closes the liquidation, so nobody runs it. These limits bind both norms alike.
-/

namespace BihLaw.Findings.Bih3716CrossCheck

/-- Who is being liquidated. -/
inductive Entity where
  /-- One of the four forms of company of the company law, čl. 2 st. 2. -/
  | company
  /-- Any other 'poslovni subjekat' of the liquidation law. -/
  | other
  deriving Repr, DecidableEq

/-- The kinds of proceedings of the liquidation law, čl. 6. -/
inductive Kind where
  | voluntary
  | compulsory
  | exOfficio
  /-- 'likvidacioni postupci utvrđeni drugim zakonima' (čl. 6 tač. 4, čl. 10). -/
  | byOtherLaw
  deriving Repr, DecidableEq

def companyLaw (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Закон о привредним друштвима",
    gazette := "Službeni glasnik Republike Srpske 127/08, 58/09, 100/11, 67/13, 100/17, 82/19, 17/23, 45/25", article }

def liquidationLaw (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o likvidacionom postupku",
    gazette := "Službeni glasnik Republike Srpske 82/19", article }

/-- Who was harmed. -/
inductive Claimant where
  | owner
  | creditor
  deriving Repr, DecidableEq

/-- The degree of fault. -/
inductive Fault where
  | none
  /-- 'obična nepažnja': less than the care of a good businessman, and not gross. -/
  | ordinary
  /-- 'krajnja nepažnja'. -/
  | gross
  /-- 'namjerno'. -/
  | intent
  deriving Repr, DecidableEq

/-- Damage caused by the liquidator in the performance of the duties of the liquidation. Amounts in KM. -/
structure Liquidation where
  entity : Entity
  kind : Kind
  /-- Company law čl. 338. -/
  fundsSuffice : Bool
  /-- Company law čl. 339 st. 1. -/
  ownersDecided : Bool
  claimant : Claimant
  fault : Fault
  damage : Nat
  /-- 'nagrada koju je primio za svoj rad'. -/
  fee : Nat
  /-- The damage results from a conscientious and reasonable business decision (company law čl. 354 st. 2). -/
  soundDecision : Bool
  /-- A culpable breach of the duty to realise the assets and divide the proceeds (liquidation law čl. 46). -/
  realisationOrDivision : Bool
  /-- A late or missing application for bankruptcy (čl. 42 st. 2) or deliberate delay with a pledged thing (čl. 39 st. 2). -/
  bankruptcyOrDelay : Bool
  /-- The creditor did not lodge the claim in time and the liquidator could not know of it (čl. 19 st. 4). -/
  lateUnknownClaim : Bool
  deriving Repr

/-- The damages the court awards against the liquidator. -/
abbrev Conduct := Nat

/-- Company law čl. 354 st. 1 with čl. 32 st. 1 (quoted above). Conditions: a company (čl. 2), voluntary liquidation with sufficient means (čl. 338) decided by the owners (čl. 339),
damage to an owner or a creditor, and a breach of the duties of čl. 32 to 34, 36 and 37, which any degree of fault is. Exception: sound business decisions (čl. 354 st. 2).
Compliant: the damage is awarded. -/
def liableForCare : Norm Liquidation Conduct :=
  { source := companyLaw "čl. 354 st. 1, čl. 32 st. 1"
    enacted := 20090108
    scope := fun s => s.entity = .company ∧ s.kind = .voluntary ∧ s.fundsSuffice = true ∧ s.ownersDecided = true ∧
      (s.claimant = .owner ∨ s.claimant = .creditor) ∧ s.fault ≠ .none
    exceptions := [{ source := companyLaw "čl. 354 st. 2", holds := fun s => s.soundDecision = true }]
    deontic := .duty fun s c => c = s.damage }

/-- What the liquidation law awards: an owner the damage (čl. 18 st. 1); a creditor nothing for ordinary negligence, and for intent or gross negligence the damage up to five
times the fee (čl. 19 st. 2). -/
def dueUnderLiquidationLaw (s : Liquidation) : Nat :=
  match s.claimant, s.fault with
  | _, .none => 0
  | .owner, _ => s.damage
  | .creditor, .ordinary => 0
  | .creditor, _ => min s.damage (5 * s.fee)

/-- Čl. 19 st. 1 and 2 and čl. 18 st. 1 (quoted above): damage to a creditor or an owner of any business entity. Exceptions: proceedings laid down by other laws (čl. 10) and
čl. 46, 42 st. 2, 39 st. 2 and 19 st. 4. -/
def liableForGrossFault : Norm Liquidation Conduct :=
  { source := liquidationLaw "čl. 19 st. 2, čl. 18 st. 1"
    enacted := 20191012
    scope := fun s => s.claimant = .creditor ∨ s.claimant = .owner
    exceptions := [{ source := liquidationLaw "čl. 10", holds := fun s => s.kind = .byOtherLaw },
      { source := liquidationLaw "čl. 46", holds := fun s => s.realisationOrDivision = true },
      { source := liquidationLaw "čl. 42 st. 2, čl. 39 st. 2", holds := fun s => s.bankruptcyOrDelay = true },
      { source := liquidationLaw "čl. 19 st. 4", holds := fun s => s.lateUnknownClaim = true }]
    deontic := .duty fun s c => c = dueUnderLiquidationLaw s }

/-- A creditor to whom the liquidator, by ordinary negligence, gave wrong information on a pledged claim (čl. 36 st. 4), with 3,000 KM damage. -/
def witness : Liquidation :=
  { entity := .company, kind := .voluntary, fundsSuffice := true, ownersDecided := true, claimant := .creditor, fault := .ordinary, damage := 3000,
    fee := 2000, soundDecision := false, realisationOrDivision := false, bankruptcyOrDelay := false, lateUnknownClaim := false }

/-- *Lex specialis* points to the company law: every case of its rule is a case of the other, and an entity that is no company is not one of its cases. -/
theorem company_rule_special : PrevailsBy .specialis liableForCare liableForGrossFault :=
  ⟨rfl, rfl, ⟨fun _ h => h.2.2.2.2.1.symm, { witness with entity := .other }, Or.inl rfl, fun h => Entity.noConfusion h.1⟩⟩

/-- *Lex posterior* points to the liquidation law. -/
theorem liquidation_rule_later : PrevailsBy .posterior liableForGrossFault liableForCare :=
  ⟨rfl, rfl, by decide, by decide, by decide⟩

theorem company_rule_applies : liableForCare.applies witness := by
  refine ⟨⟨rfl, rfl, rfl, rfl, Or.inr rfl, by decide⟩, ?_⟩
  intro e he
  simp only [liableForCare, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  simp [witness]

theorem liquidation_rule_applies (s : Liquidation) (hc : s.claimant = .creditor) (hk : s.kind = .voluntary) (h1 : s.realisationOrDivision = false)
    (h2 : s.bankruptcyOrDelay = false) (h3 : s.lateUnknownClaim = false) : liableForGrossFault.applies s := by
  refine ⟨Or.inl hc, ?_⟩
  intro e he
  simp only [liableForGrossFault, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl | rfl <;> simp [hk, h1, h2, h3]

/-- The witness in words: the liquidator of a solvent company in voluntary liquidation answers a secured creditor's question on a pledged claim wrongly, by ordinary negligence, and
the creditor loses 3,000 KM. The company law holds the liquidator to the care of a good businessman and awards the 3,000 KM. The liquidation law makes the liquidator liable to
creditors only for intent or gross negligence and awards nothing. -/
theorem conflict : GenuineConflict liableForCare liableForGrossFault := by
  refine ⟨witness, ⟨company_rule_applies, liquidation_rule_applies witness rfl rfl rfl rfl rfl, ?_⟩,
    unsettled_specialis_posterior company_rule_special liquidation_rule_later⟩
  intro c ⟨h1, h2⟩
  have h : (3000 : Nat) = 0 := h1.symm.trans h2
  exact absurd h (by decide)

/-- For gross negligence too the two laws part once the damage is more than five times the fee. -/
theorem clash_above_ceiling (s : Liquidation) (hc : s.claimant = .creditor) (hf : s.fault = .gross) (hd : 5 * s.fee < s.damage) :
    Deontic.Clash liableForCare.deontic liableForGrossFault.deontic s := by
  intro c ⟨h1, h2⟩
  have h : s.damage = dueUnderLiquidationLaw s := h1.symm.trans h2
  simp only [dueUnderLiquidationLaw, hc, hf] at h
  omega

/-- Control, the reading not taken: čl. 19 st. 2 compared alone, for creditors only. -/
def creditorsOnly : Norm Liquidation Conduct := { liableForGrossFault with scope := fun s => s.claimant = .creditor }

/-- On that reading the conditions cross and the later law prevails. -/
theorem settled_if_creditors_only : Settled creditorsOnly liableForCare := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact (not_moreSpecific_of (a := liableForCare) (b := creditorsOnly) (t := { witness with claimant := .owner }) ⟨rfl, rfl, rfl, rfl, Or.inl rfl, by decide⟩ (fun h => Claimant.noConfusion h)) hp.2.2
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact Jurisdiction.noConfusion h.1
    · exact h

/-- Control, the reading not taken: the liquidation law of 2019 replaced the company law's articles on voluntary liquidation. Then nothing collides. -/
def replaced : Norm Liquidation Conduct :=
  { liableForCare with exceptions := { source := liquidationLaw "čl. 61", holds := fun _ => True } :: liableForCare.exceptions }

theorem not_genuine_if_replaced : ¬ GenuineConflict replaced liableForGrossFault :=
  fun ⟨_, ⟨ha, _, _⟩, _⟩ => ha.2 _ (List.mem_cons_self ..) trivial

/-- Control, the reading not taken: a voluntary liquidation of a company is one 'laid down by another law' (čl. 10), run as that law says. The liquidation law itself
counts the voluntary liquidation by decision of the owners among its own kinds (čl. 6 tač. 1, čl. 7). -/
def leftToOtherLaw : Norm Liquidation Conduct :=
  { liableForGrossFault with exceptions :=
      { source := liquidationLaw "čl. 10", holds := fun s => s.entity = .company ∧ s.kind = .voluntary } :: liableForGrossFault.exceptions }

theorem not_genuine_if_left_to_company_law : ¬ GenuineConflict liableForCare leftToOtherLaw :=
  fun ⟨_, ⟨ha, hb, _⟩, _⟩ => hb.2 _ (List.mem_cons_self ..) ⟨ha.1.1, ha.1.2.1⟩

end BihLaw.Findings.Bih3716CrossCheck
