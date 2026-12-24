import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0754, cross-check (MH-1126)

Second formalization, written without reading `BihLaw.Findings.Bih0754` or the finding's explanation
(`docs/method/cross-check.md`). From the claim and the text in
`corpus/canton-bosansko-podrinjski/zakon-o-prostornom-uredjenju-i-gradjenju/` (7/13 with the amendments up to 7/26
applied).

* čl. 100 st. 6: "Reviziji projekta podliježu svi glavni odnosno izvedbeni projekti: stambenih objekata sa više od 3
  stambene jedinice, javnih objekata, uslužnih i privrednih objekata, kao i projekti za koje građevinsku dozvolu izdaje
  Ministarstvo."
* čl. 115 st. 5: "Revizija glavnog projekta nije obavezna za individualne stambene i stambeno-poslovne objekte korisne
  površine do 400 m² i u takvoj situaciji nadležni organ koji izdaje odobrenje za građenje je dužan utvrditi da je
  projekat kompletan, …"
* čl. 112 st. 1: the permit is issued by the body that issued the location information or planning consent, "kako je to
  definirano članom 63."
* čl. 63: st. 1, the municipal service, except for what the Federal Government moved to the Federal Ministry; st. 2,
  exceptionally the (cantonal) Ministry: a. on the area of two or more municipalities; b. buildings that can considerably
  affect the environment or health; c. areas for which a spatial plan of special features is made; d. buildings of special
  importance for the Canton. St. 3: a decree of the cantonal Government defines the buildings of items b, c and d.
* čl. 2 st. 1 def. 32: an individual residential building has at most three flats and at most 400 m² of useful area;
  def. 33: an individual residential-business building at most 400 m².

**Readings.**

* Items b and d would be open terms alone, but st. 3 has the decree define them, so what counts is whether the decree
  names the building. The competence does not depend on the building's size or use: a house on a parcel across a municipal
  boundary, or one in an area of special features, is the Ministry's.
* 'Nadležni organ koji izdaje odobrenje za građenje' in čl. 115 st. 5 is whichever body čl. 112 makes competent, so the
  paragraph covers the Ministry's permits too. čl. 115 governs the whole permit procedure and names no body.
* The categories of čl. 100 st. 6 are alternatives ('kao i'). Whether the business part makes an individual
  residential-business building one of 'uslužnih i privrednih objekata' is left out of the witness, a purely residential one.
* čl. 113 st. 2 item 5 (the audit report is enclosed 'ako je potrebna') and čl. 107 (audit is carried out under a federal
  decree, 88/07 and 51/08) do not say which of the two paragraphs prevails.
* A building that needs no permit (čl. 109) is outside both.

**Priority.** One act. The scopes cross: čl. 100 st. 6 alone covers public buildings, čl. 115 st. 5 alone covers houses
permitted by the municipality. Neither is the special rule, and neither has a clause on the other.
-/

namespace BihLaw.Findings.Bih0754CrossCheck

open BihLaw

def src (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
    act := "Zakon o prostornom uređenju i građenju Bosansko-podrinjskog kantona Goražde",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 7/13 (Prečišćeni tekst of 15/09 and 4/13), 16/13, 6/15, 7/17, 8/22, 11/24, 7/26",
    article }

/-- The kind of building a main design is for. -/
inductive Kind where
  /-- 'individualni stambeni objekat' (čl. 2 def. 32) -/
  | individualResidential
  /-- 'individualni stambeno-poslovni objekat' (def. 33) -/
  | individualResidentialBusiness
  /-- any other residential building -/
  | otherResidential
  /-- 'javni objekat' -/
  | publicBuilding
  /-- 'uslužni i privredni objekat' -/
  | serviceOrCommercial
  /-- anything else -/
  | other
  deriving Repr, DecidableEq

/-- The items of čl. 63 st. 2 that the Government's decree defines (st. 3). -/
inductive DecreeItem where
  | b
  | c
  | d
  deriving Repr, DecidableEq

/-- A main design submitted for a building permit.

* `usefulArea`: 'korisna površina', in m².
* `needsPermit`: the building is not one čl. 109 frees of the permit.
* `federal`: moved by the Federal Government to the Federal Ministry (čl. 63 st. 1).
* `severalMunicipalities`: čl. 63 st. 2 item a.
* `decree`: the item of čl. 63 st. 2 under which the cantonal Government's decree names the building, if any. -/
structure Design where
  kind : Kind
  flats : Nat
  usefulArea : Nat
  needsPermit : Bool
  federal : Bool
  severalMunicipalities : Bool
  decree : Option DecreeItem
  deriving Repr, DecidableEq

/-- čl. 112 st. 1 with čl. 63 st. 1 to 3: the cantonal Ministry issues the building permit. -/
def MinistryIssues (p : Design) : Prop :=
  p.needsPermit = true ∧ p.federal = false ∧ (p.severalMunicipalities = true ∨ p.decree ≠ none)

/-- Residential, whichever kind ('stambenih objekata'). -/
def Residential (p : Design) : Prop :=
  p.kind = .individualResidential ∨ p.kind = .individualResidentialBusiness ∨ p.kind = .otherResidential

/-- What becomes of the main design before the permit. -/
inductive Conduct where
  /-- it goes through 'revizija' -/
  | audited
  /-- it is submitted without one; the issuing body checks it -/
  | notAudited
  deriving Repr, DecidableEq

/-- čl. 100 st. 6: 'Reviziji projekta podliježu svi glavni … projekti: stambenih objekata sa više od 3 stambene jedinice,
javnih objekata, uslužnih i privrednih objekata, kao i projekti za koje građevinsku dozvolu izdaje Ministarstvo.' -/
def auditRequired : Norm Design Conduct :=
  { source := src "čl. 100 st. 6"
    scope := fun p => p.needsPermit = true ∧
      ((Residential p ∧ 3 < p.flats) ∨ p.kind = .publicBuilding ∨ p.kind = .serviceOrCommercial ∨ MinistryIssues p)
    deontic := .duty fun _ c => c = .audited }

/-- čl. 115 st. 5: 'Revizija glavnog projekta nije obavezna za individualne stambene i stambeno-poslovne objekte korisne
površine do 400 m²', in the procedure for a building permit, whichever body issues it. -/
def auditNotMandatory : Norm Design Conduct :=
  { source := src "čl. 115 st. 5"
    scope := fun p => p.needsPermit = true ∧
      (p.kind = .individualResidential ∨ p.kind = .individualResidentialBusiness) ∧ p.usefulArea ≤ 400
    deontic := .permission fun _ _ => True }

/-- Every individual house of up to 400 m² whose permit the Ministry issues falls under both. -/
theorem collide_of_ministry (p : Design) (hm : MinistryIssues p) (h : auditNotMandatory.scope p) :
    Collide auditNotMandatory auditRequired p :=
  ⟨Norm.applies_of_no_exceptions rfl h,
    Norm.applies_of_no_exceptions rfl ⟨hm.1, .inr (.inr (.inr hm))⟩,
    .notAudited, trivial, fun e => nomatch e⟩

/-- A family house of 150 m² with one flat, in an area of special features that the Government's decree names under
čl. 63 st. 2 item c. -/
def witness : Design :=
  { kind := .individualResidential, flats := 1, usefulArea := 150, needsPermit := true, federal := false,
    severalMunicipalities := false, decree := some .c }

/-- The same house on a parcel across a municipal boundary: item a, which needs no decree. -/
def witnessItemA : Design := { witness with severalMunicipalities := true, decree := none }

/-- A public building the municipality permits: under čl. 100 st. 6 only. -/
def school : Design := { witness with kind := .publicBuilding, flats := 0, usefulArea := 900, decree := none }

/-- An ordinary family house the municipality permits: under čl. 115 st. 5 only. -/
def ordinaryHouse : Design := { witness with decree := none }

theorem ministry_witness : MinistryIssues witness := ⟨rfl, rfl, .inr (fun h => nomatch h)⟩

/-- The scopes cross and the act has no clause on priority, so nothing settles the two paragraphs. -/
theorem unsettled :
    ¬ Settled auditNotMandatory auditRequired ∧ ¬ Settled auditRequired auditNotMandatory :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := ordinaryHouse) ⟨rfl, .inl rfl, by decide⟩
      (by simp [auditRequired, MinistryIssues, Residential, ordinaryHouse, witness]))
    (not_moreSpecific_of (t := school) ⟨rfl, .inr (.inl rfl)⟩
      (by simp [auditNotMandatory, school, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- In the witness čl. 115 st. 5 lets the design go without an audit, the issuing body checking it, while čl. 100 st. 6
subjects it to one because the Ministry issues the permit. The house has one flat and 150 m² (def. 32), and the decree
names it under čl. 63 st. 2 item c, so both paragraphs govern it. -/
theorem conflict : GenuineConflict auditNotMandatory auditRequired :=
  ⟨witness, collide_of_ministry witness ministry_witness ⟨rfl, .inl rfl, by decide⟩, unsettled⟩

/-- The same collision under item a, which does not depend on what the Government's decree names. -/
theorem conflict_item_a : GenuineConflictAt auditNotMandatory auditRequired witnessItemA :=
  ⟨collide_of_ministry witnessItemA ⟨rfl, rfl, .inl rfl⟩ ⟨rfl, .inl rfl, by decide⟩, unsettled⟩

end BihLaw.Findings.Bih0754CrossCheck
