import BihLaw.Defeasible

/-!
# BIH-2045: technical inspection of a building not yet surveyed, in Županija Posavska: within 30 days of the complete request (ŽP Zakon o prostornom uređenju i građenju čl. 142 st. 4) and not before the geodetic survey (FBiH Zakon o premjeru i katastru nekretnina čl. 177 st. 3)

* Zakon o prostornom uređenju i građenju Županije Posavske (ŽP; 6/16, 10/19, 9/24) čl. 142 st. 4: 'Tehnički pregled mora se obaviti u roku od najviše 30 dana od dana podnošenja
  potpunog zahtjeva za izdavanje uporabne dozvole ili najviše 20 dana od dana imenovanja Povjerenstva za tehnički pregled.' Čl. 143 st. 1: the commission is formed
  within eight days of the complete request.
* ŽP čl. 141 st. 2: the investor encloses the final building permit, the contractor's statement and the supervising engineer's final report.
* ŽP čl. 145 st. 3: where the record shows no defects, the service 'dužna je u roku od sedam (7) dana od dana prijema zapisnika, izdati uporabnu dozvolu'.
* ŽP čl. 140 st. 2: houses up to 300 m² and the works of čl. 121 st. 1 get a completion decision instead of a use permit.
* FBiH Zakon o premjeru i katastru nekretnina (PKN; 22/84 to 61/22) čl. 177 st. 3: 'Ne može se izvršiti tehnički prijem zgrade, niti izdati odobrenje
  za njenu upotrebu dok se ne izvrši geodetsko snimanje objekta.' Čl. 176 st. 2 gives the municipal geodetic administration 90 days for a reported change that
  needs a survey on the ground. The law applies where a real property cadastre is established (čl. 198 st. 2, 211).

Formalized in MH-1472.

**Both bind the authority and its commission.** The cantonal law sets the day by which the inspection must be held; the federal law forbids holding it before the
survey. If the building is not surveyed by that day, holding the inspection breaks the one and not holding it the other.

**A request without the survey is complete.** None of the three enclosures of čl. 141 st. 2 is a cadastral document (st. 3 adds only a water permit for some
buildings). The missing survey is no ground for refusing the request (čl. 146 st. 1), and no provision extends the 30 days for it.

**Tehnički prijem.** The PKN of 1984 speaks of 'tehnički prijem'. The cantonal law uses that word for its own inspection: čl. 144 st. 2 has the papers handed to the commission 'najkasnije
osam (8) dana uoči tehničkog prijema'. The same article lists 'ostalu dokumentaciju definiranu posebnim propisima': papers shown to the commission, not a condition of
the complete request from which the 30 days run. Čl. 142 st. 5 lets bodies take part under special regulations and stops no period.

**Houses up to 300 m²** are left out (`completionDecision`): for their completion decision čl. 147 st. 3 applies čl. 140 to 146 only 'shodno'.

**Priority.** A cantonal law against a federal one: neither specialis nor posterior orders norms of two legal orders, and neither text gives way to the other:
`unsettled_of_order_ne`.

**The use permit.** Čl. 177 st. 3 forbids that too, so the clash does not depend on whether 'tehnički prijem' is the inspection: `permit_conflict`.

Other choices. The day is counted from the complete request. The case is that of a whole building, not of a part put into use earlier. The two periods of the
paragraph on the inspection are joined by 'ili'; the norm is met when either is kept, the reading that leaves the authority more time.
-/

namespace BihLaw.Findings.Bih2045

open BihLaw

/-- A request for a use permit. Days are counted from the day the complete request is filed. -/
structure Request where
  /-- the finished structure is a building ('zgrada') that needs a use permit, built as permitted -/
  building : Bool
  /-- it stands where a real property cadastre is established -/
  inCadastreArea : Bool
  /-- everything the cantonal law asks for is enclosed -/
  complete : Bool
  /-- a house up to 300 m² or a work of čl. 121 st. 1, which gets a completion decision instead (ŽP čl. 140 st. 2) -/
  completionDecision : Bool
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
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o prostornom uređenju i građenju Županije Posavske",
    gazette := "Narodne novine Županije Posavske 6/16, 10/19, 9/24", article }

/-- ŽP čl. 142 st. 4 (quoted above), with čl. 140 st. 1 and 2 and čl. 141 st. 2. Conditions: a building that needs a use permit and not a completion decision; a complete request. Compliant:
the inspection is held within 30 days of the request or 20 of the appointment. -/
def inspectionDue : Norm Request Handling :=
  { source := cantonal "čl. 142 st. 4"
    scope := fun s => s.building = true ∧ s.complete = true ∧ s.completionDecision = false
    deontic := .duty fun s h => ∃ d, h.inspection = some d ∧ (d ≤ 30 ∨ d ≤ s.appointed + 20) }

/-- PKN čl. 177 st. 3 (quoted above). Conditions: a building, where a real property cadastre is established. Compliant: no inspection and no use permit
before the day of the survey. -/
def surveyFirst : Norm Request Handling :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o premjeru i katastru nekretnina",
        gazette := "Službeni list SRBiH 22/84, 12/87, 26/90, 36/90; Službeni list RBiH 4/93, 13/94 (not applied); Službene novine Federacije BiH 61/22",
        article := "čl. 177 st. 3" }
    scope := fun s => s.building = true ∧ s.inCadastreArea = true
    deontic := .duty fun s h => (∀ d, h.inspection = some d → s.surveyed ≤ d) ∧ (∀ d, h.permit = some d → s.surveyed ≤ d) }

/-- An investor in Orašje finishes a block of flats, reports it for survey and files the complete request on the same day. The commission is formed on the eighth day
(ŽP čl. 143 st. 1); the geodetic administration surveys the building on the 60th, within its 90 days. -/
def witness : Request :=
  { building := true, inCadastreArea := true, complete := true, completionDecision := false, appointed := 8, surveyed := 60 }

/-- Every building not surveyed when both periods for the inspection have run out. -/
theorem collide_of_late_survey (s : Request) (ha : inspectionDue.applies s) (hb : surveyFirst.applies s)
    (h1 : 30 < s.surveyed) (h2 : s.appointed + 20 < s.surveyed) : Collide inspectionDue surveyFirst s := by
  refine ⟨ha, hb, ?_⟩
  intro h ⟨⟨d, hd, hle⟩, hs, _⟩
  have := hs d hd
  omega

/-- **BIH-2045.** In the witness situation the inspection must be held by day 30 at the latest and may not be held before day 60. -/
theorem conflict : GenuineConflict inspectionDue surveyFirst :=
  ⟨witness,
    collide_of_late_survey witness (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩) (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩)
      (by decide) (by decide),
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- ŽP čl. 145 st. 3 (quoted above), for a record without defects received on day `record`: the permit is issued within seven days. -/
def permitDue (record : Nat) : Norm Request Handling :=
  { source := cantonal "čl. 145 st. 3"
    scope := fun s => s.building = true ∧ s.complete = true ∧ s.completionDecision = false
    deontic := .duty fun _ h => h.record = some record → ∃ d, h.permit = some d ∧ d ≤ record + 7 }

/-- If the inspection has been held in time and its record, with a positive opinion, delivered on day 38, the use permit is due by day 45 and forbidden until
day 60: no handling with that record honours both. -/
theorem permit_conflict (h : Handling) (hr : h.record = some 38) :
    ¬ ((∀ q, (permitDue 38).deontic = .duty q → q witness h) ∧ (∀ q, surveyFirst.deontic = .duty q → q witness h)) := by
  intro ⟨hp, hs⟩
  obtain ⟨d, hd, hle⟩ := hp _ rfl hr
  have h2 : (60 : Nat) ≤ d := (hs _ rfl).2 d hd
  omega

/-- Control: once the building is surveyed before the request, an inspection on day 30 honours both. -/
theorem no_clash_if_surveyed (s : Request) (h : s.surveyed = 0) :
    ∃ c, (∀ q, inspectionDue.deontic = .duty q → q s c) ∧ (∀ q, surveyFirst.deontic = .duty q → q s c) := by
  refine ⟨⟨some 30, none, none⟩, ?_, ?_⟩
  · intro q hq; cases hq; exact ⟨30, rfl, Or.inl (Nat.le_refl _)⟩
  · intro q hq; cases hq
    exact ⟨fun d _ => by rw [h]; exact Nat.zero_le d, fun _ hd => by cases hd⟩

end BihLaw.Findings.Bih2045
