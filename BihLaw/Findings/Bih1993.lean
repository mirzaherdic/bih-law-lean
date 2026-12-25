import BihLaw.Defects

/-!
# BIH-1993: the report on an occupational disease, due within seven days from the day the disease arose (FBiH Zakon o zaštiti na radu čl. 62 st. 1)

Formalized in MH-1439. "ZZNR": Zakon o zaštiti na radu, Službene novine Federacije BiH 79/20, in force 7. 11. 2020. "Rulebook": Pravilnik o sadržaju i načinu
podnošenja izvještaja o povredi na radu i profesionalnom oboljenju, Službene novine Federacije BiH 9/23.

* ZZNR čl. 62 st. 1: 'Izvještaj o povredi na radu koja se dogodi i profesionalnom oboljenju koje nastane na radnom mjestu, poslodavac je dužan dostaviti
  radniku … nadležnom zavodu zdravstvenog osiguranja … ovlaštenoj zdravstvenoj ustanovi … kao i nadležnoj inspekciji rada, u roku od sedam dana od dana
  pretrpljene povrede odnosno nastanka oboljenja.'
* ZZNR čl. 62 st. 2: 'Izvještaj iz stava (1) ovog člana podnosi se na obrascu čiji sadržaj i način podnošenja propisuje federalni ministar …'
* Rulebook čl. 5 st. 1 tač. f: the report on an occupational disease contains 'nalaz i mišljenje zdravstvene ustanove koja je utvrdila postojanje
  profesionalnog oboljenja'; čl. 6 st. 2 and čl. 7: the employer fills it in after learning that the institution established the disease, and delivers it once
  all data are entered.

**What makes the duty impossible.** St. 2 of the law itself makes the prescribed form the report of st. 1. The form contains the finding of the institution that
established the disease, so no such report exists before that day. If that day comes more than seven days after the disease arose, the time limit has passed
before the report can exist. `impossible_iff` says that this is the exact line. Nothing in the module assumes that it always comes late.

**'Nastanak' is the arising of the disease, not its establishing.** The law uses the word for what prevention is to stop: 'sprječava nastanak povreda na radu,
profesionalnih oboljenja' (čl. 4), 'vjerovatnoća nastanka povrede, oboljenja' (čl. 3 st. 1 tač. j), and says 'utvrđenog slučaja profesionalnog oboljenja' where
it means an established one (čl. 40 st. 2). One does not prevent the establishing of a disease. On the reading not taken the duty can be met
(`meetable_if_from_establishing`).

**The rulebook does not repair the law.** Its own days (čl. 6 and 7) run from the employer's learning; a bylaw does not move the starting day the law sets,
and čl. 62 st. 2 lets the minister regulate the content and the way of submitting, not the time limit.

Modelling choices. The situation type holds occupational diseases only; the report on an injury has its own content (rulebook čl. 4) and is BIH-2022. The duty is
read as governing a disease that is established at some time: a disease nobody ever establishes is no witness. Whether the employer is at fault (Zakon o
prekršajima čl. 2 st. 3) concerns the fine of čl. 86 st. 1 tač. 9, not the duty.
-/

namespace BihLaw.Findings.Bih1993

open BihLaw

/-- An occupational disease of a worker. Days are calendar days from any common start. -/
structure Disease where
  /-- 'nastane na radnom mjestu' -/
  atWorkplace : Bool
  /-- the day it arose -/
  arose : Nat
  /-- the day the health institution established it, if it ever did -/
  established : Option Nat
  deriving Repr

/-- The day from which čl. 62 st. 1 counts. -/
inductive Start where
  /-- 'od dana … nastanka oboljenja' as the law uses the word elsewhere -/
  | arising
  /-- the reading not taken -/
  | establishing
  deriving DecidableEq, Repr

/-- `day` is no later than the seventh day after the start. -/
def InTime (r : Start) (s : Disease) (day : Nat) : Prop :=
  match r with
  | .arising => day ≤ s.arose + 7
  | .establishing => ∃ e, s.established = some e ∧ day ≤ e + 7

/-- The report can be complete on `day`: the finding it must contain exists (ZZNR čl. 62 st. 2, rulebook čl. 5 st. 1 tač. f). -/
def FindingExists (s : Disease) (day : Nat) : Prop := ∃ e, s.established = some e ∧ e ≤ day

/-- ZZNR čl. 62 st. 1 (quoted above). Conditions: an occupational disease that arose at the workplace and is established. Conduct: the day the report is
delivered. Compliant: within seven days of the start, with the report on the prescribed form. -/
def report (r : Start) : Norm Disease Nat :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti na radu",
        gazette := "Službene novine Federacije BiH 79/20", article := "čl. 62 st. 1" }
    enacted := 20201107
    scope := fun s => s.atWorkplace = true ∧ s.established.isSome = true
    deontic := .duty fun s day => InTime r s day ∧ FindingExists s day }

/-- No day complies exactly where the disease was established more than seven days after it arose. -/
theorem impossible_iff (a e : Nat) :
    ImpossibleDutyAt (report .arising) ⟨true, a, some e⟩ ↔ a + 7 < e := by
  constructor
  · intro ⟨_, h⟩
    apply Classical.byContradiction
    intro hn
    exact h e ⟨Nat.le_of_not_lt hn, e, rfl, Nat.le_refl e⟩
  · intro h
    refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, fun day hc => ?_⟩
    obtain ⟨h1, e', he, h2⟩ := hc
    have h1 : day ≤ a + 7 := h1
    have : e = e' := Option.some.inj he
    omega

/-- The witness in words: a worker's hearing loss from noise at work arises on day 0; the health institution establishes it as an occupational disease on
day 90. The seven days ended on day 7, and the report, which must contain the institution's finding, cannot exist before day 90. -/
theorem defect : ImpossibleDuty (report .arising) :=
  ⟨⟨true, 0, some 90⟩, (impossible_iff 0 90).2 (by decide)⟩

/-- Control, the reading not taken: counted from the establishing, the duty can always be met. -/
theorem meetable_if_from_establishing : ¬ ImpossibleDuty (report .establishing) := by
  refine not_impossibleDuty_of_meetable (n := report .establishing) rfl fun s h => ?_
  obtain ⟨e, he⟩ := Option.isSome_iff_exists.1 h.1.2
  exact ⟨e, ⟨e, he, Nat.le_add_right e 7⟩, e, he, Nat.le_refl e⟩

/-- Control: were a report without the institution's finding enough, some day in time would always exist. The result rests on the content of the form. -/
theorem in_time_without_finding (s : Disease) : ∃ day, InTime .arising s day :=
  ⟨s.arose, Nat.le_add_right _ _⟩

end BihLaw.Findings.Bih1993
