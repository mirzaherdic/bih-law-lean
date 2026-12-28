import BihLaw.Defects

/-!
# BIH-3963, cross-check (MH-2784)

Second formalization, written without reading `BihLaw.Findings.Bih3963` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim in MH-2784 and the texts in
`corpus/rs/zakon-o-vanparnicnom-postupku/` (36/09, 91/16, 16/23, 27/24) and
`corpus/rs/zakon-o-zastiti-mentalnog-zdravlja/` (67/20).

**The texts.** Zakon o vanparničnom postupku:

* čl. 55: "Ako zdravstvena ustanova ocijeni da zadržano lice treba da ostane na liječenju i po isteku vremena određenog
  rješenjem suda, dužna je da 30 dana prije isteka tog vremena predloži sudu produženje zadržavanja."
* čl. 54 st. 1: "Kad sud odluči da se primljeno duševno bolesno lice zadrži u zdravstvenoj ustanovi odrediće i vrijeme
  zadržavanja koje ne može biti duže od godinu dana." A longest time only; no article sets a shortest one.
* čl. 53 st. 1: the ruling is made when the procedure is over, about a person already "zadržano".
* čl. 57: the ruling on an extension is made in the same procedure as the first one.

Zakon o zaštiti mentalnog zdravlja, čl. 33: to detention without consent in a hospital, a clinical centre or a special
hospital "primjenjuju se propisi kojim se uređuje vanparnični postupak". It has no time for the proposal of its own
(čl. 32 and 43 st. 2 neither), so it leaves čl. 55 in place and is no exception to it. Čl. 34 sends the institution for
forensic psychiatry to the criminal procedure and sanctions rules: those cases are outside the scope below.

**What complying means.** A proposal to extend the time the ruling set:

* not before the ruling: "tog vremena" is the "vremena određenog rješenjem suda", and before the ruling there is no
  such time to extend;
* not later than the 30th day before its end. This is the wider reading of "30 dana prije isteka" (at least 30 days
  before). On the narrower one, exactly that day, fewer proposals comply (`defect_exact`).

The day the institution makes its assessment is in the situation but not in the compliance condition: the proof does
not rest on an assessment made late.
-/

namespace BihLaw.Findings.Bih3963CrossCheck

open BihLaw

/-- One detention. Days are numbered from any common origin. -/
structure Situation where
  /-- "zdravstvena ustanova" under čl. 44 to 58, not the institution for forensic psychiatry (mental health law čl. 34) -/
  healthInstitution : Bool
  /-- "zadržano lice": a mentally ill person detained there -/
  detained : Bool
  /-- "rješenjem suda": the court ordered the detention and set its time (čl. 53 st. 1, 54 st. 1) -/
  timeSetByRuling : Bool
  /-- the day of the ruling -/
  rulingDay : Nat
  /-- the number of days the ruling set, counted from it -/
  daysSet : Nat
  /-- "ocijeni da … treba da ostane na liječenju i po isteku vremena" -/
  assessedToStay : Bool
  /-- the day of that assessment -/
  assessmentDay : Nat

/-- "isteka tog vremena". -/
def Situation.endDay (s : Situation) : Nat := s.rulingDay + s.daysSet

structure Proposal where
  /-- "predloži sudu produženje zadržavanja" -/
  proposesExtension : Bool
  day : Nat

/-- The conditions of čl. 55, with the limit of čl. 54 st. 1 on the time set, and an assessment made while the detention
runs. -/
def Scope (s : Situation) : Prop :=
  s.healthInstitution = true ∧ s.detained = true ∧ s.timeSetByRuling = true ∧
    0 < s.daysSet ∧ s.daysSet ≤ 365 ∧
    s.assessedToStay = true ∧ s.rulingDay ≤ s.assessmentDay ∧ s.assessmentDay < s.endDay

/-- A proposal to extend the time set, made once it is set and at least 30 days before its end. -/
def Compliant (s : Situation) (c : Proposal) : Prop :=
  c.proposesExtension = true ∧ s.rulingDay ≤ c.day ∧ c.day + 30 ≤ s.endDay

/-- The narrower reading: on the 30th day before the end. -/
def CompliantExact (s : Situation) (c : Proposal) : Prop :=
  c.proposesExtension = true ∧ s.rulingDay ≤ c.day ∧ c.day + 30 = s.endDay

def source : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o vanparničnom postupku",
    gazette := "Službeni glasnik Republike Srpske 36/09, 91/16, 16/23, 27/24", article := "čl. 55" }

/-- čl. 55. No exception is written, in this law or in the mental health law, for a time shorter than 30 days. -/
def proposeExtension : Norm Situation Proposal :=
  { source := source, scope := Scope, deontic := .duty Compliant }

/-- Whenever the court set fewer than 30 days, no proposal complies, however early the assessment. -/
theorem impossibleAt_of_short (s : Situation) (hs : Scope s) (h : s.daysSet < 30) :
    ImpossibleDutyAt proposeExtension s := by
  refine ⟨⟨hs, fun _ he => by cases he⟩, ?_⟩
  intro c ⟨_, h1, h2⟩
  unfold Situation.endDay at h2
  omega

/-- The court orders 21 days on day 100; ten days later the institution finds that the person must stay longer. -/
def witness : Situation :=
  { healthInstitution := true, detained := true, timeSetByRuling := true, rulingDay := 100, daysSet := 21,
    assessedToStay := true, assessmentDay := 110 }

theorem witness_scope : Scope witness := by
  unfold Scope witness Situation.endDay; decide

/-- The time ends on day 121. The 30th day before it is day 91, nine days before the ruling. The case falls under čl. 55
(a detention ordered by a court for a time within čl. 54 st. 1, and the institution's assessment), and no proposal can
be made in time. -/
theorem defect : ImpossibleDuty proposeExtension :=
  ⟨witness, impossibleAt_of_short witness witness_scope (by decide)⟩

/-- The same on the narrower reading of "30 dana prije isteka". -/
theorem defect_exact : ImpossibleDuty { proposeExtension with deontic := .duty CompliantExact } := by
  refine ⟨witness, ⟨witness_scope, fun _ he => by cases he⟩, ?_⟩
  intro c ⟨_, h1, h2⟩
  have hr : witness.rulingDay = 100 := rfl
  have he : witness.endDay = 121 := rfl
  omega

/-! ## Controls -/

/-- Where the court set 30 days or more, a proposal can meet the time. -/
theorem long_time_meetable (s : Situation) (h : 30 ≤ s.daysSet) : ¬ ImpossibleDutyAt proposeExtension s :=
  fun ⟨_, hno⟩ => hno ⟨true, s.rulingDay⟩
    ⟨rfl, Nat.le_refl _, by unfold Situation.endDay; exact Nat.add_le_add_left h _⟩

/-- The reading not taken: čl. 55 speaks only of times of at least 30 days. The article has no such words, and a
detention for a shorter time would then have no rule on who proposes its extension and when. -/
theorem limited_reading_meetable :
    ¬ ImpossibleDuty { proposeExtension with scope := fun s => Scope s ∧ 30 ≤ s.daysSet } :=
  not_impossibleDuty_of_meetable (compliant := Compliant) rfl
    fun s ha => ⟨⟨true, s.rulingDay⟩, rfl, Nat.le_refl _, by
      unfold Situation.endDay; exact Nat.add_le_add_left ha.1.2 _⟩

/-- Repaired ("prije isteka tog vremena", with no number of days): every case can be met. -/
theorem repaired_meetable :
    ¬ ImpossibleDuty { proposeExtension with
      deontic := .duty fun s (c : Proposal) =>
        c.proposesExtension = true ∧ s.rulingDay ≤ c.day ∧ c.day < s.endDay } :=
  not_impossibleDuty_of_meetable rfl fun s ha =>
    ⟨⟨true, s.assessmentDay⟩, rfl, ha.1.2.2.2.2.2.2.1, ha.1.2.2.2.2.2.2.2⟩

end BihLaw.Findings.Bih3963CrossCheck
