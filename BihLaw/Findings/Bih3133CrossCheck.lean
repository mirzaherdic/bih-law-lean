import BihLaw.Defeasible

/-!
# BIH-3133, cross-check (MH-2392)

Second formalization, written without reading `BihLaw.Findings.Bih3133` or the finding's explanation
(docs/method/cross-check.md).

Release (otpust) of a child from citizenship on the request of one parent who was released, where the other
parent is alive, has parental rights, is a citizen of the Federation (so of BiH) and agrees.

* Zakon o državljanstvu Republike Srpske (59/14) čl. 22 st. 1 lists the requests on which the child's citizenship
  ends: both released parents (a); one, if the other is dead, without parental rights, "strani državljanin" or
  stateless (b); one, if the other, "koji je državljanin Republike Srpske, saglasan je" (v); the adopter (g). A
  parent who is a citizen of the Federation is none of these.
* Zakon o državljanstvu BiH (consolidated 22/16) čl. 22 st. 1 tač. c: the child's citizenship ends on the request
  of the one parent if "drugi roditelj, koji je državljanin Bosne i Hercegovine, se slaže".

**One ruling.** The body of the entity decides both: state čl. 31 st. 2 gives it the decisions under čl. 22, and RS
čl. 31 st. 1 the rulings on the end of RS citizenship. The two laws describe the same ruling: state čl. 32 st. 1 and
2 sends the entity's decision to the state Ministry, which checks the conditions of state čl. 22, and RS čl. 33
st. 1 and 2 sends the ruling on RS citizenship to the same Ministry, which returns it if it does not agree with the
state law. Nor can a person be released from one citizenship and keep the other: state čl. 2 st. 1 and čl. 27, RS
čl. 2. So the conduct is whether the ministry grants the request. `no_collision_if_two_rulings` is the control for
the other reading. RS čl. 2 st. 3 (RS citizenship ends with that of BiH) is no exception here: it presupposes that
citizenship of BiH has ended, which itself needs the ruling that RS čl. 22 does not provide for.
-/

namespace BihLaw.Findings.Bih3133CrossCheck

open BihLaw

/-- Who makes the request for the child. -/
inductive Requester where
  | bothParents
  | oneParent
  | adopter
  deriving Repr, DecidableEq

/-- The citizenship of the parent who does not make the request. -/
inductive Citizenship where
  | rs
  | fbih
  /-- citizen of BiH without a declared entity citizenship (state čl. 30 st. 2) -/
  | bihUndeclared
  | foreign
  | stateless
  deriving Repr, DecidableEq

/-- "državljanin Bosne i Hercegovine": state čl. 2 st. 1, all citizens of the entities are citizens of BiH. -/
def Citizenship.ofBih : Citizenship → Bool
  | .rs | .fbih | .bihUndeclared => true
  | .foreign | .stateless => false

/-- A request, made to the competent ministry of Republika Srpska, to release a child who is a citizen of Republika
Srpska (and so of BiH). -/
structure Request where
  childAge : Nat
  /-- "još uvijek živi na teritoriji Republike Srpske", which is territory of BiH -/
  livesInRs : Bool
  /-- "steklo ili kojem je zagarantovano državljanstvo druge države" -/
  foreignAcquiredOrGuaranteed : Bool
  /-- the release would leave the child without any citizenship -/
  wouldBeStateless : Bool
  requester : Requester
  /-- the citizenship of whoever makes the request ended by release; citizenship of RS and of BiH end together
  (RS čl. 2 st. 2 and 3, state čl. 27) -/
  requesterReleased : Bool
  /-- "koji izvršava roditeljske dužnosti" -/
  requesterCaresForChild : Bool
  otherAlive : Bool
  otherHasParentalRights : Bool
  otherCitizenship : Citizenship
  otherAgrees : Bool
  fullAdoption : Bool
  childConsents : Bool
  deriving Repr, DecidableEq

/-- What the ministry does with the request. -/
inductive Ruling where
  | release
  | refuse
  deriving Repr, DecidableEq

/-- The lead-in of čl. 22 st. 1 of both laws: a child under 18 with an acquired or guaranteed foreign citizenship
who still lives in RS (BiH). -/
def Child (s : Request) : Prop :=
  s.childAge < 18 ∧ s.livesInRs = true ∧ s.foreignAcquiredOrGuaranteed = true

/-- St. 2 of čl. 22 of both laws: "Ako je dijete starije od 14 godina", its consent is needed. -/
def Consent (s : Request) : Prop := 14 < s.childAge → s.childConsents = true

/-- RS čl. 22 st. 1 tač. a to g, the requests on which RS citizenship ends by release. -/
def RsListed (s : Request) : Prop :=
  s.requesterReleased = true ∧
    (s.requester = .bothParents ∨
     (s.requester = .oneParent ∧
       (s.otherAlive = false ∨ s.otherHasParentalRights = false ∨
         s.otherCitizenship = .foreign ∨ s.otherCitizenship = .stateless)) ∨
     (s.requester = .oneParent ∧ s.requesterCaresForChild = true ∧
       s.otherCitizenship = .rs ∧ s.otherAgrees = true) ∨
     (s.requester = .adopter ∧ s.fullAdoption = true))

/-- State čl. 22 st. 1 tač. c: "jednog roditelja, koji izvršava roditeljske dužnosti i čije državljanstvo BiH je
izgubljeno otpustom a drugi roditelj, koji je državljanin Bosne i Hercegovine, se slaže". -/
def StatePointC (s : Request) : Prop :=
  s.requester = .oneParent ∧ s.requesterCaresForChild = true ∧ s.requesterReleased = true ∧
    s.otherAlive = true ∧ s.otherCitizenship.ofBih = true ∧ s.otherAgrees = true

def rsSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o državljanstvu Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 59/14", article }

def stateSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)",
    article }

/-- RS čl. 22 st. 1: "Djetetu mlađem od 18 godina koje je steklo ili kojem je zagarantovano državljanstvo druge
države i koje još uvijek živi na teritoriji Republike Srpske, prestaje državljanstvo Republike Srpske otpustom na
zahtjev:" tač. a to g. The list has no 'and in other cases', so on a request that falls under none of its points
citizenship does not end by release, and the ministry refuses it. -/
def notListed : Norm Request Ruling :=
  { source := rsSrc "čl. 22 st. 1 tač. v", scope := fun s => Child s ∧ ¬ RsListed s,
    deontic := .duty fun _ c => c = .refuse }

/-- State čl. 17: citizenship "se ne može izgubiti ako bi lice koje je u pitanju time ostalo bez državljanstva". -/
def statelessness : Exception Request :=
  { source := stateSrc "čl. 17", holds := fun s => s.wouldBeStateless = true }

/-- State čl. 22 st. 1 tač. c with st. 2: "Djetetu mlađem od 18 godina koje je steklo, ili kojem je zagarantirano
sticanje državljanstva druge države, i koje još uvijek živi na teritoriji Bosne i Hercegovine, prestaje državljanstvo
BiH otpustom na zahtjev:" of the parent of tač. c. Citizenship 'prestaje', not 'može prestati': where the
conditions hold the competent body of the entity (čl. 31 st. 2) grants the request. It binds the entity's body:
čl. 1 st. 2, čl. 26. -/
def ends : Norm Request Ruling :=
  { source := stateSrc "čl. 22 st. 1 tač. c", scope := fun s => Child s ∧ StatePointC s ∧ Consent s,
    exceptions := [statelessness],
    deontic := .duty fun _ c => c = .release }

/-- A child of eight, citizen of RS, living in RS, who has acquired a foreign citizenship. The parent who looks after
the child was released from citizenship and asks for the child's release; the other parent is alive, has parental
rights, is a citizen of the Federation and agrees. -/
def witness : Request :=
  { childAge := 8, livesInRs := true, foreignAcquiredOrGuaranteed := true, wouldBeStateless := false,
    requester := .oneParent, requesterReleased := true, requesterCaresForChild := true,
    otherAlive := true, otherHasParentalRights := true, otherCitizenship := .fbih, otherAgrees := true,
    fullAdoption := false, childConsents := false }

/-- The witness falls under state tač. c (a citizen of the Federation is a citizen of BiH) and under no point of the
RS list (that parent is neither a citizen of RS nor 'strani državljanin' nor stateless). One law has the request
granted, the other has no ground to grant it. The laws are of two legal orders and neither gives way, so no
reconciling rule decides. -/
theorem conflict : GenuineConflict notListed ends := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ?_, ⟨?_, ?_⟩, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · exact ⟨by unfold Child; decide, by unfold RsListed; decide⟩
  · exact ⟨by unfold Child; decide, by unfold StatePointC; decide, fun h => absurd h (by decide)⟩
  · intro e he
    cases he with
    | head => intro h; cases h
    | tail _ h => cases h
  · intro c h
    have h₁ : c = .refuse := h.1
    have h₂ : c = .release := h.2
    rw [h₁] at h₂
    cases h₂

/-- Control: if the other parent is a citizen of RS, RS tač. v covers the request too and nothing collides. -/
theorem no_collision_if_other_parent_rs (s : Request) (h : s.otherCitizenship = .rs) :
    ¬ Collide notListed ends s := by
  intro ⟨ha, hb, _⟩
  obtain ⟨_, ⟨hr, hc, hrel, _, _, hag⟩, _⟩ := hb.1
  exact ha.1.2 ⟨hrel, .inr (.inr (.inl ⟨hr, hc, h, hag⟩))⟩

/-! ### Control: two separate rulings -/

/-- The reading not taken: the ministry could release the child from citizenship of BiH in one ruling and refuse the
release from citizenship of RS in another. -/
structure TwoRulings where
  bih : Ruling
  rs : Ruling

/-- On that reading one conduct honours both laws; RS citizenship would then end through RS čl. 2 st. 3. -/
theorem no_collision_if_two_rulings (s : Request) :
    ¬ Collide
      ({ source := notListed.source, scope := notListed.scope,
         deontic := .duty fun _ c => c.rs = .refuse } : Norm Request TwoRulings)
      { source := ends.source, scope := ends.scope, exceptions := ends.exceptions,
        deontic := .duty fun _ c => c.bih = .release } s :=
  fun h => h.2.2 ⟨.release, .refuse⟩ ⟨rfl, rfl⟩

end BihLaw.Findings.Bih3133CrossCheck
