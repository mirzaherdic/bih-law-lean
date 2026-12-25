import BihLaw.Defeasible

/-!
# BIH-2044: technical inspection of a building not yet surveyed, in Kanton Sarajevo: within 15 days of the complete request (KS Zakon o prostornom uređenju čl. 118 st. 4) and not before the geodetic survey (FBiH Zakon o premjeru i katastru nekretnina čl. 177 st. 3)

* Zakon o prostornom uređenju Kantona Sarajevo (KS; 24/17, 1/18) čl. 118 st. 4: 'Tehnički pregled vrši se u roku od 15 dana od dana podnošenja potpunog zahtjeva za
  odobrenje za upotrebu, ili najviše osam dana od dana imenovanja komisije za tehnički pregled.' Čl. 119 st. 1: the commission is appointed within eight
  days of the complete request.
* KS čl. 117 st. 2: the investor encloses 'a) kopiju katastarskog plana', the contractor's statement, the supervision report and the energy certificate.
* KS čl. 121 st. 1: the use permit is issued 'na osnovu pozitivne ocjene iz zapisnika … u roku od osam dana od dana dostave zapisnika'.
* FBiH Zakon o premjeru i katastru nekretnina (PKN; 22/84 to 61/22) čl. 177 st. 3: 'Ne može se izvršiti tehnički prijem zgrade, niti izdati odobrenje
  za njenu upotrebu dok se ne izvrši geodetsko snimanje objekta.' Čl. 176 st. 2 gives the municipal geodetic administration 90 days for a reported change that
  needs a survey on the ground. The law applies where a real property cadastre is established (čl. 198 st. 2, 211).

Formalized in MH-1472.

**Both bind the authority and its commission.** The cantonal law sets the day by which the inspection must be held; the federal law forbids holding it before the
survey. If the building is not surveyed by that day, holding the inspection breaks the one and not holding it the other.

**A request without the survey is complete.** Čl. 117 st. 2 asks for 'kopiju katastarskog plana', no more. The law knows the other document and names it
where it means it: čl. 134 st. 5 has the authority's own Centre obtain, 'po službenoj dužnosti', 'kopiju katastarskog plana s ucrtanim položajem
građevine'. So the copy that shows the building is not the investor's to enclose, its absence does not stop the 15 days, and no provision extends them until
the Centre has it. The missing survey is no ground for refusing the request either (čl. 122 st. 1). Were the enclosed copy one with the surveyed building, only surveyed
buildings would come to inspection and nothing would collide (`no_clash_if_surveyed`).

**Tehnički prijem.** The PKN of 1984 speaks of 'tehnički prijem', the cantonal law of 'tehnički pregled'; they are read as one act, the official check of the
finished building on which the use permit rests. Čl. 118 st. 1 names 'uvjetima za građevinu utvrđenim posebnim propisima' among what the building is inspected against, not as a condition
for holding the inspection.

**Priority.** A cantonal law against a federal one: neither specialis nor posterior orders norms of two legal orders, and neither text gives way to the other:
`unsettled_of_order_ne`.

**The use permit.** Čl. 177 st. 3 forbids that too, so the clash does not depend on whether 'tehnički prijem' is the inspection: `permit_conflict`.

Other choices. The day is counted from the complete request. The case is that of a whole building, not of a part put into use earlier. The two periods of the
paragraph on the inspection are joined by 'ili'; the norm is met when either is kept, the reading that leaves the authority more time.
-/

namespace BihLaw.Findings.Bih2044

open BihLaw

/-- A request for a use permit. Days are counted from the day the complete request is filed. -/
structure Request where
  /-- the finished structure is a building ('zgrada') that needs a use permit, built as permitted -/
  building : Bool
  /-- it stands where a real property cadastre is established -/
  inCadastreArea : Bool
  /-- everything the cantonal law asks for is enclosed -/
  complete : Bool
  /-- the day on which the inspection commission is appointed -/
  appointed : Nat
  /-- the day on which the geodetic survey of the building is done -/
  surveyed : Nat
  deriving Repr

/-- What the authority and its commission do: the days of the inspection, of the delivery of its record and of the use permit, if any. -/
structure Handling where
  inspection : Option Nat
  record : Option Nat
  permit : Option Nat
  deriving Repr

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o prostornom uređenju Kantona Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 24/17, 1/18", article }

/-- KS čl. 118 st. 4 (quoted above), with čl. 116 st. 1 and čl. 117 st. 2. Conditions: a building that needs a use permit; a complete request. Compliant: the inspection is held within 15 days
of the request or eight of the appointment. -/
def inspectionDue : Norm Request Handling :=
  { source := cantonal "čl. 118 st. 4"
    scope := fun s => s.building = true ∧ s.complete = true
    deontic := .duty fun s h => ∃ d, h.inspection = some d ∧ (d ≤ 15 ∨ d ≤ s.appointed + 8) }

/-- PKN čl. 177 st. 3 (quoted above). Conditions: a building, where a real property cadastre is established. Compliant: no inspection and no use permit
before the day of the survey. -/
def surveyFirst : Norm Request Handling :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o premjeru i katastru nekretnina",
        gazette := "Službeni list SRBiH 22/84, 12/87, 26/90, 36/90; Službeni list RBiH 4/93, 13/94 (not applied); Službene novine Federacije BiH 61/22",
        article := "čl. 177 st. 3" }
    scope := fun s => s.building = true ∧ s.inCadastreArea = true
    deontic := .duty fun s h => (∀ d, h.inspection = some d → s.surveyed ≤ d) ∧ (∀ d, h.permit = some d → s.surveyed ≤ d) }

/-- An investor in Sarajevo finishes a residential building, reports it for survey and files the complete request on the same day. The commission is appointed on the eighth
day (KS čl. 119 st. 1); the geodetic administration surveys the building on the 60th, within its 90 days. -/
def witness : Request :=
  { building := true, inCadastreArea := true, complete := true, appointed := 8, surveyed := 60 }

/-- Every building not surveyed when both periods for the inspection have run out. -/
theorem collide_of_late_survey (s : Request) (ha : inspectionDue.applies s) (hb : surveyFirst.applies s)
    (h1 : 15 < s.surveyed) (h2 : s.appointed + 8 < s.surveyed) : Collide inspectionDue surveyFirst s := by
  refine ⟨ha, hb, ?_⟩
  intro h ⟨⟨d, hd, hle⟩, hs, _⟩
  have := hs d hd
  omega

/-- **BIH-2044.** In the witness situation the inspection must be held by day 16 at the latest and may not be held before day 60. -/
theorem conflict : GenuineConflict inspectionDue surveyFirst :=
  ⟨witness,
    collide_of_late_survey witness (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩) (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩)
      (by decide) (by decide),
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- KS čl. 121 st. 1 (quoted above), for a record with a positive opinion delivered on day `record`: the permit is issued within eight days. -/
def permitDue (record : Nat) : Norm Request Handling :=
  { source := cantonal "čl. 121 st. 1"
    scope := fun s => s.building = true ∧ s.complete = true
    deontic := .duty fun _ h => h.record = some record → ∃ d, h.permit = some d ∧ d ≤ record + 8 }

/-- If the inspection has been held in time and its record, with a positive opinion, delivered on day 24, the use permit is due by day 32 and forbidden until
day 60: no handling with that record honours both. -/
theorem permit_conflict (h : Handling) (hr : h.record = some 24) :
    ¬ ((∀ q, (permitDue 24).deontic = .duty q → q witness h) ∧ (∀ q, surveyFirst.deontic = .duty q → q witness h)) := by
  intro ⟨hp, hs⟩
  obtain ⟨d, hd, hle⟩ := hp _ rfl hr
  have h2 : (60 : Nat) ≤ d := (hs _ rfl).2 d hd
  omega

/-- Control: once the building is surveyed before the request, an inspection on day 15 honours both. -/
theorem no_clash_if_surveyed (s : Request) (h : s.surveyed = 0) :
    ∃ c, (∀ q, inspectionDue.deontic = .duty q → q s c) ∧ (∀ q, surveyFirst.deontic = .duty q → q s c) := by
  refine ⟨⟨some 15, none, none⟩, ?_, ?_⟩
  · intro q hq; cases hq; exact ⟨15, rfl, Or.inl (Nat.le_refl _)⟩
  · intro q hq; cases hq
    exact ⟨fun d _ => by rw [h]; exact Nat.zero_le d, fun _ hd => by cases hd⟩

end BihLaw.Findings.Bih2044
