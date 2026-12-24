import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects

/-!
# BIH-0776, cross-check (MH-1132)

Second formalization, written without reading `BihLaw.Findings.Bih0776` or the finding's explanation
(`docs/method/cross-check.md`), from the claim (the finding's `defect`) and the text in `corpus/`: Zakon o visokom
obrazovanju u Hercegovačko-neretvanskom kantonu (Službene novine Hercegovačko-neretvanskog kantona 4/12).

* čl. 49 st. 3: "Rektor univerziteta, odnosno, dekan/direktor visoke škole obavezan je poništiti, odnosno, obustaviti
  od izvršenja odluku, ako je suprotna Zakonu, i drugim propisima te statutu visokoškolske ustanove. O poništenju,
  odnosno, obustavljanju od izvršenja odluke obavezan je rektor ili dekan/direktor, u roku od sedam (7) dana od dana
  donošenja odluke, obavijestiti senat, odnosno, upravni odbor, u skladu s njihovom nadležnošću i Ministarstvo."
* čl. 49 st. 2 and čl. 50 st. 1: the rector answers for legality; neither sets a time for the annulment.
* čl. 125 st. 1 tač. b fines failing to suspend and to inform the Ministry, with no time limit.
* čl. 136: the act does not concern theological faculties, schools and academies.

**The reading the defect rests on.** 'Od dana donošenja odluke' has three readings:

1. *the annulled decision* (the claim's): 'odluke' in the same sentence, a few words earlier, is the decision whose
   execution is suspended, and the first sentence uses 'odluku' only for it. A late annulment then cannot be notified
   in time (`defect`).
2. *the rector's decision to annul or suspend*: an annulment is itself made by a decision, and the seven days then
   always leave time (`meetable_from_annulment`).
3. *the annulled decision, with the seven days also limiting the annulment*: a later one would be outside the
   paragraph. The first sentence, however, states its duty without a time limit.

**Conditions.** 'suprotna Zakonu, i drugim propisima te statutu' is encoded as joined ('i', 'te'), the narrower
reading; the witness decision is contrary to all three, so it falls under the alternative reading too. The duty to
notify arises with the annulment or suspension ('O poništenju, odnosno, obustavljanju'). Days are counted on one
calendar; the seven days exclude the day of adoption.
-/

namespace BihLaw.Findings.Bih0776CrossCheck

open BihLaw

/-- An unlawful decision of a body of an institution in the canton, and its annulment or suspension. -/
structure Case where
  /-- a "teološki fakultet, visoka teološka škola ili akademija" -/
  theological : Bool
  contraryToLaw : Bool
  contraryToRegulations : Bool
  contraryToStatute : Bool
  /-- the day the decision was adopted -/
  adoptedOn : Nat
  /-- the day the rector (dean/director) annulled or suspended it, if that happened -/
  annulledOn : Option Nat

/-- The days on which the two addressees are notified. -/
structure Notice where
  /-- the senate or the governing board, whichever is competent -/
  bodyOn : Nat
  ministryOn : Nat

def hnk (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law
    act := "Zakon o visokom obrazovanju u Hercegovačko-neretvanskom kantonu"
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 4/12", article }

/-- Notice is of an annulment already made ('O poništenju … obavijestiti'), to both addressees, no later than seven
days after the day the time runs from. -/
def InTime (start : Case → Nat → Nat) (k : Case) (n : Notice) : Prop :=
  ∃ a, k.annulledOn = some a ∧ a ≤ n.bodyOn ∧ a ≤ n.ministryOn ∧
    n.bodyOn ≤ start k a + 7 ∧ n.ministryOn ≤ start k a + 7

/-- čl. 49 st. 3, second sentence, with the seven days running from `start` (the case, the day of annulment). -/
def noticeFrom (start : Case → Nat → Nat) : Norm Case Notice :=
  { source := hnk "čl. 49 st. 3"
    scope := fun k => k.contraryToLaw = true ∧ k.contraryToRegulations = true ∧ k.contraryToStatute = true ∧
      k.annulledOn.isSome = true ∧ ∀ a, k.annulledOn = some a → k.adoptedOn ≤ a
    exceptions := [{ source := hnk "čl. 136", holds := fun k => k.theological = true }]
    deontic := .duty (InTime start) }

/-- The claim's reading: the days run from the adoption of the annulled decision. -/
def notice : Norm Case Notice := noticeFrom fun k _ => k.adoptedOn

/-- The other reading: the days run from the rector's decision to annul or suspend. -/
def noticeFromAnnulment : Norm Case Notice := noticeFrom fun _ a => a

/-- A decision of the governing board adopted on 1 March, annulled by the rector on 16 March. -/
def witness : Case :=
  { theological := false, contraryToLaw := true, contraryToRegulations := true, contraryToStatute := true,
    adoptedOn := 1, annulledOn := some 16 }

/-- Every annulment later than seven days after the decision is a case where no notice complies. -/
theorem impossibleAt (k : Case) (a : Nat) (h : notice.applies k) (ha : k.annulledOn = some a)
    (hl : k.adoptedOn + 7 < a) : ImpossibleDutyAt notice k := by
  refine ⟨h, ?_⟩
  intro n ⟨b, hb, h1, _, h3, _⟩
  rw [ha] at hb
  cases hb
  simp only at h3
  omega

/-- The decision of 1 March, annulled on 16 March: the time for notice ended on 8 March, before there was anything
to notify. -/
theorem defect : ImpossibleDuty notice := by
  refine ⟨witness, impossibleAt witness 16 ⟨⟨rfl, rfl, rfl, rfl, ?_⟩, ?_⟩ rfl (by decide)⟩
  · intro a h; cases h; decide
  · simp [notice, noticeFrom, witness]

/-- Counted from the annulment, notice on the same day always complies: there is no defect on that reading. -/
theorem meetable_from_annulment : ¬ ImpossibleDuty noticeFromAnnulment := by
  refine not_impossibleDuty_of_meetable rfl fun k h => ?_
  obtain ⟨⟨_, _, _, hs, _⟩, _⟩ := h
  obtain ⟨a, ha⟩ := Option.isSome_iff_exists.1 hs
  exact ⟨⟨a, a⟩, a, ha, Nat.le_refl _, Nat.le_refl _, Nat.le_add_right _ _, Nat.le_add_right _ _⟩

end BihLaw.Findings.Bih0776CrossCheck
