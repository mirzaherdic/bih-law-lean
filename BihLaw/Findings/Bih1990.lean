import BihLaw.Defects

/-!
# BIH-1990 (rejected): the Government's opinion on a proposal of a law 'ako Vlada nije predlagač zakona' (FBiH budget law čl. 42 st. 1)

Rejected in MH-1429. Zakon o budžetima u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 102/13 … 6/26; čl. 42 is that of
102/13), čl. 42 st. 1: 'Prijedlozi zakona, uredbi, propisa i drugih akata koje Vlada donosi ili predlaže na donošenje Parlamentu moraju
sadržavati procjenu finansijskih efekata na budžet, kao i mišljenje Vlade, ako Vlada nije predlagač zakona.'

**The two readings.** The candidate let the relative clause 'koje Vlada donosi ili predlaže …' qualify the whole list. A law is passed by
Parliament, so a proposal of a law is then covered only if the Government proposes it, and the closing condition never holds
(`dead_if_clause_covers_all`). The clause stands right after 'drugih akata' and can qualify those words alone: proposals of laws, decrees and
regulations, and of the other acts which the Government passes or proposes. Then a draft law from anyone else is covered and needs the
Government's opinion (`not_dead`).

**Why the second is taken.** The grammar allows both. The sentence itself speaks of laws the Government does not propose, which shows that its
list was not meant to leave them out, and only this reading gives the closing words a use. The FBiH Constitution too speaks of the 'predlagač'
of a law without naming the Government (čl. IV.A.18). A dead rule must be dead on the reading the act itself suggests, and this one is not.
What remains is a loosely placed clause.
-/

namespace BihLaw.Findings.Bih1990

inductive Act where
  | law
  | decree
  | regulation
  | otherAct
  deriving DecidableEq, Repr

/-- A proposal of an act. -/
structure Draft where
  kind : Act
  /-- 'koje Vlada donosi': the Government passes the act. Parliament passes laws. -/
  governmentPasses : Bool
  /-- 'predlaže na donošenje Parlamentu': the Government is the proposer. -/
  governmentProposes : Bool
  /-- A law is never passed by the Government. -/
  lawByParliament : kind = .law → governmentPasses = false

/-- Which words of the list 'koje Vlada donosi ili predlaže na donošenje Parlamentu' qualifies. -/
inductive Clause where
  | otherActsOnly
  | wholeList
  deriving DecidableEq, Repr

/-- The proposals čl. 42 st. 1 covers. -/
def covered : Clause → Draft → Prop
  | .otherActsOnly, d => d.kind = .otherAct → d.governmentPasses = true ∨ d.governmentProposes = true
  | .wholeList, d => d.governmentPasses = true ∨ d.governmentProposes = true

/-- The second duty of čl. 42 st. 1: the proposal contains the Government's opinion, 'ako Vlada nije predlagač zakona'. Conduct: whether it
contains it. -/
def opinionRule (c : Clause) : Norm Draft Bool :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o budžetima u Federaciji Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 102/13, 9/14 (ispravka), 13/14, 8/15, 91/15, 102/15, 104/16, 5/18, 11/19, 99/19, 25a/22, 7/25, 6/26",
        article := "čl. 42 st. 1" }
    enacted := 20140102
    scope := fun d => covered c d ∧ d.kind = .law ∧ d.governmentProposes = false
    deontic := .duty fun _ containsOpinion => containsOpinion = true }

/-- A draft law that someone other than the Government proposes. -/
def draftOfAnother : Draft :=
  { kind := .law, governmentPasses := false, governmentProposes := false, lawByParliament := fun _ => rfl }

/-- The rejection: with the clause on 'drugih akata' only, a draft law of another proposer meets every condition. -/
theorem not_dead : ¬ DeadRule (opinionRule .otherActsOnly) :=
  not_deadRule_of_scope (s := draftOfAnother) ⟨fun h => Act.noConfusion h, rfl, rfl⟩

/-- The candidate's reading: with the clause on the whole list the condition can never hold. -/
theorem dead_if_clause_covers_all : DeadRule (opinionRule .wholeList) := by
  intro d ⟨hc, hl, hp⟩
  cases hc with
  | inl h => exact Bool.noConfusion ((d.lawByParliament hl).symm.trans h)
  | inr h => exact Bool.noConfusion (hp.symm.trans h)

end BihLaw.Findings.Bih1990
