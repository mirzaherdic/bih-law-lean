import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0095: auditor of a bank: the general meeting may appoint it until 30 September (ZoB čl. 118 st. 1) vs the Agency appoints it within 30 days of the annual general meeting if the bank has not complied with st. 1 (ZoB čl. 118 st. 3): rejected

Zakon o bankama (Službene novine Federacije BiH 27/17, with 22/25 and 59/26 applied in corpus/). Examined
in MH-336.

The law: 'Skupština banke, uz prethodnu saglasnost Agencije, imenuje društvo za reviziju najkasnije do 30.
septembra tekuće godine, koje će obaviti reviziju finansijskih izvještaja za tu godinu.' (čl. 118 st. 1);
'Odluku o imenovanju društva za reviziju banka je dužna dostaviti Agenciji u roku od osam dana od dana
donošenja odluke.' (st. 2); 'Ukoliko banka ne postupi u skladu sa st. (1) i (2) ovog člana, Agencija će
imenovati društvo za reviziju u roku od 30 dana od dana održavanja godišnje sjednice skupštine
dioničara.' (st. 3).

Why rejected.
* St. 3's condition is that the bank 'ne postupi u skladu sa st. (1) i (2)': a breach. St. 1 gives the
  meeting until 30 September; before then the bank has not failed to comply with it, whatever its annual
  meeting did (st. 1 does not mention the annual meeting). So st. 3 arises either after 30 September with
  no auditor appointed, or when an appointment was made but not delivered within eight days (st. 2).
  In the first case st. 1's time has run out; in the second its appointment has been made. St. 1's
  permission and st. 3's duty never govern the same situation (`compatible`).
* The finding's other reading, that st. 3 is triggered by an annual meeting that appointed no auditor,
  needs words st. 3 does not have; `amReading_collides` records what it would give.
* What remains is a drafting slip, not a collision: st. 3 counts the Agency's 30 days from the annual
  meeting, which is usually held in the first half of the year (the audit report is due by 31 May,
  čl. 124 st. 1), so by the time a breach of st. 1 exists the Agency's time has normally run out.
-/

namespace BihLaw.Findings.Bih0095

/-- A bank's auditor for the current year, on a given day. -/
structure Case where
  /-- The day is after 30 September of the current year. -/
  afterSept30 : Bool
  /-- The general meeting has appointed an auditor for the year (with the Agency's consent). -/
  appointed : Bool
  /-- The appointment decision was delivered to the Agency within eight days (st. 2). -/
  deliveredInTime : Bool
  /-- The annual general meeting has been held. -/
  annualMeetingHeld : Bool
  deriving Repr

/-- Conduct: who appoints the auditor that day. -/
inductive Appointment where
  | byMeeting
  | byAgency
  | none
  deriving Repr, DecidableEq

def zakonSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o bankama",
    gazette := "Službene novine Federacije BiH 27/17, 22/25, 59/26", article }

/-- Čl. 118 st. 1: "Skupština banke, uz prethodnu saglasnost Agencije, imenuje društvo za reviziju najkasnije
do 30. septembra tekuće godine, …"

Conditions encoded: not after 30 September, no auditor yet appointed for the year. Allowed: the meeting
appoints. -/
def meetingMayAppoint : Norm Case Appointment :=
  { source := zakonSource "čl. 118 st. 1"
    scope := fun s => s.afterSept30 = false ∧ s.appointed = false
    deontic := .permission fun _ c => c = .byMeeting }

/-- Čl. 118 st. 3: "Ukoliko banka ne postupi u skladu sa st. (1) i (2) ovog člana, Agencija će imenovati
društvo za reviziju …"

Conditions encoded: a breach of st. 1 (30 September passed with no auditor appointed) or of st. 2 (an
appointment not delivered within eight days). Compliant: the Agency appoints. -/
def agencyAppoints : Norm Case Appointment :=
  { source := zakonSource "čl. 118 st. 3"
    scope := fun s => (s.afterSept30 = true ∧ s.appointed = false) ∨
      (s.appointed = true ∧ s.deliveredInTime = false)
    deontic := .duty fun _ c => c = .byAgency }

/-- Why rejected: st. 1 and st. 3 never govern the same situation. -/
theorem compatible (s : Case) : ¬ Collide meetingMayAppoint agencyAppoints s := by
  intro ⟨⟨⟨ha, hb⟩, _⟩, ⟨h3, _⟩, _⟩
  rcases h3 with ⟨h, _⟩ | ⟨h, _⟩
  · rw [ha] at h; exact Bool.noConfusion h
  · rw [hb] at h; exact Bool.noConfusion h

/-- The reading not taken: st. 3 triggered by an annual meeting that appointed no auditor. -/
def agencyAppointsAfterMeeting : Norm Case Appointment :=
  { source := zakonSource "čl. 118 st. 3"
    scope := fun s => s.annualMeetingHeld = true ∧ s.appointed = false
    deontic := .duty fun _ c => c = .byAgency }

/-- An annual meeting on 15 June that appointed no auditor. -/
def juneMeeting : Case :=
  { afterSept30 := false, appointed := false, deliveredInTime := false, annualMeetingHeld := true }

/-- On that reading the meeting could still appoint in July while the Agency had to: the finding's
collision. -/
theorem amReading_collides : Collide meetingMayAppoint agencyAppointsAfterMeeting juneMeeting :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    ⟨.byMeeting, rfl, fun h => Appointment.noConfusion h⟩⟩

end BihLaw.Findings.Bih0095
