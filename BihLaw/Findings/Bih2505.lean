import BihLaw.Defeasible

/-!
# BIH-2505 (rejected): the Government of the Bosansko-podrinjski kanton takes appropriated money from a court during the year

Formalized in MH-1866.

* "E", Zakon o izvršenju Budžeta Bosansko-podrinjskog kantona Goražde za 2026. godinu (13/25, 1/26), čl. 25 st. 5: 'Изузетно, у оквиру одобреног
  буџета, прерасподјела средстава је дозвољена и између буџетских корисника, о чему одлучује Влада Кантона на приједлог Министарства за финансије.'
* "S", Zakon o sudovima u Federaciji Bosne i Hercegovine (38/05 … 85/21), čl. 71 st. 2: 'Odluku o izmjeni budžeta kojim se smanjuje iznos budžeta
  sudova može donijeti samo zakonodavno tijelo.' Čl. 80 st. 2: S applies where other laws are contrary to it.
* "B", Zakon o budžetima u Federaciji Bosne i Hercegovine (102/13 … 6/26), čl. 59 st. 3: 'Izuzetno, u okviru odobrenog budžeta preraspodjela sredstava
  dozvoljena je između budžetskih korisnika o čemu odlučuje Vlada na prijedlog Ministarstva finansija.' Čl. 66: čl. 46 to 65 'shodno se
  primjenjuju kod izvršavanja budžeta kantona'. Čl. 105: B applies where other laws are contrary to it.

**Read alone, E and S collide**, on the reading of BIH-1987: a reallocation that lowers a court's amount is an 'izmjena budžeta kojim se smanjuje
iznos budžeta sudova' (`genuine_without_budget_law`).

**But federal law itself allows what E allows.** B gives the same power, in the same words, to the governments of the cantons (čl. 59 st. 3 with čl. 66).
Between B and S the collision is settled for B, the later law with the later clause (`settled_for_budget_law`; decided for BIH-1987 in MH-1770, by
an inference from *lex posterior* and no express rule). So S čl. 71 st. 2 gives way for a reallocation by a cantonal government, and nothing
is left of it for E to collide with (`not_genuine`). E repeats prevailing federal law and is not outside it.

In BIH-2504 this does not help: between B and S čl. 71 st. 6 no rule decides (BIH-1988).
-/

namespace BihLaw.Findings.Bih2505

/-- Who is to give up money. -/
inductive User where
  | court
  | other
  deriving DecidableEq, Repr

/-- A proposed move of appropriated money of the canton during the fiscal year 2026. -/
structure Move where
  /-- The user whose amount is lowered. -/
  donor : User
  /-- Donor and recipient are budget users. -/
  betweenBudgetUsers : Bool
  /-- 'у оквиру одобреног буџета': the total stays. -/
  withinApprovedBudget : Bool
  /-- 'на приједлог Министарства за финансије' -/
  proposedByFinanceMinistry : Bool
  deriving Repr

/-- What is done with the proposal. -/
inductive Decision where
  | notMoved
  | movedByGovernment
  /-- The legislature lowers the donor's amount by changing the budget. -/
  | movedByLegislature
  deriving DecidableEq, Repr

/-- The conditions E čl. 25 st. 5 and B čl. 59 st. 3 share. -/
def Reallocation (s : Move) : Prop :=
  s.betweenBudgetUsers = true ∧ s.withinApprovedBudget = true ∧ s.proposedByFinanceMinistry = true

def bAct : String := "Zakon o budžetima u Federaciji Bosne i Hercegovine"
def sAct : String := "Zakon o sudovima u Federaciji Bosne i Hercegovine"

def bSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := bAct,
    gazette := "Službene novine Federacije BiH 102/13, 9/14 (ispravka), 13/14, 8/15, 91/15, 102/15, 104/16, 5/18, 11/19, 99/19, 25a/22, 7/25, 6/26",
    article }

/-- E čl. 25 st. 5 (quoted above). Allowed: the Government decides, for or against the move. -/
def cantonMay : Norm Move Decision :=
  { source :=
      { jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
        act := "Zakon o izvršenju Budžeta Bosansko-podrinjskog kantona Goražde za 2026. godinu",
        gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 13/25, 1/26", article := "čl. 25 st. 5" }
    enacted := 20251229
    scope := Reallocation
    deontic := .permission fun _ d => d = .movedByGovernment ∨ d = .notMoved }

/-- B čl. 59 st. 3 for the government of a canton (čl. 66; quoted above). Čl. 105 gives it priority over other laws. -/
def federalMay : Norm Move Decision :=
  { source := bSource "čl. 59 st. 3, čl. 66"
    enacted := 20140102
    scope := Reallocation
    overrides := fun src => src.act ≠ bAct
    deontic := .permission fun _ d => d = .movedByGovernment ∨ d = .notMoved }

/-- S čl. 71 st. 2 (quoted above). Condition: the amount of a court's budget is to be lowered. Compliant: only the legislature lowers it. S čl. 80
st. 2 gives it priority over other laws, but not over B, whose own clause is later. -/
def onlyLegislature : Norm Move Decision :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := sAct,
        gazette := "Službene novine Federacije BiH 38/05, 22/06, 63/10, 72/10 (ispravka), 7/13, 52/14, 85/21", article := "čl. 71 st. 2" }
    enacted := 20050712
    scope := fun s => s.donor = .court
    overrides := fun src => src.act ≠ sAct ∧ src.act ≠ bAct
    deontic := .duty fun _ d => d ≠ .movedByGovernment }

/-- On the Ministry of Finance's proposal, 50.000 KM is to go from the cantonal court in Goražde to a ministry. -/
def witness : Move :=
  { donor := .court, betweenBudgetUsers := true, withinApprovedBudget := true, proposedByFinanceMinistry := true }

/-- Within federal law the budgets law prevails over the courts law, also for a canton. -/
theorem settled_for_budget_law : Settled federalMay onlyLegislature := by
  refine ⟨⟨.express, rfl, Or.inr ⟨by show sAct ≠ bAct; decide, rfl, rfl⟩⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Bool.noConfusion (hp.2.2.1 { witness with withinApprovedBudget := false } rfl).2.1
  | posterior => exact absurd hp.2.2.2.2 (show ¬ (20140102 : Nat) < 20050712 by decide)
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1.2 rfl
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (show ¬ Rank.law.Above .law by decide)
    · exact Jurisdiction.noConfusion h.1
    · exact h

/-- S čl. 71 st. 2 as B leaves it: it does not govern a reallocation B allows. The exception writes out `settled_for_budget_law`. -/
def onlyLegislatureLeft : Norm Move Decision :=
  { onlyLegislature with
    exceptions := [{ source := bSource "čl. 59 st. 3, čl. 66, čl. 105", holds := federalMay.scope }] }

/-- Every reallocation E allows is one B allows, so nothing of S čl. 71 st. 2 stands against it. -/
theorem not_genuine : ¬ GenuineConflict cantonMay onlyLegislatureLeft :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inr ⟨_, List.Mem.head _, h.1.1.1⟩) h

/-- Control: without the budgets law the canton's rule and the federal courts law would be in genuine conflict. -/
theorem genuine_without_budget_law : GenuineConflict cantonMay onlyLegislature :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl, .movedByGovernment, Or.inl rfl, fun h => h rfl⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: S keeps its force where B allows nothing, as for a cut that is no reallocation within the approved budget. -/
theorem still_governs_other_cuts : onlyLegislatureLeft.applies { witness with withinApprovedBudget := false } := by
  refine ⟨rfl, fun e he => ?_⟩
  cases he with
  | head => exact fun h => Bool.noConfusion h.2.1
  | tail _ h => cases h

end BihLaw.Findings.Bih2505
