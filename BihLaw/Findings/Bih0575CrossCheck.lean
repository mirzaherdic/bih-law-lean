import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0575, cross-check (MH-631)

Second formalization, written without reading `BihLaw.Findings.Bih0575` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-631 and the text in
`corpus/canton-posavski/zakon-o-zdravstvenoj-zastiti/` (Narodne novine Županije Posavske 6/03 with 1/13, 13/19 and
7/26 applied by the project) and
`corpus/canton-posavski/naputak-o-radnom-vremenu-u-zdravstvenim-ustanovama-zupanije-posavske/` (11/25).

**The texts.**

* Zakon čl. 68 st. 7: "Zdravstveni djelatnici ne mogu napustiti radno mjesto dok ne dobiju zamjenu, iako je njihovo
  radno vrijeme proteklo, ako bi time bila dovedena u pitanje sigurnost pružanja zdravstvene zaštite građanima."
  (čl. 121 st. 1 tač. 7 fines the institution that lets them leave.)
* Naputak čl. 1 st. 1: it governs working time "u zdravstvenim ustanovama Županije Posavske".
* Naputak čl. 3 st. 1: "Puno radno vrijeme djelatnika traje 37,5 sati tjedno"; čl. 4: 32,5 hours on work with
  ionising radiation, "i smatra se punim radnim vremenom"; čl. 6: "Radno vrijeme duže od punog radnog vremena može se
  uvesti u slučajevima: … zamjene iznenada odsutnog radnika, …".
* Naputak čl. 5 st. 1: "Pod poslovima i radnim zadacima sa posebno otežanim uvjetima rada smatraju se: − poslovi u
  antituberkuloznom dispanzeru; − poslovi u mikrobiološkom laboratoriju; − poslovi u odjeljenju radiologije; −
  poslovi u higijensko-epidemiološkoj službi."
* Naputak čl. 5 st. 2: "Djelatnik koji radi na poslovima iz stavka (1) ovog članka ne smije na takvim poslovima raditi
  prekovremeno niti se smije na takvim poslovima uposliti kod drugog poslodavca."
* Naputak čl. 14 st. 1: "Djelatnik uposlen u javnoj zdravstvenoj ustanovi ne može napustiti radno mjesto dok ne dobije
  zamjenu, iako je njegovo radno vrijeme isteklo, ako bi time bilo dovedeno u pitanje osiguranje kontinuirane
  zdravstvene zaštite."

**Readings.**

* *Overtime.* "prekovremeno" is work beyond full working time (čl. 6: "Radno vrijeme duže od punog radnog
  vremena"). A worker whose expired working time completes their full working time (`fullTimeDone`) and who stays at
  the post works beyond it; staying at the post until the replacement comes is work, since the post is the hard
  job's. A part-time worker is left out of the witness (staying might not exceed full time).
* *čl. 6 is no exception to čl. 5 st. 2.* čl. 6 lets an employer introduce longer working time, "zamjene iznenada
  odsutnog radnika" among the cases; čl. 5 st. 2 forbids overtime to one class of workers without exception. Read as
  the special rule for that class, čl. 5 st. 2 holds in the cases of čl. 6 too; if čl. 6 were read as an exception,
  the late replacement case might fall under it and the collision would turn on that reading.
* *The danger to care* in both texts ("ako bi time bila dovedena u pitanje sigurnost pružanja zdravstvene zaštite
  građanima", "ako bi time bilo dovedeno u pitanje osiguranje kontinuirane zdravstvene zaštite") is an evaluation
  the institution (the head of the unit, the director) makes, reviewed in disciplinary and labour proceedings: an
  `OpenTerm` each, so the conflict holds where it is determined to be met.
* Both texts bind the worker ("ne mogu napustiti", "ne smije … raditi"); the conduct is whether the worker leaves
  the post when the working time is over.

**The collision.** A health worker employed full time in the microbiology laboratory of a public health institution
of the Županija; the working time has expired and the replacement has not come; leaving would put the safety of
care at risk. The law (and Naputak čl. 14 st. 1) says stay; Naputak čl. 5 st. 2 says no overtime on such work.

**Priority.** The law against the Naputak: different ranks, neither yields (`unsettled_of_rank_ne`). Within the
Naputak, čl. 14 st. 1 and čl. 5 st. 2: one act, the conditions cross (a hard-job worker during working time is under
čl. 5 st. 2 only; a worker in another unit whose time has expired is under čl. 14 only, where the term is met),
`unsettled_within_act_of_incomparable`.
-/

namespace BihLaw.Findings.Bih0575CrossCheck

open BihLaw

/-- The worker's job (Naputak čl. 5 st. 1). -/
inductive Job where
  | antiTbDispensary
  | microbiologyLab
  | radiology
  | hygieneEpidemiology
  | other
  deriving Repr, DecidableEq

/-- "poslovi i radni zadaci sa posebno otežanim uvjetima rada" (čl. 5 st. 1). -/
def Job.especiallyHard : Job → Bool
  | .other => false
  | _ => true

/-- A worker at the end of their working time. -/
structure Situation where
  /-- a health worker ("zdravstveni djelatnik") under the Zakon -/
  healthWorker : Bool
  /-- employed ("djelatnik") in a health institution of the Županija (Naputak čl. 1) -/
  inCantonalInstitution : Bool
  /-- the institution is public ("javna zdravstvena ustanova", čl. 14) -/
  publicInstitution : Bool
  job : Job
  /-- the working time has expired ("radno vrijeme proteklo", "isteklo") -/
  timeExpired : Bool
  /-- the replacement has come -/
  replacementCame : Bool
  /-- the expired working time completes the worker's full working time (čl. 3 st. 1, čl. 4) -/
  fullTimeDone : Bool
  deriving Repr, DecidableEq

/-- Whether the worker leaves the post. -/
structure Conduct where
  leaves : Bool
  deriving Repr, DecidableEq

def zakon (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Narodne novine Županije Posavske 6/03, 1/13, 13/19, 7/26", article }

def naputak (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .bylaw,
    act := "Naputak o radnom vremenu u zdravstvenim ustanovama Županije Posavske",
    gazette := "Narodne novine Županije Posavske 11/25", article }

/-- Zakon čl. 68 st. 7: "ako bi time bila dovedena u pitanje sigurnost pružanja zdravstvene zaštite građanima". -/
def safetyAtRisk : OpenTerm Situation :=
  { term := "ako bi time bila dovedena u pitanje sigurnost pružanja zdravstvene zaštite građanima"
    source := zakon "čl. 68 st. 7"
    decidedBy := "the health institution (head of the unit, director), reviewed in disciplinary and labour proceedings"
    why := "an evaluation of the risk to care in the case; the law gives no criteria" }

/-- Naputak čl. 14 st. 1: "ako bi time bilo dovedeno u pitanje osiguranje kontinuirane zdravstvene zaštite". -/
def continuityAtRisk : OpenTerm Situation :=
  { term := "ako bi time bilo dovedeno u pitanje osiguranje kontinuirane zdravstvene zaštite"
    source := naputak "čl. 14 st. 1"
    decidedBy := "the health institution (head of the unit, director), reviewed in disciplinary and labour proceedings"
    why := "an evaluation of the risk to care in the case; the Naputak gives no criteria" }

/-- Zakon čl. 68 st. 7. Conditions: a health worker, "iako je njihovo radno vrijeme proteklo", "dok ne dobiju
zamjenu", "ako bi time bila dovedena u pitanje sigurnost pružanja zdravstvene zaštite građanima". Duty: "ne mogu
napustiti radno mjesto". -/
def lawStay : Norm Situation Conduct :=
  { source := zakon "čl. 68 st. 7"
    scope := fun s => s.healthWorker = true ∧ s.timeExpired = true ∧ s.replacementCame = false ∧
      safetyAtRisk.Holds s
    deontic := .duty fun _ c => c.leaves = false }

/-- Naputak čl. 14 st. 1. Conditions: "Djelatnik uposlen u javnoj zdravstvenoj ustanovi" (of the Županija, čl. 1),
"iako je njegovo radno vrijeme isteklo", "dok ne dobije zamjenu", "ako bi time bilo dovedeno u pitanje osiguranje
kontinuirane zdravstvene zaštite". Duty: "ne može napustiti radno mjesto". -/
def naputakStay : Norm Situation Conduct :=
  { source := naputak "čl. 14 st. 1"
    scope := fun s => s.inCantonalInstitution = true ∧ s.publicInstitution = true ∧ s.timeExpired = true ∧
      s.replacementCame = false ∧ continuityAtRisk.Holds s
    deontic := .duty fun _ c => c.leaves = false }

/-- Naputak čl. 5 st. 2. Conditions: "Djelatnik koji radi na poslovima iz stavka (1)" in a health institution of
the Županija (čl. 1). Duty: "ne smije na takvim poslovima raditi prekovremeno": once the full working time is done,
the worker does not stay at the post. -/
def noOvertime : Norm Situation Conduct :=
  { source := naputak "čl. 5 st. 2"
    scope := fun s => s.inCantonalInstitution = true ∧ s.job.especiallyHard = true
    deontic := .duty fun s c => s.fullTimeDone = true → c.leaves = true }

/-- The witness: a full-time health worker in the microbiology laboratory of a public health institution of the
Županija, working time expired, no replacement. -/
def witness : Situation :=
  { healthWorker := true, inCantonalInstitution := true, publicInstitution := true, job := .microbiologyLab,
    timeExpired := true, replacementCame := false, fullTimeDone := true }

theorem clash (s : Situation) (h : s.fullTimeDone = true) :
    ∀ c : Conduct, ¬ (c.leaves = false ∧ (s.fullTimeDone = true → c.leaves = true)) := by
  intro c ⟨h1, h2⟩
  rw [h1] at h2
  exact Bool.false_ne_true (h2 h)

theorem collide (h : Determined [safetyAtRisk] witness) : Collide lawStay noOvertime witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, h safetyAtRisk (List.mem_singleton.mpr rfl)⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, clash witness rfl⟩

theorem unsettled : ¬ Settled lawStay noOvertime ∧ ¬ Settled noOvertime lawStay :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- A full-time health worker in the microbiology laboratory of a public health institution of the Županija, whose
working time has expired and whose replacement has not come, where leaving would put the safety of care at risk (as
the institution determines): Zakon čl. 68 st. 7 forbids leaving the post, Naputak čl. 5 st. 2 forbids staying on
such work beyond full working time. A bylaw against its law; neither yields. -/
theorem conflict (h : Determined [safetyAtRisk] witness) : GenuineConflict lawStay noOvertime :=
  ⟨witness, collide h, unsettled⟩

/-! ### The same collision within the Naputak (čl. 14 st. 1 against čl. 5 st. 2) -/

/-- A worker in a laboratory not listed in čl. 5 st. 1, otherwise as the witness. -/
def otherUnit : Situation := { witness with job := .other }

/-- A microbiology-laboratory worker during working time. -/
def duringHours : Situation := { witness with timeExpired := false }

theorem collide_naputak (h : Determined [continuityAtRisk] witness) :
    Collide naputakStay noOvertime witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, h continuityAtRisk (List.mem_singleton.mpr rfl)⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, clash witness rfl⟩

theorem unsettled_naputak (h : Determined [continuityAtRisk] otherUnit) :
    ¬ Settled naputakStay noOvertime ∧ ¬ Settled noOvertime naputakStay :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := otherUnit)
      ⟨rfl, rfl, rfl, rfl, h continuityAtRisk (List.mem_singleton.mpr rfl)⟩
      (show ¬ (otherUnit.inCantonalInstitution = true ∧ otherUnit.job.especiallyHard = true) by decide))
    (not_moreSpecific_of (t := duringHours) (show noOvertime.scope duringHours from ⟨rfl, rfl⟩)
      (fun h => absurd h.2.2.1 (by decide)))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Within the Naputak: čl. 14 st. 1 forbids the same worker to leave, čl. 5 st. 2 forbids the overtime. The
conditions cross (where the continuity term is met for a worker of another unit), so no rule of the act orders
them. -/
theorem conflict_naputak (h : Determined [continuityAtRisk] witness)
    (h' : Determined [continuityAtRisk] otherUnit) : GenuineConflict naputakStay noOvertime :=
  ⟨witness, collide_naputak h, unsettled_naputak h'⟩

end BihLaw.Findings.Bih0575CrossCheck
