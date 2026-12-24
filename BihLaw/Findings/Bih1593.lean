import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1593: from which day the appeal period against a posted decision runs for an unknown investor: from the posting (Srednjobosanski kanton, Zakon o prostornom uređenju, čl. 106 st. 2) and from the delivery deemed made 15 days later (FBiH Zakon o upravnom postupku čl. 227 st. 2, čl. 92)

Srednjobosanski kanton: Zakon o prostornom uređenju (ZPU; Službene novine Srednjobosanskog kantona 11/14, 1/25; 11/14,
issue of September 2014, in force on the eighth day after publication; the text in `corpus/` is not an official
consolidated text as it stands). Federation: Zakon o upravnom postupku (ZUP; Službene novine Federacije BiH 2/98, 48/99,
61/22, in the unofficial consolidation in `corpus/`). Formalized in MH-1143; a twin of BIH-0818, BIH-0851 and BIH-0928.

* ZPU čl. 106 st. 1: "Ako je investitor koji obavlja građenje protivno propisima nepoznat, ili ako je nepoznata boravišta,
  inspektor će odgovarajuće rješenje i zaključak o dopuštenju izvršenja oglasiti na oglasnoj ploči i staviti na građevinu
  koja se gradi."
* ZPU čl. 106 st. 2: "Obaveza izvršenja pismena iz stava (1) ovoga člana, kao i rok za žalbu počinje teći od dana njihova
  objavljivanja na oglasnoj ploči, odnosno na građevini koja se gradi."
* ZUP čl. 92: "Ako se radi o osobi ili više osoba koje organu nisu poznate ili koje se ne mogu odrediti, dostavljanje
  pismena će se izvršiti javnim priopćenjem na oglasnoj tabli organa koji je pismeno izdao. Smatra se da je dostavljanje
  pismena izvršeno poslije isteka 15 dana od dana isticanja priopćenja na oglasnoj tabli, ako organ koji je pismeno izdao
  ne odredi duži rok."
* ZUP čl. 227 st. 2: "Rok za žalbu za svaku osobu i za svaki organ kojima se rješenje dostavlja računa se od dana
  dostavljanja rješenja."

**Both govern.** ZUP čl. 1 st. 1 binds "organi uprave kantona, kao i gradske i općinske službe za upravu" when they decide
in administrative matters. No federal law takes the case out: the special rule of the federal Zakon o prostornom
planiranju i korištenju zemljišta (čl. 96 st. 2, the period from the posting) concerns the federal building inspector.

**The notice board.** ZPU čl. 106 does not say whose; the model takes the board of the body that issued the decision,
which ZUP čl. 92 names, so that one posting falls under both.

**Board "odnosno" building.** St. 1 orders both postings and st. 2 counts from the day of the posting on the board
"odnosno na građevini". The model keeps the two days apart and lets the period run from either, the reading most
favourable to compatibility: the norms still collide unless the notice was put on the building exactly on the day delivery
is deemed made (`collide_of`, `apart_if_building_posted_on_delivery_day`).

**The conduct** is the day from which the body examining the appeal counts the appeal period (ZUP čl. 231 st. 1–2: a late
appeal is rejected), as a day number. The length (eight days, ZPU čl. 103 st. 1) is not in dispute: ZUP čl. 227 st. 1 lets
a law set it. ZPU čl. 103 st. 1 counts it from the receipt of the decision in general; čl. 106 st. 2 is the special rule
of the same act for the unknown investor.

**Priority.** Two legal orders. ZPU čl. 102 st. 3 applies the regulations on administrative procedure "ako odredbama ovoga
zakona nije drugačije utvrđeno", so the ZPU keeps its own rule; a cantonal law cannot by its own words displace the ZUP,
so this is not encoded as a priority. The day the ZPU entered into force is not known (the masthead gives only the month),
so `enacted` is left out; between two legal orders it decides nothing. The ZUP gives way on a question of procedure only
to a special *federal* law (čl. 2: "samo izuzetno, posebnim federalnim zakonom"; čl. 3), written as `yields`; a canton may
add only rules "sukladna ovom zakonu" (čl. 1 st. 2). So nothing settles the pair (`unsettled_of_order_ne`). That the ZUP
is the norm to apply follows from its čl. 1 and 2; no constitutional clause is encoded (`outranks` unset).

**Reading not taken.** ZUP čl. 222 st. 2 leaves "pravo žalbe protiv prvostepenog rješenja kantonalnih organa uprave i
ustanova" made under cantonal laws to the cantonal law. If that covered the start of the period, the ZUP would give way
and the pair would be settled for the cantonal law (`settled_if_222_covers_start`). It is not read so: st. 3 and 4 say
what is left to the law, whether an appeal lies and which body decides it; and the period has its own article (čl. 227),
whose st. 1 reserves the length to a law and whose st. 2 reserves nothing. Also, st. 2 names cantonal bodies only, while
the witness is a decision of a municipal inspector (ZPU čl. 99 st. 1).

Left out: an investor who is known but whose residence is not (the ZUP then appoints a temporary representative, čl. 85
st. 2) is under the cantonal norm only; the time limit for carrying out the measure.
-/

namespace BihLaw.Findings.Bih1593

open BihLaw

/-- What the body knows of the addressee of the act. -/
inductive Addressee where
  /-- the investor is "nepoznat"; "osobi … koje organu nisu poznate" -/
  | unknown
  /-- the investor's residence ("boravište") is unknown -/
  | residenceUnknown
  | known
  deriving DecidableEq

/-- A written act of a first-instance administrative body in the canton, here a decision. -/
structure Decision where
  /-- made by an inspector on building contrary to the rules (ZPU čl. 106 st. 1) -/
  planningInspector : Bool
  addressee : Addressee
  /-- posted on the notice board of the body that issued it -/
  posted : Bool
  /-- put on the building under construction -/
  onBuilding : Bool
  /-- the day of the posting on the board -/
  boardDay : Nat
  /-- the day it was put on the building -/
  buildingDay : Nat
  /-- days beyond the fifteen, if the body set a longer term (ZUP čl. 92: "duži rok") -/
  extraDays : Nat

/-- How the appeal period is counted. -/
structure Counting where
  /-- the day from which the period runs, as a day number -/
  fromDay : Nat

/-- The day delivery is deemed made (ZUP čl. 92), as a day number. -/
def Decision.deemedDelivery (d : Decision) : Nat := d.boardDay + 15 + d.extraDays

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o prostornom uređenju",
    gazette := "Službene novine Srednjobosanskog kantona 11/14, 1/25", article }

def zupSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article }

/-- ZPU čl. 106 st. 2 with st. 1 (quoted above). Conditions encoded: an inspector's decision on building contrary to the rules, the investor or their residence unknown, the decision posted on the board and on the building.
Compliant: the period runs from the day of the posting on the board or on the building. -/
def fromPosting : Norm Decision Counting :=
  { source := cantonSrc "čl. 106 st. 2",
    scope := fun d => d.planningInspector = true ∧ (d.addressee = .unknown ∨ d.addressee = .residenceUnknown) ∧
      d.posted = true ∧ d.onBuilding = true,
    deontic := .duty fun d c => c.fromDay = d.boardDay ∨ c.fromDay = d.buildingDay }

/-- ZUP čl. 227 st. 2 with čl. 92 (quoted above). Conditions encoded: the addressee is unknown to the body and the
decision was posted on its notice board. Gives way to a special federal law (čl. 2). Compliant: the period runs from the day
delivery is deemed made, fifteen days or the longer term after the posting. -/
def fromDelivery : Norm Decision Counting :=
  { source := zupSrc "čl. 227 st. 2",
    scope := fun d => d.addressee = .unknown ∧ d.posted = true,
    yields := fun src => src.jurisdiction = .fbih ∧ src.rank = .law ∧ src.act ≠ "Zakon o upravnom postupku",
    deontic := .duty fun d c => c.fromDay = d.deemedDelivery }

/-- A municipal inspector's decision against an investor nobody knows, posted on the board and on the building on day 0, no longer term set. -/
def witness : Decision :=
  { planningInspector := true, addressee := .unknown, posted := true, onBuilding := true,
    boardDay := 0, buildingDay := 0, extraDays := 0 }

/-- The norms collide on every posted decision of an inspector against an unknown investor, whatever longer
term the body sets, unless the notice was put on the building exactly on the day delivery is deemed made. -/
theorem collide_of (d : Decision) (hi : d.planningInspector = true) (hu : d.addressee = .unknown)
    (hp : d.posted = true) (hb : d.onBuilding = true)
    (hne : d.buildingDay ≠ d.deemedDelivery) : Collide fromPosting fromDelivery d := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨hi, Or.inl hu, hp, hb⟩,
    Norm.applies_of_no_exceptions rfl ⟨hu, hp⟩, ?_⟩
  intro c ⟨h1, h2⟩
  have h2' : c.fromDay = d.deemedDelivery := h2
  have hd : d.deemedDelivery = d.boardDay + 15 + d.extraDays := rfl
  cases h1 with
  | inl h => omega
  | inr h => omega

theorem unsettled : ¬ Settled fromPosting fromDelivery ∧ ¬ Settled fromDelivery fromPosting :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => Jurisdiction.noConfusion h.1)

/-- The witness in words: a municipal inspector finds building contrary to the rules by an investor nobody knows, orders a
measure and posts the decision on the notice board and on the building the same day. ZPU čl. 106 st. 2 counts the appeal
period from the day of the posting; under ZUP čl. 92 the decision is delivered only after fifteen days, and čl. 227 st. 2
counts the period from then. The body examining whether an appeal is in time counts from one day. Two legal orders; the
cantonal norm does not give way, and the ZUP gives way only to a special federal law. -/
theorem conflict : GenuineConflict fromPosting fromDelivery :=
  ⟨witness, collide_of witness rfl rfl rfl rfl (by decide), unsettled⟩

/-- An appeal lodged on `day` is in time when the period of eight days (ZPU čl. 103 st. 1), whose first day is the one
after the day it runs from (ZUP čl. 98 st. 2), has not ended. -/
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

/-- Control: a notice put on the building on the very day delivery is deemed made lets one count honour both, on the reading
that the period may run from the posting on the building. -/
theorem apart_if_building_posted_on_delivery_day (d : Decision) (h : d.buildingDay = d.deemedDelivery) :
    ¬ Collide fromPosting fromDelivery d := by
  intro ⟨_, _, hc⟩
  exact hc ⟨d.deemedDelivery⟩ ⟨Or.inr h.symm, rfl⟩

/-- The reading not taken: ZUP čl. 222 st. 2 leaves the start of the period, too, to the cantonal law. -/
def fromDelivery222 : Norm Decision Counting :=
  { fromDelivery with yields := fun src => src.jurisdiction = .canton "Srednjobosanski" ∧ src.rank = .law }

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

end BihLaw.Findings.Bih1593
