import BihLaw.Defeasible

/-!
# BIH-4440, cross-check (MH-3958)

Second formalization, from the claim and the corpus text (`docs/method/cross-check.md`). One thing was seen before it was written: the method
module on enforcement laws (`docs/method/conflicts--enforcement.md`) says that the first session wrote 'socijalna pomoć' as an open term and an
exception of čl. 166 st. 1. Read: the whole Uredba; Zakon o izvršnom postupku čl. 1, 2, 7, 8, 117, 137 to 140, 165 to 168.

**Readings.**

* *'Osim ako zakonom nije drukčije određeno'* (čl. 166 st. 1): a law, of the Federation or of the canton, can take money on an account out. The
  Uredba is a regulation of the Government, not a law. No law of the canton or the Federation read for this finding exempts this support by name.
* *Čl. 138a* is such a law. It exempts 'primanja po osnovu socijalne i humanitarne pomoći', 'dodatka na djecu', scholarships and aid to pupils and
  students. Whether the support is social aid the texts leave open. For: the budget item is 'Beneficije za socijalnu zaštitu' (Uredba čl. 10
  st. 1), and the ministry for social care pays it. Against: it goes to every mother who lives in the canton, whatever her means (čl. 4), and is
  not among the kinds of aid of the cantonal law on social care (čl. 16). So it is an `OpenTerm`. It is no child allowance: that is a right of
  its own (Zakon o materijalnoj podršci porodicama s djecom čl. 10 st. 1 a), b)).
* *Money already on the account.* Čl. 138a is read as reaching it, in the debtor's favour and against the conflict; the other reading only makes
  the collision certain (`conflict_if_only_claims`).
* Enforcement orders given before 19/25 entered into force stay under the older text (19/25 čl. 19) and are left out of the situations.
-/

namespace BihLaw.Findings.Bih4440CrossCheck

/-- Money on a person's bank account, and a claim against that person. Amounts in fening. -/
structure Situation where
  /-- the money is the support paid under the Uredba (čl. 8 st. 2, 3) -/
  support : Bool
  /-- it is on an account of the debtor at a bank -/
  onDebtorsAccount : Bool
  /-- there is a claim in money that can be enforced -/
  moneyClaim : Bool
  /-- received as child allowance (čl. 138a) -/
  childAllowance : Bool
  /-- received as a scholarship or aid to a pupil or student (čl. 138a) -/
  studentAid : Bool
  /-- received as maintenance under the law, the claim being of another kind (čl. 137 st. 1) -/
  maintenance : Bool
  /-- another law exempts it -/
  otherLaw : Bool
  amount : Nat
  claim : Nat
  deriving DecidableEq

def uredba : Source where
  jurisdiction := .canton "10"
  rank := .bylaw
  act := "Uredba o novčanoj potpori roditeljima u prvoj godini života djeteta"
  gazette := "Narodne novine Hercegbosanske županije 5/26"
  article := "čl. 10 st. 2"

def zip (article : String) : Source where
  jurisdiction := .fbih
  rank := .law
  act := "Zakon o izvršnom postupku"
  gazette := "Službene novine Federacije BiH 32/03, 33/06, 39/09, 35/12, 46/16, 19/25"
  article := article

def socialAid : OpenTerm Situation where
  term := "primanja po osnovu socijalne i humanitarne pomoći"
  source := zip "čl. 138a"
  decidedBy := "the court that decides on the enforcement"
  why := "the law does not say which payments are social or humanitarian aid, and the Uredba does not say whether the support is one"

/-- Uredba čl. 10 st. 2: 'Novčana potpora isplaćena na temelju ove uredbe ne može biti predmet ovrhe.' The conduct is the sum taken from the
money by enforcement. -/
def exempt : Norm Situation Nat where
  source := uredba
  scope := fun s => s.support = true
  deontic := .duty fun _ c => c = 0

/-- Čl. 166 st. 1: 'Izvršenje radi ostvarenja novčanog potraživanja prema izvršeniku može se provesti na svim sredstvima na njegovim računima kod
banke, osim ako zakonom nije drukčije određeno.' Up to the sum needed for the claim (čl. 140 st. 1). The laws that say otherwise are exceptions
(čl. 138a, 137 st. 1, any other law), and a source of the rank of a law is what the clause gives way to. -/
def onAccounts : Norm Situation Nat where
  source := zip "čl. 166 st. 1"
  scope := fun s => s.onDebtorsAccount = true ∧ s.moneyClaim = true
  exceptions :=
    [{ source := zip "čl. 138a", holds := fun s => socialAid.Holds s ∨ s.childAllowance = true ∨ s.studentAid = true },
     { source := zip "čl. 137 st. 1", holds := fun s => s.maintenance = true },
     { source := zip "čl. 166 st. 1 ('osim ako zakonom nije drukčije određeno')", holds := fun s => s.otherLaw = true }]
  yields := fun src => src.rank = .law
  deontic := .permission fun s c => c ≤ s.amount ∧ c ≤ s.claim

theorem unsettled : ¬ Settled onAccounts exempt ∧ ¬ Settled exempt onAccounts :=
  unsettled_of_order_ne (fun h => by cases h) (fun h => by cases h) id

/-- The support of 1.200 KM is the only money on a mother's account; a creditor has an enforceable claim of 2.000 KM for a loan. -/
def witness : Situation where
  support := true
  onDebtorsAccount := true
  moneyClaim := true
  childAllowance := false
  studentAid := false
  maintenance := false
  otherLaw := false
  amount := 120000
  claim := 200000

/-- The creditor asks for enforcement on the account. The law allows it on all the money there; the Uredba forbids it on the support. It is a
conflict if the court finds that the support is no social or humanitarian aid. -/
theorem conflict (h : ¬ socialAid.Holds witness) : GenuineConflict onAccounts exempt := by
  refine ⟨witness, ⟨⟨⟨rfl, rfl⟩, ?_⟩, Norm.applies_of_no_exceptions rfl rfl, 120000, ?_, ?_⟩, unsettled⟩
  · intro e he
    simp [onAccounts] at he
    rcases he with rfl | rfl | rfl
    · rintro (h' | h' | h')
      · exact h h'
      · cases h'
      · cases h'
    · intro h'; cases h'
    · intro h'; cases h'
  · exact ⟨by decide, by decide⟩
  · intro h'; cases h'

/-! ## Controls -/

/-- If the support is social or humanitarian aid, the law exempts it too and nothing collides. -/
theorem no_collision_if_social_aid {s : Situation} (h : socialAid.Holds s) : ¬ Collide onAccounts exempt s :=
  not_collide_of_defeated_left ⟨_, List.mem_cons_self _ _, Or.inl h⟩

/-- If čl. 138a reached only claims not yet paid out, and not money on an account, the conflict would need no hypothesis. -/
theorem conflict_if_only_claims : GenuineConflict { onAccounts with exceptions := onAccounts.exceptions.drop 1 } exempt := by
  refine ⟨witness, ⟨⟨⟨rfl, rfl⟩, ?_⟩, Norm.applies_of_no_exceptions rfl rfl, 120000, ?_, ?_⟩,
    unsettled_of_order_ne (fun h => by cases h) (fun h => by cases h) id⟩
  · intro e he
    simp [onAccounts] at he
    rcases he with rfl | rfl <;> intro h' <;> cases h'
  · exact ⟨by decide, by decide⟩
  · intro h'; cases h'

/-- If 'zakonom' took in any regulation, the clause would give way to the Uredba and the pair would be settled. -/
theorem settled_if_any_regulation : Settled exempt { onAccounts with yields := fun _ => True } := by
  refine ⟨⟨.express, rfl, Or.inl trivial⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.1 (fun h => by cases h)
  | posterior => exact absurd hp.1 (fun h => by cases h)
  | superior => exact hp.2 trivial
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih4440CrossCheck
