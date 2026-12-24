import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1761 (rejected): police officer of Tuzlanski kanton finally found to have a security obstacle: the employment ends (čl. 130 st. 1 tač. n) vs the officer is surplus, to be moved or offered early retirement first (čl. 74)

Formalized in MH-1276. TK Zakon o policijskim službenicima:

* čl. 130 st. 1: 'Radni odnos policijskog službenika prestaje: … h) zbog prekobrojnosti policijskih službenika; … n) kada je konačnom odlukom nadležnog
  organa utvrđeno postojanje sigurnosne smetnje za pristup tajnim podacima sukladno Zakonu o zaštiti tajnih podataka.' St. 3: the director issues the
  decision.
* čl. 74 st. 1: 'Prekobrojnost policijskih službenika se može pojaviti isključivo u slučaju: a) reorganizacije Uprave policije; b) smanjenja obima
  poslova Uprave policije; c) kada je konačnom odlukom nadležnog organa utvrđeno postojanje sigurnosne smetnje za pristup tajnim podacima …'
* čl. 74 st. 2: 'Ravnatelj Uprave policije može proglasiti policijskog službenika prekobrojnim samo onda kada taj policijski službenik ne može biti
  interno premješten prema članku 70. ovog zakona.'
* čl. 74 st. 3: 'Policijski službenik koji je proglašen prekobrojnim može biti premješten na upražnjeno radno mjesto s istim činom u drugi policijski
  organ u Bosni i Hercegovini.'
* čl. 74 st. 4: 'Ukoliko ne postoji mogućnost premještaja, policijskom službeniku koji je proglašen prekobrojnim će biti ponuđeno prijevremeno
  umirovljenje sukladno zakonu.' St. 5: 'Ukoliko ne postoji mogućnost prijevremenog umirovljenja, policijski organ će otpustiti policijskog
  službenika koji je proglašen prekobrojnim.'

**Why the finding is rejected.** Tač. n asks only for the finding of an obstacle. Each step of čl. 74 asks for the same finding (st. 1 tač. c) and for
more: no internal post, a declaration of surplus, no transfer, a possible early retirement. So in the case of the obstacle each step is strictly
narrower than tač. n, in one act, and prevails as the special rule (`offer_settled`, `declare_settled`, `transfer_settled`, `internal_settled`).
* The grounds of st. 1 are different facts joined as alternatives, so they are compared one by one (`docs/method/conflicts.md`, MH-1247; BIH-1679).
  Compared as a whole list, čl. 74 would also reach officers without an obstacle, neither rule would be narrower, and the pair would be genuine
  (`conflict_if_whole_list`).
* The result fits the act. If tač. n ended the employment at once in every case, čl. 74 st. 1 tač. c would never have an effect. With čl. 74 first, tač. n
  keeps its own cases: no declaration was made (st. 2 says 'može'), or the officer refused the early retirement offered, for which st. 5 has no rule.
  It is also the order of the state law (Zakon o zaštiti tajnih podataka čl. 32 st. 4) to which both provisions refer.
* The collision itself is granted here to the finding: an offer of early retirement and a decision that ends the employment are taken to exclude each
  other. If the decision may follow the offer, there is not even a collision with st. 4.
-/

namespace BihLaw.Findings.Bih1761

open BihLaw

/-- A police officer of the canton (čl. 2) and the facts čl. 74 and 130 name. -/
structure Officer where
  /-- a final decision found a security obstacle (čl. 74 st. 1 tač. c, čl. 130 st. 1 tač. n) -/
  obstacleFinal : Bool
  /-- reorganisation or less work makes the officer's post superfluous (čl. 74 st. 1 tač. a, b) -/
  otherCause : Bool
  /-- the officer can be moved internally under čl. 70 -/
  internalPost : Bool
  /-- the director has declared the officer surplus (čl. 74 st. 2) -/
  declaredSurplus : Bool
  /-- a transfer to another police body is possible (čl. 74 st. 3) -/
  postInOtherBody : Bool
  /-- early retirement is possible (čl. 74 st. 4, 5) -/
  earlyRetirement : Bool
  deriving DecidableEq, Repr

/-- The director's next step. -/
inductive Step where
  | moveInside
  | declareSurplus
  | moveToOtherBody
  | offerRetirement
  | endEmployment
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o policijskim službenicima Tuzlanskog kantona",
    gazette := "Službene novine Tuzlanskog kantona 7/22 – prečišćeni tekst, 17/23, 10/26", article }

/-- Čl. 130 st. 1 tač. n with st. 3. Condition: the obstacle finally found. Compliant: the decision that ends the employment. -/
def ending : Norm Officer Step :=
  { source := src "čl. 130 st. 1 tač. n"
    scope := fun o => o.obstacleFinal = true
    deontic := .duty fun _ c => c = .endEmployment }

/-- Čl. 74 st. 4 with st. 5, in the case of st. 1 tač. c. Conditions: the obstacle; declared surplus; no transfer possible; early retirement
possible. Compliant: the offer. -/
def offer : Norm Officer Step :=
  { source := src "čl. 74 st. 4"
    scope := fun o => o.obstacleFinal = true ∧ o.declaredSurplus = true ∧ o.postInOtherBody = false ∧ o.earlyRetirement = true
    deontic := .duty fun _ c => c = .offerRetirement }

/-- Čl. 74 st. 2 in the case of st. 1 tač. c: an officer who cannot be moved internally may be declared surplus. -/
def declare : Norm Officer Step :=
  { source := src "čl. 74 st. 2"
    scope := fun o => o.obstacleFinal = true ∧ o.internalPost = false
    deontic := .permission fun _ c => c = .declareSurplus }

/-- Čl. 74 st. 3 in the case of st. 1 tač. c: the officer declared surplus may be moved to another police body. -/
def transfer : Norm Officer Step :=
  { source := src "čl. 74 st. 3"
    scope := fun o => o.obstacleFinal = true ∧ o.declaredSurplus = true ∧ o.postInOtherBody = true
    deontic := .permission fun _ c => c = .moveToOtherBody }

/-- Čl. 74 st. 2 with čl. 70 st. 1, in the case of st. 1 tač. c: an internal move, where possible, comes before a declaration of surplus. -/
def internal : Norm Officer Step :=
  { source := src "čl. 74 st. 2"
    scope := fun o => o.obstacleFinal = true ∧ o.internalPost = true
    deontic := .permission fun _ c => c = .moveInside }

/-- An officer with an obstacle, declared surplus, with no transfer possible and early retirement possible. -/
def atOffer : Officer :=
  { obstacleFinal := true, otherCause := false, internalPost := false, declaredSurplus := true, postInOtherBody := false, earlyRetirement := true }

/-- The two rules do collide in the finding's situation; what follows shows that the act orders them. -/
theorem collide : Collide ending offer atOffer :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩,
    fun _ ⟨h₁, h₂⟩ => Step.noConfusion (h₁.symm.trans h₂)⟩

theorem offer_settled : Settled offer ending :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, { atOffer with declaredSurplus := false }, rfl, fun h => Bool.noConfusion h.2.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem declare_settled : Settled declare ending :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, { atOffer with internalPost := true }, rfl, fun h => Bool.noConfusion h.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem transfer_settled : Settled transfer ending :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, atOffer, rfl, fun h => Bool.noConfusion h.2.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem internal_settled : Settled internal ending :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, atOffer, rfl, fun h => Bool.noConfusion h.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- **The rejection**: čl. 74 st. 4 is the special rule and prevails over čl. 130 st. 1 tač. n. -/
theorem not_genuine : ¬ GenuineConflict ending offer :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inr offer_settled) h

/-- The same for the other steps of čl. 74. -/
theorem not_genuine_other_steps :
    ¬ GenuineConflict ending declare ∧ ¬ GenuineConflict ending transfer ∧ ¬ GenuineConflict ending internal :=
  ⟨fun ⟨_, h⟩ => not_genuine_of_settled (Or.inr declare_settled) h,
    fun ⟨_, h⟩ => not_genuine_of_settled (Or.inr transfer_settled) h,
    fun ⟨_, h⟩ => not_genuine_of_settled (Or.inr internal_settled) h⟩

/-- The division not followed: čl. 74 st. 4 for a surplus of any cause in st. 1. -/
def offerWholeList : Norm Officer Step :=
  { offer with scope := fun o => (o.obstacleFinal = true ∨ o.otherCause = true) ∧ o.declaredSurplus = true ∧ o.postInOtherBody = false ∧
      o.earlyRetirement = true }

/-- What the rejection depends on: compared with the whole list, neither rule is narrower and nothing orders them. -/
theorem conflict_if_whole_list : GenuineConflict ending offerWholeList :=
  ⟨atOffer,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl, rfl, rfl⟩,
      fun _ ⟨h₁, h₂⟩ => Step.noConfusion (h₁.symm.trans h₂)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { atOffer with declaredSurplus := false }) rfl fun h => Bool.noConfusion h.2.1)
      (not_moreSpecific_of (t := { atOffer with obstacleFinal := false, otherCause := true }) ⟨Or.inr rfl, rfl, rfl, rfl⟩
        fun h => Bool.noConfusion h)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih1761
