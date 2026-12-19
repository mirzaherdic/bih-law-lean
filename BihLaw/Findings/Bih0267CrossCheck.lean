import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0267, cross-check (MH-621)

Second formalization, written without reading `BihLaw.Findings.Bih0267` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in
`corpus/canton-unsko-sanski/zakon-o-predskolskom-odgoju-i-obrazovanju/` (Službeni glasnik Unsko-sanskog
kantona 5/26, the original text; no amending law, `meta.json`).

**The law.** Zakon o predškolskom odgoju i obrazovanju (USK 5/26):

* čl. 15 st. 3: "Kriterije za finansiranje predškolskih ustanova na području Unsko-sanskog kantona donosi
  ministar u skladu sa Pedagoškim standardima i normativima." ("Ministar" is defined in čl. 5 st. 2 as the
  minister of education, science, culture and sport of the canton.)
* čl. 91 st. 1 tač. b (transitional provisions): "Vlada će u roku od šest mjeseci od dana stupanja na
  snagu ovog Zakona, a na prijedlog Ministarstva obrazovanja, nauke, kulture i sporta Unsko-sanskog
  kantona donijeti: … b) Kriterije za finansiranje predškolskih ustanova na području Unsko-sanskog kantona
  kojima se utvrđuju uvjeti i način finansiranja obaveznog predškolskog odgoja i obrazovanja (član 15.
  Zakona)." ("Vlada" is defined in čl. 14 st. 5 as the Government of the canton.)
* čl. 91 st. 2 lists, apart, the acts the minister adopts within six months; the Kriteriji are not among
  them.
* čl. 98: in force on the eighth day after publication; both provisions are of one act.

**The collision.** The act to be adopted: the Kriteriji za finansiranje predškolskih ustanova na području
Unsko-sanskog kantona of čl. 15, the first set the law requires. čl. 15 st. 3 has the minister adopt it,
čl. 91 st. 1 tač. b the Government on the Ministry's proposal (within six months). One act is adopted by
one body, so no adoption honours both (`conflict`).

**Priority.** One act, so *posterior* does not apply. No provision says which prevails. *Specialis*: both
govern the same act. čl. 91 st. 1 tač. b names it with the very words of čl. 15 st. 3 ("Kriterije za
finansiranje predškolskih ustanova na području Unsko-sanskog kantona") and cites "(član 15. Zakona)"; the
law provides for no other such act. Its six-month period is the deadline by which the act is due, part of
what complying means, not a narrower class of acts: there is one act, and it is the one due within six
months. So the conditions are the same and the collision is genuine (`unsettled_within_act`).

**Readings.**

* "donosi ministar" / "Vlada će … donijeti" are read as rules on who adopts the act (only that body
  lawfully adopts it), as for BIH-0266.
* The relative clause of tač. b ("kojima se utvrđuju uvjeti i način finansiranja obaveznog predškolskog
  odgoja i obrazovanja") describes what the criteria contain, not a second act limited to obligatory
  preschool education: the name and the citation of čl. 15 are those of the one act, and čl. 15 st. 3's
  criteria for financing preschool institutions include the obligatory programme. Read as a separate act
  on obligatory preschool only, the two norms would govern different acts and would not collide; nothing
  in the law provides for such a second act.
* A competing reading takes čl. 91 st. 1 tač. b as *lex specialis* for the first adoption (the transitional
  case), leaving later criteria to the minister. That reading is modelled as `govTransitional` (scope: an
  adoption within the first six months) and is then settled by specialis (`settled_transitional`): the
  control a reader can check. It is not taken: the transitional article lists acts by the body the law's
  own articles give them to (st. 1 Government, st. 2 minister, each item citing its article: tač. a cites
  čl. 15 for the standards, which čl. 15 st. 4 does give the Government), so it carries no competence rule
  of its own meant to depart from čl. 15; and it would leave the minister to amend an act of the
  Government.
* čl. 15 st. 3's "u skladu sa Pedagoškim standardima i normativima" and čl. 91's "na prijedlog
  Ministarstva" and its six months are encoded in the conduct; the clash rests on the adopter alone.
-/

namespace BihLaw.Findings.Bih0267CrossCheck

open BihLaw

/-- A body that may adopt a cantonal act. -/
inductive Body where
  | minister
  | government
  | other
  deriving Repr, DecidableEq

/-- An act to be adopted under the law. -/
structure Situation where
  /-- the act is the Kriteriji za finansiranje predškolskih ustanova na području USK (čl. 15 st. 3) -/
  financingCriteria : Bool
  /-- (for the competing reading only) the adoption falls within six months of the law's entry into force -/
  withinSixMonths : Bool
  deriving Repr, DecidableEq

/-- How the act is adopted. -/
structure Conduct where
  adopter : Body
  /-- on the Ministry's proposal (čl. 91 st. 1) -/
  ministryProposal : Bool
  /-- in line with the Pedagoški standardi i normativi (čl. 15 st. 3) -/
  inLineWithStandards : Bool
  /-- adopted within six months of the law's entry into force (čl. 91 st. 1) -/
  inTime : Bool
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o predškolskom odgoju i obrazovanju",
    gazette := "Službeni glasnik Unsko-sanskog kantona 5/26", article }

/-- čl. 15 st. 3: "Kriterije za finansiranje predškolskih ustanova na području Unsko-sanskog kantona donosi
ministar u skladu sa Pedagoškim standardima i normativima." Condition: the act is those criteria. Duty:
the minister adopts them, in line with the standards. -/
def byMinister : Norm Situation Conduct :=
  { source := src "čl. 15 st. 3",
    scope := fun s => s.financingCriteria = true,
    deontic := .duty fun _ c => c.adopter = .minister ∧ c.inLineWithStandards = true }

/-- čl. 91 st. 1 tač. b: "Vlada će u roku od šest mjeseci …, a na prijedlog Ministarstva … donijeti: … b)
Kriterije za finansiranje predškolskih ustanova na području Unsko-sanskog kantona … (član 15. Zakona)."
Condition: the act is those criteria. Duty: the Government adopts them on the Ministry's proposal within
six months. -/
def byGovernment : Norm Situation Conduct :=
  { source := src "čl. 91 st. 1 tač. b",
    scope := fun s => s.financingCriteria = true,
    deontic := .duty fun _ c =>
      c.adopter = .government ∧ c.ministryProposal = true ∧ c.inTime = true }

/-- The competing reading (not taken): čl. 91 st. 1 tač. b governs only an adoption within the first six
months. -/
def govTransitional : Norm Situation Conduct :=
  { byGovernment with scope := fun s => s.financingCriteria = true ∧ s.withinSixMonths = true }

/-- The witness: the adoption of the Kriteriji za finansiranje predškolskih ustanova na području USK, within
six months of the law's entry into force. -/
def witness : Situation := { financingCriteria := true, withinSixMonths := true }

theorem collide : Collide byMinister byGovernment witness := by
  refine ⟨⟨rfl, fun e he => by cases he⟩, ⟨rfl, fun e he => by cases he⟩, ?_⟩
  intro c ⟨⟨h1, _⟩, h2, _⟩
  rw [h1] at h2
  cases h2

theorem unsettled : ¬ Settled byMinister byGovernment ∧ ¬ Settled byGovernment byMinister :=
  unsettled_within_act rfl rfl (fun _ => Iff.rfl)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The adoption of the Kriteriji za finansiranje predškolskih ustanova na području USK: čl. 15 st. 3 has
the minister adopt them, čl. 91 st. 1 tač. b the Government on the Ministry's proposal. No adoption is
both; same act, same conditions (the six months are a deadline, not a class of acts), no priority clause:
genuine. -/
theorem conflict : GenuineConflict byMinister byGovernment :=
  ⟨witness, collide, unsettled⟩

/-- Control for the competing reading: with čl. 91 st. 1 tač. b confined to the first six months it is
strictly narrower than čl. 15 st. 3 and settled over it by *specialis* (so not genuine). The finding rests
on rejecting that reading (module doc). -/
theorem settled_transitional : Settled govTransitional byMinister :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, ⟨{ financingCriteria := true, withinSixMonths := false }, rfl, fun h => by cases h.2⟩⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih0267CrossCheck
