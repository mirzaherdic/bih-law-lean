import BihLaw.Defeasible

/-!
# BIH-3047: who inspects fire protection in protected areas of natural and cultural heritage, FBiH Zakon o zaštiti od požara i vatrogastvu: the inspectors of that field (čl. 157 st. 1) or the ministries of the interior (čl. 151)

Formalized in MH-2118. Službene novine Federacije BiH 64/09, 77/25 (77/25 replaced only čl. 112 and 114).

**The text.**
* čl. 157 st. 1: 'Inspekcijski nadzor nad provođenjem mjera zaštite od požara u šumama i na šumskom zemljištu obavljaju šumarski inspektori, na poljoprivrednom zemljištu obavljaju poljoprivredni inspektori, a za zaštićena područja
  prirodnog i kulturno - istorijskog nasljeđa nadzor vrše inspektori iz te oblasti po propisima kojima su uređene inspekcije u tim oblastima.'
* čl. 151 st. 1: the federal ministry of the interior inspects 'nad provođenjem mjera zaštite od požara u pravnim licima i drugim institucijama … u sljedećim oblastima: … 10) pravnim licima i državnim organima i drugim institucijama
  kojima je povjereno na upravljanje područje prirodnog i kulturno - istorijskog naslijeđa od značaja za Federaciju'; st. 2 tač. 7: the cantonal one, where the area is 'od značaja za kanton, općinu i grad'.
* čl. 150 st. 1: the ministries of the interior inspect 'osim u pitanjima koja su u čl. 145. i 148. ovog zakona, stavljena u nadležnost inspekcije … uprave civilne zaštite'. It leaves out those two articles and not čl. 157.

**Modelling choices.**
* Situation: a fire protection measure to be ordered, with the place and the person it is ordered to. Conduct: which inspectorate decides on it at first instance.
* **Are the competences exclusive?** As in BIH-3046: not for the visit; for the decision this is an inference from the FBiH Zakon o upravnom postupku (2/98, 48/99, 61/22) čl. 20 st. 1 and 34 st. 1, 2, by which one matter has one
  competent body, and from čl. 157 itself, which names other inspectors than the rest of the chapter for the same supervision. Without it nothing collides (`no_collision_if_both_may`).
* **Priority.** One act, no clause. čl. 157 goes by the place, čl. 151 by the person: čl. 157 also covers areas nobody manages, čl. 151 also the manager's premises elsewhere. The conditions cross.
-/

namespace BihLaw.Findings.Bih3047

inductive Significance where
  | federation
  | cantonOrLocal
  deriving DecidableEq, Repr

structure Matter where
  /-- the measure is to be carried out in a protected area of natural or cultural and historical heritage: čl. 157 st. 1 -/
  inProtectedArea : Bool
  /-- it is ordered to a legal person, state body or other institution entrusted with managing such an area: čl. 151 st. 1 tač. 10, st. 2 tač. 7 -/
  toManager : Bool
  /-- whose significance the managed area has -/
  significance : Significance
  /-- the question belongs to the civil protection inspectorates: čl. 145, 148, left out by čl. 150 st. 1 -/
  civilProtectionQuestion : Bool
  deriving DecidableEq, Repr

/-- Which inspectorates decide on the measure at first instance. -/
structure Decides where
  /-- the inspectors of nature or heritage protection -/
  field : Bool
  federalInterior : Bool
  cantonalInterior : Bool
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti od požara i vatrogastvu", gazette := "Službene novine Federacije BiH 64/09, 77/25", article }

/-- The ministry of the interior čl. 151 names for the area. -/
def Decides.interior (c : Decides) : Significance → Bool
  | .federation => c.federalInterior
  | .cantonOrLocal => c.cantonalInterior

/-- čl. 157 st. 1 (quoted above). Condition: a fire protection measure in a protected area. Compliant: the inspectors of that field decide, and they alone. -/
def fieldInspectors : Norm Matter Decides :=
  { source := src "čl. 157 st. 1"
    scope := fun s => s.inProtectedArea = true
    deontic := .duty fun _ c => c.field = true ∧ c.federalInterior = false ∧ c.cantonalInterior = false }

/-- čl. 151 st. 1 tač. 10 and st. 2 tač. 7 with čl. 150 st. 1 (quoted above). Conditions: the measure is ordered to a manager of such an area; not a question of the civil protection inspectorates. Compliant: the ministry of the
interior for the area's significance decides, and not the inspectors of the field. -/
def interiorMinistries : Norm Matter Decides :=
  { source := src "čl. 151 st. 1 tač. 10, st. 2 tač. 7"
    scope := fun s => s.toManager = true ∧ s.civilProtectionQuestion = false
    deontic := .duty fun s c => c.interior s.significance = true ∧ c.field = false }

theorem clash (s : Matter) : Deontic.Clash fieldInspectors.deontic interiorMinistries.deontic s := by
  rintro c ⟨⟨h₁, _⟩, _, h₂⟩
  exact Bool.noConfusion (h₁.symm.trans h₂)

/-- A public company manages a nature park of federal significance; dry waste in the park is to be removed (čl. 152 st. 1 tač. 8). -/
def witness : Matter := { inProtectedArea := true, toManager := true, significance := .federation, civilProtectionQuestion := false }

/-- The witness in words: the measure is carried out in a protected area, so the inspectors of nature protection decide (čl. 157 st. 1); it is ordered to the company that manages the area, so the federal ministry of the interior decides
(čl. 151 st. 1 tač. 10). One act, no clause, conditions that cross: the conflict is genuine if the decision belongs to one body alone. -/
theorem conflict : GenuineConflict fieldInspectors interiorMinistries :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, clash _⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { witness with toManager := false }) rfl (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := { witness with inProtectedArea := false }) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The same where the area has the significance of a canton, municipality or city: the cantonal ministry (st. 2 tač. 7). -/
theorem conflict_cantonal : ∃ s, s.significance = .cantonOrLocal ∧ Collide fieldInspectors interiorMinistries s :=
  ⟨{ witness with significance := .cantonOrLocal }, rfl, Norm.applies_of_no_exceptions rfl rfl,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, clash _⟩

/-! ## Controls: the readings not taken -/

/-- The two provisions if each only orders its inspectors to act and does not shut the others out. -/
def fieldMay : Norm Matter Decides := { fieldInspectors with deontic := .duty fun _ c => c.field = true }
def interiorMay : Norm Matter Decides := { interiorMinistries with deontic := .duty fun s c => c.interior s.significance = true }

/-- Then both act and nothing collides. -/
theorem no_collision_if_both_may (s : Matter) : ¬ Collide fieldMay interiorMay s := by
  intro h
  refine h.2.2 ⟨true, true, true⟩ ⟨rfl, ?_⟩
  show Decides.interior _ s.significance = true
  cases s.significance <;> rfl

/-- čl. 151 if it meant the manager as an institution (its offices, plan, staff) and left the area itself to čl. 157. -/
def interiorInstitutionOnly : Norm Matter Decides :=
  { interiorMinistries with scope := fun s => s.inProtectedArea = false ∧ s.toManager = true ∧ s.civilProtectionQuestion = false }

/-- Then nothing collides. For it: 'u pravnim licima' against 'za zaštićena područja'. Against it: čl. 151 names these persons only because of the area they manage. -/
theorem no_collision_if_institution_only (s : Matter) : ¬ Collide fieldInspectors interiorInstitutionOnly s := by
  rintro ⟨⟨h, _⟩, ⟨⟨h', _⟩, _⟩, _⟩
  exact Bool.noConfusion (h'.symm.trans h)

/-- Compared for managers alone, a measure in the area is the narrower case, and the inspectors of the field would prevail. -/
theorem settled_for_field_if_compared_for_managers :
    Settled { fieldInspectors with scope := fun s => s.inProtectedArea = true ∧ interiorMinistries.scope s } interiorMinistries :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2, { witness with inProtectedArea := false }, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Compared for protected areas alone, the managed area is the narrower case, and the ministries of the interior would prevail. The two comparisons point opposite ways, so neither was taken. -/
theorem settled_for_interior_if_compared_for_areas :
    Settled { interiorMinistries with scope := fun s => s.inProtectedArea = true ∧ interiorMinistries.scope s } fieldInspectors :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, { witness with toManager := false }, rfl, fun h => Bool.noConfusion h.2.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih3047
