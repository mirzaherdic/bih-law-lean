import BihLaw.Defeasible

/-!
# BIH-3122, second formalization (MH-2389)

Written from the claim and the articles alone. Zakon o državljanstvu RS čl. 15 st. 1 tač. a and v give a child the
citizenship of Republika Srpska, and with it that of BiH, without residence in BiH. Zakon o državljanstvu BiH čl. 11
st. 1 with čl. 32 st. 2 lets such a child become a citizen only with approved residence in BiH.
-/

namespace BihLaw.Findings.Bih3122CrossCheck

/-- The parent who did not (or did also) become a citizen of Republika Srpska by naturalisation. -/
inductive OtherParent where
  | naturalisedInRs
  | statelessOrUnknownCitizenship
  | other
  deriving Repr, DecidableEq

/-- A child on whose acquisition of the citizenship of RS the ministry of RS decides (RS čl. 31 st. 1; state čl. 31
st. 2); one parent acquired that citizenship by naturalisation. -/
structure Situation where
  age : Nat
  oneParentNaturalisedInRs : Bool
  otherParent : OtherParent
  /-- "stalno nastanjeno u inostranstvu" (RS čl. 15 st. 1 tač. v). -/
  settledAbroad : Bool
  /-- "odobren privremeni ili stalni boravak na teritoriji Bosne i Hercegovine" (state čl. 11 st. 1). -/
  approvedResidenceInBiH : Bool
  /-- The child's consent (RS čl. 15 st. 2; state čl. 11 st. 2). -/
  childConsents : Bool
  /-- The child meets another ground of the state law: descent, birth, adoption (čl. 6 to 8), čl. 9, 10, 12 to 15, 42, or
  a treaty (čl. 5 tač. e). -/
  otherStateGround : Bool
  deriving Repr, DecidableEq

/-- What comes of the decision: whether the child becomes a citizen of RS, and so of BiH (RS čl. 2 st. 1; state
čl. 2 st. 1). One acquisition carries both citizenships. -/
structure Outcome where
  acquires : Bool
  deriving Repr, DecidableEq

def rsSource : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o državljanstvu Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 59/14"
    article := "čl. 15 st. 1 tač. a, v" }

def stateSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)"
    article := "čl. 11 st. 1; čl. 32 st. 2" }

/-- Tač. a: "ako su oba roditelja stekla državljanstvo Republike Srpske prirođenjem". -/
def PointA (s : Situation) : Prop :=
  s.oneParentNaturalisedInRs = true ∧ s.otherParent = .naturalisedInRs

/-- Tač. v: "ako je samo jedan roditelj stekao državljanstvo Republike Srpske prirođenjem, dok je drugi bez
državljanstva ili nepoznatog državljanstva, a dijete je stalno nastanjeno u inostranstvu". -/
def PointV (s : Situation) : Prop :=
  s.oneParentNaturalisedInRs = true ∧ s.otherParent = .statelessOrUnknownCitizenship ∧ s.settledAbroad = true

/-- RS čl. 15 st. 1: "Dijete mlađe od 18 godina stiče državljanstvo Republike Srpske: a) … v) …"; st. 2: "Ako je dijete
navršilo 14 godina života, za sticanje državljanstva potreban je njegov pristanak." Only tač. b asks for residence.
Čl. 33 st. 1 and 2 send the decision to the Ministry of Civil Affairs, which returns it if it is not in accord with the
state law. That is a review of the decision, as in state čl. 32; it does not say that čl. 15 gives way, so `yields` is
left empty (the other reading: `no_conflict_if_review_yields`). -/
def acquisition : Norm Situation Outcome :=
  { source := rsSource
    enacted := 20140719
    scope := fun s => s.age < 18 ∧ (PointA s ∨ PointV s) ∧ (14 ≤ s.age → s.childConsents = true)
    deontic := .duty fun _ c => c.acquires = true }

/-- State čl. 11 st. 1: "Dijete mlađe od 18 godina čiji je jedan roditelj stekao državljanstvo BiH ima pravo da dobije
državljanstvo BiH naturalizacijom ako ono ima odobren privremeni ili stalni boravak na teritoriji Bosne i Hercegovine."
Čl. 32 st. 2 makes this a condition of every entity decision: it takes effect "ukoliko Ministarstvo ne odredi da nisu
ispunjeni uslovi iz čl. 9., 10., 11., …". Citizenship is acquired only "u skladu sa odredbama ovog zakona" (čl. 5), and
entity laws must accord with this law (čl. 1 st. 2). So without residence and without another ground the child must not
become a citizen. A parent naturalised in RS has acquired the citizenship of BiH (čl. 2 st. 1). -/
def noAcquisition : Norm Situation Outcome :=
  { source := stateSource
    scope := fun s => s.age < 18 ∧ (s.oneParentNaturalisedInRs = true ∨ s.otherParent = .naturalisedInRs) ∧
      s.approvedResidenceInBiH = false ∧ s.otherStateGround = false
    deontic := .duty fun _ c => c.acquires = false }

theorem genuineAt (s : Situation) (hr : acquisition.scope s) (hb : noAcquisition.scope s) :
    GenuineConflictAt acquisition noAcquisition s := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl hr, Norm.applies_of_no_exceptions rfl hb, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c h
  have h1 : c.acquires = true := h.1
  have h2 : c.acquires = false := h.2
  rw [h1] at h2
  cases h2

/-- A child of ten who lives abroad, has no residence permit in BiH and was born before both parents were naturalised
in Republika Srpska. -/
def witnessA : Situation :=
  { age := 10, oneParentNaturalisedInRs := true, otherParent := .naturalisedInRs, settledAbroad := true
    approvedResidenceInBiH := false, childConsents := false, otherStateGround := false }

/-- The same child with one naturalised and one stateless parent; the child has a foreign citizenship. -/
def witnessV : Situation := { witnessA with otherParent := .statelessOrUnknownCitizenship }

theorem conflict_point_a : GenuineConflictAt acquisition noAcquisition witnessA :=
  genuineAt _ ⟨by decide, Or.inl ⟨rfl, rfl⟩, by decide⟩ ⟨by decide, Or.inl rfl, rfl, rfl⟩

theorem conflict_point_v : GenuineConflictAt acquisition noAcquisition witnessV :=
  genuineAt _ ⟨by decide, Or.inr ⟨rfl, rfl, rfl⟩, by decide⟩ ⟨by decide, Or.inl rfl, rfl, rfl⟩

/-- **BIH-3122.** The witness is a child of ten living abroad without a residence permit in BiH, born before both
parents were naturalised in Republika Srpska. RS čl. 15 st. 1 tač. a makes it a citizen; state čl. 11 st. 1 with čl. 32
st. 2 does not let it become one. Two legal orders, and no clause by which either norm gives way. -/
theorem conflict : GenuineConflict acquisition noAcquisition := ⟨witnessA, conflict_point_a⟩

/-- Control: with approved residence in BiH the state norm forbids nothing and the two agree. -/
theorem no_conflict_with_residence (s : Situation) (h : s.approvedResidenceInBiH = true) :
    ¬ GenuineConflictAt acquisition noAcquisition s := by
  intro hg
  have h' : s.approvedResidenceInBiH = false := hg.1.2.1.1.2.2.1
  rw [h] at h'
  cases h'

/-- Control: were RS čl. 33 st. 2 a clause by which čl. 15 gives way to the state law, the pair would be settled. -/
theorem no_conflict_if_review_yields :
    ¬ GenuineConflict { acquisition with yields := fun src => src = stateSource } noAcquisition := by
  intro ⟨s, h⟩
  refine h.2.2 ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.1 (show ¬ (Jurisdiction.rs = .state) by decide)
  | posterior => exact absurd hp.1 (show ¬ (Jurisdiction.rs = .state) by decide)
  | superior =>
    rcases hp.1 with ⟨h, _⟩ | ⟨h, _⟩ | h
    · exact absurd h (show ¬ (Jurisdiction.rs = .state) by decide)
    · exact absurd h (show ¬ (Jurisdiction.rs = .state) by decide)
    · exact h
  | express =>
    rcases hp with h | ⟨h, _⟩
    · exact h
    · exact h

end BihLaw.Findings.Bih3122CrossCheck
