import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0876, cross-check (MH-1158)

Second formalization, written without reading `BihLaw.Findings.Bih0876` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1158 and the texts in
`corpus/canton-10/zakon-o-zdravstvenoj-zastiti/` (Narodne novine Hercegbosanske županije 11/05, 10/22) and
`corpus/fbih/zakon-o-zdravstvenoj-zastiti/` (Službene novine Federacije BiH 46/10, 75/13).

**The texts.**

* Cantonal čl. 47 st. 3: "Ako Upravno vijeće ne razriješi ravnatelja iz razloga propisanih u stavku 2. ovog članka u roku od 30
  dana od dana saznanja za neki od ovih razloga, odluku o razrješenju ravnatelja donosi Vlada Županije, na prijedlog
  ministra zdravstva."
* Federal čl. 69 st. 3: "Ako upravni odbor ne razriješi direktora iz razloga propisanih u stavu 2. ovoga člana u roku od 30 dana
  od dana saznanja za neki od razloga, rješenje o razrješenju direktora donosi nadležni ministar zdravstva."; st. 4: "Protiv
  rješenja iz stava 3. ovog člana nije dopuštena žalba, ali se može pokrenuti upravni spor."
* Both st. 2 oblige the board to dismiss on listed grounds. The lists are encoded ground by ground (`Ground`): the federal
  one adds two (the programme of work, an unjustified loss) and asks for 'veću štetu', 'veće smetnje' and an 'unjustified'
  failure to carry out the board's decisions.

**Readings.**

* 'Nadležni ministar zdravstva': for an institution founded by a canton or a municipality this is the cantonal minister
  (federal čl. 57 st. 3 with čl. 53 st. 4 and 5; čl. 66 st. 4). The situations are limited to these institutions for both
  norms alike; the clash would be the same with the federal minister, who is not the Government either.
* The dismissal is one decision with one author. The minister who proposes it to the Government (cantonal law) does not
  issue it; the federal law gives it to the minister alone, as a rješenje open to an administrative dispute.
* 'U roku od 30 dana' has run out when more than 30 days have passed since the board learnt of the ground.
* Cantonal čl. 47 st. 4 and federal čl. 69 st. 5 (hearing the director first) bind the board in both laws and change nothing here.

**The witness.** The director of a hospital founded by the canton has personally asked to be dismissed; 31 days later the board has not
decided.

**Added after the comparison (the norms are as written blind).** `Ground` is coarser than the articles in two places, which the first
module separates: the board's decisions not carried out with a justification are a ground of the cantonal list only (here
under `breachOfRules`), and an irregularity in the director's work found by the inspection, short of a breach, is one of the
federal list only (here under `inspectionFinding`). The witness's ground is on both lists, so the theorem does not depend on it.
-/

namespace BihLaw.Findings.Bih0876CrossCheck

open BihLaw

/-- The grounds of cantonal čl. 47 st. 2 and federal čl. 69 st. 2. -/
inductive Ground where
  /-- 'ako ravnatelj to osobno zahtijeva' / 'direktor to lično zahtijeva' -/
  | ownRequest
  /-- a ground ending employment under special or labour rules (both) -/
  | employmentEnds
  /-- contractual duties towards the health insurance institutes not met (both) -/
  | insuranceContract
  /-- breach of rules or the institution's acts, or acting against the board's decisions (both) -/
  | breachOfRules
  /-- damage or disruption by careless or irregular work, greater damage or disruption ('veća šteta', 'veće smetnje') -/
  | greaterDamage
  /-- the same, but the damage or disruption is not a greater one (cantonal law only) -/
  | lesserDamage
  /-- a breach established by the health inspection (both) -/
  | inspectionFinding
  /-- the board's programme of work and development not carried out (federal law only) -/
  | programme
  /-- an unjustified loss in the institution's activity (federal law only) -/
  | unjustifiedLoss
  deriving DecidableEq, Repr

def Ground.inCantonList : Ground → Prop
  | .programme | .unjustifiedLoss => False
  | _ => True

def Ground.inFbihList : Ground → Prop
  | .lesserDamage => False
  | _ => True

inductive Founder where
  | canton
  | municipality
  deriving DecidableEq, Repr

/-- A health institution founded by a canton or a municipality; a ground for dismissing its director has arisen. -/
structure Situation where
  founder : Founder
  inCanton10 : Bool
  ground : Ground
  /-- days since the board learnt of the ground -/
  daysSinceLearnt : Nat
  /-- the board has dismissed the director on that ground within the time limit -/
  boardDismissed : Bool
  deriving DecidableEq, Repr

inductive Body where
  | governingBoard
  /-- 'Vlada Županije' -/
  | cantonalGovernment
  /-- the cantonal minister of health -/
  | cantonalMinister
  deriving DecidableEq, Repr

/-- What is done: the body that issues the dismissal (none: no dismissal), and on whose proposal. -/
structure Conduct where
  issuedBy : Option Body
  proposedBy : Option Body
  deriving DecidableEq, Repr

def cantonSrc : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o zdravstvenoj zaštiti"
    gazette := "Narodne novine Hercegbosanske županije 11/05, 10/22", article := "čl. 47 st. 3" }

def fbihSrc : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti"
    gazette := "Službene novine Federacije BiH 46/10, 75/13", article := "čl. 69 st. 3" }

/-- Cantonal čl. 47 st. 3: the board has not dismissed within 30 days on a ground of st. 2; the Government of the canton
decides on the minister's proposal. -/
def cantonDismissal : Norm Situation Conduct where
  source := cantonSrc
  enacted := 20051228
  scope s := s.inCanton10 = true ∧ s.ground.inCantonList ∧ s.boardDismissed = false ∧ 30 < s.daysSinceLearnt
  deontic := .duty fun _ c => c.issuedBy = some .cantonalGovernment ∧ c.proposedBy = some .cantonalMinister

/-- Federal čl. 69 st. 3: under the same conditions, on a ground of its own st. 2, the competent minister of health issues the
rješenje. -/
def fbihDismissal : Norm Situation Conduct where
  source := fbihSrc
  enacted := 20100810
  scope s := s.ground.inFbihList ∧ s.boardDismissed = false ∧ 30 < s.daysSinceLearnt
  deontic := .duty fun _ c => c.issuedBy = some .cantonalMinister

def hospitalDirector : Situation :=
  { founder := .canton, inCanton10 := true, ground := .ownRequest, daysSinceLearnt := 31, boardDismissed := false }

/-- The board has let 30 days pass without dismissing a director who asked for it: the cantonal law has the Government
decide, the federal law the minister. The laws are of two legal orders and neither yields. -/
theorem conflict : GenuineConflict cantonDismissal fbihDismissal := by
  refine ⟨hospitalDirector, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, trivial, rfl, by decide⟩,
    Norm.applies_of_no_exceptions rfl ⟨trivial, rfl, by decide⟩, ?_⟩,
    unsettled_of_order_ne (by simp [cantonDismissal, fbihDismissal, cantonSrc, fbihSrc]) (fun h => h) (fun h => h)⟩
  intro c ⟨⟨h1, _⟩, h2⟩
  have h : some Body.cantonalGovernment = some Body.cantonalMinister := h1.symm.trans h2
  cases h

/-- No collision while the board can still act, or once it has dismissed the director. -/
theorem no_clash_before_deadline (s : Situation) (h : s.daysSinceLearnt ≤ 30 ∨ s.boardDismissed = true) :
    ¬ Collide cantonDismissal fbihDismissal s := by
  intro ⟨⟨⟨_, _, hb, hd⟩, _⟩, _⟩
  cases h with
  | inl h => exact absurd hd (Nat.not_lt.mpr h)
  | inr h => rw [h] at hb; cases hb

end BihLaw.Findings.Bih0876CrossCheck
