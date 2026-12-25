import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1549: the coefficient of the municipal attorneys of Županija Posavska: fixed by the canton's pay law (čl. 11) vs set by decision of the municipal council (FBiH 45/10 čl. 60 st. 1)

Formalized in MH-1074.

Županija Posavska:
* Zakon o pravobraniteljstvu (4/21, 11/25) čl. 33 st. 2: 'Koeficijent za utvrđivanje plaće pravobranitelja i njegovog zamjenika reguliran je
  županijskim propisom o plaćama i naknadama u tijelima vlasti.'
* Zakon o plaćama i naknadama u tijelima vlasti Županije Posavske (9/23, 2/25) čl. 11: 'Utvrđuju se sljedeći platni razredi i koeficijenti za
  plaće za … općinske pravobranitelje i zamjenike općinskih pravobranitelja', grade V 'Općinski pravobranitelj | 14,00', grade VII 'Zamjenik
  općinskog pravobranitelja | 12,00'.

FBiH Zakon o plaćama i naknadama u organima vlasti (45/10, 111/12, 20/17) čl. 60 st. 1: 'Koeficijenti i platni razredi zaposlenih u organima
vlasti kantona, općine i grada se utvrđuju zakonima o plaćama i naknadama zaposlenih u organima vlasti kantona, odnosno odlukama gradskih i
općinskih vijeća o plaćama i naknadama zaposlenih u općinskim odnosno gradskim organima vlasti.'

Readings settled before the proof.
* **The attorney's office of a municipality is a municipal body.** The council founds it (attorney's office law čl. 7 st. 3), appoints and
  dismisses the attorney (čl. 19 st. 2, 27 st. 4) and receives its report (čl. 31 st. 2); it protects the property of the municipality (čl. 10
  st. 3), whose income its earnings are (čl. 38 st. 2). FBiH 35/05 čl. 147 speaks of 'pravobranilaštva … Federacije, kantona, grada i općine'.
  The canton's civil service law (9/13 … 6/17) čl. 6 names the cantonal attorney with the cantonal officials (st. 1) and the municipal attorneys
  with the councillors and mayors (st. 2). Against: the cantonal pay law čl. 2 tač. 5 lists the offices among the 'tijela državne službe' and its
  čl. 3 pays them; the same list holds the courts and the prosecutor's office, so it says whom that law pays, not whose body each is.
  The cross-check (MH-1426) finds this reading the better one but not settled by the text, and makes it an open term: the finding stays a candidate.
* **An attorney is among the 'zaposleni u organima vlasti'.** The federal law regulates the pay of the 'pravobranilac' (čl. 1, 9), and its čl. 60
  st. 2 has the laws and decisions on the pay of the 'zaposleni' set the coefficients of elected officials too: the word is not confined to staff.
* **Čl. 60 st. 1 keeps its force after U-25/17** (Constitutional Court of FBiH, 24 January 2023). The Court puts the setting of coefficients in
  cantonal, city and municipal bodies outside the law 'sem u pogledu osnovnih načela', and rests this on čl. 60 st. 1 itself, which it quotes: the
  councils' decisions set them. What falls is the federal number (MH-982: BIH-1281, 1282), not the council's power, on which this finding rests.

Modelling choices.
* The federal norm is a permission (a power): the council chooses the number, within the planned funds (čl. 3 tač. 3 through čl. 57). The clash
  does not depend on who formally adopts the number: a council that may only repeat 14,00 sets nothing.
* No ceiling applies: čl. 60 st. 2 caps the elected officials, holders of executive functions and advisers, and st. 3 speaks of civil servants
  and employees; U-25/17 reaches both by its words anyway.
* The city attorney of Orašje is not in the cantonal table (BIH-1552) and so is outside the cantonal norm here.
* Priority: two legal orders, so *specialis* and *posterior* do not order the norms; neither text gives way to the other.
-/

namespace BihLaw.Findings.Bih1549

/-- A level of government. -/
inductive Level where
  | canton
  | localUnit
  deriving DecidableEq, Repr

/-- The posts in question. -/
inductive Post where
  | cantonalAttorney
  | cantonalDeputy
  | municipalAttorney
  | municipalDeputy
  | cityAttorney
  | cityDeputy
  deriving DecidableEq, Repr

/-- The post whose coefficient is to be set, and the body it belongs to. -/
structure Case where
  /-- The office is in Županija Posavska. -/
  inPosavina : Bool
  post : Post
  /-- Whose assembly or council founds the office (attorney's office law čl. 7). -/
  foundedBy : Level
  /-- Whose assembly or council appoints and dismisses the attorney (čl. 19, 27). -/
  appointedBy : Level
  /-- Whose property and interests the office protects (čl. 10). -/
  protects : Level
  /-- The highest coefficient (in hundredths) the funds planned for these salaries can carry (45/10 čl. 3 tač. 3). -/
  affordable : Nat
  deriving Repr

/-- The coefficient as set: by whom, and its value in hundredths (14,00 is 1400). -/
structure Coefficient where
  setBy : Level
  value : Nat
  deriving DecidableEq, Repr

def cantonalSource : Source :=
  { jurisdiction := .canton "Posavski", rank := .law,
    act := "Zakon o plaćama i naknadama u tijelima vlasti Županije Posavske",
    gazette := "Narodne novine Županije Posavske 9/23, 2/25", article := "čl. 11" }

def federalSource : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o plaćama i naknadama u organima vlasti Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 45/10, 111/12, 20/17", article := "čl. 60 st. 1" }

/-- The rows of the cantonal table for the municipal attorneys (čl. 11, grades V and VII), in hundredths. -/
def tableValue : Post → Option Nat
  | .municipalAttorney => some 1400
  | .municipalDeputy => some 1200
  | _ => none

/-- ŽP pay law čl. 11, to which the attorney's office law čl. 33 st. 2 sends (both quoted above).

Conditions encoded: an office of the canton's territory; a post the table has a row for as a municipal one. Compliant: the coefficient is the one
of the row, whoever writes it down. -/
def cantonal : Norm Case Coefficient :=
  { source := cantonalSource
    enacted := 20230722
    scope := fun s => s.inPosavina = true ∧ (tableValue s.post).isSome = true
    deontic := .duty fun s c => tableValue s.post = some c.value }

/-- The office is a body of the municipality or city: it is founded by the council, its head is appointed by the council, and it serves the
municipality's own affairs. All three are asked for, so that no single sign decides it. -/
def LocalBody (s : Case) : Prop :=
  s.foundedBy = .localUnit ∧ s.appointedBy = .localUnit ∧ s.protects = .localUnit

/-- FBiH 45/10 čl. 60 st. 1 (quoted above), for the bodies of a municipality or city.

Conditions encoded: the post is in a body of the municipality or city. Allowed: a coefficient set by the council's decision, within what the
planned funds carry (čl. 57 with čl. 3 tač. 3: 'samo do visine planiranih sredstava u budžetu').

`enacted`: 111/12, which wrote the present čl. 60, in force on the eighth day after 26. 12. 2012 (corrected in MH-1426 from the entry into
force of 45/10; between two legal orders the date decides nothing). -/
def federal : Norm Case Coefficient :=
  { source := federalSource
    enacted := 20130103
    scope := LocalBody
    deontic := .permission fun s c => c.setBy = .localUnit ∧ 0 < c.value ∧ c.value ≤ s.affordable }

/-- Wherever both govern and there are funds for any coefficient at all, they collide: the council may choose a number the table does not have. -/
theorem collide_of_funds (s : Case) (hc : cantonal.applies s) (hf : federal.applies s) (h : 0 < s.affordable) :
    Collide cantonal federal s := by
  refine ⟨hc, hf, ⟨.localUnit, 1⟩, ⟨rfl, by decide, h⟩, fun hv => ?_⟩
  have hv : tableValue s.post = some 1 := hv
  cases hp : s.post <;> rw [hp] at hv <;> simp [tableValue] at hv

/-- What the finding rests on: for an office that is not a body of the municipality, the federal norm read here says nothing. -/
theorem no_collision_of_cantonal_body (s : Case) (h : ¬ LocalBody s) : ¬ Collide cantonal federal s :=
  fun hc => h hc.2.1.1

/-- Witness: the municipal attorney of Odžak. The council founded the office for the municipality of Odžak (čl. 9) and appointed the attorney.
The funds planned carry the coefficient 14,00. -/
def witness : Case :=
  { inPosavina := true, post := .municipalAttorney, foundedBy := .localUnit, appointedBy := .localUnit, protects := .localUnit,
    affordable := 1400 }

theorem cantonal_governs : cantonal.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩

theorem federal_governs : federal.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩

/-- In the witness the council may decide on 13,00, within the planned funds; the cantonal law then forbids it. -/
theorem thirteen_allowed_and_forbidden :
    (Coefficient.mk .localUnit 1300).value ≤ witness.affordable ∧
      tableValue witness.post ≠ some (Coefficient.mk .localUnit 1300).value := by
  decide

/-- The council of Odžak may set its attorney's coefficient by its own decision (čl. 60 st. 1); the cantonal law allows only 14,00 (čl. 11). -/
theorem conflict : GenuineConflict cantonal federal :=
  ⟨witness, collide_of_funds witness cantonal_governs federal_governs (by decide),
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih1549
