import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1502: Appeal against a decision of a Zapadnohercegovački kanton inspector that applies a federal or state law: decided by the cantonal ministry (Zakon o inspekcijama čl. 152 st. 2) vs by the director of the Federal Inspection Administration (FBiH Zakon o inspekcijama čl. 137 st. 2)

Formalized in MH-1062. Cantonal law ("ZIŽ"): Narodne novine Županije Zapadnohercegovačke 4/09, 12/25 (12/25 applied in `corpus/`, no
official consolidation). Federal law ("ZI"): Službene novine Federacije BiH 73/14 with the judgment U-1/15 (19/17), which did not touch
čl. 137. The same family as BIH-0461 (Županija Posavska, health) and BIH-1188 (this canton, education).

ZIŽ čl. 152 st. 2: 'O žalbi rješava županijsko ministarstvo iz upravne oblasti na koju se odnosi inspekcijski nadzor ako zakonom nije
određeno da o žalbi rješava drugo županijsko tijelo uprave.' ZI čl. 137 st. 2: 'O žalbi na rješenje i zaključak kantonalnog inspektora
koje je doneseno po federalnim ili propisima BiH rješava direktor Federalne uprave.'

**Both govern.** The canton's inspectors also apply federal laws: ZIŽ čl. 60 st. 1 tač. b (environment: 'provođenje federalnih zakona i
drugih federalnih propisa, u dijelu koji je prenesen u nadležnost Županije'), čl. 19 st. 1 tač. r. ZIŽ čl. 152 makes no difference by the
law applied. ZI čl. 137 st. 2 names the cantonal inspector, so the question which other articles of ZI part VII bind the cantonal
inspector does not arise. The Županijska uprava is the canton's general inspection body (ZIŽ čl. 18), an 'organ nadležan za obavljanje
inspekcijskih poslova' in the sense of ZI čl. 6 st. 1, not an inspection organised otherwise under a special law; the doubt of
BIH-1188 is not present here.

**No clause orders them.** ZIŽ čl. 152 st. 2 gives way only to a law naming 'drugo županijsko tijelo uprave' (an exception below); the
federal director is no cantonal body. ZI čl. 137 st. 2, unlike st. 1 and 3, has no proviso. ZIŽ čl. 188 is about cantonal laws only.
Two legal orders: `unsettled_of_order_ne`.

**ZUP** (2/98, 48/99, 61/22) čl. 224 st. 4 sends appeals against decisions made under federal laws to 'nadležni federalni organ uprave',
also no cantonal ministry (`conflict_zup`); st. 1 leaves decisions under cantonal laws to the canton (`no_collision_cantonal_law`).
-/

namespace BihLaw.Findings.Bih1502

/-- A decision ('rješenje') or appealable conclusion of an inspector of the Županijska uprava za inspekcijske poslove. -/
structure Decision where
  /-- Made by an inspector of the Županijska uprava (ZIŽ čl. 2 tač. a), a cantonal inspector in the sense of ZI. -/
  cantonalInspector : Bool
  /-- Made under a federal law or other federal regulation. -/
  underFederalLaw : Bool
  /-- Made under a regulation of BiH. -/
  underStateLaw : Bool
  /-- A law names another cantonal body of administration to decide the appeal (ZIŽ čl. 152 st. 2). -/
  otherCantonalBodyNamed : Bool
  appealed : Bool
  deriving Repr

/-- The body that decides the appeal. -/
inductive Body where
  | cantonalMinistry
  | otherCantonalBody
  | federalDirector
  | otherFederalBody
  deriving DecidableEq, Repr

/-- The body is a federal one ('federalni organ uprave'). -/
def Body.Federal : Body → Prop
  | .federalDirector | .otherFederalBody => True
  | _ => False

def zizSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o inspekcijama Županije Zapadnohercegovačke",
    gazette := "Narodne novine Županije Zapadnohercegovačke 4/09, 12/25", article }

def ziSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o inspekcijama Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 73/14, 19/17 (odluka Ustavnog suda FBiH)", article }

def zupSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article }

/-- '… ako zakonom nije određeno da o žalbi rješava drugo županijsko tijelo uprave' (ZIŽ čl. 152 st. 2). -/
def otherBody : Exception Decision :=
  { source := zizSource "čl. 152 st. 2"
    holds := fun d => d.otherCantonalBodyNamed = true }

/-- ZIŽ čl. 152 st. 2 (quoted above; st. 4 extends it to appealable conclusions). Conditions: an appeal against a decision of a
cantonal inspector, whatever law it applies. Compliant: the cantonal ministry of the field decides it. -/
def ministryDecides : Norm Decision Body :=
  { source := zizSource "čl. 152 st. 2"
    scope := fun d => d.cantonalInspector = true ∧ d.appealed = true
    exceptions := [otherBody]
    deontic := .duty fun _ b => b = .cantonalMinistry }

/-- ZI čl. 137 st. 2 (quoted above). Conditions: an appeal against a cantonal inspector's decision made under federal regulations or
those of BiH. Compliant: the director of the Federal Administration decides it. -/
def directorDecides : Norm Decision Body :=
  { source := ziSource "čl. 137 st. 2"
    scope := fun d => d.cantonalInspector = true ∧ (d.underFederalLaw = true ∨ d.underStateLaw = true) ∧ d.appealed = true
    deontic := .duty fun _ b => b = .federalDirector }

/-- ZUP čl. 224 st. 4: 'O žalbi protiv prvostepenih rješenja kantonalnih organa uprave i kantonalnih ustanova donesenih na osnovu
federalnih zakona i drugih federalnih propisa rješavaju nadležni federalni organ uprave odnosno federalna ustanova iz odgovarajuće
upravne oblasti.' Conditions: an appeal against a cantonal body's decision under federal law (not state law). Compliant: a federal
body decides it. -/
def federalBodyDecides : Norm Decision Body :=
  { source := zupSource "čl. 224 st. 4"
    scope := fun d => d.cantonalInspector = true ∧ d.underFederalLaw = true ∧ d.appealed = true
    deontic := .duty fun _ b => b.Federal }

theorem ministry_applies {d : Decision} (hi : d.cantonalInspector = true) (ho : d.otherCantonalBodyNamed = false)
    (ha : d.appealed = true) : ministryDecides.applies d := by
  refine ⟨⟨hi, ha⟩, ?_⟩
  intro e he
  simp only [ministryDecides, List.mem_singleton] at he
  subst he
  exact fun h => Bool.noConfusion (ho.symm.trans h)

/-- Every appealed decision under federal or state law for which no law names another cantonal body. -/
theorem collide_of (d : Decision) (hi : d.cantonalInspector = true) (hf : d.underFederalLaw = true ∨ d.underStateLaw = true)
    (ho : d.otherCantonalBodyNamed = false) (ha : d.appealed = true) : Collide ministryDecides directorDecides d :=
  ⟨ministry_applies hi ho ha, Norm.applies_of_no_exceptions rfl ⟨hi, hf, ha⟩,
    fun _ ⟨h1, h2⟩ => Body.noConfusion (h1.symm.trans h2)⟩

/-- The canton's environmental inspector orders a company in Široki Brijeg to carry out a measure under a federal environmental law
whose supervision is transferred to the canton (ZIŽ čl. 60 st. 1 tač. b). The company appeals within eight days. -/
def witness : Decision :=
  { cantonalInspector := true, underFederalLaw := true, underStateLaw := false, otherCantonalBodyNamed := false, appealed := true }

/-- Under ZIŽ čl. 152 st. 2 the cantonal ministry decides the witness's appeal; under ZI čl. 137 st. 2 the director of the Federal
Administration does, because the inspector applied a federal law. One appeal cannot be decided by both. -/
theorem conflict : GenuineConflict ministryDecides directorDecides :=
  ⟨witness, collide_of witness rfl (.inl rfl) rfl rfl,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The same appeal under ZUP čl. 224 st. 4: a federal body decides it, not the cantonal ministry. -/
theorem conflict_zup : GenuineConflict ministryDecides federalBodyDecides :=
  ⟨witness, ⟨ministry_applies rfl rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    fun b ⟨h1, h2⟩ => by
      have e : b = Body.cantonalMinistry := h1
      subst e
      exact h2⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: the two federal provisions agree. -/
theorem federal_texts_agree (d : Decision) : ¬ Collide directorDecides federalBodyDecides d :=
  fun ⟨_, _, h⟩ => h .federalDirector ⟨rfl, trivial⟩

/-- Control: a decision under cantonal law alone. -/
theorem no_collision_cantonal_law (d : Decision) (hf : d.underFederalLaw = false) (hs : d.underStateLaw = false) :
    ¬ Collide ministryDecides directorDecides d := by
  intro ⟨_, hb, _⟩
  rcases hb.1.2.1 with h | h
  · exact Bool.noConfusion (hf.symm.trans h)
  · exact Bool.noConfusion (hs.symm.trans h)

end BihLaw.Findings.Bih1502
