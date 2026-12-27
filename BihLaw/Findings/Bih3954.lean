import BihLaw.Findings.Bih3953

/-!
# BIH-3954: a final judgment of a court in BiH that has to be enforced in RS and abroad is no longer enforced at home if the foreign state does not recognise it (RS Zakon o izvršnom postupku čl. 23 st. 2) vs the right to property and to have a judgment carried out (Protocol 1 čl. 1; Convention čl. 6)

Formalized in MH-2642. The result rests on an open term (`publicInterest`).

**The law** ("ZIP"), čl. 23 st. 2: 'Ако је извршну исправу (правоснажну судску одлуку) домаћих судова потребно истовремено извршити у Републици Српској и некој страној држави, суд ће обуставити извршење такве одлуке уколико страна држава не призна одлуку домаћих судова.' Čl. 31 st. 4 asks the
creditor to enclose proof of the recognition with the proposal, 'у супротном, суд ће обуставити извршење'. Both are of 118/07.

**Conditions.** A final judgment of a domestic court; enforcement *needed* ('потребно') at the same time in RS and abroad; the foreign state does not recognise it. The duty ('ће обуставити') leaves the court no weighing. 'Обуставити' ends the enforcement and is no postponement (chapter VIII of the ZIP
tells 'одлагање' from 'обустава').

**Protocol 1**, čl. 1, quoted and explained in `Bih3953`: a claim under a final judgment is property, and an interference must be 'u javnom interesu'.

**The way out for the creditor.** One who asks for enforcement in RS only may say that none is needed abroad; then the rule does not reach them (`no_collision_if_not_needed_abroad`). The witness needs both, because the property in RS covers a part of the claim: 'потребно' is read of the need, not of
what the creditor asks for. An inference, and the main objection. If it depends on the request alone, the creditor escapes by giving up the claim abroad, which is lost there anyway.

**Open term.** What public interest the rule serves the text does not say. It may be thought to protect a debtor from paying twice, or to belong to obligations that make sense only together; the witness is a plain money debt.
-/

namespace BihLaw.Findings.Bih3954

open BihLaw
open Bih3951 (zip)
open Bih3953 (protocol)

inductive Recognition where
  | granted
  | refused
  /-- not asked for, or not yet decided -/
  | pending
  deriving DecidableEq, Repr

/-- A creditor's enforcement in RS. -/
structure Case where
  /-- the title is a final judgment of a court in BiH -/
  finalJudgment : Bool
  /-- the claim is not satisfied, and enforcement in RS can satisfy at least a part of it -/
  neededHome : Bool
  /-- enforcement is needed in a foreign state at the same time -/
  neededAbroad : Bool
  recognition : Recognition
  deriving Repr

/-- Whether the court goes on with the enforcement in RS. -/
abbrev GoesOn := Bool

/-- `Holds`: ending this enforcement is in the public interest, with a fair balance. -/
def publicInterest : OpenTerm Case :=
  { term := "u javnom interesu", source := protocol "čl. 1"
    decidedBy := "the court, in the end the Constitutional Courts and the European Court of Human Rights"
    why := "the article allows an interference in the public interest and leaves to the court whether this one strikes a fair balance" }

/-- Čl. 23 st. 2 (quoted above). -/
def discontinue : Norm Case GoesOn :=
  { source := zip "čl. 23 st. 2"
    scope := fun s => s.finalJudgment = true ∧ s.neededHome = true ∧ s.neededAbroad = true ∧ s.recognition = .refused
    deontic := .duty fun _ c => c = false }

/-- Protocol 1 čl. 1 with Convention čl. 6 (quoted above): the court carries the final judgment out. -/
def carriedOut : Norm Case GoesOn :=
  { source := protocol "čl. 1"
    scope := fun s => s.finalJudgment = true ∧ s.neededHome = true
    exceptions := [{ source := protocol "čl. 1", holds := fun s => publicInterest.Holds s }]
    outranks := fun src => src.rank ≠ .constitution
    deontic := .duty fun _ c => c = true }

def witness : Case := ⟨true, true, true, .refused⟩

theorem carriedOut_applies (hp : ¬ publicInterest.Holds witness) : carriedOut.applies witness := by
  refine ⟨⟨rfl, rfl⟩, fun e he => ?_⟩
  cases List.mem_singleton.1 he
  exact hp

/-- The witness in words: a final judgment orders a debtor to pay 100.000 KM. The debtor's property in RS covers 40.000 KM, the rest is in a foreign state, whose court refuses to recognise the judgment. Čl. 23 st. 2 has the court in RS end the enforcement on the property in RS too; if that is
not in the public interest with a fair balance, Protocol 1 has it go on. -/
theorem conflict (hp : ¬ publicInterest.Holds witness) : GenuineConflict discontinue carriedOut :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, carriedOut_applies hp, fun _ h => Bool.noConfusion (h.1.symm.trans h.2)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Protocol 1 is the norm to apply (Ustav BiH čl. II st. 2). That does not cure the law. -/
theorem convention_superior : PrevailsBy .superior carriedOut discontinue :=
  ⟨.inr (.inr fun h => Rank.noConfusion h), fun h => h⟩

/-! ## Controls -/

theorem no_collision_if_public_interest (s : Case) (h : publicInterest.Holds s) : ¬ Collide discontinue carriedOut s :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_self _ _, h⟩

/-- Enforcement needed in RS only is not touched. -/
theorem no_collision_if_not_needed_abroad (s : Case) (h : s.neededAbroad = false) : ¬ Collide discontinue carriedOut s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.1.1.2.2.1)

theorem no_collision_if_recognised (s : Case) (h : s.recognition = .granted) : ¬ Collide discontinue carriedOut s :=
  fun hc => Recognition.noConfusion (h.symm.trans hc.1.1.2.2.2)

end BihLaw.Findings.Bih3954
