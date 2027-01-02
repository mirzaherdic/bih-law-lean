import BihLaw.Defeasible

/-!
# BIH-4315: from when an unemployed mother in Posavina Canton has the maternity benefit

* FF: FBiH Zakon o materijalnoj podršci porodicama s djecom u Federaciji Bosne i Hercegovine (52/22, 58/24). Čl. 20 st. 1: 'pravo na novčanu pomoć će se
  priznati od dana rođenja djeteta.' St. 2: 'Zahtjev … podnosi se u roku od 60 dana od dana porođaja.' St. 3: after the 60 days 'od prvog dana u mjesecu u kojemu
  je zahtjev podnesen'. St. 4: 'traje dok postoje uslovi za ostvarivanje prava, a najduže 12 mjeseci od dana rođenja djeteta.'
* KP: Županija Posavska, Zakon o zaštiti obitelji s djecom (9/26). Čl. 35 st. 1: 'Nezaposlena majka ima pravo na porodiljnu naknadu u trajanju 12 mjeseci,
  a pravo se ostvaruje od mjeseca podnošenja zahtjeva.' St. 2: the claim 'u roku od 60 dana od dana rođenja djeteta'. St. 3: a later claim counts 'od prvog dana u
  mjesecu u kojem je zahtjev podnesen do navršavanja prve godine djetetovog života'.

**One right**: the cantonal benefit is read as the federal one; reasons in `BihLaw/Findings/Bih4313.lean`. Other reading: `no_collision_if_additional`.

**'Pravo se ostvaruje od mjeseca podnošenja zahtjeva'** is read as the start of the right, not only of the payments: the subject is 'pravo'; the article names no
other start and no arrears; čl. 16 st. 6 keeps payment ('isplaćuje se mjesečno') apart from 'a pravo se ostvaruje od'; st. 3 has the same start for late claims, where
the months before are lost. For the other side: st. 3 says 'priznati', st. 1 'ostvaruje'. Other reading: `no_collision_if_payment_only`.

**The start carries the finding.** The end differs too (`conflict_at_end`), but a longer payment could be a right the canton adds (FF čl. 10 st. 3).
-/

namespace BihLaw.Findings.Bih4315

open BihLaw

/-- An unemployed mother who meets the conditions of both laws (FF čl. 9, 17, 18; KP čl. 32, 33) and claims within 60 days or later. All days are
counted from the birth (day 0). -/
structure Claim where
  /-- The day of the claim. -/
  claimDay : Nat
  /-- The first day of the month of the claim; 0 also where that month is the month of birth. -/
  monthStart : Nat
  /-- The length of the twelve months from the birth, in days. -/
  yearFromBirth : Nat
  /-- The length of the twelve months from `monthStart`, in days. -/
  yearFromMonth : Nat
  /-- A ground ends the right before its full time (FF čl. 21, KP čl. 36, 37). -/
  endsEarly : Bool

/-- The decision on the claim. -/
structure Decision where
  /-- First day for which the right is recognised. -/
  start : Nat
  /-- First day for which it is no longer recognised. -/
  stop : Nat
  /-- First day of the month in which payment begins. -/
  firstPayment : Nat
  /-- The month-of-claim start is given to a further cantonal right, beside the federal one. -/
  additionalStart : Nat

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o materijalnoj podršci porodicama s djecom u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 52/22, 58/24", article := article }

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o zaštiti obitelji s djecom"
    gazette := "Narodne novine Županije Posavske 9/26", article := article }

/-- FF čl. 20 st. 1, 2 (quoted above). Condition: the claim came within 60 days (st. 3 governs the others). Compliant: recognised from the birth. -/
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

/-- KP čl. 35 st. 1, 2 (quoted above). Condition: the claim came within 60 days (st. 3 governs the others). Compliant: recognised from the month of the
claim and, if nothing ends it early, for twelve months. In the month of birth the right cannot start before the birth. -/
def fromMonthOfClaim : Norm Claim Decision :=
  { source := cantonal "čl. 35 st. 1, 2"
    enacted := 20260723
    scope := fun s => s.claimDay ≤ 60
    deontic := .duty fun s d => d.start = s.monthStart ∧ (s.endsEarly = false → d.stop = s.monthStart + s.yearFromMonth) }

/-- A child born on 20 January 2027, a claim on 10 March 2027 (day 49). 1 March is day 40; twelve months from the birth are 365 days, from 1 March 2027
to 1 March 2028 366. -/
def witness : Claim := { claimDay := 49, monthStart := 40, yearFromBirth := 365, yearFromMonth := 366, endsEarly := false }

/-- The claim is in time under both laws. The federal law has the right recognised from 20 January, the cantonal law from March. -/
theorem conflict : GenuineConflict fromBirth fromMonthOfClaim := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl (show 49 ≤ 60 by decide), Norm.applies_of_no_exceptions rfl (show 49 ≤ 60 by decide), ?_⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  intro d ⟨h0, h1, _⟩
  have h0 : d.start = 0 := h0
  have h1 : d.start = 40 := h1
  omega

/-- Every claim in time but after the month of birth collides, not only the witness. -/
theorem collide_in_later_month (s : Claim) (ht : s.claimDay ≤ 60) (hm : 0 < s.monthStart) : Collide fromBirth fromMonthOfClaim s := by
  refine ⟨Norm.applies_of_no_exceptions rfl ht, Norm.applies_of_no_exceptions rfl ht, ?_⟩
  intro d ⟨h0, h1, _⟩
  have h0 : d.start = 0 := h0
  have h1 : d.start = s.monthStart := h1
  omega

/-- The end differs too: 20 January 2028 at the latest, against the end of February 2028. -/
theorem conflict_at_end : GenuineConflict atMostAYear fromMonthOfClaim := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl (show 49 ≤ 60 by decide), ?_⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  intro d ⟨h0, _, h1⟩
  have h0 : d.stop ≤ 365 := h0
  have h1 : d.stop = 40 + 366 := h1 rfl
  omega

/-! ## Other readings and controls -/

/-- A claim in the month of birth: both laws start at the birth. -/
theorem no_collision_in_month_of_birth (s : Claim) (h : s.monthStart = 0) : ¬ Collide fromBirth fromMonthOfClaim s :=
  fun ⟨_, _, hc⟩ => hc { start := 0, stop := s.monthStart + s.yearFromMonth, firstPayment := 0, additionalStart := 0 } ⟨rfl, h.symm, fun _ => rfl⟩

/-- KP čl. 35 st. 1 read as the start of the payments only, the earlier months being paid in arrears. -/
def paymentFromMonthOfClaim : Norm Claim Decision :=
  { fromMonthOfClaim with deontic := .duty fun s d => d.firstPayment = s.monthStart }

/-- On that reading the start of the right is free and nothing collides. -/
theorem no_collision_if_payment_only (s : Claim) : ¬ Collide fromBirth paymentFromMonthOfClaim s :=
  fun ⟨_, _, hc⟩ => hc { start := 0, stop := 0, firstPayment := s.monthStart, additionalStart := 0 } ⟨rfl, rfl⟩

/-- KP čl. 35 st. 1 read as governing a further right of the canton beside the federal benefit. -/
def additionalFromMonthOfClaim : Norm Claim Decision :=
  { fromMonthOfClaim with deontic := .duty fun s d => d.additionalStart = s.monthStart }

theorem no_collision_if_additional (s : Claim) : ¬ Collide fromBirth additionalFromMonthOfClaim s :=
  fun ⟨_, _, hc⟩ => hc { start := 0, stop := 0, firstPayment := 0, additionalStart := s.monthStart } ⟨rfl, rfl⟩

end BihLaw.Findings.Bih4315
