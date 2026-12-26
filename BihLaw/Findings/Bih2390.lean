import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2390: temporary connection of a building without a building permit to the electricity network in Zeničko-dobojski kanton: 'može' (FBiH Zakon o električnoj energiji čl. 78 st. 2) vs 'ne smije se dati priključak' (ZDK Zakon o prostornom uređenju i građenju čl. 144 st. 2)

Federation: Zakon o električnoj energiji (E; Službene novine Federacije BiH 60/23). Canton: Zakon o prostornom uređenju i građenju (Službene
novine Zeničko-dobojskog kantona 17/23, 12/26; 12/26 applied in `corpus/`, it did not touch čl. 144).
Formalized in MH-1802.

**The canton's ban has no exception.** Čl. 144 st. 2 names the electricity network, and čl. 185 st. 1 fines the legal person that allows
the connection. Čl. 190 st. 2 leaves requests for legalisation filed by 15. 10. 2022 to the canton's Odluka o legalizaciji (18/19, 1/22),
which is not in `corpus/`; if it allows a temporary connection, `conflict_legalisation` would not hold for those requests. `conflict`
has no legalisation in it.

**Which buildings.** Both norms are about a building that needs a building permit and has none (`permitRequired`, `permitIssued`).
The canton asks no building permit for a dwelling or holiday house up to 200 m² (čl. 114 st. 1 tač. a; an urban-planning consent
'važi kao odobrenje za građenje', st. 2), so the witness is larger. A building finished by 31. 5. 1974 and still used for its purpose
counts as one with a permit (čl. 133 st. 6): an exception of the ban.

**'Planski dokumenti'.** E does not define the term of čl. 78 st. 2 tač. a. The planning laws (ZDK čl. 24 st. 1; FBiH Zakon o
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

namespace BihLaw.Findings.Bih2390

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
  /-- finished by 31. 5. 1974 and still used for its purpose (čl. 133 st. 6) -/
  builtBefore1974 : Bool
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
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o prostornom uređenju i građenju",
    gazette := "Službene novine Zeničko-dobojskog kantona 17/23, 12/26", article := article }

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

/-- ZDK čl. 144 st. 2: "Za građevinu koja se gradi ili je izgrađena bez odobrenja za građenje ne smije se dati priključak na električnu
mrežu, javni vodovod, kanalizaciju i drugu komunalnu infrastrukturu."

Conditions encoded: a building that needed a permit and has none, finished or not. Exception, čl. 133 st. 6: "svaka građevina izgrađena do
31.05.1974. godine i koja se još uvijek koristi za predviđenu namjenu smatra se legalno izgrađenom građevinom, sa odobrenjem za građenje i
odobrenjem za upotrebu". Compliant: refusing any connection, temporary or permanent. -/
def connectionForbidden : Norm Request Decision :=
  { source := cantonSource "čl. 144 st. 2"
    scope := fun s => s.permitRequired = true ∧ s.permitIssued = false
    exceptions := [{ source := cantonSource "čl. 133 st. 6", holds := fun s => s.builtBefore1974 = true }]
    deontic := .duty fun _ c => c = .refuse }

/-- Every case of the federal permission that the cantonal ban governs is a genuine conflict. -/
theorem genuine_of (r : Reading) (s : Request) (ha : (connectionAllowed r).scope s) (hb : connectionForbidden.applies s) :
    GenuineConflict (connectionAllowed r) connectionForbidden :=
  ⟨s, ⟨Norm.applies_of_no_exceptions rfl ha, hb, ⟨.connectTemporarily, rfl, fun h => Decision.noConfusion h⟩⟩,
    unsettled_of_order_ne (fun e => Jurisdiction.noConfusion e) (fun h => h) (fun h => h)⟩

/-- The ban governs a building without a permit that no exception takes out. -/
theorem forbidden_applies (s : Request) (hp : s.permitRequired = true) (hi : s.permitIssued = false)
    (he : s.builtBefore1974 = false) : connectionForbidden.applies s := by
  refine ⟨⟨hp, hi⟩, ?_⟩
  intro e hm
  rw [List.mem_singleton.mp hm]
  exact fun h => Bool.noConfusion (he.symm.trans h)

/-- Witness: a finished house of 250 m² built without a building permit after 1974, in an area without planning documents, not being legalised. -/
def house : Request :=
  { permitRequired := true, permitIssued := false, finished := true, plans := .none, legalisationPending := false,
    certificate := true, procedureMet := true, builtBefore1974 := false }

/-- The same where only a plan of a wider area exists. -/
def houseWiderPlan : Request := { house with plans := .widerOnly }

/-- A house being legalised in an area that has its own plan. -/
def beingLegalised : Request :=
  { house with plans := .ofTheArea, legalisationPending := true }

/-- The witness in words: a house of 250 m² in Zeničko-dobojski kanton was built without a building permit in an area without planning
documents, and its owner has the certificate of the competent body. E čl. 78 st. 2 tač. a lets the operator connect it temporarily; ZDK
čl. 144 st. 2 forbids any connection of a building without a permit to the electricity network. -/
theorem conflict (r : Reading) : GenuineConflict (connectionAllowed r) connectionForbidden :=
  genuine_of r house ⟨rfl, rfl, rfl, rfl, rfl, Or.inl (by cases r <;> simp [Reading.noPlans, house])⟩ (forbidden_applies _ rfl rfl rfl)

/-- The same where the canton's spatial plan covers the area and no plan of the area itself was adopted, on the second reading. -/
theorem conflict_widerPlan : GenuineConflict (connectionAllowed .ofTheArea) connectionForbidden :=
  genuine_of _ houseWiderPlan ⟨rfl, rfl, rfl, rfl, rfl, Or.inl (by simp [Reading.noPlans, houseWiderPlan])⟩ (forbidden_applies _ rfl rfl rfl)

/-- The same for a building in the procedure of legalisation (E čl. 78 st. 2 tač. b). -/
theorem conflict_legalisation (r : Reading) : GenuineConflict (connectionAllowed r) connectionForbidden :=
  genuine_of r beingLegalised ⟨rfl, rfl, rfl, rfl, rfl, Or.inr rfl⟩ (forbidden_applies _ rfl rfl rfl)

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

/-- Control: a building of before 1974 counts as one with a permit in the canton. -/
theorem no_collision_before1974 (r : Reading) (s : Request) (h : s.builtBefore1974 = true) :
    ¬ Collide (connectionAllowed r) connectionForbidden s :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.mpr rfl, h⟩

end BihLaw.Findings.Bih2390
