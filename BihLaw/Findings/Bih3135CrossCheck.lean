import BihLaw.Defeasible

/-!
# BIH-3135, second formalization (MH-2393): withdrawing a citizenship a child got without the conditions for children

Written without sight of the first module, from the claim and the texts in `corpus/`.

Read: Zakon o državljanstvu RS (59/14) čl. 1, 2, 11–18, 26–28, 31–33, 46; Zakon o državljanstvu BiH (22/16) čl. 1, 2, 9–15, 17,
18, 23, 24, 26, 27, 31, 32, 44; Ustav BiH čl. I st. 7.

**How the two meet.** The RS law withdraws the citizenship of Republika Srpska, the state law that of BiH. Who loses the first and
does not acquire that of the Federation loses the second (state čl. 27, RS čl. 2 st. 2), so the RS withdrawal takes away the
citizenship of BiH, which 'može biti oduzet[o] u slijedećim slučajevima' (čl. 23): a closed list. The entity law must agree with
the state law (čl. 1 st. 2).

**The reading that decides.** Čl. 23 tač. c: 'kada je državljanstvo BiH stečeno …, bez ispunjenja uslova iz čl. 9. i 10.'
* By basis (`state`): it concerns citizenship acquired on čl. 9 or čl. 10 without that article's conditions. For it: čl. 32 st. 2
  of the same law names čl. 9 to 14 one by one where it means them all; and the other reading reaches children who got citizenship lawfully under čl. 11.
* By its words (`stateLiteral`): it concerns every citizenship acquired without those conditions being met. A child never meets
  them (čl. 9 st. 1 tač. a: 18 years; čl. 10 tač. a: five years of marriage), so the ground is there and nothing collides
  (`no_collision_if_literal`). Čl. 11 does not say that it frees the child from čl. 9, as čl. 12 to 15 do for others.
The text does not decide between the two.
-/

namespace BihLaw.Findings.Bih3135CrossCheck

/-- The provision on which citizenship was acquired (state / RS law). -/
inductive AcquiredOn where
  /-- čl. 9 / čl. 11 -/
  | ordinary
  /-- čl. 10 / čl. 12 -/
  | spouse
  /-- čl. 11 / čl. 15 -/
  | child
  deriving DecidableEq

/-- A citizen of Republika Srpska and BiH whose citizenship is examined. -/
structure Situation where
  /-- day of acquisition, YYYYMMDD -/
  day : Nat
  basis : AcquiredOn
  /-- at acquisition -/
  age : Nat
  yearsMarried : Nat
  /-- the conditions of čl. 9 / 11 other than age are met -/
  otherOrdinaryConditions : Bool
  /-- the conditions of čl. 10 / 12 other than the length of the marriage are met -/
  otherSpouseConditions : Bool
  firstParentNaturalized : Bool
  secondParentNaturalized : Bool
  /-- the other parent is stateless or of unknown citizenship -/
  otherParentStateless : Bool
  /-- approved temporary or permanent residence in Republika Srpska -/
  residencePermit : Bool
  livesAbroadPermanently : Bool
  childConsented : Bool
  /-- has the citizenship of another state too -/
  otherCitizenship : Bool
  /-- acquires the citizenship of the Federation -/
  acquiresFbih : Bool
  /-- one of the grounds of state čl. 23 tač. a, b, d, e, f -/
  otherGround : Bool

/-- Whether the citizenship is withdrawn. -/
inductive Conduct where
  | withdraw
  | leave
  deriving DecidableEq

/-! ## Sources -/

def rsSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law
    act := "Zakon o državljanstvu Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 59/14"
    article := article }

def stateSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o državljanstvu Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)"
    article := article }

/-! ## The conditions of acquisition -/

def OrdinaryMet (s : Situation) : Prop := 18 ≤ s.age ∧ s.otherOrdinaryConditions = true

def SpouseMet (s : Situation) : Prop := 5 ≤ s.yearsMarried ∧ s.otherSpouseConditions = true

/-- RS čl. 15: "(1) Dijete mlađe od 18 godina stiče državljanstvo Republike Srpske: a) ako su oba roditelja stekla državljanstvo
Republike Srpske prirođenjem ili b) ako dijete ima odobren privremeni ili stalni boravak na teritoriji Republike Srpske, a jedan
je roditelj stekao državljanstvo Republike Srpske prirođenjem ili v) ako je samo jedan roditelj stekao … prirođenjem, dok je drugi
bez državljanstva ili nepoznatog državljanstva, a dijete je stalno nastanjeno u inostranstvu. (2) Ako je dijete navršilo 14
godina života, … potreban je njegov pristanak." -/
def ChildMet (s : Situation) : Prop :=
  s.age < 18 ∧
  ((s.firstParentNaturalized = true ∧ s.secondParentNaturalized = true) ∨
    (s.residencePermit = true ∧ (s.firstParentNaturalized = true ∨ s.secondParentNaturalized = true)) ∨
    (s.firstParentNaturalized ≠ s.secondParentNaturalized ∧ s.otherParentStateless = true ∧
      s.livesAbroadPermanently = true)) ∧
  (14 ≤ s.age → s.childConsented = true)

/-! ## The norms -/

/-- RS čl. 26 tač. v: "Državljanstvo Republike Srpske može biti oduzeto … ako je državljanstvo Republike Srpske stečeno nakon
stupanja na snagu ovog zakona, a nisu ispunjeni uslovi iz čl. 11, 12, 13, 15, 16. i 28. ovog zakona." Conditions: acquired since
19. 7. 2014 (čl. 46: the eighth day after 11. 7. 2014), as a child, without the conditions of čl. 15; the person does not become
stateless (čl. 18, whose only exception is tač. a). -/
def rs : Norm Situation Conduct :=
  { source := rsSource "čl. 26 tač. v; čl. 15; čl. 18"
    enacted := 20140719
    scope := fun s => 20140719 ≤ s.day ∧ s.basis = .child ∧ ¬ ChildMet s ∧ s.otherCitizenship = true
    deontic := .permission fun _ c => c = .withdraw }

/-- Čl. 23 tač. c read by the basis of acquisition. -/
def GroundC (s : Situation) : Prop :=
  (s.basis = .ordinary ∧ ¬ OrdinaryMet s) ∨ (s.basis = .spouse ∧ ¬ SpouseMet s)

/-- State čl. 23: "Državljanstvo BiH može biti oduzeto u slijedećim slučajevima: … c) kada je državljanstvo BiH stečeno nakon
stupanja na snagu ovog zakona, bez ispunjenja uslova iz čl. 9. i 10." Conditions: citizenship acquired since the law entered into
force (1. 1. 1998), which the withdrawal would end because the person does not acquire the citizenship of the Federation (čl. 27).
Withdrawal is lawful only on a listed ground. -/
def state : Norm Situation Conduct :=
  { source := stateSource "čl. 23; čl. 23 tač. c; čl. 27"
    enacted := 19980101
    scope := fun s => 19980101 ≤ s.day ∧ s.acquiresFbih = false
    deontic := .duty fun s c => c = .withdraw → s.otherGround = true ∨ GroundC s }

/-! ## The conflict, on the reading by basis -/

/-- A child of ten with a foreign citizenship, entered as a citizen in 2020 because one parent had been naturalised, without an
approved residence and with the other parent a citizen of a foreign state; nobody deceived the authority. -/
def witness : Situation :=
  { day := 20200301, basis := .child, age := 10, yearsMarried := 0
    otherOrdinaryConditions := false, otherSpouseConditions := false
    firstParentNaturalized := true, secondParentNaturalized := false, otherParentStateless := false
    residencePermit := false, livesAbroadPermanently := true, childConsented := false
    otherCitizenship := true, acquiresFbih := false, otherGround := false }

/-- The RS law allows the withdrawal; the state law has no ground for it. -/
theorem conflict : GenuineConflict rs state := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ?_, Norm.applies_of_no_exceptions rfl ?_, .withdraw, rfl, ?_⟩,
    unsettled_of_order_ne (by decide) id id⟩
  · refine ⟨by decide, rfl, ?_, rfl⟩
    simp [ChildMet, witness]
  · exact ⟨by decide, rfl⟩
  · intro h
    have h' := h rfl
    simp [GroundC, witness] at h'

/-! ## Control: the literal reading -/

/-- Čl. 23 tač. c read by its words: any citizenship acquired with neither the conditions of čl. 9 nor those of čl. 10 met. -/
def stateLiteral : Norm Situation Conduct :=
  { state with
    deontic := .duty fun s c => c = .withdraw → s.otherGround = true ∨ (¬ OrdinaryMet s ∧ ¬ SpouseMet s) }

/-- On that reading a person who was a child (and so not married for five years) can always lose the citizenship. -/
theorem no_collision_if_literal (s : Situation) (hage : s.age < 18) (hm : s.yearsMarried < 5) :
    ¬ Collide rs stateLiteral s := by
  intro ⟨_, _, c, _, hn⟩
  exact hn fun _ => Or.inr ⟨fun h => absurd h.1 (by omega), fun h => absurd h.1 (by omega)⟩

end BihLaw.Findings.Bih3135CrossCheck
