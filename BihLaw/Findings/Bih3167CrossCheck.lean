import BihLaw.Defeasible

/-!
# BIH-3167, second formalization (MH-2399)

Written from the claim and the articles alone. The state law on the civil service (čl. 14 st. 2 tač. c) binds a servant
to carry out a confirmed unlawful order that is no crime. The later state law on the prohibition of discrimination forbids
everyone to discriminate (čl. 2 st. 2) and protects whoever refuses an order to discriminate (čl. 18).

The result turns on how the ban's conditions are read, and the articles do not say which reading is meant:

* **general limit** (`conflict`): čl. 2 st. 2 states whom and where the ban binds ('na sve javne organe kao i na sva fizička
  ili pravna lica … u svim oblastima'); that it is about discrimination is what it forbids, not when it applies. The order
  rule is then strictly narrower and earlier, the ban general and later: the rules point opposite ways.
* **rule for discriminatory acts** (`settled_if_rule_for_discriminatory_acts`): the ban governs only acts that
  discriminate. The conditions then cross, and the later law prevails. Čl. 18, which names the refusal of an order to
  discriminate ('odbila nalog za diskriminatornim postupanjem'), speaks for this reading.
-/

namespace BihLaw.Findings.Bih3167CrossCheck

/-- A person who has been told to treat somebody in a certain way, in any area of life. -/
structure Situation where
  /-- "Državni službenik" of an institution of BiH (civil service law čl. 1, not a person of čl. 4). -/
  civilServant : Bool
  /-- "naredbu za koju se pretpostavlja da je nezakonita" (st. 2). -/
  orderPresumedUnlawful : Bool
  /-- The servant pointed out the unlawfulness (tač. a). -/
  objected : Bool
  /-- The order was repeated and confirmed in writing (tač. b, c). -/
  confirmed : Bool
  /-- Carrying it out would be a crime (tač. c). Age is not among the grounds of čl. 145 st. 1 of the state criminal code. -/
  crime : Bool
  /-- What is ordered is worse treatment on a ground of čl. 2 st. 1 of the discrimination law, here age ('starosna dob'). -/
  worseOnProtectedGround : Bool
  /-- The treatment is a statutory measure with an objective and reasonable justification, or one of the measures of
  čl. 5 tač. a to h with a legitimate aim and in proportion. -/
  coveredByArticle5 : Bool
  deriving Repr, DecidableEq

/-- What the person does with the order. -/
structure Conduct where
  carriesOut : Bool
  deriving Repr, DecidableEq

def serviceSource : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o državnoj službi u institucijama Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 12/02, 19/02, 8/03, 35/03, 4/04, 17/04, 26/04, 37/04, 48/05, 2/06, 32/07, 43/09, 8/10, 40/12, 93/17, 18/24"
    article := "čl. 14 st. 2 tač. c" }

def banSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zabrani diskriminacije"
    gazette := "Službeni glasnik BiH 59/09, 66/16"
    article := "čl. 2 st. 2; čl. 4 st. 5" }

/-- Čl. 14 st. 2: "Ako državni službenik primi naredbu za koju se pretpostavlja da je nezakonita, postupa na slijedeći
način: a) skreće pažnju izdavaocu naredbe na njenu nezakonitost; b) ako izdavalac naredbe ponovi naredbu, državni
službenik zatražit će pismenu potvrdu …; c) ako je naredba potvrđena, državni službenik obavještava o naredbi neposredno
nadređenog izdavaocu naredbe i prinuđen je da je izvrši, osim ako naredba ne predstavlja krivično djelo." The exception
stands in the same sentence, so it is a condition here. Law of 2002; of čl. 14, 18/24 changed st. 1 only. -/
def carryOut : Norm Situation Conduct :=
  { source := serviceSource
    enacted := 20020802
    scope := fun s => s.civilServant = true ∧ s.orderPresumedUnlawful = true ∧ s.objected = true ∧
      s.confirmed = true ∧ s.crime = false
    deontic := .duty fun _ c => c.carriesOut = true }

/-- Čl. 5: justified differences are not discrimination. -/
def article5 : Exception Situation :=
  { source := { banSource with article := "čl. 5" }, holds := fun s => s.coveredByArticle5 = true }

/-- The ban as a general limit. Čl. 2 st. 2: "Zabrana diskriminacije primjenjuje se na sve javne organe kao i na sva
fizička ili pravna lica, i u javnom i u privatnom sektoru, u svim oblastima": it governs every person of the situation
type. Čl. 4 st. 5 makes helping others discriminate a form of it. In force 5. 8. 2009. Čl. 24 st. 1 ('u postupcima po
ovom zakonu') does not reach what a servant does with an order, so `overrides` is empty. -/
def ban : Norm Situation Conduct :=
  { source := banSource
    enacted := 20090805
    scope := fun _ => True
    exceptions := [article5]
    deontic := .duty fun s c => s.worseOnProtectedGround = true → c.carriesOut = false }

/-- The other reading: a rule for discriminatory acts (or orders to discriminate) only. -/
def banOnDiscriminatoryActs : Norm Situation Conduct :=
  { ban with scope := fun s => s.worseOnProtectedGround = true }

/-- A civil servant is ordered to put the applications of older persons aside, objects, and gets the order confirmed in
writing; it is no crime and nothing justifies it. -/
def witness : Situation :=
  { civilServant := true, orderPresumedUnlawful := true, objected := true, confirmed := true, crime := false
    worseOnProtectedGround := true, coveredByArticle5 := false }

/-- **BIH-3167**, with the ban as a general limit. The servant must carry the order out (čl. 14 st. 2 tač. c) and must
not (čl. 2 st. 2). The order rule is the special one, the ban the later one, and neither is settled. -/
theorem conflict : GenuineConflict carryOut ban := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl⟩, ⟨trivial, ?_⟩, ?_⟩,
    unsettled_specialis_posterior ⟨rfl, rfl, fun _ _ => trivial, { witness with civilServant := false }, trivial, ?_⟩
      ⟨rfl, rfl, by decide, by decide, by decide⟩⟩
  · intro e he
    cases he with
    | head => intro h; exact absurd h (show ¬ (false = true) by decide)
    | tail _ h => cases h
  · intro c h
    have h1 : c.carriesOut = true := h.1
    have h2 : c.carriesOut = false := h.2 rfl
    rw [h1] at h2; cases h2
  · intro h; exact absurd h.1 (show ¬ (false = true) by decide)

/-- On the other reading the later law prevails: the order rule also covers orders unlawful for another reason, so it is
not the narrower norm. -/
theorem settled_if_rule_for_discriminatory_acts : Settled banOnDiscriminatoryActs carryOut := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis =>
    have h : ({ witness with worseOnProtectedGround := false } : Situation).worseOnProtectedGround = true :=
      hp.2.2.1 { witness with worseOnProtectedGround := false } ⟨rfl, rfl, rfl, rfl, rfl⟩
    cases h
  | posterior => exact absurd hp.2.2.2.2 (show ¬ (20090805 < 20020802) by decide)
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨_, h, _⟩ | h
    · exact absurd h (show ¬ Rank.Above .law .law by decide)
    · exact absurd h (show ¬ (Rank.law = .constitution) by decide)
    · exact h
  | express =>
    rcases hp with h | ⟨h, _⟩
    · exact h
    · exact h

theorem no_conflict_if_rule_for_discriminatory_acts : ¬ GenuineConflict carryOut banOnDiscriminatoryActs :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inr settled_if_rule_for_discriminatory_acts) h

/-- Control: an order whose execution is a crime binds nobody. -/
theorem no_conflict_if_crime (s : Situation) (h : s.crime = true) : ¬ GenuineConflictAt carryOut ban s := by
  intro hg
  have h' : s.crime = false := hg.1.1.1.2.2.2.2
  rw [h] at h'; cases h'

end BihLaw.Findings.Bih3167CrossCheck
