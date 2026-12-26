import BihLaw.Defeasible
import BihLaw.Temporal

/-!
# BIH-2323: decisions on naturalisation and release: in force 60 days after delivery to the Ministry of Civil Affairs (FBiH Zakon o državljanstvu čl. 36 st. 1) vs two months after sending (Zakon o državljanstvu BiH čl. 32 st. 2)

Formalized in MH-1758. Federal law 34/16; state law in the official consolidated text 22/16.

* Federal law čl. 36 st. 1: 'Rješenja o sticanju državljanstva Federacije prema čl. 8., 9., 10., 11., 12. i 13., odnosno rješenja o prestanku državljanstva
  Federacije prema čl. 20. i 21. ovog zakona moraju se dostaviti Ministarstvu civilnih poslova u roku 21 dan od dana donošenja rješenja. Ta rješenja
  stupaju na snagu 60 dana nakon što se dostave Ministarstvu civilnih poslova.' St. 2: a ruling contrary to the state law goes back.
* State law čl. 32 st. 2: 'Odluka kompetentne vlasti entiteta stupa na snagu dva mjeseca nakon slanja Ministarstvu, ukoliko Ministarstvo ne odredi da nisu
  ispunjeni uslovi iz čl. 9., 10., 11., 12., 13., 14., 21. i 22. … Odluke donesene prema čl. 6., 7. i 8. stupaju na snagu nakon registracije'.

**The same decisions.** Naturalisation (federal čl. 8 to 13, state čl. 9 to 14) and release (federal čl. 20, 21, state čl. 21, 22).

**Counting.** A term in days leaves out the day of the event; a term in months ends on the day of the same number (FBiH Zakon o upravnom postupku čl. 98
st. 2; the last day of the month where there is none). Both terms are counted the same way, so the result does not turn on whether the decision takes
effect on the last day of the term or on the next.

**Two differences.** Length (60 days, two months) and start (delivery, sending). Reading '60 dana' as a loose 'two months' leaves the second
(`conflict_if_two_months_meant`); only reading delivery as sending too removes both (`apart_if_both_loose`).

**Priority.** Two legal orders, and neither provision gives way to the other in its words. State law čl. 1 st. 2 (entity laws 'moraju biti u skladu sa … ovim
zakonom') names the law to follow; it does not settle a clash across legal orders.

Conduct: the day from which the authorities treat the decision as in force.
-/

namespace BihLaw.Findings.Bih2323

open BihLaw

-- Counting 60 days on the calendar by `decide`.
set_option maxRecDepth 8000

/-- What a decision of the entity's authority decides. -/
inductive Matter where
  | naturalisation
  | release
  /-- origin, birth in the territory, adoption: in force on registration -/
  | byBirthOrAdoption
  deriving DecidableEq, Repr

structure Decision where
  matter : Matter
  /-- the day it was sent to the Ministry of Civil Affairs -/
  sent : Date
  /-- the day it was delivered there -/
  delivered : Date
  /-- that Ministry found the conditions not met and sent it back -/
  sentBack : Bool
  deriving Repr

def federalLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o državljanstvu Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 34/16", article }

def stateLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)", article }

/-- The day of the same number two months later, or the last day of that month. -/
def twoMonthsAfter (d : Date) : Date :=
  let y := if d.month ≤ 10 then d.year else d.year + 1
  let m := if d.month ≤ 10 then d.month + 2 else d.month - 10
  ⟨y, m, min d.day (Date.daysIn y m)⟩

/-- Federal law čl. 36 st. 1 (quoted above), with `day` for the day it names. Conditions encoded: a decision on naturalisation or release. Exception: it
was sent back (st. 2). -/
def federalWith (day : Decision → Date) : Norm Decision Date :=
  { source := federalLaw "čl. 36 st. 1"
    scope := fun d => d.matter = .naturalisation ∨ d.matter = .release
    exceptions := [{ source := federalLaw "čl. 36 st. 2", holds := fun d => d.sentBack = true }]
    deontic := .duty fun d c => c = day d }

/-- As written: 60 days after delivery. -/
def federal : Norm Decision Date := federalWith fun d => d.delivered.addDays 60

/-- State law čl. 32 st. 2 (quoted above). Conditions encoded: an entity decision under čl. 9 to 14, 21 or 22. Exception: the Ministry found the
conditions not met. Compliant: in force two months after it was sent. -/
def state : Norm Decision Date :=
  { source := stateLaw "čl. 32 st. 2"
    scope := fun d => d.matter = .naturalisation ∨ d.matter = .release
    exceptions := [{ source := stateLaw "čl. 32 st. 2", holds := fun d => d.sentBack = true }]
    deontic := .duty fun d c => c = twoMonthsAfter d.sent }

/-- A naturalisation sent and delivered on 1 July 2026. -/
def july : Decision := ⟨.naturalisation, ⟨2026, 7, 1⟩, ⟨2026, 7, 1⟩, false⟩

/-- The same, delivered four days after it was sent. -/
def julyByPost : Decision := { july with delivered := ⟨2026, 7, 5⟩ }

theorem genuine {day : Decision → Date} {d : Decision} (hm : d.matter = .naturalisation ∨ d.matter = .release) (hb : d.sentBack = false)
    (h : day d ≠ twoMonthsAfter d.sent) : GenuineConflict (federalWith day) state := by
  refine ⟨d, ⟨⟨hm, ?_⟩, ⟨hm, ?_⟩, fun c hc => h (hc.1.symm.trans hc.2)⟩, unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  all_goals
    intro e he hh
    cases he with
    | head => exact Bool.noConfusion (hb.symm.trans hh)
    | tail _ h' => cases h'

/-- Witness: `july`. The federal law has the naturalisation in force on 30 August, the state law on 1 September. -/
theorem conflict : GenuineConflict federal state :=
  genuine (d := july) (Or.inl rfl) rfl (by decide)

theorem july_days : july.delivered.addDays 60 = ⟨2026, 8, 30⟩ ∧ twoMonthsAfter july.sent = ⟨2026, 9, 1⟩ := by decide

/-- '60 dana' read as two months: the start still differs. Witness: `julyByPost`, 5 September against 1 September. -/
theorem conflict_if_two_months_meant : GenuineConflict (federalWith fun d => twoMonthsAfter d.delivered) state :=
  genuine (d := julyByPost) (Or.inl rfl) rfl (by decide)

/-- Control: with delivery also read as sending, nothing collides. -/
theorem apart_if_both_loose (d : Decision) : ¬ Collide (federalWith fun d => twoMonthsAfter d.sent) state d :=
  fun h => h.2.2 _ ⟨rfl, rfl⟩

/-- Control: the two terms can end together, as for a decision sent and delivered on 10 January of a leap year. -/
theorem apart_in_leap_january (m : Matter) (b : Bool) : ¬ Collide federal state ⟨m, ⟨2028, 1, 10⟩, ⟨2028, 1, 10⟩, b⟩ :=
  fun h => h.2.2 ⟨2028, 3, 10⟩
    ⟨show (⟨2028, 3, 10⟩ : Date) = Date.addDays ⟨2028, 1, 10⟩ 60 by decide,
     show (⟨2028, 3, 10⟩ : Date) = twoMonthsAfter ⟨2028, 1, 10⟩ by decide⟩

end BihLaw.Findings.Bih2323
