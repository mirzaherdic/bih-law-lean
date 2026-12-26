import BihLaw.Defeasible

/-!
# BIH-2044, cross-check (MH-1807)

Second, blind formalization of BIH-2044: in Kanton Sarajevo the technical inspection of a building not
yet surveyed must be made within 15 days of the complete request (čl. 118 st. 4), and may not be made before the survey (FBiH
Zakon o premjeru i katastru nekretnina čl. 177 st. 3).
Written from the claim and the articles in `corpus/` only, before opening the first module or the finding's explanation.

## The texts

**KS Zakon o prostornom uređenju** (Službene novine Kantona Sarajevo 24/17, 1/18):

* čl. 116 st. 1: a structure built under a building permit is used only after a use permit, issued "na osnovu prethodno
  izvršenog tehničkog pregleda".
* čl. 117 st. 2: the investor attaches "a) kopiju katastarskog plana; b) pisanu izjavu izvođača o izvedenim radovima;
  c) pisani izvještaj o nadzoru nad građenjem …; d) energetski certifikat iz člana 92. stav (3)".
* čl. 118 st. 2: the inspection is made "po završetku izgradnje objekta"; st. 4: "Tehnički pregled vrši se u roku od 15
  dana od dana podnošenja potpunog zahtjeva za odobrenje za upotrebu, ili najviše osam dana od dana imenovanja komisije
  za tehnički pregled."
* čl. 119 st. 1: the commission is appointed within eight days of the complete request.
* čl. 122 st. 1: the grounds for refusing the request (no building permit, unapproved changes, another applicant, reopened
  proceedings, inspector's findings, costs not paid, land not arranged). A missing survey is not among them.
* čl. 134 st. 5: the service Centre obtains, of its own motion, the final building permit and "kopiju katastarskog plana s
  ucrtanim položajem građevine".

**FBiH Zakon o premjeru i katastru nekretnina** (Službeni list SRBiH 22/84 as amended; Službene novine Federacije BiH 61/22):

* čl. 177 st. 1: the builders "dužna su da odmah nakon izgradnje stambenih i poslovnih objekata, a prije tehničkog
  prijema i početka korišćenja izgrađenih objekata, podnesu prijavu … za geodetsko snimanje objekata."
* čl. 177 st. 3: "Ne može se izvršiti tehnički prijem zgrade, niti izdati odobrenje za njenu upotrebu dok se ne izvrši
  geodetsko snimanje objekta."
* čl. 176 st. 2: a change that needs work in the field, reported by 30 September, is decided "u roku od 90 dana od dana
  podnesene prijave"; st. 3: one reported later, by 31 May of the next year. So a survey reported at once may lawfully
  come after the cantonal time limit.
* čl. 198 st. 2: where no real property cadastre "po odredbama ovog zakona" is established, the earlier regulations
  apply until it is. So čl. 177 is read as governing only areas with that cadastre: a condition of the scope.

**Conditions, as encoded.**

* čl. 118 st. 4: a structure built under a building permit, all works finished, a complete request (the four attachments of
  čl. 117 st. 2, each a field). The grounds of čl. 122 st. 1 that can be seen before the inspection are an `Exception`, and
  so are proceedings begun before the act entered into force (čl. 178 st. 1).
* čl. 177 st. 3 of the federal law: a newly built building for housing or business, in an area with an established real
  property cadastre. It is a prohibition: no inspection and no use permit before the survey.
* The day of the survey is a fact of the situation: the cadastral administration (or a licensed surveyor) makes it, not the
  authority that inspects.

**Readings and doubts.**

* *Tehnički pregled and tehnički prijem.* The cantonal law says "tehnički pregled", the federal law "tehnički prijem". Both
  name the official examination of the finished building that precedes the use permit; čl. 177 st. 3 puts it beside
  the "odobrenje za upotrebu". Read as one act.
* *The plan with the building drawn in (čl. 134 st. 5).* The Centre obtains it, not the investor, and st. 5 ties neither the
  completeness of the request nor the time limit to it. The words do not say that the position is drawn after a survey of the
  finished building (it can come from the setting out, čl. 2 tač. m, or the plan of the permit), nor that the inspection
  waits. If the plan can be had only after a survey, st. 5 agrees with the federal rule about the permit, but čl. 118 st. 4
  still orders the inspection. It is not encoded as a condition.
* *Special regulations (čl. 118 st. 1).* The inspection checks also the "uvjetima za građevinu utvrđenim posebnim
  propisima": what is checked, not when it may be held.
* *Two time limits joined by 'ili'.* The more lenient reading is encoded: an inspection within either limit complies. In the
  witness the survey comes after both, so the choice does not matter.
* *Whose fault.* In the witness the investor reports the building for survey at once (čl. 177 st. 1); the survey is late
  only as far as čl. 176 st. 2 allows. An investor could wait for the survey before asking for the use permit, but neither
  act makes the authority's time limit depend on that.
* *Is the federal law in force?* The Zakon o zemljišnim knjigama FBiH čl. 93 keeps it in force except for the registration
  of rights, "do predaje katastra nekretnina sudovima, a najkasnije do isteka roka iz člana 84. stav (1)". Whether the time
  limit ends the exception or the whole law is not clear from the words; the Federation amended the law in 2022 (61/22), so
  it is read as in force. čl. 177 st. 3 does not concern the registration of rights.

## Priority

The norms belong to different legal orders (a canton and the Federation), so neither specialis nor posterior orders them, and
neither yields: KS čl. 179 fills the act's gaps with federal bylaws on spatial planning only "ukoliko nisu u suprotnosti sa
ovim zakonom", and the federal law has no clause on cantonal laws. The collision is genuine.
-/

namespace BihLaw.Findings.Bih2044CrossCheck

open BihLaw

/-- A finished structure for which a use permit is requested. Days are counted on one calendar line. -/
structure Situation where
  /-- the structure is a building ('zgrada'), not a road, a pipeline or the like -/
  building : Bool
  /-- newly built ('nakon izgradnje') -/
  newlyBuilt : Bool
  /-- a building for housing or business ('stambenih i poslovnih objekata') -/
  housingOrBusiness : Bool
  /-- the real property cadastre is established in the area (federal law čl. 198 st. 2) -/
  realPropertyCadastre : Bool
  /-- built under a building permit -/
  buildingPermit : Bool
  /-- all permitted works are finished -/
  worksFinished : Bool
  /-- čl. 117 st. 2 tač. a: a copy of the cadastral plan is attached -/
  cadastralPlanCopy : Bool
  /-- čl. 117 st. 2 tač. b: the contractor's written statement is attached -/
  contractorStatement : Bool
  /-- čl. 117 st. 2 tač. c: the written report on supervision is attached -/
  supervisionReport : Bool
  /-- čl. 117 st. 2 tač. d: the energy certificate is attached -/
  energyCertificate : Bool
  /-- a ground of čl. 122 st. 1 for refusing the request without an inspection -/
  refusalGround : Bool
  /-- the proceedings began before the act entered into force (čl. 178 st. 1) -/
  begunUnderOldLaw : Bool
  /-- the day the complete request was filed -/
  requestDay : Nat
  /-- the day the inspection commission was appointed -/
  commissionDay : Nat
  /-- the day of the geodetic survey of the building, if it is ever made -/
  surveyed : Option Nat

/-- What the authority and its commission do: the day of the technical inspection and of the use permit, if any. -/
structure Conduct where
  inspected : Option Nat
  usePermit : Option Nat

def ksZakon (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law,
    act := "Zakon o prostornom uređenju Kantona Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 24/17, 1/18", article }

def premjer (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o premjeru i katastru nekretnina",
    gazette := "Službeni list SRBiH 22/84, 12/87, 26/90, 36/90; Službeni list RBiH 4/93, 13/94 (not applied); " ++
      "Službene novine Federacije BiH 61/22", article }

/-- čl. 117 st. 2: the request has all its attachments. -/
def CompleteRequest (s : Situation) : Prop :=
  s.cadastralPlanCopy = true ∧ s.contractorStatement = true ∧ s.supervisionReport = true ∧ s.energyCertificate = true

/-- KS čl. 118 st. 4: "Tehnički pregled vrši se u roku od 15 dana od dana podnošenja potpunog zahtjeva za odobrenje za
upotrebu, ili najviše osam dana od dana imenovanja komisije za tehnički pregled." Conditions: built under a permit
(čl. 116 st. 1), works finished (čl. 118 st. 2), a complete request (čl. 117 st. 2). Compliant: the inspection is held
within either time limit. In force 30. 6. 2017. -/
def inspectInTime : Norm Situation Conduct :=
  { source := ksZakon "čl. 118 st. 4"
    enacted := 20170630
    scope := fun s => s.buildingPermit = true ∧ s.worksFinished = true ∧ CompleteRequest s
    exceptions := [{ source := ksZakon "čl. 122 st. 1", holds := fun s => s.refusalGround = true },
      { source := ksZakon "čl. 178 st. 1", holds := fun s => s.begunUnderOldLaw = true }]
    deontic := .duty fun s c =>
      ∃ d, c.inspected = some d ∧ (d ≤ s.requestDay + 15 ∨ d ≤ s.commissionDay + 8) }

/-- FBiH Zakon o premjeru i katastru nekretnina, čl. 177 st. 3: "Ne može se izvršiti tehnički prijem zgrade, niti izdati
odobrenje za njenu upotrebu dok se ne izvrši geodetsko snimanje objekta." Conditions: a building ('zgrada') newly built for
housing or business (st. 1, whose survey st. 3 speaks of), in an area where the real property cadastre is established
(čl. 198 st. 2). Compliant: any inspection, and any use permit, comes on or after the day of the survey. -/
def surveyFirst : Norm Situation Conduct :=
  { source := premjer "čl. 177 st. 3"
    enacted := 19840719
    scope := fun s => s.building = true ∧ s.newlyBuilt = true ∧ s.housingOrBusiness = true ∧
      s.realPropertyCadastre = true
    deontic := .duty fun s c =>
      (∀ d, c.inspected = some d → ∃ v, s.surveyed = some v ∧ v ≤ d) ∧
      (∀ d, c.usePermit = some d → ∃ v, s.surveyed = some v ∧ v ≤ d) }

/-- The witness: a new residential building in Kanton Sarajevo, in an area with a real property cadastre, built under a
permit and finished. On day 0, in spring, the investor reports it for survey and files the complete request, with a copy of the
cadastral plan. The commission is appointed on day 8. The building is surveyed on day 60, within the 90 days of čl. 176
st. 2. The cantonal law wants the inspection by day 16 at the latest; the federal law allows none before day 60. -/
def witness : Situation :=
  { building := true, newlyBuilt := true, housingOrBusiness := true, realPropertyCadastre := true,
    buildingPermit := true, worksFinished := true, cadastralPlanCopy := true, contractorStatement := true,
    supervisionReport := true, energyCertificate := true, refusalGround := false, begunUnderOldLaw := false,
    requestDay := 0, commissionDay := 8, surveyed := some 60 }

theorem collide : Collide inspectInTime surveyFirst witness := by
  refine ⟨⟨by simp [inspectInTime, CompleteRequest, witness], ?_⟩, ⟨by simp [surveyFirst, witness], ?_⟩, ?_⟩
  · intro e he
    simp [inspectInTime] at he
    rcases he with he | he <;> subst he <;> simp [witness]
  · intro e he
    simp [surveyFirst] at he
  · intro c ⟨⟨d, hd, hlim⟩, hs, _⟩
    obtain ⟨v, hv, hle⟩ := hs d hd
    simp only [witness, Option.some.injEq] at hv hlim
    omega

/-- Different legal orders, and neither norm yields to the other. -/
theorem unsettled : ¬ Settled inspectInTime surveyFirst ∧ ¬ Settled surveyFirst inspectInTime :=
  unsettled_of_order_ne (by simp [inspectInTime, surveyFirst, ksZakon, premjer]) (fun h => h) (fun h => h)

/-- The finished, reported, not yet surveyed building of `witness` must be inspected within the cantonal time limit and may
not be inspected before the survey, which comes later. No conduct of the authority honours both. -/
theorem conflict : GenuineConflict inspectInTime surveyFirst :=
  ⟨witness, collide, unsettled⟩

/-- The control: where the survey was made by the day of the request, an inspection on that day honours both norms. The
conflict exists only for buildings surveyed after the time limit. -/
theorem no_clash_when_surveyed (s : Situation) (v : Nat) (hv : s.surveyed = some v) (hle : v ≤ s.requestDay) :
    ¬ Deontic.Clash inspectInTime.deontic surveyFirst.deontic s := by
  intro h
  refine h ⟨some s.requestDay, none⟩ ⟨⟨s.requestDay, rfl, Or.inl (Nat.le_add_right _ _)⟩, ?_, ?_⟩
  · intro d hd
    cases hd
    exact ⟨v, hv, hle⟩
  · intro d hd
    cases hd

end BihLaw.Findings.Bih2044CrossCheck
