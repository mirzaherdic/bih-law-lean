import BihLaw.Defeasible

/-!
# BIH-1987, cross-check: moving appropriated money away from the courts during the year

Second formalization (MH-1770), made from the articles without sight of the first. "ZB": Zakon o budžetima u Federaciji BiH (102/13, in force
2. 1. 2014, applied from 1. 1. 2014). "ZS": Zakon o sudovima u Federaciji BiH (38/05, in force 12. 7. 2005).

* ZB čl. 59 st. 3: 'Izuzetno, u okviru odobrenog budžeta preraspodjela sredstava dozvoljena je između budžetskih korisnika o čemu odlučuje Vlada na
  prijedlog Ministarstva finansija.' (For the cantons 'shodno', čl. 66.) St. 5: only under the conditions of this law and the budget execution law.
* ZS čl. 71 st. 2: 'Odluku o izmjeni budžeta kojim se smanjuje iznos budžeta sudova može donijeti samo zakonodavno tijelo.'
* ZB čl. 105: 'U slučaju da su odredbe drugih zakona i propisa u suprotnosti sa ovim zakonom, primjenjivat će se ovaj zakon.'
* ZS čl. 80 st. 2: 'U slučaju da je ovaj Zakon u suprotnosti sa drugim zakonima u Federaciji primjenjivat će se ovaj Zakon.'

**The collision** is real (`collision`) if a reallocation that takes money from the courts is an 'izmjena budžeta kojim se smanjuje iznos budžeta
sudova'. If only a formal amendment of the budget is (ZB čl. 37 st. 3), nothing collides (`no_collision_if_formal`).

**The two clauses** (`docs/method/conflicts.md`, "Two laws that each claim priority"). Between these two laws only the later one, ZB čl. 105 (102/13,
never amended), counts: it speaks of the other laws it found in force, the ZS with its clause among them. ZS čl. 80 st. 2 is of 2005; 52/14 (2014)
only added an exception to it (st. 3) and did not enact it again. This is *lex posterior* applied to the clauses, an inference.

**The other rules.** The ZB is the later law. ZS čl. 71 st. 2 is not strictly narrower: it also forbids the Government to cut the courts' amount
without giving it to another user, which ZB čl. 59 st. 3 does not govern. So the pair is **settled** for the ZB (`settled_for_budget_law`,
`not_genuine`), and the conflict the issue asks for is not provable on this reading. It is genuine only with both clauses at full strength
(`genuine_if_clauses_cancel`), or if the ZS norm is narrowed to reallocations (`genuine_if_only_reallocations`), a restriction its words do not have.
-/

namespace BihLaw.Findings.Bih1987CrossCheck

/-- A decision during the fiscal year that changes amounts of the adopted budget. -/
structure Measure where
  /-- The total appropriated to the courts falls. -/
  reducesCourts : Bool
  /-- Money goes from one budget user to another. -/
  betweenUsers : Bool
  /-- It stays within the approved budget ('u okviru odobrenog budžeta'). -/
  withinApproved : Bool
  /-- The Ministry of Finance proposed it. -/
  proposedByMinistry : Bool
  /-- The conditions of the budget execution law are met (ZB čl. 59 st. 2, 5, 6). -/
  executionLawMet : Bool
  deriving Repr

/-- Who takes the decision. -/
inductive Body where
  | legislature
  | government
  | minister
  deriving DecidableEq, Repr

def budgetAct : String := "Zakon o budžetima u Federaciji Bosne i Hercegovine"
def courtsAct : String := "Zakon o sudovima u Federaciji Bosne i Hercegovine"

/-- ZB čl. 59 st. 3 (quoted above). Conditions: a reallocation between budget users, within the approved budget, proposed by the Ministry of Finance, as
the execution law allows. Allowed: the Government decides. ZB čl. 105 puts it before contrary laws. -/
def budgetLaw : Norm Measure Body :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := budgetAct,
        gazette := "Službene novine Federacije BiH 102/13, 9/14 (ispravka), 13/14, 8/15, 91/15, 102/15, 104/16, 5/18, 11/19, 99/19, 25a/22, 7/25, 6/26",
        article := "čl. 59 st. 3" }
    enacted := 20140102
    scope := fun s => s.betweenUsers = true ∧ s.withinApproved = true ∧ s.proposedByMinistry = true ∧ s.executionLawMet = true
    overrides := fun src => src.act ≠ budgetAct
    deontic := .permission fun _ b => b = .government }

/-- ZS čl. 71 st. 2 (quoted above). Condition: the decision lowers the courts' amount. Compliant: only the legislature takes it. ZS čl. 80 st. 2 puts it
before other laws, but not before the ZB, whose own clause is later. -/
def courtsLaw : Norm Measure Body :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := courtsAct,
        gazette := "Službene novine Federacije BiH 38/05, 22/06, 63/10, 72/10 (ispravka), 7/13, 52/14, 85/21", article := "čl. 71 st. 2" }
    enacted := 20050712
    scope := fun s => s.reducesCourts = true
    overrides := fun src => src.act ≠ courtsAct ∧ src.act ≠ budgetAct
    deontic := .duty fun _ b => b = .legislature }

/-- On the proposal of the Ministry of Finance the Government moves money of the Supreme Court of the Federation to a ministry. -/
def witness : Measure :=
  { reducesCourts := true, betweenUsers := true, withinApproved := true, proposedByMinistry := true, executionLawMet := true }

theorem collision : Collide budgetLaw courtsLaw witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
    .government, rfl, fun h => Body.noConfusion h⟩

theorem later : PrevailsBy .posterior budgetLaw courtsLaw :=
  ⟨rfl, rfl, by decide, by decide, by decide⟩

theorem later_clause : PrevailsBy .express budgetLaw courtsLaw :=
  Or.inr ⟨by show _ ≠ _; decide, rfl, rfl⟩

/-- A cut of the courts' amount that no other user receives falls under ZS čl. 71 st. 2 alone. -/
theorem courts_law_not_special : ¬ MoreSpecific courtsLaw budgetLaw :=
  not_moreSpecific_of (t := { witness with betweenUsers := false }) rfl (fun h => Bool.noConfusion h.1)

/-- No rule but a clause of the ZS that reaches the ZB points to the ZS. -/
theorem only_the_clause (ov ov' : Source → Prop) (hov : ¬ ov budgetLaw.source) (β : Basis) :
    ¬ PrevailsBy β { courtsLaw with overrides := ov } { budgetLaw with overrides := ov' } := by
  intro hp
  cases β with
  | specialis => exact courts_law_not_special hp.2.2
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

/-- The later law with the later clause prevails: the Government may decide. -/
theorem settled_for_budget_law : Settled budgetLaw courtsLaw :=
  ⟨⟨.express, rfl, later_clause⟩, only_the_clause _ _ (fun h => h.2 rfl)⟩

theorem not_genuine : ¬ GenuineConflict budgetLaw courtsLaw :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled_for_budget_law) h

/-! ## Controls -/

/-- With neither clause the ZB prevails as the later law. -/
theorem settled_without_clauses :
    Settled { budgetLaw with overrides := fun _ => False } { courtsLaw with overrides := fun _ => False } :=
  ⟨⟨.posterior, rfl, later⟩, only_the_clause _ _ (fun h => h)⟩

/-- The reading not taken: ZS čl. 80 st. 2 also at full strength against the later clause. -/
theorem genuine_if_clauses_cancel :
    GenuineConflict budgetLaw { courtsLaw with overrides := fun src => src.act ≠ courtsAct } :=
  ⟨witness, collision, fun h => h.2 .express (Or.inr ⟨by show _ ≠ _; decide, rfl, rfl⟩), fun h => h.2 .posterior later⟩

/-- The ZS norm cut down to the reallocations ZB čl. 59 st. 3 governs: not its words. -/
def courtsLawOnlyReallocations : Norm Measure Body :=
  { courtsLaw with scope := fun s => s.reducesCourts = true ∧ budgetLaw.scope s }

/-- So cut down it would be the special rule, and the conflict genuine. -/
theorem genuine_if_only_reallocations : GenuineConflict budgetLaw courtsLawOnlyReallocations := by
  have spec : PrevailsBy .specialis courtsLawOnlyReallocations budgetLaw :=
    ⟨rfl, rfl, fun _ h => h.2, { witness with reducesCourts := false }, ⟨rfl, rfl, rfl, rfl⟩, fun h => Bool.noConfusion h.1⟩
  exact ⟨witness,
    ⟨collision.1, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl⟩, collision.2.2⟩,
    fun h => h.2 .specialis spec, fun h => h.2 .posterior later⟩

/-- If a reallocation is no 'izmjena budžeta', ZS čl. 71 st. 2 does not reach it and nothing collides. -/
theorem no_collision_if_formal (s : Measure) :
    ¬ Collide budgetLaw { courtsLaw with scope := fun s => s.reducesCourts = true ∧ s.betweenUsers = false } s := by
  intro h
  have a := h.1.1.1
  have b := h.2.1.1.2
  rw [a] at b
  exact Bool.noConfusion b

end BihLaw.Findings.Bih1987CrossCheck
