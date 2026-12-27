import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3936, cross-check (MH-2638)

Second formalization, written without reading `BihLaw.Findings.Bih3936` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the text in `corpus/`.

**Law.** Zakon o izvršenju krivičnih i prekršajnih sankcija Republike Srpske (Službeni glasnik Republike Srpske 63/18,
55/23, 29/26), čl. 142:

* st. 1 tač. 1: "Nakon izdržane jedne polovine pravosnažno izrečene kazne zatvora, pogodnosti koje se koriste van
  kruga Ustanove mogu se odobravati zatvorenicima: 1) koji su osuđeni na kaznu zatvora u trajanju od deset i više
  godina, bez obzira na vrstu krivičnog djela";
* st. 2: "Nakon izdržane jedne trećine pravosnažno izrečene kazne zatvora, osim lica iz stava 1. t. 2) i 3) ovog
  člana, mogu se odobriti pogodnosti koje se koriste van kruga Ustanove licima koja su osuđena na kaznu zatvora u
  trajanju od pet do deset godina."

*Readings.*

* "Od deset i više" includes ten years by its words. "Od pet do deset" includes both ends: nothing excludes ten, and
  st. 2 takes out the persons of st. 1 tač. 2 and 3 but not those of tač. 1. `no_collision_if_ten_excluded` and
  `no_collision_if_point_1_excepted` show what the other readings do.
* "Nakon izdržane jedne polovine … mogu se odobravati" sets a time before which the benefit may not be granted; st. 5
  calls these rules "kriterijumi". An inference; `no_collision_if_bare_permission` is the other reading.

*Other provisions.* Čl. 140 st. 5 to 10, čl. 203 st. 4 and čl. 219 st. 2 bar benefits outside the prison for some
prisoners: exceptions of the permission. St. 5 frees the extraordinary leave from these limits. St. 10 measures the
part served against the rest of a sentence cut by an amnesty: `basisMonths`. St. 4 (an opinion of the police and the
social work centre) is a step before a grant to a person of st. 1; it moves no date. Čl. 143 asks for a risk
assessment; the director still decides, so the permission is a power, not a right to the benefit.
-/

namespace BihLaw.Findings.Bih3936CrossCheck

open BihLaw

/-- A prisoner in an institution of Republika Srpska serving a sentence of imprisonment (čl. 2). -/
structure Situation where
  /-- the sentence pronounced, in months -/
  sentenceMonths : Nat
  /-- what the part served is measured against, in months: the sentence, or what an amnesty left of it (st. 10) -/
  basisMonths : Nat
  /-- the part of it served, in months -/
  servedMonths : Nat
  /-- convicted of an offence listed in čl. 142 st. 1 tač. 2 -/
  listedOffence : Bool
  /-- recidivist, alcoholic or drug addict (čl. 142 st. 1 tač. 3) -/
  recidivistOrAddict : Bool
  /-- the director has found the behaviour, work and part in the programme to deserve a benefit (čl. 140 st. 1 and 4);
  the finding as an event, not a claim about when behaviour is good -/
  foundDeserving : Bool
  /-- the judgment is final (čl. 140 st. 5) -/
  finalJudgment : Bool
  /-- other criminal proceedings are running against the prisoner (čl. 140 st. 6) -/
  otherProceedings : Bool
  /-- a foreigner, stateless person or dual citizen barred for want of a treaty (čl. 140 st. 7), or a person deprived
  of citizenship or dangerous to security (čl. 140 st. 8) -/
  statusBan : Bool
  /-- the imprisonment replaces a fine (čl. 140 st. 9, čl. 203 st. 4, čl. 219 st. 2) -/
  replacesFine : Bool
  /-- sentenced to life imprisonment (čl. 140 st. 10) -/
  life : Bool
  deriving Repr, DecidableEq

/-- What the director does. -/
structure Conduct where
  /-- grants a benefit used outside the institution (čl. 141) -/
  grants : Bool
  /-- the benefit is the extraordinary leave of čl. 141 st. 1 tač. 4 -/
  extraordinary : Bool
  deriving Repr, DecidableEq

def zakon (article : String) : Source :=
  { jurisdiction := .rs, rank := .law,
    act := "Zakon o izvršenju krivičnih i prekršajnih sankcija Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 63/18, 55/23, 29/26", article }

/-- Čl. 140 st. 5: under a judgment not yet final "ne mogu se odobravati pogodnosti koje se koriste van Ustanove". -/
def notFinal : Exception Situation :=
  { source := zakon "čl. 140 st. 5", holds := fun s => s.finalJudgment = false }

/-- Čl. 140 st. 6: none while other criminal proceedings run. -/
def proceedings : Exception Situation :=
  { source := zakon "čl. 140 st. 6", holds := fun s => s.otherProceedings = true }

/-- Čl. 140 st. 7 and 8: none for the persons named there. -/
def status : Exception Situation := { source := zakon "čl. 140 st. 7", holds := fun s => s.statusBan = true }

/-- Čl. 140 st. 9: none where the imprisonment replaces a fine. -/
def fine : Exception Situation := { source := zakon "čl. 140 st. 9", holds := fun s => s.replacesFine = true }

/-- Čl. 140 st. 10: none under life imprisonment. -/
def lifeSentence : Exception Situation := { source := zakon "čl. 140 st. 10", holds := fun s => s.life = true }

/-- A grant of a benefit outside the institution, other than the extraordinary leave st. 5 exempts, waits until half
is served. -/
def NotBeforeHalf (s : Situation) (c : Conduct) : Prop :=
  c.grants = true → c.extraordinary = false → s.basisMonths ≤ 2 * s.servedMonths

/-- Čl. 142 st. 1 tač. 1: "osuđeni na kaznu zatvora u trajanju od deset i više godina, bez obzira na vrstu krivičnog
djela": "Nakon izdržane jedne polovine". St. 5 is in the conduct (`NotBeforeHalf`). -/
def afterHalf : Norm Situation Conduct :=
  { source := zakon "čl. 142 st. 1 tač. 1",
    scope := fun s => 120 ≤ s.sentenceMonths,
    deontic := .duty NotBeforeHalf }

/-- Čl. 142 st. 2: "u trajanju od pet do deset godina", "osim lica iz stava 1. t. 2) i 3)": "Nakon izdržane jedne
trećine"; with čl. 140 st. 1 ("za dobro ponašanje i zalaganje na radu kao i aktivno učešće …"). A person of tač. 2 is
one sentenced to at most ten years for a listed offence, which the band already gives. -/
def afterThird : Norm Situation Conduct :=
  { source := zakon "čl. 142 st. 2",
    scope := fun s => 60 ≤ s.sentenceMonths ∧ s.sentenceMonths ≤ 120 ∧ s.listedOffence = false ∧
      s.recidivistOrAddict = false ∧ s.basisMonths ≤ 3 * s.servedMonths ∧ s.foundDeserving = true,
    exceptions := [notFinal, proceedings, status, fine, lifeSentence],
    deontic := .permission fun _ c => c.grants = true }

/-- Ten years, four of them served; first conviction, no listed offence, addiction, amnesty or bar. -/
def witness : Situation :=
  { sentenceMonths := 120, basisMonths := 120, servedMonths := 48, listedOffence := false,
    recidivistOrAddict := false, foundDeserving := true, finalJudgment := true, otherProceedings := false,
    statusBan := false, replacesFine := false, life := false }

theorem afterThird_applies : afterThird.applies witness := by
  refine ⟨by simp [afterThird, witness], ?_⟩
  intro e he
  simp only [afterThird, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl | rfl | rfl <;>
    simp [notFinal, proceedings, status, fine, lifeSentence, witness]

theorem collide : Collide afterHalf afterThird witness :=
  ⟨Norm.applies_of_no_exceptions rfl (by simp [afterHalf, witness]), afterThird_applies,
    ⟨true, false⟩, rfl, fun h => absurd (h rfl rfl) (by decide)⟩

/-- The conditions cross (twelve years; six years), so *lex specialis* picks neither. -/
theorem unsettled : ¬ Settled afterHalf afterThird ∧ ¬ Settled afterThird afterHalf :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := { witness with sentenceMonths := 144 }) (by simp [afterHalf, witness])
      (by simp [afterThird, witness]))
    (not_moreSpecific_of (t := { witness with sentenceMonths := 72 }) (by simp [afterThird, witness])
      (by simp [afterHalf, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The witness: a prisoner sentenced to exactly ten years has served four, more than a third (three years and four
months) and less than a half (five years). "Od deset i više" makes the director wait for the half; "od pet do deset"
lets the director grant an outing now. One act, no clause on priority, neither rule narrower. -/
theorem conflict : GenuineConflict afterHalf afterThird := ⟨witness, collide, unsettled⟩

/-- The two rules meet at exactly ten years only. -/
theorem only_at_ten (s : Situation) (h : Collide afterHalf afterThird s) : s.sentenceMonths = 120 :=
  Nat.le_antisymm h.2.1.1.2.1 h.1.1

/-- Control: if "do deset" meant less than ten years, nothing collides. -/
theorem no_collision_if_ten_excluded (s : Situation) :
    ¬ Collide afterHalf { afterThird with scope := fun s => afterThird.scope s ∧ s.sentenceMonths < 120 } s :=
  fun h => absurd h.2.1.1.2 (Nat.not_lt.2 h.1.1)

/-- Control: if st. 2 also took out the persons of st. 1 tač. 1, nothing collides; its words name tač. 2 and 3. -/
theorem no_collision_if_point_1_excepted (s : Situation) :
    ¬ Collide afterHalf { afterThird with
      exceptions := { source := zakon "čl. 142 st. 1 tač. 1", holds := afterHalf.scope } ::
        afterThird.exceptions } s :=
  fun h => h.2.1.2 _ (List.mem_cons_self ..) h.1.1

/-- Control: if st. 1 only permitted and forbade nothing earlier, nothing collides. -/
theorem no_collision_if_bare_permission (s : Situation) (p : Situation → Conduct → Prop) :
    ¬ Collide { afterHalf with deontic := .permission p } afterThird s :=
  fun h => h.2.2

end BihLaw.Findings.Bih3936CrossCheck
