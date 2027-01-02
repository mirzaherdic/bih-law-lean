import BihLaw.Defeasible

/-!
# BIH-4199: no complaint of the buyer of a temporarily confiscated movable (RS rulebook 91/20 čl. 34 st. 5) and the seller's liability for defects (law on obligations čl. 478 st. 1, 486 st. 2)

Formalized in MH-3675.

* **Law on obligations** (ZOO) čl. 478 st. 1: 'Prodavac odgovara za materijalne nedostatke stvari koje je ona imala u času prelaza rizika na kupca, bez obzira na to da li mu je to bilo poznato.' Čl. 486 st. 2: 'Odredba ugovora o ograničenju ili
  isključenju odgovornosti za nedostatke stvari ništava je ako je nedostatak bio poznat prodavcu, a on o njemu nije obavestio kupca, kao i kad je prodavac nametnuo tu odredbu koristeći svoj poseban monopolski položaj.'
* **Rulebook** čl. 34 st. 5: 'Привремено одузета покретна имовина продаје се у виђеном стању, што искључује све накнадне рекламације и приговоре купца упућене Агенцији о питању квалитета и евентуалних недостатака предмета
  продаје.' Čl. 34 covers public sales and sales by direct agreement alike (st. 1).

**Not the case of BIH-4200** (the same words for a lease): the lease chapter has čl. 568, which leaves out leases regulated by special regulations. The sale chapter has no such article, and čl. 121 st. 3 ('ako … nije što drugo
propisano') extends the seller's rules to *other* contracts; to a sale they apply directly. The confiscation law (65/18 čl. 57, 58) says nothing about defects.

**Readings**, each a parameter with a control for the other side:
* `Forced`: čl. 487 frees the owner whose thing is sold 'na prinudnoj javnoj prodaji'. A sale by direct agreement (law 65/18 čl. 58 st. 3, 5; rulebook čl. 64) is not public (taken); by analogy it could cover every forced sale
  (`no_conflict_if_any_forced_sale`).
* `Exclusion`: čl. 34 st. 5 excludes every complaint (taken: 'све', 'евентуалних недостатака'), or only speaks of what can be seen (`no_conflict_if_apparent_only`), or only says what the contract is to contain, so that čl. 486 st. 2 limits it
  (`no_conflict_if_contract_clause`).
-/

namespace BihLaw.Findings.Bih4199

/-- A sale of a movable that turns out to have a defect. -/
structure Sale where
  /-- The Agency sells a temporarily confiscated movable. -/
  agencySale : Bool
  /-- It is a forced public sale (čl. 487), not one by direct agreement. -/
  forcedPublic : Bool
  /-- The thing had the defect when the risk passed (čl. 478 st. 1). -/
  defectAtTransfer : Bool
  /-- The defect is negligible (čl. 478 st. 3). -/
  negligible : Bool
  /-- The buyer knew it or could not have failed to know it at the conclusion (čl. 480). -/
  apparent : Bool
  /-- The buyer gave notice in time, within six months of the delivery (čl. 481, 482). -/
  noticeInTime : Bool
  /-- The seller knew the defect. -/
  sellerKnew : Bool
  /-- The seller told the buyer of it. -/
  sellerTold : Bool
  /-- The contract excludes the liability (čl. 486 st. 1). -/
  excluded : Bool
  /-- The seller imposed the exclusion by a special monopoly position (čl. 486 st. 2). -/
  monopoly : Bool

/-- Whether the seller answers for the defect when the buyer complains (`true`) or turns the complaint away. -/
abbrev Answers := Bool

inductive Forced where
  | publicOnly
  | anyForcedSale
  deriving Repr, DecidableEq

inductive Exclusion where
  | everyComplaint
  | apparentOnly
  | contractClause
  deriving Repr, DecidableEq

def zoo (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o obligacionim odnosima",
    gazette := "Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni glasnik Republike Srpske 17/93, 3/96, 39/03, 74/04", article }

/-- Čl. 486 st. 2: an exclusion in the contract is void. -/
def Void (s : Sale) : Prop := (s.sellerKnew = true ∧ s.sellerTold = false) ∨ s.monopoly = true

/-- Čl. 487: 'Imalac čija je stvar prodata na prinudnoj javnoj prodaji ne odgovara za nedostatke stvari.' On `.anyForcedSale`, every sale by the Agency. -/
def forcedSale (f : Forced) : Exception Sale :=
  { source := zoo "čl. 487", holds := fun s => s.forcedPublic = true ∨ (f = .anyForcedSale ∧ s.agencySale = true) }

/-- Čl. 478 st. 1 with čl. 486 st. 2 (quoted above).

Conditions encoded: a defect at the transfer of risk; not negligible (čl. 478 st. 3); not apparent to the buyer (čl. 480 st. 1, 2; st. 3, a seller who declared the thing sound, is left out and the witness does not touch it); notice in time
(čl. 481, 482), which a seller who knew the defect cannot invoke (čl. 485); no valid exclusion (čl. 486 st. 1, 2). Exception: čl. 487. -/
def sellerAnswers (f : Forced) : Norm Sale Answers :=
  { source := zoo "čl. 478 st. 1, čl. 486 st. 2"
    scope := fun s => s.defectAtTransfer = true ∧ s.negligible = false ∧ s.apparent = false ∧
      (s.noticeInTime = false → s.sellerKnew = true) ∧ (s.excluded = true → Void s)
    exceptions := [forcedSale f]
    deontic := .duty fun _ c => c = true }

/-- Rulebook čl. 34 st. 5 (quoted above). Condition: a temporarily confiscated movable sold by the Agency; on the two other readings also an apparent defect, or a valid clause of the contract. -/
def noComplaint (x : Exclusion) : Norm Sale Answers :=
  { source :=
      { jurisdiction := .rs, rank := .bylaw, act := "Pravilnik o načinu obavljanja poslova upravljanja oduzetom imovinom",
        gazette := "Službeni glasnik Republike Srpske 91/20", article := "čl. 34 st. 5" }
    scope := fun s => s.agencySale = true ∧ (x = .apparentOnly → s.apparent = true) ∧
      (x = .contractClause → s.excluded = true ∧ ¬ Void s)
    deontic := .duty fun _ c => c = false }

/-- A car nobody bought at two public sales is sold by direct agreement 'у виђеном стању'; the Agency's service found a cracked engine block and the Agency said nothing. -/
def witness : Sale :=
  { agencySale := true, forcedPublic := false, defectAtTransfer := true, negligible := false, apparent := false,
    noticeInTime := true, sellerKnew := true, sellerTold := false, excluded := true, monopoly := false }

/-- After two public sales without a buyer, the Agency sells a temporarily confiscated car by direct agreement, as seen. The inspection after the takeover (rulebook čl. 10 st. 2) showed a hidden defect of the engine; the Agency does not mention
it. The buyer finds it and complains in time. Under the law the seller answers, and the exclusion in the contract is void; under the rulebook the Agency turns every complaint away. The rulebook ranks below the law, so no reconciling rule
decides. -/
theorem conflict : GenuineConflict (sellerAnswers .publicOnly) (noComplaint .everyComplaint) := by
  refine ⟨witness, ⟨⟨⟨rfl, rfl, rfl, fun _ => rfl, fun _ => .inl ⟨rfl, rfl⟩⟩, ?_⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, fun e => Exclusion.noConfusion e, fun e => Exclusion.noConfusion e⟩,
    fun _ h => Bool.noConfusion (h.1.symm.trans h.2)⟩, unsettled_of_rank_ne (by decide) id id⟩
  intro e he hh
  rw [List.mem_singleton.mp he] at hh
  cases hh with
  | inl h => exact Bool.noConfusion h
  | inr h => exact Forced.noConfusion h.1

/-- The law is the norm to apply. -/
theorem law_prevails : PrevailsBy .superior (sellerAnswers .publicOnly) (noComplaint .everyComplaint) :=
  ⟨.inl ⟨rfl, by decide⟩, id⟩

/-- Control: if čl. 487 covered every forced sale, the Agency's sales would be outside the liability. -/
theorem no_conflict_if_any_forced_sale (x : Exclusion) : ¬ GenuineConflict (sellerAnswers .anyForcedSale) (noComplaint x) := by
  intro ⟨s, hg⟩
  exact not_genuine_of_defeated (.inl ⟨forcedSale .anyForcedSale, List.mem_singleton.mpr rfl, .inr ⟨rfl, hg.1.2.1.1.1⟩⟩) hg

/-- Control: if the rulebook only spoke of apparent defects, it would say what čl. 480 says. -/
theorem no_conflict_if_apparent_only (f : Forced) : ¬ GenuineConflict (sellerAnswers f) (noComplaint .apparentOnly) := by
  intro ⟨_, hg⟩
  exact Bool.noConfusion (hg.1.1.1.2.2.1.symm.trans (hg.1.2.1.1.2.1 rfl))

/-- Control: if the rulebook only described a clause of the contract, čl. 486 would decide when it holds. -/
theorem no_conflict_if_contract_clause (f : Forced) : ¬ GenuineConflict (sellerAnswers f) (noComplaint .contractClause) := by
  intro ⟨_, hg⟩
  have h := hg.1.2.1.1.2.2 rfl
  exact h.2 (hg.1.1.1.2.2.2.2 h.1)

/-- Control: on a forced public sale nothing collides. -/
theorem no_collision_on_public_sale (f : Forced) (x : Exclusion) (s : Sale) (h : s.forcedPublic = true) :
    ¬ Collide (sellerAnswers f) (noComplaint x) s :=
  not_collide_of_defeated_left ⟨forcedSale f, List.mem_singleton.mpr rfl, .inl h⟩

end BihLaw.Findings.Bih4199
