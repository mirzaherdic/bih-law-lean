import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3713, cross-check: who runs the voluntary liquidation of a company that chose nobody

Written in MH-2545 from the claim and the articles only.

* Company law (RS Закон о привредним друштвима) čl. 344 st. 1: 'У поступку ликвидације дјелатности послове привредног друштва воде лица која су имала иста овлашћења и
  прије ликвидације, ако друштво не изабере друго лице или лица.' St. 2 calls them 'ликвидациони управници'.
* Liquidation law (RS Zakon o likvidacionom postupku) čl. 13 st. 1: 'Likvidacioni sudija može, na prijedlog podnosioca prijedloga …, za likvidacionog upravnika imenovati
  člana uprave poslovnog subjekta, koji je upisan u Registar kao lice ovlašćeno za zastupanje …'; st. 2: 'Izuzetno od stava 1. ovog člana, ako predlagač nije predložio lice
  za likvidacionog upravnika, likvidacioni sudija imenuje likvidacionog upravnika iz reda likvidacionih upravnika sa liste stečajnih upravnika, …'; čl. 14 st. 1: 'Likvidacioni
  sudija imenuje likvidacionog upravnika rješenjem o otvaranju likvidacionog postupka.'

**The two paragraphs of čl. 13 are one rule.** Paragraph 2 opens with 'Izuzetno od stava 1' and only says what the judge does when the proposal of paragraph 1 is missing.
The norm below is the whole rule: in every proceeding the judge appoints the liquidator, on the proposal or from the list. This matters: with paragraph 2 alone, its condition
(no proposal) is not a condition of čl. 344 st. 1, the conditions cross, and the later law would prevail (`settled_if_paragraph_alone`).

**Priority.** The company law was published on 31 December 2008 (127/08) and entered into force on 8 January 2009 (čl. 446: eighth day after publication; applied from
1 January 2010). The amending laws changed nothing in the articles used here but the name of the register (67/13 čl. 3). The liquidation law was published on 4 October 2019 and entered into force on 12 October 2019
(čl. 62). The company law's rule is the narrower one (companies only, voluntary liquidation only), the liquidation law's rule the later one, so *specialis* and *posterior*
point opposite ways. Neither act has a clause that names the prevailing one: čl. 61 of the liquidation law repeals only the liquidation law of 2002 (64/02), and its čl. 4
sends open questions to the bankruptcy law only.

The situation type holds only regular proceedings (čl. 20 to 50) opened after 12 October 2019 before a court in Republika Srpska. Older ones end under the older law
(čl. 60). In the shortened procedure (čl. 51 to 56) one ruling opens and closes the liquidation, so nobody runs it. These limits bind both norms alike.
-/

namespace BihLaw.Findings.Bih3713CrossCheck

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

/-- One regular liquidation. Persons are numbers. -/
structure Liquidation where
  entity : Entity
  kind : Kind
  /-- Company law čl. 338: means to cover all obligations. -/
  fundsSuffice : Bool
  /-- Company law čl. 339 st. 1: the partners, members or shareholders decided on it. -/
  ownersDecided : Bool
  /-- 'ако друштво не изабере друго лице или лица'. -/
  companyChoseOther : Bool
  /-- Company law čl. 344 st. 3: the court named another liquidator on request, for justified reasons. -/
  courtReplaced : Bool
  /-- Company law čl. 337 st. 3: liquidation on the request of minority shareholders, where the court may name the liquidator. -/
  minorityRequest : Bool
  /-- 'лица која су имала иста овлашћења и прије ликвидације'. -/
  former : Nat → Bool
  /-- On the list of čl. 13 st. 2. -/
  onList : Nat → Bool
  /-- The member of the management proposed under čl. 13 st. 1, if any. -/
  proposed : Option Nat

/-- Who runs the business in the liquidation, and whether the judge appointed them. -/
structure Conduct where
  runner : Nat
  byJudge : Bool

/-- Company law čl. 344 st. 1 (quoted above). Conditions: a company (čl. 1, 2), a voluntary liquidation with sufficient means (čl. 338) decided by the owners (čl. 339), and
no other person chosen. Exceptions: čl. 344 st. 3 and čl. 337 st. 3. Compliant: a person who had the powers before runs the business. -/
def formerManagersRun : Norm Liquidation Conduct :=
  { source := companyLaw "čl. 344 st. 1"
    enacted := 20090108
    scope := fun s => s.entity = .company ∧ s.kind = .voluntary ∧ s.fundsSuffice = true ∧ s.ownersDecided = true ∧ s.companyChoseOther = false
    exceptions := [{ source := companyLaw "čl. 344 st. 3", holds := fun s => s.courtReplaced = true },
      { source := companyLaw "čl. 337 st. 3", holds := fun s => s.minorityRequest = true }]
    deontic := .duty fun s c => s.former c.runner = true }

/-- Čl. 13 and čl. 14 st. 1 (quoted above): any business entity (čl. 1). Exception: proceedings laid down by other laws (čl. 10). Compliant: the judge's appointee runs it, the
person proposed or one from the list; without a proposal only one from the list. -/
def judgeAppoints : Norm Liquidation Conduct :=
  { source := liquidationLaw "čl. 13 st. 1 i 2, čl. 14 st. 1"
    enacted := 20191012
    scope := fun _ => True
    exceptions := [{ source := liquidationLaw "čl. 10", holds := fun s => s.kind = .byOtherLaw }]
    deontic := .duty fun s c => c.byJudge = true ∧ (s.onList c.runner = true ∨ s.proposed = some c.runner) }

/-- A solvent company whose shareholders decided on liquidation, chose no liquidator and proposed none. Its director (1) is not on the list; person 2 is. -/
def witness : Liquidation :=
  { entity := .company, kind := .voluntary, fundsSuffice := true, ownersDecided := true, companyChoseOther := false, courtReplaced := false,
    minorityRequest := false, former := fun p => p == 1, onList := fun p => p == 2, proposed := none }

/-- *Lex specialis* points to the company law: every case of its rule is a case of the other, and an entity that is no company is not one of its cases. -/
theorem company_rule_special : PrevailsBy .specialis formerManagersRun judgeAppoints :=
  ⟨rfl, rfl, ⟨fun _ _ => trivial, { witness with entity := .other }, trivial, fun h => Entity.noConfusion h.1⟩⟩

/-- *Lex posterior* points to the liquidation law. -/
theorem liquidation_rule_later : PrevailsBy .posterior judgeAppoints formerManagersRun :=
  ⟨rfl, rfl, by decide, by decide, by decide⟩

theorem company_rule_applies : formerManagersRun.applies witness := by
  refine ⟨⟨rfl, rfl, rfl, rfl, rfl⟩, ?_⟩
  intro e he
  simp only [formerManagersRun, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl <;> simp [witness]

theorem liquidation_rule_applies : judgeAppoints.applies witness := by
  refine ⟨trivial, ?_⟩
  intro e he
  simp only [judgeAppoints, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  simp [witness]

/-- The witness in words: the shareholders of a solvent company decide to liquidate it. They choose nobody, and the application to the court proposes nobody. The company law
leaves the business to the director. The liquidation law has the judge appoint somebody from the list, on which the director is not. -/
theorem conflict : GenuineConflict formerManagersRun judgeAppoints := by
  refine ⟨witness, ⟨company_rule_applies, liquidation_rule_applies, ?_⟩, unsettled_specialis_posterior company_rule_special liquidation_rule_later⟩
  intro ⟨r, j⟩ ⟨h1, _, h2⟩
  simp [witness] at h1 h2
  omega

/-- Nothing collides where the director is proposed and the judge appoints them. -/
theorem no_clash_if_director_proposed (s : Liquidation) (p : Nat) (hf : s.former p = true) (hp : s.proposed = some p) :
    ¬ Deontic.Clash formerManagersRun.deontic judgeAppoints.deontic s :=
  fun h => h ⟨p, true⟩ ⟨hf, rfl, Or.inr hp⟩

/-- Control, the reading not taken: paragraph 2 of čl. 13 as a rule of its own, with the missing proposal as its condition. -/
def paragraphAlone : Norm Liquidation Conduct := { judgeAppoints with scope := fun s => s.proposed = none }

/-- On that reading the conditions cross and the later law prevails. -/
theorem settled_if_paragraph_alone : Settled paragraphAlone formerManagersRun := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact (not_moreSpecific_of (a := formerManagersRun) (b := paragraphAlone) (t := { witness with proposed := some 1 }) ⟨rfl, rfl, rfl, rfl, rfl⟩ (fun h => Option.noConfusion h)) hp.2.2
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
  { formerManagersRun with exceptions := { source := liquidationLaw "čl. 61", holds := fun _ => True } :: formerManagersRun.exceptions }

theorem not_genuine_if_replaced : ¬ GenuineConflict replaced judgeAppoints :=
  fun ⟨_, ⟨ha, _, _⟩, _⟩ => ha.2 _ (List.mem_cons_self ..) trivial

/-- Control, the reading not taken: a voluntary liquidation of a company is one 'laid down by another law' (čl. 10), run as that law says. The liquidation law itself
counts the voluntary liquidation by decision of the owners among its own kinds (čl. 6 tač. 1, čl. 7). -/
def leftToOtherLaw : Norm Liquidation Conduct :=
  { judgeAppoints with exceptions :=
      { source := liquidationLaw "čl. 10", holds := fun s => s.entity = .company ∧ s.kind = .voluntary } :: judgeAppoints.exceptions }

theorem not_genuine_if_left_to_company_law : ¬ GenuineConflict formerManagersRun leftToOtherLaw :=
  fun ⟨_, ⟨ha, hb, _⟩, _⟩ => hb.2 _ (List.mem_cons_self ..) ⟨ha.1.1, ha.1.2.1⟩

end BihLaw.Findings.Bih3713CrossCheck
