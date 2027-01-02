import BihLaw.Defeasible

/-!
# BIH-3185: votes split when the Council elects its vice-presidents: another round by secret ballot (Poslovnik VSTV čl. 11 st. 8, 10, čl. 10 st. 14) vs a vote by roll call in which the president's vote decides (Zakon o VSTV čl. 14 st. 2)

Formalized in MH-2197.

* Poslovnik čl. 11 st. 10: 'U slučaju podijeljenog broja glasova ili nepostizanja potrebne većine u postupku izbora potpredsjednika Vijeća, primjenjuju se odredbe člana 10. Poslovnika koje regulišu postupak izbora predsjednika
  Vijeća.' Čl. 10 st. 14: 'Ukoliko u drugom krugu glasanja nijedan kandidat ne osvoji potrebnu većinu glasova, provodi se treći krug glasanja između istih kandidata.' Čl. 11 st. 8: 'Izbor dva potpredsjednika vrši se tajnim glasanjem'.
* Zakon o VSTV čl. 14 st. 2: 'U pitanjima o kojima su glasovi podijeljeni, obavlja se glasanje prozivanjem članova, a glas predsjednika ili potpredsjednika je odlučujući.'

**The reach of čl. 14 st. 2.** Read as written: every question on which the Council votes, an election included. The sentence names no exception, and the rules of procedure use the same words for an election ('podijeljenog broja glasova').
Čl. 11 st. 2 of the law ('biraju se prostom većinom glasova članova koji su prisutni i glasaju') says which majority elects, not what follows when the votes are split. This is an inference. The reading not taken, where čl. 11 st. 2 is the
whole rule on these elections, is written as an exception and leaves no collision (`apart_if_election_rule_complete`).

**'Podijeljeni'** is read narrowly, as equally split: only then does one vote decide. A mere lack of a majority is not a case of the law here.

**President in office.** The law's rule needs someone with the deciding vote. The vice-presidents are elected after the president (čl. 11 st. 1 of the rules), so there is one. The election of the president is not part of the finding.

**Priority.** The rules of procedure are a bylaw adopted under the law (čl. 16, 35 and 62 of the law). *Lex superior* names the law as the norm to apply (`law_prevails`) and does not settle the collision
(`unsettled_of_rank_ne`). Neither article gives way to the other.
-/

namespace BihLaw.Findings.Bih3185

open BihLaw

def rules (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Poslovnik Visokog sudskog i tužilačkog vijeća Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 55/13, 96/13, 46/14, 61/14, 78/14, 27/15, 46/15, 93/16, 48/17, 88/17, 41/18, 64/18, 12/21, 26/21, 35/21, 68/21, 1/22, 26/23, 83/23, 9/24, 27/24, 72/24, 79/25, 27/26, 63/26, 66/26",
    article }

def lawOnCouncil (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 25/04, 93/05, 48/07, 15/08, 63/23, 9/24, 50/24", article }

/-- A vote of the Council between two candidates for one post, or for and against a proposal. -/
structure Vote where
  /-- the post is that of a vice-president -/
  electsVicePresident : Bool
  /-- a president of the Council is in office and votes -/
  presidentInOffice : Bool
  /-- number of the round that has just ended -/
  round : Nat
  votesFirst : Nat
  votesSecond : Nat
  deriving DecidableEq, Repr

/-- Votes of the members present and voting. -/
def Vote.cast (v : Vote) : Nat := v.votesFirst + v.votesSecond

/-- How the Council votes next on the same question. -/
inductive NextVote where
  | secretBallot
  | rollCall
  deriving DecidableEq, Repr

/-- Čl. 11 st. 8, 10 with čl. 10 st. 14 (quoted above). Conditions: election of a vice-president; the second round has ended; neither candidate has a majority of the votes cast. Compliant: a third round, by secret ballot. -/
def thirdRound : Norm Vote NextVote :=
  { source := rules "čl. 11 st. 8, 10; čl. 10 st. 14"
    scope := fun v => v.electsVicePresident = true ∧ v.round = 2 ∧ 2 * v.votesFirst ≤ v.cast ∧ 2 * v.votesSecond ≤ v.cast
    deontic := .duty fun _ c => c = .secretBallot }

/-- Čl. 14 st. 2, second sentence (quoted above). Conditions: the votes are equally split; someone is in office whose vote decides. Compliant: a vote by roll call. -/
def rollCallVote : Norm Vote NextVote :=
  { source := lawOnCouncil "čl. 14 st. 2"
    scope := fun v => v.votesFirst = v.votesSecond ∧ v.presidentInOffice = true
    deontic := .duty fun _ c => c = .rollCall }

/-- Fourteen members vote in the second round; each of the two candidates for the second post has seven votes. -/
def sevenSeven : Vote := { electsVicePresident := true, presidentInOffice := true, round := 2, votesFirst := 7, votesSecond := 7 }

theorem thirdRound_applies : thirdRound.applies sevenSeven := Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide, by decide⟩
theorem rollCall_applies : rollCallVote.applies sevenSeven := Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩

/-- Witness: `sevenSeven`. The rules of procedure order a third round by secret ballot, the law a vote by roll call in which the president's vote decides. One vote cannot be both. -/
theorem conflict : GenuineConflict thirdRound rollCallVote :=
  ⟨sevenSeven, ⟨thirdRound_applies, rollCall_applies, fun _ ⟨h1, h2⟩ => NextVote.noConfusion (h1.symm.trans h2)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The law is the norm to apply. -/
theorem law_prevails : Prevails rollCallVote thirdRound sevenSeven :=
  (superior_beats_posterior (a := rollCallVote) (b := thirdRound) rfl (by decide) (fun h => h) (fun h => h) rollCall_applies thirdRound_applies).2

/-- The law on the reading not taken: čl. 11 st. 2 is the whole rule on the election of a vice-president. -/
def rollCallOutsideElections : Norm Vote NextVote :=
  { rollCallVote with exceptions := [⟨lawOnCouncil "čl. 11 st. 2", fun v => v.electsVicePresident = true⟩] }

/-- Control: on that reading nothing collides. -/
theorem apart_if_election_rule_complete (v : Vote) : ¬ Collide thirdRound rollCallOutsideElections v :=
  fun ⟨h1, h2, _⟩ => h2.2 _ (List.mem_singleton.mpr rfl) h1.1.1

/-- Control: where the votes are not equally split, nothing collides. -/
theorem apart_if_not_split (v : Vote) (h : v.votesFirst ≠ v.votesSecond) : ¬ Collide thirdRound rollCallVote v :=
  fun hc => h hc.2.1.1.1

end BihLaw.Findings.Bih3185
