import BihLaw.Defeasible

/-!
# BIH-1987 (rejected): taking appropriated money from a court during the year: the Government may (FBiH budget law čl. 59 st. 3) vs only the legislature (FBiH courts law čl. 71 st. 2)

Formalized in MH-1429; priority corrected and rejected in MH-1770 (cross-check: `Bih1987CrossCheck.lean`). "B": Zakon o budžetima u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 102/13 … 6/26; čl. 59 and 105 are
those of 102/13). "S": Zakon o sudovima u Federaciji Bosne i Hercegovine (38/05 … 85/21; čl. 71 is that of 38/05).

* B čl. 59 st. 3: 'Izuzetno, u okviru odobrenog budžeta preraspodjela sredstava dozvoljena je između budžetskih korisnika o čemu odlučuje
  Vlada na prijedlog Ministarstva finansija.'
* S čl. 71 st. 2: 'Odluku o izmjeni budžeta kojim se smanjuje iznos budžeta sudova može donijeti samo zakonodavno tijelo.'

**Is a reallocation an 'izmjena budžeta'?** It leaves the budget's total as it is and is not the revision ('izmjene i dopune budžeta') of B
čl. 37. But S čl. 71 st. 2 looks at 'iznos budžeta sudova', the amount for the courts, and money moved from a court to another user lowers it.
Read as speaking only of the formal revision, st. 2 would say nothing: that is always passed by the legislature, by the procedure for the
budget itself (B čl. 37 st. 3). Its word 'samo' has a use only against a decision of the executive. S čl. 68 st. 3 and 4 (funds that let each
court work independently, shown separately for each) and čl. 71 st. 4 (reallocation on the court's own request, inside its budget) fit that
reading. On the narrow one nothing collides (`apart_if_formal_revision_only`).

**Courts as budget users.** B čl. 2 tač. 9: ministries, other administrative bodies and 'ostali koji su u budžet uvršteni kao budžetski
korisnici'; S čl. 68 st. 4: 'Sredstva za rad svakog suda iskazuju se posebno u budžetima i sistemu trezora.' B excepts no user from st. 3.
For cantonal and municipal courts the same follows by B čl. 66 ('shodno'). The witness is the Supreme Court of the Federation.

**Priority.** B is the later act and B čl. 105 applies it over contrary laws. S čl. 80 st. 2: 'U slučaju da je ovaj Zakon u suprotnosti sa
drugim zakonima u Federaciji primjenjivat će se ovaj Zakon.' Between two such clauses
only the later counts (`docs/method/conflicts.md`, "Two laws that each claim priority"): B čl. 105 speaks of the other laws it found in force, S with
its clause among them. S čl. 80 st. 3 (52/14, after B) only added an exception to st. 2 and did not enact it again, so the clause keeps its date of
2005. S čl. 71 st. 2 is not strictly narrower (`not_special`). So the pair is settled for the budget law (`settled_for_budget_law`, `not_genuine`).
The conflict was first proved with both clauses at full strength, the reading not taken (`genuine_if_clauses_cancel`).
-/

namespace BihLaw.Findings.Bih1987

/-- Who is to give up money. -/
inductive User where
  | court
  | other
  deriving DecidableEq, Repr

/-- A proposed move of appropriated money during the fiscal year. -/
structure Move where
  /-- The user whose amount is lowered. -/
  donor : User
  /-- Donor and recipient are budget users (B čl. 2 tač. 9). -/
  betweenBudgetUsers : Bool
  /-- 'u okviru odobrenog budžeta': the total stays. -/
  withinApprovedBudget : Bool
  /-- 'na prijedlog Ministarstva finansija' -/
  proposedByFinanceMinistry : Bool
  deriving Repr

/-- What is done with the proposal. -/
inductive Decision where
  | notMoved
  | movedByGovernment
  /-- The legislature lowers the donor's amount by changing the budget. -/
  | movedByLegislature
  deriving DecidableEq, Repr

/-- B čl. 59 st. 3 (quoted above). Conditions: between budget users, within the approved budget, on the Ministry of Finance's proposal.
Allowed: the Government decides, for or against the move. B čl. 105 gives it priority over other laws. -/
def governmentMay : Norm Move Decision :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o budžetima u Federaciji Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 102/13, 9/14 (ispravka), 13/14, 8/15, 91/15, 102/15, 104/16, 5/18, 11/19, 99/19, 25a/22, 7/25, 6/26",
        article := "čl. 59 st. 3" }
    enacted := 20140102
    scope := fun s => s.betweenBudgetUsers = true ∧ s.withinApprovedBudget = true ∧ s.proposedByFinanceMinistry = true
    overrides := fun src => src.act ≠ "Zakon o budžetima u Federaciji Bosne i Hercegovine"
    deontic := .permission fun _ d => d = .movedByGovernment ∨ d = .notMoved }

/-- S čl. 71 st. 2 (quoted above). Condition: the amount of a court's budget is to be lowered. Compliant: only the legislature lowers it. S
čl. 80 st. 2 gives it priority over other laws, but not over B, whose own clause is later. -/
def onlyLegislature : Norm Move Decision :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o sudovima u Federaciji Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 38/05, 22/06, 63/10, 72/10 (ispravka), 7/13, 52/14, 85/21", article := "čl. 71 st. 2" }
    enacted := 20050712
    scope := fun s => s.donor = .court
    overrides := fun src => src.act ≠ "Zakon o sudovima u Federaciji Bosne i Hercegovine" ∧
      src.act ≠ "Zakon o budžetima u Federaciji Bosne i Hercegovine"
    deontic := .duty fun _ d => d ≠ .movedByGovernment }

/-- On the Ministry of Finance's proposal, 100.000 KM is to go from the Supreme Court's appropriations to a ministry. -/
def witness : Move :=
  { donor := .court, betweenBudgetUsers := true, withinApprovedBudget := true, proposedByFinanceMinistry := true }

/-- B čl. 105 points to the budget law. -/
theorem clause_for_budget_law : PrevailsBy .express governmentMay onlyLegislature :=
  Or.inr ⟨by show _ ≠ _; decide, rfl, rfl⟩

/-- The two articles do collide: the Government may decide to move the Supreme Court's money to a ministry (B čl. 59 st. 3), a decision that only the
legislature may take (S čl. 71 st. 2). -/
theorem collision : Collide governmentMay onlyLegislature witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
    .movedByGovernment, Or.inl rfl, fun h => h rfl⟩

/-- Control: money taken from another user than a court is outside the courts law. -/
theorem apart_for_other_users (s : Move) (h : s.donor = .other) : ¬ Collide governmentMay onlyLegislature s :=
  fun ⟨_, hb, _⟩ => User.noConfusion (h.symm.trans hb.1)

/-- The narrow reading, not taken: S čl. 71 st. 2 speaks only of a formal revision, which is no move within the approved budget. -/
theorem apart_if_formal_revision_only (s : Move) :
    ¬ Collide governmentMay
      { onlyLegislature with scope := fun s => s.donor = .court ∧ s.withinApprovedBudget = false } s :=
  fun ⟨ha, hb, _⟩ => Bool.noConfusion (hb.1.2.symm.trans ha.1.2.1)

/-- Neither norm is the narrower one: the courts law also covers a cut that is no reallocation, the budget law also other users. -/
theorem not_special : ¬ MoreSpecific onlyLegislature governmentMay ∧ ¬ MoreSpecific governmentMay onlyLegislature :=
  ⟨not_moreSpecific_of (t := { witness with withinApprovedBudget := false }) rfl (fun h => Bool.noConfusion h.2.1),
    not_moreSpecific_of (t := { witness with donor := .other }) ⟨rfl, rfl, rfl⟩ (fun h => User.noConfusion h)⟩

/-- No rule but a clause of the courts law that reaches the budget law points to the courts law. -/
theorem only_the_clause (ov ov' : Source → Prop) (hov : ¬ ov governmentMay.source) (β : Basis) :
    ¬ PrevailsBy β { onlyLegislature with overrides := ov } { governmentMay with overrides := ov' } := by
  intro hp
  cases β with
  | specialis => exact not_special.1 hp.2.2
  | posterior => exact absurd hp.2.2.2.2 (show ¬ (20140102 : Nat) < 20050712 by decide)
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact hov h.1
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (show ¬ Rank.law.Above .law by decide)
    · exact Jurisdiction.noConfusion h.1
    · exact h

/-- The later budget law, with the later clause, prevails: the Government may decide. -/
theorem settled_for_budget_law : Settled governmentMay onlyLegislature :=
  ⟨⟨.express, rfl, clause_for_budget_law⟩, only_the_clause _ _ (fun h => h.2 rfl)⟩

/-- So the collision is no genuine conflict, in this or any other situation. -/
theorem not_genuine : ¬ GenuineConflict governmentMay onlyLegislature :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled_for_budget_law) h

/-- The reading not taken: S čl. 80 st. 2 at full strength, also against the later clause. The clauses then point opposite ways. -/
theorem genuine_if_clauses_cancel :
    GenuineConflict governmentMay
      { onlyLegislature with overrides := fun src => src.act ≠ "Zakon o sudovima u Federaciji Bosne i Hercegovine" } :=
  ⟨witness, collision, fun h => h.2 .express (Or.inr ⟨by show _ ≠ _; decide, rfl, rfl⟩),
    fun h => h.2 .express clause_for_budget_law⟩

end BihLaw.Findings.Bih1987
