import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1592: from which day the appeal period against a posted decision runs for an unknown investor: from the posting (Županija Posavska, Zakon o prostornom uređenju i građenju Županije Posavske, čl. 173 st. 3) and from the delivery deemed made 15 days later (FBiH Zakon o upravnom postupku čl. 227 st. 2, čl. 92)

Županija Posavska: Zakon o prostornom uređenju i građenju Županije Posavske (ZPU; Narodne novine Županije Posavske 6/16,
10/19, 9/24; 6/16, in force 26. 7. 2016; the text in `corpus/` is not an official consolidated text as it stands).
Federation: Zakon o upravnom postupku (ZUP; Službene novine Federacije BiH 2/98, 48/99, 61/22, in the unofficial
consolidation in `corpus/`). Formalized in MH-1143; a twin of BIH-0818, BIH-0851 and BIH-0928.

* ZPU čl. 173 st. 1: "Ako inspektor utvrdi da se građenje vrši suprotno donesenom planskom dokumentu, protivno odredbama
  Zakona, pri čemu je investitor nepoznat ili je nepoznato njegovo boravište, inspektor može radi saslušanja investitora
  ostaviti pismeni poziv za saslušanje na građevini koja se gradi."
* ZPU čl. 173 st. 2: "Ukoliko se investitor ne odazove na pismeni poziv, inspektor može donijeti rješenje i bez saslušanja
  investitora. Inspektor će odgovarajuće rješenje i zaključak o dozvoli izvršenja oglasiti na oglasnoj ploči nadležnog
  inspekcijskog organa, a isto postaviti i na građevinu koja se gradi."
* ZPU čl. 173 st. 3: "Rok izvršenja mjera sadržanih u aktima iz stavka (1) kao i rok za žalbu počinje teći od dana
  njihovog objavljivanja na oglasnoj ploči nadležnog inspekcijskog organa."
* ZUP čl. 92: "Ako se radi o osobi ili više osoba koje organu nisu poznate ili koje se ne mogu odrediti, dostavljanje
  pismena će se izvršiti javnim priopćenjem na oglasnoj tabli organa koji je pismeno izdao. Smatra se da je dostavljanje
  pismena izvršeno poslije isteka 15 dana od dana isticanja priopćenja na oglasnoj tabli, ako organ koji je pismeno izdao
  ne odredi duži rok."
* ZUP čl. 227 st. 2: "Rok za žalbu za svaku osobu i za svaki organ kojima se rješenje dostavlja računa se od dana
  dostavljanja rješenja."

**Both govern.** ZUP čl. 1 st. 1 binds "organi uprave kantona, kao i gradske i općinske službe za upravu" when they decide
in administrative matters. No federal law takes the case out: the special rule of the federal Zakon o prostornom
planiranju i korištenju zemljišta (čl. 96 st. 2, the period from the posting) concerns the federal building inspector.

**The notice board.** The ZPU speaks of the board of the competent inspection; the model takes it to be the board of the
body that issued the decision, which ZUP čl. 92 names, so that one posting falls under both.

**The reference in čl. 173 st. 3.** It speaks of the acts of st. 1, but st. 1 holds only the summons to a hearing; the
decision and the conclusion permitting execution are in st. 2. A summons orders no measure and carries no appeal, so on
the literal reading the clause would have no object. It is read as a slip for st. 2, whose acts are the ones published on
the inspection's notice board. On the literal reading the two norms never meet (`apart_on_literal_reading`). The decision
of st. 2 is made when the investor has not answered the summons, which is a condition of the scope.

**The conduct** is the day from which the body examining the appeal counts the appeal period (ZUP čl. 231 st. 1–2: a late
appeal is rejected), in days after the posting. The length is not in dispute: fifteen days under ZPU čl. 175 st. 2 and
under ZUP čl. 227 st. 1. ZPU čl. 175 st. 2 counts it from the receipt of the decision in general; čl. 173 st. 3 is the
special rule of the same act for the unknown investor.

**Priority.** Two legal orders. ZPU čl. 175 st. 1 applies the ZUP "ako odredbama ovog Zakona nije drugačije utvrđeno", so
the ZPU keeps its own rule; a cantonal law cannot by its own words displace the ZUP, so this is not encoded as a priority.
The ZUP gives way on a question of procedure only to a special *federal* law (čl. 2: "samo izuzetno, posebnim federalnim
zakonom"; čl. 3), written as `yields`; a canton may add only rules "sukladna ovom zakonu" (čl. 1 st. 2). So nothing
settles the pair (`unsettled_of_order_ne`). That the ZUP is the norm to apply follows from its čl. 1 and 2; no
constitutional clause is encoded (`outranks` unset).

**Reading not taken.** ZUP čl. 222 st. 2 leaves "pravo žalbe protiv prvostepenog rješenja kantonalnih organa uprave i
ustanova" made under cantonal laws to the cantonal law. If that covered the start of the period, the ZUP would give way
and the pair would be settled for the cantonal law (`settled_if_222_covers_start`). It is not read so: st. 3 and 4 say
what is left to the law, whether an appeal lies and which body decides it; and the period has its own article (čl. 227),
whose st. 1 reserves the length to a law and whose st. 2 reserves nothing. Also, st. 2 names cantonal bodies only, while
the witness is a decision of a municipal inspector (ZPU čl. 158 st. 2).

Left out: an investor who is known but whose residence is not (the ZUP then appoints a temporary representative, čl. 85
st. 2) is under the cantonal norm only; the time limit for carrying out the measure.
-/

namespace BihLaw.Findings.Bih1592

open BihLaw

/-- What the body knows of the addressee of the act. -/
inductive Addressee where
  /-- the investor is "nepoznat"; "osobi … koje organu nisu poznate" -/
  | unknown
  /-- the investor's residence ("boravište") is unknown -/
  | residenceUnknown
  | known
  deriving DecidableEq

/-- The acts of ZPU čl. 173. -/
inductive ActKind where
  /-- st. 1: "pismeni poziv za saslušanje" -/
  | summons
  /-- st. 2: "odgovarajuće rješenje" -/
  | decision
  deriving DecidableEq

/-- A written act of a first-instance administrative body in the canton, a summons or a decision. -/
structure Decision where
  kind : ActKind
  /-- made by an inspector on building contrary to the rules (ZPU čl. 173 st. 1) -/
  planningInspector : Bool
  addressee : Addressee
  /-- the investor did not answer the summons left on the building (st. 2) -/
  summonsUnanswered : Bool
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
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o prostornom uređenju i građenju Županije Posavske",
    gazette := "Narodne novine Županije Posavske 6/16, 10/19, 9/24", article }

def zupSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article }

/-- ZPU čl. 173 st. 3 with st. 1–2 (quoted above; its reference to st. 1 read as st. 2). Conditions encoded: an inspector's decision on building contrary to the rules, the investor or their residence unknown, the summons unanswered, the decision posted.
Compliant: the period runs from the posting. -/
def fromPosting : Norm Decision Counting :=
  { source := cantonSrc "čl. 173 st. 3",
    enacted := 20160726,
    scope := fun d => d.kind = .decision ∧ d.planningInspector = true ∧ (d.addressee = .unknown ∨ d.addressee = .residenceUnknown) ∧
      d.summonsUnanswered = true ∧ d.posted = true,
    deontic := .duty fun _ c => c.fromDay = 0 }

/-- ZUP čl. 227 st. 2 with čl. 92 (quoted above). Conditions encoded: a decision ('rješenje'), the addressee is unknown to the body and the
decision was posted on its notice board. Gives way to a special federal law (čl. 2). Compliant: the period runs from the day
delivery is deemed made, fifteen days or the longer term after the posting. -/
def fromDelivery : Norm Decision Counting :=
  { source := zupSrc "čl. 227 st. 2",
    scope := fun d => d.kind = .decision ∧ d.addressee = .unknown ∧ d.posted = true,
    yields := fun src => src.jurisdiction = .fbih ∧ src.rank = .law ∧ src.act ≠ "Zakon o upravnom postupku",
    deontic := .duty fun d c => c.fromDay = d.deemedDelivery }

/-- A municipal inspector's decision against an investor nobody knows, posted, no longer term set. -/
def witness : Decision :=
  { kind := .decision, planningInspector := true, addressee := .unknown, summonsUnanswered := true, posted := true, extraDays := 0 }

/-- The norms collide on every posted decision of an inspector against an unknown investor who left the summons unanswered, whatever longer
term the body sets. -/
theorem collide_of (d : Decision) (hk : d.kind = .decision) (hi : d.planningInspector = true) (hu : d.addressee = .unknown) (hs : d.summonsUnanswered = true)
    (hp : d.posted = true) : Collide fromPosting fromDelivery d := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨hk, hi, Or.inl hu, hs, hp⟩,
    Norm.applies_of_no_exceptions rfl ⟨hk, hu, hp⟩, ?_⟩
  intro c ⟨h1, h2⟩
  have h1' : c.fromDay = 0 := h1
  have h2' : c.fromDay = 15 + d.extraDays := h2
  omega

theorem unsettled : ¬ Settled fromPosting fromDelivery ∧ ¬ Settled fromDelivery fromPosting :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => Jurisdiction.noConfusion h.1)

/-- The witness in words: a municipal inspector finds building contrary to the rules by an investor nobody knows, leaves a
summons that nobody answers, orders a measure and posts the decision on the notice board. ZPU čl. 173 st. 3 counts the
appeal period from the day of the posting; under ZUP čl. 92 the decision is delivered only after fifteen days, and čl. 227
st. 2 counts the period from then. The body examining whether an appeal is in time counts from one day. Two legal orders;
the cantonal norm does not give way, and the ZUP gives way only to a special federal law. -/
theorem conflict : GenuineConflict fromPosting fromDelivery :=
  ⟨witness, collide_of witness rfl rfl rfl rfl rfl, unsettled⟩

/-- An appeal lodged on `day` is in time when the period of fifteen days (ZPU čl. 175 st. 2), whose first day is the one
after the day it runs from (ZUP čl. 98 st. 2), has not ended. -/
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
  have hu : d.addressee = .unknown := hb.1.2.1
  rw [h] at hu
  exact Addressee.noConfusion hu

/-- ZPU čl. 173 st. 3 read literally: the acts of st. 1, the summons to a hearing. -/
def fromPostingLiteral : Norm Decision Counting :=
  { fromPosting with
    scope := fun d => d.kind = .summons ∧ d.planningInspector = true ∧
      (d.addressee = .unknown ∨ d.addressee = .residenceUnknown) ∧ d.posted = true }

/-- The reading not taken: the clause then says nothing on a decision, and the two norms never meet. -/
theorem apart_on_literal_reading (d : Decision) : ¬ Collide fromPostingLiteral fromDelivery d := by
  intro ⟨ha, hb, _⟩
  have h1 : d.kind = .summons := ha.1.1
  have h2 : d.kind = .decision := hb.1.1
  rw [h1] at h2
  exact ActKind.noConfusion h2

/-- The reading not taken: ZUP čl. 222 st. 2 leaves the start of the period, too, to the cantonal law. -/
def fromDelivery222 : Norm Decision Counting :=
  { fromDelivery with yields := fun src => src.jurisdiction = .canton "Posavski" ∧ src.rank = .law }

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

end BihLaw.Findings.Bih1592
