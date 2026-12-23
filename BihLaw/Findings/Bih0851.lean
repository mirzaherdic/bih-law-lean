import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0851: from which day the appeal period against a posted decision runs for an unknown investor: from the posting (KS Zakon o prostornom uređenju čl. 157 st. 1–2) and from the delivery deemed made 15 days later (FBiH Zakon o upravnom postupku čl. 227 st. 2, čl. 92)

Kanton Sarajevo: Zakon o prostornom uređenju Kantona Sarajevo (ZPU; Službene novine Kantona Sarajevo 24/17, 1/18, not an
official consolidated text). Federation: Zakon o upravnom postupku (ZUP; Službene novine Federacije BiH 2/98, 48/99, 61/22,
in the unofficial consolidation in `corpus/`). Formalized in MH-821; the twin of BIH-0818 (Županija Zapadnohercegovačka).

* ZPU čl. 157 st. 1: "Ako inspektor utvrdi da se građenje vrši suprotno planskom dokumentu, protivno odredbama ovog zakona,
  pri čemu je investitor nepoznat ili je nepoznato njegovo boravište, može donijeti rješenje i bez saslušanja investitora.
  Inspektor će odgovarajuće rješenje i zaključak o dozvoli izvršenja oglasiti na oglasnoj ploči nadležne inspekcije, a isto
  postaviti na građevini koja se gradi ili objektu kontrole."
* ZPU čl. 157 st. 2: "Rok izvršenja mjera sadržanih u aktima iz stava (1) ovog člana kao i rok za žalbu počinje teći od dana
  njihovog objavljivanja na oglasnoj ploči organa u kojem je organizovana inspekcija."
* ZUP čl. 92: "Ako se radi o osobi ili više osoba koje organu nisu poznate ili koje se ne mogu odrediti, dostavljanje pismena
  će se izvršiti javnim priopćenjem na oglasnoj tabli organa koji je pismeno izdao. Smatra se da je dostavljanje pismena
  izvršeno poslije isteka 15 dana od dana isticanja priopćenja na oglasnoj tabli, ako organ koji je pismeno izdao ne odredi
  duži rok."
* ZUP čl. 227 st. 2: "Rok za žalbu za svaku osobu i za svaki organ kojima se rješenje dostavlja računa se od dana
  dostavljanja rješenja."

**Both govern.** ZUP čl. 1 st. 1 binds "organi uprave kantona, kao i gradske i općinske službe za upravu" in every
administrative matter, and ZPU čl. 176 itself sends the making of administrative acts to the regulations on administrative
procedure "ukoliko ovim zakonom nije drugačije utvrđeno". No federal law takes the case out: the special rule of the federal
Zakon o prostornom planiranju i korištenju zemljišta (čl. 96 st. 2, the period from the posting) concerns the federal
building inspector.

**The conduct** is the day from which the body deciding on the appeal counts the appeal period (ZUP čl. 231 st. 2: a late
appeal is rejected), in days after the posting. The length of the period is not in dispute: the ZPU sets none (čl. 158 names
only the body that decides, the Ministry), so the 15 days of ZUP čl. 227 st. 1 run on either count.

**Priority.** Two legal orders. ZPU has no clause giving way to the ZUP where it regulates the point itself; čl. 176 points
the other way, and a cantonal law cannot by its own words displace the ZUP, so it is not encoded as a priority. The ZUP gives
way on a question of procedure only to a special *federal* law (čl. 2: "samo izuzetno, posebnim federalnim zakonom"; čl. 3),
written as `yields`; a canton may add only rules "sukladna ovom zakonu" (čl. 1 st. 2). So nothing settles the pair
(`unsettled_of_order_ne`). That the ZUP is the norm to apply follows from its čl. 1 and 2; no constitutional clause is encoded
(`outranks` unset).

**Reading not taken.** ZUP čl. 222 st. 2 leaves "pravo žalbe protiv prvostepenog rješenja kantonalnih organa uprave i
ustanova" to the cantonal law. If that covered the start of the period, the ZUP would give way and the pair would be settled
for the cantonal law (`settled_if_222_covers_start`). It is not read so: st. 3 and 4 say what is left to the law, whether an
appeal lies and which body decides it; the period has its own article (čl. 227), whose st. 1 reserves the length to a law and
whose st. 2 reserves nothing; and st. 2 names cantonal bodies only, while the witness is a decision of a municipal inspector.

Left out: an investor who is known but whose residence is not (ZPU čl. 157 st. 1; the ZUP then appoints a temporary
representative, čl. 85 st. 2) is under the cantonal norm only; the time limit for carrying out the measure.
-/

namespace BihLaw.Findings.Bih0851

open BihLaw

/-- What the body knows of the addressee of the decision. -/
inductive Addressee where
  /-- "investitor nepoznat"; "osobi … koje organu nisu poznate" -/
  | unknown
  /-- "nepoznato njegovo boravište" -/
  | residenceUnknown
  | known
  deriving DecidableEq

/-- A first-instance decision of an administrative body in the canton. -/
structure Decision where
  /-- an urban-planning and building inspector's decision on building contrary to the plan and the ZPU (čl. 157 st. 1) -/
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
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o prostornom uređenju Kantona Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 24/17, 1/18", article }

def zupSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article }

/-- ZPU čl. 157 st. 2 with st. 1 (quoted above). Conditions encoded: a planning inspector's decision on building contrary to
the plan, the investor or their residence unknown, the decision posted. Compliant: the period runs from the posting. -/
def fromPosting : Norm Decision Counting :=
  { source := cantonSrc "čl. 157 st. 2",
    enacted := 20170630,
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

/-- The witness in words: a municipal urban-planning and building inspector finds building contrary to the plan by an investor nobody
knows, orders a measure and posts the decision on the inspection's notice board. ZPU čl. 157 st. 2 counts the appeal period
from the day of the posting; under ZUP čl. 92 the decision is delivered only after fifteen days, and čl. 227 st. 2 counts the
period from then. The body deciding whether an appeal is in time counts from one day. Two legal orders; the cantonal norm
does not give way, and the ZUP gives way only to a special federal law. -/
theorem conflict : GenuineConflict fromPosting fromDelivery :=
  ⟨witness, collide_of witness rfl rfl rfl, unsettled⟩

/-- An appeal lodged on `day` is in time when the period of fifteen days (ZUP čl. 227 st. 1; the ZPU sets no other), whose
first day is the one after the day it runs from (ZUP čl. 98 st. 2), has not ended. -/
def inTime (c : Counting) (day : Nat) : Prop := day ≤ c.fromDay + 15

/-- What hangs on it: an appeal on the twentieth day after the posting is late on the cantonal count and in time on the
federal one. -/
theorem twentieth_day (c1 c2 : Counting) (h1 : c1.fromDay = 0) (h2 : c2.fromDay = witness.deemedDelivery) :
    ¬ inTime c1 20 ∧ inTime c2 20 := by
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
  { fromDelivery with yields := fun src => src.jurisdiction = .canton "Sarajevo" ∧ src.rank = .law }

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

end BihLaw.Findings.Bih0851
