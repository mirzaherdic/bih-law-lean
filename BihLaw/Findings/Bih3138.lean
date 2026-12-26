import BihLaw.Defeasible

/-!
# BIH-3138: a resident of the Brčko Distrikt who has already once taken the citizenship of Republika Srpska: refused a second time (Zakon o državljanstvu RS čl. 30 st. 4) vs a change open on request (Zakon o državljanstvu BiH čl. 30 st. 1)

Formalized in MH-2166 after its FBiH twin BIH-2336. RS law: Službeni glasnik Republike Srpske 59/14. State law: official consolidated text, Službeni glasnik BiH 22/16.

**The reading**, the same as for BIH-2336. State čl. 30 st. 1 leaves a resident of Brčko the entity citizenship held 'osim ako na svoj zahtjev ne promijeni svoje entitetsko
državljanstvo': the only condition of the change is the holder's request. The neighbouring provisions speak the same way ('ako to lice želi', čl. 29; 'ima pravo da izabere',
čl. 30 st. 2; 'biraju', st. 3), and none sets a number of times or leaves one to the entities.

**The reading not taken.** St. 1 only mentions that a change is possible and leaves its conditions to entity law. The limit then stands
(`no_collision_if_left_to_entities`).

Modelling choices.
* The person is a citizen of BiH (both provisions).
* `uses` counts how often the person chose the citizenship of Republika Srpska, or changed to it, on the basis of residence in Brčko: that is the right RS čl. 30 st. 4 names. A
  choice of the Federation's citizenship is made under the FBiH law and is not counted, nor is a change after a move to Republika Srpska (RS čl. 29 st. 1).
* Neither norm yields. State čl. 1 st. 2 (entity laws must agree with the state law) says that the entity rule may not depart from the state one; it does not make the
  departure disappear.
* The law of the Brčko Distrikt on the choice and change of entity citizenship (32/09 čl. 4 st. 4) has the same limit for a change; it too must agree with the state law (čl. 1 st. 3).
-/

namespace BihLaw.Findings.Bih3138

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

/-- A citizen of BiH and a request for the citizenship of Republika Srpska. -/
structure Applicant where
  /-- registered residence -/
  residence : Residence
  citizenship : EntityCitizenship
  /-- The person asks for the citizenship of Republika Srpska, by choice or change. -/
  requested : Bool
  /-- Times the person already acquired it by choice or change on the basis of residence in Brčko. -/
  uses : Nat
  deriving DecidableEq, Repr

/-- What becomes of the request. -/
inductive Outcome where
  /-- the person acquires the citizenship of Republika Srpska -/
  | acquired
  | refused
  deriving DecidableEq, Repr

/-- RS čl. 30 st. 4: 'Pravo državljanina Bosne i Hercegovine koji ima prebivalište u Brčko Distriktu Bosne i Hercegovine da odabere državljanstvo Republike Srpske ili da
promijeni svoje entitetsko državljanstvo sticanjem državljanstva Republike Srpske može se ostvariti samo jednom na osnovu prebivališta u Brčko Distriktu Bosne i Hercegovine.'
Conditions: residence in Brčko, a request, the right already exercised. Compliant: refusal. -/
def onlyOnce : Norm Applicant Outcome :=
  { source :=
      { jurisdiction := .rs, rank := .law, act := "Zakon o državljanstvu Republike Srpske",
        gazette := "Službeni glasnik Republike Srpske 59/14", article := "čl. 30 st. 4" }
    scope := fun s => s.residence = .brcko ∧ s.requested = true ∧ 1 ≤ s.uses
    deontic := .duty fun _ o => o = .refused }

/-- State čl. 30 st. 1: 'Državljanin Bosne i Hercegovine koji ima prijavljeno prebivalište u Brčko Distriktu Bosne i Hercegovine, a koji ima državljanstvo jednog od entiteta, ostaje
državljanin tog entiteta, osim ako na svoj zahtjev ne promijeni svoje entitetsko državljanstvo.' Conditions, for a change to Republika Srpska: registered residence in Brčko,
the citizenship of the other entity, the person's own request. Allowed: the change, in the situations of `open_`. -/
def onRequestWith (open_ : Applicant → Prop) : Norm Applicant Outcome :=
  { source :=
      { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine",
        gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)", article := "čl. 30 st. 1" }
    scope := fun s => s.residence = .brcko ∧ s.citizenship = .federation ∧ s.requested = true
    deontic := .permission fun s o => o = .acquired ∧ open_ s }

/-- As written: no condition but the request. -/
def onRequest : Norm Applicant Outcome := onRequestWith fun _ => True

/-- The witness in words: a man registered in Brčko without a declared entity citizenship chose that of Republika Srpska (RS čl. 30 st. 2), later took that of the
Federation, and now asks for the first one again, still living in Brčko. The state law lets him change on his request; the RS law has the ministry refuse, because
he has used the right once. -/
theorem conflict : GenuineConflict onRequest onlyOnce :=
  ⟨⟨.brcko, .federation, true, 1⟩,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Nat.le_refl 1⟩,
      .acquired, ⟨rfl, trivial⟩, fun h => Outcome.noConfusion h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: the first acquisition of the citizenship of Republika Srpska collides with nothing. -/
theorem no_collision_first {s : Applicant} (h : s.uses = 0) : ¬ Collide onRequest onlyOnce s := by
  intro hc
  have h1 : 1 ≤ s.uses := hc.2.1.1.2.2
  omega

/-- The reading not taken: the state law leaves the conditions of the change to the entities, so it allows only what RS čl. 30 st. 4 leaves open. -/
theorem no_collision_if_left_to_entities (s : Applicant) : ¬ Collide (onRequestWith fun s => s.uses = 0) onlyOnce s := by
  intro ⟨_, hb, _, ⟨_, h0⟩, _⟩
  have h1 : 1 ≤ s.uses := hb.1.2.2
  have h0' : s.uses = 0 := h0
  omega

end BihLaw.Findings.Bih3138
