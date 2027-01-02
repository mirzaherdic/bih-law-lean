import BihLaw.Findings.Bih1792

/-!
# BIH-2177: a person convicted of an offence that makes them unsafe or unsuitable for work with children may not be engaged by a primary school, without a limit of time (Bosansko-podrinjski kanton, Zakon o osnovnom odgoju i obrazovanju čl. 75 st. 5) vs bars from a conviction last at most ten years after the punishment and never follow a fine or a suspended sentence (FBiH Krivični zakon čl. 119 st. 2, čl. 121 st. 1, čl. 117 st. 2)

Formalized in MH-1597, with the shared model of BIH-1792 (`BihLaw/Findings/Bih1792.lean`), whose module holds the federal norms (Krivični zakon, "KZ",
čl. 117, 118, 119, 120, 121 and 125, quoted there), the three common questions (legal consequence, deletion, reach of the general part), the priority
question and the readings not taken. This module adds what the bars after an offence **judged to make the person unfit** share (BIH-2180, 2181, 2182 and
2203 use it): the offence beside the person (`Applicant`), the shape of such a bar (`judgedBar`), its two general theorems and its controls.

**The cantonal law.** Закон о основном одгоју и образовању, Službene novine Bosansko-podrinjskog kantona Goražde 5/16 (28. 4. 2016), 9/20, 8/23, 6/25,
in force on the eighth day after publication, 6. 5. 2016 (čl. 113).
* čl. 75 st. 5: 'Лице које је правоснажно осуђено за кривично дјело које, с обзиром на природу тог кривичног дјела, такво лице чини несигурном или на
  други начин неподобном за рад с дјецом, неће бити именовано за наставника, односно упослена у школи.'
* čl. 74 st. 1: teachers and professional associates are chosen in a competition the school board announces.
Čl. 75 names no sentence, no time and no rehabilitation.

**The open term.** The law lists no offence; it describes them, and someone must judge whether an offence fits. The description is an `OpenTerm`, and the
theorems hold only if it is judged met for the witness.

**Does the bar still follow 'po sili zakona' (KZ čl. 117 st. 3)? Yes, here.** The law measures by 'the nature of the offence', not by the person, gives no
body the power to decide, and says 'неће бити': once the offence is of the kind described, the school has no choice. Applying a described condition is
what every authority does with a law; it does not make the bar the school's own decision. Closing the work of a teacher is a consequence of the kind KZ
čl. 118 st. 2 tač. b names ('zabrana sticanja određenih zvanja, poziva ili zanimanja'). Whether so open a description still names 'određena krivična
djela' (čl. 117 st. 1) is not claimed as a defect.

Modelling choices.
* Witnesses: after prison, serious bodily injury, KZ čl. 172 st. 2, 'kaznom zatvora od jedne do osam godina'; after a fine, light bodily injury, KZ
  čl. 173 st. 1. No witness is an offence whose conviction is never deleted (čl. 125 st. 4: sexual abuse of a child, trafficking in children).
* Čl. 75 st. 5 covers every employee of the school; the teaching staff is modelled, the others stand under the same words.
* Only taking a person on is modelled, not ending the employment of one already there.
-/

namespace BihLaw.Findings.Bih2177

open BihLaw Bih1792

/-! ## Bars after an offence judged to make the person unfit: the shared shape -/

/-- The offence of the conviction, as far as the witnesses need it. -/
inductive Offence where
  /-- KZ čl. 172 st. 2. -/
  | seriousBodilyInjury
  /-- KZ čl. 173 st. 1. -/
  | lightBodilyInjury
  /-- KZ čl. 384 (BIH-4010). -/
  | embezzlementInService
  | other
  deriving Repr, DecidableEq

/-- A convicted person who seeks work in a school, with the offence of the conviction. -/
structure Applicant where
  person : Case
  offence : Offence
  deriving Repr

/-- A norm on convicted persons, read on applicants: the offence plays no part in it. The two federal norms are used so. -/
def onApplicant (n : Norm Case Decision) : Norm Applicant Decision :=
  { source := n.source
    enacted := n.enacted
    scope := fun a => n.scope a.person
    exceptions := n.exceptions.map fun e => { source := e.source, holds := fun a => e.holds a.person }
    overrides := n.overrides
    yields := n.yields
    outranks := n.outranks
    deontic := match n.deontic with
      | .duty f => .duty fun a d => f a.person d
      | .permission f => .permission fun a d => f a.person d }

/-- A bar without a limit of time after an offence of the kind `t` describes. Conditions: one of the posts `ps`; a final conviction, whatever the
sanction; the conviction not deleted (KZ čl. 125 st. 7); the open term judged met. Compliant: not taking the person on. -/
def judgedBar (src : Source) (inForce : Nat) (ps : List Post) (t : OpenTerm Applicant) : Norm Applicant Decision :=
  { source := src
    enacted := inForce
    scope := fun a => (a.person.post ∈ ps ∧ Convicted a.person.sanction ∧ ¬ a.person.Deleted) ∧ t.Holds a
    deontic := .duty fun _ d => d = .shutOut }

/-- Sentenced to six years for serious bodily injury, served eleven years ago, no later offence, no security measure left. -/
def injuryPrison (p : Post) : Applicant := ⟨afterPrison p, .seriousBodilyInjury⟩

/-- Fined for light bodily injury, the fine paid a year ago. -/
def injuryFine (p : Post) : Applicant := ⟨afterFine p, .lightBodilyInjury⟩

/-- After prison: if the offence is judged to make the person unfit, the bar is in genuine conflict with KZ čl. 121 st. 1, whether the bar is a legal
consequence of the conviction (`isConsequence = true`) or the school's own decision on a condition of the post (`false`): čl. 121 st. 1 leaves
only security measures and legal consequences as limits. -/
theorem judged_after_prison (isConsequence : Bool) {src : Source} {inForce : Nat} {ps : List Post} {t : OpenTerm Applicant}
    (canton : String) (hj : src.jurisdiction = .canton canton) (p : Post) (hp : p ∈ ps) (h : Determined [t] (injuryPrison p)) :
    GenuineConflict (onApplicant (rehabilitationUnder ⟨isConsequence, true⟩)) (judgedBar src inForce ps t) := by
  refine ⟨injuryPrison p, ⟨⟨⟨rfl, trivial, ⟨132, rfl⟩, rfl⟩, ?_⟩,
    Norm.applies_of_no_exceptions rfl
      ⟨⟨hp, by simp [Convicted, injuryPrison, afterPrison], afterPrison_not_deleted p⟩, h _ (List.Mem.head _)⟩,
    .accept, rfl, fun h => Decision.noConfusion h⟩,
    unsettled_of_order_ne (by show Jurisdiction.fbih ≠ src.jurisdiction; rw [hj]; exact Jurisdiction.noConfusion) id id⟩
  intro e he
  simp only [onApplicant, rehabilitationUnder, List.map_cons, List.map_nil, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · exact Bool.false_ne_true
  · intro h
    have := h.2.2.1 132 rfl
    omega

/-- After a fine: if the offence is judged to make the person unfit, the bar is in genuine conflict with KZ čl. 117 st. 2, on the reading that the bar is
a legal consequence. -/
theorem judged_after_fine {src : Source} {inForce : Nat} {ps : List Post} {t : OpenTerm Applicant}
    (canton : String) (hj : src.jurisdiction = .canton canton) (p : Post) (hp : p ∈ ps) (h : Determined [t] (injuryFine p)) :
    GenuineConflict (onApplicant noConsequence) (judgedBar src inForce ps t) := by
  refine ⟨injuryFine p, ⟨⟨⟨rfl, rfl, trivial, rfl⟩, ?_⟩,
    Norm.applies_of_no_exceptions rfl
      ⟨⟨hp, by simp [Convicted, injuryFine, afterFine], afterFine_not_deleted p⟩, h _ (List.Mem.head _)⟩,
    .accept, rfl, fun h => Decision.noConfusion h⟩,
    unsettled_of_order_ne (by show Jurisdiction.fbih ≠ src.jurisdiction; rw [hj]; exact Jurisdiction.noConfusion) id id⟩
  intro e he
  simp only [onApplicant, noConsequence, noConsequenceUnder, List.map_cons, List.map_nil, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  exact Bool.false_ne_true

/-! ### Controls -/

/-- If the bar were the school's own decision and no legal consequence, KZ čl. 117 st. 2 would not reach it: the case after a fine falls. -/
theorem no_conflict_after_fine_if_own_decision (n : Norm Applicant Decision) :
    ¬ GenuineConflict (onApplicant (noConsequenceUnder ⟨false, true⟩)) n :=
  fun ⟨_, h, _⟩ => Bool.false_ne_true h.1.1.2.1

/-- An offence not judged to make the person unfit brings no bar. -/
theorem no_bar_if_not_judged {src : Source} {inForce : Nat} {ps : List Post} {t : OpenTerm Applicant} {a : Applicant}
    (h : ¬ t.Holds a) : ¬ (judgedBar src inForce ps t).applies a :=
  fun ha => h ha.1.2

/-- Once the conviction is deleted the bar no longer applies. -/
theorem judged_no_bar_after_deletion {src : Source} {inForce : Nat} {ps : List Post} {t : OpenTerm Applicant} {a : Applicant}
    (h : a.person.Deleted) : ¬ (judgedBar src inForce ps t).applies a :=
  fun ha => ha.1.1.2.2 h

/-- If whoever judges found a person unfit only while KZ lets a legal consequence run, nothing would collide: the texts can be honoured together by the
way the term is applied, but the cantonal text does not ask for it. -/
theorem no_collision_if_judged_within_limits {src : Source} {inForce : Nat} {ps : List Post} {t : OpenTerm Applicant}
    (hw : ∀ a, t.Holds a → a.person.ConsequenceMayRun) (a : Applicant) :
    ¬ Collide (onApplicant rehabilitation) (judgedBar src inForce ps t) a ∧
      ¬ Collide (onApplicant noConsequence) (judgedBar src inForce ps t) a := by
  refine ⟨fun ⟨hf, hb, _⟩ => ?_, fun ⟨hf, hb, _⟩ => ?_⟩
  · exact hf.2 { source := (byConsequence taken).source, holds := fun a => (byConsequence taken).holds a.person }
      (by simp [onApplicant, rehabilitation, rehabilitationUnder]) ⟨rfl, hw a hb.1.2⟩
  · have h1 : a.person.sanction.NoConsequence := hf.1.2.2.1
    have h2 : a.person.sanction.IsPrison := (hw a hb.1.2).1
    cases h : a.person.sanction <;> simp_all [Sanction.NoConsequence, Sanction.IsPrison]

/-! ## Bosansko-podrinjski kanton: primary schools -/

def cantonalSource : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Закон о основном одгоју и образовању",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 5/16, 9/20, 8/23, 6/25", article := "čl. 75 st. 5" }

/-- The description of the offence in čl. 75 st. 5. -/
def unsafeForChildren : OpenTerm Applicant :=
  { term := "кривично дјело које, с обзиром на природу тог кривичног дјела, такво лице чини несигурном или на други начин неподобном за рад с дјецом"
    source := cantonalSource
    decidedBy := "the school that takes the person on, under inspection and court review; the law names no body for it"
    why := "the law lists no offences and gives no measure beyond the nature of the offence" }

/-- BPK čl. 75 st. 5 (quoted above). Conditions: to be appointed teacher or employed in a primary school; a final conviction; an offence that by its
nature makes the person unsafe or otherwise unsuitable for work with children. -/
def cl75 : Norm Applicant Decision := judgedBar cantonalSource 20160506 [.primaryTeaching] unsafeForChildren

/-- The witness in words: a teacher sentenced to six years of prison for serious bodily injury served the sentence eleven years ago, has no later
conviction, meets every other condition and applies to a primary school, which finds that the offence makes them unsuitable for work with children. The
conviction is deleted only after 15 years, so čl. 75 st. 5 bars them; under KZ čl. 119 st. 2 every ban from the conviction ended a year ago and čl. 121
st. 1 lets them acquire every right. -/
theorem conflict (h : Determined [unsafeForChildren] (injuryPrison .primaryTeaching)) : GenuineConflict (onApplicant rehabilitation) cl75 :=
  judged_after_prison true "Bosansko-podrinjski" rfl .primaryTeaching (by decide) h

/-- A teacher fined for light bodily injury paid the fine a year ago, and the school finds the same. KZ čl. 117 st. 2 lets no legal consequence follow a
fine; čl. 75 st. 5 bars them. -/
theorem conflict_after_fine (h : Determined [unsafeForChildren] (injuryFine .primaryTeaching)) :
    GenuineConflict (onApplicant noConsequence) cl75 :=
  judged_after_fine "Bosansko-podrinjski" rfl .primaryTeaching (by decide) h

end BihLaw.Findings.Bih2177
