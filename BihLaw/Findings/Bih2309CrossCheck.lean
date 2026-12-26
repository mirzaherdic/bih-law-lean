import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2309, cross-check (MH-2149)

Second formalization, written without reading `BihLaw.Findings.Bih2309` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2149 and the texts in
`corpus/fbih/poslovnik-ustavnog-suda-federacije-bosne-i-hercegovine/` (the rules, 40/10, 18/16) and
`corpus/fbih/zakon-o-postupku-pred-ustavnim-sudom-federacije-bosne-i-hercegovine/` (the law, 6/95, 37/03).

**The texts.**

* Law čl. 28 st. 2: "Приликом одлучивања сједници присуствују само судије и записничар."
* Rules čl. 14: "Сједници Суда присуствује секретар Суда и савјетници Суда који су радили на предметима, а према потреби и
  други стручни радници које одреди секретар Суда."
* Rules čl. 19 st. 1: "Послије завршеног расправљања, Суд приступа гласању и доноси одлуку." The vote is part of the session.
* Rules čl. 36 st. 5, for the session on deliberation and voting after a public hearing: "присуствују судије које су учествовале у расправи и
  записничар"; st. 6: the adviser in charge of the case is the record keeper there.

**Reading.** Čl. 14 speaks of the session, and names no moment at which the secretary and the advisers leave; the vote and the decision are
taken at it (čl. 19). The rules know how to say otherwise: čl. 36 st. 5 closes the session after a hearing to all but the judges and the
record keeper, and čl. 23 st. 2 has the minutes of the ordinary session, results of the vote included, name 'други[х] лица присутних на
сједници', which čl. 36 st. 8 leaves out. So čl. 14 covers the deciding part, čl. 36 st. 5 apart (an exception below). If the
secretary and the advisers had to attend only the discussion and leave for the vote, both articles could be honoured:
`no_conflict_if_they_leave`.

The record keeper may be one of the persons čl. 14 names, but there is one ('записничар'), and čl. 14 names at least two when an adviser worked on
the case. The conduct therefore says who is present and who of them keeps the record, and the conflict holds whoever that is. (Čl. 24 st. 2 has
the secretary and the record keeper sign the minutes side by side, so they are two persons.)

**Priority.** The rules are a bylaw of the Court made under čl. 5 st. 2 of the law ("Правила поступка која нису утврђена овим законом
прописаће се пословником Уставног суда"; čl. 1 of the rules says the same). They fill what the law leaves open, and no clause
of the law gives way to them. A bylaw against its law: only *lex superior* orders the two, which does not settle them.

The rules are read as amended to 18/16; the later decisions 26/23, 37/24 and 98/25 are not in the corpus (`meta.json`).
-/

namespace BihLaw.Findings.Bih2309CrossCheck

open BihLaw

/-- The part of the session. -/
inductive Phase where
  | discussion
  /-- voting and deciding (law čl. 28 st. 2 'приликом одлучивања', rules čl. 19 st. 1) -/
  | deciding
  deriving DecidableEq, Repr

structure Situation where
  phase : Phase
  /-- the session on deliberation and voting after a public hearing (rules čl. 36) -/
  afterPublicHearing : Bool
  /-- an adviser of the Court worked on the case -/
  adviserWorkedOnCase : Bool
  deriving DecidableEq, Repr

/-- Persons at the Court, by office. -/
inductive Person where
  | judge
  | secretary
  | adviser
  /-- another employee of the Court -/
  | clerk
  deriving DecidableEq, Repr

/-- Who is present in that part of the session, and who keeps the record. -/
structure Attendance where
  present : Person → Prop
  recordKeeper : Person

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

/-- Rules čl. 14: the secretary, and the advisers who worked on the cases, attend the session of the Court; čl. 36 st. 5 takes out the session on
deliberation and voting after a hearing. -/
def staffAttend : Norm Situation Attendance :=
  { source := rulesSrc "čl. 14; čl. 19 st. 1"
    scope := fun _ => True
    exceptions := [{ source := rulesSrc "čl. 36 st. 5", holds := fun s => s.afterPublicHearing = true }]
    deontic := .duty fun s c => c.present .secretary ∧ (s.adviserWorkedOnCase = true → c.present .adviser) }

/-- Law čl. 28 st. 2: when the Court decides, only the judges and the record keeper attend. -/
def onlyJudges : Norm Situation Attendance :=
  { source := lawSrc "čl. 28 st. 2"
    scope := fun s => s.phase = .deciding
    deontic := .duty fun _ c => ∀ p, c.present p → p = .judge ∨ p = c.recordKeeper }

/-- The vote at a session without a hearing, on a case an adviser worked on. -/
def witness : Situation :=
  { phase := .deciding, afterPublicHearing := false, adviserWorkedOnCase := true }

theorem unsettled : ¬ Settled staffAttend onlyJudges ∧ ¬ Settled onlyJudges staffAttend :=
  unsettled_of_rank_ne (by simp [staffAttend, onlyJudges, rulesSrc, lawSrc])
    (by simp [staffAttend]) (by simp [onlyJudges])

/-- Two persons besides the judges cannot both be the one record keeper. -/
theorem clash : Deontic.Clash staffAttend.deontic onlyJudges.deontic witness := by
  intro c ⟨h, h'⟩
  have hs := h' .secretary h.1
  have ha := h' .adviser (h.2 rfl)
  rcases hs with hs | hs
  · cases hs
  · rcases ha with ha | ha
    · cases ha
    · rw [← hs] at ha
      cases ha

/-- **The conflict.** The Court votes at a session without a hearing on a case an adviser worked on: under the rules the secretary and that
adviser attend, under the law nobody but the judges and one record keeper may. -/
theorem conflict : GenuineConflict staffAttend onlyJudges :=
  ⟨witness, ⟨by simp [Norm.applies, staffAttend, witness], by simp [Norm.applies, onlyJudges, witness], clash⟩, unsettled⟩

/-- Control: after a public hearing čl. 36 st. 5 of the rules agrees with the law. -/
theorem no_conflict_after_hearing (s : Situation) (h : s.afterPublicHearing = true) :
    ¬ GenuineConflictAt staffAttend onlyJudges s :=
  not_genuine_of_defeated (Or.inl ⟨_, List.mem_singleton.mpr rfl, h⟩)

/-- The reading not taken: the secretary and the advisers attend the discussion only. -/
def staffAttendDiscussion : Norm Situation Attendance :=
  { staffAttend with scope := fun s => s.phase = .discussion }

theorem no_conflict_if_they_leave : ¬ GenuineConflict staffAttendDiscussion onlyJudges := by
  intro ⟨s, hg⟩
  have h1 : s.phase = .discussion := hg.1.1.1
  have h2 : s.phase = .deciding := hg.1.2.1.1
  rw [h1] at h2
  cases h2

/-! ## Added after the comparison with the first module

The law says who attends 'сједници' when the Court decides. If that means the session at which it decides, not only the moment of the vote, then even
attendance at the discussion alone breaks it. So the two articles are reconciled only if both are read narrowly.
-/

/-- Law čl. 28 st. 2 read as a rule for the whole session at which the Court decides. -/
def onlyJudgesAllSession : Norm Situation Attendance :=
  { onlyJudges with scope := fun _ => True }

/-- The discussion at the same session. -/
def discussionWitness : Situation := { witness with phase := .discussion }

/-- The conflict where čl. 14 covers the discussion only and čl. 28 st. 2 the whole session. -/
theorem conflict_in_discussion_if_law_covers_session : GenuineConflict staffAttendDiscussion onlyJudgesAllSession :=
  ⟨discussionWitness, ⟨by simp [Norm.applies, staffAttendDiscussion, staffAttend, discussionWitness, witness],
    by simp [Norm.applies, onlyJudgesAllSession, onlyJudges], clash⟩,
    unsettled_of_rank_ne (by simp [staffAttendDiscussion, staffAttend, onlyJudgesAllSession, onlyJudges, rulesSrc, lawSrc])
      (by simp [staffAttendDiscussion, staffAttend]) (by simp [onlyJudgesAllSession, onlyJudges])⟩

end BihLaw.Findings.Bih2309CrossCheck
