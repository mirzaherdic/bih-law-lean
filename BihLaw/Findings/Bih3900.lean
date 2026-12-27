import BihLaw.Defeasible

/-!
# BIH-3900 (rejected): own shares of an FBiH joint-stock company: application for their 'opoziv' at once (Zakon o privrednim društvima čl. 217 st. 2) vs twelve months to decide on their sale (čl. 219)

Formalized in MH-2599. Službene novine Federacije BiH 81/15, 75/21; one act, no clause of priority between the articles.

* čl. 217 st. 2: 'Dioničko društvo je dužno, odmah nakon upisa sticanja vlastitih dionica u Registar emitenata, podnijeti prijavu Registru za opoziv stečenih vlastitih dionica.' St. 1 speaks of 'svakom sticanju'.
* čl. 218: 'Dioničko društvo dužno je postupiti u skladu sa odredbama člana 217. ovog zakona i kada je vlastite dionice steklo: a) kao pravni sljednik, ako ih nije prodalo u roku 12 mjeseci od dana sticanja; b) ispunjavanjem obaveze utvrđene zakonom i
  sudskim nalogom …; c) prinudnim izvršenjem potraživanja …; d) od upisnika koji ne ispunjava obavezu plaćanja, ako ih nije prodalo u roku 12 mjeseci od dana sticanja.'
* čl. 219: 'Dioničko društvo je dužno za iznos nominalne vrijednosti stečenih vlastitih dionica smanjiti osnovni kapital i fond rezervi, … u roku 12 mjeseci ili u istom roku donijeti odluku o prodaji vlastitih dionica.'
* čl. 216 st. 2: 'Stečene dionice zaposlenih kojima je to svojstvo prestalo društvo je dužno podijeliti ostalim zaposlenim najkasnije u roku 12 mjeseci nakon sticanja.'

**'Opoziv'** is not defined. The act uses the word for shares that cease to exist: those withdrawn when the capital is reduced (čl. 172 st. 1, 176 st. 2) and those of a company merged into another (čl. 283 st. 3). So a share cancelled in this way cannot
be sold (`Ends`). If it could, nothing would collide (`no_collision_if_shares_survive`).

**Čl. 217 st. 2 is the narrower rule.** Čl. 219 speaks of all acquired own shares. Čl. 217 st. 2 does not reach those of a legal successor and of a subscriber who does not pay while the twelve months for their sale run (čl. 218 tač. a, d). Every
case of čl. 217 st. 2 is a case of čl. 219 and not the reverse, so čl. 217 st. 2 prevails (`settled`). The choice of a sale in čl. 219 keeps its use exactly where čl. 218 itself speaks of a sale within twelve months. Čl. 219's other
choice, to reduce the capital within twelve months, is compatible with the application at once. This is an inference from the act's structure; no clause says it.

**Employees' shares** (čl. 216 st. 2) are one ground of acquisition, so there the duty to share them out is the special rule and prevails over čl. 217 st. 2 (`settled_employees`).

**Readings not taken**: the twelve months of čl. 219 as a condition of the rule, not as the time limit of what it asks (`conflict_if_period_is_condition`); čl. 219 for the acquisitions of čl. 217 alone (`conflict_if_same_cases`). On both the conflict would be genuine.
-/

namespace BihLaw.Findings.Bih3900

open BihLaw

/-- How the company came by its own shares. -/
inductive Ground where
  /-- by decision of the general meeting or the supervisory board (čl. 213, 215) -/
  | decision
  /-- shares of employees who died or left (čl. 216 st. 1) -/
  | employees
  /-- čl. 218 tač. a -/
  | legalSuccessor
  /-- čl. 218 tač. b -/
  | statutoryDuty
  /-- čl. 218 tač. c -/
  | enforcement
  /-- čl. 218 tač. d -/
  | defaultingSubscriber
  deriving DecidableEq, Repr

/-- Own shares the company still holds. -/
structure Holding where
  ground : Ground
  /-- full months since the acquisition -/
  months : Nat
  /-- the acquisition is entered in the Register of Issuers -/
  entered : Bool
  deriving Repr

/-- What becomes of the shares. -/
inductive Fate where
  | givenUp
  | sold
  | sharedOut
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o privrednim društvima", gazette := "Službene novine Federacije BiH 81/15, 75/21", article }

/-- Čl. 217 st. 2 reaches the holding: at once, but for čl. 218 tač. a and d only when the twelve months for a sale have passed. -/
def Holding.Due (s : Holding) : Prop :=
  match s.ground with
  | .legalSuccessor | .defaultingSubscriber => 12 ≤ s.months
  | _ => True

/-- Čl. 217 st. 2 with čl. 218 (quoted above). Conditions: the acquisition is entered; for čl. 218 tač. a and d, the shares were not sold within twelve months. Compliant: the company applies for the 'opoziv' at once, after which, if `ends`, there is no share
left to sell or to share out. -/
def cancellation (ends : Bool) : Norm Holding Fate :=
  { source := src "čl. 217 st. 2, čl. 218"
    enacted := 20151022
    scope := fun s => s.entered = true ∧ s.Due
    deontic := .duty fun _ c => ends = true → c = .givenUp }

/-- Čl. 219 (quoted above), the choice of a sale. Condition: acquired own shares, whatever the ground. Allowed: to sell them, on a decision made within twelve months. -/
def saleChoice : Norm Holding Fate :=
  { source := src "čl. 219"
    enacted := 20151022
    scope := fun _ => True
    deontic := .permission fun _ c => c = .sold }

/-- Čl. 216 st. 2 (quoted above). Condition: employees' shares. Compliant: they are shared out among the other employees. -/
def sharingOut : Norm Holding Fate :=
  { source := src "čl. 216 st. 2"
    enacted := 20151022
    scope := fun s => s.ground = .employees ∧ s.entered = true
    deontic := .duty fun _ c => c = .sharedOut }

/-- A company that bought its own shares by decision of the general meeting seven months ago and wants to sell them. -/
def witness : Holding := { ground := .decision, months := 7, entered := true }

/-- Side by side the two texts collide: čl. 219 lets the company sell, and after the application of čl. 217 st. 2 there is nothing to sell. -/
theorem literal_collision : Collide saleChoice (cancellation true) witness :=
  ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl ⟨rfl, trivial⟩, .sold, rfl, fun h => Fate.noConfusion (h rfl)⟩

/-- Every case of čl. 217 st. 2 is one of čl. 219; the shares of a legal successor in the third month are one of čl. 219 alone. -/
theorem narrower (ends : Bool) : MoreSpecific (cancellation ends) saleChoice :=
  ⟨fun _ _ => trivial, { ground := .legalSuccessor, months := 3, entered := true }, trivial, fun h => absurd (show 12 ≤ 3 from h.2) (by decide)⟩

/-- The rejection: čl. 217 st. 2 prevails as the special rule of the same act. -/
theorem settled : Settled (cancellation true) saleChoice :=
  settled_specialis_within_act rfl rfl rfl (narrower true) (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine : ¬ GenuineConflict saleChoice (cancellation true) :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inr settled) h

/-- For employees' shares čl. 216 st. 2 prevails over čl. 217 st. 2. -/
theorem settled_employees : Settled sharingOut (cancellation true) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun t h => ⟨h.2, by rw [Holding.Due, h.1]; trivial⟩, witness, ⟨rfl, trivial⟩, fun h => Ground.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Controls -/

/-- If the 'opoziv' left the shares in being, both could be honoured. -/
theorem no_collision_if_shares_survive (s : Holding) : ¬ Collide saleChoice (cancellation false) s :=
  fun ⟨_, _, _, _, h⟩ => h fun hf => Bool.noConfusion hf

/-- The reading not taken: the choice exists only while the twelve months run, and that is a condition of the rule. -/
def saleChoiceInPeriod : Norm Holding Fate := { saleChoice with scope := fun s => s.months < 12 }

/-- Then the conditions cross, by the cases after the period, and the conflict is genuine. -/
theorem conflict_if_period_is_condition : GenuineConflict saleChoiceInPeriod (cancellation true) :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl (by show 7 < 12; decide), Norm.applies_of_no_exceptions rfl ⟨rfl, trivial⟩, .sold, rfl, fun h => Fate.noConfusion (h rfl)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { ground := .legalSuccessor, months := 3, entered := true }) (by show 3 < 12; decide)
        (fun h => absurd (show 12 ≤ 3 from h.2) (by decide)))
      (not_moreSpecific_of (t := { witness with months := 13 }) ⟨rfl, trivial⟩ (fun h => absurd (show 13 < 12 from h) (by decide)))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The reading not taken: čl. 219 speaks only of the acquisitions čl. 217 st. 2 reaches. -/
def saleChoiceSameCases : Norm Holding Fate := { saleChoice with scope := (cancellation true).scope }

theorem conflict_if_same_cases : GenuineConflict saleChoiceSameCases (cancellation true) :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, trivial⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, trivial⟩, .sold, rfl, fun h => Fate.noConfusion (h rfl)⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih3900
