import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1442, cross-check (MH-1349)

Second formalization, written without reading `BihLaw.Findings.Bih1442` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim in MH-1349 and the texts in
`corpus/canton-bosansko-podrinjski/zakon-o-drzavnoj-sluzbi-u-bosansko-podrinjskom-kantonu-gorazde/` (Službene novine
Bosansko-podrinjskog kantona Goražde 3/18, 6/20, 5/24) and `corpus/fbih/zakon-o-upravnom-postupku/` (Službene novine
Federacije BiH 2/98, 48/99, 61/22).

**The texts.**

* BPK čl. 43 st. 5: "Рјешење о унапређењу доноси руководилац органа државне службе, градоначелник, односно начелник,
  а примјерак рјешења доставља се Агенцији." St. 6: "Незадовољни државни службеник има право поднијети жалбу Одбору за
  жалбе у року од 15 дана од дана доношења рјешења о унапређењу."
* BPK čl. 28 st. 3 and 4: rights and duties from employment are decided by a rješenje; "За доношење и достављање
  рјешења из става (3) овог члана државном службенику примјењују се одговарајуће одредбе Закона о управном поступку."
  St. 5: the general appeal, "у року од 15 дана од дана пријема рјешења". Čl. 9 st. 1 to 3: who is no civil servant or
  is outside the law. Čl. 78: proceedings begun before the law end under the earlier one.
* ZUP čl. 1 st. 1: the law binds "organi uprave kantona, kao i gradske i općinske službe za upravu i drugi organi …
  kad u upravnim stvarima, neposredno primjenjujući propise, rješavaju o pravima, obavezama ili pravnim interesima
  građana". St. 2: "Nadležna tijela kantona mogu donositi dopunska pravila upravnog postupka, koja moraju biti
  sukladna ovom zakonu." Čl. 2: single questions of procedure may be regulated differently "samo izuzetno, posebnim
  federalnim zakonom".
* ZUP čl. 227 st. 1: "Žalba protiv rješenja se podnosi u roku od 15 dana, ako zakonom nije drugačije određeno." St. 2:
  "Rok za žalbu za svaku osobu i za svaki organ kojima se rješenje dostavlja računa se od dana dostavljanja rješenja."
* ZUP čl. 208 st. 5 and 6: after a completed instruction on remedies, or an action dismissed after a wrong one, the
  time runs from the delivery of the completed decision or of the court's decision (exceptions to čl. 227 st. 2).
* ZUP čl. 222 st. 2: "Pravo žalbe protiv prvostepenog rješenja kantonalnih organa uprave … uređuje se zakonom kantona":
  whether there is an appeal (st. 3) and who decides it (st. 4), not how the time for it is counted.

**The model.** The situation is an appeal against a first-instance decision; the conduct is the day from which the
appeals body counts the 15 days. Both laws give 15 days and neither the length nor the rules on the first and last day
of a time limit (ZUP čl. 98, 99) matter to the starting event, so the conduct is only that day.

**Readings.**

* A promotion decision is made in an administrative matter: the head of an authority applies the law directly to
  decide, by a rješenje, on the rights of persons, and the canton's own law sends the making and delivery of such
  decisions to the ZUP (čl. 28 st. 4). If it were not one, čl. 227 would not reach it of its own force.
* The appellant is a person to whom the decision is delivered. Čl. 43 st. 5 names only the Agency for a copy, but
  čl. 28 st. 4 presupposes delivery to the civil servant. For a person who is never served, čl. 227 st. 2 fixes no day.
* The clause 'ako zakonom nije drugačije određeno' stands in čl. 227 st. 1 and covers the length of the time, not
  st. 2. Even read into st. 2, it meets čl. 2, which leaves departures to a federal law. `settled_if_st2_yielded` shows
  what the other reading would give.
-/

namespace BihLaw.Findings.Bih1442CrossCheck

open BihLaw

/-- What the first-instance decision decides. -/
inductive Subject where
  /-- the promotion of a civil servant, čl. 43 of the cantonal law -/
  | promotion
  /-- any other right or duty of a person decided in an administrative matter -/
  | other
  deriving Repr, DecidableEq

/-- An appeal against a first-instance decision of an authority. Days are numbered. -/
structure Situation where
  subject : Subject
  /-- the appellant is a civil servant under the cantonal law (čl. 2, 10), not a person of čl. 9 -/
  civilServant : Bool
  /-- the appellant is dissatisfied with the decision ('незадовољни') -/
  dissatisfied : Bool
  /-- the proceedings began before the cantonal law entered into force (čl. 78) -/
  begunUnderEarlierLaw : Bool
  /-- the day the decision was made -/
  made : Nat
  /-- the day it was delivered to the appellant; `none` if it is not delivered to them -/
  delivered : Option Nat
  /-- ZUP čl. 208 st. 5: the decision was completed for a missing or incomplete instruction on remedies -/
  instructionCompleted : Bool
  /-- ZUP čl. 208 st. 6: wrongly told there is no appeal, the party sued and the action was dismissed -/
  actionDismissedAfterWrongInstruction : Bool

/-- The day from which the appeals body counts the time for the appeal. -/
structure Conduct where
  countedFrom : Nat

def bpkSrc (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
    act := "Закон о државној служби у Босанско-подрињском кантону Горажде",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 3/18, 6/20, 5/24", article }

def zupSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article }

/-- BPK čl. 43 st. 6: a dissatisfied civil servant's appeal against a promotion decision, 15 days "од дана доношења
рјешења о унапређењу". Not for proceedings begun under the earlier law (čl. 78). -/
def cantonalLaw : Norm Situation Conduct :=
  { source := bpkSrc "čl. 43 st. 6"
    enacted := 20180214
    scope := fun s => s.subject = .promotion ∧ s.civilServant = true ∧ s.dissatisfied = true
    exceptions := [{ source := bpkSrc "čl. 78", holds := fun s => s.begunUnderEarlierLaw = true }]
    deontic := .duty fun s c => c.countedFrom = s.made }

/-- ZUP čl. 227 st. 2 (with čl. 1 st. 1): for every person to whom the decision is delivered, the time for the appeal
is counted "od dana dostavljanja rješenja". Exceptions: čl. 208 st. 5 and 6. Every situation of the model is a
decision on a person's rights in an administrative matter. -/
def zup : Norm Situation Conduct :=
  { source := zupSrc "čl. 227 st. 2"
    scope := fun s => s.delivered.isSome = true
    exceptions := [{ source := zupSrc "čl. 208 st. 5", holds := fun s => s.instructionCompleted = true },
                   { source := zupSrc "čl. 208 st. 6",
                     holds := fun s => s.actionDismissedAfterWrongInstruction = true }]
    deontic := .duty fun s c => s.delivered = some c.countedFrom }

/-- A promotion decision made on day 1 and delivered to the dissatisfied civil servant on day 11. -/
def witness : Situation :=
  { subject := .promotion, civilServant := true, dissatisfied := true, begunUnderEarlierLaw := false,
    made := 1, delivered := some 11, instructionCompleted := false,
    actionDismissedAfterWrongInstruction := false }

theorem unsettled : ¬ Settled cantonalLaw zup ∧ ¬ Settled zup cantonalLaw :=
  unsettled_of_order_ne (fun h => by cases h) (fun h => h) (fun h => h)

theorem cantonal_applies : cantonalLaw.applies witness := by
  refine ⟨⟨rfl, rfl, rfl⟩, ?_⟩
  intro e he
  simp [cantonalLaw] at he
  subst he
  simp [witness]

theorem zup_applies : zup.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp [zup] at he
  rcases he with rfl | rfl <;> simp [witness]

/-- A civil servant who was not promoted receives the promotion decision ten days after it was made and appeals. Čl. 43
st. 6 of the cantonal law counts the 15 days from the day it was made, čl. 227 st. 2 of the ZUP from the day it was
delivered to them; no count starts on both. The laws are of different legal orders and neither gives way to the other
in its text, so the collision is genuine. -/
theorem conflict : GenuineConflict cantonalLaw zup := by
  refine ⟨witness, ⟨cantonal_applies, zup_applies, ?_⟩, unsettled⟩
  intro c ⟨h1, h2⟩
  simp [witness] at h1 h2
  omega

/-! ## What it changes, and controls -/

/-- An appeal filed on `day` is in time when 15 days are counted from `start` (that day not included). -/
def InTime (start day : Nat) : Prop := day ≤ start + 15

/-- In the witness an appeal on day 20 is late by the cantonal law and in time by the ZUP. -/
theorem appeal_lost : ¬ InTime 1 20 ∧ InTime 11 20 := by
  unfold InTime; omega

/-- A decision delivered on the day it was made: nothing collides. -/
theorem no_collision_same_day (s : Situation) (h : s.delivered = some s.made) :
    ¬ Collide cantonalLaw zup s :=
  fun hc => hc.2.2 ⟨s.made⟩ ⟨rfl, h⟩

/-- A civil servant to whom the decision is not delivered is outside čl. 227 st. 2. -/
theorem no_collision_not_delivered (s : Situation) (h : s.delivered = none) :
    ¬ Collide cantonalLaw zup s := by
  intro hc
  have := hc.2.1.1
  simp [zup, h] at this

/-- If the clause of čl. 227 st. 1 ('ako zakonom nije drugačije određeno') also covered st. 2 and any law, a cantonal
one too, the pair would be settled for the cantonal law. The text puts it in st. 1 only, and čl. 2 allows departures
only to a special federal law. -/
theorem settled_if_st2_yielded :
    Settled cantonalLaw { zup with yields := fun src => src.rank = .law } := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.1 (fun h => by cases h)
  | posterior => exact absurd hp.1 (fun h => by cases h)
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1
  | superior =>
    rcases hp.1 with ⟨h, _⟩ | ⟨h, _⟩ | h
    · cases h
    · cases h
    · exact h

end BihLaw.Findings.Bih1442CrossCheck
