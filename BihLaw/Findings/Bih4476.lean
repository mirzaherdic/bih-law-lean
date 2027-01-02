import BihLaw.Defeasible

/-!
# BIH-4476: from when an unemployed mother in Zapadnohercegovački kanton has the support

* FF: FBiH Zakon o materijalnoj podršci porodicama s djecom u Federaciji Bosne i Hercegovine (52/22, 58/24). Čl. 20 st. 1: 'pravo na novčanu pomoć će se
  priznati od dana rođenja djeteta.' St. 2: 'Zahtjev … podnosi se u roku od 60 dana od dana porođaja.' St. 3: after the 60 days 'od prvog dana u mjesecu u kojemu
  je zahtjev podnesen'. St. 4: 'traje dok postoje uslovi za ostvarivanje prava, a najduže 12 mjeseci od dana rođenja djeteta.'
* ZZ: Županija Zapadnohercegovačka, Zakon o zaštiti obitelji s djecom (22/22, 14/23, 2/25). Čl. 30 st. 1: 'pripada novčana potpora u trajanju od 12 mjeseci'. St. 2: 'Pravo na isplatu
  novčane potpore iz stavka (1) ovoga članka teče od prvoga u tekućem mjesecu u kojem je podnesen zahtjev.' St. 3: the claim 'u roku od 60 dana od dana poroda'.

**One right**: the cantonal support is read as the federal aid; reasons in `BihLaw/Findings/Bih4475.lean`. Other reading: `no_collision_if_additional`.

**'Pravo na isplatu … teče od'** is read as the first day for which she is paid, not as the day the payments begin. ZZ uses the same words for the compensation of employed mothers, 'teče od dana otvaranja
porodiljnog dopusta' (čl. 26 st. 1), which is the first day she is compensated for; the manner of payment has a rule of its own ('isplaćuju se u mjesečnim iznosima i to unatrag', čl. 46 st. 5); and the
instruction (24/22 čl. 21) repeats st. 2 under the title 'početak ostvarivanja prava'. No provision pays the months before the claim. For the other side: the words are 'pravo na isplatu', not 'pravo'.
Other reading: `no_collision_if_payment_only`.

**The start carries the finding.** The end may differ too (`conflict_at_end`), but a longer payment could be a right the canton adds (FF čl. 10 st. 3).

**Priority.** Two legal orders and no clause by which either gives way: ZZ čl. 1 st. 2 sends to the federal law only for what ZZ does not regulate.
-/

namespace BihLaw.Findings.Bih4476

open BihLaw

/-- A mother without employment since before the birth, who meets the conditions of both laws (FF čl. 9, 17, 18; ZZ čl. 4, 30 st. 4 to 6). All days are counted from the birth (day 0). -/
structure Claim where
  /-- The day of the claim. -/
  claimDay : Nat
  /-- The first day of the month of the claim; 0 also where that month is the month of birth, since nothing is due for the days before the birth. -/
  monthStart : Nat
  /-- The length of the twelve months from the birth, in days. -/
  yearFromBirth : Nat
  /-- The length of the twelve months from `monthStart`, in days. -/
  yearFromMonth : Nat
  /-- A ground ends the right before its full time (FF čl. 21; ZZ čl. 30 st. 7, 32; instruction čl. 18). -/
  endsEarly : Bool

/-- The decision on the claim. -/
structure Decision where
  /-- First day for which she is given the aid. -/
  start : Nat
  /-- First day for which she no longer is. -/
  stop : Nat
  /-- First day of the month in which the payments begin. -/
  firstPayment : Nat
  /-- First day of a further cantonal right, beside the federal one. -/
  additionalStart : Nat

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o materijalnoj podršci porodicama s djecom u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 52/22, 58/24", article := article }

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o zaštiti obitelji s djecom"
    gazette := "Narodne novine Županije Zapadnohercegovačke 22/22, 14/23, 2/25", article := article }

/-- FF čl. 20 st. 1, 2 (quoted above). Condition: the claim came within 60 days (st. 3 governs the others). Compliant: given from the birth. -/
def fromBirth : Norm Claim Decision :=
  { source := federal "čl. 20 st. 1, 2"
    enacted := 20220709
    scope := fun s => s.claimDay ≤ 60
    deontic := .duty fun _ d => d.start = 0 }

/-- FF čl. 20 st. 4 (quoted above): never beyond twelve months from the birth. -/
def atMostAYear : Norm Claim Decision :=
  { source := federal "čl. 20 st. 4"
    enacted := 20220709
    scope := fun _ => True
    deontic := .duty fun s d => d.stop ≤ s.yearFromBirth }

/-- ZZ čl. 30 st. 1 to 3 (quoted above). Condition: the claim came within 60 days (st. 3). Compliant: given from the first of the month of the claim and, if nothing ends it early, for twelve months. -/
def fromMonthOfClaim : Norm Claim Decision :=
  { source := cantonal "čl. 30 st. 1, 2, 3"
    enacted := 20220810
    scope := fun s => s.claimDay ≤ 60
    deontic := .duty fun s d => d.start = s.monthStart ∧ (s.endsEarly = false → d.stop = s.monthStart + s.yearFromMonth) }

/-- A child born on 10 March 2026, a claim on 5 May 2026 (day 56). 1 May is day 52; twelve months from either day are 365 days. -/
def witness : Claim := { claimDay := 56, monthStart := 52, yearFromBirth := 365, yearFromMonth := 365, endsEarly := false }

/-- The claim is in time under both laws. The federal law gives the aid from 10 March, the cantonal law from 1 May. -/
theorem conflict : GenuineConflict fromBirth fromMonthOfClaim := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl (show 56 ≤ 60 by decide), Norm.applies_of_no_exceptions rfl (show 56 ≤ 60 by decide), ?_⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  intro d ⟨h0, h1, _⟩
  have h0 : d.start = 0 := h0
  have h1 : d.start = 52 := h1
  omega

/-- Every claim in time but after the month of birth collides, not only the witness. -/
theorem collide_in_later_month (s : Claim) (ht : s.claimDay ≤ 60) (hm : 0 < s.monthStart) : Collide fromBirth fromMonthOfClaim s := by
  refine ⟨Norm.applies_of_no_exceptions rfl ht, Norm.applies_of_no_exceptions rfl ht, ?_⟩
  intro d ⟨h0, h1, _⟩
  have h0 : d.start = 0 := h0
  have h1 : d.start = s.monthStart := h1
  omega

/-- The end differs too: 10 March 2027 at the latest, against the end of April 2027. -/
theorem conflict_at_end : GenuineConflict atMostAYear fromMonthOfClaim := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl (show 56 ≤ 60 by decide), ?_⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  intro d ⟨h0, _, h1⟩
  have h0 : d.stop ≤ 365 := h0
  have h1 : d.stop = 52 + 365 := h1 rfl
  omega

/-! ## Other readings and controls -/

/-- A claim in the month of birth: both laws give the aid from the birth. -/
theorem no_collision_in_month_of_birth (s : Claim) (h : s.monthStart = 0) : ¬ Collide fromBirth fromMonthOfClaim s :=
  fun ⟨_, _, hc⟩ => hc { start := 0, stop := s.monthStart + s.yearFromMonth, firstPayment := 0, additionalStart := 0 } ⟨rfl, h.symm, fun _ => rfl⟩

/-- ZZ čl. 30 st. 2 read as the start of the payments only, the earlier months being paid in arrears. -/
def paymentFromMonthOfClaim : Norm Claim Decision :=
  { fromMonthOfClaim with deontic := .duty fun s d => d.firstPayment = s.monthStart }

/-- On that reading the start of the right is free and nothing collides. -/
theorem no_collision_if_payment_only (s : Claim) : ¬ Collide fromBirth paymentFromMonthOfClaim s :=
  fun ⟨_, _, hc⟩ => hc { start := 0, stop := 0, firstPayment := s.monthStart, additionalStart := 0 } ⟨rfl, rfl⟩

/-- ZZ čl. 30 st. 2 read as governing a further right of the canton beside the federal aid. -/
def additionalFromMonthOfClaim : Norm Claim Decision :=
  { fromMonthOfClaim with deontic := .duty fun s d => d.additionalStart = s.monthStart }

theorem no_collision_if_additional (s : Claim) : ¬ Collide fromBirth additionalFromMonthOfClaim s :=
  fun ⟨_, _, hc⟩ => hc { start := 0, stop := 0, firstPayment := 0, additionalStart := s.monthStart } ⟨rfl, rfl⟩

end BihLaw.Findings.Bih4476
