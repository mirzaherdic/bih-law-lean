import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0928: from which day the appeal period against a posted decision runs for an unknown investor: from the posting (HNK Zakon o prostornom uređenju čl. 84 st. 2) and from the delivery deemed made 15 days later (FBiH Zakon o upravnom postupku čl. 227 st. 2, čl. 92)

Hercegovačko-neretvanski kanton: Zakon o prostornom uređenju (ZPU; Narodne novine Hercegovačko-neretvanske županije 4/04, 4/14,
16/25; čl. 81 and 84 are text of 4/04). Federation: Zakon o upravnom postupku (ZUP; Službene novine Federacije BiH 2/98,
48/99, 61/22, in the unofficial consolidation in `corpus/`). Formalized in MH-894; the twin of BIH-0818 and BIH-0851.

* ZPU čl. 84 st. 1: "Ako je investitor koji obavlja gradnju protivno propisima nepoznat, ili ako je nepoznatog boravišta,
  inspektor će odgovarajuće rješenje i zaključak o dozvoli izvršenja oglasiti na oglasnoj ploči i izvješće o tome staviti na
  građevinu koja se gradi."
* ZPU čl. 84 st. 2: "Obveza izvršenja ovih pismena, kao i rok za žalbu počinje teći od dana njihovog objavljivanja na oglasnoj
  ploči."
* ZUP čl. 92: "Ako se radi o osobi ili više osoba koje organu nisu poznate ili koje se ne mogu odrediti, dostavljanje pismena
  će se izvršiti javnim priopćenjem na oglasnoj tabli organa koji je pismeno izdao. Smatra se da je dostavljanje pismena
  izvršeno poslije isteka 15 dana od dana isticanja priopćenja na oglasnoj tabli, ako organ koji je pismeno izdao ne odredi
  duži rok."
* ZUP čl. 227 st. 2: "Rok za žalbu za svaku osobu i za svaki organ kojima se rješenje dostavlja računa se od dana
  dostavljanja rješenja."

**Both govern.** ZUP čl. 1 st. 1 binds "organi uprave kantona, kao i gradske i općinske službe za upravu" in every
administrative matter, and ZPU čl. 81 st. 1 itself applies the regulations on administrative procedure to inspection "ako
odredbama ovoga Zakona nije drugačije utvrđeno". No federal law takes the case out: the special rule of the federal Zakon o
prostornom planiranju i korištenju zemljišta (čl. 96 st. 2, the period from the posting) concerns the federal building
inspector.

**The notice board.** ZPU čl. 84 st. 1 does not say whose; the model takes the board of the body that issued the decision, the
one ZUP čl. 92 names, so that one posting falls under both.

**The conduct** is the day from which the body deciding on the appeal counts the appeal period (ZUP čl. 231 st. 2: a late
appeal is rejected), in days after the posting. The length of the period (eight days, ZPU čl. 81 st. 3) is not in dispute:
ZUP čl. 227 st. 1 lets a law set it. ZPU čl. 81 st. 3 counts it "od dana prijama rješenja" in general; čl. 84 st. 2 is the
special rule of the same act for the unknown investor.

**Priority.** Two legal orders. The ZPU does not give way: čl. 81 st. 1 keeps its own rule where it has one. The ZUP gives way on
a question of procedure only to a special *federal* law (čl. 2: "samo izuzetno, posebnim federalnim zakonom"; čl. 3), written
as `yields`; a canton may add only rules "sukladna ovom zakonu" (čl. 1 st. 2). So nothing settles the pair
(`unsettled_of_order_ne`). That the ZUP is the norm to apply follows from its čl. 1 and 2; no constitutional clause is encoded
(`outranks` unset).

**Reading not taken.** ZUP čl. 222 st. 2 leaves "pravo žalbe protiv prvostepenog rješenja kantonalnih organa uprave i
ustanova" to the cantonal law. If that covered the start of the period, the ZUP would give way and the pair would be settled
for the cantonal law (`settled_if_222_covers_start`). It is not read so: st. 3 and 4 say what is left to the law, whether an
appeal lies and which body decides it; the period has its own article (čl. 227), whose st. 1 reserves the length to a law and
whose st. 2 reserves nothing; and st. 2 names cantonal bodies only, while the witness is a decision of a municipal inspector
(ZPU čl. 75 st. 1).

Left out: an investor who is known but whose residence is not (ZPU čl. 84 st. 1; the ZUP then appoints a temporary
representative, čl. 85 st. 2) is under the cantonal norm only; the time limit for carrying out the measure.
-/

namespace BihLaw.Findings.Bih0928

open BihLaw

/-- What the body knows of the addressee of the decision. -/
inductive Addressee where
  /-- "investitor nepoznat"; "osobi … koje organu nisu poznate" -/
  | unknown
  /-- "nepoznatog boravišta" -/
  | residenceUnknown
  | known
  deriving DecidableEq

/-- A first-instance decision of an administrative body in the canton. -/
structure Decision where
  /-- an urban-planning inspector's decision on building contrary to the rules (čl. 84 st. 1) -/
  planningInspector : Bool
  addressee : Addressee
  /-- posted on the notice board of the body that issued it -/
  posted : Bool
  /-- days beyond the fifteen, if the body set a longer term (ZUP čl. 92: "duži rok") -/
  extraDays : Nat

/-- How the appeal period is counted. -/
structure Counting where
  /-- the day from which the period runs, in days after the posting (0: the day of the posting) -/
  fromDay : Nat

/-- The day delivery is deemed made (ZUP čl. 92), in days after the posting. -/
def Decision.deemedDelivery (d : Decision) : Nat := 15 + d.extraDays

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law, act := "Zakon o prostornom uređenju",
    gazette := "Narodne novine Hercegovačko-neretvanske županije 4/04, 4/14, 16/25", article }

def zupSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article }

/-- ZPU čl. 84 st. 2 with st. 1 (quoted above). Conditions encoded: a planning inspector's decision on building contrary to
the rules, the investor or their residence unknown, the decision posted. Compliant: the period runs from the posting. -/
def fromPosting : Norm Decision Counting :=
  { source := cantonSrc "čl. 84 st. 2",
    enacted := 20040616,
    scope := fun d => d.planningInspector = true ∧ (d.addressee = .unknown ∨ d.addressee = .residenceUnknown) ∧
      d.posted = true,
    deontic := .duty fun _ c => c.fromDay = 0 }

/-- ZUP čl. 227 st. 2 with čl. 92 (quoted above). Conditions encoded: the addressee is unknown to the body and the decision
was posted on its notice board. Gives way to a special federal law (čl. 2). Compliant: the period runs from the day delivery
is deemed made, fifteen days or the longer term after the posting. -/
def fromDelivery : Norm Decision Counting :=
  { source := zupSrc "čl. 227 st. 2",
    scope := fun d => d.addressee = .unknown ∧ d.posted = true,
    yields := fun src => src.jurisdiction = .fbih ∧ src.rank = .law ∧ src.act ≠ "Zakon o upravnom postupku",
    deontic := .duty fun d c => c.fromDay = d.deemedDelivery }

/-- A municipal planning inspector's decision against an investor nobody knows, posted, no longer term set. -/
def witness : Decision := { planningInspector := true, addressee := .unknown, posted := true, extraDays := 0 }

/-- The norms collide on every posted decision of a planning inspector against an unknown investor, whatever longer term
the body sets. -/
theorem collide_of (d : Decision) (hi : d.planningInspector = true) (hu : d.addressee = .unknown)
    (hp : d.posted = true) : Collide fromPosting fromDelivery d := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨hi, Or.inl hu, hp⟩, Norm.applies_of_no_exceptions rfl ⟨hu, hp⟩, ?_⟩
  intro c ⟨h1, h2⟩
  have h1' : c.fromDay = 0 := h1
  have h2' : c.fromDay = 15 + d.extraDays := h2
  omega

theorem unsettled : ¬ Settled fromPosting fromDelivery ∧ ¬ Settled fromDelivery fromPosting :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => Jurisdiction.noConfusion h.1)

/-- The witness in words: a municipal urban-planning inspector finds building contrary to the rules by an investor nobody
knows, orders a measure and posts the decision on the notice board. ZPU čl. 84 st. 2 counts the appeal period
from the day of the posting; under ZUP čl. 92 the decision is delivered only after fifteen days, and čl. 227 st. 2 counts the
period from then. The body deciding whether an appeal is in time counts from one day. Two legal orders; the cantonal norm
does not give way, and the ZUP gives way only to a special federal law. -/
theorem conflict : GenuineConflict fromPosting fromDelivery :=
  ⟨witness, collide_of witness rfl rfl rfl, unsettled⟩

/-- An appeal lodged on `day` is in time when the period of eight days (ZPU čl. 81 st. 3), whose first day is the one after
the day it runs from (ZUP čl. 98 st. 2), has not ended. -/
def inTime (c : Counting) (day : Nat) : Prop := day ≤ c.fromDay + 8

/-- What hangs on it: an appeal on the twelfth day after the posting is late on the cantonal count and in time on the
federal one. -/
theorem twelfth_day (c1 c2 : Counting) (h1 : c1.fromDay = 0) (h2 : c2.fromDay = witness.deemedDelivery) :
    ¬ inTime c1 12 ∧ inTime c2 12 := by
  have h2' : c2.fromDay = 15 := h2
  unfold inTime
  omega

/-- Control: where only the investor's residence is unknown, ZUP čl. 92 does not govern and nothing collides. -/
theorem apart_if_residence_unknown (d : Decision) (h : d.addressee = .residenceUnknown) :
    ¬ Collide fromPosting fromDelivery d := by
  intro ⟨_, hb, _⟩
  have hu : d.addressee = .unknown := hb.1.1
  rw [h] at hu
  exact Addressee.noConfusion hu

/-- The reading not taken: ZUP čl. 222 st. 2 leaves the start of the period, too, to the cantonal law. -/
def fromDelivery222 : Norm Decision Counting :=
  { fromDelivery with yields := fun src => src.jurisdiction = .canton "Hercegovačko-neretvanski" ∧ src.rank = .law }

/-- On that reading the cantonal law is applied and the collision is no defect. -/
theorem settled_if_222_covers_start : Settled fromPosting fromDelivery222 := by
  refine ⟨⟨.express, rfl, Or.inl ⟨rfl, rfl⟩⟩, ?_⟩
  have hne : ¬ SameOrder fromDelivery222 fromPosting := fun h => Jurisdiction.noConfusion h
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

end BihLaw.Findings.Bih0928
