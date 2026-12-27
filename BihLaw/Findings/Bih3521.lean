import BihLaw.Defeasible

/-!
# BIH-3521: district court for a dispute over a ruling made by an organizational unit: the court at the seat of the unit (RS Zakon o upravnim sporovima čl. 5) vs at the seat of the first-instance administrative body (RS Zakon o sudovima čl. 31 st. 1 tač. g)

Formalized in MH-2431.

* Zakon o upravnim sporovima (ZUS; Službeni glasnik Republike Srpske 109/05, 63/11) čl. 5: 'Upravne sporove rješava okružni sud i to prema sjedištu prvostepenog organa,
  odnosno njegove organizacione jedinice, ukoliko posebnim zakonom nije drugačije određeno.'
* Zakon o sudovima Republike Srpske (37/12, 44/15, 100/17) čl. 31 st. 1 tač. g: the district court is competent 'da odlučuje u svim upravnim sporovima i to prema sjedištu
  prvostepenog upravnog organa'.

**The rule on units.** Čl. 5 has two limbs for two different facts: the body itself ruled, or a unit of it did. In the first both laws name one court (`agree_if_body_ruled`).
The second limb is compared on its own (`docs/method/conflicts.md`, "Two fine ranges for one act": alternatives that are different facts are compared one by one).

**A unit is not the body.** Čl. 5 itself tells 'prvostepeni organ' from 'njegova organizaciona jedinica'; the courts law names only the body and speaks of 'svim' disputes. Where a law
makes the unit itself the body of the first instance (Zakon o premjeru i katastru: 'u prvom stepenu – područna jedinica Uprave'; procedure law čl. 213 st. 2), its seat is that
body's seat and nothing collides (`agree_if_unit_is_body`). The witness is a unit that rules in the name of the body.

**Priority.** One order and rank. *Specialis* points to the ZUS (disputes over rulings of units), *posterior* to the courts law: 37/12 was published on 27. 4. 2012 and is in force
from the eighth day (čl. 102), 5. 5. 2012; 44/15 and 100/17 did not change tač. g. The ZUS is in force from 16. 12. 2005; 63/11 left čl. 5 alone. The courts law repeals only the
former courts law (čl. 101).

**'Ukoliko posebnim zakonom nije drugačije određeno'.** The courts law regulates the courts in general and all disputes alike; it is not special to čl. 5, so the clause does not
reach it. An inference: if it did, čl. 5 would give way (`no_collision_if_special_law`).

**The other reading of čl. 5**: one rule for all disputes, whose content depends on who ruled. Then neither norm is narrower and the later courts law prevails
(`settled_if_one_rule`).
-/

namespace BihLaw.Findings.Bih3521

open BihLaw

/-- The district courts of courts law čl. 28. -/
inductive Court where
  | banjaLuka | bijeljina | doboj | trebinje | istocnoSarajevo | prijedor | zvornik
  deriving DecidableEq, Repr

/-- An administrative dispute, by who made the first-instance ruling. -/
structure Dispute where
  /-- the ruling was made by an organizational unit of a body -/
  unitRuled : Bool
  /-- a law makes the unit itself the body of the first instance -/
  unitIsBody : Bool
  /-- the court in whose area the body has its seat -/
  bodySeat : Court
  /-- the court in whose area the unit has its seat -/
  unitSeat : Court
  deriving Repr

/-- The seat of the first-instance body: the unit's, only where a unit ruled that is itself that body. -/
def firstInstanceSeat (s : Dispute) : Court :=
  if s.unitRuled && s.unitIsBody then s.unitSeat else s.bodySeat

def zusSource : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o upravnim sporovima", gazette := "Službeni glasnik Republike Srpske 109/05, 63/11",
    article := "čl. 5 st. 1" }

/-- ZUS čl. 5, second limb (quoted above). Condition encoded: an organizational unit made the first-instance ruling. The conduct is the court that decides the
dispute. Compliant: the court at the seat of the unit. `es`: what the clause on special laws takes out. -/
def unitRule (es : List (Exception Dispute)) : Norm Dispute Court :=
  { source := zusSource
    enacted := 20051216
    scope := fun s => s.unitRuled = true
    exceptions := es
    deontic := .duty fun s c => c = s.unitSeat }

/-- Courts law čl. 31 st. 1 tač. g (quoted above). No condition: 'u svim upravnim sporovima'. Compliant: the court at the seat of the first-instance body. -/
def courtsLaw : Norm Dispute Court :=
  { source :=
      { jurisdiction := .rs, rank := .law, act := "Zakon o sudovima Republike Srpske",
        gazette := "Službeni glasnik Republike Srpske 37/12, 44/15, 100/17", article := "čl. 31 st. 1 tač. g" }
    enacted := 20120505
    scope := fun _ => True
    deontic := .duty fun s c => c = firstInstanceSeat s }

/-- They collide wherever a unit that is not itself the body ruled, and the two seats lie in the areas of different courts. -/
theorem collide_of (s : Dispute) (hu : s.unitRuled = true) (hb : s.unitIsBody = false) (hne : s.unitSeat ≠ s.bodySeat) :
    Collide (unitRule []) courtsLaw s := by
  refine ⟨Norm.applies_of_no_exceptions rfl hu, Norm.applies_of_no_exceptions rfl trivial, ?_⟩
  intro c ⟨h1, h2⟩
  have h1' : c = s.unitSeat := h1
  have h2' : c = firstInstanceSeat s := h2
  have h3 : firstInstanceSeat s = s.bodySeat := by simp [firstInstanceSeat, hb]
  exact hne (h1'.symm.trans (h2'.trans h3))

def witness : Dispute := { unitRuled := true, unitIsBody := false, bodySeat := .banjaLuka, unitSeat := .trebinje }

/-- The witness in words: a republic body with its seat in Banja Luka rules in the first instance through its unit in Trebinje, which acts in the body's name. The ZUS gives the
dispute to the district court in Trebinje, the courts law to the one in Banja Luka. One court decides one dispute. -/
theorem conflict : GenuineConflict (unitRule []) courtsLaw :=
  ⟨witness, collide_of witness rfl rfl (by decide),
    unsettled_specialis_posterior
      ⟨rfl, rfl, fun _ _ => trivial, ⟨false, false, .banjaLuka, .banjaLuka⟩, trivial, fun h => Bool.noConfusion h⟩
      ⟨rfl, rfl, by decide, by decide, by decide⟩⟩

/-- Control: a unit that is itself the first-instance body. -/
theorem agree_if_unit_is_body (s : Dispute) (hb : s.unitIsBody = true) : ¬ Collide (unitRule []) courtsLaw s := by
  intro ⟨ha, _, h⟩
  have hu : s.unitRuled = true := ha.1
  exact h s.unitSeat ⟨rfl, show s.unitSeat = firstInstanceSeat s by simp [firstInstanceSeat, hu, hb]⟩

/-- The clause of čl. 5, read as reaching the courts law. -/
def specialLaw : Exception Dispute := { source := zusSource, holds := courtsLaw.scope }

/-- The reading not taken: the courts law is a 'posebni zakon'. -/
theorem no_collision_if_special_law (s : Dispute) : ¬ Collide (unitRule [specialLaw]) courtsLaw s :=
  not_collide_of_defeated_left ⟨specialLaw, List.mem_singleton.2 rfl, trivial⟩

/-- Čl. 5 as one rule for every dispute. -/
def wholeRule : Norm Dispute Court :=
  { source := zusSource
    enacted := 20051216
    scope := fun _ => True
    deontic := .duty fun s c => c = if s.unitRuled then s.unitSeat else s.bodySeat }

/-- Where the body itself ruled, both laws name one court. -/
theorem agree_if_body_ruled (s : Dispute) (h : s.unitRuled = false) : ¬ Collide wholeRule courtsLaw s := by
  intro ⟨_, _, hc⟩
  exact hc s.bodySeat ⟨show s.bodySeat = if s.unitRuled then s.unitSeat else s.bodySeat by simp [h],
    show s.bodySeat = firstInstanceSeat s by simp [firstInstanceSeat, h]⟩

/-- The reading not taken: compared as one rule, the later courts law prevails. -/
theorem settled_if_one_rule : Settled courtsLaw wholeRule := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact hp.2.2.2.elim fun t ⟨_, h⟩ => h trivial
  | posterior => exact absurd hp.2.2.2.2 (show ¬ 20120505 < 20051216 by decide)
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by simp [Rank.Above, wholeRule, courtsLaw, zusSource])
    · cases h
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih3521
