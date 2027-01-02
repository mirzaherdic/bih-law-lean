import BihLaw.Patterns.Numeric

/-!
# BIH-4227: six days of leave and the journey: may be extended by the time for the journey (RS house rules 58/20 čl. 59 st. 2) vs up to six days in a year (RS law on the execution of sanctions čl. 141 st. 1 tač. 3)

Formalized in MH-3681. Texts: the house rules from the page of the prison in Banja Luka, not the gazette page; the law is 63/18 with 55/23 and 29/26 applied in this project.

**The house rules**, čl. 59 st. 2: 'Погодности које се користе ван круга установе, а које се одобравају на дане, у оправданим случајевима, могу се продужити за вријеме које је потребно за путовање затвореника од установе до мјеста у ком ће користити погодност.'

**The law**, čl. 141 st. 1: 'mogu se odobravati sljedeće pogodnosti koje se koriste van kruga Ustanove tokom jedne kalendarske godine: … 3) dopust do šest dana u toku jedne godine koji se dodjeljuje isključivo kao nagrada za dobro vladanje i ponašanje'.

**Readings.**
* The six days are days away from the prison: the lead-in speaks of benefits used 'van kruga Ustanove', and the journey is spent there. The law has no words on the journey. If it counted only days at the place of stay, nothing would collide:
  `no_collision_if_days_at_destination`.
* The extension has no upper limit in čl. 59 st. 2. If it were meant only within the days the law gives (čl. 55 st. 1: benefits 'у складу са Законом'), nothing would collide: `no_collision_if_within_law`.
* 'Оправдани случајеви' is left to the director: an open term.
* A leave that stays within six days with the journey is no case of the conflict: `no_collision_below_six`.

**Priority.** A bylaw against the law it was made under (čl. 17 st. 2): the law prevails, and that does not cure the bylaw.
-/

namespace BihLaw.Findings.Bih4227

open BihLaw BihLaw.Patterns

/-- A prisoner granted the leave of čl. 141 st. 1 tač. 3, or another benefit outside the prison. -/
structure Leave where
  /-- the leave of čl. 141 st. 1 tač. 3 -/
  rewardLeave : Bool
  /-- granted in days -/
  grantedInDays : Bool
  /-- days granted in the calendar year -/
  granted : Qty .calendarDay
  /-- time needed for the journey -/
  journey : Qty .calendarDay
  deriving Repr

def rules (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw, act := "Правилник о кућном реду за издржавање казне затвора", gazette := "Službeni glasnik Republike Srpske 58/20", article }

def law (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o izvršenju krivičnih i prekršajnih sankcija Republike Srpske", gazette := "Službeni glasnik Republike Srpske 63/18, 55/23, 29/26", article }

def justified : OpenTerm Leave :=
  { term := "у оправданим случајевима"
    source := rules "čl. 59 st. 2"
    decidedBy := "the prison director or the person the director authorises"
    why := "the house rules do not say when an extension is justified" }

def plus (a b : Qty .calendarDay) : Qty .calendarDay := ⟨a.val + b.val⟩

/-- House rules čl. 59 st. 2 (quoted above). Conduct: the days away from the prison in the year. -/
def extension : Norm Leave (Qty .calendarDay) :=
  { source := rules "čl. 59 st. 2"
    scope := fun s => s.grantedInDays = true ∧ justified.Holds s
    deontic := mayUpTo fun s => plus s.granted s.journey }

/-- Čl. 141 st. 1 tač. 3 (quoted above). -/
def sixDays : Norm Leave (Qty .calendarDay) :=
  { source := law "čl. 141 st. 1 tač. 3"
    scope := fun s => s.rewardLeave = true
    deontic := atMost fun _ => days 6 }

def witness : Leave := { rewardLeave := true, grantedInDays := true, granted := days 6, journey := days 1 }

/-- The witness in words: a prisoner has been granted the whole six days of leave and lives a day's journey away; the director finds the extension justified. The house rules allow seven days away, the law six. -/
theorem conflict (h : Determined [justified] witness) : GenuineConflict extension sixDays :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, h _ (List.mem_singleton.2 rfl)⟩, Norm.applies_of_no_exceptions rfl rfl,
    clash_mayUpTo_atMost (by decide : days 6 < plus (days 6) (days 1))⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- A leave that stays within six days together with the journey keeps both. -/
theorem no_collision_below_six (s : Leave) (h : plus s.granted s.journey ≤ days 6) : ¬ Collide extension sixDays s :=
  fun hc => not_clash_mayUpTo_atMost h hc.2.2

/-- The reading not taken: the law counts days at the place of stay, so the journey comes on top. -/
def sixDaysThere : Norm Leave (Qty .calendarDay) := { sixDays with deontic := atMost fun s => plus (days 6) s.journey }

/-- On that reading nothing collides, as no more than six days are granted. -/
theorem no_collision_if_days_at_destination (s : Leave) (h : s.granted ≤ days 6) : ¬ Collide extension sixDaysThere s :=
  fun hc => not_clash_mayUpTo_atMost (show plus s.granted s.journey ≤ plus (days 6) s.journey from Nat.add_le_add_right h _) hc.2.2

/-- The reading not taken: the extension stays within the six days. -/
def extensionWithin : Norm Leave (Qty .calendarDay) := { extension with deontic := mayUpTo fun s => ⟨min (plus s.granted s.journey).val 6⟩ }

/-- On that reading nothing collides. -/
theorem no_collision_if_within_law (s : Leave) : ¬ Collide extensionWithin sixDays s :=
  fun hc => not_clash_mayUpTo_atMost (show (⟨min (plus s.granted s.journey).val 6⟩ : Qty .calendarDay) ≤ days 6 from Nat.min_le_right _ _) hc.2.2

end BihLaw.Findings.Bih4227
