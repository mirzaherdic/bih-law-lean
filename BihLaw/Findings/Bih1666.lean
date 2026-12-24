import BihLaw.Defeasible

/-!
# BIH-1666 (rejected): paid leave of a federal civil servant or employee: 30 days (Zakon o plaćama i naknadama u organima vlasti čl. 29) vs five working days (Zakon o državnoj službi čl. 48 st. 1, 2) and up to seven (Zakon o namještenicima čl. 50 st. 1)

Examined in MH-1238. The texts.
* Pay law (45/10, 111/12, 20/17) čl. 29, 'Plaćeni dopust': 'Državni službenik i namještenik ima pravo na plaćeni dopust u dužini od
  30 dana u visini svoje neto plaće iz prethodnog mjeseca.' In force 30 July 2010 (čl. 70).
* Zakon o državnoj službi (29/03 … 4/12) čl. 48 st. 1 and 2: the civil servants of čl. 6 st. 1 b) and a) 'imaju pravo … na plaćeno odsustvo
  od pet radnih dana u jednoj kalendarskoj godini'. As enacted, in force 1 July 2003; 4/12 did not touch it.
* Zakon o namještenicima (49/05, 103/21) čl. 50 st. 1: 'Namještenik ima pravo na plaćeno odsustvo do sedam radnih dana u jednoj
  kalendarskoj godini koje se može koristiti pod uvjetima utvrđenim kolektivnim ugovorom.' In force 16 August 2005; 103/21 did
  not touch it.

**Why rejected.** Čl. 29 can be read in two ways, and neither leaves a conflict without a solution.
* *It grants the leave* ('ima pravo na plaćeni dopust u dužini od 30 dana'). Then the three provisions regulate the same leave of the
  same persons in laws of one legal order and rank, and the pay law is the later one: *lex posterior* settles both pairs
  (`settled_servant`, `settled_employee`).
* *It fixes only the pay during a leave other rules grant.* The act supports this: its čl. 14 gives the elected officials a 'naknadu za
  plaćeni dopust u dužini od 30 dana u visini svoje neto plaće', and čl. 51 names čl. 29 among the articles under which the 'naknada
  plaće za vrijeme … plaćenog dopusta' is realised. Then a leave of five or seven days at full net pay honours both
  (`no_collision_if_pay_only`).

**The objection weighed.** Written as one rule for 'civil servant or employee', čl. 29 has the wider circle, and the service laws would
be the special ones; an earlier special law against a later general one is not settled (`unsettled_if_one_rule`). That is not the
reading taken: čl. 29 names each of the two groups and gives the right to each member. It is two rules in one sentence, each with
exactly the persons of the service law beside it, and no general rule that left special ones standing. That čl. 69 ended only the
provisions on pay and allowances of the two laws does not keep čl. 48 and 50 alive against a later contrary rule; it rather
speaks for the second reading.

Modelling choices. Persons in federal bodies (the pay law čl. 2 tač. 4). St. 1 and 2 of čl. 48 differ in the annual leave only, so they
are one rule on paid leave. The leave in working days of one calendar year: 30 days hold at least 20 working days, whether the
30 are calendar or working days. 'Od pet radnih dana' is read as exactly five, the reading that makes the collision strongest.
-/

namespace BihLaw.Findings.Bih1666

open BihLaw

/-- Who asks for paid leave in a federal body. -/
inductive Person where
  | civilServant
  | employee
  deriving DecidableEq, Repr

/-- What the head of the body grants for the calendar year. -/
structure Grant where
  workingDays : Nat
  /-- 'u visini svoje neto plaće iz prethodnog mjeseca' -/
  fullNetPay : Bool
  deriving DecidableEq, Repr

def payLawSrc : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o plaćama i naknadama u organima vlasti Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 45/10, 111/12, 20/17", article := "čl. 29" }

/-- Čl. 29 (quoted above) as the rule for one of the two groups it names. Compliant: the 30 days, at full net pay. -/
def thirtyDays (p : Person) : Norm Person Grant :=
  { source := payLawSrc, enacted := 20100730,
    scope := fun s => s = p,
    deontic := .duty fun _ g => 20 ≤ g.workingDays ∧ g.fullNetPay = true }

/-- Zakon o državnoj službi čl. 48 st. 1 and 2 (quoted above). Condition: a civil servant (of either class of čl. 6 st. 1).
Compliant: five working days. -/
def fiveDays : Norm Person Grant :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o državnoj službi u Federaciji Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 29/03, 23/04, 39/04, 54/04, 67/05, 8/06, 4/12", article := "čl. 48 st. 1, 2" }
    enacted := 20030701
    scope := fun s => s = .civilServant
    deontic := .duty fun _ g => g.workingDays = 5 }

/-- Zakon o namještenicima čl. 50 st. 1 (quoted above). Condition: an employee. Compliant: at most seven working days. -/
def upToSeven : Norm Person Grant :=
  { source :=
      { jurisdiction := .fbih, rank := .law,
        act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 49/05, 103/21", article := "čl. 50 st. 1" }
    enacted := 20050816
    scope := fun s => s = .employee
    deontic := .duty fun _ g => g.workingDays ≤ 7 }

/-- The contents do collide if čl. 29 grants the leave: what removes the defect is the priority. -/
theorem collide_servant : Collide (thirtyDays .civilServant) fiveDays .civilServant :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, by
    intro g ⟨h1, h2⟩
    have h1 : 20 ≤ g.workingDays := h1.1
    have h2 : g.workingDays = 5 := h2
    omega⟩

theorem collide_employee : Collide (thirtyDays .employee) upToSeven .employee :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, by
    intro g ⟨h1, h2⟩
    have h1 : 20 ≤ g.workingDays := h1.1
    have h2 : g.workingDays ≤ 7 := h2
    omega⟩

/-- Čl. 29 prevails over čl. 48 of the civil service law as the later law on the same persons. -/
theorem settled_servant : Settled (thirtyDays .civilServant) fiveDays := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact hp.2.2.2.elim fun _ h => h.2 h.1
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact Jurisdiction.noConfusion h.1
    · exact h
  | express => exact hp.elim (fun h => h) (fun h => h.1)

/-- Čl. 29 prevails over čl. 50 of the law on employees likewise. -/
theorem settled_employee : Settled (thirtyDays .employee) upToSeven := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact hp.2.2.2.elim fun _ h => h.2 h.1
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact Jurisdiction.noConfusion h.1
    · exact h
  | express => exact hp.elim (fun h => h) (fun h => h.1)

/-- **The rejection**, for both pairs. -/
theorem not_genuine : ¬ GenuineConflict (thirtyDays .civilServant) fiveDays ∧
    ¬ GenuineConflict (thirtyDays .employee) upToSeven :=
  ⟨fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled_servant) h,
    fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled_employee) h⟩

/-- Čl. 29 on the second reading: whatever paid leave is granted is paid at the full net pay. -/
def payOnly : Norm Person Grant :=
  { source := payLawSrc, enacted := 20100730,
    scope := fun _ => True,
    deontic := .duty fun _ g => g.fullNetPay = true }

/-- On that reading nothing collides: five working days at full net pay honour all three provisions. -/
theorem no_collision_if_pay_only (s : Person) : ¬ Collide payOnly fiveDays s ∧ ¬ Collide payOnly upToSeven s :=
  ⟨fun h => h.2.2 { workingDays := 5, fullNetPay := true } ⟨rfl, rfl⟩,
    fun h => h.2.2 { workingDays := 5, fullNetPay := true } ⟨rfl, (by decide : 5 ≤ 7)⟩⟩

/-- Čl. 29 written as one rule for both groups, the reading **not** taken. -/
def oneRule : Norm Person Grant :=
  { thirtyDays .civilServant with scope := fun s => s = .civilServant ∨ s = .employee }

/-- The limit of the rejection: with čl. 29 as one rule for a wider circle the rules point opposite ways, and nothing settles the
pair with the civil service law. -/
theorem unsettled_if_one_rule : ¬ Settled fiveDays oneRule ∧ ¬ Settled oneRule fiveDays :=
  unsettled_specialis_posterior
    ⟨rfl, rfl, fun _ h => Or.inl h, .employee, Or.inr rfl, fun h => Person.noConfusion h⟩
    ⟨rfl, rfl, by decide, by decide, by decide⟩

end BihLaw.Findings.Bih1666
