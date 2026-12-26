import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2308, cross-check (MH-2149)

Second formalization, written without reading `BihLaw.Findings.Bih2308` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2149 and the texts in
`corpus/fbih/poslovnik-ustavnog-suda-federacije-bosne-i-hercegovine/` (the rules, 40/10, 18/16) and
`corpus/fbih/zakon-o-postupku-pred-ustavnim-sudom-federacije-bosne-i-hercegovine/` (the law, 6/95, 37/03).

**The texts.**

* Law čl. 18: "Уставни суд одлучује на расправи у свим случајевима, осим кад је овим законом предвиђено да може одлучивати на
  сједници без расправе."
* The cases the law provides for: čl. 26 st. 1 (rejection for want of a procedural condition: "на сједници без расправе одлучује о
  одбацивању захтјева") and, for the appeal on immunity, čl. 49 st. 2 ("може одлучити да на сједницу суда позове странке"), which supposes a
  decision at a session. Čl. 27 regulates how a case is presented at a session without a hearing and names no new case.
* Rules čl. 13 st. 1: "Сједнице Суда одржавају се са јавном расправом и без јавне расправе."; čl. 25 st. 1: "Јавна расправа заказује
  се када је потребно непосредно расправити односно разјаснити питање значајно за доношење одлуке."; st. 2: "О потреби одржавања
  јавне расправе одлучује Суд."; čl. 17 st. 1: "Суд одлучује на сједници Суда, по правилу, на основу писаног реферата."

**Reading.** Under the rules a hearing is held when the Court decides that one is needed; otherwise it decides at a session without one. That
is the permission. Its condition is the Court's own decision under st. 2, a fact of the case, so no open term is assumed.
'Јавна расправа' in the rules is the law's 'расправа': čl. 26 st. 1 of the rules shortens the one to the other. Čl. 12 st. 2 also speaks of a
'нејавна расправа', so one might read čl. 25 as deciding only between a public hearing and one closed to the public (law čl. 20 st. 1);
but its test is the need to clear up a question, not secrecy, and čl. 13 speaks of sessions without a hearing.
`no_conflict_if_closed_hearing` proves that this reading would remove the collision.

Proceedings with a rule of their own in the rules (the Council for vital interests, čl. 49 st. 7; opinions, čl. 50; appeals on immunity, čl. 53)
are left out of the permission.

**Priority.** The rules are a bylaw of the Court made under čl. 5 st. 2 of the law ("Правила поступка која нису утврђена овим законом
прописаће се пословником Уставног суда"; čl. 1 of the rules says the same). They fill what the law leaves open, and no clause
of the law gives way to them. A bylaw against its law: only *lex superior* orders the two, which does not settle them.

The rules are read as amended to 18/16; the later decisions 26/23, 37/24 and 98/25 are not in the corpus (`meta.json`).
-/

namespace BihLaw.Findings.Bih2308CrossCheck

open BihLaw

inductive Proceeding where
  | dispute
  | constitutionalReview
  | localSelfGovernment
  | constitutionalQuestion
  | removalOfPresident
  | vitalInterest
  | immunityAppeal
  | opinion
  deriving DecidableEq, Repr

structure Situation where
  proceeding : Proceeding
  /-- a ground for rejecting the request under law čl. 26 st. 1 exists, and the Court decides on that rejection -/
  rejection : Bool
  /-- the Court has decided under rules čl. 25 st. 2 that a hearing is needed -/
  courtFoundHearingNeeded : Bool
  deriving DecidableEq, Repr

/-- How the Court comes to its decision. -/
inductive Conduct where
  | afterPublicHearing
  /-- a hearing without the public (law čl. 20 st. 1) -/
  | afterClosedHearing
  | sessionWithoutHearing
  deriving DecidableEq, Repr

def rulesSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Poslovnik Ustavnog suda Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 40/10, 18/16"
    article }

def lawSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o postupku pred Ustavnim sudom Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 6/95, 37/03"
    article }

/-- The proceedings to which the general rule of čl. 13 and 25 applies: those without a rule of their own in the rules. -/
def General (p : Proceeding) : Prop :=
  p ≠ .vitalInterest ∧ p ≠ .immunityAppeal ∧ p ≠ .opinion

/-- Rules čl. 25 with čl. 13 st. 1: the Court may decide at a session without a hearing when it has not found one needed. -/
def mayDecideWithout : Norm Situation Conduct :=
  { source := rulesSrc "čl. 25 st. 1 i 2; čl. 13 st. 1"
    scope := fun s => General s.proceeding ∧ s.courtFoundHearingNeeded = false
    deontic := .permission fun _ c => c = .sessionWithoutHearing }

/-- Law čl. 18: a hearing 'у свим случајевима'; its exceptions are the cases for which the law itself provides a session. -/
def mustHear : Norm Situation Conduct :=
  { source := lawSrc "čl. 18"
    scope := fun _ => True
    exceptions :=
      [{ source := lawSrc "čl. 26 st. 1", holds := fun s => s.rejection = true },
       { source := lawSrc "čl. 49 st. 2", holds := fun s => s.proceeding = .immunityAppeal }]
    deontic := .duty fun _ c => c ≠ .sessionWithoutHearing }

/-- An admissible request for the review of a law's constitutionality; the Court finds that nothing needs clearing up at a hearing. -/
def witness : Situation :=
  { proceeding := .constitutionalReview, rejection := false, courtFoundHearingNeeded := false }

theorem unsettled : ¬ Settled mayDecideWithout mustHear ∧ ¬ Settled mustHear mayDecideWithout :=
  unsettled_of_rank_ne (by simp [mayDecideWithout, mustHear, rulesSrc, lawSrc])
    (by simp [mayDecideWithout]) (by simp [mustHear])

/-- **The conflict.** The Court decides on the substance of an admissible request for constitutional review and sees no need for a hearing: the
rules allow a decision at a session without one, the law forbids it, since none of its exceptions covers the case. -/
theorem conflict : GenuineConflict mayDecideWithout mustHear :=
  ⟨witness, ⟨by simp [Norm.applies, mayDecideWithout, General, witness],
    by simp [Norm.applies, mustHear, witness],
    ⟨.sessionWithoutHearing, rfl, fun h => h rfl⟩⟩, unsettled⟩

/-- Control: a rejection under law čl. 26 needs no hearing, so nothing collides. -/
theorem no_conflict_on_rejection (s : Situation) (h : s.rejection = true) :
    ¬ GenuineConflictAt mayDecideWithout mustHear s :=
  not_genuine_of_defeated (Or.inr ⟨_, List.mem_cons_self _ _, h⟩)

/-- The reading not taken: čl. 25 of the rules lets the Court choose only a hearing closed to the public. -/
def mayCloseHearing : Norm Situation Conduct :=
  { mayDecideWithout with deontic := .permission fun _ c => c = .afterClosedHearing }

theorem no_conflict_if_closed_hearing : ¬ GenuineConflict mayCloseHearing mustHear := by
  intro ⟨s, hg⟩
  obtain ⟨c, hc, hn⟩ := hg.1.2.2
  have hc' : c = .afterClosedHearing := hc
  refine hn ?_
  show c ≠ .sessionWithoutHearing
  rw [hc']
  intro h
  cases h

end BihLaw.Findings.Bih2308CrossCheck
