import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1190 (rejected): Remedy against a decision on recognition of a foreign qualification in Zapadnohercegovački kanton: objection within eight days (Zakon o priznavanju inozemnih obrazovnih kvalifikacija čl. 9 st. 7) vs an appeal within 15 days (FBiH Zakon o upravnom postupku čl. 227 st. 1)

Formalized in MH-944. Cantonal law ("REC"): Narodne novine Županije Zapadnohercegovačke 17/18. Federal law ("ZUP"): Službene novine
Federacije BiH 2/98, 48/99, 61/22.

* REC čl. 9 st. 7: 'Protiv rješenja iz stavka (1) ovog članka stranka ima pravo podnijeti prigovor u roku od osam dana Ministarstvu.
  Postupak po prigovoru vodi tročlano Povjerenstvo koje imenuje ministar …'; st. 9: the decision on it 'je konačno u upravnom postupku'.
* ZUP čl. 227 st. 1: 'Žalba protiv rješenja se podnosi u roku od 15 dana, ako zakonom nije drugačije određeno.'

**Why there is no collision.** ZUP čl. 227 sets the period of the 'žalba'. The remedy of REC is a 'prigovor', made to the Ministry that
gave the decision (REC čl. 4) and decided there. The ZUP keeps the two words apart: čl. 63 st. 1 lists 'žalbe, prigovori' side by side,
and čl. 291 st. 4 provides a 'prigovor' of its own with its own eight days, not the 15 of čl. 227. The canton's laws do too: its Zakon o
prosvjetnoj inspekciji čl. 28 st. 1 gives a 'žalba Ministarstvu'. So the period of the objection is set by REC alone, and čl. 227 governs
no objection (`compatible`). As BIH-1163 and BIH-1167.

REC gives no appeal beside the objection, and that is not a clash with ZUP čl. 11 st. 1 either: where there is no second-instance body an
appeal lies only where the law provides it (čl. 11 st. 2), the right of appeal against decisions of cantonal bodies under cantonal
laws is regulated by the cantonal law (čl. 222 st. 2), and where none is allowed the court is open at once (čl. 222 st. 6).

**The reading not taken** (`Reading.everyRemedy`): the objection does an appeal's work, since the decision on it is final, and čl. 227
means every such remedy. Then the pair is the open question of BIH-0381 and BIH-0396, whether the 'zakon' that may set another
period includes a cantonal one: with ZUP čl. 2 only a special federal law may, and the periods collide (`literal_genuine`); if any law may,
the ZUP's own clause settles the pair for the eight days (`literal_settled`). A defect would need both contested readings at once.
-/

namespace BihLaw.Findings.Bih1190

/-- What ZUP čl. 227 st. 1 means by 'žalba'. -/
inductive Reading where
  | appealOnly
  | everyRemedy
  deriving DecidableEq, Repr

inductive RemedyKind where
  | appeal
  | objection
  deriving DecidableEq, Repr

/-- A remedy against a first-instance decision; days are counted from the delivery of the decision. -/
structure Remedy where
  kind : RemedyKind
  /-- The decision is one on recognition under REC čl. 9 st. 1. -/
  onRecognition : Bool
  filedOn : Nat
  deriving Repr

/-- How the body treats it. -/
inductive Handling where
  | decidesOnMerits
  | rejectsAsLate
  deriving DecidableEq, Repr

/-- The remedy is decided on the merits exactly if it was filed within `n` days (ZUP čl. 231 st. 2, 236 st. 1–2 for the appeal). -/
def inTime (n : Nat) (r : Remedy) (h : Handling) : Prop := h = .decidesOnMerits ↔ r.filedOn ≤ n

def recSource : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o priznavanju inozemnih obrazovnih kvalifikacija",
    gazette := "Narodne novine Županije Zapadnohercegovačke 17/18", article := "čl. 9 st. 7" }

def zupSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article := "čl. 227 st. 1" }

/-- REC čl. 9 st. 7 (quoted above). Conditions: an objection against a decision on recognition. Period: eight days. -/
def objectionEightDays : Norm Remedy Handling :=
  { source := recSource
    scope := fun r => r.kind = .objection ∧ r.onRecognition = true
    deontic := .duty (inTime 8) }

/-- ZUP čl. 227 st. 1 (quoted above). Condition: an appeal; on the second reading, any remedy against the decision. Period: 15 days.
`toLaw`: the laws the clause 'ako zakonom nije drugačije određeno' gives way to. -/
def appealFifteenDays (m : Reading) (toLaw : Source → Prop) : Norm Remedy Handling :=
  { source := zupSource
    scope := fun r => r.kind = .appeal ∨ m = .everyRemedy
    yields := toLaw
    deontic := .duty (inTime 15) }

/-- ZUP čl. 2: only a special federal law. -/
def specialFederalLaw (src : Source) : Prop :=
  src.jurisdiction = .fbih ∧ src.rank = .law ∧ src.act ≠ "Zakon o upravnom postupku"

/-- Any law, a cantonal one too. -/
def anyLaw (src : Source) : Prop := src.rank = .law

/-- As written nothing collides, whatever laws the ZUP's clause gives way to: čl. 227 governs appeals, REC čl. 9 st. 7 objections. -/
theorem compatible (toLaw : Source → Prop) (r : Remedy) :
    ¬ Collide objectionEightDays (appealFifteenDays .appealOnly toLaw) r := by
  intro ⟨ha, hb, _⟩
  rcases hb.1 with h | h
  · exact RemedyKind.noConfusion (ha.1.1.symm.trans h)
  · exact Reading.noConfusion h

/-- So there is no genuine conflict. -/
theorem not_genuine (toLaw : Source → Prop) :
    ¬ GenuineConflict objectionEightDays (appealFifteenDays .appealOnly toLaw) :=
  fun ⟨r, h⟩ => compatible toLaw r h.1

/-- An objection filed on the tenth day. -/
def tenthDay : Remedy := { kind := .objection, onRecognition := true, filedOn := 10 }

/-- The reading not taken, with ZUP čl. 2 read into the clause: late under REC, in time under the ZUP. -/
theorem literal_genuine : GenuineConflict objectionEightDays (appealFifteenDays .everyRemedy specialFederalLaw) := by
  refine ⟨tenthDay, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl (Or.inr rfl), ?_⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => Jurisdiction.noConfusion h.1)⟩
  intro h ⟨h8, h15⟩
  exact absurd (h8.1 (h15.2 (by decide))) (by decide)

/-- The reading not taken, with any law in the clause: the ZUP itself gives way to the eight days. -/
theorem literal_settled : Settled objectionEightDays (appealFifteenDays .everyRemedy anyLaw) := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Jurisdiction.noConfusion hp.1
  | posterior => exact Jurisdiction.noConfusion hp.1
  | superior => exact hp.2 rfl
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1

end BihLaw.Findings.Bih1190
