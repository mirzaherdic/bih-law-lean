import BihLaw.Defeasible

/-!
# BIH-2586: care allowance of a beneficiary in custody at the canton's cost

Examined in MH-3067; rejected. FBiH Zakon o jedinstvenim načelima i okviru materijalne podrške licima sa invaliditetom (13/25, with 36/26):

* čl. 20 st. 2: 'Pravo na dodatak za njegu i pomoć od drugog lica ne može ostvariti lice sa invaliditetom smješteno u ustanovu socijalne zaštite ili u
  drugu javnu ustanovu zatvorskog tipa, ukoliko troškovi smještaja u cjelosti padaju na teret općinskog, odnosno kantonalnog budžeta.' The words on the
  prison-type institution are from 36/26 čl. 5.
* čl. 23 st. 2: 'Ako se korisnik novčanih naknada za priznata prava nalazi u pritvoru, članovima porodice koje korisnik izdržava za vrijeme trajanja
  pritvora, isplaćuje se polovina tih primanja.'
* Zakon o izvršenju krivičnih sankcija u FBiH (44/98 …) čl. 236 st. 1 to 3: the canton bears the costs of prison for a misdemeanour and of custody.

**The reading.** 'Smješteno u … ustanovu zatvorskog tipa' means placed there by a judgment, to serve a sentence; custody has its own rule in čl. 23 st. 2.
Then no person falls under both (`not_genuine`). Grounds:
* the law says how the placement is proved: 'kopija presude iz koje je vidljivo da je lice smješteno u ustanovu zatvorskog tipa' (čl. 31 st. 4 g). 36/26
  čl. 8 wrote that item together with the bar. A person in custody has no judgment, only a court's ruling ('po rješenju nadležnog suda', law on criminal
  sanctions čl. 236 st. 2);
* the law calls custody 'pritvor' where it means it, and 36/26 left čl. 23 st. 2 as it was;
* the bar keeps cases in prison: a sentence for a misdemeanour, which the canton pays (the same čl. 236 st. 1 and 3).
This is an inference, no clause.

**The other readings.** If custody counted as such a placement, nothing would collide either as long as 'tih primanja' are the benefits still due
(`not_genuine_if_half_of_what_is_due`). Only if custody counts *and* the half is taken of every benefit once recognised, the allowance included, do the
conditions cross within one act and the conflict is genuine (`conflict_if_custody_is_placement`).
-/

namespace BihLaw.Findings.Bih2586

/-- Where the beneficiary is. Custody interrupts a sentence (law on criminal sanctions čl. 57), so one person is in one place. -/
inductive Place where
  | atHome
  /-- a home of social protection -/
  | socialInstitution
  /-- prison, by a judgment -/
  | prison
  /-- custody ('pritvor'), by a court's ruling -/
  | custody
  deriving DecidableEq

/-- A beneficiary with the care allowance and perhaps other benefits of the law. -/
structure Beneficiary where
  place : Place
  /-- the costs of the placement fall wholly on the municipal or cantonal budget -/
  localBudgetPaysAll : Bool
  /-- maintains members of the family -/
  maintainsFamily : Bool
  /-- the month's care allowance, in fening -/
  allowance : Nat
  /-- the month's other benefits, in fening -/
  other : Nat

/-- What is paid for the month, to whomever, in fening. -/
structure Payment where
  allowance : Nat
  other : Nat

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o jedinstvenim načelima i okviru materijalne podrške licima sa invaliditetom u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 13/25, 36/26", article := article }

/-- The reading taken: a home, or a prison by a judgment. -/
def ByJudgment (p : Place) : Prop := p = .socialInstitution ∨ p = .prison

/-- The reading not taken: custody too. -/
def AlsoCustody (p : Place) : Prop := p = .socialInstitution ∨ p = .prison ∨ p = .custody

/-- Čl. 20 st. 2 (quoted above), for a given meaning of 'smješteno u ustanovu'. Conditions: such a placement, wholly at the cost of the municipality or the
canton. Compliant: no care allowance is paid. -/
def barred (placed : Place → Prop) : Norm Beneficiary Payment :=
  { source := src "čl. 20 st. 2"
    enacted := 20250301
    scope := fun b => placed b.place ∧ b.localBudgetPaysAll = true
    deontic := .duty fun _ p => p.allowance = 0 }

/-- Čl. 23 st. 2 (quoted above), for a given amount of the allowance that counts among 'ta primanja'. Conditions: custody and a family the beneficiary
maintains. Compliant: half is paid. -/
def familyHalf (counted : Beneficiary → Nat) : Norm Beneficiary Payment :=
  { source := src "čl. 23 st. 2"
    enacted := 20250301
    scope := fun b => b.place = .custody ∧ b.maintainsFamily = true
    deontic := .duty fun b p => p.allowance = counted b / 2 ∧ p.other = b.other / 2 }

/-- The whole allowance counts, as recognised. -/
def asRecognised (b : Beneficiary) : Nat := b.allowance

/-- The allowance counts only where it is still due beside čl. 20 st. 2 with custody in it. -/
def stillDue (b : Beneficiary) : Nat := if b.localBudgetPaysAll then 0 else b.allowance

/-- Nobody falls under both rules, so nothing collides. -/
theorem not_genuine : ¬ GenuineConflict (barred ByJudgment) (familyHalf asRecognised) := by
  intro ⟨b, ⟨h1, h2, _⟩, _⟩
  have hc : b.place = .custody := h2.1.1
  rcases h1.1.1 with h | h <;> exact Place.noConfusion (h.symm.trans hc)

/-- The bar keeps a case in prison: a sentence for a misdemeanour at the canton's cost. -/
theorem bar_keeps_prison_case : (barred ByJudgment).applies ⟨.prison, true, false, 50000, 20000⟩ :=
  Norm.applies_of_no_exceptions rfl ⟨Or.inr rfl, rfl⟩

/-- Control: custody counts as a placement, but the half is taken of what is still due. Half of the other benefits and no allowance honours both. -/
theorem not_genuine_if_half_of_what_is_due : ¬ GenuineConflict (barred AlsoCustody) (familyHalf stillDue) := by
  intro ⟨b, ⟨h1, _, h⟩, _⟩
  have hb : b.localBudgetPaysAll = true := h1.1.2
  exact h ⟨0, b.other / 2⟩ ⟨rfl, by simp [stillDue, hb], rfl⟩

/-- Control: custody counts as a placement and the half is taken of every recognised benefit. Then a beneficiary in custody at the canton's cost, with a
family to maintain and an allowance of 500 KM, would be a genuine conflict. -/
theorem conflict_if_custody_is_placement : GenuineConflict (barred AlsoCustody) (familyHalf asRecognised) := by
  refine ⟨⟨.custody, true, true, 50000, 20000⟩,
    ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inr (Or.inr rfl), rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ?_⟩, ?_⟩
  · intro p ⟨h1, h2, _⟩
    exact absurd (h1.symm.trans h2) (by decide)
  · exact unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨.prison, true, true, 50000, 20000⟩) ⟨Or.inr (Or.inl rfl), rfl⟩ (fun h => Place.noConfusion h.1))
      (not_moreSpecific_of (t := ⟨.custody, false, true, 50000, 20000⟩) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.2))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih2586
