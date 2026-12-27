import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-3836, cross-check (MH-2582)

Second formalization, written without reading `BihLaw.Findings.Bih3836` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim in MH-2582 and the text in
`corpus/rs/zakon-o-poreskom-postupku-republike-srpske/` (78/20 with 37/22 applied by the project).

**The texts** (Zakon o poreskom postupku Republike Srpske):

* čl. 19: "Poreski obveznik ima pravo i obavezu da: … 7) kao pravno lice ili organizacija sa sjedištem u Republici,
  odnosno kao strano pravno lice ili organizacija koji ostvaruju prihode u Republici, u roku od pet dana od dana
  registracije, obavijesti Poresku upravu o otvaranju ili zatvaranju bilo kojeg računa u banci u zemlji ili
  inostranstvu".
* čl. 2 tač. 5: a taxpayer is a person or other subject obliged to pay tax under the tax regulations.
* čl. 19 tač. 1, čl. 28 st. 1 and 2: the taxpayer registers with the Tax Administration. Čl. 35 st. 1: within eight days
  of the registration with the body that registers legal persons.
* čl. 40: a bank may open an account for a taxpayer only on proof of registration with the Tax Administration.

**Readings.**

* "registracije": the taxpayer's registration with the Tax Administration, the one čl. 19 tač. 1 names and chapter V
  regulates. The registration with the court precedes it, so that reading ends the time even earlier
  (`impossibleAt_of_deadline` holds for any deadline before the event). The act knows no registration of an account, and
  a closing is not registered, so the words cannot mean the day of the opening or closing.
* "bilo kojeg računa": any account, whenever opened or closed; the item has no words limiting it to accounts opened or
  closed in the first five days. This is what the finding rests on. With that limit read in, every case could be met
  (`limited_reading_meetable`), but an account opened or closed later would then be notified to nobody, against
  "bilo kojeg".

**What complying means.** A notice given to the Tax Administration within the time, of an opening or closing that has
happened: "o otvaranju ili zatvaranju" is about the event, so there is nothing to notify before it. No provision of the
act extends the time (čl. 47 extends it only for tax returns). An extension to the next working day changes nothing:
`impossibleAt_of_deadline` takes any deadline before the event.
-/

namespace BihLaw.Findings.Bih3836CrossCheck

open BihLaw

inductive AccountEvent where
  | opening
  | closing

/-- One account of one subject, opened or closed. -/
structure Situation where
  /-- čl. 19 and čl. 2 tač. 5: "Poreski obveznik" -/
  taxpayer : Bool
  /-- "pravno lice ili organizacija", not a natural person -/
  legalPersonOrOrganisation : Bool
  /-- "sa sjedištem u Republici" -/
  seatInRepublic : Bool
  /-- "ostvaruju prihode u Republici" (for a foreign person or organisation) -/
  incomeInRepublic : Bool
  /-- the day of registration with the Tax Administration -/
  registered : Date
  event : AccountEvent
  /-- the day the account is opened or closed -/
  eventDay : Date

structure Notice where
  /-- "obavijesti Poresku upravu" of this opening or closing -/
  notifies : Bool
  day : Date

/-- The persons of tač. 7. -/
def Addressee (s : Situation) : Prop :=
  s.taxpayer = true ∧ s.legalPersonOrOrganisation = true ∧
    (s.seatInRepublic = true ∨ (s.seatInRepublic = false ∧ s.incomeInRepublic = true))

/-- A notice of an event that has happened, not later than `deadline s`. -/
def CompliantBy (deadline : Situation → Date) (s : Situation) (c : Notice) : Prop :=
  c.notifies = true ∧ s.eventDay ≤ c.day ∧ c.day ≤ deadline s

def source : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o poreskom postupku Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 78/20, 37/22", article := "čl. 19 tač. 7" }

/-- čl. 19 tač. 7 with a given deadline. The scope has the addressees and an opening or closing of "bilo kojeg računa":
neither the kind of event, the bank nor the day is limited. No exception is written. -/
def notifyAccountBy (deadline : Situation → Date) : Norm Situation Notice :=
  { source := source, scope := Addressee, deontic := .duty (CompliantBy deadline) }

/-- "u roku od pet dana od dana registracije". -/
def fiveDays (s : Situation) : Date := s.registered.addDays 5

/-- čl. 19 tač. 7 as written. -/
def notifyAccount : Norm Situation Notice := notifyAccountBy fiveDays

/-- Every addressee whose account is opened or closed after the deadline is a case. -/
theorem impossibleAt_of_deadline (deadline : Situation → Date) (s : Situation) (ha : Addressee s)
    (h : deadline s < s.eventDay) : ImpossibleDutyAt (notifyAccountBy deadline) s := by
  refine ⟨⟨ha, fun _ he => by cases he⟩, ?_⟩
  intro c ⟨_, h1, h2⟩
  rw [Date.le_def] at h1 h2
  rw [Date.lt_def] at h
  omega

/-- A company with its seat in the RS, registered on 1 March 2021, that closes an account on 4 May 2026. -/
def witness : Situation :=
  { taxpayer := true, legalPersonOrOrganisation := true, seatInRepublic := true, incomeInRepublic := true,
    registered := ⟨2021, 3, 1⟩, event := .closing, eventDay := ⟨2026, 5, 4⟩ }

/-- The company falls under čl. 19 tač. 7; the five days ended on 6 March 2021, and no notice of a closing in May 2026
can be given by then. -/
theorem defect : ImpossibleDuty notifyAccount :=
  ⟨witness, impossibleAt_of_deadline fiveDays witness ⟨rfl, rfl, Or.inl rfl⟩ (by decide)⟩

/-- The same for an account opened later. -/
theorem defect_opening : ImpossibleDutyAt notifyAccount { witness with event := .opening } :=
  impossibleAt_of_deadline fiveDays _ ⟨rfl, rfl, Or.inl rfl⟩ (by decide)

/-- The same for a foreign legal person with income in the RS. -/
theorem defect_foreign : ImpossibleDutyAt notifyAccount { witness with seatInRepublic := false } :=
  impossibleAt_of_deadline fiveDays _ ⟨rfl, rfl, Or.inr ⟨rfl, rfl⟩⟩ (by decide)

/-! ## Controls -/

/-- An account opened or closed within the five days can be notified in time. -/
theorem early_event_meetable (s : Situation) (h : s.eventDay ≤ fiveDays s) :
    ¬ ImpossibleDutyAt notifyAccount s :=
  fun ⟨_, hno⟩ => hno ⟨true, s.eventDay⟩ ⟨rfl, Nat.le_refl _, h⟩

/-- The reading not taken: the item covers only accounts opened or closed within the five days. -/
theorem limited_reading_meetable :
    ¬ ImpossibleDuty { notifyAccount with scope := fun s => Addressee s ∧ s.eventDay ≤ fiveDays s } :=
  not_impossibleDuty_of_meetable (compliant := CompliantBy fiveDays) rfl
    fun s ha => ⟨⟨true, s.eventDay⟩, rfl, Nat.le_refl _, ha.1.2⟩

/-- Repaired ("od dana otvaranja, odnosno zatvaranja računa"): the duty can be met on any real day. -/
theorem repaired_meetable (s : Situation) (hv : s.eventDay.Valid) :
    ¬ ImpossibleDutyAt (notifyAccountBy fun s => s.eventDay.addDays 5) s :=
  fun ⟨_, hno⟩ => hno ⟨true, s.eventDay⟩ ⟨rfl, Nat.le_refl _, Date.le_addDays hv 5⟩

end BihLaw.Findings.Bih3836CrossCheck
