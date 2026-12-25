import BihLaw.Defects

/-!
# BIH-1999: notice of late payment of indirect debt at least 30 days before the due date, where the inability arises later (FBiH Zakon o dugu čl. 31 st. 2)

Formalized in MH-1440.

Zakon o dugu, zaduživanju i garancijama u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 45/25), čl. 31:
* st. 2: 'U slučaju kada je izvjesno da dužnik neće biti u mogućnosti na dan dospijeća u potpunosti platiti svoje obaveze po osnovu indirektnog
  duga Federacije, dužan je obavijestiti Federalno ministarstvo finansija o mogućnosti takvog kašnjenja najkasnije 30 dana prije roka dospijeća
  duga.'
* st. 3: 'Obavijest iz stava (2) ovog člana mora sadržavati obrazloženje eventualnog kašnjenja i rok izmirenja tih obaveza.'
* čl. 89 st. 5 fines the debtor 'ako ne postupi u skladu sa članom 31. st. (2), (3) i (4) Zakona'.

**What makes compliance impossible.** The last day is 30 days before the due date (st. 2). The notice must explain the delay (st. 3), so it
cannot precede the event that will cause the delay. Where that event happens in the last 30 days, no day is left. A debtor who could foresee the
delay earlier could give notice of its possibility in time, and is not a witness (`foreseeable_met`).

**The reading** (`Reading`). `.asWritten`: the duty holds whenever the inability is certain before the due date. `.certainInTime`: it holds only
where the inability is certain while the 30 days can still be kept. On the second there is no defect (`certainInTime_meetable`). The first is
taken because st. 2 has no such condition and the second leaves a debtor whose inability comes late with no duty to notify at all (the same
choice as in BIH-0143). The second is the more sensible rule, so the finding depends on the reading.
-/

namespace BihLaw.Findings.Bih1999

/-- An instalment of a debt and what happens to the debtor. Days are counted on one calendar. -/
structure Instalment where
  /-- 'indirektni dug Federacije' (čl. 2 tač. 18) -/
  indirectDebt : Bool
  /-- The due date. -/
  due : Nat
  /-- The day of the event that causes the inability (say, the account is blocked). -/
  causeArises : Nat
  /-- The day from which it is certain that the debtor cannot pay in full on the due date. -/
  certainFrom : Nat
  /-- Nothing is certain before its cause. -/
  ordered : causeArises ≤ certainFrom

inductive Reading where
  | asWritten
  | certainInTime
  deriving Repr, DecidableEq

/-- Čl. 31 st. 2 with st. 3 (quoted above).

Conditions encoded: indirect debt of the Federation; the inability to pay in full is certain before the due date; on `.certainInTime` also at least
30 days before it. Conduct: the day of the notice. Compliant: not before the cause the notice has to explain (st. 3) and at the latest 30 days
before the due date (st. 2). -/
def notify (r : Reading) : Norm Instalment Nat :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o dugu, zaduživanju i garancijama u Federaciji Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 45/25", article := "čl. 31 st. 2" }
    enacted := 20250626
    scope := fun i => i.indirectDebt = true ∧ i.certainFrom < i.due ∧ (r = .certainInTime → i.certainFrom + 30 ≤ i.due)
    deontic := .duty fun i day => i.causeArises ≤ day ∧ day + 30 ≤ i.due }

/-- Whenever the cause arises in the last 30 days, no day of notice complies. -/
theorem impossibleAt (i : Instalment) (hs : (notify .asWritten).scope i) (h : i.due < i.causeArises + 30) :
    ImpossibleDutyAt (notify .asWritten) i :=
  ⟨Norm.applies_of_no_exceptions rfl hs, fun day hc => by
    have h1 : i.causeArises ≤ day := hc.1
    have h2 : day + 30 ≤ i.due := hc.2
    omega⟩

/-- The instalment is due on day 100; on day 90 the enterprise's account is blocked and it is certain that it cannot pay. -/
def witness : Instalment := { indirectDebt := true, due := 100, causeArises := 90, certainFrom := 90, ordered := Nat.le_refl _ }

/-- A public enterprise's account is blocked ten days before an instalment is due. The notice was due by day 70, twenty days before there was
anything to give notice of. -/
theorem defect : ImpossibleDuty (notify .asWritten) :=
  ⟨witness, impossibleAt witness ⟨rfl, by decide, fun e => Reading.noConfusion e⟩ (by decide)⟩

/-- Control: on the other reading the duty can always be met. -/
theorem certainInTime_meetable : ¬ ImpossibleDuty (notify .certainInTime) :=
  not_impossibleDuty_of_meetable (n := notify .certainInTime) rfl fun i h =>
    ⟨i.certainFrom, i.ordered, h.1.2.2 rfl⟩

/-- Control: where the cause was there in time, a notice of the possible delay meets the duty even if certainty comes later. -/
theorem foreseeable_met (i : Instalment) (h : i.causeArises + 30 ≤ i.due) : ¬ ImpossibleDutyAt (notify .asWritten) i :=
  fun hi => hi.2 i.causeArises ⟨Nat.le_refl _, h⟩

end BihLaw.Findings.Bih1999
