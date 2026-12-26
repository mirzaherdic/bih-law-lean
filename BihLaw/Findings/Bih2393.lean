import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2393: temporary connection of a building without a building permit to the electricity network in Unsko-sanski kanton: 'može' (FBiH Zakon o električnoj energiji čl. 78 st. 2) vs 'ne mogu se priključiti' (USK Zakon o prostornom uređenju i građenju čl. 125 st. 2)

Federation: Zakon o električnoj energiji (E; Službene novine Federacije BiH 60/23). Canton: Zakon o prostornom uređenju i građenju (Službeni
glasnik Unsko-sanskog kantona 8/25 – prečišćeni tekst, 8/26; 8/26 applied in `corpus/`, it did not touch čl. 125).
Formalized in MH-1802.

**The canton's exceptions.** Čl. 125 st. 3 lets a dwelling or holiday house be connected temporarily if its legalisation is under way and it
is finished, with the written consent of st. 4. Čl. 127 takes out buildings finished by 23. 5. 1974, which 'ne smatraju se bespravno
izgrađenim'. Both are exceptions of the ban. Čl. 164 st. 2 makes approving the connection a criminal offence of the responsible person and
čl. 176 fines the legal person; neither repeats the exception of čl. 125 st. 3.

**Which buildings.** Both norms are about a building that needs a building permit and has none (`permitRequired`, `permitIssued`).
The canton asks no building permit for a house up to 200 m² (čl. 107 st. 1 tač. a; an urban-planning consent 'važi kao odobrenje za
građenje', st. 2), so the witness is larger.

**'Planski dokumenti'.** E does not define the term of čl. 78 st. 2 tač. a. The planning laws (USK čl. 27; FBiH Zakon o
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

namespace BihLaw.Findings.Bih2393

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
  /-- a dwelling or a holiday house ('stambeni i vikend objekti', čl. 125 st. 3) -/
  dwelling : Bool
  /-- the written consent of the body competent for building permits (čl. 125 st. 4) -/
  consent : Bool
  /-- finished by 23. 5. 1974 (čl. 127) -/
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
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o prostornom uređenju i građenju",
    gazette := "Službeni glasnik Unsko-sanskog kantona 8/25 – prečišćeni tekst, 8/26", article := article }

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

/-- USK čl. 125 st. 2: "Građevine izgrađene bez odobrenja za građenje ne mogu se priključiti na uređaje i instalacije komunalne i druge
infrastrukture (vodovod, kanalizacija, elektrovod, toplovod, telekomunikacijski vodovi, javni put i dr.)."

Conditions encoded: a building that needed a permit and has none. Exceptions: st. 3, "Izuzetno, objekti (stambeni i vikend objekti) izgrađeni
bez odobrenja za građenje mogu se privremeno priključiti …, ukoliko su ispunjeni sljedeći uslovi: a) da je u toku postupak njegove
legalizacije, b) da je stambeni ili vikend objekt izgrađen", with the consent of st. 4; čl. 127, "Građevine izgrađene do 23.05.1974. godine bez
odobrenja za građenje ne smatraju se bespravno izgrađenim građevinama." Compliant: refusing any connection. -/
def connectionForbidden : Norm Request Decision :=
  { source := cantonSource "čl. 125 st. 2"
    scope := fun s => s.permitRequired = true ∧ s.permitIssued = false
    exceptions :=
      [{ source := cantonSource "čl. 125 st. 3 i 4",
         holds := fun s => s.dwelling = true ∧ s.legalisationPending = true ∧ s.finished = true ∧ s.consent = true },
       { source := cantonSource "čl. 127", holds := fun s => s.builtBefore1974 = true }]
    deontic := .duty fun _ c => c = .refuse }

/-- Every case of the federal permission that the cantonal ban governs is a genuine conflict. -/
theorem genuine_of (r : Reading) (s : Request) (ha : (connectionAllowed r).scope s) (hb : connectionForbidden.applies s) :
    GenuineConflict (connectionAllowed r) connectionForbidden :=
  ⟨s, ⟨Norm.applies_of_no_exceptions rfl ha, hb, ⟨.connectTemporarily, rfl, fun h => Decision.noConfusion h⟩⟩,
    unsettled_of_order_ne (fun e => Jurisdiction.noConfusion e) (fun h => h) (fun h => h)⟩

/-- The ban governs a building without a permit that no exception takes out. -/
theorem forbidden_applies (s : Request) (hp : s.permitRequired = true) (hi : s.permitIssued = false)
    (he : (s.dwelling = false ∨ s.legalisationPending = false) ∧ s.builtBefore1974 = false) : connectionForbidden.applies s := by
  refine ⟨⟨hp, hi⟩, ?_⟩
  intro e hm
  rcases List.mem_cons.mp hm with hm | hm
  · rw [hm]
    intro h
    rcases he.1 with he | he
    · exact Bool.noConfusion (he.symm.trans h.1)
    · exact Bool.noConfusion (he.symm.trans h.2.1)
  · rw [List.mem_singleton.mp hm]
    exact fun h => Bool.noConfusion (he.2.symm.trans h)

/-- Witness: a finished house of 250 m² built without a building permit after 1974, in an area without planning documents, not being legalised. -/
def house : Request :=
  { permitRequired := true, permitIssued := false, finished := true, plans := .none, legalisationPending := false,
    certificate := true, procedureMet := true, dwelling := true, consent := false,
    builtBefore1974 := false }

/-- The same where only a plan of a wider area exists. -/
def houseWiderPlan : Request := { house with plans := .widerOnly }

/-- A business building being legalised in an area that has its own plan: the canton's exception is for dwellings and holiday houses only. -/
def beingLegalised : Request :=
  { house with plans := .ofTheArea, legalisationPending := true, dwelling := false }

/-- The witness in words: a house of 250 m² in Unsko-sanski kanton was built without a building permit in an area without planning documents;
its owner has the certificate of the competent body and no legalisation is under way. E čl. 78 st. 2 tač. a lets the operator connect it
temporarily; USK čl. 125 st. 2 forbids it, and the exception of st. 3 asks that legalisation is under way. -/
theorem conflict (r : Reading) : GenuineConflict (connectionAllowed r) connectionForbidden :=
  genuine_of r house ⟨rfl, rfl, rfl, rfl, rfl, Or.inl (by cases r <;> simp [Reading.noPlans, house])⟩ (forbidden_applies _ rfl rfl ⟨Or.inr rfl, rfl⟩)

/-- The same where the canton's spatial plan covers the area and no plan of the area itself was adopted, on the second reading. -/
theorem conflict_widerPlan : GenuineConflict (connectionAllowed .ofTheArea) connectionForbidden :=
  genuine_of _ houseWiderPlan ⟨rfl, rfl, rfl, rfl, rfl, Or.inl (by simp [Reading.noPlans, houseWiderPlan])⟩ (forbidden_applies _ rfl rfl ⟨Or.inr rfl, rfl⟩)

/-- The same for a business building in the procedure of legalisation (E čl. 78 st. 2 tač. b). -/
theorem conflict_legalisation (r : Reading) : GenuineConflict (connectionAllowed r) connectionForbidden :=
  genuine_of r beingLegalised ⟨rfl, rfl, rfl, rfl, rfl, Or.inr rfl⟩ (forbidden_applies _ rfl rfl ⟨Or.inl rfl, rfl⟩)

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

/-- Control: a finished dwelling being legalised, with the canton's consent, may be connected under both laws. -/
theorem no_collision_dwelling_legalised (r : Reading) (s : Request) (hd : s.dwelling = true) (hl : s.legalisationPending = true)
    (hf : s.finished = true) (hc : s.consent = true) : ¬ Collide (connectionAllowed r) connectionForbidden s :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_self _ _, hd, hl, hf, hc⟩

/-- Control: a building finished by 23. 5. 1974. -/
theorem no_collision_before1974 (r : Reading) (s : Request) (h : s.builtBefore1974 = true) :
    ¬ Collide (connectionAllowed r) connectionForbidden s :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_of_mem _ (List.mem_singleton.mpr rfl), h⟩

end BihLaw.Findings.Bih2393
