import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2392: temporary connection of a building without a building permit to the electricity network in Tuzlanski kanton: 'može' (FBiH Zakon o električnoj energiji čl. 78 st. 2) vs 'ne smije se dati priključak' (TK Zakon o prostornom uređenju i građenju čl. 139 st. 2)

Federation: Zakon o električnoj energiji (E; Službene novine Federacije BiH 60/23). Canton: Zakon o prostornom uređenju i građenju (Službene
novine Tuzlanskog kantona 6/11, 4/13, 15/13, 3/15, 2/16, 4/17, 22/22, 20/23, 7/26; amendments applied in `corpus/`, none touched čl. 139) and
Zakon o uvjetima i postupku legalizacije bespravno izgrađenih građevina (LEG; 3/26, official consolidated text).
Formalized in MH-1802.

**The canton's exception.** LEG čl. 6 st. 1 repeats the ban of čl. 139 st. 2; st. 2 and 3 take out the owner who asked for legalisation in
time, if the installations are sound, the owner signed a certified statement agreeing to disconnection, and the authority confirmed that
the building is on the images of 2022 (or was begun in time). It is written as an exception of the ban. So tač. a of the federal provision
collides whenever no request is pending, and tač. b only where the canton's further conditions are not met.

**Which buildings.** Both norms are about a building that needs a building permit and has none (`permitRequired`, `permitIssued`).
Works that need no building permit (čl. 109 st. 1 and 4: auxiliary buildings, kiosks up to 12 m²) are left out; a dwelling needs one.

**'Planski dokumenti'.** E does not define the term of čl. 78 st. 2 tač. a. The planning laws (TK čl. 25 st. 1; čl. 181 st. 2 applies the canton's plan until the municipal ones are adopted; FBiH Zakon o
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

namespace BihLaw.Findings.Bih2392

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
  /-- LEG čl. 6 st. 2: the request for legalisation was filed by 31. 12. 2026 (čl. 5 st. 1) -/
  filedInTime : Bool
  /-- LEG čl. 6 st. 2: the installations are in sound technical condition -/
  installationsSound : Bool
  /-- LEG čl. 6 st. 2: the owner signed the certified statement agreeing to disconnection -/
  statementSigned : Bool
  /-- LEG čl. 6 st. 3: the confirmation of the authority on the 2022 images or the time of building -/
  confirmation : Bool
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
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o prostornom uređenju i građenju",
    gazette := "Službene novine Tuzlanskog kantona 6/11, 4/13, 15/13, 3/15, 2/16, 4/17, 22/22, 20/23, 7/26", article := article }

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

/-- TK čl. 139 st. 2: "Za građevinu koja se gradi ili je izgrađena bez odobrenja za građenje ne smije se dati priključak na električnu mrežu,
javni vodovod, kanalizaciju i drugu komunalnu infrastrukturu." LEG čl. 6 st. 1 says the same of an unlawfully built building.

Conditions encoded: a building that needed a permit and has none, finished or not. Exception, LEG čl. 6 st. 2: "Iznimno, vlasniku izgrađene
građevine, koji je u roku iz članka 5. stavak (1) ovog zakona, podnio zahtjev za legalizaciju, dozvolit će se privremeno priključenje na
električnu mrežu … ukoliko su instalacije bespravno izgrađenih građevina u tehnički ispravnom stanju, a vlasnik … potpiše izjavu, ovjerenu kod
nadležnog organa, kojom potvrđuje suglasnost sa isključenjem priključka"; st. 3: "privremeno priključenje se može izvršiti uz potvrdu
Ministarstva, odnosno nadležnog općinskog/gradskog organa". Compliant: refusing any connection. -/
def connectionForbidden : Norm Request Decision :=
  { source := cantonSource "čl. 139 st. 2"
    scope := fun s => s.permitRequired = true ∧ s.permitIssued = false
    exceptions :=
      [{ source := { jurisdiction := .canton "Tuzlanski", rank := .law,
                     act := "Zakon o uvjetima i postupku legalizacije bespravno izgrađenih građevina",
                     gazette := "Službene novine Tuzlanskog kantona 3/26 – prečišćeni tekst", article := "čl. 6 st. 2 i 3" },
         holds := fun s => s.legalisationPending = true ∧ s.filedInTime = true ∧ s.installationsSound = true ∧
           s.statementSigned = true ∧ s.confirmation = true }]
    deontic := .duty fun _ c => c = .refuse }

/-- Every case of the federal permission that the cantonal ban governs is a genuine conflict. -/
theorem genuine_of (r : Reading) (s : Request) (ha : (connectionAllowed r).scope s) (hb : connectionForbidden.applies s) :
    GenuineConflict (connectionAllowed r) connectionForbidden :=
  ⟨s, ⟨Norm.applies_of_no_exceptions rfl ha, hb, ⟨.connectTemporarily, rfl, fun h => Decision.noConfusion h⟩⟩,
    unsettled_of_order_ne (fun e => Jurisdiction.noConfusion e) (fun h => h) (fun h => h)⟩

/-- The ban governs a building without a permit that no exception takes out. -/
theorem forbidden_applies (s : Request) (hp : s.permitRequired = true) (hi : s.permitIssued = false)
    (he : s.legalisationPending = false ∨ s.statementSigned = false) : connectionForbidden.applies s := by
  refine ⟨⟨hp, hi⟩, ?_⟩
  intro e hm
  rw [List.mem_singleton.mp hm]
  intro h
  rcases he with he | he
  · exact Bool.noConfusion (he.symm.trans h.1)
  · exact Bool.noConfusion (he.symm.trans h.2.2.2.1)

/-- Witness: a finished family house built without a building permit, in an area without planning documents; no legalisation was asked for. -/
def house : Request :=
  { permitRequired := true, permitIssued := false, finished := true, plans := .none, legalisationPending := false,
    certificate := true, procedureMet := true, filedInTime := false,
    installationsSound := true, statementSigned := false, confirmation := false }

/-- The same where only a plan of a wider area exists. -/
def houseWiderPlan : Request := { house with plans := .widerOnly }

/-- A house whose legalisation was asked for in time, in an area that has its own plan; its owner did not sign the certified statement of LEG
čl. 6 st. 2. -/
def beingLegalised : Request :=
  { house with plans := .ofTheArea, legalisationPending := true, filedInTime := true, confirmation := true }

/-- The witness in words: a family house in Tuzlanski kanton was built without a building permit in an area without planning documents; its
owner has the certificate of the competent body and did not ask for legalisation. E čl. 78 st. 2 tač. a lets the operator connect it
temporarily; TK čl. 139 st. 2 forbids any connection of a building without a permit to the electricity network. -/
theorem conflict (r : Reading) : GenuineConflict (connectionAllowed r) connectionForbidden :=
  genuine_of r house ⟨rfl, rfl, rfl, rfl, rfl, Or.inl (by cases r <;> simp [Reading.noPlans, house])⟩ (forbidden_applies _ rfl rfl (Or.inl rfl))

/-- The same where the canton's spatial plan covers the area and no plan of the area itself was adopted, on the second reading. -/
theorem conflict_widerPlan : GenuineConflict (connectionAllowed .ofTheArea) connectionForbidden :=
  genuine_of _ houseWiderPlan ⟨rfl, rfl, rfl, rfl, rfl, Or.inl (by simp [Reading.noPlans, houseWiderPlan])⟩ (forbidden_applies _ rfl rfl (Or.inl rfl))

/-- The same for a building in the procedure of legalisation (E čl. 78 st. 2 tač. b) whose owner did not sign the statement the canton asks. -/
theorem conflict_legalisation (r : Reading) : GenuineConflict (connectionAllowed r) connectionForbidden :=
  genuine_of r beingLegalised ⟨rfl, rfl, rfl, rfl, rfl, Or.inr rfl⟩ (forbidden_applies _ rfl rfl (Or.inr rfl))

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

/-- Control: where all conditions of LEG čl. 6 st. 2 and 3 are met, the canton allows the connection too. -/
theorem no_collision_legalisation_exception (r : Reading) (s : Request) (hl : s.legalisationPending = true) (hf : s.filedInTime = true)
    (hi : s.installationsSound = true) (hs : s.statementSigned = true) (hc : s.confirmation = true) :
    ¬ Collide (connectionAllowed r) connectionForbidden s :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.mpr rfl, hl, hf, hi, hs, hc⟩

end BihLaw.Findings.Bih2392
