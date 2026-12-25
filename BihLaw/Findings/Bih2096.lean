import BihLaw.Defeasible

/-!
# BIH-2096: interim maintenance for an adult child under continued parental care who can work or has means: ex officio (FBiH Porodični zakon čl. 249 st. 1) vs only on the creditor's proposal (čl. 376 st. 2)

Porodični zakon Federacije Bosne i Hercegovine (Službene novine Federacije BiH 35/05, 41/05 (ispravka), 31/14, 32/19 (presuda Ustavnog suda
FBiH)); the correction 41/05 was not read. Formalized in MH-1518. The mirror case of BIH-2095.

* Čl. 249 st. 1: 'U postupku za izdržavanje maloljetnog djeteta ili punoljetnog djeteta nad kojim roditelji ostvaruju roditeljsko staranje, sud
  može po službenoj dužnosti odrediti privremene mjere radi davanja izdržavanja.' St. 3: 'Privremene mjere sud će odrediti ako se učini vjerovatnim
  postojanje činjenica od kojih zavisi pravo na izdržavanje …'
* Čl. 376 st. 1 has the measure ordered ex officio for a minor and for the adult child of čl. 216 st. 2 (unable to work, without enough means). St. 2: 'U
  drugim slučajevima mjere osiguranja radi izdržavanja sud može odrediti samo na prijedlog povjerioca izdržavanja.'
* Čl. 158 st. 1: the court may decide 'da roditelji ostvaruju roditeljsko staranje i nakon punoljetstva djeteta kojem je oduzeta ili ograničena poslovna
  sposobnost'. Capacity may be limited for conduct that endangers interests (čl. 192 st. 2), which is not inability to work.
* Čl. 216 st. 1: maintenance during regular schooling up to the age of 26, also for a child able to work.

**One measure.** By čl. 373 st. 1 and 2 the Law knows one interim measure for maintenance, ordered before and during maintenance disputes; čl. 249 st. 3 and
375 st. 1 set the same test and čl. 377 st. 1 the same content (a payment of maintenance). Were they two measures, nothing would collide.

**Priority.** One act, no clause on priority. Čl. 249 st. 1 also covers claimants of čl. 376 st. 1; čl. 376 st. 2 also covers spouses and other relatives,
and the time before the action. The conditions cross, also when čl. 249 st. 1 is taken for the adult child alone (`unsettled_adult_only`).

**Modelling choices.** 'Može odrediti samo na prijedlog' is a ban on acting without a proposal; 'može po službenoj dužnosti' permits exactly that. Conduct:
whether the court orders the measure. Probability is the court's to judge: an open term on the claim, a condition of the permission.
-/

namespace BihLaw.Findings.Bih2096

/-- The circumstances of the maintenance claim, which the court weighs. -/
structure Claim where
  description : String

/-- When the measure is considered. -/
inductive Stage where
  /-- a maintenance action is pending (čl. 249) -/
  | maintenanceAction
  /-- before any action (čl. 373 st. 2) -/
  | beforeAction
  deriving DecidableEq, Repr

/-- The person for whom maintenance is asked. -/
inductive Claimant where
  | minorChild
  /-- an adult child: parental care continued by the court (čl. 158 st. 1); unable to work and without means (čl. 216 st. 2) -/
  | adultChild (care : Bool) (unable : Bool)
  /-- a spouse, a parent, another relative -/
  | other
  deriving DecidableEq, Repr

structure Case where
  claim : Claim
  stage : Stage
  claimant : Claimant
  /-- the maintenance creditor proposed the measure -/
  proposal : Bool

/-- Conduct: the court orders the interim measure. -/
abbrev Orders := Bool

/-- A claimant of čl. 249 st. 1. -/
def InSt1Of249 : Claimant → Prop
  | .minorChild => True
  | .adultChild care _ => care = true
  | .other => False

/-- A claimant of čl. 376 st. 1. -/
def InSt1Of376 : Claimant → Prop
  | .minorChild => True
  | .adultChild _ unable => unable = true
  | .other => False

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Porodični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/05, 41/05 (ispravka), 31/14, 32/19 (presuda Ustavnog suda FBiH)", article }

/-- Čl. 249 st. 3, and in the same sense čl. 375 st. 1. -/
def probable : OpenTerm Claim :=
  { term := "ako se učini vjerovatnim postojanje činjenica od kojih zavisi pravo na izdržavanje", source := src "čl. 249 st. 3"
    decidedBy := "the court deciding on the measure"
    why := "whether the facts are made probable is a judgment on the evidence of the case" }

/-- Čl. 249 st. 1 with st. 3 (quoted above). Conditions encoded: a pending maintenance action; a minor child or an adult child under parental care; the
claim is probable. Allows: ordering the measure, proposal or not. -/
def mayActExOfficio : Norm Case Orders :=
  { source := src "čl. 249 st. 1"
    scope := fun s => s.stage = .maintenanceAction ∧ InSt1Of249 s.claimant ∧ probable.Holds s.claim
    deontic := .permission fun _ orders => orders = true }

/-- Čl. 376 st. 2 (quoted above). Condition encoded: 'u drugim slučajevima', so not a claimant of st. 1; at any stage. Compliant: no measure without the
creditor's proposal. -/
def onlyOnProposal : Norm Case Orders :=
  { source := src "čl. 376 st. 2"
    scope := fun s => ¬ InSt1Of376 s.claimant
    deontic := .duty fun s orders => orders = true → s.proposal = true }

/-- A student of 20 under continued parental care, able to work, for whom no measure was proposed. -/
def witness (c : Claim) : Case := ⟨c, .maintenanceAction, .adultChild true false, false⟩

theorem collide (c : Claim) (h : Determined [probable] c) : Collide mayActExOfficio onlyOnProposal (witness c) :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, h _ (by simp)⟩,
    Norm.applies_of_no_exceptions rfl (fun k => Bool.noConfusion k),
    true, rfl, fun k => Bool.noConfusion (k rfl)⟩

/-- The witness in words: a student of 20, whose legal capacity was limited because addiction endangers his property, is under the continued parental care
of his parents and able to work. In the action for maintenance during schooling nobody proposes an interim measure. Čl. 249 st. 1 allows the court to
order it of its own motion if the claim is probable (open term). The student is not the adult child of čl. 216 st. 2, so by čl. 376 st. 2 the
court may order it only on the creditor's proposal. One act, conditions that cross, no clause on priority. -/
theorem conflict (c : Claim) (h : Determined [probable] c) : GenuineConflict mayActExOfficio onlyOnProposal :=
  ⟨witness c, collide c h,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨c, .maintenanceAction, .minorChild, false⟩) ⟨rfl, trivial, h _ (by simp)⟩ (fun k => k trivial))
      (not_moreSpecific_of (t := ⟨c, .beforeAction, .other, false⟩) (fun k => k) (fun k => Stage.noConfusion k.1))
      (fun _ k => k) (fun _ k => k) (fun _ k => k) (fun _ k => k)⟩

/-! ## Controls -/

/-- Čl. 249 st. 1 for the adult child under parental care alone. -/
def mayActForAdult : Norm Case Orders :=
  { mayActExOfficio with scope := fun s => s.claimant ≠ .minorChild ∧ mayActExOfficio.scope s }

/-- Compared for the adult child alone, čl. 249 st. 1 is still not the narrower rule: it also covers an adult under parental care who cannot work. -/
theorem unsettled_adult_only (c : Claim) (h : Determined [probable] c) :
    ¬ Settled mayActForAdult onlyOnProposal ∧ ¬ Settled onlyOnProposal mayActForAdult :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := ⟨c, .maintenanceAction, .adultChild true true, false⟩)
      ⟨fun k => Claimant.noConfusion k, rfl, rfl, h _ (by simp)⟩ (fun k => k rfl))
    (not_moreSpecific_of (t := ⟨c, .beforeAction, .other, false⟩) (fun k => k) (fun k => Stage.noConfusion k.2.1))
    (fun _ k => k) (fun _ k => k) (fun _ k => k) (fun _ k => k)

/-- An adult under parental care who cannot work and has no means is under čl. 376 st. 1: nothing collides. -/
theorem no_collision_if_unable (s : Case) (h : InSt1Of376 s.claimant) : ¬ Collide mayActExOfficio onlyOnProposal s :=
  fun ⟨_, k, _⟩ => k.1 h

/-- On the creditor's proposal nothing collides. -/
theorem no_collision_on_proposal (s : Case) (h : s.proposal = true) : ¬ Collide mayActExOfficio onlyOnProposal s :=
  fun ⟨_, _, _, _, k⟩ => k (fun _ => h)

end BihLaw.Findings.Bih2096
