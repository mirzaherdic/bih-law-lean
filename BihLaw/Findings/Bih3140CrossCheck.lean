import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3140, cross-check (MH-2394)

Second formalization, written without reading `BihLaw.Findings.Bih3140` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2394 and the texts in
`corpus/rs/zakon-o-drzavljanstvu-republike-srpske/` (Službeni glasnik Republike Srpske 59/14) and
`corpus/state/zakon-o-drzavljanstvu-bosne-i-hercegovine/` (Službeni glasnik BiH 22/16, official consolidated text).

**The texts.**

* RS čl. 31 st. 1: "Rješenje o sticanju i prestanku državljanstva Republike Srpske donosi Ministarstvo uprave i lokalne samouprave, s
  tim što se o sticanju državljanstva porijeklom i rođenjem na teritoriji Republike Srpske ne donosi posebno rješenje." RS čl. 19:
  citizenship ends by release, renunciation, withdrawal and international agreement. RS čl. 31 st. 6: the request to renounce is
  filed with the competent RS ministry or through a diplomatic mission. RS čl. 37 st. 3: municipalities decide under čl. 37 st. 1.
* State čl. 31 st. 1: "Odluke o sticanju ili prestanku državljanstva BiH donosi Ministarstvo civilnih poslova Bosne i Hercegovine …, osim
  odluka iz čl. 6., 7., 8., 9., 10., 11., 12., 13., 14., 15., 21., 22. i 42." Renunciation (čl. 19), withdrawal (čl. 23) and
  international agreements (čl. 5 tač. e, čl. 18 tač. d) are not in the list.
* RS čl. 2 st. 2: "Licima kojima prestaje državljanstvo Republike Srpske istovremeno prestaje i državljanstvo Bosne i Hercegovine, osim
  ako ne steknu državljanstvo Federacije Bosne i Hercegovine." State čl. 27 says the same. RS čl. 2 st. 1 and state čl. 2 st. 1:
  every citizen of an entity is thereby a citizen of BiH.

**The reading the theorem rests on.** The two articles name different citizenships. They meet because a decision that ends (or gives)
RS citizenship ends (or gives) that of BiH with it. The state law treats such a decision as one on BiH citizenship: čl. 26
speaks of "Sve odluke o sticanju i prestanku državljanstva BiH koje donose entiteti ili Bosna i Hercegovina" and requires that they be
taken "u skladu sa čl. 31. i 32.", and čl. 31 st. 2 lists the entities' decisions on naturalisation and release, which are RS decisions
on RS citizenship, among the decisions on BiH citizenship. RS čl. 33 st. 2 has the Ministry of Civil Affairs test the RS decisions
against the state law. The other reading (two separate decisions) is the control `no_conflict_if_separate`.
-/

namespace BihLaw.Findings.Bih3140CrossCheck

open BihLaw

inductive Ground where
  /-- by descent or birth (RS čl. 6 to 9; state čl. 6, 7): no separate RS decision -/
  | descentOrBirth
  /-- adoption (RS čl. 10; state čl. 8) -/
  | adoption
  /-- naturalisation in all its forms (RS čl. 11 to 16, 28; state čl. 9 to 14) -/
  | naturalisation
  /-- special interest (RS čl. 17; state čl. 15) -/
  | specialInterest
  | acquisitionByAgreement
  /-- release (RS čl. 20, 22; state čl. 21, 22) -/
  | release
  /-- renunciation (RS čl. 23, 24; state čl. 19) -/
  | renunciation
  /-- withdrawal (RS čl. 26; state čl. 23) -/
  | withdrawal
  | terminationByAgreement
  /-- choice or change of the entity citizenship (RS čl. 29, 30): BiH citizenship is untouched -/
  | changeOfEntity
  /-- RS čl. 37 to 39; state čl. 42 -/
  | transitional
  deriving DecidableEq, Repr

inductive Body where
  | rsMinistry
  | ministryOfCivilAffairs
  | municipality
  | councilOfMinisters
  deriving DecidableEq, Repr

/-- A case on the citizenship of a person in Republika Srpska in which a decision is due. -/
structure Situation where
  ground : Ground
  /-- the person takes the citizenship of the Federation (RS čl. 2 st. 2, state čl. 27) -/
  acquiresFederation : Bool
  /-- a decision on the RS citizenship is due -/
  decisionDue : Bool
  deriving DecidableEq, Repr

/-- The case changes whether the person is a citizen of BiH: it does not on a change of entity, nor where the person ends up a citizen
of the Federation. -/
def ChangesBiH (s : Situation) : Prop := s.ground ≠ .changeOfEntity ∧ s.acquiresFederation = false

/-- Who takes a decision on the RS citizenship and who one that names the BiH citizenship. -/
structure Conduct where
  rsDecision : Option Body
  bihDecision : Option Body
  deriving DecidableEq, Repr

/-- `b` decides on BiH citizenship: in name, or by a decision on RS citizenship that carries it along (RS čl. 2, state čl. 2, 26, 27). -/
def DecidesBiH (s : Situation) (c : Conduct) (b : Body) : Prop :=
  c.bihDecision = some b ∨ (c.rsDecision = some b ∧ ChangesBiH s)

def rsSrc : Source :=
  { jurisdiction := .rs, rank := .law
    act := "Zakon o državljanstvu Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 59/14"
    article := "čl. 31 st. 1" }

def stateSrc : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o državljanstvu Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)"
    article := "čl. 31 st. 1" }

/-- RS čl. 31 st. 1: the decision on acquiring or losing RS citizenship is taken by the Ministry of Administration and Local
Self-Government; none is taken on descent and birth. Exception: čl. 37 st. 3 (municipalities, the transitional cases). -/
def rs : Norm Situation Conduct :=
  { source := rsSrc
    scope := fun s => s.decisionDue = true ∧ s.ground ≠ .descentOrBirth
    exceptions := [{ source := { rsSrc with article := "čl. 37 st. 3" }, holds := fun s => s.ground = .transitional }]
    deontic := .duty fun _ c => c.rsDecision = some .rsMinistry }

/-- 'osim odluka iz čl. 6., 7., 8., 9., 10., 11., 12., 13., 14., 15., 21., 22. i 42.' -/
def Listed (g : Ground) : Prop :=
  g = .descentOrBirth ∨ g = .adoption ∨ g = .naturalisation ∨ g = .specialInterest ∨ g = .release ∨ g = .transitional

/-- State čl. 31 st. 1: decisions on acquiring or losing BiH citizenship are taken by the Ministry of Civil Affairs, so by no other
body, except those listed. -/
def state : Norm Situation Conduct :=
  { source := stateSrc
    scope := fun s => s.decisionDue = true ∧ ChangesBiH s
    exceptions := [{ source := stateSrc, holds := fun s => Listed s.ground }]
    deontic := .duty fun s c => ∀ b, DecidesBiH s c b → b = .ministryOfCivilAffairs }

/-- The grounds of the claim: renunciation, withdrawal and international agreements. -/
def Claimed (g : Ground) : Prop :=
  g = .renunciation ∨ g = .withdrawal ∨ g = .acquisitionByAgreement ∨ g = .terminationByAgreement

theorem unsettled : ¬ Settled rs state ∧ ¬ Settled state rs :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- The collision holds on every ground of the claim. -/
theorem genuine_of_claimed {s : Situation} (hd : s.decisionDue = true) (hf : s.acquiresFederation = false)
    (hg : Claimed s.ground) : GenuineConflictAt rs state s := by
  have hch : ChangesBiH s := by
    refine ⟨?_, hf⟩
    rcases hg with h | h | h | h <;> rw [h] <;> decide
  refine ⟨⟨⟨⟨hd, ?_⟩, ?_⟩, ⟨⟨hd, hch⟩, ?_⟩, ?_⟩, unsettled.1, unsettled.2⟩
  · rcases hg with h | h | h | h <;> rw [h] <;> decide
  · intro e he h
    simp only [rs, List.mem_singleton] at he
    subst he
    rcases hg with h' | h' | h' | h' <;> simp [h'] at h
  · intro e he h
    simp only [state, List.mem_singleton] at he
    subst he
    rcases hg with h' | h' | h' | h' <;> simp [Listed, h'] at h
  · intro c ⟨h1, h2⟩
    exact absurd (h2 .rsMinistry (Or.inr ⟨h1, hch⟩)) (by decide)

/-- An adult RS citizen who lives abroad, has another state's citizenship and does not take that of the Federation renounces the
citizenship. RS čl. 31 st. 1 has the RS ministry decide (the request goes to it, st. 6). With the RS citizenship that of BiH ends
(RS čl. 2 st. 2, state čl. 27), and a decision to end it by renunciation is not among those state čl. 31 st. 1 leaves to the entities:
only the Ministry of Civil Affairs may take it. -/
theorem conflict : GenuineConflict rs state :=
  ⟨{ ground := .renunciation, acquiresFederation := false, decisionDue := true },
    genuine_of_claimed rfl rfl (Or.inl rfl)⟩

/-- Control: on release and naturalisation the state law leaves the decision to the entity, and nothing collides. -/
theorem no_conflict_if_listed {s : Situation} (h : Listed s.ground) : ¬ GenuineConflictAt rs state s :=
  not_genuine_of_defeated (Or.inr ⟨_, List.mem_singleton.2 rfl, h⟩)

/-- Control: who renounces RS citizenship and takes that of the Federation stays a citizen of BiH; the state norm does not apply. -/
theorem no_conflict_if_federation {s : Situation} (h : s.acquiresFederation = true) : ¬ GenuineConflictAt rs state s := by
  intro hg
  have := hg.1.2.1.1.2.2
  rw [h] at this
  exact absurd this (by decide)

/-- The reading not taken: the state article speaks only of decisions that name BiH citizenship. -/
def stateNominal : Norm Situation Conduct :=
  { state with deontic := .duty fun _ c => ∀ b, c.bihDecision = some b → b = .ministryOfCivilAffairs }

/-- Control: on that reading each ministry decides on its own citizenship and nothing collides. -/
theorem no_conflict_if_separate : ¬ GenuineConflict rs stateNominal := by
  intro ⟨s, hc, _⟩
  exact hc.2.2 ⟨some .rsMinistry, some .ministryOfCivilAffairs⟩ ⟨rfl, fun b hb => (Option.some.inj hb).symm⟩

end BihLaw.Findings.Bih3140CrossCheck
