import BihLaw.Patterns.Numeric

/-!
# BIH-2978: return of a pension of a holder of a war honour gained with false data: at most the last three years (FBiH honours law čl. 17 st. 5 with čl. 56 of the veterans' law) vs the sum received (FBiH pension law čl. 134 st. 1)

Formalized in MH-3083. All three laws are consolidated by the project; paragraphs of the honours law and the veterans' law are cited by position.

* Zakon o posebnim pravima dobitnika ratnih priznanja i odlikovanja … čl. 17 st. 5 (70/05, in force 23. 12. 2005, never amended): 'Lice kome je, prema ovom Zakonu, isplaćeno novčano primanje na koje nije imalo pravo, dužno je vratiti
  primljeni iznos pod uvjetima iz člana 56. Zakona o pravima branilaca i članova njihovih porodica.'
* Zakon o pravima branilaca … čl. 56: st. 1, the grounds (false data the person knew or had to know were false; a change not reported; more than the decision gave); st. 3: 'dužno je da vrati novčano primanje najviše u iznosu primljenom za
  posljednje tri godine, računajući od posljednje isplate na koju nije imalo pravo'.
* Zakon o penzijskom i invalidskom osiguranju čl. 134 st. 1 (13/18, in force 1. 3. 2018): 'Lice kome je na teret nosioca osiguranja izvršena isplata, na koju nije imalo pravo po zakonu, obavezno je da vrati nosiocu osiguranja primljeni
  iznos.' St. 2: the institute's decision names 'visinu preplaćenog iznosa'.

**Modelling.**
* Conduct: the sum the institute's decision orders to be returned, in KM. A beneficiary may always pay back more than the law asks; the decision cannot name two sums.
* Limitation: both claims are taken as not time-barred (veterans' law čl. 56 st. 2; pension law čl. 136, five years after the year in which the institute learned of the payment). Neither shortens the sum in the witness.
* 'Na teret nosioca osiguranja': the means for these pensions come from the budget (honours law čl. 13 st. 2), but the budget gives them to the institute 'za pokriće obaveza' (pension law čl. 129 st. 1 tač. a), so the payment is the institute's.

**The readings.** No clause decides between them, so the finding stays a candidate.
* *Taken* (`conflict`): a pension of čl. 13 is a 'novčano primanje prema ovom Zakonu' (čl. 3 st. 1 item 15 and čl. 13 give it, čl. 17 st. 2 names it with the supplement), and čl. 17 st. 5 is compared for it. The rule is special and earlier, čl. 134
  general and later.
* *Compared as written*, with the supplement, the conditions cross and the pension law of 2018 prevails (`settled_compared_whole`).
* *If the words mean the supplement only*, nothing collides (`no_collision_if_supplement_only`).
* *If 'na način propisan' in čl. 13 st. 1 also covers the return*, nothing collides (`no_collision_if_reference_covers_return`). Against it: čl. 13 speaks of how the right is gained ('stiče pravo'), and for the return čl. 17 st. 5 names another law.
-/

namespace BihLaw.Findings.Bih2978

open BihLaw BihLaw.Patterns

inductive Benefit where
  /-- pension of a holder of a war honour (honours law čl. 13) -/
  | honourPension
  /-- any other payment of the pension institute -/
  | otherPension
  /-- the monthly supplement (honours law čl. 5, 6), paid from the budget -/
  | supplement
  deriving DecidableEq, Repr

/-- Payments to which the person had no right; no claim for their return is time-barred. -/
structure Overpaid where
  benefit : Benefit
  /-- one of the grounds of čl. 56 st. 1 of the veterans' law -/
  ground : Bool
  /-- all that was received without a right, in KM -/
  received : Nat
  /-- what of it was received in the three years before the last such payment -/
  lastThreeYears : Nat
  deriving Repr

def honoursSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o posebnim pravima dobitnika ratnih priznanja i odlikovanja i članova njihovih porodica"
    gazette := "Službene novine Federacije BiH 70/05, 61/06, 9/10, 90/17, 29/22, 60/24, 6/26", article }

def pensionSrc : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o penzijskom i invalidskom osiguranju"
    gazette := "Službene novine Federacije BiH 13/18, 90/21, 19/22, 47/24, 19/25, 6/26", article := "čl. 134 st. 1" }

/-- Honours law čl. 17 st. 5 with čl. 56 st. 1 and 3 of the veterans' law, for the benefits in `covers`. Conditions encoded: a cash benefit paid under the honours law without a right; a ground of čl. 56 st. 1. Compliant: the sum received, at most
that of the last three years. -/
def capped (covers : Benefit → Prop) : Norm Overpaid Nat :=
  { source := honoursSrc "čl. 17 st. 5", enacted := 20051223
    scope := fun s => covers s.benefit ∧ s.ground = true
    deontic := .duty fun s c => c = min s.received s.lastThreeYears }

/-- The pension of čl. 13 by itself. -/
def pensionOnly : Benefit → Prop := fun b => b = .honourPension

/-- Every cash benefit of the honours law. -/
def asWritten : Benefit → Prop := fun b => b = .honourPension ∨ b = .supplement

/-- The supplement only. -/
def supplementOnly : Benefit → Prop := fun b => b = .supplement

/-- Pension law čl. 134 st. 1. Conditions encoded: a payment at the institute's charge, without a right. Compliant: the sum received. -/
def fullReturn : Norm Overpaid Nat :=
  { source := pensionSrc, enacted := 20180301
    scope := fun s => s.benefit = .honourPension ∨ s.benefit = .otherPension
    deontic := .duty fun s c => c = s.received }

/-- Five years of a pension of 1.000 KM a month (an invented sum), gained with a false record of service: 60.000 KM, of which 36.000 KM in the last three years. -/
def witness : Overpaid := { benefit := .honourPension, ground := true, received := 60000, lastThreeYears := 36000 }

/-- An ordinary pension paid without a right. -/
def ordinary : Overpaid := { witness with benefit := .otherPension }

/-- A supplement paid without a right. -/
def supplementPaid : Overpaid := { witness with benefit := .supplement }

theorem clash (covers : Benefit → Prop) : Deontic.Clash (capped covers).deontic fullReturn.deontic witness := by
  intro c ⟨h1, h2⟩
  exact absurd (h1.symm.trans h2) (by decide)

theorem posterior (covers : Benefit → Prop) : PrevailsBy .posterior fullReturn (capped covers) :=
  ⟨rfl, rfl, (by decide : pensionSrc.act ≠ (honoursSrc "čl. 17 st. 5").act), (by decide : 0 < 20051223), (by decide : 20051223 < 20180301)⟩

/-- **The conflict.** A holder gained the pension of čl. 13 with a record of service they knew to be false, and drew it for five years. The pension is a benefit under the honours law gained on false data (čl. 17 st. 5, 56 st. 1 item 1), so 36.000 KM
are to be returned; it was paid by the institute without a right (čl. 134), so 60.000 KM are. The special rule is the earlier one. -/
theorem conflict : GenuineConflict (capped pensionOnly) fullReturn := by
  have hs : PrevailsBy .specialis (capped pensionOnly) fullReturn :=
    ⟨rfl, rfl, fun _ h => Or.inl h.1, ordinary, Or.inr rfl, fun h => Benefit.noConfusion h.1⟩
  have hu := unsettled_specialis_posterior hs (posterior pensionOnly)
  exact ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl (Or.inl rfl), clash pensionOnly⟩, hu.1, hu.2⟩

/-- Control: čl. 17 st. 5 compared as written, with the supplement. The conditions cross and the later pension law prevails. -/
theorem settled_compared_whole : Settled fullReturn (capped asWritten) := by
  refine ⟨⟨.posterior, rfl, posterior asWritten⟩, fun β h => ?_⟩
  cases β with
  | specialis =>
    exact not_moreSpecific_of (a := capped asWritten) (b := fullReturn) (t := supplementPaid) ⟨Or.inr rfl, rfl⟩
      (fun h => h.elim (fun h => Benefit.noConfusion h) (fun h => Benefit.noConfusion h)) h.2.2
  | posterior => exact absurd h.2.2.2.2 (by decide)
  | express => exact h.elim id (fun h => h.1)
  | superior =>
    rcases h.1 with h | h | h
    · exact Rank.above_ne h.2 rfl
    · exact Rank.noConfusion h.2.1
    · exact h

/-- Control: if 'novčano primanje' meant the supplement only, no payment would fall under both rules. -/
theorem no_collision_if_supplement_only (s : Overpaid) : ¬ Collide (capped supplementOnly) fullReturn s := by
  intro h
  have h1 : s.benefit = .supplement := h.1.1.1
  rcases h.2.1.1 with h2 | h2 <;> exact Benefit.noConfusion (h1.symm.trans h2)

/-- Honours law čl. 13 st. 1, 'na način propisan Zakonom o penzijskom i invalidskom osiguranju', read as covering the return too. -/
def reference : Exception Overpaid :=
  { source := honoursSrc "čl. 13 st. 1", holds := fun s => s.benefit = .honourPension }

/-- Control: on that reading the pension law alone governs the return. -/
theorem no_collision_if_reference_covers_return (s : Overpaid) :
    ¬ Collide { capped pensionOnly with exceptions := [reference] } fullReturn s :=
  fun h => not_collide_of_defeated_left ⟨reference, List.mem_singleton.2 rfl, h.1.1.1⟩ h

/-- Control: payments that all fall in the last three years are returned in full under both laws. -/
theorem no_collision_within_three_years (covers : Benefit → Prop) (s : Overpaid) (h : s.received ≤ s.lastThreeYears) :
    ¬ Collide (capped covers) fullReturn s :=
  fun hc => hc.2.2 s.received ⟨(Nat.min_eq_left h).symm, rfl⟩

end BihLaw.Findings.Bih2978
