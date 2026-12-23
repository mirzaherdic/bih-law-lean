import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0754: main design of an individual house of up to 400 m2 whose building permit the cantonal Ministry issues: subject to audit (BPK Zakon o prostornom uređenju i građenju čl. 100 st. 6) vs audit not mandatory (čl. 115 st. 5)

Zakon o prostornom uređenju i građenju Bosansko-podrinjskog kantona Goražde (Službene novine Bosansko-podrinjskog kantona
Goražde 7/13 (Prečišćeni tekst of 15/09 and 4/13), 16/13, 6/15, 7/17, 8/22, 11/24, 7/26; the amending laws after 7/13 applied in
`corpus/`; none of them touched the two paragraphs). Formalized in MH-772.

Who issues the permit. čl. 112 st. 1: the body that issued the location information or urban planning consent under čl. 63.
That is the municipal service (čl. 63 st. 1), except the works the Federal Government's decree gave to the Federal Ministry
(st. 1) and, 'izuzetno', the works of st. 2, which are the cantonal Ministry's: tač. a, works 'na području dvije ili više
jedinica lokalne samouprave', and tač. b, c and d, which the cantonal Government's decree lists (st. 3). tač. a needs no
decree, and it does not depend on the kind of building.

Why čl. 115 st. 5 also covers a permit of the Ministry. It speaks of 'nadležni organ koji izdaje odobrenje za građenje'. The
act uses the same words for every body of čl. 112 (čl. 113 st. 1 'nadležnom organu iz člana 112.', čl. 115 st. 2 and 3), and the
paragraph names no municipal service.

Why no reconciling rule decides.
* The norms stand in one act, so *lex posterior* does not order them.
* Their conditions cross. čl. 100 st. 6 takes Ministry-permitted designs of any kind (`road`); čl. 115 st. 5 takes individual
  houses permitted by any body (`municipalHouse`). Neither is the narrower.
* čl. 100 st. 6 has no exception, čl. 115 st. 5 does not say 'izuzetno od člana 100.', and čl. 113 st. 2 tač. 5 asks for the
  audit report 'ako je potrebna', which leaves the question where it was.
* čl. 107 has the audit done under the federal Uredba 88/07 and 51/08: how an audit is made. That decree is not in `corpus/`
  and was not read.

Modelling choices.
* The kinds of building carry the parts of the definitions in čl. 2 (def. 32 and 33) that play no part here: own building
  parcel, storeys. The flats and the usable area are fields.
* Whether an individual residential-business building is also one of the 'uslužni i privredni objekti' of čl. 100 st. 6 is not
  settled by the text and not assumed; the model counts it only under the Ministry limb.
* A reconstruction (čl. 112 st. 2, the request goes through the municipal service) is left out: the works are new buildings.
-/

namespace BihLaw.Findings.Bih0754

open BihLaw

/-- Kinds of works, as čl. 2, 100 and 115 sort them. -/
inductive Works where
  /-- Individualni stambeni objekat (čl. 2 def. 32). -/
  | individualHouse
  /-- Individualni stambeno-poslovni objekat (čl. 2 def. 33). -/
  | individualResidentialBusiness
  | otherResidential
  | publicBuilding
  | serviceOrBusiness
  /-- Any other works, such as a road. -/
  | other
  deriving DecidableEq, Repr

inductive DesignKind where
  | main
  /-- Izvedbeni projekat. -/
  | execution
  deriving DecidableEq, Repr

/-- A design for new works in the Canton, for which a building permit is sought. -/
structure Design where
  kind : DesignKind
  works : Works
  /-- Usable area in m2. -/
  usableArea : Nat
  flats : Nat
  /-- The Federal Government's decree gave the works to the Federal Ministry (čl. 63 st. 1). -/
  federalList : Bool
  /-- The works take place in two or more local government units (čl. 63 st. 2 tač. a). -/
  acrossUnits : Bool
  /-- The cantonal Government's decree lists the works under čl. 63 st. 2 tač. b, c or d (st. 3). -/
  cantonalList : Bool
  deriving Repr

inductive Authority where
  | municipalService
  | cantonalMinistry
  | federalMinistry
  deriving DecidableEq, Repr

/-- The body that issues the building permit (čl. 112 st. 1 with čl. 63). -/
def Design.permitBy (d : Design) : Authority :=
  if d.federalList then .federalMinistry
  else if d.acrossUnits || d.cantonalList then .cantonalMinistry
  else .municipalService

/-- What happens to the design before the permit is issued. -/
inductive Handling where
  /-- It is audited by a 'revident' (čl. 100). -/
  | audited
  /-- It is not audited; the permitting body itself checks it as čl. 115 st. 5 says. -/
  | checkedByAuthority
  /-- Neither. -/
  | unchecked
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
    act := "Zakon o prostornom uređenju i građenju Bosansko-podrinjskog kantona Goražde",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 7/13 (Prečišćeni tekst of 15/09 and 4/13), 16/13, 6/15, 7/17, 8/22, 11/24, 7/26",
    article := article }

/-- čl. 115 st. 5: "Revizija glavnog projekta nije obavezna za individualne stambene i stambeno-poslovne objekte korisne
površine do 400 m² i u takvoj situaciji nadležni organ koji izdaje odobrenje za građenje je dužan utvrditi da je projekat
kompletan, da je urađen u skladu sa urbanističko-tehničkim uvjetima i da je urađen od strane pravnog lica registrovanog za
poslove projektovanja."

Conditions encoded: a main design; an individual residential building (at most three flats, čl. 2 def. 32) or an individual
residential-business building (def. 33); usable area up to 400 m2. Allowed: with an audit, or without one if the permitting
body checks the design. -/
def auditNotMandatory : Norm Design Handling :=
  ({ source := src "čl. 115 st. 5"
     applies := fun d => d.kind = .main ∧ d.usableArea ≤ 400 ∧
       ((d.works = .individualHouse ∧ d.flats ≤ 3) ∨ d.works = .individualResidentialBusiness)
     allows := fun _ c => c = .audited ∨ c = .checkedByAuthority } : Permission Design Handling).toNorm

/-- čl. 100 st. 6: "Reviziji projekta podliježu svi glavni odnosno izvedbeni projekti: stambenih objekata sa više od 3
stambene jedinice, javnih objekata, uslužnih i privrednih objekata, kao i projekti za koje građevinsku dozvolu izdaje
Ministarstvo."

Conditions encoded: a main or execution design (every `DesignKind`) of a residential building with more than three flats, a
public building, or a service or business building; or any design whose permit the cantonal Ministry issues. Compliant: the
design is audited. -/
def auditRequired : Norm Design Handling :=
  { source := src "čl. 100 st. 6"
    scope := fun d => (d.works = .otherResidential ∧ 3 < d.flats) ∨ d.works = .publicBuilding ∨
      d.works = .serviceOrBusiness ∨ d.permitBy = .cantonalMinistry
    deontic := .duty fun _ c => c = .audited }

/-- Every main design of čl. 115 st. 5 whose permit the Ministry issues is a collision. -/
theorem collide_of (d : Design) (h : auditNotMandatory.scope d) (hm : d.permitBy = .cantonalMinistry) :
    Collide auditNotMandatory auditRequired d :=
  ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl (Or.inr (Or.inr (Or.inr hm))),
    ⟨.checkedByAuthority, Or.inr rfl, fun e => Handling.noConfusion e⟩⟩

/-- Witness: the main design of a one-flat house of 180 m2 on a parcel across the boundary of two local government units. -/
def witness : Design :=
  { kind := .main, works := .individualHouse, usableArea := 180, flats := 1,
    federalList := false, acrossUnits := true, cantonalList := false }

/-- A house like the witness inside one municipality: only čl. 115 st. 5 covers it. -/
def municipalHouse : Design := { witness with acrossUnits := false }

/-- A road through two municipalities: only čl. 100 st. 6 covers it. -/
def road : Design := { witness with works := .other, usableArea := 0, flats := 0 }

theorem municipalHouse_no_audit : ¬ auditRequired.scope municipalHouse := by
  rintro (⟨h, _⟩ | h | h | h)
  · exact absurd h (by decide)
  · exact absurd h (by decide)
  · exact absurd h (by decide)
  · exact absurd h (by decide)

theorem road_not_exempt : ¬ auditNotMandatory.scope road := by
  rintro ⟨_, _, ⟨h, _⟩ | h⟩
  · exact absurd h (by decide)
  · exact absurd h (by decide)

/-- The witness in words: an investor is to build a house of 180 m2 with one flat on a building parcel that lies in two local
government units. The cantonal Ministry therefore sets the preconditions (čl. 63 st. 2 tač. a) and issues the building permit
(čl. 112 st. 1). Under čl. 100 st. 6 its main design is subject to audit, as a design whose permit the Ministry issues. Under
čl. 115 st. 5 the audit is not mandatory, as the house has no more than 400 m2, and the Ministry checks the design itself. The
conditions of the two paragraphs cross and neither names the other, so no reconciling rule decides. -/
theorem conflict : GenuineConflict auditNotMandatory auditRequired :=
  ⟨witness, collide_of witness ⟨rfl, by decide, Or.inl ⟨rfl, by decide⟩⟩ rfl,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := municipalHouse) ⟨rfl, by decide, Or.inl ⟨rfl, by decide⟩⟩ municipalHouse_no_audit)
      (not_moreSpecific_of (t := road) (Or.inr (Or.inr (Or.inr rfl))) road_not_exempt)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Control: for an individual house whose permit the municipal service issues there is no collision. -/
theorem no_collision_municipal (d : Design) (hw : d.works = .individualHouse) (hm : d.permitBy = .municipalService) :
    ¬ Collide auditNotMandatory auditRequired d := by
  rintro ⟨_, ⟨h, _⟩, _⟩
  rcases h with ⟨h, _⟩ | h | h | h
  · rw [hw] at h; exact Works.noConfusion h
  · rw [hw] at h; exact Works.noConfusion h
  · rw [hw] at h; exact Works.noConfusion h
  · rw [hm] at h; exact Authority.noConfusion h

end BihLaw.Findings.Bih0754
