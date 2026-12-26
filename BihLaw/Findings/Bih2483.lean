import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2483: an appointed civil servant who refuses the oath without a justified reason: the appointment is annulled (state Zakon o državnoj službi čl. 28 st. 9) vs the employment is ended by dismissal (čl. 50 st. 1 tač. h, st. 2)

Zakon o državnoj službi u institucijama Bosne i Hercegovine (Službeni glasnik BiH 12/02, 19/02 to 18/24; an unofficial consolidation with 18/24
applied by the project). Formalized in MH-1857.

* Čl. 28 st. 8: 'Postavljeni državni službenik preuzima dužnost polaganjem zakletve vjernosti. … Potpisani tekst zakletve je sastavni dio ličnog
  dosjea državnog službenika.'
* Čl. 28 st. 9: 'Ako postavljeni državni službenik neopravdano ne preuzme dužnost, organ koji je izvršio postavljenje poništit će rješenje o
  postavljenju u roku od 15 dana od dana predviđenog za preuzimanje dužnosti, i u tom slučaju se to lice suspendira od učešća na javnim konkursima … u
  periodu od dvije godine od pravosnažnosti akta o poništenju.'
* Čl. 50 st. 1 tač. h: 'Državnom službeniku prestaje radni odnos u državnoj službi u slijedećim slučajevima: … odbijanja polaganja zakletve i/ili
  potpisivanja teksta zakletve'. St. 2: 'Državni službenik razriješen dužnosti u skladu sa stavom 1. tač. h) … ne može biti primljen u državnu službu
  tri godine od dana razrješenja.'
* Čl. 51 st. 1 and 2: the Agency dismisses civil servants, the body competent for the appointment dismisses managing ones. Čl. 28 st. 1 and 2 give
  the appointments to the same two. So both norms bind one body.

**Why both cannot be honoured.** Duty is taken by the oath, so whoever refuses it does not take duty. St. 9 removes the appointment itself. Tač. h)
with st. 2 ends an employment by a dismissal from duty, which needs an appointment that stands. An appointment that was annulled leaves no one to
dismiss, and one that ended by dismissal was not annulled. The case has to be closed by one act, and the act decides whether two years without
competitions or three without admission follow. The two periods alone could run together; the clash is in the acts. If a dismissal beside the
annulment were possible, nothing would collide (`compatible_if_side_by_side`).

**Is one the special rule?** The conditions cross. St. 9 also covers a servant who simply does not come. Tač. h) also covers a refusal with a
justified reason and a servant who swears the oath but refuses to sign. A reader could say that h) is the special rule for a refused oath. That is
so only if every refusal of the oath is unjustified and the refusal to sign is left aside (`settled_if_refusal_never_justified`). The text does not
say it: st. 9 has the word 'neopravdano', h) has not. Nor does h) say that it is about servants who took duty earlier.

Modelling choices.
* Situation: an appointed civil servant on the day set for taking duty; what happens, and whether a reason is put forward.
* 'Neopravdano' is an open term, decided by the body that made the appointment.
* Čl. 50 st. 2 is taken into h): it shows that the employment ends under h) by a dismissal ('razriješen dužnosti').
* Priority: one act; no clause; `unsettled_within_act_of_incomparable`.
-/

namespace BihLaw.Findings.Bih2483

open BihLaw

/-- What happens on the day set for taking duty. -/
inductive Event where
  /-- swears the oath and signs its text -/
  | swearsAndSigns
  /-- swears the oath and refuses to sign the text -/
  | refusesToSign
  /-- comes and refuses to swear the oath -/
  | refusesOath
  /-- does not come and says nothing -/
  | doesNotCome
  deriving Repr, DecidableEq

/-- An appointed civil servant on that day. -/
structure Appointee where
  event : Event
  /-- a reason is put forward -/
  reasonGiven : Bool
  deriving Repr

/-- Duty is taken by the oath (čl. 28 st. 8). -/
def Appointee.takesDuty (a : Appointee) : Prop := a.event = .swearsAndSigns ∨ a.event = .refusesToSign

/-- How the competent body closes the case. -/
structure Acts where
  /-- the decision on the appointment is annulled within 15 days -/
  annulled : Bool
  /-- the servant is dismissed from duty -/
  dismissed : Bool
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državnoj službi u institucijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 12/02, 19/02, 8/03, 35/03, 4/04, 17/04, 26/04, 37/04, 48/05, 2/06, 32/07, 43/09, 8/10, 40/12, 93/17, 18/24", article }

/-- Čl. 28 st. 9: 'neopravdano'. -/
def unjustified : OpenTerm Appointee :=
  { term := "neopravdano", source := src "čl. 28 st. 9",
    decidedBy := "the body that made the appointment (the Agency or the institution), then the Appeals Board and the court",
    why := "the law does not say which reasons justify not taking duty" }

/-- Čl. 28 st. 9 with st. 8 (quoted above). Conditions encoded: an appointed servant (the situation type) does not take duty, without justification.
Compliant: the appointment is annulled. -/
def annul : Norm Appointee Acts :=
  { source := src "čl. 28 st. 9"
    scope := fun a => ¬ a.takesDuty ∧ unjustified.Holds a
    deontic := .duty fun _ c => c.annulled = true }

/-- Čl. 50 st. 1 tač. h with st. 2 (quoted above). Conditions encoded: the servant refuses to swear the oath or to sign its text. Compliant: the
servant is dismissed from an appointment that stands. -/
def dismiss : Norm Appointee Acts :=
  { source := src "čl. 50 st. 1 tač. h"
    scope := fun a => a.event = .refusesOath ∨ a.event = .refusesToSign
    deontic := .duty fun _ c => c.dismissed = true ∧ c.annulled = false }

/-- A servant appointed from 1 March comes that day, refuses the oath and gives no reason. -/
def witness : Appointee := { event := .refusesOath, reasonGiven := false }

/-- A servant who does not come and says nothing. -/
def absent : Appointee := { event := .doesNotCome, reasonGiven := false }

theorem collide (h : unjustified.Holds witness) : Collide annul dismiss witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨by simp [Appointee.takesDuty, witness], h⟩, Norm.applies_of_no_exceptions rfl (.inl rfl),
    fun _ ⟨h1, _, h2⟩ => Bool.noConfusion (h1.symm.trans h2)⟩

/-- In the witness the servant does not take duty, for no reason: čl. 28 st. 9 has the body annul the appointment. The servant refuses the oath:
čl. 50 st. 1 h) has the same body dismiss from it. If the refusal is unjustified, and so is staying away without a word (which shows that st. 9
reaches further than h), the conditions cross and nothing settles the pair. -/
theorem conflict (h : Determined [unjustified] witness) (h' : Determined [unjustified] absent) : GenuineConflict annul dismiss :=
  ⟨witness, collide (h _ (List.mem_singleton.2 rfl)),
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := absent) ⟨by simp [Appointee.takesDuty, absent], h' _ (List.mem_singleton.2 rfl)⟩ (by simp [dismiss, absent]))
      (not_moreSpecific_of (t := { event := .refusesToSign, reasonGiven := false }) (.inr rfl) (fun hs => hs.1 (.inr rfl)))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The first limb of h) alone: refusing to swear the oath. -/
def dismissForOath : Norm Appointee Acts := { dismiss with scope := fun a => a.event = .refusesOath }

/-- The reading not taken: every refusal of the oath is unjustified, and the limb on the oath is compared by itself. Then h) is the special rule. -/
theorem settled_if_refusal_never_justified (hr : ∀ a : Appointee, a.event = .refusesOath → unjustified.Holds a)
    (h' : unjustified.Holds absent) : Settled dismissForOath annul :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun a (ha : a.event = .refusesOath) => ⟨by simp [Appointee.takesDuty, ha], hr a ha⟩,
      absent, ⟨by simp [Appointee.takesDuty, absent], h'⟩, by simp [dismissForOath, absent]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Čl. 50 st. 1 h) read as asking only for a dismissal, whatever becomes of the appointment. -/
def dismissSideBySide : Norm Appointee Acts := { dismiss with deontic := .duty fun _ c => c.dismissed = true }

/-- Control: if a dismissal can stand beside an annulled appointment, nothing collides. -/
theorem compatible_if_side_by_side (a : Appointee) : ¬ Collide annul dismissSideBySide a :=
  fun ⟨_, _, h⟩ => h ⟨true, true⟩ ⟨rfl, rfl⟩

end BihLaw.Findings.Bih2483
