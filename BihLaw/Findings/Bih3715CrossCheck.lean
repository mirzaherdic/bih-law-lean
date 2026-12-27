import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3715, cross-check: how the rest is divided after the voluntary liquidation of a joint-stock company with preferred shares

Written in MH-2545 from the claim and the articles only.

* Company law (RS Закон о привредним друштвима) čl. 351 st. 2: 'Ако оснивачким актом, уговором чланова, уговором ортака, статутом друштва или одлуком надлежног суда није
  другачије одређено, расподјела из става 1. овог члана врши се у складу са правилима приоритета, и то: а) за плаћање … акционара са повлашћеним акцијама који имају право
  приоритета на плаћање у ликвидацији у складу са оснивачким актом, … и б) за плаћање … акционарима … сразмјерно посједованим акцијама у друштву.' Čl. 204 st. 3: the rights of
  preferred shares include 'предност у односу на обичне акције … код првенства наплате приликом ликвидације друштва'; čl. 203 st. 1 tač. д: ordinary shares come after them.
* Liquidation law (RS Zakon o likvidacionom postupku) čl. 2 st. 2: '… preostala imovina poslovnog subjekta raspodjeljuje se osnivačima, ortacima, članovima odnosno akcionarima …
  srazmjerno učešću u vlasništvu.' Čl. 45 st. 1: '… preostala imovina se uručuje vlasnicima kapitala poslovnog subjekta srazmjerno učešću u vlasništvu ili njihovoj odluci o
  raspodjeli ostatka likvidacione mase.'

**The owners' decision.** Čl. 45 st. 1 lets the owners decide otherwise. The norm below complies with such a decision where there is one; the witness has none. The founding act
that gives the shares their priority is not read as that decision: it is made before there is any rest, and the law speaks of a 'odluka o raspodjeli ostatka likvidacione mase'
(also čl. 50 st. 4, čl. 56). This is an inference. On the other reading nothing collides (`no_clash_if_founding_act_is_decision`).

**Outside the situation type.** The rest is money (čl. 45 st. 2 and 3 on real property of foreign owners are not in play). Amounts are in KM. Whether preferred shares also share in
what is left after their priority is left open: the company law's norm asks only that they get at least their priority.

**Priority.** The company law was published on 31 December 2008 (127/08) and entered into force on 8 January 2009 (čl. 446: eighth day after publication; applied from
1 January 2010). The amending laws changed nothing in the articles used here but the name of the register (67/13 čl. 3). The liquidation law was published on 4 October 2019 and entered into force on 12 October 2019
(čl. 62). The company law's rule is the narrower one (companies only, voluntary liquidation only), the liquidation law's rule the later one, so *specialis* and *posterior*
point opposite ways. Neither act has a clause that names the prevailing one: čl. 61 of the liquidation law repeals only the liquidation law of 2002 (64/02), and its čl. 4
sends open questions to the bankruptcy law only.

The situation type holds only regular proceedings (čl. 20 to 50) opened after 12 October 2019 before a court in Republika Srpska. Older ones end under the older law
(čl. 60). In the shortened procedure (čl. 51 to 56) one ruling opens and closes the liquidation, so nobody runs it. These limits bind both norms alike.
-/

namespace BihLaw.Findings.Bih3715CrossCheck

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

/-- The rest of a liquidation, after costs and creditors (company law čl. 343 st. 2, 351 st. 1; liquidation law čl. 2 st. 2, 45 st. 1), to be divided. -/
structure Liquidation where
  entity : Entity
  kind : Kind
  /-- Company law čl. 338. -/
  fundsSuffice : Bool
  /-- Company law čl. 339 st. 1. -/
  ownersDecided : Bool
  /-- The amount left. -/
  rest : Nat
  /-- What the preferred shares are to get first under the founding act; 0 where there are none. -/
  priority : Nat
  /-- Preferred shares, by capital. -/
  preferredShares : Nat
  /-- All shares, by capital. -/
  allShares : Nat
  /-- The founding act, a contract, the statute or a court sets another division (čl. 351 st. 2). -/
  otherwiseSet : Bool
  /-- A dispute on the division is pending (čl. 351 st. 4). -/
  dispute : Bool
  /-- What the owners' decision on dividing the rest gives the preferred shares, if they made one (čl. 45 st. 1). -/
  decision : Option Nat
  deriving Repr

/-- What the holders of preferred and of ordinary shares are paid. -/
structure Conduct where
  preferred : Nat
  ordinary : Nat
  deriving Repr

/-- Company law čl. 351 st. 2 with čl. 204 st. 3 (quoted above). Conditions: a company (čl. 2), voluntary liquidation with sufficient means (čl. 338) decided by the owners (čl. 339),
something left, no other division set. Exception: a pending dispute (čl. 351 st. 4). Compliant: the rest is paid out, and the preferred shares get their priority as far as it
reaches. -/
def preferredFirst : Norm Liquidation Conduct :=
  { source := companyLaw "čl. 351 st. 2, čl. 204 st. 3"
    enacted := 20090108
    scope := fun s => s.entity = .company ∧ s.kind = .voluntary ∧ s.fundsSuffice = true ∧ s.ownersDecided = true ∧ 0 < s.rest ∧ s.otherwiseSet = false
    exceptions := [{ source := companyLaw "čl. 351 st. 4", holds := fun s => s.dispute = true }]
    deontic := .duty fun s c => c.preferred + c.ordinary = s.rest ∧ min s.rest s.priority ≤ c.preferred }

/-- Čl. 2 st. 2 and čl. 45 st. 1 (quoted above): the rest of any business entity. Exception: proceedings laid down by other laws (čl. 10). Compliant: the rest is paid out as the
owners decided, or without a decision in proportion to the shares (cross-multiplied). -/
def proRata : Norm Liquidation Conduct :=
  { source := liquidationLaw "čl. 2 st. 2, čl. 45 st. 1"
    enacted := 20191012
    scope := fun s => 0 < s.rest
    exceptions := [{ source := liquidationLaw "čl. 10", holds := fun s => s.kind = .byOtherLaw }]
    deontic := .duty fun s c => c.preferred + c.ordinary = s.rest ∧
      (s.decision = some c.preferred ∨ (s.decision = none ∧ c.preferred * s.allShares = s.rest * s.preferredShares)) }

/-- A joint-stock company with capital of 100,000 KM, 20,000 of it in preferred shares that get their nominal value first. 50,000 KM are left. -/
def witness : Liquidation :=
  { entity := .company, kind := .voluntary, fundsSuffice := true, ownersDecided := true, rest := 50000, priority := 20000, preferredShares := 20000,
    allShares := 100000, otherwiseSet := false, dispute := false, decision := none }

/-- *Lex specialis* points to the company law: every case of its rule is a case of the other, and an entity that is no company is not one of its cases. -/
theorem company_rule_special : PrevailsBy .specialis preferredFirst proRata :=
  ⟨rfl, rfl, ⟨fun _ h => h.2.2.2.2.1, { witness with entity := .other }, show (0 : Nat) < 50000 by decide, fun h => Entity.noConfusion h.1⟩⟩

/-- *Lex posterior* points to the liquidation law. -/
theorem liquidation_rule_later : PrevailsBy .posterior proRata preferredFirst :=
  ⟨rfl, rfl, by decide, by decide, by decide⟩

theorem company_rule_applies : preferredFirst.applies witness := by
  refine ⟨⟨rfl, rfl, rfl, rfl, show (0 : Nat) < 50000 by decide, rfl⟩, ?_⟩
  intro e he
  simp only [preferredFirst, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  simp [witness]

theorem liquidation_rule_applies : proRata.applies witness := by
  refine ⟨show (0 : Nat) < 50000 by decide, ?_⟩
  intro e he
  simp only [proRata, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  simp [witness]

/-- The witness in words: a joint-stock company in voluntary liquidation has paid its costs and creditors, and 50,000 KM are left. A fifth of its capital is in preferred shares,
which under the founding act get 20,000 KM first. The owners decided nothing on the division. The company law gives the preferred shares at least 20,000 KM, the liquidation law
exactly a fifth, 10,000 KM. -/
theorem conflict : GenuineConflict preferredFirst proRata := by
  refine ⟨witness, ⟨company_rule_applies, liquidation_rule_applies, ?_⟩, unsettled_specialis_posterior company_rule_special liquidation_rule_later⟩
  intro ⟨p, o⟩ ⟨⟨_, h1⟩, _, h2⟩
  simp [witness] at h1 h2
  omega

/-- Control, the reading not taken: the founding act's priority is itself the owners' decision of čl. 45 st. 1. Then paying the priority meets both laws. -/
theorem no_clash_if_founding_act_is_decision (s : Liquidation) (h : s.decision = some (min s.rest s.priority)) :
    ¬ Deontic.Clash preferredFirst.deontic proRata.deontic s :=
  fun hc => hc ⟨min s.rest s.priority, s.rest - min s.rest s.priority⟩
    ⟨⟨by simp only; omega, Nat.le_refl _⟩, by simp only; omega, Or.inl h⟩

/-- Without preferred shares nothing collides, whenever the proportional part is a whole amount. -/
theorem no_clash_without_priority (s : Liquidation) (h0 : s.priority = 0) (hp : s.preferredShares = 0) (hd : s.decision = none) :
    ¬ Deontic.Clash preferredFirst.deontic proRata.deontic s :=
  fun hc => hc ⟨0, s.rest⟩ ⟨⟨by simp, by simp [h0]⟩, by simp, Or.inr ⟨hd, by simp [hp]⟩⟩

/-- Control, the reading not taken: the liquidation law of 2019 replaced the company law's articles on voluntary liquidation. Then nothing collides. -/
def replaced : Norm Liquidation Conduct :=
  { preferredFirst with exceptions := { source := liquidationLaw "čl. 61", holds := fun _ => True } :: preferredFirst.exceptions }

theorem not_genuine_if_replaced : ¬ GenuineConflict replaced proRata :=
  fun ⟨_, ⟨ha, _, _⟩, _⟩ => ha.2 _ (List.mem_cons_self ..) trivial

/-- Control, the reading not taken: a voluntary liquidation of a company is one 'laid down by another law' (čl. 10), run as that law says. The liquidation law itself
counts the voluntary liquidation by decision of the owners among its own kinds (čl. 6 tač. 1, čl. 7). -/
def leftToOtherLaw : Norm Liquidation Conduct :=
  { proRata with exceptions :=
      { source := liquidationLaw "čl. 10", holds := fun s => s.entity = .company ∧ s.kind = .voluntary } :: proRata.exceptions }

theorem not_genuine_if_left_to_company_law : ¬ GenuineConflict preferredFirst leftToOtherLaw :=
  fun ⟨_, ⟨ha, hb, _⟩, _⟩ => hb.2 _ (List.mem_cons_self ..) ⟨ha.1.1, ha.1.2.1⟩

end BihLaw.Findings.Bih3715CrossCheck
