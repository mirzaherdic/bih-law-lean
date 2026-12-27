import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3714, cross-check: when a claim for damages against the liquidator of a company is barred

Written in MH-2545 from the claim and the articles only.

* Company law (RS Закон о привредним друштвима) čl. 354 st. 3: 'Захтјеви по основу одговорности ликвидационог управника за штету из става 1. овог члана застаријевају у року
  од једне године од дана брисања привредног друштва из регистра пословних субјеката.' St. 1: liability 'ортацима, члановима и акционарима … као и повјериоцима … за штету коју
  им проузрокује у извршењу својих дужности'.
* Liquidation law (RS Zakon o likvidacionom postupku) čl. 19 st. 5: 'Potraživanje povjerilaca prema likvidacionom upravniku zastarijeva u roku propisanom opštim pravilima
  odgovornosti za štetu, koja su definisana zakonom kojim se uređuju obligacioni odnosi.' Čl. 18 st. 2 says the same of the claim of the owners.
* RS Zakon o obligacionim odnosima čl. 376 st. 1: 'tri godine od kad je oštećenik doznao za štetu i za lice koje je štetu učinilo'; st. 2: 'U svakom slučaju … pet godina od
  kad je šteta nastala.' Čl. 377: a longer period where the damage was caused by a crime.

**Both groups of claimants.** Čl. 354 covers owners and creditors in one paragraph. The liquidation law deals with them in two, with one and the same period, so its norm below
is čl. 18 st. 2 with čl. 19 st. 5. Read against čl. 19 st. 5 alone, the owners' claims would make the conditions cross and the later law would prevail
(`settled_if_creditors_only`).

**Outside the situation type.** Periods are counted without interruption or suspension, and the liquidator relies on the limitation (law on obligations čl. 360 st. 3). The damage
arose after the amendments of 17/23, so the transitional čl. 443a of the company law is not in play. Čl. 47 st. 3 of the company law concerns claims of the company itself.
Time is counted in whole months from the damage.

**Priority.** The company law was published on 31 December 2008 (127/08) and entered into force on 8 January 2009 (čl. 446: eighth day after publication; applied from
1 January 2010). The amending laws changed nothing in the articles used here but the name of the register (67/13 čl. 3). The liquidation law was published on 4 October 2019 and entered into force on 12 October 2019
(čl. 62). The company law's rule is the narrower one (companies only, voluntary liquidation only), the liquidation law's rule the later one, so *specialis* and *posterior*
point opposite ways. Neither act has a clause that names the prevailing one: čl. 61 of the liquidation law repeals only the liquidation law of 2002 (64/02), and its čl. 4
sends open questions to the bankruptcy law only.

The situation type holds only regular proceedings (čl. 20 to 50) opened after 12 October 2019 before a court in Republika Srpska. Older ones end under the older law
(čl. 60). In the shortened procedure (čl. 51 to 56) one ruling opens and closes the liquidation, so nobody runs it. These limits bind both norms alike.
-/

namespace BihLaw.Findings.Bih3714CrossCheck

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

/-- Who claims. -/
inductive Claimant where
  | owner
  | creditor
  deriving Repr, DecidableEq

/-- A claim for damages against the liquidator, caused in the performance of the liquidator's duties, on which a court rules. Times are months after the damage. -/
structure Liquidation where
  entity : Entity
  kind : Kind
  /-- Company law čl. 338. -/
  fundsSuffice : Bool
  /-- Company law čl. 339 st. 1. -/
  ownersDecided : Bool
  claimant : Claimant
  /-- The entity was deleted from the register. -/
  deleted : Nat
  /-- The claimant learned of the damage and of who caused it. -/
  known : Nat
  filed : Nat
  /-- Law on obligations čl. 377 applies. -/
  longerForCrime : Bool
  deriving Repr

/-- The court holds the claim barred, or not. -/
inductive Conduct where
  | barred
  | notBarred
  deriving Repr, DecidableEq

/-- The period of the company law has run out. -/
def expiredCompany (s : Liquidation) : Prop := s.deleted + 12 < s.filed

/-- One of the periods of čl. 376 of the law on obligations has run out. -/
def expiredGeneral (s : Liquidation) : Prop := s.known + 36 < s.filed ∨ 60 < s.filed

/-- Company law čl. 354 st. 3 (quoted above). Conditions: a company (čl. 2), voluntary liquidation with sufficient means (čl. 338) decided by the owners (čl. 339), a claim of an
owner or a creditor under st. 1. Compliant: barred exactly when a year has passed since the deletion. -/
def oneYearFromDeletion : Norm Liquidation Conduct :=
  { source := companyLaw "čl. 354 st. 3"
    enacted := 20090108
    scope := fun s => s.entity = .company ∧ s.kind = .voluntary ∧ s.fundsSuffice = true ∧ s.ownersDecided = true ∧
      (s.claimant = .owner ∨ s.claimant = .creditor)
    deontic := .duty fun s c => c = .barred ↔ expiredCompany s }

/-- Čl. 19 st. 5 and čl. 18 st. 2 (quoted above): the claim of a creditor or an owner of any business entity. Exceptions: proceedings laid down by other laws (čl. 10) and the
period for damage by a crime (law on obligations čl. 377). Compliant: barred exactly when a period of čl. 376 has passed. -/
def generalPeriod : Norm Liquidation Conduct :=
  { source := liquidationLaw "čl. 19 st. 5, čl. 18 st. 2"
    enacted := 20191012
    scope := fun s => s.claimant = .creditor ∨ s.claimant = .owner
    exceptions := [{ source := liquidationLaw "čl. 10", holds := fun s => s.kind = .byOtherLaw },
      { source := { jurisdiction := .rs, rank := .law, act := "Zakon o obligacionim odnosima",
                    gazette := "Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni glasnik Republike Srpske 17/93, 3/96, 39/03, 74/04", article := "čl. 377" },
        holds := fun s => s.longerForCrime = true }]
    deontic := .duty fun s c => c = .barred ↔ expiredGeneral s }

/-- A creditor of a company deleted six months after the damage, who learned of it at the deletion and sues fourteen months later. -/
def witness : Liquidation :=
  { entity := .company, kind := .voluntary, fundsSuffice := true, ownersDecided := true, claimant := .creditor, deleted := 6, known := 6, filed := 20,
    longerForCrime := false }

/-- *Lex specialis* points to the company law: every case of its rule is a case of the other, and an entity that is no company is not one of its cases. -/
theorem company_rule_special : PrevailsBy .specialis oneYearFromDeletion generalPeriod :=
  ⟨rfl, rfl, ⟨fun _ h => h.2.2.2.2.symm, { witness with entity := .other }, Or.inl rfl, fun h => Entity.noConfusion h.1⟩⟩

/-- *Lex posterior* points to the liquidation law. -/
theorem liquidation_rule_later : PrevailsBy .posterior generalPeriod oneYearFromDeletion :=
  ⟨rfl, rfl, by decide, by decide, by decide⟩

theorem company_rule_applies : oneYearFromDeletion.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, Or.inr rfl⟩

theorem liquidation_rule_applies : generalPeriod.applies witness := by
  refine ⟨Or.inl rfl, ?_⟩
  intro e he
  simp only [generalPeriod, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl <;> simp [witness]

/-- The two periods clash wherever one has run out and the other has not. -/
theorem clash_of_expired {s : Liquidation} (h1 : expiredCompany s) (h2 : ¬ expiredGeneral s) :
    Deontic.Clash oneYearFromDeletion.deontic generalPeriod.deontic s :=
  fun _ h => h2 (h.2.1 (h.1.2 h1))

/-- They clash the other way too: damage early in a long liquidation is barred after five years under the general rules, and not yet under the company law. -/
theorem clash_long_liquidation {s : Liquidation} (h1 : ¬ expiredCompany s) (h2 : expiredGeneral s) :
    Deontic.Clash oneYearFromDeletion.deontic generalPeriod.deontic s :=
  fun _ h => h1 (h.1.1 (h.2.2 h2))

/-- The witness in words: the liquidator of a solvent company in voluntary liquidation causes a creditor damage. The company is deleted six months later, and only then does the
creditor learn of it. The creditor sues fourteen months after the deletion. Under the company law the claim is barred (one year). Under the liquidation law it is not: neither
three years from the knowledge nor five from the damage have passed. -/
theorem conflict : GenuineConflict oneYearFromDeletion generalPeriod :=
  ⟨witness, ⟨company_rule_applies, liquidation_rule_applies,
    clash_of_expired (by simp [expiredCompany, witness]) (by simp [expiredGeneral, witness])⟩,
    unsettled_specialis_posterior company_rule_special liquidation_rule_later⟩

/-- Control, the reading not taken: čl. 19 st. 5 compared alone, for creditors only. -/
def creditorsOnly : Norm Liquidation Conduct := { generalPeriod with scope := fun s => s.claimant = .creditor }

/-- On that reading the conditions cross and the later law prevails. -/
theorem settled_if_creditors_only : Settled creditorsOnly oneYearFromDeletion := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact (not_moreSpecific_of (a := oneYearFromDeletion) (b := creditorsOnly) (t := { witness with claimant := .owner }) ⟨rfl, rfl, rfl, rfl, Or.inl rfl⟩ (fun h => Claimant.noConfusion h)) hp.2.2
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
  { oneYearFromDeletion with exceptions := { source := liquidationLaw "čl. 61", holds := fun _ => True } :: oneYearFromDeletion.exceptions }

theorem not_genuine_if_replaced : ¬ GenuineConflict replaced generalPeriod :=
  fun ⟨_, ⟨ha, _, _⟩, _⟩ => ha.2 _ (List.mem_cons_self ..) trivial

/-- Control, the reading not taken: a voluntary liquidation of a company is one 'laid down by another law' (čl. 10), run as that law says. The liquidation law itself
counts the voluntary liquidation by decision of the owners among its own kinds (čl. 6 tač. 1, čl. 7). -/
def leftToOtherLaw : Norm Liquidation Conduct :=
  { generalPeriod with exceptions :=
      { source := liquidationLaw "čl. 10", holds := fun s => s.entity = .company ∧ s.kind = .voluntary } :: generalPeriod.exceptions }

theorem not_genuine_if_left_to_company_law : ¬ GenuineConflict oneYearFromDeletion leftToOtherLaw :=
  fun ⟨_, ⟨ha, hb, _⟩, _⟩ => hb.2 _ (List.mem_cons_self ..) ⟨ha.1.1, ha.1.2.1⟩

end BihLaw.Findings.Bih3714CrossCheck
