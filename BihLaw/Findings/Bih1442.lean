import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1442: from which day the 15 days for an appeal against a promotion decision run: from its making (Bosansko-podrinjski kanton, Закон о државној служби čl. 43 st. 6) and from its delivery to the person (FBiH Zakon o upravnom postupku čl. 227 st. 2)

Bosansko-podrinjski kanton: Закон о државној служби у Босанско-подрињском кантону Горажде (BPK; Službene novine
Bosansko-podrinjskog kantona Goražde 3/18, 6/20, 5/24, the amendments applied in `corpus/`; čl. 43 not amended). Federation:
Zakon o upravnom postupku (ZUP; Službene novine Federacije BiH 2/98, 48/99, 61/22, in the unofficial consolidation in
`corpus/`). Formalized in MH-1033, in the shape of BIH-0934 (Kanton Sarajevo, the same words).

* BPK čl. 43 st. 5: "Рјешење о унапређењу доноси руководилац органа државне службе, градоначелник, односно начелник, а
  примјерак рјешења доставља се Агенцији."
* BPK čl. 43 st. 6: "Незадовољни државни службеник има право поднијети жалбу Одбору за жалбе у року од 15 дана од дана
  доношења рјешења о унапређењу."
* ZUP čl. 227 st. 2: "Rok za žalbu za svaku osobu i za svaki organ kojima se rješenje dostavlja računa se od dana
  dostavljanja rješenja."

**Both govern**, if the promotion is an administrative matter. ZUP čl. 1 st. 1 binds "organi uprave kantona, kao i gradske i
općinske službe za upravu i drugi organi" that decide "u upravnim stvarima" on rights and duties. The BPK law speaks for it: a
"рјешење", an appeal to a second instance (čl. 69), the ZUP for making and delivering decisions on rights from employment
(čl. 28 st. 4). No provision says it in terms, so it is an open term (`administrativeMatter`), taken as given in `conflict`.
Čl. 43 st. 5 orders delivery only to the Agency; the situation therefore records whether the decision was delivered to the
appellant, and the ZUP norm governs only if it was.

**The conduct** is the day from which the Appeals Board counts the period, in days after the making of the decision. The
length, 15 days, is the same in both laws (ZUP čl. 227 st. 1), so whether a cantonal law may set another *length* (BIH-0381,
BIH-0396) does not matter here.

**Priority.** Two legal orders. BPK čl. 28 st. 4 applies the ZUP to the making and delivery of decisions, not to the appeal
period, and is not a clause by which čl. 43 st. 6 gives way. The ZUP gives way on a question of procedure only to a special
*federal* law (čl. 2: "samo izuzetno, posebnim federalnim zakonom"), written as `yields`; a canton may add only rules
"sukladna ovom zakonu" (čl. 1 st. 2). So nothing settles the pair (`unsettled_of_order_ne`).

**Reading not taken.** ZUP čl. 222 st. 2 leaves "pravo žalbe protiv prvostepenog rješenja kantonalnih organa uprave i
ustanova" to the cantonal law. If that covered the start of the period, the pair would be settled for the BPK law
(`settled_if_222_covers_start`). It is not read so: st. 3 and 4 say what is left to the law, whether an appeal lies and which
body decides it; the period has its own article, whose st. 1 reserves the length to a law and whose st. 2 reserves nothing;
and st. 2 names cantonal bodies only, while the witness is a decision of a municipal mayor.
-/

namespace BihLaw.Findings.Bih1442

open BihLaw

/-- Who made the decision (BPK čl. 43 st. 5). -/
inductive Maker where
  | headOfBody
  | cityMayor
  | municipalMayor
  deriving DecidableEq

/-- A first-instance decision and the civil servant who appeals against it. -/
structure Appealed where
  maker : Maker
  /-- a decision on promotion ("рјешење о унапређењу") -/
  promotion : Bool
  /-- the appellant is a dissatisfied civil servant ("незадовољни државни службеник") -/
  dissatisfiedCivilServant : Bool
  /-- the day the decision was delivered to the appellant, in days after its making; `none` if it was not -/
  deliveredOn : Option Nat

/-- How the appeal period is counted. -/
structure Counting where
  /-- the day from which the period runs, in days after the making of the decision (0: the day of the making) -/
  fromDay : Nat

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Закон о државној служби у Босанско-подрињском кантону Горажде",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 3/18, 6/20, 5/24", article }

def zupSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article }

/-- BPK čl. 43 st. 6 (quoted above). Conditions encoded: a promotion decision, appealed by a dissatisfied civil servant.
Compliant: the period runs from the making of the decision. -/
def fromMaking : Norm Appealed Counting :=
  { source := cantonSrc "čl. 43 st. 6",
    enacted := 20180214,
    scope := fun a => a.promotion = true ∧ a.dissatisfiedCivilServant = true,
    deontic := .duty fun _ c => c.fromDay = 0 }

/-- ZUP čl. 1 st. 1: the act binds the bodies "kad u upravnim stvarima, neposredno primjenjujući propise, rješavaju o pravima,
obavezama ili pravnim interesima građana, pravnih lica ili drugih stranaka". -/
def administrativeMatter : OpenTerm Appealed :=
  { term := "u upravnim stvarima", source := zupSrc "čl. 1 st. 1"
    decidedBy := "the Appeals Board deciding on the appeal, under court review"
    why := "the act does not define an administrative matter, nor say whether a decision on a civil servant's promotion is one" }

/-- ZUP čl. 227 st. 2 with čl. 1 st. 1 (quoted above). Conditions encoded: an administrative matter (open term); the decision
was delivered to the appellant. Gives way to a special
federal law (čl. 2). Compliant: the period runs from the day of delivery. -/
def fromDelivery : Norm Appealed Counting :=
  { source := zupSrc "čl. 227 st. 2",
    scope := fun a => administrativeMatter.Holds a ∧ a.deliveredOn.isSome = true,
    yields := fun src => src.jurisdiction = .fbih ∧ src.rank = .law ∧ src.act ≠ "Zakon o upravnom postupku",
    deontic := .duty fun a c => a.deliveredOn = some c.fromDay }

/-- A municipal mayor's promotion decision, delivered to an unsuccessful applicant five days after it was made. -/
def witness : Appealed :=
  { maker := .municipalMayor, promotion := true, dissatisfiedCivilServant := true, deliveredOn := some 5 }

/-- In an administrative matter the norms collide on every promotion decision delivered to the appellant on a later day than it was made. -/
theorem collide_of (a : Appealed) (d : Nat) (hp : a.promotion = true) (hc : a.dissatisfiedCivilServant = true)
    (hd : a.deliveredOn = some d) (hpos : 0 < d)
    (hm : administrativeMatter.Holds a) : Collide fromMaking fromDelivery a := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨hp, hc⟩, Norm.applies_of_no_exceptions rfl ⟨hm, ?_⟩, ?_⟩
  · show a.deliveredOn.isSome = true
    rw [hd]
    rfl
  · intro c ⟨h1, h2⟩
    have h1' : c.fromDay = 0 := h1
    have h2' : a.deliveredOn = some c.fromDay := h2
    rw [hd] at h2'
    have h3 : d = c.fromDay := Option.some.inj h2'
    omega

theorem unsettled : ¬ Settled fromMaking fromDelivery ∧ ¬ Settled fromDelivery fromMaking :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => Jurisdiction.noConfusion h.1)

/-- The witness in words: a municipal mayor promotes one of the civil servants who applied to the internal advertisement; the
decision is delivered to another applicant five days after it was made, who appeals. BPK čl. 43 st. 6 counts the period from
the making, ZUP čl. 227 st. 2 from the delivery. The Appeals Board counts from one day. Taken as given: the promotion is an administrative matter (open term). Two legal orders; the cantonal norm
does not give way, and the ZUP gives way only to a special federal law. -/
theorem conflict (h : Determined [administrativeMatter] witness) : GenuineConflict fromMaking fromDelivery :=
  ⟨witness, collide_of witness 5 rfl rfl rfl (by decide) (h _ (List.Mem.head _)), unsettled⟩

/-- An appeal lodged on `day` (after the making) is in time when the 15 days have not ended. -/
def inTime (c : Counting) (day : Nat) : Prop := day ≤ c.fromDay + 15

/-- What hangs on it: an appeal on day 18 is late on the cantonal count and in time on the federal one. -/
theorem eighteenth_day (c1 c2 : Counting) (h1 : c1.fromDay = 0) (h2 : witness.deliveredOn = some c2.fromDay) :
    ¬ inTime c1 18 ∧ inTime c2 18 := by
  have h2' : 5 = c2.fromDay := Option.some.inj h2
  unfold inTime
  omega

/-- On the cantonal count the period can end before the decision reaches the appellant. -/
theorem lapsed_before_delivery (c : Counting) (d : Nat) (h : c.fromDay = 0) (hd : 15 < d) : ¬ inTime c d := by
  unfold inTime
  omega

/-- Control: a decision delivered on the day it is made is counted alike. -/
theorem apart_if_same_day (a : Appealed) (h : a.deliveredOn = some 0) : ¬ Collide fromMaking fromDelivery a :=
  fun ⟨_, _, hc⟩ => hc { fromDay := 0 } ⟨rfl, h⟩

/-- Control: where the decision was not delivered to the appellant, the ZUP norm does not govern. -/
theorem apart_if_not_delivered (a : Appealed) (h : a.deliveredOn = none) : ¬ Collide fromMaking fromDelivery a := by
  intro ⟨_, hb, _⟩
  have hs : a.deliveredOn.isSome = true := hb.1.2
  rw [h] at hs
  cases hs

/-- The reading not taken: ZUP čl. 222 st. 2 leaves the start of the period, too, to the cantonal law. -/
def fromDelivery222 : Norm Appealed Counting :=
  { fromDelivery with yields := fun src => src.jurisdiction = .canton "Bosansko-podrinjski" ∧ src.rank = .law }

/-- On that reading the cantonal law is applied and the collision is no defect. -/
theorem settled_if_222_covers_start : Settled fromMaking fromDelivery222 := by
  refine ⟨⟨.express, rfl, Or.inl ⟨rfl, rfl⟩⟩, ?_⟩
  have hne : ¬ SameOrder fromDelivery222 fromMaking := fun h => Jurisdiction.noConfusion h
  intro β hp
  cases β with
  | specialis => exact hne hp.1
  | posterior => exact hne hp.1
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1
  | superior =>
    rcases hp.1 with h | h | h
    · exact hne h.1
    · exact Jurisdiction.noConfusion h.1
    · exact h

end BihLaw.Findings.Bih1442
