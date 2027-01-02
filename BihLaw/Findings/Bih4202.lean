import BihLaw.Defects

/-!
# BIH-4202: the second-ranked bidder's deposit, to be returned within eight days of the opening and to be kept if they later do not sign (RS rulebook 91/20 čl. 55 st. 1, st. 2 tač. 3)

Formalized in MH-3676. Result: no impossible duty (`not_defect`).

Rulebook 91/20 (Pravilnik o načinu obavljanja poslova upravljanja oduzetom imovinom):
* čl. 55 st. 1: 'Уплатиоцу депозита у року од осам дана од дана окончања поступка јавног отварања понуда враћа се уплаћени депозит'.
* čl. 55 st. 2: 'Уплатиоцу депозита не враћа се депозит ако: … 3) као други најбољи понуђач након одустајања најбољег понуђача не приступи закључењу купопродајног уговора у року од пет дана од дана
  достављања позива Агенције'. Čl. 63 st. 5 repeats it.
* čl. 62 st. 2, čl. 63 st. 1 to 4: the best bidder has five days from the notice to sign and five more to pay; when either passes, the second-ranked bidder is called.

**The reading** (`Reading`). St. 2 names cases of st. 1 in the same words ('уплатиоцу депозита враћа се', 'не враћа се') in one article, so it is its exception. Where the best bidder uses up their five days, all
the cases of tač. 3 come after day 8: if the deposit had to be back by then, st. 2 would take nothing out of st. 1 there. So the exception also lets the Agency hold the deposit of the second-ranked bidder while the
ground can still arise (`.untilKnown`, taken). This is an inference; no words say it. It is the same inference as for a ban and a permission for one of its cases in one article (`docs/method/conflicts.md`). The
form each bidder signs, on losing the right to the deposit, states st. 1 and 2 together (čl. 53 st. 1 tač. 7, čl. 55 st. 3).

With the two paragraphs side by side (`.sideBySide`), st. 1 would order the return on day 8 whenever no ground has arisen by then, and the later duty to keep the deposit could not be met
(`impossible_if_side_by_side`). Tač. 4 and the lease rules (čl. 86, čl. 94) are built alike.
-/

namespace BihLaw.Findings.Bih4202

/-- A deposit for a sale by collecting offers. Day 0 is the end of the opening of the offers. -/
structure Deposit where
  /-- The payer is second on the ranking list. -/
  second : Bool
  /-- The day the best bidder has signed and paid, if they do. -/
  bestPaid : Option Nat
  /-- The day the Agency's call reached the payer, after the best bidder gave up. -/
  called : Option Nat
  /-- The day the payer signed the contract. -/
  signed : Option Nat

/-- The day the deposit is returned; `none`: it is kept. -/
abbrev Returned := Option Nat

/-- Tač. 3: called, and not signed within five days. -/
def Ground (s : Deposit) : Prop :=
  s.second = true ∧ ∃ k, s.called = some k ∧ ∀ d, s.signed = some d → k + 5 < d

/-- The ground had arisen by day 8. -/
def GroundByDay8 (s : Deposit) : Prop :=
  s.second = true ∧ ∃ k, s.called = some k ∧ k + 5 < 8 ∧ ∀ d, s.signed = some d → k + 5 < d

/-- On day 8 the ground can still arise: the payer is second and the best bidder has not paid. -/
def OpenOnDay8 (s : Deposit) : Prop :=
  s.second = true ∧ ∀ d, s.bestPaid = some d → 8 < d

inductive Reading where
  | untilKnown
  | sideBySide
  deriving Repr, DecidableEq

def rulebook (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw, act := "Pravilnik o načinu obavljanja poslova upravljanja oduzetom imovinom",
    gazette := "Službeni glasnik Republike Srpske 91/20", article }

/-- Čl. 55 st. 1 (quoted above): every payer of a deposit; returned by day 8. Exception: st. 2, for the payer's ground of tač. 3 (the winner's grounds, tač. 1 and 2, concern another payer). -/
def giveBack (r : Reading) : Norm Deposit Returned :=
  { source := rulebook "čl. 55 st. 1"
    scope := fun _ => True
    exceptions := [{ source := rulebook "čl. 55 st. 2 tač. 3"
                     holds := fun s => match r with
                       | .untilKnown => Ground s ∨ OpenOnDay8 s
                       | .sideBySide => GroundByDay8 s }]
    deontic := .duty fun _ c => ∃ d, c = some d ∧ d ≤ 8 }

/-- Čl. 55 st. 2 tač. 3 (quoted above). Conditions: the second-ranked bidder, called after the best one gave up, does not sign within five days. Complying: the deposit is not returned, by conduct that also keeps st. 1
where st. 1 governs the deposit. -/
def keep (r : Reading) : Norm Deposit Returned :=
  { source := rulebook "čl. 55 st. 2 tač. 3"
    scope := Ground
    deontic := .duty fun s c => c = none ∧ ((giveBack r).applies s → ∃ d, c = some d ∧ d ≤ 8) }

/-- Wherever st. 2 tač. 3 governs, it takes the deposit out of st. 1, and holding it complies. -/
theorem not_defect : ¬ ImpossibleDuty (keep .untilKnown) :=
  not_impossibleDuty_of_meetable (n := keep .untilKnown) rfl fun _ h =>
    ⟨none, rfl, fun ha => absurd (Or.inl h.1) (ha.2 _ (List.mem_singleton.mpr rfl))⟩

/-- St. 1 keeps its cases: the deposit of a bidder who is not second on the list goes back by day 8. -/
theorem keeps_cases (s : Deposit) (h : s.second = false) : (giveBack .untilKnown).applies s := by
  refine ⟨trivial, ?_⟩
  intro e he hh
  rw [List.mem_singleton.mp he] at hh
  cases hh with
  | inl h' => exact Bool.noConfusion (h.symm.trans h'.1)
  | inr h' => exact Bool.noConfusion (h.symm.trans h'.1)

/-- The best bidder lets five days pass, the second one is called on day 6 and never signs. -/
def witness : Deposit := { second := true, bestPaid := none, called := some 6, signed := none }

/-- Control: side by side, the deposit had to be back on day 8 and then had to be kept. -/
theorem impossible_if_side_by_side : ImpossibleDuty (keep .sideBySide) := by
  refine ⟨witness, Norm.applies_of_no_exceptions rfl ⟨rfl, 6, rfl, fun _ h => Option.noConfusion h⟩, ?_⟩
  intro c ⟨hn, hb⟩
  have ha : (giveBack .sideBySide).applies witness := by
    refine ⟨trivial, ?_⟩
    intro e he hh
    rw [List.mem_singleton.mp he] at hh
    obtain ⟨_, k, hk, h8, _⟩ := hh
    cases hk
    exact absurd h8 (by decide)
  obtain ⟨d, hd, _⟩ := hb ha
  exact Option.noConfusion (hn.symm.trans hd)

/-- Side by side, every second-ranked bidder called on day 3 or later is such a case; only a best bidder who gives up at once leaves room. -/
theorem late_ground (s : Deposit) (k : Nat) (hk : s.called = some k) (h : 3 ≤ k) : ¬ GroundByDay8 s := by
  intro ⟨_, j, hj, h8, _⟩
  cases hk.symm.trans hj
  omega

end BihLaw.Findings.Bih4202
