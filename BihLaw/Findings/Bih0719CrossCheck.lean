import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-0719, cross-check (MH-1116)

Second formalization, written without reading `BihLaw.Findings.Bih0719`, the finding's explanation, its
`FINDINGS.md` entry or the certifying PR (docs/method/cross-check.md). Written from the claim in MH-1116, the text in
`corpus/canton-zenicko-dobojski/zakon-o-policijskim-sluzbenicima-zenicko-dobojskog-kantona/` and the amending law
itself, read in the official issue (Službene novine Zeničko-dobojskog kantona 14/13, item 501, zdk.ba fileId=7335).

**The texts** (Zakon o policijskim službenicima Zeničko-dobojskog kantona):

* čl. 133: "U roku od tri mjeseca od stupanja na snagu ovog Zakona ministar će donijeti propise o: … r) zdravstvenim
  pregledima policijskih službenika (član 36a. stav (4))."
* čl. 36a st. 4: "Pravilnik o zdravstvenim pregledima iz stavova (1) i (2) ovog člana donosi ministar na prijedlog
  policijskog komesara, uz konsultaciju sa Ministarstvom zdravstva Zeničko-dobojskog kantona."
* čl. 126 st. 5: "… kandidat za imenovanje na položaj policijskog komesara do kojeg će doći nakon stupanja na snagu
  ovog Zakona, a prije 01.01.2007. godine …": the act (8/06) entered into force before 1 January 2007.
* čl. 139: "Ovaj Zakon stupa na snagu osmog dana od dana objavljivanja …"
* 14/13 čl. 15 inserts čl. 36a; čl. 49 adds item r) ("iza tačke p) dodaje se nova tačka r)") and leaves the lead-in
  of čl. 133 as it was; čl. 51: "Ovaj zakon stupa na snagu osmog dana od dana objavljivanja …". No provision of 14/13
  sets a time limit of its own for the rulebook.

**Dates.** 14/13 was published on 30 December 2013 (masthead "ZENICA, ponedjeljak, 30.12.2013."), so it entered into
force on 7 January 2014 (`dutyStart`). The day 8/06 entered into force is not in the corpus; čl. 126 st. 5 bounds it by
31 December 2006, and the main theorem takes that latest day, the one most favourable to the duty.
`impossible_of_inForce` proves the same for every earlier day.

**What complying means.** The minister adopts the rulebook of čl. 36a st. 4, on the commissioner's proposal and after
consulting the Ministry of Health, on a day within the period; a rulebook already in place on the day the duty arises
counts too. What is possible: čl. 36a and item r) exist only from 7 January 2014, so an adoption that performs this duty
is not earlier. Neither procedural condition is used in the proof.

**Scope.** The addressee is the minister ("ministar će donijeti"); no other condition and no exception is written.
čl. 137 st. 2 only keeps earlier regulations applicable for three months; it does not remove the duty.

**Reading.** "ovog Zakona" in čl. 133 is the act of which čl. 133 is an article, as in čl. 126, 131, 132, 134, 136 and
139. If the words are read, for item r), as the entry into force of 14/13, the duty is meetable
(`amending_law_reading_meetable`). The finding rests on the literal reading. It does not say that the minister may no
longer adopt the rulebook: čl. 36a st. 4 gives that power without a time limit.
-/

namespace BihLaw.Findings.Bih0719CrossCheck

open BihLaw

/-- 14/13, published 30 December 2013 (masthead). -/
def published14_13 : Date := ⟨2013, 12, 30⟩

/-- Entry into force of 14/13 (its čl. 51, eighth day): čl. 36a and čl. 133 tač. r) exist from here. -/
def dutyStart : Date := published14_13.addDays 8

theorem dutyStart_eq : dutyStart = ⟨2014, 1, 7⟩ := by decide

/-- čl. 126 st. 5: entry into force of the act is before this day. -/
def firstOf2007 : Date := ⟨2007, 1, 1⟩

/-- The latest day on which the act (8/06) can have entered into force. -/
def latestInForce : Date := ⟨2006, 12, 31⟩

/-- "U roku od tri mjeseca": the day of the same number three months on. Where that month is shorter the result
sorts after its last day and before the next month, so it bounds the same days. -/
def threeMonthsAfter (d : Date) : Date :=
  if d.month ≤ 9 then { d with month := d.month + 3 }
  else { year := d.year + 1, month := d.month - 9, day := d.day }

theorem latest_periodEnd : threeMonthsAfter latestInForce = ⟨2007, 3, 31⟩ := by decide

structure Situation where
  /-- "ministar" (of internal affairs of the canton) -/
  minister : Bool
  /-- the rulebook on medical examinations is already in place when the duty arises -/
  rulebookInPlace : Bool

structure Conduct where
  adoptsRulebook : Bool
  adoptDay : Date
  /-- "na prijedlog policijskog komesara" -/
  onCommissionersProposal : Bool
  /-- "uz konsultaciju sa Ministarstvom zdravstva Zeničko-dobojskog kantona" -/
  healthMinistryConsulted : Bool

def act (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law
    act := "Zakon o policijskim službenicima Zeničko-dobojskog kantona"
    gazette := "Službene novine Zeničko-dobojskog kantona 4/14 – prečišćeni tekst, 2/18, 1/25, 16/25"
    article }

/-- The rulebook is in place, or the minister adopts it as čl. 36a st. 4 says, once that paragraph exists and
no later than `periodEnd`. -/
def CompliantBy (periodEnd : Date) (s : Situation) (c : Conduct) : Prop :=
  s.rulebookInPlace = true ∨
    (c.adoptsRulebook = true ∧ c.onCommissionersProposal = true ∧ c.healthMinistryConsulted = true ∧
      dutyStart ≤ c.adoptDay ∧ c.adoptDay ≤ periodEnd)

/-- čl. 133 tač. r) with the three months counted from `start`: "U roku od tri mjeseca od stupanja na snagu ovog
Zakona ministar će donijeti propise o: … r) zdravstvenim pregledima policijskih službenika (član 36a. stav (4))".
One condition: the addressee is the minister. -/
def rulebookDutyFrom (start : Date) : Norm Situation Conduct :=
  { source := act "čl. 133"
    enacted := 20140107
    scope := fun s => s.minister = true
    deontic := .duty (CompliantBy (threeMonthsAfter start)) }

/-- The duty as written, with the latest entry into force of the act that čl. 126 st. 5 allows. -/
def rulebookDuty : Norm Situation Conduct := rulebookDutyFrom latestInForce

/-- The minister on 7 January 2014, no rulebook adopted. -/
def witness : Situation := { minister := true, rulebookInPlace := false }

/-- Every minister without a rulebook is a witness, whenever the period ends before the duty exists. -/
theorem impossibleAt {start : Date} (h : threeMonthsAfter start < dutyStart) (s : Situation)
    (hm : s.minister = true) (hno : s.rulebookInPlace = false) :
    ImpossibleDutyAt (rulebookDutyFrom start) s := by
  refine ⟨⟨hm, fun _ he => by cases he⟩, ?_⟩
  intro c hc
  rcases hc with hp | ⟨_, _, _, h1, h2⟩
  · rw [hno] at hp; cases hp
  · rw [Date.le_def] at h1 h2
    rw [Date.lt_def] at h
    omega

/-- Three months from any day before 2007 end before 7 January 2014. -/
theorem periodEnd_lt_dutyStart {start : Date} (hv : start.Valid) (h : start < firstOf2007) :
    threeMonthsAfter start < dutyStart := by
  obtain ⟨_, h2, _, h4⟩ := hv
  have := Date.daysIn_le start.year start.month
  rw [dutyStart_eq]
  rw [Date.lt_def] at h ⊢
  unfold threeMonthsAfter
  split <;> simp only [Date.key, firstOf2007] at h ⊢ <;> omega

/-- The duty is impossible on every entry into force of the act that čl. 126 st. 5 allows. -/
theorem impossible_of_inForce {start : Date} (hv : start.Valid) (h : start < firstOf2007) :
    ImpossibleDuty (rulebookDutyFrom start) :=
  ⟨witness, impossibleAt (periodEnd_lt_dutyStart hv h) witness rfl rfl⟩

/-- čl. 133 tač. r) as written is an impossible duty. Witness: the minister on 7 January 2014, the day 14/13 inserted
čl. 36a and item r), with no rulebook on medical examinations; the three months from the act's entry into force ended
by 31 March 2007 at the latest. -/
theorem defect : ImpossibleDuty rulebookDuty :=
  impossible_of_inForce (by decide) (by decide)

/-- The reading not taken: three months from the entry into force of 14/13, to 7 April 2014. The duty is meetable. -/
theorem amending_law_reading_meetable : ¬ ImpossibleDuty (rulebookDutyFrom dutyStart) :=
  not_impossibleDuty_of_meetable (compliant := CompliantBy (threeMonthsAfter dutyStart)) rfl
    fun _ _ => ⟨⟨true, dutyStart, true, true⟩, Or.inr ⟨rfl, rfl, rfl, Nat.le_refl _, by decide⟩⟩

end BihLaw.Findings.Bih0719CrossCheck
