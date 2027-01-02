import BihLaw.Defeasible

/-!
# BIH-3161: abstaining from a vote in the High Judicial and Prosecutorial Council: a right of the member (Poslovnik VSTV čl. 32i st. 1 tač. c) vs forbidden (Zakon o VSTV čl. 14 st. 3)

Formalized in MH-2179.

* Poslovnik čl. 32i st. 1 tač. c (of 35/21): the member has the 'pravo da glasa i da se uzdrži od glasanja o pitanjima iz nadležnosti Vijeća, izuzev ograničenja iz člana 14. stav (4) Zakona'.
* Zakon o VSTV čl. 14 st. 3 (as written by 63/23): 'U postupku glasanja članovi Vijeća ne mogu biti suzdržani.'

**The exception in tač. c.** Today's čl. 14 has three paragraphs. 63/23 čl. 7 wrote st. 3 anew and deleted st. 4, which said: 'Članovi prvostepenih i drugostepenih disciplinskih komisija nemaju pravo biti uzdržani prilikom glasanja o
odlukama koje se odnose na odlučivanje o disciplinskoj odgovornosti.' The rules of procedure are of 2021, so they mean that paragraph. It is kept here as an `Exception`, the reading least favourable to the finding; it does not reach a vote of
the Council itself on an appointment. If the reference is read as one to today's st. 3, nothing collides (`apart_if_reference_to_st3`), but then the right to abstain has no case left in the Council (`no_right_left_if_reference_to_st3`).

**'Uzdržati se od glasanja' and 'biti suzdržan'** are taken as one thing: being present and voting neither for nor against. The reading not taken: tač. c means only staying out of the vote altogether, and st. 3 only the ballot 'suzdržan'. Then
nothing collides (`apart_if_only_staying_out`). Against it: the deleted st. 4 used 'biti uzdržani prilikom glasanja' for the limit to which tač. c refers, so the two texts speak of one abstaining. A recused member does not vote and is not in question.

**Priority.** The rules of procedure are a bylaw adopted under the law (čl. 16 of the law). *Lex superior* names the law as the norm to apply (`law_prevails`) and does not settle the collision (`unsettled_of_rank_ne`).
-/

namespace BihLaw.Findings.Bih3161

open BihLaw

def rules (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Poslovnik Visokog sudskog i tužilačkog vijeća Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 55/13, 96/13, 46/14, 61/14, 78/14, 27/15, 46/15, 93/16, 48/17, 88/17, 41/18, 64/18, 12/21, 26/21, 35/21, 68/21, 1/22, 26/23, 83/23, 9/24, 27/24, 72/24, 79/25, 27/26, 63/26, 66/26",
    article }

def lawOnCouncil (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 25/04, 93/05, 48/07, 15/08, 63/23, 9/24, 50/24", article }

inductive Body where
  | council
  | disciplinaryCommission
  deriving DecidableEq, Repr

/-- A vote in which a member of the Council, not recused, takes part. -/
structure Vote where
  body : Body
  /-- 'o pitanjima iz nadležnosti Vijeća' -/
  withinCompetence : Bool
  /-- the decision is on disciplinary liability -/
  onLiability : Bool
  deriving DecidableEq, Repr

inductive Ballot where
  | yes
  | no
  /-- present, neither for nor against -/
  | abstains
  /-- takes no part in the vote -/
  | staysOut
  deriving DecidableEq, Repr

/-- The limit tač. c names: čl. 14 st. 4 of the law before 63/23 (quoted above). -/
def oldParagraph4 : Exception Vote :=
  { source := rules "čl. 32i st. 1 tač. c ('izuzev ograničenja iz člana 14. stav (4) Zakona')"
    holds := fun v => v.body = .disciplinaryCommission ∧ v.onLiability = true }

/-- Čl. 32i st. 1 tač. c (quoted above). Condition: a matter within the competence of the Council. Allowed: to vote, or to abstain. -/
def mayAbstain : Norm Vote Ballot :=
  { source := rules "čl. 32i st. 1 tač. c"
    scope := fun v => v.withinCompetence = true
    exceptions := [oldParagraph4]
    deontic := .permission fun _ c => c ≠ .staysOut }

/-- Čl. 14 st. 3 (quoted above). Condition: a vote of the Council. Compliant: no abstaining. -/
def noAbstaining : Norm Vote Ballot :=
  { source := lawOnCouncil "čl. 14 st. 3"
    scope := fun v => v.body = .council
    deontic := .duty fun _ c => c ≠ .abstains }

/-- The Council votes at a session on the appointment of a judge. -/
def appointment : Vote := { body := .council, withinCompetence := true, onLiability := false }

theorem right_applies : mayAbstain.applies appointment :=
  ⟨rfl, fun e he => by rw [List.mem_singleton.1 he]; exact fun h => Body.noConfusion h.1⟩

theorem ban_applies : noAbstaining.applies appointment := Norm.applies_of_no_exceptions rfl rfl

/-- Witness: `appointment`. The matter is within the competence of the Council and no disciplinary commission is deciding, so the rules let the member abstain; it is a vote of the Council, so the law forbids it. -/
theorem conflict : GenuineConflict mayAbstain noAbstaining :=
  ⟨appointment, ⟨right_applies, ban_applies, .abstains, fun h => Ballot.noConfusion h, fun h => h rfl⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The law is the norm to apply. -/
theorem law_prevails : Prevails noAbstaining mayAbstain appointment :=
  (superior_beats_posterior (a := noAbstaining) (b := mayAbstain) rfl (by decide) (fun h => h) (fun h => h) ban_applies right_applies).2

/-! ## The readings not taken -/

/-- Tač. c with its reference read as one to today's st. 3. -/
def mayAbstainOutsideSt3 : Norm Vote Ballot :=
  { mayAbstain with exceptions := [{ source := rules "čl. 32i st. 1 tač. c", holds := noAbstaining.scope }] }

theorem no_right_left_if_reference_to_st3 (v : Vote) (h : v.body = .council) : ¬ mayAbstainOutsideSt3.applies v :=
  Norm.not_applies_of_defeated ⟨_, List.mem_singleton.2 rfl, h⟩

theorem apart_if_reference_to_st3 (v : Vote) : ¬ Collide mayAbstainOutsideSt3 noAbstaining v :=
  fun h => no_right_left_if_reference_to_st3 v h.2.1.1 h.1

/-- Tač. c read as a right to vote for or against, or to stay out of the vote. -/
def mayStayOut : Norm Vote Ballot := { mayAbstain with deontic := .permission fun _ c => c ≠ .abstains }

theorem apart_if_only_staying_out (v : Vote) : ¬ Collide mayStayOut noAbstaining v :=
  fun ⟨_, _, _, h, hn⟩ => hn h

end BihLaw.Findings.Bih3161
