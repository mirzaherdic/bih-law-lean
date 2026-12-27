import BihLaw.Defeasible

/-!
# BIH-3520: party wrongly told that it may appeal: the time for the claim runs from the ruling rejecting the appeal (Brčko Zakon o upravnom postupku čl. 195 st. 7) vs from the delivery of the administrative act (Brčko Zakon o upravnim sporovima čl. 17 st. 2)

Formalized in MH-2431. The FBiH pair is BIH-1853, the RS pair BIH-3519.

* Zakon o upravnom postupku Brčko distrikta BiH (ZUP; 3/00 to 23/19) čl. 195 st. 7: 'Kad protiv rješenja nije moguće izjaviti žalbu a stranka je pogrešno upućena da
  se protiv tog rješenja može žaliti, pa je izjavila žalbu i zbog toga propustila rok za pokretanje upravnog spora, ovaj rok joj teče od dana dostavljanja rješenja
  kojim joj je žalba odbačena, ako stranka nije već prije toga pokrenula upravni spor.'
* Zakon o upravnim sporovima Brčko Distrikta BiH (ZUS; 4/00, 1/01) čl. 17 st. 2: 'Tužba se podnosi u roku od 30 dana od dana dostavljanja upravnog akta stranci koja
  podnosi tužbu.' Čl. 23 st. 1 item 1: the court rejects a claim 'podnesena neblagovremeno'.

**Both govern.** ZUP čl. 195 st. 7 fixes the start of the very period in which the dispute is started ('ovaj rok'). ZUS čl. 17 st. 2 fixes the start of the same period for
every party the act was delivered to; čl. 7 st. 2 opens the dispute against a first-instance act without an appeal. The ZUS has no rule for a party that was wrongly
instructed: its article on handing in the claim saves only one given to the wrong body, čl. 17 st. 3 is for the ombudsman.

**The attacked act is the first ruling**, not the ruling that rejects the appeal: for that second act both laws would count from the same delivery.

**Priority.** *Specialis* points to the ZUP (one kind of party), *posterior* to the ZUS.

* The ZUP's rule is of 2000. The original 3/00 (Assembly's register, 'Osnovni tekst zakona sa izmjenama') has st. 7 in the words above but for a misprint ('moguše'), and none of
  5/00, 9/02, 8/03, 8/04, 25/05, 8/07, 10/07, 19/07, 2/08, 36/09, 21/18 and 23/19 names čl. 195 (all read in MH-2431). In force 5. 9. 2000 (čl. 287).
* The ZUS was adopted on 3. 8. 2000, after the ZUP (28. 7. 2000), and applies from 1. 4. 2001 (čl. 52 st. 1, as changed by 1/01). The day 4/00 was published is not on the
  Assembly's file, so `enacted` is the first day of application, the day from which the two meet.

ZUS čl. 32 calls in the civil procedure law only for questions the ZUS does not regulate, and does not name the ZUP. Restoration of time under that law (čl. 79, 80) needs a
proposal and presupposes that the period has passed, while under ZUP čl. 195 st. 7 it still runs.

**The reading not taken.** ZUP čl. 195 st. 7 only completes ZUS čl. 17, as an exception from it for the misled party. Nothing would then collide
(`no_collision_if_completes`). ZUP čl. 195 st. 4 ('ne može zbog toga imati štetnih posljedica') and the few days between the two laws speak for it. But the ZUS makes no such
reservation, and its čl. 23 orders the court to reject a late claim.
-/

namespace BihLaw.Findings.Bih3520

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

/-- ZUP čl. 195 st. 7 (quoted above). Every condition of the paragraph is encoded. Compliant: the period runs from the delivery of the ruling that rejected
the appeal. -/
def misledParty : Norm Claim Counting :=
  { source :=
      { jurisdiction := .brcko, rank := .law, act := "Zakon o upravnom postupku Brčko distrikta Bosne i Hercegovine",
        gazette := 
          "Službeni glasnik Brčko distrikta BiH 3/00, 5/00, 9/02, 8/04, 25/05, 8/07, 10/07, 19/07, 2/08, 36/09, 48/11 (prečišćeni tekst), 21/18, 23/19", article := "čl. 195 st. 7" }
    enacted := 20000905
    scope := fun s => s.appealLies = false ∧ s.toldToAppeal = true ∧ s.missedByAppealing = true ∧ s.suedBefore = false
    deontic := .duty fun s c => c.fromDay = s.rejectionDelivered }

/-- ZUS čl. 17 st. 2 with čl. 23 st. 1 (quoted above): a party the attacked act was delivered to. Condition encoded: the act can be attacked at once, because no
appeal lies (čl. 7 st. 2). Compliant: the period runs from the delivery of the act. -/
def everyParty (es : List (Exception Claim)) : Norm Claim Counting :=
  { source :=
      { jurisdiction := .brcko, rank := .law, act := "Zakon o upravnim sporovima Brčko Distrikta Bosne i Hercegovine", gazette := "Službeni glasnik Brčko Distrikta BiH 4/00, 1/01",
        article := "čl. 17 st. 2" }
    enacted := 20010401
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
the ruling that rejects the appeal. ZUP čl. 195 st. 7 counts the 30 days for the claim from that day; ZUS čl. 17 st. 2 from the delivery of the first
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

/-- The reading not taken: ZUP čl. 195 st. 7 as an exception from ZUS čl. 17 st. 2. -/
def completes : Exception Claim := { source := misledParty.source, holds := misledParty.scope }

/-- On that reading the two never collide. -/
theorem no_collision_if_completes (s : Claim) : ¬ Collide misledParty (everyParty [completes]) s :=
  fun h => not_collide_of_defeated_right ⟨completes, List.mem_singleton.2 rfl, h.1.1⟩ h

/-- Control: a party that was rightly instructed is under ZUS čl. 17 alone. -/
theorem apart_if_rightly_told (s : Claim) (h : s.toldToAppeal = false) : ¬ Collide misledParty (everyParty []) s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.1.1.2.1)

end BihLaw.Findings.Bih3520
