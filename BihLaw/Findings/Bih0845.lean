import BihLaw.Patterns.Numeric

/-!
# BIH-0845 (rejected): 90 days from the end of applications, extendable by 30, to complete an election to an academic title (Kanton Sarajevo Zakon o visokom obrazovanju čl. 122 st. 1, 2) vs a fine if the competition is not completed within six months of its announcement (čl. 160 st. 1 tač. f)

Formalized in MH-818.

Zakon o visokom obrazovanju (Službene novine Kantona Sarajevo 36/22, 28/25).
* Čl. 122 st. 1: 'U roku od 90 dana od isteka roka za podnošenje prijava na konkurs članica je obavezna … okončati započeti
  postupak izbora u akademsko zvanje.'
* St. 2: 'Ako se postupak izbora u akademsko zvanje iz objektivnih razloga nije mogao okončati u roku propisanom u stavu (1)
  ovog člana, ovaj rok se može produžiti za 30 dana posebnom odlukom vijeća članice.' St. 3: the statute regulates the
  periods and the objective reasons more closely.
* Čl. 160 st. 1 tač. f fines the institution if it 'ne okonča postupak provođenja raspisanog konkursa za izbor u zvanje
  akademskog osoblja u skladu sa ovim zakonom i statutom, u roku od šest mjeseci od dana raspisivanja konkursa (član 122.
  ovog zakona)'.

**Why it is no defect.**
* St. 1 and tač. f are two duties to finish by a day. Finishing by the earlier day honours both (`no_collision_base`). A
  period for performing a duty is no permission to use all of it against a shorter one.
* St. 2 can be read as such a permission: the council grants 30 more days. With an application period of 75 days the last
  permitted days then fall after the six months (`collide_extension`). But st. 2 governs only the extended procedures and
  tač. f every competition, in one act: *lex specialis* settles the pair for st. 2 (`settled_extension`). Tač. f points the
  same way: it punishes breaches of čl. 122, which it cites, and an institution inside the extended period has not breached it.

Modelling choices.
* Situation: a competition for an academic title: the application period, whether the council extended the time by its
  decision, and the length of the six months in days (181 to 184, by the calendar).
* Conduct: the day the procedure is completed, counted from the announcement.
* 'objektivni razlozi' is an open term. The rejection does not depend on it; only the raw collision takes it as a hypothesis.
-/

namespace BihLaw.Findings.Bih0845

open BihLaw.Patterns

/-- A competition for election to an academic title. -/
structure Competition where
  /-- Days from the announcement to the end of the application period. -/
  applicationDays : Nat
  /-- The council of the member unit extended the time by a separate decision. -/
  extended : Bool
  /-- Days in the six months from the announcement. -/
  sixMonths : Nat
  deriving Repr

def ksSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law,
    act := "Zakon o visokom obrazovanju",
    gazette := "Službene novine Kantona Sarajevo 36/22, 28/25", article }

/-- 'iz objektivnih razloga' (čl. 122 st. 2). -/
def objectiveReasons : OpenTerm Competition :=
  { term := "iz objektivnih razloga"
    source := ksSource "čl. 122 st. 2"
    decidedBy := "the council of the member unit, under the statute"
    why := "the law gives no criterion and leaves the reasons to the statute (st. 3)" }

/-- Čl. 122 st. 1. Conditions encoded: a competition whose time was not extended. Compliant: completed at most 90 days after
the end of the application period. -/
def ninetyDays : Norm Competition (Qty .calendarDay) :=
  { source := ksSource "čl. 122 st. 1"
    scope := fun s => s.extended = false
    deontic := atMost fun s => days (s.applicationDays + 90) }

/-- Čl. 122 st. 2, read as a permission. Conditions encoded: the council's separate decision, for objective reasons.
Allows: completing up to 120 days after the end of the application period. -/
def extension : Norm Competition (Qty .calendarDay) :=
  { source := ksSource "čl. 122 st. 2"
    scope := fun s => s.extended = true ∧ objectiveReasons.Holds s
    deontic := mayUpTo fun s => days (s.applicationDays + 120) }

/-- Čl. 160 st. 1 tač. f, as the conduct it requires on pain of a fine. Conditions encoded: every competition for election to
an academic title. Compliant: completed within six months of the announcement. -/
def penal : Norm Competition (Qty .calendarDay) :=
  { source := ksSource "čl. 160 st. 1 tač. f"
    scope := fun _ => True
    deontic := atMost fun s => days s.sixMonths }

/-- The ordinary period and the fine are two ceilings: the earlier day honours both, in every competition. -/
theorem no_collision_base (s : Competition) : ¬ Collide ninetyDays penal s :=
  fun h => not_clash_atMost_atMost _ _ s h.2.2

/-- Announced on 1 March 2027 with 75 days for applications, extended by the council; six months are 184 days. -/
def march : Competition := { applicationDays := 75, extended := true, sixMonths := 184 }

/-- The raw collision, where the council's reasons are objective: day 195 is permitted and past the six months. -/
theorem collide_extension (h : Determined [objectiveReasons] march) : Collide extension penal march :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, h objectiveReasons (List.mem_singleton.2 rfl)⟩,
    Norm.applies_of_no_exceptions rfl trivial,
    clash_mayUpTo_atMost (by decide)⟩

/-- The extension governs strictly fewer competitions than the fine. -/
theorem more_specific : MoreSpecific extension penal :=
  ⟨fun _ _ => trivial, { march with extended := false }, trivial, fun h => Bool.noConfusion h.1⟩

/-- *Lex specialis* within one act: the extension over the general six months. -/
theorem settled_extension : Settled extension penal :=
  settled_specialis_within_act rfl rfl rfl more_specific (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The rejection: the permission to extend and the fine are in no genuine conflict. -/
theorem not_genuine : ¬ GenuineConflict extension penal :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled_extension) h

/-- Nor are the ordinary period and the fine. -/
theorem not_genuine_base : ¬ GenuineConflict ninetyDays penal :=
  fun ⟨s, h⟩ => no_collision_base s h.1

end BihLaw.Findings.Bih0845
