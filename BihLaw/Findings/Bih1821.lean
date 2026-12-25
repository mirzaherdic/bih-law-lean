import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Temporal

/-!
# BIH-1821 (rejected): who decides whether an act of the Assembly of Hercegovačko-neretvanski kanton concerns a vital interest: the highest court of the canton (Ustav HNK čl. 37 st. 4, 5) vs the Constitutional Court of the Federation (Ustav Federacije BiH čl. V.7b st. 2)

Formalized in MH-1330.

Ustav Hercegovačko-neretvanskog kantona, čl. 37:
* st. 1 to 3 are not applied since 18. 7. 2018 (Constitutional Court of the Federation, U-48/17, 56/18). They had the special majority
  (st. 1), who may ask for it (st. 2: 'Primjena odredbe iz stava 1. ovog člana može se zahtijevati …') and the joint commission (st. 3: 'Ukoliko je
  većina preostalih poslanika protiv primjene odredbe iz stava 1. ovog člana osnovaće se zajednička komisija bošnjačkih i hrvatskih
  poslanika radi razrješenja tog pitanja.').
* st. 4: 'Ako komisija nije u mogućnosti to pitanje razriješiti u roku od sedam dana od pozivanja na odredbu iz stava 1. ovog člana, pitanje će
  po hitnom postupku riješiti najviši sud Kantona, ukoliko je to pitanje u isključivoj nadležnosti Kantona.'
* st. 5: 'Ako to pitanje nije u isključivoj nadležnosti Kantona, odluku donosi najviši sud Kantona uz mogućnost žalbe Ustavnom sudu
  Federacije.'

Ustav Federacije Bosne i Hercegovine, čl. V.7b:
* st. 1: 'U slučaju da dvotrećinska većina jednog od klubova konstitutivnih naroda u skupštini kantona odluči da se neki zakon, propis ili akt
  odnosi na vitalni nacionalni interes, … potrebna je većina glasova unutar svakog kluba konstitutivnih naroda …'
* st. 2: 'Ako se većina iz stava 1. ovog člana ne može postići, pitanje se prosljeđuje Ustavnom sudu Federacije Bosne i Hercegovine koji
  donosi konačnu odluku o tome da li se dati zakon, propis ili akt odnosi na vitalni interes konstitutivnog naroda.'

Modelling choices.
* Situation: a disputed act on some day, whether the rule of čl. 37 st. 1 was invoked and the commission of st. 3 left the question
  open, and whether a club declared a vital interest under čl. V.7b and the majorities failed. Conduct: who gives the final answer.
* **What st. 4 and 5 hang on.** Both take up 'to pitanje', the question before the commission of st. 3, a number of days after 'pozivanje na
  odredbu iz stava 1. ovog člana'. An invocation of st. 1 has effect only while st. 1 is applied. Since 18. 7. 2018 it is not, and no commission can be
  formed, so st. 4 and 5 have no case (`no_collision_today`). Acts disputed before that day did collide (`collided_before`).
* **The judgment points the same way.** U-48/17 found st. 4, 5 and 6 in conformity, as norms 'neutralnog karaktera', in a
  case whose request named čl. V.7b. Read as sending today's disputes to the cantonal court they would contradict čl. V.7b st. 2.
  That other reading, any invocation of a vital interest with or without a commission, is `detached`; on it they collide
  (`collides_if_detached`). It replaces the words of st. 4 and goes against the finding of conformity, so it is not taken.
* St. 5 differs from st. 4 by an appeal; both are encoded by the court that takes the question first.
-/

namespace BihLaw.Findings.Bih1821

/-- An act of the Assembly disputed over a vital interest. -/
structure Dispute where
  /-- The day the vital interest is invoked. -/
  day : Date
  /-- Deputies ask for the majority of čl. 37 st. 1 (st. 2) and the commission of st. 3 has not settled it in seven days. -/
  commissionFailed : Bool
  /-- Two thirds of a club declare a vital interest (čl. V.7b st. 1) and the majority in every club is not reached. -/
  clubMajoritiesFailed : Bool
  deriving DecidableEq

/-- Who takes the question. -/
inductive Decider where
  | cantonalCourt
  | federalConstitutionalCourt
  deriving Repr, DecidableEq

/-- A provision of the canton's Constitution. -/
def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .constitution,
    act := "Ustav Hercegovačko-neretvanskog kantona",
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 2/98, 3/98, 4/00, 7/04",
    article }

/-- A provision of the Constitution of the Federation. -/
def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution,
    act := "Ustav Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08",
    article }

/-- The first day on which čl. 37 st. 1 to 3 are not applied. -/
def struckOn : Date := ⟨2018, 7, 18⟩

/-- The end of čl. 37 st. 1 to 3 (the Court's ruling of 19. 11. 2019 on carrying out U-48/17). -/
def st1Ends : Ends Dispute :=
  .known struckOn (.text "rješenje of 19. 11. 2019, U-48/17"
    "jer se navedene neustavne odredbe pomenutih kantonalnih ustava ne primjenjuju od 18.07.2018. godine")

/-- Ustav HNK čl. 37 st. 4, 5 (quoted above). Conditions encoded: st. 1 was invoked on a day it is applied, and the commission of st. 3 did
not settle the question. Compliant: the highest court of the canton takes it. -/
def cantonalCourtDecides : Norm Dispute Decider :=
  { source := cantonal "čl. 37 st. 4"
    scope := fun d => d.commissionFailed = true ∧ st1Ends.Before d d.day
    deontic := .duty fun _ x => x = .cantonalCourt }

/-- Ustav FBiH čl. V.7b st. 2 with st. 1 (quoted above). Condition encoded: a club invoked its vital interest and the majorities failed.
Compliant: the question goes to the Constitutional Court of the Federation. -/
def constitutionalCourtDecides : Norm Dispute Decider :=
  { source := federal "čl. V.7b st. 2"
    scope := fun d => d.clubMajoritiesFailed = true
    outranks := fun src => (∃ n, src.jurisdiction = .canton n) ∧ src.rank = .constitution
    deontic := .duty fun _ x => x = .federalConstitutionalCourt }

/-- From 18. 7. 2018 čl. 37 st. 4, 5 govern no dispute. -/
theorem no_case_today (d : Dispute) (h : struckOn ≤ d.day) : ¬ cantonalCourtDecides.applies d := by
  intro ⟨⟨_, hb⟩, _⟩
  exact Nat.lt_irrefl _ (Nat.lt_of_lt_of_le (hb : d.day.key < struckOn.key) h)

/-- The candidate's pair does not collide in any dispute from 18. 7. 2018 on. -/
theorem no_collision_today (d : Dispute) (h : struckOn ≤ d.day) :
    ¬ GenuineConflictAt cantonalCourtDecides constitutionalCourtDecides d :=
  fun hg => no_case_today d h hg.1.1

theorem unsettled : ¬ Settled cantonalCourtDecides constitutionalCourtDecides ∧
    ¬ Settled constitutionalCourtDecides cantonalCourtDecides :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- Control: before that day the two did collide, so it is the end of st. 1 to 3 that removes the pair. -/
theorem collided_before :
    GenuineConflictAt cantonalCourtDecides constitutionalCourtDecides ⟨⟨2017, 3, 1⟩, true, true⟩ :=
  ⟨⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by show Date.key _ < Date.key _; decide⟩, Norm.applies_of_no_exceptions rfl rfl,
    fun _ ⟨ha, hb⟩ => Decider.noConfusion (ha.symm.trans hb)⟩, unsettled⟩

/-- Čl. 37 st. 4, 5 read, against their words, as reaching every dispute whose club majorities failed. -/
def detached : Norm Dispute Decider :=
  { cantonalCourtDecides with scope := fun d => d.clubMajoritiesFailed = true }

/-- On the reading not taken the two collide today. -/
theorem collides_if_detached (d : Dispute) (h : d.clubMajoritiesFailed = true) : Collide detached constitutionalCourtDecides d :=
  ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl h,
    fun _ ⟨ha, hb⟩ => Decider.noConfusion (ha.symm.trans hb)⟩

end BihLaw.Findings.Bih1821
