import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2391: temporary connection of a building without a building permit to the electricity network in Županija Posavska: 'može' (FBiH Zakon o električnoj energiji čl. 78 st. 2) vs 'ne smije se dati priključak' (Zakon o prostornom uređenju i građenju Županije Posavske čl. 120 st. 2)

Federation: Zakon o električnoj energiji (E; Službene novine Federacije BiH 60/23). Canton: Zakon o prostornom uređenju i građenju Županije
Posavske (Narodne novine Županije Posavske 6/16, 10/19, 9/24; amendments applied in `corpus/`, čl. 120 st. 2 as in 6/16).
Formalized in MH-1802.

**The canton's ban has no exception.** Čl. 120 st. 2 names the electricity network ('električnu mežu', as printed), and čl. 191 st. 1 fines
the legal person that allows the connection. Čl. 199 st. 1 makes the owner of an unlawfully built building start the subsequent procedure
for a permit; it says nothing of a connection. That this procedure is the 'postupak legalizacije' of E is the reading of
`conflict_legalisation`; `conflict` has no legalisation in it.

**Which buildings.** Both norms are about a building that needs a building permit and has none (`permitRequired`, `permitIssued`).
Works that need no building permit (čl. 121 st. 1 and 4: auxiliary buildings, kiosks up to 12 m²) are left out; a dwelling needs one. The
act has no rule that buildings of before 1974 count as having a permit (čl. 151 st. 1 only lets them be entered in the land register).

**'Planski dokumenti'.** E does not define the term of čl. 78 st. 2 tač. a. The planning laws (čl. 25 st. 1 of the canton's law; FBiH Zakon o
prostornom planiranju čl. 6) count among them the spatial plan of the whole canton. Two readings, `Reading`: `.anyDocument`, the case is
met only where no planning document of any level covers the area; `.ofTheArea`, a plan of a wider area does not exclude it (otherwise
the case would hardly ever arise). `conflict` holds on both, for an area without any plan; `conflict_widerPlan` is the more common case
on the second; `conflict_legalisation` does not depend on tač. a at all.

**Priority.** Two legal orders, so *lex specialis* and *lex posterior* do not order the norms (`unsettled_of_order_ne`), and neither
text yields to the other. The federal law may prevail; that names the norm to apply and does not settle the conflict
(`docs/method/conflicts.md`). The federal provision is a permission ('može'): an operator that always refuses breaks neither law. Not
an obstacle on the federal side: the offence of FBiH Zakon o prostornom planiranju čl. 100 st. 2 gives way to čl. 78 st. 2
(`BihLaw.Findings.Bih0946.electricity_settled`).
-/

namespace BihLaw.Findings.Bih2391

open BihLaw

/-- The planning documents that cover the area of the building. -/
inductive Plans where
  /-- no planning document of any level -/
  | none
  /-- only one of a wider area, such as the canton's spatial plan -/
  | widerOnly
  /-- also an urban or detailed plan of the area itself -/
  | ofTheArea
  deriving DecidableEq, Repr

/-- What 'planski dokumenti' means in E čl. 78 st. 2 tač. a (see the header). -/
inductive Reading where
  | anyDocument
  | ofTheArea
  deriving DecidableEq, Repr

/-- The area is one 'gdje nisu doneseni planski dokumenti'. -/
def Reading.noPlans : Reading → Plans → Prop
  | .anyDocument, p => p = .none
  | .ofTheArea, p => p ≠ .ofTheArea

/-- A request to connect a building in the canton to the electricity distribution network. -/
structure Request where
  /-- the building may be built only with a building permit -/
  permitRequired : Bool
  permitIssued : Bool
  /-- the building is finished ('izgrađen'), not under construction -/
  finished : Bool
  plans : Plans
  /-- the procedure of legalisation is under way -/
  legalisationPending : Bool
  /-- the certificate of the body competent for building permits (E čl. 78 st. 2) -/
  certificate : Bool
  /-- what the procedure for a permanent connection asks is met (E čl. 78 st. 3) -/
  procedureMet : Bool
  deriving Repr

/-- What the operator of the distribution system does with the request. -/
inductive Decision where
  | connectTemporarily
  | connectPermanently
  | refuse
  deriving DecidableEq, Repr

def eSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o električnoj energiji Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 60/23", article := article }

def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o prostornom uređenju i građenju Županije Posavske",
    gazette := "Narodne novine Županije Posavske 6/16, 10/19, 9/24", article := article }

/-- E čl. 78 st. 2: "Izuzetno od stava (1) ovog člana, operator distributivnog sistema može izvršiti privremeno priključenje na
distributivnu mrežu objekata izgrađenih bez odobrenja za građenje uz uvjerenje izdato od strane organa uprave nadležnog za izdavanje
odobrenja za građenje o činjenicama o kojima organ vodi službenu evidenciju ili nakon provedenog postupka, u sljedećim slučajevima:
a) ako se izgrađeni objekat nalazi na području gdje nisu doneseni planski dokumenti, b) ako je izgrađeni objekat u postupku
legalizacije." St. 3: "Privremeno priključenje iz stava (2) ovog člana se vrši po istoj proceduri koja se provodi za postupak trajnog
priključenja."

Conditions encoded: a finished building that needed a building permit and has none; the certificate; case a or b; the procedure for a
permanent connection. Allowed: the temporary connection only. -/
def connectionAllowed (r : Reading) : Norm Request Decision :=
  { source := eSource "čl. 78 st. 2"
    enacted := 20230817
    scope := fun s => s.permitRequired = true ∧ s.permitIssued = false ∧ s.finished = true ∧ s.certificate = true ∧
      s.procedureMet = true ∧ (r.noPlans s.plans ∨ s.legalisationPending = true)
    deontic := .permission fun _ c => c = .connectTemporarily }

/-- Čl. 120 st. 2 of the canton's law: "Za građevinu koja se gradi ili je izgrađena bez odobrenja za građenje ne smije se dati priključak na
električnu mežu, javni vodovod, kanalizaciju ili drugu komunalnu infrastrukturu."

Conditions encoded: a building that needed a permit (st. 1, čl. 121) and has none, finished or not. No exception. Compliant: refusing any
connection, temporary or permanent. -/
def connectionForbidden : Norm Request Decision :=
  { source := cantonSource "čl. 120 st. 2"
    scope := fun s => s.permitRequired = true ∧ s.permitIssued = false
    deontic := .duty fun _ c => c = .refuse }

/-- Every case of the federal permission that the cantonal ban governs is a genuine conflict. -/
theorem genuine_of (r : Reading) (s : Request) (ha : (connectionAllowed r).scope s) (hb : connectionForbidden.applies s) :
    GenuineConflict (connectionAllowed r) connectionForbidden :=
  ⟨s, ⟨Norm.applies_of_no_exceptions rfl ha, hb, ⟨.connectTemporarily, rfl, fun h => Decision.noConfusion h⟩⟩,
    unsettled_of_order_ne (fun e => Jurisdiction.noConfusion e) (fun h => h) (fun h => h)⟩


/-- Witness: a finished family house built without a building permit, in an area without planning documents, not being legalised. -/
def house : Request :=
  { permitRequired := true, permitIssued := false, finished := true, plans := .none, legalisationPending := false,
    certificate := true, procedureMet := true }

/-- The same where only a plan of a wider area exists. -/
def houseWiderPlan : Request := { house with plans := .widerOnly }

/-- A house in the subsequent procedure for a permit (čl. 199 st. 1), in an area that has its own plan. -/
def beingLegalised : Request :=
  { house with plans := .ofTheArea, legalisationPending := true }

/-- The witness in words: a family house in Županija Posavska was built without a building permit in an area without planning documents, and its
owner has the certificate of the competent body. E čl. 78 st. 2 tač. a lets the operator connect it temporarily; čl. 120 st. 2 of the
canton's law forbids any connection of a building without a permit to the electricity network. -/
theorem conflict (r : Reading) : GenuineConflict (connectionAllowed r) connectionForbidden :=
  genuine_of r house ⟨rfl, rfl, rfl, rfl, rfl, Or.inl (by cases r <;> simp [Reading.noPlans, house])⟩ (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩)

/-- The same where the canton's spatial plan covers the area and no plan of the area itself was adopted, on the second reading. -/
theorem conflict_widerPlan : GenuineConflict (connectionAllowed .ofTheArea) connectionForbidden :=
  genuine_of _ houseWiderPlan ⟨rfl, rfl, rfl, rfl, rfl, Or.inl (by simp [Reading.noPlans, houseWiderPlan])⟩ (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩)

/-- The same for a building in the procedure of legalisation (E čl. 78 st. 2 tač. b). -/
theorem conflict_legalisation (r : Reading) : GenuineConflict (connectionAllowed r) connectionForbidden :=
  genuine_of r beingLegalised ⟨rfl, rfl, rfl, rfl, rfl, Or.inr rfl⟩ (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩)

/-- Control: a building with a permit is no case of either norm. -/
theorem no_collision_permit (r : Reading) (s : Request) (h : s.permitIssued = true) :
    ¬ Collide (connectionAllowed r) connectionForbidden s :=
  fun ⟨ha, _, _⟩ => Bool.noConfusion (h.symm.trans ha.1.2.1)

/-- Control: outside the two federal cases the federal law allows nothing, so nothing collides. -/
theorem no_collision_other_cases (r : Reading) (s : Request) (hp : ¬ r.noPlans s.plans) (hl : s.legalisationPending = false) :
    ¬ Collide (connectionAllowed r) connectionForbidden s := by
  intro ⟨ha, _, _⟩
  rcases ha.1.2.2.2.2.2 with h | h
  · exact hp h
  · exact Bool.noConfusion (hl.symm.trans h)

end BihLaw.Findings.Bih2391
