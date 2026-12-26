import BihLaw.Defects

/-!
# BIH-1999, cross-check (MH-1777)

Made from the claim and the articles in `corpus/`, before the first formalization was opened.

A debtor of the Federation's indirect debt who will certainly not pay in full on the due date must notify the Federal
Ministry of Finance at least 30 days before that date and explain the delay. Where the cause of the inability arises
within the last 30 days, no notice can do both.
-/

namespace BihLaw.Findings.Bih1999CrossCheck

/-- The debtor in whose name the Federation borrowed. -/
inductive Debtor where
  | cantonCityOrMunicipality
  | extraBudgetaryUser
  | publicEnterprise
  /-- a bank, microcredit company or company (čl. 89 st. 5) -/
  | otherCompany
  deriving DecidableEq

/-- An amount falling due, days counted on one calendar. -/
structure Situation where
  debtor : Debtor
  /-- the debt is 'indirektni dug Federacije': made in the debtor's name and for its account, serviced by the debtor
  towards the Federation (čl. 2 tač. 18, čl. 31 st. 1) -/
  indirectDebt : Bool
  /-- the day the amount falls due ('dan dospijeća') -/
  dueDay : Nat
  /-- the debtor will not be able to pay in full on the due date -/
  unableOnDueDay : Bool
  /-- the day the event that causes the inability happens; until then there is no inability to foresee -/
  causeDay : Nat
  /-- the day from which the inability is certain ('izvjesno') -/
  certainDay : Nat
  /-- nothing is certain before its cause -/
  certain_after_cause : causeDay ≤ certainDay

/-- What the debtor sends the Ministry. -/
structure Notice where
  sent : Bool
  day : Nat
  /-- contains 'obrazloženje eventualnog kašnjenja' -/
  explainsDelay : Bool
  /-- contains 'rok izmirenja tih obaveza' -/
  givesSettlementDate : Bool

def lawSource (article : String) : Source where
  jurisdiction := .fbih
  rank := .law
  act := "Zakon o dugu, zaduživanju i garancijama u Federaciji Bosne i Hercegovine"
  gazette := "Službene novine Federacije BiH 45/25"
  article := article

/-- What can be done: a notice explains the delay only once what causes it has happened. A notice sent earlier, on the
chance that something may happen, has nothing to explain. This is the only fact here that no article states. -/
def Possible (s : Situation) (c : Notice) : Prop :=
  c.explainsDelay = true → s.causeDay ≤ c.day

/-- What čl. 31 st. 2 and 3 ask: a notice, 'najkasnije 30 dana prije roka dospijeća duga' (st. 2), and 'Obavijest iz
stava (2) ovog člana mora sadržavati obrazloženje eventualnog kašnjenja i rok izmirenja tih obaveza' (st. 3). -/
def Asked (s : Situation) (c : Notice) : Prop :=
  c.sent = true ∧ c.day + 30 ≤ s.dueDay ∧ c.explainsDelay = true ∧ c.givesSettlementDate = true

/-- Čl. 31 st. 2: 'U slučaju kada je izvjesno da dužnik neće biti u mogućnosti na dan dospijeća u potpunosti platiti
svoje obaveze po osnovu indirektnog duga Federacije, dužan je obavijestiti Federalno ministarstvo finansija o mogućnosti
takvog kašnjenja najkasnije 30 dana prije roka dospijeća duga.'

The condition is that the inability is certain, on some day up to the due date; the paragraph does not say that it must
be certain 30 days before. No article excepts a later cause: st. 4 (rescheduling on request) leaves the notice as it is,
and čl. 89 st. 5 fines the debtor 'ako ne postupi u skladu sa članom 31. st. (2), (3) i (4)' without an exception. -/
def notifyInTime : Norm Situation Notice where
  source := lawSource "čl. 31 st. 2, st. 3"
  enacted := 20250626
  scope s := s.indirectDebt = true ∧ s.unableOnDueDay = true ∧ s.certainDay ≤ s.dueDay
  deontic := .duty fun s c => Asked s c ∧ Possible s c

/-- In every case with a cause in the last 30 days no notice complies. -/
theorem impossible_of_late_cause (s : Situation) (h : s.dueDay < s.causeDay + 30) (c : Notice) :
    ¬ (Asked s c ∧ Possible s c) := by
  intro ⟨⟨_, hday, hex, _⟩, hp⟩
  have := hp hex
  omega

/-- An instalment due on day 100; the enterprise's account is blocked on day 90, and only then is it certain that it
will not pay. -/
def blockedAccount : Situation where
  debtor := .publicEnterprise
  indirectDebt := true
  dueDay := 100
  unableOnDueDay := true
  causeDay := 90
  certainDay := 90
  certain_after_cause := Nat.le_refl _

/-- A public enterprise's account is blocked 10 days before the instalment is due (`blockedAccount`). From that day it is
certain that it will not pay, so čl. 31 st. 2 obliges it to notify; the last day for the notice passed 20 days before,
when there was no delay to explain. -/
theorem defect : ImpossibleDuty notifyInTime :=
  (impossibleDuty_iff rfl).2 ⟨blockedAccount,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩,
    impossible_of_late_cause blockedAccount (by decide)⟩

/-- Control: where the cause is there 30 days before the due date, a notice on that day complies. -/
theorem meetable_of_early_cause (s : Situation) (h : s.causeDay + 30 ≤ s.dueDay) :
    ∃ c, Asked s c ∧ Possible s c :=
  ⟨⟨true, s.causeDay, true, true⟩, ⟨rfl, h, rfl, rfl⟩, fun _ => Nat.le_refl _⟩

/-- The same duty limited to an inability certain at least 30 days before the due date: what the paragraph would have to
say, or be read to say, for the duty to be possible. -/
def notifyIfCertainInTime : Norm Situation Notice :=
  { notifyInTime with scope := fun s => notifyInTime.scope s ∧ s.certainDay + 30 ≤ s.dueDay }

/-- Control: so limited, the duty can always be met. -/
theorem repaired_not_impossible : ¬ ImpossibleDuty notifyIfCertainInTime :=
  not_impossibleDuty_of_meetable rfl fun s h =>
    meetable_of_early_cause s (Nat.le_trans (Nat.add_le_add_right s.certain_after_cause 30) h.1.2)

end BihLaw.Findings.Bih1999CrossCheck
