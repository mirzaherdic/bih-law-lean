import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2307, cross-check (MH-2149)

Second formalization, written without reading `BihLaw.Findings.Bih2307` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2149 and the texts in
`corpus/fbih/poslovnik-ustavnog-suda-federacije-bosne-i-hercegovine/` (the rules, 40/10, 18/16) and
`corpus/fbih/zakon-o-postupku-pred-ustavnim-sudom-federacije-bosne-i-hercegovine/` (the law, 6/95, 37/03).

**The texts.**

* Law čl. 29 st. 2: "Уставни суд доноси пресуду кад одлучује о суштини ствари, а у свим другим случајевима доноси рјешење."
* Law čl. 9 counts the appeal against a court's final decision on immunity among the proceedings of the Court, and čl. 29 stands in the common
  rules of procedure (chapter II). Chapter VII (čl. 49, 50) says nothing on the form of the decision.
* Law čl. 26 st. 1 sets 'одлучивање о суштини ствари' against the rejection of a request for want of a procedural condition.
* Rules čl. 39 st. 3: "Рјешење доноси ако одлучује о смјени Предсједника …, када одлучује о имунитету, …".
* Rules čl. 58 ("Одлука о меритуму") st. 1: "Суд ће рјешењем одбити жалбу као неосновану ако утврди да не постоје разлози
  због којих се побија одлука надлежног суда о имунитету."; st. 2: by a ruling too the Court grants the appeal.

**Reading.** To find an appeal unfounded, or founded, is to decide the substance: the rules themselves head čl. 58 'Одлука о
меритуму', and čl. 55 treats the late or inadmissible appeal apart. A reader might say that the substance is that of the criminal or civil
case in which immunity was invoked; `no_conflict_if_not_substance` shows that nothing collides then. The law does not say so: the
'ствар' before the Court is the appeal. Čl. 51 of the law leaves only 'ближе одредбе' on this procedure to the rules, which
is no leave to depart from čl. 29; `settled_if_law_gives_way` proves what the other reading of čl. 51 would give.

**Priority.** The rules are a bylaw of the Court made under čl. 5 st. 2 of the law ("Правила поступка која нису утврђена овим законом
прописаће се пословником Уставног суда"; čl. 1 of the rules says the same). They fill what the law leaves open, and no clause
of the law gives way to them. A bylaw against its law: only *lex superior* orders the two, which does not settle them.

The rules are read as amended to 18/16; the later decisions 26/23, 37/24 and 98/25 are not in the corpus (`meta.json`).
-/

namespace BihLaw.Findings.Bih2307CrossCheck

open BihLaw

/-- How the Court ends a proceeding. -/
inductive Outcome where
  /-- the request or appeal is rejected for want of a procedural condition (law čl. 26, rules čl. 55) -/
  | rejected
  /-- the proceeding is discontinued (rules čl. 42, 54) -/
  | discontinued
  /-- the request or appeal is refused as unfounded -/
  | refusedAsUnfounded
  /-- the request or appeal is granted -/
  | granted
  deriving DecidableEq, Repr

structure Situation where
  /-- the proceeding is an appeal against a competent court's decision on immunity (law čl. 9, 49) -/
  immunityAppeal : Bool
  outcome : Outcome
  deriving DecidableEq, Repr

/-- The form of the decision. -/
inductive Form where
  | judgment
  | ruling
  deriving DecidableEq, Repr

/-- The Court decides the substance: it finds the request founded or unfounded. -/
def OnSubstance (s : Situation) : Prop :=
  s.outcome = .refusedAsUnfounded ∨ s.outcome = .granted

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

/-- Rules čl. 58 st. 1 and 2 with čl. 39 st. 3: an appeal on immunity is refused or granted by a ruling. -/
def byRuling : Norm Situation Form :=
  { source := rulesSrc "čl. 58; čl. 39 st. 3"
    scope := fun s => s.immunityAppeal = true ∧ OnSubstance s
    deontic := .duty fun _ c => c = .ruling }

/-- Law čl. 29 st. 2, first half: a judgment when the Court decides the substance, in every proceeding. -/
def byJudgment : Norm Situation Form :=
  { source := lawSrc "čl. 29 st. 2"
    scope := OnSubstance
    deontic := .duty fun _ c => c = .judgment }

/-- An admissible appeal on immunity that the Court finds unfounded. -/
def witness : Situation :=
  { immunityAppeal := true, outcome := .refusedAsUnfounded }

theorem unsettled : ¬ Settled byRuling byJudgment ∧ ¬ Settled byJudgment byRuling :=
  unsettled_of_rank_ne (by simp [byRuling, byJudgment, rulesSrc, lawSrc])
    (by simp [byRuling]) (by simp [byJudgment])

theorem clash (s : Situation) : Deontic.Clash byRuling.deontic byJudgment.deontic s := by
  intro c ⟨h, h'⟩
  have h1 : c = .ruling := h
  have h2 : c = .judgment := h'
  rw [h1] at h2
  cases h2

/-- **The conflict.** The Court finds an admissible appeal on immunity unfounded: the rules require a ruling, the law a judgment,
since the Court decides the substance. -/
theorem conflict : GenuineConflict byRuling byJudgment :=
  ⟨witness, ⟨by simp [Norm.applies, byRuling, OnSubstance, witness],
    by simp [Norm.applies, byJudgment, OnSubstance, witness], clash _⟩, unsettled⟩

/-- The same when the appeal is granted (čl. 58 st. 2). -/
theorem conflict_granted : GenuineConflict byRuling byJudgment :=
  ⟨{ immunityAppeal := true, outcome := .granted }, ⟨by simp [Norm.applies, byRuling, OnSubstance],
    by simp [Norm.applies, byJudgment, OnSubstance], clash _⟩, unsettled⟩

/-- Rules čl. 39 st. 3 alone, whatever the outcome: a ruling 'када одлучује о имунитету'. -/
def immunityByRuling : Norm Situation Form :=
  { source := rulesSrc "čl. 39 st. 3"
    scope := fun s => s.immunityAppeal = true
    deontic := .duty fun _ c => c = .ruling }

/-- Law čl. 29 st. 2 as a whole, given what counts as deciding the substance. -/
def formByLaw (substance : Situation → Prop) : Norm Situation Form :=
  { source := lawSrc "čl. 29 st. 2"
    scope := fun _ => True
    deontic := .duty fun s c => (substance s → c = .judgment) ∧ (¬ substance s → c = .ruling) }

/-- Control: where the Court does not decide the substance, a ruling honours both. -/
theorem no_conflict_off_substance (s : Situation) (h : ¬ OnSubstance s) :
    ¬ GenuineConflictAt immunityByRuling (formByLaw OnSubstance) s := by
  intro hg
  exact hg.1.2.2 .ruling ⟨rfl, fun h' => absurd h' h, fun _ => rfl⟩

/-- Control: if a decision on immunity were never one on the substance, nothing would collide. -/
theorem no_conflict_if_not_substance :
    ¬ GenuineConflict immunityByRuling
      (formByLaw fun s => OnSubstance s ∧ s.immunityAppeal = false) := by
  intro ⟨s, hg⟩
  have hi : s.immunityAppeal = true := hg.1.1.1
  refine hg.1.2.2 .ruling ⟨rfl, fun h => ?_, fun _ => rfl⟩
  have h2 := h.2
  rw [hi] at h2
  cases h2

/-- The reading not taken: čl. 51 of the law lets the rules depart from čl. 29 in these proceedings. -/
def byJudgmentYielding : Norm Situation Form :=
  { byJudgment with yields := fun src => src.act = (rulesSrc "").act }

/-- On that reading the rules would prevail and the pair be settled: a norm that yields does not prevail by rank either. -/
theorem settled_if_law_gives_way : Settled byRuling byJudgmentYielding := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.2.1 (by simp [SameRank, byRuling, byJudgmentYielding, byJudgment, rulesSrc, lawSrc])
  | posterior => exact absurd hp.2.1 (by simp [SameRank, byRuling, byJudgmentYielding, byJudgment, rulesSrc, lawSrc])
  | superior => exact hp.2 rfl
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih2307CrossCheck
