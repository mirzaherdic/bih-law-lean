import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1576 (rejected): help before proceedings begin, for users of free legal aid in Zapadnohercegovački kanton: services from the initiation of proceedings (Pravilnik 14/08 čl. 9) vs legal advice and the drafting of claims among the institute's tasks for its users (Zakon o Županijskom zavodu za pravnu pomoć čl. 7 st. 1, 8 st. 1)

Rejected in MH-1086. Law ("ZPP"): Narodne novine Županije Zapadnohercegovačke 5/08, 4/09, 20/13, 10/17, 26/24. Rulebook ("P14"): Pravilnik o
načinu i uvjetima pružanja pravne pomoći, 14/08, 1/25, made under ZPP čl. 8 st. (3).

* ZPP čl. 7 st. (1): 'Temeljni poslovi Zavoda su: a) davanje pravnih savjeta; b) sastavljanje različitih podnesaka (tužbe, molbe, zahtjevi,
  …)'; st. (3): the staff give these services to the users. čl. 8 st. (1): 'Zavod pruža usluge osobama lošeg imovnog stanja, …'.
* P14 čl. 9: 'Zavod će osobama lošeg imovnog stanja kao i osobama iz članka 1. … pružati usluge počevši od pokretanja postupka pa do
  pravomoćnosti odluke nadležnog tijela, odnosno do prestanka uvjeta za pružanje besplatne pravne pomoći.'

**Why the finding is rejected.** Čl. 9 puts a duty on the institute ('Zavod će … pružati usluge') and says over what span: the whole of the
proceeding, to the final decision. It has no 'samo' or 'tek' and forbids nothing outside the span. It follows čl. 8, by which the user must
meet the conditions 'tijekom cijelog razdoblja za koji mu je pravna pomoć od Zavoda odobrena': the two articles say how long an approved aid
runs. An institute that also gives advice and draws up the claim before the proceeding opens honours both (`no_collision`). The rulebook may
only regulate 'bliže … način i uvjeti' of the aid (ZPP čl. 8 st. (3)), so it is not to be read as taking away a task the law gives.

**What the rejection rests on.** If čl. 9 is read as fixing the only time in which services are given, and the drafting of the claim as lying
before 'pokretanje postupka', it collides with the law, and as a bylaw against its law the conflict is genuine (`conflict_if_exclusive`). The
article does not say so. Even on the exclusive reading nothing collides for a user whose proceeding is pending
(`no_collision_exclusive_pending`).
-/

namespace BihLaw.Findings.Bih1576

inductive Stage where
  | beforeProceedings
  | pending
  deriving Repr, DecidableEq

/-- A person asks the institute for a service of ZPP čl. 7 st. (1) up to the final decision. -/
structure Request where
  /-- Of poor means, or of one of the categories of ZPP čl. 8 st. (1) and P14 čl. 1. -/
  eligible : Bool
  /-- The matter is one ZPP čl. 7a leaves out of legal aid. -/
  excludedMatter : Bool
  stage : Stage
  deriving Repr

inductive Conduct where
  | givesService
  | refuses
  deriving Repr, DecidableEq

def excluded : Exception Request :=
  { source :=
      { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o Županijskom zavodu za pravnu pomoć",
        gazette := "Narodne novine Županije Zapadnohercegovačke 5/08, 4/09, 20/13, 10/17, 26/24", article := "čl. 7a" }
    holds := fun q => q.excludedMatter = true }

/-- ZPP čl. 7 st. (1) with čl. 8 st. (1) (quoted above). Conditions: an eligible person. Exception: the matters of čl. 7a. Compliant: the
service is given, at whatever stage. -/
def law : Norm Request Conduct :=
  { source :=
      { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o Županijskom zavodu za pravnu pomoć",
        gazette := "Narodne novine Županije Zapadnohercegovačke 5/08, 4/09, 20/13, 10/17, 26/24", article := "čl. 7 st. 1" }
    enacted := 20080408
    scope := fun q => q.eligible = true
    exceptions := [excluded]
    deontic := .duty fun _ c => c = .givesService }

/-- P14 čl. 9 (quoted above). Conditions: an eligible person; the matters of ZPP čl. 7a are out here too. Compliant: the service is given
while the proceeding is pending. -/
def rulebook : Norm Request Conduct :=
  { source :=
      { jurisdiction := .canton "Zapadnohercegovački", rank := .bylaw, act := "Pravilnik o načinu i uvjetima pružanja pravne pomoći",
        gazette := "Narodne novine Županije Zapadnohercegovačke 14/08, 1/25", article := "čl. 9" }
    enacted := 20081004
    scope := fun q => q.eligible = true
    exceptions := [excluded]
    deontic := .duty fun q c => q.stage = .pending → c = .givesService }

/-- Giving the service honours both, whatever the stage. -/
theorem no_collision (q : Request) : ¬ Collide rulebook law q :=
  fun ⟨_, _, h⟩ => h .givesService ⟨fun _ => rfl, rfl⟩

/-- The rejection of BIH-1576. -/
theorem not_genuine : ¬ GenuineConflict rulebook law :=
  fun ⟨q, hg⟩ => no_collision q hg.1

/-- A poor person asks for a claim for maintenance to be drawn up; no proceeding is pending. -/
def witness : Request := { eligible := true, excludedMatter := false, stage := .beforeProceedings }

theorem not_excluded (q : Request) (h : q.excludedMatter = false) : ∀ e ∈ [excluded], ¬ e.holds q := by
  intro e he
  simp only [List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  simp [excluded, h]

/-- Both norms govern the witness (the rejection is not vacuous). -/
theorem both_apply : rulebook.applies witness ∧ law.applies witness :=
  ⟨⟨rfl, not_excluded witness rfl⟩, ⟨rfl, not_excluded witness rfl⟩⟩

/-- Čl. 9 on the reading **not** taken: services in that span and at no other time. -/
def rulebookExclusive : Norm Request Conduct :=
  { rulebook with deontic := .duty fun q c => c = .givesService ↔ q.stage = .pending }

/-- What the rejection rests on: on the exclusive reading the witness is owed the claim by the law and refused it by the rulebook. -/
theorem conflict_if_exclusive : GenuineConflict rulebookExclusive law := by
  refine ⟨witness, ⟨both_apply.1, both_apply.2, ?_⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩
  intro c ⟨h₁, h₂⟩
  exact Stage.noConfusion (h₁.1 h₂)

theorem no_collision_exclusive_pending (q : Request) (h : q.stage = .pending) : ¬ Collide rulebookExclusive law q :=
  fun ⟨_, _, hc⟩ => hc .givesService ⟨⟨fun _ => h, fun _ => rfl⟩, rfl⟩

end BihLaw.Findings.Bih1576
