import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2742: who sets the sanitary protection zones of a spring: the municipal administration (čl. 68 st. 1) vs the body that adopts the decision on protection (čl. 68 st. 2 to 5, čl. 66 st. 4)

Formalized in MH-1975. FBiH Zakon o vodama, Službene novine Federacije BiH 70/06 (no amendment found).

**The text.**
* čl. 68 st. 1: 'Zone sanitarne zaštite i zaštitne mjere utvrđuje općinski organ uprave nadležan za vode na čijem području se nalazi izvorište.'
* čl. 68 st. 2 to 5: 'Odluku o zaštiti izvorišta čije se zone sanitarne zaštite prostiru' on one town or municipality: its council; on several of one canton: 'organ određen propisom
  kantona'; on two or more cantons: 'Vlada Federacije na prijedlog Federalnog ministarstva'; on the Federation and RS or Brčko: the governments by agreement.
* čl. 66 st. 4: 'Odluka sadrži naročito: granice zona sanitarne zaštite, sanitarne i druge uvjete u pojedinim zonama i druge mjere zaštite, zabrane i ograničenja, …'
* čl. 67: 'Zone sanitarne zaštite utvrđene odlukom o zaštiti izvorišta …': the act itself says that the decision is what sets ('utvrđene') the zones, the verb of čl. 68 st. 1.

**Modelling choices.**
* Situation: a spring by the extent of its zones. Čl. 68 st. 6 (a neighbouring state) names no body and asks only for conformity with a treaty; such springs are left out of the
  situation type, for both norms alike. Conduct: the body whose act sets the zones and measures.
* **St. 2 to 5 are read as one rule**: they divide one task, the decision that contains the zones, by extent, and leave no spring out. Then both rules have the same conditions and
  *lex specialis* orders nothing. Compared one paragraph at a time, each is narrower than st. 1 and prevails (`settled_st4_alone`). That reading settles every single case and leaves
  st. 1 none (`st1_left_without_a_case`). No words decide between the two comparisons.
* **Main objection**: 'utvrđuje' in st. 1 may be the expert preparation that the decision then adopts. Then both are honoured (`no_collision_if_preparatory`). St. 1 does not say so;
  where the act means a proposal it writes 'predlaže' (čl. 70 st. 1), 'na prijedlog' (st. 4) or 'prijedlog odluke … priprema' (čl. 71 st. 3).
-/

namespace BihLaw.Findings.Bih2742

open BihLaw

/-- Where the zones of the spring extend (čl. 68 st. 2 to 5). -/
inductive Extent where
  | oneMunicipality
  | severalMunicipalities
  | severalCantons
  | acrossEntityOrDistrict
  deriving DecidableEq, Repr

inductive Body where
  /-- 'općinski organ uprave nadležan za vode' -/
  | municipalAdministration
  /-- 'nadležno gradsko, odnosno općinsko vijeće' -/
  | municipalCouncil
  /-- 'organ određen propisom kantona' -/
  | cantonalBody
  /-- 'Vlada Federacije' -/
  | federationGovernment
  /-- 'sporazumno vlade' -/
  | governmentsByAgreement
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o vodama",
    gazette := "Službene novine Federacije BiH 70/06", article }

/-- Who adopts the decision, by čl. 68 st. 2, 3, 4 and 5. -/
def decides : Extent → Body
  | .oneMunicipality => .municipalCouncil
  | .severalMunicipalities => .cantonalBody
  | .severalCantons => .federationGovernment
  | .acrossEntityOrDistrict => .governmentsByAgreement

/-- čl. 68 st. 1 (quoted above): no word on the extent of the zones. -/
def byAdministration : Norm Extent Body :=
  { source := src "čl. 68 st. 1"
    scope := fun _ => True
    deontic := .duty fun _ c => c = .municipalAdministration }

/-- čl. 68 st. 2 to 5 with čl. 66 st. 4 (quoted above): the zones and measures are set in the decision of the body the extent points to. -/
def byDecision : Norm Extent Body :=
  { source := src "čl. 68 st. 2-5, čl. 66 st. 4"
    scope := fun _ => True
    deontic := .duty fun s c => c = decides s }

theorem decides_ne (s : Extent) : decides s ≠ .municipalAdministration := by
  cases s <;> decide

/-- They collide for every spring, not only where the zones cross a border. -/
theorem collide (s : Extent) : Collide byAdministration byDecision s :=
  ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial,
    fun _ ⟨h₁, h₂⟩ => decides_ne s (h₂.symm.trans h₁)⟩

/-- The witness in words: a spring lies in one municipality and its zones reach into two cantons. By čl. 68 st. 1 the administration of that municipality sets the zones and the
protective measures; by st. 4 with čl. 66 st. 4 the Government of the Federation sets them in its decision. -/
theorem conflict : GenuineConflict byAdministration byDecision :=
  ⟨.severalCantons, collide _,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls -/

/-- One paragraph of st. 2 to 5, taken as a rule of its own. -/
def paragraphFor (e : Extent) (article : String) : Norm Extent Body :=
  { source := src article, scope := fun s => s = e, deontic := .duty fun _ c => c = decides e }

/-- Compared one at a time, each paragraph is narrower than st. 1 and prevails. -/
theorem settled_paragraph (e : Extent) (article : String) : Settled (paragraphFor e article) byAdministration :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, by
      cases e
      · exact ⟨.severalCantons, trivial, fun h => Extent.noConfusion h⟩
      all_goals exact ⟨.oneMunicipality, trivial, fun h => Extent.noConfusion h⟩⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- So st. 4, for zones in several cantons. -/
theorem settled_st4_alone : Settled (paragraphFor .severalCantons "čl. 68 st. 4") byAdministration := settled_paragraph _ _

/-- But together they then leave st. 1 no spring at all. -/
theorem st1_left_without_a_case (s : Extent) : ∃ e a, (paragraphFor e a).applies s :=
  ⟨s, "", Norm.applies_of_no_exceptions rfl rfl⟩

/-- Who prepares the zones, and who adopts them. -/
structure Steps where
  preparedBy : Body
  adoptedBy : Body

/-- St. 1 as the expert preparation only. -/
def preparation : Norm Extent Steps :=
  { source := src "čl. 68 st. 1", scope := fun _ => True, deontic := .duty fun _ c => c.preparedBy = .municipalAdministration }

def adoption : Norm Extent Steps :=
  { source := src "čl. 68 st. 2-5", scope := fun _ => True, deontic := .duty fun s c => c.adoptedBy = decides s }

/-- The main objection: then one body prepares, the other adopts, and nothing collides. -/
theorem no_collision_if_preparatory : ¬ GenuineConflict preparation adoption :=
  fun ⟨s, h, _⟩ => h.2.2 ⟨.municipalAdministration, decides s⟩ ⟨rfl, rfl⟩

end BihLaw.Findings.Bih2742
