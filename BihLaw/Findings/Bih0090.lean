import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0090: extraordinary general meeting of an FBiH bank: two thirds for every step (ZoB čl. 44 st. 7) vs a simple majority for matters other than čl. 45 st. 1 tač. a, f, h and i (ZoB čl. 45 st. 2)

Zakon o bankama (Službene novine Federacije BiH 27/17, 22/25, 59/26; the corpus's rebuild, no official
consolidated text; neither amendment touched čl. 44 or 45). Formalized in MH-122: the collision is real,
but **settled** by *lex specialis*, so the candidate is rejected.

Čl. 45 st. 2 fixes the majority for every resolution of the general meeting on the competences of
st. 1: two thirds of the represented shares for tač. a, f, h and i, a simple majority 'u ostalim
slučajevima'. Čl. 44, headed 'Vanredno zasjedanje skupštine', sets the rules of extraordinary meetings:
who may ask for one (st. 1–2), notice (st. 3, 6), who votes (st. 4–5), and in st. 7 its own quorum (50 %
of all voting shares, where čl. 43 st. 8 asks 'više od 50%') and its own majority: 'Bilo koji korak
poduzet na vanrednoj skupštini mora biti odobren od dvije trećine zastupljenih dionica.' At an
extraordinary meeting that elects a supervisory board member (čl. 45 st. 1 tač. k) with 60 % of the
represented shares, the two collide: adopted under čl. 45 st. 2, not adopted under čl. 44 st. 7.

Modelling choices.
* Situation: one resolution on a competence of čl. 45 st. 1, at a meeting of a bank with more than one
  shareholder (in a single-shareholder bank the shareholder exercises the meeting's powers, čl. 43
  st. 13), held with its quorum: whether the meeting is extraordinary, whether the matter is one of
  tač. a, f, h, i, the represented shares and the shares voting for.
* Conduct: whether the voting committee (čl. 43 st. 10) declares the resolution adopted.
* Čl. 45 st. 2 is **one** norm: the paragraph fixes the required majority for every resolution of the
  meeting, by matter; its two clauses are the two values of one rule, not two rules. Its scope is every
  resolution; the matter enters only the required majority. Čl. 44 st. 7 governs the same resolutions
  when the meeting is extraordinary. Its scope is strictly narrower, so *lex specialis* settles the
  collision in its favour (`settled`); nothing in either article yields or overrides.
* The reading on which the candidate was proposed splits čl. 45 st. 2 into its clauses and takes the
  second ('u ostalim slučajevima') as a norm whose scope is the other matters; then the scopes cross
  (extraordinary meetings on every matter, every meeting on other matters) and the collision is
  genuine (`split_reading_genuine`). That reading makes the list of matters, which only grades the
  majority, a condition of the norm, and so lets the residual clause of the general majority rule
  compete with the rule written for extraordinary meetings; it is not taken.
-/

namespace BihLaw.Findings.Bih0090

/-- A resolution of the general meeting on a competence of čl. 45 st. 1. -/
structure Resolution where
  /-- The meeting is an extraordinary meeting (čl. 44). -/
  extraordinary : Bool
  /-- The matter is one of čl. 45 st. 1 tač. a, f, h, i (statute, profit and dividend, status changes
  and winding up, transactions above 33 % of assets). -/
  qualified : Bool
  /-- Shares represented at the meeting. -/
  represented : Nat
  /-- Represented shares voting for. -/
  inFavour : Nat
  deriving Repr

/-- Conduct: the voting committee declares the resolution adopted. -/
abbrev Declared := Bool

def lawSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o bankama",
    gazette := "Službene novine Federacije BiH 27/17, 22/25, 59/26", article }

/-- Two thirds of the represented shares. -/
abbrev twoThirds (r : Resolution) : Prop := 2 * r.represented ≤ 3 * r.inFavour

/-- More than half of the represented shares. -/
abbrev simpleMajority (r : Resolution) : Prop := r.represented < 2 * r.inFavour

/-- ZoB čl. 45 st. 2: "Skupština banke odlučuje 2/3 većinom zastupljenih dionica o nadležnostima iz
stava (1) tač. a), f), h) i i) ovog člana, a natpolovičnom većinom zastupljenih dionica u ostalim
slučajevima."

Conditions encoded: a resolution on a competence of st. 1 (the situation type), at any meeting.
Compliant: declared adopted exactly when it has the majority the paragraph requires for its matter. -/
def majorityRule : Norm Resolution Declared :=
  { source := lawSource "čl. 45 st. 2"
    scope := fun _ => True
    deontic := .duty fun r adopted =>
      (adopted = true ↔ (if r.qualified then twoThirds r else simpleMajority r)) }

/-- ZoB čl. 44 st. 7, second sentence: "Bilo koji korak poduzet na vanrednoj skupštini mora biti
odobren od dvije trećine zastupljenih dionica."

Conditions encoded: the meeting is extraordinary ('na vanrednoj skupštini'); 'bilo koji korak': every
resolution, whatever the matter. Compliant: not declared adopted without two thirds. -/
def extraordinaryRule : Norm Resolution Declared :=
  { source := lawSource "čl. 44 st. 7"
    scope := fun r => r.extraordinary = true
    deontic := .duty fun r adopted => adopted = true → twoThirds r }

/-- Witness: an extraordinary meeting elects a supervisory board member (čl. 45 st. 1 tač. k, not
among tač. a, f, h, i); 60 of 100 represented shares vote for. -/
def witness : Resolution :=
  { extraordinary := true, qualified := false, represented := 100, inFavour := 60 }

/-- The collision is real: čl. 45 st. 2 requires the election to be declared adopted, čl. 44 st. 7
forbids it. -/
theorem collide : Collide majorityRule extraordinaryRule witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl rfl, ?_⟩
  intro adopted ⟨h45, h44⟩
  have hmaj : simpleMajority witness := by decide
  have hnot : ¬ twoThirds witness := by decide
  have hadopted : adopted = true := by
    have := h45.2
    simp only [witness, Bool.false_eq_true, if_false] at this
    exact this hmaj
  exact hnot (h44 hadopted)

/-- Čl. 44 st. 7 is strictly narrower than čl. 45 st. 2: every extraordinary resolution is a
resolution, and an annual meeting's resolution is not extraordinary. -/
theorem moreSpecific : MoreSpecific extraordinaryRule majorityRule :=
  ⟨fun _ _ => trivial,
    ⟨{ extraordinary := false, qualified := false, represented := 100, inFavour := 60 }, trivial,
      show ¬ (false = true) by decide⟩⟩

/-- The collision is settled: within one act, rank and legal order, čl. 44 st. 7, the rule written
for extraordinary meetings, prevails over the general majority rule of čl. 45 st. 2 (*lex specialis*);
neither article has a clause on priority. At an extraordinary meeting every resolution needs two
thirds of the represented shares. -/
theorem settled : Settled extraordinaryRule majorityRule :=
  settled_specialis_within_act rfl rfl rfl moreSpecific
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Hence no situation is a genuine conflict of the two. -/
theorem not_genuine (r : Resolution) : ¬ GenuineConflictAt majorityRule extraordinaryRule r :=
  not_genuine_of_settled (Or.inr settled)

/-! ## The reading not taken -/

/-- Čl. 45 st. 2, second clause alone, as the candidate read it: a norm whose scope is the matters
other than tač. a, f, h, i. -/
def residualClause : Norm Resolution Declared :=
  { source := lawSource "čl. 45 st. 2"
    scope := fun r => r.qualified = false
    deontic := .duty fun r adopted => (adopted = true ↔ simpleMajority r) }

/-- On the split reading the scopes cross (an extraordinary meeting amending the statute; an annual
meeting electing a board member) and the collision would be genuine. Recorded to show what the
rejection rests on: reading čl. 45 st. 2 as one majority rule (`settled`). -/
theorem split_reading_genuine : GenuineConflict residualClause extraordinaryRule := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, ?_⟩,
    unsettled_within_act_of_incomparable rfl ?_ ?_
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · intro adopted ⟨h45, h44⟩
    have hmaj : simpleMajority witness := by decide
    have hnot : ¬ twoThirds witness := by decide
    exact hnot (h44 (h45.2 hmaj))
  · exact not_moreSpecific_of
      (t := { extraordinary := false, qualified := false, represented := 1, inFavour := 1 })
      (show false = false from rfl) (show ¬ (false = true) by decide)
  · exact not_moreSpecific_of
      (t := { extraordinary := true, qualified := true, represented := 1, inFavour := 1 })
      (show true = true from rfl) (show ¬ (true = false) by decide)

end BihLaw.Findings.Bih0090
