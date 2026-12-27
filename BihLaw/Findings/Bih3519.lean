import BihLaw.Defeasible

/-!
# BIH-3519: party wrongly told that it may appeal: the time for the claim runs from the ruling rejecting the appeal (RS Закон о општем управном поступку čl. 198 st. 7) vs from the delivery of the administrative act (RS Zakon o upravnim sporovima čl. 15 st. 2)

Formalized in MH-2431. The FBiH pair is BIH-1853.

* Закон о општем управном поступку (ZUP; 13/02, 87/07, 50/10, 66/18) čl. 198 st. 7: 'Кад против решења није могуће изјавити жалбу, а странка је погрешно
  упућена да се против тог решења може жалити, па је изјавила жалбу и због тога пропустила рок за покретање управног спора овај рок јој тече од дана
  достављања решења којим јој је жалба одбачена, ако странка није већ пре тога покренула управни спор.'
* Zakon o upravnim sporovima (ZUS; 109/05, 63/11) čl. 15 st. 2: 'Tužba se podnosi u roku od 30 dana od dana dostavljanja upravnog akta stranci koja podnosi
  tužbu.' Čl. 22 st. 1 item 1: the court rejects a claim that is 'neblagovremena'.

**Both govern.** ZUP čl. 198 st. 7 fixes the start of the very period in which the dispute is started ('овај рок'). ZUS čl. 15 st. 2 fixes the start of the same period
for every party the act was delivered to; a ruling without an appeal is final, so čl. 7 st. 1 opens the dispute against it. The ZUS has no rule for a party that was
wrongly instructed: čl. 16 st. 2 saves only a claim handed to the wrong body, čl. 15 st. 3 is for the attorney.

**The attacked act is the first ruling**, not the ruling that rejects the appeal: for that second act both laws would count from the same delivery.

**Priority.** *Specialis* points to the ZUP (one kind of party), *posterior* to the ZUS: 13/02 was published on 18. 3. 2002 and is in force from the eighth day (čl. 277),
26. 3. 2002; 109/05 on 8. 12. 2005, in force 16. 12. 2005 (čl. 69 st. 2). None of 87/07, 50/10 and 66/18 changed čl. 198; 63/11 left čl. 15 alone. ZUS čl. 5 and 17 give way
to other rules, čl. 15 and 22 do not. Čl. 48 calls in the civil procedure law only where the ZUS has no rule, and does not name the ZUP.

**The reading not taken.** ZUP čl. 198 st. 7 only completes ZUS čl. 15, as an exception from it for the misled party. Nothing would then collide
(`no_collision_if_completes`). ZUP čl. 198 st. 4 ('не може због тога имати штетних последица') speaks for it. But the ZUS makes no such reservation, and its
čl. 22 orders the court to reject a late claim.
-/

namespace BihLaw.Findings.Bih3519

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

/-- ZUP čl. 198 st. 7 (quoted above). Every condition of the paragraph is encoded. Compliant: the period runs from the delivery of the ruling that rejected
the appeal. -/
def misledParty : Norm Claim Counting :=
  { source :=
      { jurisdiction := .rs, rank := .law, act := "Закон о општем управном поступку",
        gazette := "Službeni glasnik Republike Srpske 13/02, 87/07 (ispravka), 50/10, 66/18", article := "čl. 198 st. 7" }
    enacted := 20020326
    scope := fun s => s.appealLies = false ∧ s.toldToAppeal = true ∧ s.missedByAppealing = true ∧ s.suedBefore = false
    deontic := .duty fun s c => c.fromDay = s.rejectionDelivered }

/-- ZUS čl. 15 st. 2 with čl. 22 st. 1 (quoted above): a party the attacked act was delivered to. Condition encoded: the act can be attacked at once, because no
appeal lies (čl. 7 st. 1). Compliant: the period runs from the delivery of the act. -/
def everyParty (es : List (Exception Claim)) : Norm Claim Counting :=
  { source :=
      { jurisdiction := .rs, rank := .law, act := "Zakon o upravnim sporovima", gazette := "Službeni glasnik Republike Srpske 109/05, 63/11",
        article := "čl. 15 st. 2" }
    enacted := 20051216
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
the ruling that rejects the appeal. ZUP čl. 198 st. 7 counts the 30 days for the claim from that day; ZUS čl. 15 st. 2 from the delivery of the first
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

/-- The reading not taken: ZUP čl. 198 st. 7 as an exception from ZUS čl. 15 st. 2. -/
def completes : Exception Claim := { source := misledParty.source, holds := misledParty.scope }

/-- On that reading the two never collide. -/
theorem no_collision_if_completes (s : Claim) : ¬ Collide misledParty (everyParty [completes]) s :=
  fun h => not_collide_of_defeated_right ⟨completes, List.mem_singleton.2 rfl, h.1.1⟩ h

/-- Control: a party that was rightly instructed is under ZUS čl. 15 alone. -/
theorem apart_if_rightly_told (s : Claim) (h : s.toldToAppeal = false) : ¬ Collide misledParty (everyParty []) s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.1.1.2.1)

end BihLaw.Findings.Bih3519
