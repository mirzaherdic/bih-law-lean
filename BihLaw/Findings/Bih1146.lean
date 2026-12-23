import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1146: who adopts a kindergarten's annual plan and programme in Hercegovačko-neretvanski kanton: the governing board by 30 September (Zakon o predškolskom odgoju čl. 25 st. 3) vs the educators' council on the director's proposal (čl. 52 st. 3 tač. 5)

Formalized in MH-930.

Zakon o predškolskom odgoju (Narodne novine Hercegovačko-neretvanske županije 5/00):
* čl. 25 st. 1: 'Dječji vrtić obavlja djelatnost temeljem Godišnjeg plana i programa rada koji se donosi za pedagošku
  godinu …'. st. 3: 'Godišnji plan i program rada dužno je donijeti upravno vijeće dječjeg vrtića do 30. rujna za tekuću
  pedagošku godinu.'
* čl. 52 st. 3: 'Odgojiteljsko vijeće sudjeluje u: 1. utvrđivanju prijedloga plana i programa rada dječjeg vrtića, 2.
  praćenju njegova ostvarivanja, … 5. donosi godišnji plan i program rada dječjeg vrtića na prijedlog ravnatelja, i 6.
  obavljanju i drugih stručnih poslova iz svoga djelokruga.'
* čl. 46 st. 2 tač. 2: the director 'predlaže godišnji plan i program rada'.

Modelling choices.
* Situation: a kindergarten in one pedagogical year. Every kindergarten has both bodies (čl. 44 and 52; the names 'upravni
  odbor' and 'odgojiteljski odbor' are allowed variants), and both articles cover private kindergartens too (čl. 50
  excludes only the rules on appointing and dismissing the director and the board).
* Conduct: the adoption of the year's plan: by which body, on which day, and whether on the director's proposal. One plan
  is adopted for a year (čl. 25 st. 1), so its adoption has one author. Two bodies adopting one text in turn is not what
  either article describes: each names one body as the one that adopts ('donijeti', 'donosi').
* The deadline and the director's proposal say how the plan is adopted, not when the article applies, so they are part of
  complying, not of the scope. Both scopes are the same and neither norm is special.
* The reading of item 5 (`Reading`). `.adopts`: the words as printed, a finite verb with its own object and proposer: the
  council adopts the plan. `.takesPart`: the lead-in 'sudjeluje u' governs item 5 as well, so the council only takes part
  in an adoption that is the board's. The conflict rests on the first and does not exist on the second
  (`no_conflict_takesPart`). For the first: the item does not fit the lead-in grammatically, 'na prijedlog ravnatelja'
  describes the body that decides on a proposal, and taking part in preparing the plan is already item 1.
* Framework čl. 27 st. 2 gives the adoption to the board, on the professional council's proposal, and so agrees with
  čl. 25. It does not order two provisions of the cantonal law.
-/

namespace BihLaw.Findings.Bih1146

/-- A kindergarten in one pedagogical year. -/
structure KindergartenYear where
  /-- The year in which the pedagogical year begins. -/
  year : Nat
  /-- In private ownership. -/
  privateOwned : Bool
  deriving Repr

/-- The bodies the two articles name. -/
inductive Body where
  /-- 'upravno vijeće' -/
  | board
  /-- 'odgojiteljsko vijeće' -/
  | educatorsCouncil
  deriving Repr, DecidableEq

/-- The adoption of the year's plan and programme. -/
structure Adoption where
  adopter : Body
  /-- Days after 31 August; 30 September is day 30. -/
  day : Nat
  /-- Adopted on the director's proposal. -/
  onDirectorsProposal : Bool
  /-- The educators' council took part in the procedure. -/
  councilTookPart : Bool
  deriving Repr

/-- The two readings of čl. 52 st. 3 tač. 5. -/
inductive Reading where
  /-- As printed: the council 'donosi' the plan. -/
  | adopts
  /-- Under the lead-in 'sudjeluje u': the council takes part in the adoption. -/
  | takesPart
  deriving Repr, DecidableEq

def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law,
    act := "Zakon o predškolskom odgoju",
    gazette := "Narodne novine Hercegovačko-neretvanske županije 5/00",
    article := article }

/-- Čl. 25 st. 3: 'Godišnji plan i program rada dužno je donijeti upravno vijeće dječjeg vrtića do 30. rujna za tekuću
pedagošku godinu.'

Conditions encoded: none beyond a kindergarten in a pedagogical year. Compliant: the board adopts, by 30 September. -/
def boardAdopts : Norm KindergartenYear Adoption :=
  { source := cantonSource "čl. 25 st. 3"
    scope := fun _ => True
    deontic := .duty fun _ a => a.adopter = .board ∧ a.day ≤ 30 }

/-- Čl. 52 st. 3 tač. 5: 'donosi godišnji plan i program rada dječjeg vrtića na prijedlog ravnatelja'.

Conditions encoded: as čl. 25. Compliant: on `.adopts`, the council adopts, on the director's proposal; on `.takesPart`,
it takes part and the plan is adopted on that proposal. -/
def councilAdopts (r : Reading) : Norm KindergartenYear Adoption :=
  { source := cantonSource "čl. 52 st. 3 tač. 5"
    scope := fun _ => True
    deontic := .duty fun _ a => match r with
      | .adopts => a.adopter = .educatorsCouncil ∧ a.onDirectorsProposal = true
      | .takesPart => a.councilTookPart = true ∧ a.onDirectorsProposal = true }

/-- Witness: a municipal kindergarten in September 2026, when the plan for 2026/27 is due. -/
def witness : KindergartenYear := { year := 2026, privateOwned := false }

/-- On the words as printed: whichever body adopts the plan for 2026/27, the article naming the other is not followed.
Provisions of one act with the same conditions and no clause on priority: genuine. -/
theorem conflict : GenuineConflict boardAdopts (councilAdopts .adopts) :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial,
    fun _ h => Body.noConfusion (h.1.1.symm.trans h.2.1)⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- On the other reading there is no conflict: the board adopts by 30 September on the director's proposal, and the
council takes part. -/
theorem no_conflict_takesPart : ¬ GenuineConflict boardAdopts (councilAdopts .takesPart) :=
  fun ⟨_, ⟨_, _, h⟩, _⟩ =>
    h { adopter := .board, day := 30, onDirectorsProposal := true, councilTookPart := true }
      ⟨⟨rfl, Nat.le_refl 30⟩, rfl, rfl⟩

end BihLaw.Findings.Bih1146
