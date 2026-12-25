import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1725, cross-check (MH-1532)

Second formalization, written without reading `BihLaw.Findings.Bih1725` or the finding's explanation
(docs/method/cross-check.md). Written from the claim and the text in
`corpus/state/zakon-o-putnim-ispravama-bosne-i-hercegovine/`.

**The law.** Zakon o putnim ispravama Bosne i Hercegovine:

* čl. 28 st. 4: "Na prijedlog Agencije, Vijeće ministara Bosne i Hercegovine utvrđuje cijenu putnih isprava."
* čl. 28 st. 5: "Ministarstvo civilnih poslova BiH će posebnim aktom definirati cijene putnih isprava."
* čl. 4 st. 1 and 3 list the travel documents of the law; both paragraphs speak of all of them.
* čl. 19 st. 5: "Postupak, cijenu i nadležnost organa za izdavanje putnih isprava u kraćem roku od propisanog u
  prethodnom stavu ovog člana propisat će Ministarstvo civilnih poslova BiH." The price of issuing in a shorter
  time is the Ministry's: an exception to st. 4 (it agrees with st. 5).

**The collision.** The price of a travel document issued in the ordinary time (čl. 19 st. 4). St. 4 has the
Council of Ministers set it on the Agency's proposal, st. 5 the Ministry in its own act. An act of the Ministry
is not an act of the Council of Ministers.

**Priority.** One act, consolidated: no *posterior*. The same subject, the price of the law's travel documents:
no *specialis*. No clause orders them.

**Readings.**

* "utvrđuje" and "će … definirati" are read as rules of competence: the price is lawfully set by that body.
  Another reading, that st. 5 only has the Ministry write down prices the Council has set, has no support in the
  words: st. 5 mentions no decision of the Council.
* Zakon o Agenciji za identifikacione dokumente, evidenciju i razmjenu podataka BiH (56/08) čl. 4 st. 3 also gives
  the price of identification documents to the Council of Ministers on the Agency's proposal. It supports st. 4 but
  neither names nor repeals st. 5, so it does not order the two paragraphs.
-/

namespace BihLaw.Findings.Bih1725CrossCheck

open BihLaw

/-- The body that sets a price. -/
inductive Body where
  /-- Vijeće ministara Bosne i Hercegovine -/
  | councilOfMinisters
  /-- Ministarstvo civilnih poslova BiH -/
  | ministryOfCivilAffairs
  | other
  deriving Repr, DecidableEq

/-- A price to be set. -/
structure Situation where
  /-- it is the price of a travel document of the law (čl. 4 st. 1 and 3) -/
  travelDocumentPrice : Bool
  /-- it is the price of issuing in a time shorter than that of čl. 19 st. 4 (čl. 19 st. 5) -/
  shorterTime : Bool
  deriving Repr, DecidableEq

/-- The act that sets the price. -/
structure Conduct where
  setBy : Body
  /-- set on the proposal of the Agency (čl. 18 st. 6 'Agencija') -/
  agencyProposal : Bool
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Zakon o putnim ispravama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 4/97, 1/99, 9/99, 27/00, 32/00, 19/01, 47/04, 53/07, 15/08, 33/08, 39/08, 60/13",
    article }

/-- čl. 28 st. 4: "Na prijedlog Agencije, Vijeće ministara Bosne i Hercegovine utvrđuje cijenu putnih isprava."
Condition: the price of a travel document. Exception: čl. 19 st. 5, the price of issuing in a shorter time. -/
def byCouncil : Norm Situation Conduct :=
  { source := src "čl. 28 st. 4",
    scope := fun s => s.travelDocumentPrice = true,
    exceptions := [{ source := src "čl. 19 st. 5", holds := fun s => s.shorterTime = true }],
    deontic := .duty fun _ c => c.setBy = .councilOfMinisters ∧ c.agencyProposal = true }

/-- čl. 28 st. 5: "Ministarstvo civilnih poslova BiH će posebnim aktom definirati cijene putnih isprava."
Condition: the price of a travel document. -/
def byMinistry : Norm Situation Conduct :=
  { source := src "čl. 28 st. 5",
    scope := fun s => s.travelDocumentPrice = true,
    deontic := .duty fun _ c => c.setBy = .ministryOfCivilAffairs }

/-- The price of a passport issued in the ordinary time. -/
def witness : Situation := { travelDocumentPrice := true, shorterTime := false }

theorem collide : Collide byCouncil byMinistry witness := by
  refine ⟨⟨rfl, ?_⟩, ⟨rfl, fun e he => by cases he⟩, ?_⟩
  · intro e he
    cases he with
    | head => intro h; cases h
    | tail _ h => cases h
  · intro c ⟨⟨h1, _⟩, h2⟩
    have h2' : c.setBy = .ministryOfCivilAffairs := h2
    rw [h1] at h2'
    cases h2'

theorem unsettled : ¬ Settled byCouncil byMinistry ∧ ¬ Settled byMinistry byCouncil :=
  unsettled_within_act rfl rfl (fun _ => Iff.rfl)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The price of an ordinary passport issued in the ordinary time: čl. 28 st. 4 has the Council of Ministers set
it on the Agency's proposal, st. 5 the Ministry of Civil Affairs in its own act. The document is a travel document
of the law, so both paragraphs govern its price; no act is of both bodies, and nothing orders the two. -/
theorem conflict : GenuineConflict byCouncil byMinistry :=
  ⟨witness, collide, unsettled⟩

/-- Control: no conflict over the price of issuing in a shorter time, which čl. 19 st. 5 leaves to the Ministry. -/
theorem no_conflict_shorter_time (s : Situation) (h : s.shorterTime = true) :
    ¬ GenuineConflictAt byCouncil byMinistry s :=
  not_genuine_of_defeated (Or.inl ⟨_, List.Mem.head _, h⟩)

end BihLaw.Findings.Bih1725CrossCheck
