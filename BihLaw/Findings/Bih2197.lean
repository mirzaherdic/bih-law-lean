import BihLaw.Findings.Bih1792

/-!
# BIH-2197: a person convicted of a listed offence may not be appointed head of a primary school, without a limit of time (Tuzlanski kanton, Zakon o osnovnom odgoju i obrazovanju čl. 107 tač. f) vs bars from a conviction last at most ten years after the punishment and never follow a fine or a suspended sentence (FBiH Krivični zakon čl. 119 st. 2, čl. 121 st. 1, čl. 117 st. 2)

Formalized in MH-1598, with the shared model of BIH-1792 (`BihLaw/Findings/Bih1792.lean`), whose module holds the federal norms (Krivični zakon, "KZ",
čl. 117, 118, 119, 120, 121 and 125, quoted there), the three common questions (legal consequence, deletion, reach of the general part), the priority
question and the readings not taken. This module adds what the three Tuzla laws share (BIH-2198 and 2199 use it): the offences, the bar on heads on its
two readings, the general theorems and the controls.

**The cantonal law.** Закон о основном одгоју и образовању, Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, with its amendments to 5/25. No
amendment after 10/20 touched čl. 87 or 107. When the acts consolidated there wrote them is not in the corpus, so `enacted` is left at 0 (not given);
between two legal orders it decides nothing.
* čl. 107: 'За директора школе не може бити именовано лице: а) које је, у складу са чланом 87. овог закона, неподобно за рад с дјецом, … ф) које је
  правоснажно осуђено за неко од кривичних дјела из члана 87. став (1) овог закона, …'
* čl. 87 st. 1: 'За рад са дјецом неподобан је запосленик школе који је правоснажном пресудом осуђен на казну затвора за кривично дјело против уставног
  поретка, против човјечности и међународног права, против живота и тијела, против сполне слободе и морала, против брака и породице, против здравља
  људи, против јавног реда и правног промета, подмићивања или против службене или друге одговорне функције осим ако је наступила рехабилитација по
  посебном закону.'
* čl. 87 st. 5: the article applies accordingly to the head of the school, whom the school board then dismisses.

**The question of this group: are the two limits of čl. 87 (a prison sentence; no rehabilitation) part of item f? No, on its words.**
* Item f refers to 'неко од кривичних дјела из члана 87. став (1)', the *offences*, not to the persons čl. 87 finds unfit. The offences are the kinds
  čl. 87 lists; the prison sentence and the rehabilitation describe the person and the judgment, not the offence.
* Item а already refers to the whole rule of čl. 87, with both limits. If item f had them too, it would bar nobody item а does not bar.
* Against it: on the plain reading item f bars everyone item а bars after such a conviction (`item_a_within_item_f`), so then item а is the idle one. One of
  the two is idle either way, and this argument does not decide; the words of item f do. A stricter rule for heads than for teachers is no absurd result.
* The result turns on it. With both limits read in, nothing collides, after prison or after a fine (`no_collision_if_limits_read_in`). Item а alone is
  therefore no conflict and is not claimed.

**No open term.** The law lists the kinds of offences by the headings of the criminal code; no body judges fitness. The bar is a legal consequence of the
conviction ('не може бити именовано'), closing a function in a legal person (KZ čl. 118 st. 2 tač. a). After prison the conflict stands on the other
reading of that too (`head_after_prison`, for both values of `isConsequence`).

Modelling choices.
* 'Рехабилитација по посебном закону' is KZ čl. 121 st. 1: the punishment is served, remitted or time-barred, and no legal consequence runs any more.
* Witnesses: after prison, serious bodily injury, KZ čl. 172 st. 2, 'kaznom zatvora od jedne do osam godina'; after a fine, light bodily injury, KZ
  čl. 173 st. 1, 'novčanom kaznom ili kaznom zatvora do jedne godine'. Both stand in the chapter 'Krivična djela protiv života i tijela' (XVI), which čl. 87
  lists, and neither is an offence whose conviction is never deleted (čl. 125 st. 4).
* The other cases of item f (an economic offence, a protective measure, reaching pension age) are not claimed.
-/

namespace BihLaw.Findings.Bih2197

open BihLaw Bih1792

/-! ## The bars on heads in the Tuzla laws: the shared shape -/

/-- The kinds of offences čl. 87 st. 1 (and its twins, secondary law čl. 105 st. 1, preschool law čl. 57a st. 1) lists; `other` is any other offence. -/
inductive OffenceKind where
  | constitutionalOrder
  | humanityAndInternationalLaw
  | lifeAndBody
  | sexualFreedomAndMorals
  | marriageAndFamily
  | publicHealth
  | publicOrderAndLegalTransactions
  | bribery
  | officialDuty
  | other
  deriving Repr, DecidableEq

/-- One of the listed offences. -/
def OffenceKind.Listed (k : OffenceKind) : Prop := k ≠ .other

/-- A convicted person who seeks to be head, with the kind of offence of the conviction. -/
structure Candidate where
  person : Case
  offence : OffenceKind
  deriving Repr

/-- A norm on convicted persons, read on candidates: the offence plays no part in it. The two federal norms are used so. -/
def onCandidate (n : Norm Case Decision) : Norm Candidate Decision :=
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

/-- 'ако је наступила рехабилитација по посебном закону': the punishment is served, remitted or time-barred and no legal consequence runs (KZ čl. 121
st. 1, 119 st. 2). -/
def Rehabilitated (c : Case) : Prop := (∃ t, c.monthsSince = some t) ∧ ¬ c.ConsequenceMayRun

/-- The two limits of čl. 87 st. 1: a prison sentence, and no rehabilitation. -/
def WithinLimits (c : Case) : Prop := c.sanction.IsPrison ∧ ¬ Rehabilitated c

/-- The bar on heads after a listed offence. Conditions: the post of head; a final conviction for a listed offence; the conviction not deleted (KZ čl. 125
st. 7); if `limitsReadIn`, also the two limits of the rule on fitness for work with children. Compliant: not appointing the person. -/
def headBar (src : Source) (inForce : Nat) (limitsReadIn : Bool) : Norm Candidate Decision :=
  { source := src
    enacted := inForce
    scope := fun a => a.person.post = .schoolHead ∧ a.offence.Listed ∧ Convicted a.person.sanction ∧ ¬ a.person.Deleted ∧
      (limitsReadIn = true → WithinLimits a.person)
    deontic := .duty fun _ d => d = .shutOut }

/-- Sentenced to six years for serious bodily injury, served eleven years ago, no later offence, no security measure left. -/
def injuryPrison : Candidate := ⟨afterPrison .schoolHead, .lifeAndBody⟩

/-- Fined for light bodily injury, the fine paid a year ago. -/
def injuryFine : Candidate := ⟨afterFine .schoolHead, .lifeAndBody⟩

/-- After prison the bar on its plain reading is in genuine conflict with KZ čl. 121 st. 1, whether or not it is a legal consequence. -/
theorem head_after_prison (isConsequence : Bool) {src : Source} {inForce : Nat} (canton : String) (hj : src.jurisdiction = .canton canton) :
    GenuineConflict (onCandidate (rehabilitationUnder ⟨isConsequence, true⟩)) (headBar src inForce false) := by
  refine ⟨injuryPrison, ⟨⟨⟨rfl, trivial, ⟨132, rfl⟩, rfl⟩, ?_⟩,
    Norm.applies_of_no_exceptions rfl
      ⟨rfl, OffenceKind.noConfusion, by simp [Convicted, injuryPrison, afterPrison], afterPrison_not_deleted _, fun h => Bool.noConfusion h⟩,
    .accept, rfl, fun h => Decision.noConfusion h⟩,
    unsettled_of_order_ne (by show Jurisdiction.fbih ≠ src.jurisdiction; rw [hj]; exact Jurisdiction.noConfusion) id id⟩
  intro e he
  simp only [onCandidate, rehabilitationUnder, List.map_cons, List.map_nil, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · exact Bool.false_ne_true
  · intro h
    have := h.2.2.1 132 rfl
    omega

/-- After a fine the bar on its plain reading is in genuine conflict with KZ čl. 117 st. 2, on the reading that it is a legal consequence. -/
theorem head_after_fine {src : Source} {inForce : Nat} (canton : String) (hj : src.jurisdiction = .canton canton) :
    GenuineConflict (onCandidate noConsequence) (headBar src inForce false) := by
  refine ⟨injuryFine, ⟨⟨⟨rfl, rfl, trivial, rfl⟩, ?_⟩,
    Norm.applies_of_no_exceptions rfl
      ⟨rfl, OffenceKind.noConfusion, by simp [Convicted, injuryFine, afterFine], afterFine_not_deleted _, fun h => Bool.noConfusion h⟩,
    .accept, rfl, fun h => Decision.noConfusion h⟩,
    unsettled_of_order_ne (by show Jurisdiction.fbih ≠ src.jurisdiction; rw [hj]; exact Jurisdiction.noConfusion) id id⟩
  intro e he
  simp only [onCandidate, noConsequence, noConsequenceUnder, List.map_cons, List.map_nil, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  exact Bool.false_ne_true

/-! ### Controls -/

/-- With both limits of the rule on fitness read in, the bar collides with neither federal norm in any situation. This is also the bar of item а, which
refers to the whole rule. -/
theorem no_collision_if_limits_read_in {src : Source} {inForce : Nat} (a : Candidate) :
    ¬ Collide (onCandidate rehabilitation) (headBar src inForce true) a ∧
      ¬ Collide (onCandidate noConsequence) (headBar src inForce true) a := by
  refine ⟨fun ⟨hf, hb, _⟩ => ?_, fun ⟨hf, hb, _⟩ => ?_⟩
  · have hl : WithinLimits a.person := hb.1.2.2.2.2 rfl
    refine hl.2 ⟨hf.1.2.2.1, fun hrun => ?_⟩
    exact hf.2 { source := (byConsequence taken).source, holds := fun a => (byConsequence taken).holds a.person }
      (by simp [onCandidate, rehabilitation, rehabilitationUnder]) ⟨rfl, hrun⟩
  · have h1 : a.person.sanction.NoConsequence := hf.1.2.2.1
    have h2 : a.person.sanction.IsPrison := (hb.1.2.2.2.2 rfl).1
    cases h : a.person.sanction <;> simp_all [Sanction.NoConsequence, Sanction.IsPrison]

/-- Everyone item а bars after a conviction, item f on its plain reading bars too. -/
theorem item_a_within_item_f {src₁ src₂ : Source} {d₁ d₂ : Nat} {a : Candidate} (h : (headBar src₁ d₁ true).applies a) :
    (headBar src₂ d₂ false).applies a :=
  Norm.applies_of_no_exceptions rfl ⟨h.1.1, h.1.2.1, h.1.2.2.1, h.1.2.2.2.1, fun h => Bool.noConfusion h⟩

/-- Once the conviction is deleted the bar no longer applies. -/
theorem no_head_bar_after_deletion {src : Source} {inForce : Nat} {b : Bool} {a : Candidate} (h : a.person.Deleted) :
    ¬ (headBar src inForce b).applies a :=
  fun ha => ha.1.2.2.2.1 h

/-! ## Tuzlanski kanton: heads of primary schools -/

def cantonalSource : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Закон о основном одгоју и образовању",
    gazette := "Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 8/21, 11/21, 22/21, 5/22, 6/22 – presuda Ustavnog suda FBiH U-31/21, 10/22, 11/22, 9/23 – presuda Ustavnog suda FBiH U-25/22, 12/23, 5/25",
    article := "čl. 107" }

/-- TK čl. 107 tač. f (quoted above), on its words. Conditions: to be appointed head of a primary school; a final conviction for an offence of the kinds
čl. 87 st. 1 lists. -/
def cl107f : Norm Candidate Decision := headBar cantonalSource 0 false

/-- The witness in words: a person sentenced to six years of prison for serious bodily injury served the sentence eleven years ago, has no later
conviction, meets every other condition and applies for head of a primary school. The conviction is deleted only after 15 years, so item f bars them; under
KZ čl. 119 st. 2 every ban from the conviction ended a year ago and čl. 121 st. 1 lets them acquire every right. -/
theorem conflict : GenuineConflict (onCandidate rehabilitation) cl107f :=
  head_after_prison true "Tuzlanski" rfl

/-- The commoner case: a teacher fined for light bodily injury paid the fine a year ago. KZ čl. 117 st. 2 lets no legal consequence follow a fine; item f bars
them. -/
theorem conflict_after_fine : GenuineConflict (onCandidate noConsequence) cl107f :=
  head_after_fine "Tuzlanski" rfl

end BihLaw.Findings.Bih2197
