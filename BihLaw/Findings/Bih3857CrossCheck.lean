import BihLaw.Defeasible

/-!
# BIH-3857, cross-check (MH-2591)

Second formalization, written without reading `BihLaw.Findings.Bih3857` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim in MH-2591 and the text in
`corpus/state/zakon-o-krivicnom-postupku-bosne-i-hercegovine/`.

**The texts** (Zakon o krivičnom postupku Bosne i Hercegovine):

* čl. 269 st. 1 and 2: "Vještaka mogu angažovati stranke, branitelj i Sud. Troškove vještaka iz stava 1. ovog člana snosi onaj koji ga je angažovao."
* čl. 189 st. 1: "Kad se obustavi krivični postupak ili kad se donese presuda kojom se optuženi oslobađa optužbe ili kojom se optužba odbija, izreći će se u rješenju, odnosno presudi da troškovi krivičnog postupka iz člana 185. stava 2. tačke a) do f) ovog zakona, kao i nužni izdaci optuženog i nužni izdaci i nagrada branitelja padaju na teret budžetskih sredstava, osim u slučajevima određenim u stavu 2. ovog člana."
* čl. 189 st. 2: "Osoba koja je svjesno podnijela lažnu prijavu, snosit će troškove krivičnog postupka." St. 3: a charge rejected for lack of jurisdiction leaves the decision on costs to
  the competent court.
* čl. 185 st. 2 a: "troškove za svjedoke, vještake, tumače i stručne osobe i troškove uviđaja" are costs of the proceedings. St. 1: they are the expenses made in connection with
  the proceedings, from their start to their end.
* čl. 187 st. 1: whatever the outcome, the accused, counsel, the expert and others bear the costs they caused by their
  own fault.
* čl. 188 st. 1: an accused found guilty reimburses the costs.

**Readings.**

* "snosi" in čl. 269 st. 2 is about who bears the cost in the end. The chapter on costs uses the same verb for that
  (čl. 186 st. 1, 187 st. 1, 189 st. 2), and other words for a payment in advance (čl. 185 st. 4). An inference: if čl. 269 st. 2 only
  said who pays first, nothing would collide (`no_collision_if_advance_only`).
* The two rules are compared article by article: čl. 269 st. 2 covers one kind of cost whatever the outcome, čl. 189 st. 1
  many kinds of cost after three outcomes. The conditions cross. If čl. 269 st. 2 were compared with the rules of the chapter
  for all outcomes together (čl. 188 and 189), it would be the narrower rule and prevail (`settled_if_chapter_whole`).
-/

namespace BihLaw.Findings.Bih3857CrossCheck

open BihLaw

/-- How the proceedings ended. -/
inductive Outcome where
  | guilty
  | acquitted
  | chargeRejected
  | discontinued
  deriving DecidableEq

/-- The kinds of cost of čl. 185 st. 2, and the accused's necessary expenses, which čl. 189 st. 1 adds. -/
inductive Item where
  /-- a: experts -/
  | expert
  /-- a: witnesses, interpreters, specialists, inspection of the scene -/
  | otherOfA
  /-- the next five items of the list, up to the one on the inspection of vehicles, blood tests and transport of a body -/
  | transportOfAccused | bringingIn | travelOfOfficials | treatment | technical
  | lumpSum
  | counselFeeAndExpenses
  | injuredParty
  | accusedNecessary
  deriving DecidableEq

/-- Who may engage an expert under čl. 269 st. 1; the parties are the prosecutor and the accused. -/
inductive Engager where
  | prosecutor | accused | counsel | court
  deriving DecidableEq

/-- One expense made in connection with criminal proceedings between their start and end (čl. 185 st. 1). -/
structure Situation where
  outcome : Outcome
  item : Item
  /-- the expert was engaged under čl. 269 st. 1 (at the main trial) -/
  engagedAtTrial : Bool
  engager : Engager
  /-- čl. 187 st. 1: the expense was caused by someone's own fault -/
  causedByFault : Bool
  /-- čl. 189 st. 2: somebody knowingly made a false report -/
  knowinglyFalseReport : Bool
  /-- čl. 189 st. 3: the charge was rejected for lack of jurisdiction -/
  lackOfJurisdiction : Bool
  /-- the amount, in fening -/
  cost : Nat

/-- What each finally bears of the expense, in fening. -/
structure Shares where
  budget : Nat
  accused : Nat
  counsel : Nat
  others : Nat

/-- How the expense is dealt with: who pays first, and who bears it in the end. -/
structure Handling where
  paidFirstByEngager : Bool
  final : Shares

/-- The final shares make up the expense, neither more nor less. -/
def Covers (s : Situation) (c : Handling) : Prop :=
  c.final.budget + c.final.accused + c.final.counsel + c.final.others = s.cost

/-- The share of whoever engaged the expert; the prosecutor and the court are paid from the budget. -/
def engagerShare (s : Situation) (f : Shares) : Nat :=
  match s.engager with
  | .prosecutor | .court => f.budget
  | .accused => f.accused
  | .counsel => f.counsel

/-- čl. 185 st. 2, the items čl. 189 st. 1 names (from a to "f"). -/
def ListedItem : Item → Prop
  | .expert | .otherOfA | .transportOfAccused | .bringingIn | .travelOfOfficials | .treatment | .technical => True
  | _ => False

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o krivičnom postupku Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 36/03, 26/04, 63/04, 13/05, 48/05, 46/06, 76/06, 29/07, 32/07, 53/07, 76/07, 15/08, 58/08, 12/09, 16/09, 93/09, 72/13, 65/18",
    article := article }

/-- čl. 187 st. 1: costs caused by one's own fault are borne by that person "bez obzira na ishod krivičnog postupka". It takes
the expense out of both rules. -/
def ownFault : Exception Situation :=
  { source := src "čl. 187 st. 1", holds := fun s => s.causedByFault = true }

/-- An expert engaged under čl. 269 st. 1, by a party, counsel or the court. -/
def TrialExpert (s : Situation) : Prop := s.item = .expert ∧ s.engagedAtTrial = true

/-- čl. 269 st. 2: "Troškove vještaka iz stava 1. ovog člana snosi onaj koji ga je angažovao." No outcome of the proceedings is named. -/
def engagerBears : Norm Situation Handling :=
  { source := src "čl. 269 st. 2", scope := TrialExpert, exceptions := [ownFault],
    deontic := .duty fun s c => Covers s c ∧ engagerShare s c.final = s.cost }

/-- čl. 189 st. 1: after a discontinuance, an acquittal or a rejected charge, the listed costs, the accused's necessary
expenses and counsel's fee and expenses fall on the budget. Exceptions: st. 2 (named in st. 1), st. 3, and čl. 187. -/
def budgetBears : Norm Situation Handling :=
  { source := src "čl. 189 st. 1",
    scope := fun s => (s.outcome = .discontinued ∨ s.outcome = .acquitted ∨ s.outcome = .chargeRejected) ∧
      (ListedItem s.item ∨ s.item = .accusedNecessary ∨ s.item = .counselFeeAndExpenses),
    exceptions := [
      { source := src "čl. 189 st. 2", holds := fun s => s.knowinglyFalseReport = true },
      { source := src "čl. 189 st. 3",
        holds := fun s => s.outcome = .chargeRejected ∧ s.lackOfJurisdiction = true },
      ownFault],
    deontic := .duty fun s c => Covers s c ∧ c.final.budget = s.cost }

/-- The accused engages an expert at the main trial for 1.000 KM and is acquitted; nobody made a false report and nobody
caused the cost by fault. -/
def witness : Situation :=
  { outcome := .acquitted, item := .expert, engagedAtTrial := true, engager := .accused, causedByFault := false,
    knowinglyFalseReport := false, lackOfJurisdiction := false, cost := 100000 }

theorem witness_engager (e : Engager) : engagerBears.applies { witness with engager := e } := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro x hx
  simp only [engagerBears, List.mem_singleton] at hx
  subst hx
  simp [ownFault, witness]

theorem witness_budget (e : Engager) : budgetBears.applies { witness with engager := e } := by
  refine ⟨⟨Or.inr (Or.inl rfl), Or.inl trivial⟩, ?_⟩
  intro x hx
  simp only [budgetBears, List.mem_cons, List.not_mem_nil, or_false] at hx
  rcases hx with rfl | rfl | rfl <;> simp [ownFault, witness]

/-- Neither article is the narrower one: čl. 269 also covers a conviction, čl. 189 also other costs. -/
theorem unsettled : ¬ Settled engagerBears budgetBears ∧ ¬ Settled budgetBears engagerBears := by
  apply unsettled_within_act_of_incomparable (a := engagerBears) (b := budgetBears) rfl
  · exact not_moreSpecific_of (t := { witness with outcome := .guilty }) ⟨rfl, rfl⟩
      (by simp [budgetBears])
  · exact not_moreSpecific_of (t := { witness with item := .otherOfA }) ⟨Or.inr (Or.inl rfl), Or.inl trivial⟩
      (by simp [engagerBears, TrialExpert])
  all_goals exact fun _ h => h

/-- The acquitted accused falls under čl. 269 st. 2 (they engaged the expert) and under čl. 189 st. 1 (an acquittal, a cost of
item a). The whole 1.000 KM cannot be borne both by the accused and by the budget. -/
theorem conflict : GenuineConflict engagerBears budgetBears := by
  refine ⟨witness, ⟨witness_engager .accused, witness_budget .accused, ?_⟩, unsettled⟩
  intro c ⟨⟨h, ha⟩, _, hb⟩
  simp only [Covers, engagerShare, witness] at h ha hb
  omega

/-- The same where counsel engaged the expert. -/
theorem conflict_counsel : GenuineConflictAt engagerBears budgetBears { witness with engager := .counsel } := by
  refine ⟨⟨witness_engager .counsel, witness_budget .counsel, ?_⟩, unsettled⟩
  intro c ⟨⟨h, ha⟩, _, hb⟩
  simp only [Covers, engagerShare, witness] at h ha hb
  omega

/-! ## Controls -/

/-- An expert engaged by the prosecutor or the court is paid from the budget under both articles. -/
theorem no_collision_public_engager (s : Situation) (h : s.engager = .prosecutor ∨ s.engager = .court) :
    ¬ Collide engagerBears budgetBears s := by
  intro ⟨_, _, hc⟩
  refine hc ⟨true, ⟨s.cost, 0, 0, 0⟩⟩ ⟨⟨rfl, ?_⟩, rfl, rfl⟩
  rcases h with h | h <;> simp [engagerShare, h]

/-- The reading not taken: čl. 269 st. 2 says only who pays the expert first. -/
def engagerAdvances : Norm Situation Handling :=
  { engagerBears with deontic := .duty fun _ c => c.paidFirstByEngager = true }

/-- On that reading the engager pays first, the budget bears the cost in the end, and nothing collides. -/
theorem no_collision_if_advance_only : ¬ GenuineConflict engagerAdvances budgetBears := by
  intro ⟨s, ⟨_, _, hc⟩, _⟩
  exact hc ⟨true, ⟨s.cost, 0, 0, 0⟩⟩ ⟨rfl, rfl, rfl⟩

/-- The rules of the chapter on who bears the listed costs, for all outcomes together: the accused if guilty (čl. 188 st. 1),
otherwise the budget (čl. 189 st. 1). -/
def chapterWhole : Norm Situation Handling :=
  { source := src "čl. 188 st. 1, čl. 189 st. 1", scope := fun s => ListedItem s.item,
    exceptions := budgetBears.exceptions,
    deontic := .duty fun s c => Covers s c ∧
      (if s.outcome = .guilty then c.final.accused = s.cost else c.final.budget = s.cost) }

/-- The comparison not taken: against the chapter as a whole, čl. 269 st. 2 is the special rule and prevails. -/
theorem settled_if_chapter_whole : Settled engagerBears chapterWhole := by
  apply settled_specialis_within_act (a := engagerBears) (b := chapterWhole) rfl rfl rfl
  · refine ⟨?_, { witness with item := .otherOfA }, trivial, by simp [engagerBears, TrialExpert]⟩
    intro t ht
    show ListedItem t.item
    rw [ht.1]
    trivial
  all_goals exact fun _ h => h

end BihLaw.Findings.Bih3857CrossCheck
