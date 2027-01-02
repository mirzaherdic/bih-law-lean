import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2897, cross-check (MH-3541)

Second formalization, written without reading `BihLaw.Findings.Bih2897` or the finding's explanation
(`docs/method/cross-check.md`), from the claim and the text in `corpus/canton-posavski/zakon-o-prekrsajima-protiv-javnog-reda-i-mira/`.

**The texts** (Zakon o prekršajima protiv javnog reda i mira, Narodne novine Županije Posavske 2/16, 18/21).

* čl. 8 st. 3 tač. i: "Novčanom kaznom od 200,00 do 600,00 KM …: tko na javnom mjestu posjeduje, pali, ustupa, prodaje,
  kupuje ili nudi pirotehnička sredstva bez odobrenja nadležnog tijela".
* čl. 8 st. 5 tač. l: "Novčanom kaznom od 300,00 do 900,00 …: tko protivno propisima ili u vrijeme kada to nije dozvoljeno
  pali rakete ili sličan eksplozivan materijal ili na drugi način narušava mir i sigurnost građana". The words 'ili na
  drugi način narušava' make the firing one way of disturbing peace and safety: that disturbance is encoded as a
  condition. The item names no place.
* čl. 6 st. 1: pyrotechnic articles may be used 'na javnim mjestima u skladu sa odredbama ovog i drugih zakona'. Who fires
  them without the approval tač. i asks for fires them 'protivno propisima' (`unapproved_is_unlawful` below).
* čl. 4 st. 2: an act elsewhere counts as done in a public place if seen from one or if it disturbs public order. So the
  place is not what keeps the two items apart; the kind of article, the approval and the hour do.

**Reading.** A rocket of the kind people light is a pyrotechnic article (čl. 6 st. 1 and 4: 'vatromet', 'pirotehnička
sredstva'); the act defines neither word. Its firing without approval is one breach of one rule, so one fine is fixed.

**Priority.** One act, no clause. The conditions cross even when only lighting is compared with firing: a sparkler
lit without approval is no rocket or similar explosive; a rocket fired with approval but at a forbidden hour is not
'bez odobrenja'.

**Readings that would remove the conflict**, each proved below: rockets as explosives and no pyrotechnic articles
(`no_collision_if_rockets_not_pyrotechnic`; an FBiH amnesty law on mines and weapons, čl. 2, separates the two so, but
only 'u smislu ovog zakona', and for rockets with an explosive charge); the lighting of rockets cut out of tač. i, with
every such firing taken as a disturbance (`settled_if_rockets_cut_out`); two misdemeanours (`no_collision_if_two`).
-/

namespace BihLaw.Findings.Bih2897CrossCheck

open BihLaw

/-- What is done with the article. -/
inductive Act where
  | possesses | lights | trades
  deriving Repr, DecidableEq

/-- One person's act with a thing that burns or explodes, judged in one misdemeanour procedure. -/
structure Situation where
  /-- 'na javnom mjestu' (čl. 4) -/
  publicPlace : Bool
  act : Act
  /-- a 'pirotehničko sredstvo' -/
  pyrotechnic : Bool
  /-- 'rakete ili sličan eksplozivan materijal' -/
  rocketOrSimilar : Bool
  /-- the competent authority approved it -/
  approved : Bool
  /-- some other regulation is broken -/
  otherRuleBroken : Bool
  /-- done 'u vrijeme kada to nije dozvoljeno' -/
  forbiddenTime : Bool
  /-- the peace and safety of citizens are disturbed -/
  disturbs : Bool
  /-- the conditions of FBiH Zakon o prekršajima čl. 19 for a milder fine are met -/
  mitigated : Bool
  deriving Repr, DecidableEq

/-- The fine the court fixes, in whole KM. -/
structure Fine where
  km : Nat
  deriving Repr, DecidableEq

/-- A range `[lo, hi]` with FBiH Zakon o prekršajima (63/14, 19/25) čl. 19: where the offence had no graver
consequences and there are mitigating circumstances, the fine may go below `lo`, but not below the least statutory
fine for a natural person (30 KM, čl. 22 st. 4). -/
def within (lo hi : Nat) (mitigated : Bool) (f : Fine) : Prop :=
  (lo ≤ f.km ∨ (mitigated = true ∧ 30 ≤ f.km)) ∧ f.km ≤ hi

def zp (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o prekršajima protiv javnog reda i mira",
    gazette := "Narodne novine Županije Posavske 2/16, 18/21", article }

/-- 'Protivno propisima': čl. 6 st. 1 with čl. 8 st. 3 tač. i (a pyrotechnic article used in a public place without
approval), or a breach of some other regulation. -/
def unlawful (s : Situation) : Prop :=
  (s.publicPlace = true ∧ s.pyrotechnic = true ∧ s.approved = false) ∨ s.otherRuleBroken = true

/-- čl. 8 st. 3 tač. i: public place; possessing, lighting, giving, selling, buying or offering (every `Act`) pyrotechnic
articles; no approval of the competent authority. The court may fine 200 to 600 KM. -/
def pyro : Norm Situation Fine :=
  { source := zp "čl. 8 st. 3 tač. i"
    scope := fun s => s.publicPlace = true ∧ s.pyrotechnic = true ∧ s.approved = false
    deontic := .permission fun s f => within 200 600 s.mitigated f }

/-- čl. 8 st. 5 tač. l: peace and safety of citizens disturbed, by firing rockets or similar explosive material against
the regulations or at a forbidden time, or in another way. The fine must be 300 to 900 KM. The last limb ('ili na drugi
način') is kept: it covers every disturbance that is not such a firing; a lawful firing is not fined. -/
def rockets : Norm Situation Fine :=
  { source := zp "čl. 8 st. 5 tač. l"
    scope := fun s => s.disturbs = true ∧
      ((s.act = .lights ∧ s.rocketOrSimilar = true ∧ (unlawful s ∨ s.forbiddenTime = true)) ∨
        ¬ (s.act = .lights ∧ s.rocketOrSimilar = true))
    deontic := .duty fun s f => within 300 900 s.mitigated f }

/-- Someone fires firework rockets in the street without approval and disturbs the peace and safety of the
neighbours; nothing in mitigation. -/
def witness : Situation :=
  { publicPlace := true, act := .lights, pyrotechnic := true, rocketOrSimilar := true, approved := false,
    otherRuleBroken := false, forbiddenTime := false, disturbs := true, mitigated := false }

/-- A sparkler lit in the street without approval that disturbs no one. -/
def sparkler : Situation := { witness with rocketOrSimilar := false, disturbs := false }

/-- Rockets fired with approval, but at a time when it is not allowed. -/
def lateRocket : Situation := { witness with approved := true, forbiddenTime := true }

/-- The lack of approval is by itself a firing 'protivno propisima'. -/
theorem unapproved_is_unlawful (s : Situation) (h : pyro.scope s) : unlawful s := Or.inl h

theorem collide : Collide pyro rockets witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl ⟨rfl, rfl, Or.inl (Or.inl ⟨rfl, rfl, rfl⟩)⟩⟩, ⟨200⟩, ?_, ?_⟩
  · exact ⟨Or.inl (by decide), by decide⟩
  · intro ⟨h, _⟩
    rcases h with h | ⟨h, _⟩
    · exact absurd h (by decide)
    · cases h

/-- Firework rockets fired in the street without approval, disturbing the neighbours, are pyrotechnic articles lit
without approval (st. 3 tač. i) and rockets fired against the regulations (st. 5 tač. l). A fine of 200 KM is allowed by
the first and below the range of the second. Neither item is narrower (`sparkler`, `lateRocket`); no clause orders them. -/
theorem conflict : GenuineConflict pyro rockets := by
  refine ⟨witness, collide, unsettled_within_act_of_incomparable rfl ?_ ?_ (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · refine not_moreSpecific_of (t := sparkler) ⟨rfl, rfl, rfl⟩ ?_
    intro ⟨h, _⟩
    cases h
  · refine not_moreSpecific_of (t := lateRocket) ⟨rfl, Or.inl ⟨rfl, rfl, Or.inr rfl⟩⟩ ?_
    intro ⟨_, _, h⟩
    cases h

/-- The other end of the ranges: 700 KM is lawful under st. 5 tač. l and above the ceiling of st. 3 tač. i, with or
without mitigating circumstances. -/
theorem ceiling (m : Bool) : within 300 900 m ⟨700⟩ ∧ ¬ within 200 600 m ⟨700⟩ :=
  ⟨⟨Or.inl (by decide), by decide⟩, fun h => absurd h.2 (by decide)⟩

/-! ## The limbs alone -/

/-- Only the limb of tač. i on lighting. -/
def pyroLit : Norm Situation Fine :=
  { pyro with scope := fun s => pyro.scope s ∧ s.act = .lights }

/-- Only the limb of tač. l on rockets and similar explosive material. -/
def rocketsFired : Norm Situation Fine :=
  { rockets with scope := fun s => s.disturbs = true ∧ s.act = .lights ∧ s.rocketOrSimilar = true ∧
      (unlawful s ∨ s.forbiddenTime = true) }

/-- The conflict does not rest on the other limbs: lighting alone against firing alone still crosses. -/
theorem conflict_limb_by_limb : GenuineConflict pyroLit rocketsFired := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, rfl⟩, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, Or.inl (Or.inl ⟨rfl, rfl, rfl⟩)⟩, collide.2.2⟩,
    unsettled_within_act_of_incomparable rfl ?_ ?_ (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · refine not_moreSpecific_of (t := sparkler) ⟨⟨rfl, rfl, rfl⟩, rfl⟩ ?_
    intro ⟨h, _⟩
    cases h
  · refine not_moreSpecific_of (t := lateRocket) ⟨rfl, rfl, rfl, Or.inr rfl⟩ ?_
    intro ⟨⟨_, _, h⟩, _⟩
    cases h

/-! ## Controls: the other readings -/

/-- Tač. l confined to firing rockets and explosives that are no pyrotechnic articles. -/
def rocketsAsExplosives : Norm Situation Fine :=
  { rockets with scope := fun s => rocketsFired.scope s ∧ s.pyrotechnic = false }

theorem no_collision_if_rockets_not_pyrotechnic : ¬ GenuineConflict pyro rocketsAsExplosives := by
  intro ⟨_, ⟨ha, hb, _⟩, _⟩
  have h1 := ha.1.2.1
  have h2 := hb.1.2
  rw [h1] at h2
  cases h2

/-- Tač. i cut down to the lighting of rockets, each such firing taken as a disturbance. -/
def pyroRocketsOnly : Norm Situation Fine :=
  { pyro with scope := fun s => pyro.scope s ∧ s.act = .lights ∧ s.rocketOrSimilar = true ∧ s.disturbs = true }

/-- On that division tač. i is the narrower item and its lighter range prevails. Not taken: 'pirotehnička sredstva' is
one class, and the text does not single out rockets in it. -/
theorem settled_if_rockets_cut_out : Settled pyroRocketsOnly rocketsFired := by
  refine settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.2.2.2, h.2.1, h.2.2.1, Or.inl (Or.inl h.1)⟩, lateRocket, ⟨rfl, rfl, rfl, Or.inr rfl⟩, ?_⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)
  intro ⟨⟨_, _, h⟩, _⟩
  cases h

/-- If the one firing were two misdemeanours, each would have a fine of its own in its own range. -/
theorem no_collision_if_two (m : Bool) : ∃ f g : Fine, within 200 600 m f ∧ within 300 900 m g :=
  ⟨⟨200⟩, ⟨300⟩, ⟨Or.inl (by decide), by decide⟩, ⟨Or.inl (by decide), by decide⟩⟩

end BihLaw.Findings.Bih2897CrossCheck
