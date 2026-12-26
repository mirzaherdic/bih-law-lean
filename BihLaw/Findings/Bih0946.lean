import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0946: temporary connection of a building under legalisation to the public networks: 'dozvolit će se' (TK Zakon o uvjetima i postupku legalizacije bespravno izgrađenih građevina čl. 6 st. 2) vs a criminal offence of the responsible person who approves it (FBiH Zakon o prostornom planiranju i korištenju zemljišta čl. 100 st. 2)

Tuzlanski kanton: Zakon o uvjetima i postupku legalizacije bespravno izgrađenih građevina (LEG; Službene novine Tuzlanskog
kantona 3/26, official consolidated text). Federation: Zakon o prostornom planiranju i korištenju zemljišta na nivou Federacije
Bosne i Hercegovine (Službene novine Federacije BiH 2/06, 72/07, 32/08, 4/10, 13/10, 45/10, 85/21, 92/21, 72/24; amendments applied
in `corpus/`). Formalized in MH-902; the twin of BIH-0770.

**The reach of FBiH čl. 100 st. 2.** As in BIH-0770: the act's subject is land use 'na nivou Federacije' (čl. 1), yet čl. 100 st. 2 defines
its object by any competent body ('objekta izgrađenog bez odobrenja nadležnog organa'). Two readings, `Reach`: `.anyBuilding`, the
provision as worded, on which `conflict` rests, and `.federalCompetence`, only buildings whose permit the Ministry of the
Federation issues (čl. 40 st. 1). On the narrow reading an ordinary house is outside the federal provision
(`apart_if_narrow_and_cantonal`), and a collision needs a building of federal competence whose owner filed a request under LEG
(`conflict_federalCompetence`). LEG čl. 6 st. 2 does not exclude one in its words, but LEG čl. 4 leaves the procedure to bodies acting
'u okviru nadležnosti utvrđenih Zakonom o prostornom uređenju i građenju', so that case is doubtful.

**Permission or duty.** 'Dozvolit će se' at least allows the connection (`connectionAllowed`); it can also be read as ordering it, and
then two duties collide in the same situation (`conflict_as_duty`).

**The conditions of LEG čl. 6** are encoded: st. 1–2 (a request filed in time, sound installations, the certified statement) and st. 3
(the confirmation of the authority). That a connection follows the utility's technical rules is no condition of the text.

**Electricity** (added in MH-1202, the cross-check). The FBiH Zakon o električnoj energiji (Službene novine Federacije BiH 60/23)
čl. 78 st. 2 tač. b lets the operator connect a building without a permit temporarily "ako je izgrađeni objekat u postupku
legalizacije", with a certificate of the body competent for building permits. It is a later federal law, special to electricity.
It takes the case out of the offence of čl. 100 st. 2: same legal order and rank, later, and no rule points back (`electricity_settled`,
MH-1802, which settled the point MH-1202 left open). It is written as an exception of that norm, so the collision is proved for the water
supply and the sewer only.

**Priority.** Two legal orders, so *lex specialis* and *lex posterior* do not order the norms (`unsettled_of_order_ne`); no text yields.
FBiH čl. 116a obliges the cantons to harmonise their laws and does not say which norm applies until they do.
-/

namespace BihLaw.Findings.Bih0946

open BihLaw

/-- Whose permit the building needs. -/
inductive Competence where
  /-- the cantonal Ministry or the municipal/city service (LEG čl. 4) -/
  | cantonal
  /-- the Ministry of the Federation (FBiH čl. 40 st. 1) -/
  | federal
  deriving DecidableEq, Repr

/-- Why the building counts as unlawfully built (LEG čl. 2). -/
inductive Irregularity where
  | noPermit
  /-- a permit exists, but the investor departed from its conditions -/
  | departedFromPermit
  deriving DecidableEq, Repr

/-- The network the connection is to. -/
inductive Network where
  | electricity
  | water
  | sewer
  /-- 'druga komunalna infrastruktura', e.g. district heating -/
  | other
  deriving DecidableEq, Repr

/-- A request of the owner of an unlawfully built building to be connected, put to the legal person that runs the network. -/
structure Request where
  competence : Competence
  irregularity : Irregularity
  network : Network
  /-- the owner filed the request for legalisation within the term of LEG čl. 5 st. 1, and it is pending -/
  legalisationPending : Bool
  /-- the installations are in sound technical condition (st. 2; assessed by the utility, st. 4) -/
  installationsSound : Bool
  /-- the owner signed the certified statement agreeing to disconnection (st. 2) -/
  statementSigned : Bool
  /-- the authority confirmed that the building is on the orthophoto images or was begun in time (st. 3) -/
  confirmation : Bool
  deriving Repr

/-- What the responsible person in the legal person does. -/
inductive Decision where
  | approve
  | refuse
  deriving DecidableEq, Repr

/-- LEG čl. 6 st. 2: "Iznimno, vlasniku izgrađene građevine, koji je u roku iz članka 5. stavak (1) ovog zakona, podnio zahtjev za
legalizaciju, dozvolit će se privremeno priključenje na električnu mrežu, javni vodovod, kanalizaciju i drugu komunalnu
infrastrukturu, ukoliko su instalacije bespravno izgrađenih građevina u tehnički ispravnom stanju, a vlasnik … potpiše izjavu,
ovjerenu kod nadležnog organa, kojom potvrđuje suglasnost sa isključenjem priključka …"; st. 3: "… privremeno priključenje se može
izvršiti uz potvrdu Ministarstva, odnosno nadležnog općinskog/gradskog organa da se građevina nalazi na ortofoto snimcima …" -/
def connectionConditions (s : Request) : Prop :=
  s.legalisationPending = true ∧ s.installationsSound = true ∧ s.statementSigned = true ∧ s.confirmation = true

def legSource : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law,
    act := "Zakon o uvjetima i postupku legalizacije bespravno izgrađenih građevina",
    gazette := "Službene novine Tuzlanskog kantona 3/26 – prečišćeni tekst", article := "čl. 6 st. 2" }

/-- LEG čl. 6 st. 2 with st. 3 (quoted above), as a permission. Allowed: approving the temporary connection. -/
def connectionAllowed : Norm Request Decision :=
  { source := legSource, scope := connectionConditions, deontic := .permission fun _ c => c = .approve }

/-- The same provision read as an order. Compliant: approving the temporary connection. -/
def connectionOrdered : Norm Request Decision :=
  { source := legSource, scope := connectionConditions, deontic := .duty fun _ c => c = .approve }

/-- The two readings of which buildings FBiH čl. 100 st. 2 reaches (see the header). -/
inductive Reach where
  | anyBuilding
  | federalCompetence
  deriving DecidableEq, Repr

def Reach.covers : Reach → Request → Prop
  | .anyBuilding, _ => True
  | .federalCompetence, s => s.competence = .federal

/-- FBiH čl. 100 st. 2: "Odgovorno lice u pravnom licu koje odobri priključenje bespravno sagrađenog objekta (objekta izgrađenog bez
odobrenja nadležnog organa) na javnu mrežu vodovoda, kanalizacije ili elektromrežu kaznit će se kaznom zatvora u trajanju od jedne
do tri godine."

Conditions encoded: a building built without a permit (not one built against its permit); water, sewer or electricity; the reach
`r`. A criminal offence is read as a prohibition of the act it describes. The provision has no exception for a temporary connection
or a pending request. Exception from another law: the temporary electricity connection of a building being legalised (Zakon o
električnoj energiji čl. 78 st. 2 tač. b; see the header). Compliant: not approving. -/
def connectionPunished (r : Reach) : Norm Request Decision :=
  { source := { jurisdiction := .fbih, rank := .law,
                act := "Zakon o prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 2/06, 72/07, 32/08, 4/10, 13/10, 45/10, 85/21, 92/21, 72/24",
                article := "čl. 100 st. 2" }
    scope := fun s => s.irregularity = .noPermit ∧ s.network ≠ .other ∧ r.covers s
    exceptions :=
      [{ source := { jurisdiction := .fbih, rank := .law,
                     act := "Zakon o električnoj energiji Federacije Bosne i Hercegovine",
                     gazette := "Službene novine Federacije BiH 60/23", article := "čl. 78 st. 2 tač. b" },
         holds := fun s => s.network = .electricity ∧ s.legalisationPending = true ∧ s.confirmation = true }]
    deontic := .duty fun _ c => c ≠ .approve }

/-- The federal provision governs a building without a permit within its reach, on a network other than electricity. -/
theorem punished_applies (r : Reach) (s : Request) (hi : s.irregularity = .noPermit) (hn : s.network ≠ .other)
    (he : s.network ≠ .electricity) (hr : r.covers s) : (connectionPunished r).applies s := by
  refine ⟨⟨hi, hn, hr⟩, ?_⟩
  intro e hm
  rw [List.mem_singleton.mp hm]
  exact fun h => he h.1

/-- Every case of the cantonal provision that the federal one reaches, electricity apart, is a genuine conflict. -/
theorem genuine_of (r : Reach) (s : Request) (h : connectionConditions s) (hi : s.irregularity = .noPermit)
    (hn : s.network ≠ .other) (he : s.network ≠ .electricity) (hr : r.covers s) :
    GenuineConflict connectionAllowed (connectionPunished r) :=
  ⟨s, ⟨Norm.applies_of_no_exceptions rfl h, punished_applies r s hi hn he hr,
      ⟨.approve, rfl, fun hc => hc rfl⟩⟩,
    unsettled_of_order_ne (fun e => Jurisdiction.noConfusion e) (fun h => h) (fun h => h)⟩

/-- Witness: a family house built without a permit, its legalisation pending; the water main. -/
def house : Request :=
  { competence := .cantonal, irregularity := .noPermit, network := .water, legalisationPending := true,
    installationsSound := true, statementSigned := true, confirmation := true }

/-- A building that needed the permit of the Ministry of the Federation, otherwise the same. -/
def federalBuilding : Request := { house with competence := .federal }

/-- The witness in words: the owner of a house in Tuzla built without a permit has filed for legalisation in time; the installations
are sound, the certified statement is signed and the authority's confirmation is there. LEG čl. 6 st. 2 says the temporary connection
to the water main is to be allowed. FBiH čl. 100 st. 2 punishes the utility's responsible person who approves it with one to three
years in prison, since the house was built 'bez odobrenja nadležnog organa' and still has no permit. -/
theorem conflict : GenuineConflict connectionAllowed (connectionPunished .anyBuilding) :=
  genuine_of _ house ⟨rfl, rfl, rfl, rfl⟩ rfl (by decide) (by decide) trivial

/-- The same with čl. 6 st. 2 read as an order: approve, and do not approve. -/
theorem conflict_as_duty : GenuineConflict connectionOrdered (connectionPunished .anyBuilding) :=
  ⟨house, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩,
      punished_applies _ _ rfl (by decide) (by decide) trivial, fun _ h => h.2 h.1⟩,
    unsettled_of_order_ne (fun e => Jurisdiction.noConfusion e) (fun h => h) (fun h => h)⟩

/-- On the narrow reading of FBiH čl. 100 st. 2, for a building of federal competence, if LEG čl. 6 st. 2 covers it. -/
theorem conflict_federalCompetence : GenuineConflict connectionAllowed (connectionPunished .federalCompetence) :=
  genuine_of _ federalBuilding ⟨rfl, rfl, rfl, rfl⟩ rfl (by decide) (by decide) rfl

/-- On the narrow reading, a building of cantonal competence is no case of the federal provision. -/
theorem apart_if_narrow_and_cantonal (s : Request) (h : s.competence = .cantonal) :
    ¬ Collide connectionAllowed (connectionPunished .federalCompetence) s := by
  intro ⟨_, hb, _⟩
  have hf : s.competence = .federal := hb.1.2.2
  exact Competence.noConfusion (h.symm.trans hf)

/-- Control: a building with a permit whose conditions were not kept is unlawful under LEG and no object of the offence. -/
theorem apart_if_departed (r : Reach) (s : Request) (h : s.irregularity = .departedFromPermit) :
    ¬ Collide connectionAllowed (connectionPunished r) s :=
  fun ⟨_, hb, _⟩ => Irregularity.noConfusion (h.symm.trans hb.1.1)

/-- Control: electricity, with the later electricity law as an exception. -/
theorem apart_if_electricity (r : Reach) (s : Request) (h : s.network = .electricity) :
    ¬ Collide connectionAllowed (connectionPunished r) s :=
  fun ⟨ha, hb, _⟩ => hb.2 _ (List.mem_singleton.mpr rfl) ⟨h, ha.1.1, ha.1.2.2.2⟩

/-- Control: a network the federal provision does not name. -/
theorem apart_if_other_network (r : Reach) (s : Request) (h : s.network = .other) :
    ¬ Collide connectionAllowed (connectionPunished r) s :=
  fun ⟨_, hb, _⟩ => hb.1.2.1 h

/-! ### Čl. 78 st. 2 of the electricity law against the offence (MH-1802)

Two federal laws of one rank. The offence is čl. 100 st. 2 of the law 2/06 (published 18. 1. 2006, in force on the eighth day, 26. 1. 2006), which
no amending law changed; the electricity law 60/23 is in force since 17. 8. 2023. Neither has a clause on the other. -/

/-- A connection of a building built without the permit it needed, for both cases of E čl. 78 st. 2. -/
structure FederalCase where
  competence : Competence
  network : Network
  temporary : Bool
  certificate : Bool
  /-- 'na području gdje nisu doneseni planski dokumenti' (tač. a) -/
  noPlanningDocuments : Bool
  /-- 'u postupku legalizacije' (tač. b) -/
  legalisationPending : Bool
  deriving Repr

/-- FBiH čl. 100 st. 2 (quoted at `connectionPunished`), without the exception. -/
def offence (r : Reach) : Norm FederalCase Decision :=
  { source := { jurisdiction := .fbih, rank := .law,
                act := "Zakon o prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 2/06, 72/07, 32/08, 4/10, 13/10, 45/10, 85/21, 92/21, 72/24",
                article := "čl. 100 st. 2" }
    enacted := 20060126
    scope := fun s => s.network ≠ .other ∧ (r = .federalCompetence → s.competence = .federal)
    deontic := .duty fun _ c => c ≠ .approve }

/-- E čl. 78 st. 2: "Izuzetno od stava (1) ovog člana, operator distributivnog sistema može izvršiti privremeno priključenje na distributivnu
mrežu objekata izgrađenih bez odobrenja za građenje uz uvjerenje izdato od strane organa uprave nadležnog za izdavanje odobrenja za građenje …
a) ako se izgrađeni objekat nalazi na području gdje nisu doneseni planski dokumenti, b) ako je izgrađeni objekat u postupku legalizacije." The
operator is a legal person; what it may do, its responsible person may approve. -/
def temporaryConnection : Norm FederalCase Decision :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o električnoj energiji Federacije Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 60/23", article := "čl. 78 st. 2" }
    enacted := 20230817
    scope := fun s => s.network = .electricity ∧ s.temporary = true ∧ s.certificate = true ∧
      (s.noPlanningDocuments = true ∨ s.legalisationPending = true)
    deontic := .permission fun _ c => c = .approve }

/-- The electricity law prevails over the offence, on both readings of the offence's reach: it is the later law of the same order and rank, and
the offence, which covers the water supply too, is not the narrower norm. -/
theorem electricity_settled (r : Reach) : Settled temporaryConnection (offence r) := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by cases r <;> decide, by cases r <;> decide, by cases r <;> decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis =>
    exact Network.noConfusion (hp.2.2.1 ⟨.federal, .water, true, true, true, true⟩ ⟨by decide, fun _ => rfl⟩).1
  | posterior => exact absurd hp.2.2.2.2 (by cases r <;> decide)
  | express => exact hp.elim id (fun h => h.1)
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (by cases r <;> decide)
    · exact Jurisdiction.noConfusion h.1
    · exact h

/-- On the offence as worded (any building without a permit) the electricity law is also the special one. -/
theorem electricity_special : PrevailsBy .specialis temporaryConnection (offence .anyBuilding) :=
  ⟨rfl, rfl, fun _ h => ⟨fun e => Network.noConfusion (h.1.symm.trans e), fun e => Reach.noConfusion e⟩,
    ⟨.cantonal, .water, true, true, true, true⟩, ⟨by decide, fun e => Reach.noConfusion e⟩, fun h => Network.noConfusion h.1⟩

end BihLaw.Findings.Bih0946
