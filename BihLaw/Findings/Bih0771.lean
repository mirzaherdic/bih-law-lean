import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0771: the Prostorni plan Bosne i Hercegovine 1981–2000 once the cantonal spatial plan is adopted and the federal one is not: ceases to apply for the Canton's area (SBK Zakon o prostornom uređenju čl. 113) vs applies until the federal plan is adopted (FBiH Zakon o prostornom planiranju i korištenju zemljišta čl. 115 st. 1)

Srednjobosanski kanton: Zakon o prostornom uređenju (Službene novine Srednjobosanskog kantona 11/14, 1/25; 1/25 applied in
`corpus/`, not an official consolidation; 1/25 did not touch čl. 113). Federation: Zakon o prostornom planiranju i korištenju
zemljišta na nivou Federacije Bosne i Hercegovine (Službene novine Federacije BiH 2/06, 72/07, 32/08, 4/10, 13/10, 45/10, 85/21,
92/21, 72/24; amendments applied in `corpus/`). Formalized in MH-782.

**What the witness assumes.** That the cantonal plan has been adopted and the Prostorni plan Federacije has not. `corpus/` does
not show either fact. The theorem says that the two provisions collide whenever the cantonal plan comes first; it does not say
that this is the state of affairs today.

**What the federal rule keeps the old plan for.** čl. 115 st. 1 lets the old plan stand in until the Prostorni plan Federacije is
adopted. Two readings, `Reach`:
* `.wholePlan`: the whole old plan applies, as worded ('primjenjuje se Prostorni plan Bosne i Hercegovine …'), limited only by
  the Constitution of the Federation.
* `.federalMatters`: only for what the federal plan would govern, matters of significance for the Federation (čl. 10 st. 2,
  čl. 115 st. 2).

The conflict is proved on both (`conflict`, `conflict_federalMatters`): the cantonal rule ends the old plan's application 'u
dijelu koji se odnosi na područje Kantona', the whole of it, with no exception for matters of significance for the Federation. That
the cantonal plan takes over the determinations of the planning documents 'na nivou Federacije' (ZPU čl. 20 st. 1) does not make
the old plan apply; it says what the cantonal plan contains.

Why the two cannot both be honoured. 'Prestaje se primjenjivati' and 'primjenjuje se' speak of one act: a body bringing the old
plan's determination for the Canton's area to bear on its decision. The federal rule matters there because a plan of a wider
area prevails over one of a narrower area that is not in harmony with it (FBiH čl. 28 st. 1). 'Prestaje se primjenjivati' is read
as a rule that the plan is no longer applied, not as leave to go on applying it.

Why no reconciling rule decides: two legal orders, so *lex specialis* and *lex posterior* do not order the norms
(`unsettled_of_order_ne`); no text yields: 'Do donošenja Prostornog plana Federacije' names only the federal plan. FBiH čl. 116a
obliges the cantons to harmonise their laws and does not say which norm applies until they do.
-/

namespace BihLaw.Findings.Bih0771

open BihLaw

/-- What the old plan's determination is about. -/
inductive Matter where
  /-- Of significance for the Federation (for example a corridor of trunk infrastructure). -/
  | federal
  /-- Any other matter. -/
  | other
  deriving DecidableEq, Repr

/-- A decision or opinion of a body on a use of space on which the old plan has a determination. -/
structure Case where
  /-- The space lies in the area of Srednjobosanski kanton. -/
  inCanton : Bool
  /-- The Assembly has adopted the Prostorni plan Kantona (ZPU čl. 20). -/
  cantonalPlanAdopted : Bool
  /-- The Prostorni plan Federacije has been adopted. -/
  federalPlanAdopted : Bool
  matter : Matter
  deriving Repr

/-- What the body does with the old plan's determination. -/
inductive Treatment where
  | applies
  | leavesAside
  deriving DecidableEq, Repr

def fbihSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 2/06, 72/07, 32/08, 4/10, 13/10, 45/10, 85/21, 92/21, 72/24", article := article }

/-- FBiH čl. 115 st. 1: the part of the old plan in question is not contrary to the Constitution of the Federation. -/
def constitutional : OpenTerm Case :=
  { term := "u dijelu koji nije u suprotnosti sa Ustavom Federacije"
    source := fbihSource "čl. 115 st. 1"
    decidedBy := "the body applying the plan, under court review"
    why := "the act does not list the parts of the plan that are contrary to the Constitution" }

/-- ZPU čl. 113: "Usvajanjem prostornoga plana Kantona (član 20. ovoga zakona) prestaje se primjenjivati Prostorni plan Bosne i
Hercegovine za period od 1981. do 2000. godine (…), u dijelu koji se odnosi na područje Kantona."

Conditions encoded: the cantonal plan is adopted; the space is in the Canton. Compliant: the old plan is not applied. -/
def ceases : Norm Case Treatment :=
  { source := { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o prostornom uređenju",
                gazette := "Službene novine Srednjobosanskog kantona 11/14, 1/25", article := "čl. 113" }
    scope := fun s => s.cantonalPlanAdopted = true ∧ s.inCanton = true
    deontic := .duty fun _ c => c = .leavesAside }

/-- The two readings of what FBiH čl. 115 st. 1 keeps the old plan for (see the header). -/
inductive Reach where
  | wholePlan
  | federalMatters
  deriving DecidableEq, Repr

def Reach.covers : Reach → Case → Prop
  | .wholePlan, _ => True
  | .federalMatters, s => s.matter = .federal

/-- FBiH čl. 115 st. 1: "Do donošenja Prostornog plana Federacije primjenjuje se Prostorni plan Bosne i Hercegovine za period
od 1981. do 2000. godine u dijelu koji nije u suprotnosti sa Ustavom Federacije."

Conditions encoded: no Prostorni plan Federacije yet; the part is not contrary to the Constitution (open term); the reach `r`.
The adoption of a cantonal plan is no condition. Compliant: the old plan is applied. -/
def stillApplies (r : Reach) : Norm Case Treatment :=
  { source := fbihSource "čl. 115 st. 1"
    scope := fun s => s.federalPlanAdopted = false ∧ constitutional.Holds s ∧ r.covers s
    deontic := .duty fun _ c => c = .applies }

/-- Wherever both provisions govern, the conflict is genuine. -/
theorem genuine_of (r : Reach) (s : Case) (h : ceases.scope s) (hf : (stillApplies r).scope s) :
    GenuineConflict ceases (stillApplies r) :=
  ⟨s, ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl hf,
      fun _ hc => Treatment.noConfusion (hc.1.symm.trans hc.2)⟩,
    unsettled_of_order_ne (fun e => Jurisdiction.noConfusion e) (fun h => h) (fun h => h)⟩

/-- Witness: a corridor of trunk infrastructure in the Canton, the cantonal plan adopted, the federal one not. It falls under
FBiH čl. 115 st. 1 on either reading. -/
def corridor : Case :=
  { inCanton := true, cantonalPlanAdopted := true, federalPlanAdopted := false, matter := .federal }

/-- The witness in words: the Assembly has adopted the Prostorni plan Kantona, there is no Prostorni plan Federacije yet, and the
cantonal Ministry has to give its opinion on a road corridor in the Canton for which the 1981–2000 plan has a determination
not contrary to the Constitution. FBiH čl. 115 st. 1 has the old plan applied; ZPU čl. 113 has it no longer applied. -/
theorem conflict (h : Determined [constitutional] corridor) : GenuineConflict ceases (stillApplies .wholePlan) :=
  genuine_of _ corridor ⟨rfl, rfl⟩ ⟨rfl, h _ (List.mem_singleton.mpr rfl), trivial⟩

/-- The same where FBiH čl. 115 st. 1 keeps the old plan only for matters of significance for the Federation. -/
theorem conflict_federalMatters (h : Determined [constitutional] corridor) :
    GenuineConflict ceases (stillApplies .federalMatters) :=
  genuine_of _ corridor ⟨rfl, rfl⟩ ⟨rfl, h _ (List.mem_singleton.mpr rfl), rfl⟩

/-- Control: no collision before the cantonal plan is adopted. -/
theorem no_collision_before (r : Reach) (s : Case) (h : s.cantonalPlanAdopted = false) :
    ¬ Collide ceases (stillApplies r) s := by
  intro ⟨⟨⟨hc, _⟩, _⟩, _, _⟩
  rw [h] at hc
  exact Bool.noConfusion hc

/-- Control: no collision once the Prostorni plan Federacije is adopted. -/
theorem no_collision_federalPlan (r : Reach) (s : Case) (h : s.federalPlanAdopted = true) :
    ¬ Collide ceases (stillApplies r) s := by
  intro ⟨_, ⟨⟨hf, _⟩, _⟩, _⟩
  rw [h] at hf
  exact Bool.noConfusion hf

/-- Control: on the narrow reading, no collision on a matter without significance for the Federation. -/
theorem no_collision_other (s : Case) (h : s.matter = .other) : ¬ Collide ceases (stillApplies .federalMatters) s := by
  intro ⟨_, ⟨⟨_, _, hm⟩, _⟩, _⟩
  have hm' : s.matter = .federal := hm
  rw [h] at hm'
  exact Matter.noConfusion hm'

end BihLaw.Findings.Bih0771
