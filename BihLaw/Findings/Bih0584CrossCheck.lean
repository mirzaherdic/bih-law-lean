import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects

/-!
# BIH-0584, cross-check (MH-654)

Second formalization, written without reading `BihLaw.Findings.Bih0584` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim in MH-654 and the text in
`corpus/fbih/pravilnik-o-polaganju-strucnih-ispita-iz-oblasti-arhitekture-gradjevinarstva-elektrotehnike-masinstva-i-saobracaja-9-06/`
(the original 9/06 with the amendments 6/08, 4/10, 42/11, 65/11 and 14/17 applied by the project; no official
consolidated text exists, see its `meta.json`).

**The text** (Pravilnik o polaganju stručnih ispita iz oblasti arhitekture, građevinarstva, elektrotehnike,
mašinstva i saobraćaja, Službene novine Federacije BiH 9/06, 6/08, 4/10, 42/11, 65/11, 14/17), čl. 23, as 42/11
čl. 1 leaves it (42/11 inserts a new paragraph after st. 1 and renumbers nothing):

* st. 1: "Započeti ispit može se odložiti ako je kandidat zbog bolesti ili drugog opravdanog razloga bio
  spriječen da pristupi usmenom dijelu ispita."
* st. 2 (inserted by 42/11): "Kandidat prije zakazanog termina za polaganje stručnog ispita podnosi zahtjev za
  odlaganje ispita uz navođenje razloga i prilaganje dokaza o razlozima."
* st. 3: "Komisija odlučuje o odlaganju ispita."
* st. 4: "Polaganje odloženog ispita se nastavlja najkasnije u narednom ispitnom roku."
* st. 5: "Ako kandidat ne pristupi polaganju odloženog ispita u roku određenom u stavu 3. ovog člana, smatra se
  da ispit nije položio."

**The rule.** st. 5's conditions, joined: (1) the candidate's exam was postponed ("odloženi ispit": a started
exam, st. 1, postponed by the Commission's decision, st. 3); (2) the candidate does not appear for it "u roku
određenom u stavu 3.", within the period that st. 3 fixes. Its effect: the exam is deemed failed.

The situation type records whether the exam was postponed and, for each period the article fixes, whether the
candidate appeared within it. The periods the article fixes are given by `Para.period`: only st. 4 fixes one
("najkasnije u narednom ispitnom roku", `Period.nextExamTerm`); st. 1 sets the ground for postponing, st. 2 the
request, st. 3 who decides, st. 5 the consequence, none a period. So no period is "određen u stavu 3.", and
condition (2), which needs a period st. 3 fixes that the candidate let pass, holds in no situation (`defect`).

**Readings.**

* *'u roku određenom u stavu 3.' is the period the paragraph numbered 3 fixes*, the words as they stand after
  42/11. The pointer was right in 9/06, where st. 3 was today's st. 4; 42/11 inserted the request as st. 2 and
  did not renumber, so st. 3 is now the paragraph on who decides. The defect rests on the text as amended.
* *The pointer read as to the period paragraph* (st. 4, what the drafters plainly meant): the rule is live
  (`repaired_live`). That is a correction of the text, not a reading of it.
* *'rok određen u stavu 3.' as a period the Commission fixes in its decision under st. 3*: st. 3 gives the
  Commission a decision on whether to postpone ("odlučuje o odlaganju"), not a power to set a period, and the
  period is set by the rulebook itself in st. 4; nothing in čl. 23 or elsewhere in the rulebook lets the decision
  fix a deadline. Not taken.
* *Time.* The rulebook was in force with this text from 42/11 (published 13. 7. 2011) until it was
  repealed by the Pravilnik 41/18 (čl. 30), in force 31. 5. 2018. The successor's čl. 22 has the paragraphs in
  the order st. 2 "Komisija odlučuje …", st. 3 the period, st. 4 "u roku određenom u stavu 3.", st. 5 the
  request, so there the pointer is right; this finding concerns the repealed text only.
-/

namespace BihLaw.Findings.Bih0584CrossCheck

open BihLaw

/-- The periods čl. 23 fixes. -/
inductive Period where
  /-- st. 4: "najkasnije u narednom ispitnom roku" -/
  | nextExamTerm
  deriving DecidableEq, Repr

/-- The paragraphs of čl. 23 as 42/11 leaves them. -/
inductive Para where
  | st1 | st2 | st3 | st4 | st5
  deriving DecidableEq, Repr

/-- The period each paragraph fixes, if any. Only st. 4 fixes one; st. 3 ("Komisija odlučuje o odlaganju
ispita.") names the body that decides and no period. -/
def Para.period : Para → Option Period
  | .st4 => some .nextExamTerm
  | _ => none

/-- A candidate in the procedure of čl. 23. -/
structure Situation where
  /-- "odloženi ispit": a started exam (st. 1) postponed by the Commission's decision (st. 3) -/
  postponed : Bool
  /-- for each period the article fixes, whether the candidate appeared for the postponed exam within it -/
  appearedWithin : Period → Bool

/-- What the rule decides: whether the exam is deemed not passed. -/
structure Outcome where
  deemedFailed : Bool

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o polaganju stručnih ispita iz oblasti arhitekture, građevinarstva, elektrotehnike, mašinstva i saobraćaja",
    gazette := "Službene novine Federacije BiH 9/06, 6/08, 4/10, 42/11, 65/11, 14/17", article }

/-- The candidate does not appear for the postponed exam within the period paragraph `p` fixes: there is such a
period and the candidate let it pass. -/
def missedPeriodOf (p : Para) (s : Situation) : Prop :=
  ∃ q, p.period = some q ∧ s.appearedWithin q = false

/-- čl. 23 st. 5: "Ako kandidat ne pristupi polaganju odloženog ispita u roku određenom u stavu 3. ovog člana,
smatra se da ispit nije položio." Conditions: the exam was postponed ("odloženog ispita"), and the candidate did
not appear within the period "određenom u stavu 3.". Effect: deemed not passed. -/
def deemedFailedSt5 : Norm Situation Outcome :=
  { source := src "čl. 23 st. 5"
    scope := fun s => s.postponed = true ∧ missedPeriodOf .st3 s
    deontic := .duty fun _ o => o.deemedFailed = true }

/-- st. 3 fixes no period, so no candidate ever misses "the period fixed in st. 3". -/
theorem not_missedPeriodOf_st3 (s : Situation) : ¬ missedPeriodOf .st3 s := by
  rintro ⟨q, hq, _⟩
  cases hq

/-- Paragraph 3 of čl. 23 fixes no period (it says who decides on the postponement), so the condition "ne
pristupi … u roku određenom u stavu 3." holds in no situation, and the deemed failure of st. 5 never follows. -/
theorem defect : DeadRule deemedFailedSt5 :=
  deadRule_of_formal (P := missedPeriodOf .st3) (fun _ h => h.2) not_missedPeriodOf_st3

/-- Control: with the pointer read as to the paragraph that fixes the period (st. 4, the 9/06 st. 3), the rule
is live, e.g. for a candidate whose exam was postponed and who did not appear by the next exam term. -/
def deemedFailedRepaired : Norm Situation Outcome :=
  { deemedFailedSt5 with scope := fun s => s.postponed = true ∧ missedPeriodOf .st4 s }

theorem repaired_live : ¬ DeadRule deemedFailedRepaired :=
  not_deadRule_of_scope (s := ⟨true, fun _ => false⟩) ⟨rfl, ⟨.nextExamTerm, rfl, rfl⟩⟩

end BihLaw.Findings.Bih0584CrossCheck
