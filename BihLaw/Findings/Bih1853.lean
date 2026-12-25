import BihLaw.Defeasible

/-!
# BIH-1853: party wrongly told that it may appeal: the time for the claim runs from the ruling rejecting the appeal (FBiH Zakon o upravnom postupku čl. 208 st. 7) vs from the delivery of the administrative act (FBiH Zakon o upravnim sporovima čl. 18 st. 2)

Formalized in MH-1356.

* Zakon o upravnom postupku (ZUP; 2/98, 48/99, 61/22) čl. 208 st. 7: 'Kad protiv rješenja nije moguće izjaviti žalbu, a stranka je pogrešno upućena da se
  protiv tog rješenja može žaliti, pa je izjavila žalbu i zbog toga propustila rok za pokretanje upravnog spora, ovaj rok joj teče od dana
  dostavljanja rješenja kojim joj je žalba odbačena, ako stranka nije već prije toga pokrenula upravni spor.'
* Zakon o upravnim sporovima (ZUS; 9/05) čl. 18 st. 2: 'Tužba se podnosi u roku od 30 dana od dana dostavljanja upravnog akta stranci koja podnosi tužbu.'
  Čl. 25 st. 1: the court rejects a claim that is 'neblagovremena (član 18.)'.

**Both govern.** ZUP čl. 208 st. 7 fixes the start of the very period in which the dispute is started ('ovaj rok'). ZUS čl. 18 st. 2 fixes the start of the same
period for every party the act was delivered to; čl. 9 st. 2 opens the dispute against a first-instance act that cannot be appealed. The ZUS has no rule for
a party that was wrongly instructed: čl. 19 st. 3 saves only a claim handed to the wrong body, st. 3 of čl. 18 is for the attorney and the ombudsman.

**The attacked act is the first ruling**, not the ruling that rejects the appeal: for that second act both laws would count from the same delivery.

**Priority.** *Specialis* points to the ZUP (one kind of party), *posterior* to the ZUS (in force 24. 2. 2005; the ZUP 28. 1. 1998, čl. 305; 48/99 and 61/22 did not touch čl. 208).
Neither law has a clause on the other. ZUS čl. 55 calls in the civil procedure law only where the ZUS has no rule, and does not name the ZUP.

**The reading not taken.** ZUP čl. 208 st. 7 only completes ZUS čl. 18, as an exception from it for the misled party. Nothing would then collide
(`no_collision_if_completes`). ZUP čl. 208 st. 4 ('ne može zbog toga imati štetnih posljedica') speaks for it. But the ZUS makes no such reservation, and its
čl. 25 orders the court to measure the claim by čl. 18.
-/

namespace BihLaw.Findings.Bih1853

open BihLaw

/-- A claim by a party against a first-instance ruling delivered to it on day 0. -/
structure Claim where
  /-- the law allows an appeal against the ruling -/
  appealLies : Bool
  /-- the ruling's instruction says that an appeal lies -/
  toldToAppeal : Bool
  /-- the party appealed and because of that let the time for the claim pass ('zbog toga propustila rok') -/
  missedByAppealing : Bool
  /-- the party had already started a dispute before the appeal was rejected -/
  suedBefore : Bool
  /-- the day the ruling rejecting the appeal was delivered -/
  rejectionDelivered : Nat
  deriving Repr

/-- How the court counts the 30 days: the day from which they run. -/
structure Counting where
  fromDay : Nat
  deriving Repr

/-- ZUP čl. 208 st. 7 (quoted above). Every condition of the paragraph is encoded. Compliant: the period runs from the delivery of the ruling that rejected
the appeal. -/
def misledParty : Norm Claim Counting :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
        gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article := "čl. 208 st. 7" }
    enacted := 19980128
    scope := fun s => s.appealLies = false ∧ s.toldToAppeal = true ∧ s.missedByAppealing = true ∧ s.suedBefore = false
    deontic := .duty fun s c => c.fromDay = s.rejectionDelivered }

/-- ZUS čl. 18 st. 2 with čl. 25 st. 1 (quoted above): a party the attacked act was delivered to. Condition encoded: the act can be attacked at once, because no
appeal lies (čl. 9 st. 2). Compliant: the period runs from the delivery of the act. -/
def everyParty (es : List (Exception Claim)) : Norm Claim Counting :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnim sporovima", gazette := "Službene novine Federacije BiH 9/05",
        article := "čl. 18 st. 2" }
    enacted := 20050224
    scope := fun s => s.appealLies = false
    exceptions := es
    deontic := .duty fun _ c => c.fromDay = 0 }

/-- The norms collide for every misled party whose appeal is rejected after the day its ruling was delivered. -/
theorem collide_of (s : Claim) (h : misledParty.scope s) (hr : 0 < s.rejectionDelivered) : Collide misledParty (everyParty []) s := by
  refine ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl h.1, ?_⟩
  intro c ⟨h1, h2⟩
  have h1' : c.fromDay = s.rejectionDelivered := h1
  have h2' : c.fromDay = 0 := h2
  omega

/-- The ruling delivered on 1 March, the ruling rejecting the appeal on 20 April, 50 days later. -/
def witness : Claim :=
  { appealLies := false, toldToAppeal := true, missedByAppealing := true, suedBefore := false, rejectionDelivered := 50 }

/-- The witness in words: a ruling that cannot be appealed tells the party that it can. The party appeals, and 50 days after the delivery of the ruling it receives
the ruling that rejects the appeal. ZUP čl. 208 st. 7 counts the 30 days for the claim from that day; ZUS čl. 18 st. 2 from the delivery of the first
ruling. The court counts from one day. -/
theorem conflict : GenuineConflict misledParty (everyParty []) :=
  ⟨witness, collide_of witness ⟨rfl, rfl, rfl, rfl⟩ (by decide),
    unsettled_specialis_posterior
      ⟨rfl, rfl, fun _ h => h.1, ⟨false, false, false, false, 0⟩, rfl, fun h => Bool.noConfusion h.2.1⟩
      ⟨rfl, rfl, by decide, by decide, by decide⟩⟩

/-- A claim lodged on `day` is in time. -/
def InTime (c : Counting) (day : Nat) : Prop := day ≤ c.fromDay + 30

/-- What hangs on it: a claim lodged on 5 May, day 65, is in time on the first count and late on the second. -/
theorem day_65 (a b : Counting) (ha : a.fromDay = witness.rejectionDelivered) (hb : b.fromDay = 0) : InTime a 65 ∧ ¬ InTime b 65 := by
  have ha' : a.fromDay = 50 := ha
  unfold InTime
  omega

/-- The reading not taken: ZUP čl. 208 st. 7 as an exception from ZUS čl. 18 st. 2. -/
def completes : Exception Claim := { source := misledParty.source, holds := misledParty.scope }

/-- On that reading the two never collide. -/
theorem no_collision_if_completes (s : Claim) : ¬ Collide misledParty (everyParty [completes]) s :=
  fun h => not_collide_of_defeated_right ⟨completes, List.mem_singleton.2 rfl, h.1.1⟩ h

/-- Control: a party that was rightly instructed is under ZUS čl. 18 alone. -/
theorem apart_if_rightly_told (s : Claim) (h : s.toldToAppeal = false) : ¬ Collide misledParty (everyParty []) s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.1.1.2.1)

end BihLaw.Findings.Bih1853
