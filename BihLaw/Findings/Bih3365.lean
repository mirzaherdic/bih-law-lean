import BihLaw.Defeasible

/-!
# BIH-3365: solidity of a structure that was sold, own right or the predecessor's

FBiH Zakon o obligacionim odnosima (Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11;
the corpus text is ekavian and not a gazette page).

* čl. 642 (Odeljak 3, 'Prelazak prava iz odgovornosti za nedostatke'): "Prava naručioca prema izvođaču zbog nedostatka građevine
  prelaze i na sve docnije sticaoce građevine ili njenog dela ali s tim da docnijim sticaocima ne teče novi rok za obaveštenje i
  tužbu, već im se uračunava rok prethodnika."
* čl. 644 st. 4 (Odeljak 4, solidity): "Oni su odgovorni prema odredbama prethodnih stavova ne samo naručiocu, nego i svakom
  drugom sticaocu građevine."
* čl. 645 st. 1: "Naručilac ili drugi sticalac dužan je o nedostacima obavestiti izvođača i projektanta u roku od šest meseci od
  kad je nedostatak ustanovio, inače gubi pravo da se pozove na njega."

Čl. 642 lets the customer's rights pass and says, 'ali s tim da', with which period they pass. Čl. 644 st. 4 makes the contractor
liable to the acquirer directly, and čl. 645 gives the notice period of that liability. Two rights: the one that passed may be lost
while the acquirer's own is not (`not_genuine`). `conflict_if_one_right` and `settled_if_acquirer_alone` are the readings not taken.
-/

namespace BihLaw.Findings.Bih3365

def zoo (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o obligacionim odnosima",
    gazette := "Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11", article }

/-- Someone who holds a structure with a defect turns to the contractor. The year of čl. 645 st. 2 has not run. -/
structure Notice where
  /-- The holder is a 'docniji sticalac' (čl. 642), 'drugi sticalac' (čl. 645); otherwise the customer. -/
  laterAcquirer : Bool
  /-- The defect concerns the 'solidnost' of the structure (čl. 644). -/
  solidity : Bool
  /-- It appeared within ten years of the handover (čl. 644 st. 1). -/
  withinTenYears : Bool
  /-- Full months from when the holder established the defect to the holder's notice. -/
  ownMonths : Nat
  /-- Full months of the predecessor's period run by that notice; 0 if the predecessor had not found the defect. -/
  predecessorMonths : Nat
  deriving Repr

/-- The right the holder invokes. -/
inductive Right where
  /-- The contractor's liability to the holder (čl. 644 st. 1 and 4). -/
  | own
  /-- The customer's right that passed to the holder (čl. 642). -/
  | passed
  deriving Repr, DecidableEq

/-- Period for notice in full months: six for solidity (čl. 645 st. 1), one for other hidden defects (čl. 641 with čl. 615 st. 1). -/
def period (s : Notice) : Nat := if s.solidity then 6 else 1

/-- Čl. 645 st. 1 with čl. 644 st. 1 and 4: the customer or another acquirer who gives notice within six months of establishing
the defect may invoke it. -/
def ownPeriod : Norm Notice Right :=
  { source := zoo "čl. 645 st. 1, čl. 644 st. 4"
    scope := fun s => s.solidity = true ∧ s.withinTenYears = true ∧ s.ownMonths < 6
    deontic := .permission fun _ r => r = .own }

/-- Čl. 642: a later acquirer may not invoke the customer's right once the predecessor's period has run. -/
def noNewPeriod : Norm Notice Right :=
  { source := zoo "čl. 642"
    scope := fun s => s.laterAcquirer = true
    deontic := .duty fun s r => period s ≤ s.predecessorMonths → r ≠ .passed }

/-- What čl. 645 allows (the own right) is never what čl. 642 cuts off (the right that passed). -/
theorem not_genuine : ¬ GenuineConflict ownPeriod noNewPeriod := by
  intro ⟨_, h⟩
  obtain ⟨r, hr, hn⟩ := h.1.2.2
  cases (hr : r = .own)
  exact hn (fun _ => Right.noConfusion)

/-! ## The readings not taken -/

/-- The first owner finds cracks in the bearing walls, tells nobody and sells seven months later; the buyer finds them and tells
the contractor a month after that. -/
def witness : Notice :=
  { laterAcquirer := true, solidity := true, withinTenYears := true, ownMonths := 1, predecessorMonths := 8 }

/-- Čl. 642 if it governed every right of a later acquirer, the own one too. -/
def noNewPeriodAtAll : Norm Notice Right :=
  { noNewPeriod with deontic := .duty fun s _ => ¬ period s ≤ s.predecessorMonths }

/-- Then the buyer's notice would be in time by čl. 645 and late by čl. 642. The conditions cross: čl. 645 also covers the
customer, čl. 642 also other defects. -/
theorem conflict_if_one_right : GenuineConflict ownPeriod noNewPeriodAtAll :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩, Norm.applies_of_no_exceptions rfl rfl,
      .own, rfl, fun h => h (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { witness with laterAcquirer := false }) ⟨rfl, rfl, by decide⟩ (fun h => Bool.noConfusion h))
      (not_moreSpecific_of (t := { witness with solidity := false }) rfl (fun h => Bool.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Čl. 645 st. 1 for 'drugi sticalac' alone. -/
def acquirerPeriod : Norm Notice Right :=
  { ownPeriod with scope := fun s => s.laterAcquirer = true ∧ ownPeriod.scope s }

/-- If the two persons of čl. 645 were compared one by one, its rule on the acquirer would be the special one and prevail even on
the one-right reading. -/
theorem settled_if_acquirer_alone : Settled acquirerPeriod noNewPeriodAtAll :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, { witness with solidity := false }, rfl, fun h => Bool.noConfusion h.2.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih3365
