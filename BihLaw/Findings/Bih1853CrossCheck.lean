import BihLaw.Defeasible

/-!
# BIH-1853, cross-check (MH-1703)

Written from the claim and the corpus text, before the first module was opened.

**Zakon o upravnom postupku** (ZUP; 2/98, 48/99, 61/22, unofficial consolidation), čl. 208 st. 7: 'Kad protiv rješenja nije moguće
izjaviti žalbu, a stranka je pogrešno upućena da se protiv tog rješenja može žaliti, pa je izjavila žalbu i zbog toga propustila
rok za pokretanje upravnog spora, ovaj rok joj teče od dana dostavljanja rješenja kojim joj je žalba odbačena, ako stranka nije već
prije toga pokrenula upravni spor.' 'Ovaj rok' is the period for the administrative dispute; ZUP does not fix its length.
Neither 48/99 nor 61/22 changed čl. 208 (`meta.json`), so the paragraph is of 1998.

**Zakon o upravnim sporovima** (ZUS; 9/05):

* čl. 18 st. 2: 'Tužba se podnosi u roku od 30 dana od dana dostavljanja upravnog akta stranci koja podnosi tužbu.'
* čl. 25 st. 1: 'Nadležni sud rješenjem će odbaciti tužbu ako utvrdi: • da je tužba neblagovremena (član 18.), …'
* čl. 9: a dispute lies against an act of second instance, and of first instance where the law allows no appeal.
* čl. 16 to 25 have no rule on a wrong instruction, and čl. 55 sends what ZUS leaves out to the law on civil procedure, not to ZUP.
  Čl. 77 repeals only the earlier law on administrative disputes.

The claim is the one against the original ruling. The ruling rejecting the appeal is another act, with a period of its own.

**Priority.** ZUP is the special rule (a wrongly instructed party), ZUS the later law (in force 24. 2. 2005): the two point opposite
ways, and neither law has a clause on the other.
-/

namespace BihLaw.Findings.Bih1853CrossCheck

open BihLaw

/-- A claim before the competent court against a ruling. Days are counted from its delivery to the claimant (day 0). -/
structure Claim where
  /-- the act is one ZUS lets be disputed: an administrative act not excluded by čl. 11 -/
  disputable : Bool
  /-- an appeal lies against the ruling -/
  appealAllowed : Bool
  /-- the ruling was delivered to the claimant -/
  delivered : Bool
  /-- the ruling wrongly told the party that it may appeal -/
  toldToAppeal : Bool
  /-- the day the ruling rejecting the party's appeal was delivered to it; `none` if it did not appeal or has no such ruling -/
  rejection : Option Nat
  /-- the party missed the period for the dispute because it appealed ('zbog toga propustila rok') -/
  missedBecauseOfAppeal : Bool
  /-- the party had started the dispute before the appeal was rejected -/
  startedBefore : Bool
  /-- the end of a period that falls on a day the court does not work moves by so many days (ZPP čl. 324 st. 4, ZUS čl. 55) -/
  shift : Nat
  /-- the day on which the claim counts as handed to the court (ZUS čl. 19) -/
  filed : Nat
  deriving DecidableEq, Repr

/-- How the court treats the claim as to time. -/
inductive Treatment where
  | takenAsTimely
  | rejectedAsLate
  deriving DecidableEq, Repr

/-- The period runs from the rejection of the appeal: 30 days (ZUS čl. 18 st. 2) from that day. -/
def InTimeFromRejection (s : Claim) : Prop := ∃ r, s.rejection = some r ∧ s.filed ≤ r + 30 + s.shift

/-- The period runs from the delivery of the act. -/
def InTimeFromDelivery (s : Claim) : Prop := s.filed ≤ 30 + s.shift

def zup : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku"
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article := "čl. 208 st. 7" }

def zus : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnim sporovima"
    gazette := "Službene novine Federacije BiH 9/05", article := "čl. 18 st. 2, čl. 25 st. 1" }

/-- ZUP čl. 208 st. 7, every condition of the sentence: a ruling open to a dispute and not to an appeal, delivered with the wrong
instruction; the party appealed, the appeal was rejected, it missed the period because of that, and had not started the dispute
already. In force on the eighth day after publication (čl. 305): 2/98 is of 20. 1. 1998 (gazette act list, `gazette_toc.py`). -/
def fromRejection : Norm Claim Treatment :=
  { source := zup
    enacted := 19980128
    scope := fun s => s.disputable = true ∧ s.appealAllowed = false ∧ s.delivered = true ∧ s.toldToAppeal = true ∧
      s.rejection.isSome = true ∧ s.missedBecauseOfAppeal = true ∧ s.startedBefore = false
    deontic := .duty fun s c => c = .takenAsTimely ↔ InTimeFromRejection s }

/-- ZUS čl. 18 st. 2 with čl. 25 st. 1. Conditions: an act open to a dispute (čl. 8, 9, 11), delivered to the claimant (otherwise
čl. 18 st. 3). A later claim must be rejected; the article makes no exception and yields to no other law. -/
def fromDelivery : Norm Claim Treatment :=
  { source := zus
    enacted := 20050224
    scope := fun s => s.disputable = true ∧ s.appealAllowed = false ∧ s.delivered = true
    deontic := .duty fun s c => c = .takenAsTimely ↔ InTimeFromDelivery s }

/-- The wrongly instructed party is a special case of the claimant. -/
theorem special : PrevailsBy .specialis fromRejection fromDelivery :=
  ⟨rfl, rfl, fun _ h => ⟨h.1, h.2.1, h.2.2.1⟩,
    ⟨true, false, true, false, none, false, false, 0, 1⟩, ⟨rfl, rfl, rfl⟩, fun h => by cases h.2.2.2.1⟩

/-- ZUS is the later law. -/
theorem later : PrevailsBy .posterior fromDelivery fromRejection := by
  refine ⟨rfl, rfl, ?_, ?_, ?_⟩ <;> decide

/-- A party told that it may appeal a ruling that is final appeals; the ruling rejecting the appeal reaches it on day 45, and it
files the claim on day 55. -/
def witness : Claim :=
  { disputable := true, appealAllowed := false, delivered := true, toldToAppeal := true, rejection := some 45
    missedBecauseOfAppeal := true, startedBefore := false, shift := 0, filed := 55 }

/-- They collide in every case of čl. 208 st. 7 where the claim comes after day 30 and within 30 days of the rejection. -/
theorem collide_of {s : Claim} (h : fromRejection.scope s) (ht : InTimeFromRejection s) (hl : ¬ InTimeFromDelivery s) :
    Collide fromRejection fromDelivery s :=
  ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl (special.2.2.1 s h),
    fun _ hc => hl (hc.2.1 (hc.1.2 ht))⟩

/-- Witness: the claim filed on day 55 is in the tenth day of the period ZUP čl. 208 st. 7 gives, and 25 days late under ZUS čl. 18
st. 2, so čl. 25 st. 1 has the court reject it. The earlier special rule and the later general law point opposite ways. -/
theorem conflict : GenuineConflict fromRejection fromDelivery :=
  ⟨witness,
    collide_of ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩ ⟨45, rfl, by decide⟩ (by unfold InTimeFromDelivery; decide),
    unsettled_specialis_posterior special later⟩

end BihLaw.Findings.Bih1853CrossCheck
