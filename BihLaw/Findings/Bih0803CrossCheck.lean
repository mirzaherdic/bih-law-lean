import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0803, cross-check (MH-1140)

Second formalization, written without reading `BihLaw.Findings.Bih0803` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1140 and the texts in
`corpus/canton-zapadnohercegovacki/zakon-o-unutarnjim-poslovima/` and
`corpus/fbih/zakon-o-unutrasnjim-poslovima-federacije-bosne-i-hercegovine/`.

**The texts.**

* Županija Zapadnohercegovačka, Zakon o unutarnjim poslovima, čl. 9: "U slučaju sukoba ovlasti između
  Ministarstva i Ministarstva Federacije ako je neophodno hitno postupanje, do odluke Vlade Federacije
  primjenjivat će se odluka koju donese ministar unutarnjih poslova u Vladi Županije Zapadnohercegovačke".
  'Ministarstvo' is the canton's ministry of internal affairs (čl. 1).
* FBiH, Zakon o unutrašnjim poslovima, čl. 6 st. 1: "U slučaju sukoba nadležnosti u obavljanju poslova iz
  člana 3. st. (2) i (3) ovog zakona između Federalnog ministarstva i kantonalnog ministarstva, Ustavni sud
  Federacije Bosne i Hercegovine riješit će to svojom odlukom."; st. 2: "Ako je potrebno hitno postupiti radi
  sprečavanja nastanka neotklonjivih štetnih posljedica, do odluke Ustavnog suda Federacije Bosne i Hercegovine
  primjenjivat će se odluka koju donese ministar." 'Ministar' is the federal minister (čl. 3 st. 3).

**Same situation.** Both provisions speak of a conflict of competence between the same two ministries. Čl. 9
names no matter; čl. 6 is limited to the matters of its čl. 3 st. 2 (the joint competences: personal names,
registers, security agencies, fire inspection, …) and st. 3 (matters in which federal regulations are made and
the Federal Ministry instructs and coordinates). A conflict about a joint matter falls under both. Federal law
binds the cantonal ministry here in terms ('kantonalnog ministarstva').

**What each requires.** Until the named body decides, the named minister's decision 'primjenjivat će se'. What
a decision settles for the time being is which ministry performs the disputed task (`Performer`); applying it
is having that ministry perform it. If the two ministers decide alike nothing collides
(`no_collision_of_same`); if each keeps the task for its own ministry, only one decision can be applied.

**When it ends.** Čl. 9: at the decision of the Government of the Federation. Čl. 6 st. 2: at the decision of
the Constitutional Court. The collision needs neither to have been given (`witness`).

**Open terms.** 'neophodno hitno postupanje' and 'potrebno hitno postupiti radi sprečavanja nastanka
neotklonjivih štetnih posljedica' are judged by the body acting; the theorem takes both as hypotheses.

**Priority.** Two laws of two legal orders: neither specialis nor posterior reaches across, and neither text
yields to the other. Cantonal čl. 36 st. 1 (relations with the Federal Ministry 'sukladno Ustavu Federacije,
Ustavu županija, županijskim i drugim propisima, ovom Zakonu') names no federal law as prevailing and itself
points back to 'ovom Zakonu'. No reconciling rule applies.
-/

namespace BihLaw.Findings.Bih0803CrossCheck

open BihLaw

/-- Which matter the conflict of competence is about, by čl. 3 of the federal law. -/
inductive Matter where
  /-- čl. 3 st. 2, "iz zajedničke nadležnosti Federacije i kantona" -/
  | joint
  /-- čl. 3 st. 3, matters of st. 2 in which federal regulations are made and the Federal Ministry instructs
  and coordinates -/
  | coordinated
  /-- any other matter (čl. 3 st. 1, or outside čl. 3) -/
  | other
  deriving DecidableEq

/-- The ministry that performs the disputed task. -/
inductive Performer where
  | cantonalMinistry
  | federalMinistry
  deriving DecidableEq

structure Situation where
  /-- a conflict of competence between the ministry of Županija Zapadnohercegovačka and the Federal Ministry -/
  conflictOfCompetence : Bool
  matter : Matter
  /-- the cantonal minister's decision, if given -/
  cantonalDecision : Option Performer
  /-- the federal minister's decision, if given -/
  federalDecision : Option Performer
  /-- "do odluke Vlade Federacije": that decision has been given -/
  governmentDecided : Bool
  /-- "do odluke Ustavnog suda Federacije": that decision has been given -/
  courtDecided : Bool

/-- What is done meanwhile: the ministry that performs the disputed task. -/
structure Conduct where
  performedBy : Performer

def cantonalLaw (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o unutarnjim poslovima",
    gazette := "Narodne novine Županije Zapadnohercegovačke 12/03, 1/04 (ispravka), 16/08, 14/16, 15/21",
    article }

def federalLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o unutrašnjim poslovima Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 81/14", article }

def urgentCantonal : OpenTerm Situation :=
  { term := "neophodno hitno postupanje"
    source := cantonalLaw "čl. 9"
    decidedBy := "the cantonal minister of internal affairs, who takes the interim decision"
    why := "whether urgent action is necessary is an assessment of the case; the law gives no measure" }

def urgentFederal : OpenTerm Situation :=
  { term := "potrebno hitno postupiti radi sprečavanja nastanka neotklonjivih štetnih posljedica"
    source := federalLaw "čl. 6 st. 2"
    decidedBy := "the federal minister of internal affairs, who takes the interim decision"
    why := "urgency and irreparable harm are an assessment of the case; the law gives no measure" }

/-- Cantonal čl. 9. Conditions: "U slučaju sukoba ovlasti između Ministarstva i Ministarstva Federacije";
"ako je neophodno hitno postupanje"; "do odluke Vlade Federacije"; a decision the cantonal minister has
given ("odluka koju donese ministar"). Content: that decision is applied. -/
def cantonalInterim : Norm Situation Conduct :=
  { source := cantonalLaw "čl. 9"
    enacted := 20040108
    scope := fun s => s.conflictOfCompetence = true ∧ urgentCantonal.Holds s ∧
      s.governmentDecided = false ∧ s.cantonalDecision.isSome = true
    deontic := .duty fun s c => s.cantonalDecision = some c.performedBy }

/-- Federal čl. 6 st. 2 with st. 1. Conditions: a conflict of competence "u obavljanju poslova iz člana 3.
st. (2) i (3)" between the Federal Ministry and a cantonal ministry; "potrebno hitno postupiti radi
sprečavanja nastanka neotklonjivih štetnih posljedica"; "do odluke Ustavnog suda Federacije"; a decision the
federal minister has given. Content: that decision is applied. In force 11 October 2014 (81/14 of 3 October
2014, čl. 103). -/
def federalInterim : Norm Situation Conduct :=
  { source := federalLaw "čl. 6 st. 2"
    enacted := 20141011
    scope := fun s => s.conflictOfCompetence = true ∧ (s.matter = .joint ∨ s.matter = .coordinated) ∧
      urgentFederal.Holds s ∧ s.courtDecided = false ∧ s.federalDecision.isSome = true
    deontic := .duty fun s c => s.federalDecision = some c.performedBy }

/-- An urgent dispute on a joint matter: each minister has decided that its own ministry performs the task;
neither the Government of the Federation nor the Constitutional Court has decided. -/
def witness : Situation :=
  { conflictOfCompetence := true, matter := .joint, cantonalDecision := some .cantonalMinistry,
    federalDecision := some .federalMinistry, governmentDecided := false, courtDecided := false }

theorem unsettled : ¬ Settled cantonalInterim federalInterim ∧ ¬ Settled federalInterim cantonalInterim :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- Wherever both govern and the two ministers have decided differently, the norms collide. -/
theorem collide_of_different (s : Situation) (ha : cantonalInterim.applies s)
    (hb : federalInterim.applies s) (hne : s.cantonalDecision ≠ s.federalDecision) :
    Collide cantonalInterim federalInterim s :=
  ⟨ha, hb, fun _ h => hne (h.1.trans h.2.symm)⟩

/-- The control: ministers who decide alike leave a conduct that applies both decisions. -/
theorem no_collision_of_same (s : Situation) (h : s.cantonalDecision = s.federalDecision) :
    ¬ Collide cantonalInterim federalInterim s := by
  intro ⟨ha, _, hc⟩
  obtain ⟨p, hp⟩ := Option.isSome_iff_exists.mp ha.1.2.2.2
  exact hc ⟨p⟩ ⟨hp, h.symm.trans hp⟩

/-- Nor do they collide once the Government of the Federation has decided. -/
theorem no_collision_after_government (s : Situation) (h : s.governmentDecided = true) :
    ¬ Collide cantonalInterim federalInterim s := by
  intro ⟨ha, _⟩
  have := ha.1.2.2.1
  rw [h] at this
  cases this

/-- In an urgent dispute on a joint matter (`witness`), čl. 9 has the cantonal minister's decision applied
and čl. 6 st. 2 the federal minister's; they give the task to different ministries. It falls under čl. 9 as
a conflict between the two ministries that the Government has not decided, and under čl. 6 as one on a matter
of čl. 3 st. 2 that the Constitutional Court has not decided. It rests on both bodies finding the matter
urgent in their article's sense. -/
theorem conflict (h : Determined [urgentCantonal, urgentFederal] witness) :
    GenuineConflict cantonalInterim federalInterim := by
  have h1 : urgentCantonal.Holds witness := h _ (by simp)
  have h2 : urgentFederal.Holds witness := h _ (by simp)
  exact ⟨witness,
    collide_of_different witness
      (Norm.applies_of_no_exceptions rfl ⟨rfl, h1, rfl, rfl⟩)
      (Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl, h2, rfl, rfl⟩)
      (by decide),
    unsettled⟩

end BihLaw.Findings.Bih0803CrossCheck
