import BihLaw.Defeasible

/-!
# BIH-2336: a second change of entity citizenship by a resident of the Brčko Distrikt: refused (FBiH Zakon o državljanstvu čl. 28 st. 4) vs open on request (Zakon o državljanstvu BiH čl. 30 st. 1)

Formalized in MH-1760. FBiH law: Službene novine Federacije BiH 34/16. State law: official consolidated text, Službeni glasnik BiH 22/16.

**The reading.** State čl. 30 st. 1 leaves a resident of Brčko the entity citizenship held 'osim ako na svoj zahtjev ne promijeni svoje entitetsko
državljanstvo': the holder may change it, the only condition is the holder's request. The neighbouring provisions speak the same way ('ako to lice želi', čl. 29;
'ima pravo da izabere', čl. 30 st. 2; 'biraju', st. 3), and none sets a number of times or leaves one to the entities.

**The reading not taken.** St. 1 only mentions that a change is possible and leaves its conditions to entity law. The limit then stands
(`no_collision_if_left_to_entities`).

Modelling choices.
* The person is a citizen of BiH (both provisions). FBiH čl. 28 st. 5 (residents of the Federation entered in Brčko) is outside st. 4, which names st. 1 to 3.
* `uses` counts how often the right of čl. 28 st. 1 to 3 was exercised on the basis of residence in Brčko ('samo jednom na osnovu prebivališta u
  Brčko Distriktu BiH'). A change after a move to an entity (čl. 27) is not counted.
* Neither norm yields. FBiH čl. 1 ('u skladu sa … Zakonom o državljanstvu BiH') and state čl. 1 st. 2 (entity laws must agree with the state law) say that
  the entity rule may not depart from the state one; they do not make the departure disappear.
-/

namespace BihLaw.Findings.Bih2336

open BihLaw

inductive Residence where
  | brcko
  | federation
  | republikaSrpska
  deriving DecidableEq, Repr

inductive EntityCitizenship where
  | federation
  | republikaSrpska
  /-- 'nema izjavljeno entitetsko državljanstvo' -/
  | undeclared
  deriving DecidableEq, Repr

/-- A citizen of BiH and a request on entity citizenship. -/
structure Applicant where
  /-- registered residence -/
  residence : Residence
  citizenship : EntityCitizenship
  /-- The person asks to acquire or change the entity citizenship. -/
  requested : Bool
  /-- Times the right of FBiH čl. 28 st. 1 to 3 was already exercised on the basis of residence in Brčko. -/
  uses : Nat
  deriving DecidableEq, Repr

/-- What becomes of the entity citizenship on the request. -/
inductive Outcome where
  | changed
  | kept
  deriving DecidableEq, Repr

/-- FBiH čl. 28 st. 4: 'Pravo državljanina Bosne i Hercegovine na sticanje, odnosno promjenu entitetskog državljanstva iz st. (1), (2) i (3) ovog
člana može se ostvariti samo jednom na osnovu prebivališta u Brčko Distriktu BiH.' Conditions: residence in Brčko (st. 1 to 3), a request, and the right
already exercised. Compliant: no further change. -/
def onlyOnce : Norm Applicant Outcome :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o državljanstvu Federacije Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 34/16", article := "čl. 28 st. 4" }
    enacted := 20160505
    scope := fun s => s.residence = .brcko ∧ s.requested = true ∧ 1 ≤ s.uses
    deontic := .duty fun _ o => o = .kept }

/-- State čl. 30 st. 1: 'Državljanin Bosne i Hercegovine koji ima prijavljeno prebivalište u Brčko Distriktu Bosne i Hercegovine, a koji ima
državljanstvo jednog od entiteta, ostaje državljanin tog entiteta, osim ako na svoj zahtjev ne promijeni svoje entitetsko državljanstvo.'
Conditions: registered residence in Brčko, citizenship of an entity, the person's own request. Allowed: the change, in the situations of `open_`. -/
def onRequestWith (open_ : Applicant → Prop) : Norm Applicant Outcome :=
  { source :=
      { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine",
        gazette := "Službeni glasnik BiH 22/16", article := "čl. 30 st. 1" }
    scope := fun s => s.residence = .brcko ∧ s.citizenship ≠ .undeclared ∧ s.requested = true
    deontic := .permission fun s o => o = .changed ∧ open_ s }

/-- As written: no condition but the request. -/
def onRequest : Norm Applicant Outcome := onRequestWith fun _ => True

/-- Whoever has an entity citizenship, lives in Brčko and has used the right at least once falls under both. -/
theorem collide {s : Applicant} (hr : s.residence = .brcko) (hc : s.citizenship ≠ .undeclared) (hq : s.requested = true) (hu : 1 ≤ s.uses) :
    Collide onRequest onlyOnce s :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨hr, hc, hq⟩, Norm.applies_of_no_exceptions rfl ⟨hr, hq, hu⟩,
    .changed, ⟨rfl, trivial⟩, fun h => Outcome.noConfusion h⟩

/-- The witness in words: a man registered in Brčko without a declared entity citizenship chose that of the Federation (FBiH čl. 28 st. 1), later took that
of Republika Srpska, and now asks for the Federation's again, still living in Brčko. The state law lets him change on his request; the FBiH law has
the Federal Ministry refuse, because he has used the right once. -/
theorem conflict : GenuineConflict onRequest onlyOnce :=
  ⟨⟨.brcko, .republikaSrpska, true, 1⟩,
    collide rfl (fun h => EntityCitizenship.noConfusion h) rfl (Nat.le_refl 1),
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: the first change collides with nothing. -/
theorem no_collision_first {s : Applicant} (h : s.uses = 0) : ¬ Collide onRequest onlyOnce s := by
  intro hc
  have h1 : 1 ≤ s.uses := hc.2.1.1.2.2
  omega

/-- The reading not taken: the state law leaves the conditions of the change to the entities, so it allows only what čl. 28 st. 4 leaves open. -/
theorem no_collision_if_left_to_entities (s : Applicant) : ¬ Collide (onRequestWith fun s => s.uses = 0) onlyOnce s := by
  intro ⟨_, hb, _, ⟨_, h0⟩, _⟩
  have h1 : 1 ≤ s.uses := hb.1.2.2
  have h0' : s.uses = 0 := h0
  omega

end BihLaw.Findings.Bih2336
