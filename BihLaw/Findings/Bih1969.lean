import BihLaw.Defeasible

/-!
# BIH-1969: election procedure of the organs of a local community in Zapadnohercegovački kanton: set by a decision of the municipal council (ŽZH čl. 39 st. 1) vs by the local community's statute (FBiH 49/06 čl. 28)

Formalized in MH-1408. Federal law: Službene novine Federacije BiH 49/06, in force on 7. 9. 2006. Cantonal law: Narodne novine Županije
Zapadnohercegovačke 3/09 (in force on 11. 3. 2009) with 18/11 and 11/17 applied; neither amendment touches this article.

Modelling choices.
* Situation: an election of the council of a local community that has its statute. Conduct: the rule by which the election is held. One rule stands for the
  procedure: how a tie for the last seat is resolved, part of 'način utvrđivanja … rezultata izbora', which ŽZH čl. 39 st. 2 gives to the council's decision.
* The federal duty needs a statute that accords with the municipality's statute and the founding act. If the municipality's statute sends the procedure to a
  decision of the council, a local statute with another rule does not accord with it and nothing collides (`no_collision_if_not_in_accord`).
* Where the two acts have the same rule, both are honoured (`no_collision_same_rule`). The conflict is that two acts are each given the same question.
* ŽZH čl. 37 st. 2 lets the local statute regulate 'tijela i postupak izbora', but 'sukladno … ovim Zakonom'. That settles the matter inside the canton only; 49/06
  čl. 28 binds the statute to the municipality's statute and the founding act.
* Not claimed: who votes, who proposes candidates, the number of members, the term (ŽZH čl. 39 st. 1, 3, 4, 7).
* Both are laws, of two legal orders. The cantonal law is later than 49/06, so čl. 58 st. 4 of 49/06, which ended contrary cantonal provisions on its entry into
  force, does not reach it.
-/

namespace BihLaw.Findings.Bih1969

open BihLaw

inductive TieRule where
  | lot
  | secondBallot
  deriving DecidableEq, Repr

structure Election where
  /-- the local community's statute is in force and accords with the municipality's statute and the founding act -/
  statuteInAccord : Bool
  /-- the rule of the local community's statute -/
  statuteRule : TieRule
  /-- the municipal council has passed the decision on the election -/
  councilDecision : Bool
  /-- the rule of that decision -/
  decisionRule : TieRule
  deriving Repr

def fbih (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o principima lokalne samouprave u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/06, 51/09", article }

def canton (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o lokalnoj samoupravi Županije Zapadnohercegovačke",
    gazette := "Narodne novine Županije Zapadnohercegovačke 3/09, 18/11, 11/17", article }

/-- 49/06 čl. 28: "Statutom mjesne zajednice, u skladu sa statutom jedinice lokalne samouprave i aktom o osnivanju, utvrđuju se poslovi koje obavlja mjesna
zajednica, organi, kao i postupak izbora, organizacija i rad organa, …". -/
def byStatute : Norm Election TieRule :=
  { source := fbih "čl. 28"
    enacted := 20060907
    scope := fun e => e.statuteInAccord = true
    deontic := .duty fun e r => r = e.statuteRule }

/-- ŽZH čl. 39 st. 1: "Vijeće mjesne zajednice biraju građani … neposrednim i tajnim glasovanjem na način i postupkom utvrđenim odlukom vijeća jedinice lokalne
samouprave." St. 2: "Odlukom iz prethodnog stavka utvrđuje se … način utvrđivanja i proglašenje rezultata izbora, kao i druga pitanja u svezi s izbornim
procesom." -/
def byDecision : Norm Election TieRule :=
  { source := canton "čl. 39 st. 1, 2"
    enacted := 20090311
    scope := fun e => e.councilDecision = true
    deontic := .duty fun e r => r = e.decisionRule }

theorem collide {e : Election} (hs : e.statuteInAccord = true) (hd : e.councilDecision = true) (hne : e.statuteRule ≠ e.decisionRule) :
    Collide byStatute byDecision e :=
  ⟨Norm.applies_of_no_exceptions rfl hs, Norm.applies_of_no_exceptions rfl hd, fun _ ⟨h1, h2⟩ => hne (h1.symm.trans h2)⟩

def witness : Election := { statuteInAccord := true, statuteRule := .lot, councilDecision := true, decisionRule := .secondBallot }

/-- The witness in words: the municipality's statute and the founding act say nothing on a tie. The local community's statute resolves it by lot, the decision of
the municipal council by a second ballot. Two candidates tie for the last seat. The federal law has the statute's rule applied, the cantonal law the decision's. -/
theorem conflict : GenuineConflict byStatute byDecision :=
  ⟨witness, collide rfl rfl (fun h => TieRule.noConfusion h),
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

theorem no_collision_same_rule {e : Election} (h : e.statuteRule = e.decisionRule) : ¬ Collide byStatute byDecision e :=
  fun hc => hc.2.2 e.statuteRule ⟨rfl, h⟩

theorem no_collision_if_not_in_accord {e : Election} (h : e.statuteInAccord = false) : ¬ Collide byStatute byDecision e :=
  fun hc => Bool.false_ne_true (h.symm.trans hc.1.1)


end BihLaw.Findings.Bih1969
