import BihLaw.Defeasible

/-!
# BIH-3704: interim maintenance for an adult child unable to work and not under continued parental care: only on a proposal (Brčko Porodični zakon čl. 226 st. 2) vs ex officio (čl. 284 st. 1)

Porodični zakon Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH 23/07; no amendment found). Formalized in MH-2459.

* Čl. 226 st. 1: 'U postupku za izdržavanje maloljetnog djeteta ili punoljetnog djeteta nad kojim roditelji ostvaruju roditeljsko staranje, sud
  može po službenoj dužnosti odrediti privremenu mjeru radi davanja izdržavanja.' St. 2: 'U ostalim parnicama za izdržavanje sud će odrediti
  privremenu mjeru radi davanja izdržavanja samo na prijedlog osobe koja traži izdržavanje.'
* Čl. 284 st. 1: 'Privremene mjere osiguranja radi izdržavanja maloljetnog djeteta ili punoljetnog djeteta iz stava 2 člana 195 ovog zakona sud
  će, ako za to postoji potreba, odrediti i sprovesti po službenoj dužnosti.'
* Čl. 195 st. 2: the adult child who 'zbog bolesti, fizičkih ili psihičkih nedostataka' is unable to work and has not enough means.

**One measure.** Čl. 226 speaks of the 'privremena mjera radi davanja izdržavanja', čl. 284 of 'privremene mjere osiguranja radi izdržavanja'. They are
the same measure. Čl. 282 st. 1 lists the security measures 'prema odredbama ovog zakona' and has one interim measure for maintenance; by st. 2 the court
may order it 'prije i u toku postupka u sporovima o izdržavanju', so also in the proceeding of čl. 226. By čl. 285 st. 1 it orders the payment of
maintenance, which is what čl. 226 is for. Čl. 226 st. 3 and čl. 283 st. 1 and 4 set the same test (the claim, and parentage where it is in issue,
made probable). Were they two measures, nothing would collide.

**Priority.** One act, no clause on priority. Čl. 284 st. 1 is not the special rule: it also covers the time before the action (čl. 282 st. 2), other
proceedings on the child's rights (čl. 282 st. 4) and adults under parental care. Čl. 226 st. 2 covers only pending maintenance actions, but of every other
claimant. The conditions cross, also when čl. 284 st. 1 is taken for the adult child alone (`unsettled_adult_only`). Čl. 251 (marital and parentage
disputes) is about minors and spouses only. The law on civil procedure (28/18) čl. 402 and 410 is on those disputes too.

**Modelling choices.** Conduct: whether the court orders the measure. Whether there is a proposal is a fact of the case. Need ('potreba') and probability are
the court's to judge: open terms on the claim, conditions of the duty in čl. 284 st. 1. Čl. 226 st. 2 needs neither: without a proposal it forbids the measure
in any case. The danger of čl. 283 st. 1 is presumed for this child (st. 3), except for an increase of maintenance, which the witness does not ask. The
guardianship authority's own proposal (čl. 284 st. 3 with 217 st. 2) concerns a minor only.
-/

namespace BihLaw.Findings.Bih3704

/-- The circumstances of the maintenance claim, which the court weighs. -/
structure Claim where
  description : String

/-- When the measure is considered. -/
inductive Stage where
  /-- a maintenance action is pending (čl. 226) -/
  | maintenanceAction
  /-- before any action (čl. 282 st. 2) -/
  | beforeAction
  /-- another proceeding on the child's rights and interests (čl. 282 st. 4) -/
  | otherProceeding
  deriving DecidableEq, Repr

/-- The person for whom maintenance is asked. -/
inductive Claimant where
  | minorChild
  /-- an adult child: parental care continued by the court (čl. 140 st. 1); unable to work and without means (čl. 195 st. 2) -/
  | adultChild (care : Bool) (unable : Bool)
  /-- a spouse, a parent, another relative -/
  | other
  deriving DecidableEq, Repr

structure Case where
  claim : Claim
  stage : Stage
  claimant : Claimant
  /-- the claimant proposed the measure -/
  proposal : Bool

/-- Conduct: the court orders the interim measure. -/
abbrev Orders := Bool

/-- A claimant of čl. 226 st. 1. -/
def InSt1Of226 : Claimant → Prop
  | .minorChild => True
  | .adultChild care _ => care = true
  | .other => False

/-- A claimant of čl. 284 st. 1. -/
def InSt1Of284 : Claimant → Prop
  | .minorChild => True
  | .adultChild _ unable => unable = true
  | .other => False

def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Porodični zakon Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 23/07", article }

/-- Čl. 284 st. 1: 'ako za to postoji potreba'. -/
def need : OpenTerm Claim :=
  { term := "ako za to postoji potreba", source := src "čl. 284 st. 1"
    decidedBy := "the court deciding on the measure"
    why := "the law gives no criteria; čl. 283 st. 3 only presumes the danger to the child's interests" }

/-- Čl. 226 st. 3, and in the same sense čl. 283 st. 1. -/
def probable : OpenTerm Claim :=
  { term := "ako se učini vjerovatnim postojanje činjenica od kojih zavisi pravo na izdržavanje", source := src "čl. 226 st. 3"
    decidedBy := "the court deciding on the measure"
    why := "whether the facts are made probable is a judgment on the evidence of the case" }

/-- Čl. 226 st. 2 (quoted above). Conditions encoded: a pending maintenance action; 'ostalim', so not a claimant of st. 1. Compliant: no measure
without the claimant's proposal. -/
def onlyOnProposal : Norm Case Orders :=
  { source := src "čl. 226 st. 2"
    scope := fun s => s.stage = .maintenanceAction ∧ ¬ InSt1Of226 s.claimant
    deontic := .duty fun s orders => orders = true → s.proposal = true }

/-- Čl. 284 st. 1 (quoted above). Conditions encoded: a minor child or the adult child of čl. 195 st. 2; there is need; the claim is probable. At any
stage. Compliant: the court orders the measure, proposal or not. -/
def exOfficio : Norm Case Orders :=
  { source := src "čl. 284 st. 1"
    scope := fun s => InSt1Of284 s.claimant ∧ need.Holds s.claim ∧ probable.Holds s.claim
    deontic := .duty fun _ orders => orders = true }

/-- An adult daughter with full legal capacity, ill and unable to work, without means, sues her parents and proposes no interim measure. -/
def witness (c : Claim) : Case := ⟨c, .maintenanceAction, .adultChild false true, false⟩

theorem collide (c : Claim) (h : Determined [need, probable] c) : Collide onlyOnProposal exOfficio (witness c) :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, fun k => Bool.noConfusion k⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, h _ (by simp), h _ (by simp)⟩,
    fun _ k => Bool.noConfusion (k.1 k.2)⟩

/-- The witness in words: an adult daughter whom an illness keeps from working, whose legal capacity was never touched, sues her parents for
maintenance. She needs money during the action but proposes no measure. Her parents do not exercise parental care over her, so čl. 226 st. 2 lets the
court order the measure only on her proposal. She is the adult child of čl. 195 st. 2, so čl. 284 st. 1 has the court order it of its own motion, if it
finds need and a probable claim (open terms). It cannot both order it and not. One act, conditions that cross, no clause on priority. -/
theorem conflict (c : Claim) (h : Determined [need, probable] c) : GenuineConflict onlyOnProposal exOfficio :=
  ⟨witness c, collide c h,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨c, .maintenanceAction, .other, false⟩) ⟨rfl, fun k => k⟩ (fun k => k.1))
      (not_moreSpecific_of (t := ⟨c, .beforeAction, .adultChild false true, false⟩) ⟨rfl, h _ (by simp), h _ (by simp)⟩
        (fun k => Stage.noConfusion k.1))
      (fun _ k => k) (fun _ k => k) (fun _ k => k) (fun _ k => k)⟩

/-! ## Controls -/

/-- Čl. 284 st. 1 for the adult child of čl. 195 st. 2 alone. -/
def exOfficioAdult : Norm Case Orders :=
  { exOfficio with scope := fun s => s.claimant ≠ .minorChild ∧ exOfficio.scope s }

/-- Compared for the adult child alone, čl. 284 st. 1 is still not the narrower rule. -/
theorem unsettled_adult_only (c : Claim) (h : Determined [need, probable] c) :
    ¬ Settled onlyOnProposal exOfficioAdult ∧ ¬ Settled exOfficioAdult onlyOnProposal :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := ⟨c, .maintenanceAction, .other, false⟩) ⟨rfl, fun k => k⟩ (fun k => k.2.1))
    (not_moreSpecific_of (t := ⟨c, .beforeAction, .adultChild false true, false⟩)
      ⟨fun k => Claimant.noConfusion k, rfl, h _ (by simp), h _ (by simp)⟩ (fun k => Stage.noConfusion k.1))
    (fun _ k => k) (fun _ k => k) (fun _ k => k) (fun _ k => k)

/-- Where the claimant proposes the measure, nothing collides. -/
theorem no_collision_on_proposal (s : Case) (h : s.proposal = true) : ¬ Collide onlyOnProposal exOfficio s :=
  fun ⟨_, _, k⟩ => k true ⟨fun _ => h, rfl⟩

/-- For a minor, and for an adult under parental care, čl. 226 st. 2 does not apply. -/
theorem no_collision_in_st1 (s : Case) (h : InSt1Of226 s.claimant) : ¬ Collide onlyOnProposal exOfficio s :=
  fun ⟨k, _, _⟩ => k.1.2 h

end BihLaw.Findings.Bih3704
