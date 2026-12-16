import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0097: Agency director, deputy or board member who resigned: stays at most three months from the resignation (Zakon o Agenciji FBiH čl. 29 st. 2) vs one whose mandate has expired stays until Parliament appoints a successor (čl. 26 st. 2)

Zakon o Agenciji za bankarstvo Federacije Bosne i Hercegovine (Službene novine Federacije BiH 75/17, no
amendment). Formalized in MH-334.

The law: 'Ako se do isteka mandata imenovanih članova Upravnog odbora, direktora ili zamjenika direktora
Agencije ne izvrše nova imenovanja, postojeći članovi Upravnog odbora, direktor ili zamjenik direktora
Agencije nastavit će obavljati svoje dužnosti do momenta kada Parlament izvrši novo imenovanje ovih
članova u skladu sa ovim zakonom.' (čl. 26 st. 2, headed 'Nastavak mandata'); 'U slučaju podnošenja
ostavke člana Upravnog odbora, direktor i zamjenik direktora ostaje na dužnosti do razrješenja, a najduže
tri mjeseca od dana podnošenja ostavke.' (čl. 29 st. 2, in the article headed 'Razrješenje dužnosti prije
isteka mandata'). The mandate of the director and deputy is four years (čl. 22 st. 2); a resignation is a
ground for dismissal before the end of the term (čl. 28 tač. b).

Modelling choices.
* Reading of čl. 29 st. 2. As printed the sentence is garbled ('ostavke člana Upravnog odbora, direktor i
  zamjenik direktora ostaje'). It is read as 'when a board member, the director or the deputy resigns,
  [the person] stays in office until dismissal, at most three months from the resignation': the singular
  'ostaje', the article's subject (the three offices, st. 1) and čl. 28 tač. b (the same three offices,
  dismissal on resignation) support it. The other parse ('when a board member resigns, the director and
  deputy stay in office') gives no sense: their office does not depend on a board member's resignation.
* Situation: one holder of one of the three offices, on a given day. The fields are the conditions of
  the two paragraphs: a resignation submitted during the mandate (the heading of čl. 29: 'prije isteka
  mandata'), the day more than three months after it, the mandate expired, a new appointment by
  Parliament, and a dismissal already made.
* Conduct: whether the person stays in office (performs its duties) that day.
* Čl. 26 st. 2 as a duty: the mandate has expired, no new appointment has been made, and the person is an
  'existing' holder (in office when the mandate expired, and not dismissed). Compliant: staying in office.
  The condition 'in office when the mandate expired' was added in the cross-check (MH-335): without it,
  a person whose three months had run out before the mandate expired would be obliged to come back.
* Čl. 29 st. 2 as a duty: a resignation submitted during the mandate and more than three months passed
  since. 'ostaje na dužnosti … najduže tri mjeseca' ends the office then; whether the person was dismissed
  earlier makes no difference to leaving ('do razrješenja'). Compliant: not staying.
* No clause in either paragraph gives way to the other ('osim', 'izuzetno', 'bez obzira'); one act, so
  posterior does not order them, and the conditions cross: `unsettled_within_act_of_incomparable`.
-/

namespace BihLaw.Findings.Bih0097

/-- A holder of the office of board member, director or deputy director of the Agency, on a given day. -/
structure Case where
  /-- The person submitted a resignation during the mandate (čl. 29 st. 2, heading of čl. 29). -/
  resignedInMandate : Bool
  /-- More than three months have passed since the resignation was submitted. -/
  pastThreeMonths : Bool
  /-- The mandate has expired (čl. 26 st. 2, 'do isteka mandata'). -/
  mandateExpired : Bool
  /-- Parliament has made the new appointment (čl. 26 st. 2). -/
  newAppointment : Bool
  /-- The person has been dismissed (čl. 28, čl. 29 st. 2 'do razrješenja'). -/
  dismissed : Bool
  /-- The person still held the office when the mandate expired (čl. 26 st. 2, 'postojeći'); added in
  the cross-check (MH-335). -/
  inOfficeAtExpiry : Bool
  deriving Repr

/-- Conduct: the person stays in office (performs its duties) that day. -/
abbrev Stays := Bool

def zakonSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o Agenciji za bankarstvo Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 75/17", article }

/-- Čl. 26 st. 2: "Ako se do isteka mandata imenovanih članova Upravnog odbora, direktora ili zamjenika
direktora Agencije ne izvrše nova imenovanja, postojeći članovi Upravnog odbora, direktor ili zamjenik
direktora Agencije nastavit će obavljati svoje dužnosti do momenta kada Parlament izvrši novo imenovanje
ovih članova u skladu sa ovim zakonom."

Conditions encoded: the mandate has expired, Parliament has made no new appointment, and the person is an
existing holder: in office when the mandate expired, and not dismissed. Compliant: staying in office. -/
def continueUntilAppointment : Norm Case Stays :=
  { source := zakonSource "čl. 26 st. 2"
    scope := fun s => s.mandateExpired = true ∧ s.newAppointment = false ∧ s.dismissed = false ∧
      s.inOfficeAtExpiry = true
    deontic := .duty fun _ c => c = true }

/-- Čl. 29 st. 2: "U slučaju podnošenja ostavke člana Upravnog odbora, direktor i zamjenik direktora ostaje
na dužnosti do razrješenja, a najduže tri mjeseca od dana podnošenja ostavke." (read as above)

Conditions encoded: a resignation submitted during the mandate, and more than three months passed since.
Compliant: not staying in office. -/
def leaveAfterThreeMonths : Norm Case Stays :=
  { source := zakonSource "čl. 29 st. 2"
    scope := fun s => s.resignedInMandate = true ∧ s.pastThreeMonths = true
    deontic := .duty fun _ c => c = false }

/-- Witness: the director resigned during the mandate, the mandate then expired, more than three months
have passed since the resignation, Parliament has appointed no successor and has not dismissed the director. -/
def witness : Case :=
  { resignedInMandate := true, pastThreeMonths := true, mandateExpired := true, newAppointment := false,
    dismissed := false, inOfficeAtExpiry := true }

/-- A director whose mandate expired without a resignation: under čl. 26 st. 2 only. -/
def expiredOnly : Case :=
  { resignedInMandate := false, pastThreeMonths := false, mandateExpired := true, newAppointment := false,
    dismissed := false, inOfficeAtExpiry := true }

/-- A director who resigned more than three months ago, mandate still running: under čl. 29 st. 2 only. -/
def resignedOnly : Case :=
  { resignedInMandate := true, pastThreeMonths := true, mandateExpired := false, newAppointment := false,
    dismissed := false, inOfficeAtExpiry := false }

theorem collide : Collide continueUntilAppointment leaveAfterThreeMonths witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    fun c ⟨h1, h2⟩ => by rw [h1] at h2; exact Bool.noConfusion h2⟩

/-- The witness in words: the Agency's director submits a resignation on 1 March, a month before the
four-year mandate expires on 31 March (čl. 22 st. 2). Parliament neither dismisses the director on the resignation
(čl. 28 tač. b) nor appoints a successor. On 2 June, more than three months after the resignation, čl. 29
st. 2 has ended the office ('ostaje na dužnosti do razrješenja, a najduže tri mjeseca od dana podnošenja
ostavke'), while čl. 26 st. 2 obliges the same person, an existing director whose mandate expired without a new
appointment, to go on performing the duties until Parliament appoints one. The director cannot both stay and leave.
One act; the conditions cross (čl. 26 st. 2 covers every expired mandate, čl. 29 st. 2 resignations while
the mandate still runs), and neither paragraph says which prevails: the conflict is genuine. -/
theorem conflict : GenuineConflict continueUntilAppointment leaveAfterThreeMonths :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := expiredOnly) ⟨rfl, rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := resignedOnly) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih0097
