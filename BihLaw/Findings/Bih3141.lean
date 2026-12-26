import BihLaw.Defeasible
import BihLaw.Temporal

/-!
# BIH-3141: decisions on naturalisation and release: in force 60 days after delivery to the Ministry of Civil Affairs (Zakon o državljanstvu RS čl. 33 st. 1) vs two months after sending (Zakon o državljanstvu BiH čl. 32 st. 2)

Formalized in MH-2166 after its FBiH twin BIH-2323. RS law 59/14; state law in the official consolidated text 22/16.

* RS law čl. 33 st. 1: 'Sve odluke o sticanju, odnosno prestanku državljanstva Republike Srpske, osim odluka iz čl. 6, 7, 8, 9, 10, 29, 30, 37, 38. i 39. ovog zakona, obavezno se dostavljaju
  Ministarstvu civilnih poslova Bosne i Hercegovine u roku od 21 dan od dana njihovog donošenja i te odluke stupaju na snagu 60 dana nakon dostavljanja Ministarstvu civilnih poslova Bosne
  i Hercegovine.' St. 2: a decision contrary to the state law goes back.
* State law čl. 32 st. 2: 'Odluka kompetentne vlasti entiteta stupa na snagu dva mjeseca nakon slanja Ministarstvu, ukoliko Ministarstvo ne odredi da nisu
  ispunjeni uslovi iz čl. 9., 10., 11., 12., 13., 14., 21. i 22. … Odluke donesene prema čl. 6., 7. i 8. stupaju na snagu nakon registracije'.

**The same decisions.** Naturalisation (RS čl. 11 to 13, 15, 16, state čl. 9 to 13), regaining (RS čl. 28, state čl. 14) and release (RS čl. 20, 22, state čl. 21, 22). The RS rule also covers
renunciation, withdrawal and agreements, which the state law does not leave to the entities (BIH-3140); they are outside the state norm here.

**Counting.** A term in days leaves out the day of the event; a term in months ends on the day of the same number (the last day of the month where there is none). Both terms
are counted the same way, so the result does not turn on whether the decision takes effect on the last day of the term or on the next.

**Two differences.** Length (60 days, two months) and start (delivery, sending). Reading '60 dana' as a loose 'two months' leaves the second
(`conflict_if_two_months_meant`); only reading delivery as sending too removes both (`apart_if_both_loose`).

**Priority.** Two legal orders, and neither provision gives way to the other in its words. State law čl. 1 st. 2 (entity laws 'moraju biti u skladu sa … ovim
zakonom') names the law to follow; it does not settle a clash across legal orders.

Conduct: the day from which the authorities treat the decision as in force.
-/

namespace BihLaw.Findings.Bih3141

open BihLaw

-- Counting 60 days on the calendar by `decide`.
set_option maxRecDepth 8000

/-- What a decision of the entity's authority decides. -/
inductive Matter where
  /-- naturalisation, or regaining after release or renunciation -/
  | naturalisation
  | release
  /-- renunciation, withdrawal, international agreement -/
  | otherRuling
  /-- origin, birth, adoption, change of entity citizenship, transitional cases (RS čl. 6 to 10, 29, 30, 37 to 39) -/
  | leftOut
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

def rsLaw (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o državljanstvu Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 59/14", article }

def stateLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)", article }

/-- The day of the same number two months later, or the last day of that month. -/
def twoMonthsAfter (d : Date) : Date :=
  let y := if d.month ≤ 10 then d.year else d.year + 1
  let m := if d.month ≤ 10 then d.month + 2 else d.month - 10
  ⟨y, m, min d.day (Date.daysIn y m)⟩

/-- RS law čl. 33 st. 1 (quoted above), with `day` for the day it names. Condition encoded: any decision but those left out. Exception: it was
sent back (st. 2). -/
def rsWith (day : Decision → Date) : Norm Decision Date :=
  { source := rsLaw "čl. 33 st. 1"
    scope := fun d => d.matter ≠ .leftOut
    exceptions := [{ source := rsLaw "čl. 33 st. 2", holds := fun d => d.sentBack = true }]
    deontic := .duty fun d c => c = day d }

/-- As written: 60 days after delivery. -/
def rs : Norm Decision Date := rsWith fun d => d.delivered.addDays 60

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
    (h : day d ≠ twoMonthsAfter d.sent) : GenuineConflict (rsWith day) state := by
  refine ⟨d, ⟨⟨fun h => by rcases hm with h' | h' <;> exact Matter.noConfusion (h'.symm.trans h), ?_⟩, ⟨hm, ?_⟩, fun c hc => h (hc.1.symm.trans hc.2)⟩, unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  all_goals
    intro e he hh
    cases he with
    | head => exact Bool.noConfusion (hb.symm.trans hh)
    | tail _ h' => cases h'

/-- Witness: `july`. The RS law has the naturalisation in force on 30 August, the state law on 1 September. -/
theorem conflict : GenuineConflict rs state :=
  genuine (d := july) (Or.inl rfl) rfl (by decide)

theorem july_days : july.delivered.addDays 60 = ⟨2026, 8, 30⟩ ∧ twoMonthsAfter july.sent = ⟨2026, 9, 1⟩ := by decide

/-- '60 dana' read as two months: the start still differs. Witness: `julyByPost`, 5 September against 1 September. -/
theorem conflict_if_two_months_meant : GenuineConflict (rsWith fun d => twoMonthsAfter d.delivered) state :=
  genuine (d := julyByPost) (Or.inl rfl) rfl (by decide)

/-- Control: with delivery also read as sending, nothing collides. -/
theorem apart_if_both_loose (d : Decision) : ¬ Collide (rsWith fun d => twoMonthsAfter d.sent) state d :=
  fun h => h.2.2 _ ⟨rfl, rfl⟩

/-- Control: the two terms can end together, as for a decision sent and delivered on 10 January of a leap year. -/
theorem apart_in_leap_january (m : Matter) (b : Bool) : ¬ Collide rs state ⟨m, ⟨2028, 1, 10⟩, ⟨2028, 1, 10⟩, b⟩ :=
  fun h => h.2.2 ⟨2028, 3, 10⟩
    ⟨show (⟨2028, 3, 10⟩ : Date) = Date.addDays ⟨2028, 1, 10⟩ 60 by decide,
     show (⟨2028, 3, 10⟩ : Date) = twoMonthsAfter ⟨2028, 1, 10⟩ by decide⟩

end BihLaw.Findings.Bih3141
