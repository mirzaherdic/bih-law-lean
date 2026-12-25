import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1823: majority for decrees with the force of law of the Government of Hercegovačko-neretvanski kanton: two thirds with majorities of the Croat, Bosniak and Serb members (Ustav HNK čl. 52 st. 4) vs a simple majority of those present and voting for all decisions (Ustav Federacije BiH čl. V.9 tač. f)

Formalized in MH-1330.

Ustav Hercegovačko-neretvanskog kantona, čl. 52:
* st. 1: 'Vlada je ovlaštena donositi uredbe sa zakonskom snagom u vanrednim okolnostima kad Skupština nije u stanju djelovati.'
* st. 4: 'Uredbe iz stava 1. ovog člana Vlada donosi dvotrećinskom većinom uključujući većinu glasova članova Vlade iz reda hrvatskoga
  naroda i većinu glasova članova Vlade iz reda bošnjačkoga naroda i većinu glasova članova Vlade iz reda srpskog naroda.'

Ustav Federacije Bosne i Hercegovine, čl. V.9 tač. f: 'sve odluke vlade donose se prostom većinom glasova prisutnih koji glasaju.'

The canton's Zakon o Vladi repeats the federal rule (čl. 12 st. 3) and sends decrees with the force of law to the canton's Constitution (čl. 16
st. 2: 'u skladu sa Ustavom Kantona'), so inside the canton nothing collides and the law is no norm of the pair.

Text of the cantonal Constitution: the Assembly's retyped copy with its amendments applied in the corpus, not the gazette. St. 4 has its words
from the amendments of 2. 8. 2021, whose gazette issue is not confirmed. They followed the judgment of the Constitutional Court of the
Federation U-48/17 (56/18), which found the earlier st. 4 contrary to the federal Constitution because it left out the Serb members. The Court kept to the
request before it, and čl. V.9 is not discussed: the judgment neither upholds nor strikes down a majority of two thirds.

Modelling choices.
* Situation: a vote of the Government on one decree with the force of law. Conduct: whether the decree is treated as adopted.
* **'Sve odluke vlade' takes in these decrees.** 'Sve' leaves none out; the article lists what the Government does and says how it decides
  ('donose se'); čl. V.9 has no other rule for a decree. U-48/17 itself calls the subject of čl. 52 'donošenje odluka Vlade u vanrednim
  okolnostima'. Read as naming only the acts called 'odluka', as the Zakon o Vladi čl. 16 st. 1 does beside 'uredbe', nothing collides
  (`no_collision_if_not_decisions`).
* **Each text fixes the majority**: the act is adopted when it is reached and not otherwise. If the federal rule were only a least
  majority, the canton could ask for more (`no_collision_if_least`).
* 'Dvotrećinska većina' does not say of what: of all members or of the votes cast (`Base`). The conflict is proved for both.
* 'U vanrednim okolnostima kad Skupština nije u stanju djelovati' is an open term: the theorems hold if it is determined so.
* A majority of the members of one people is more than half of them; a people with no member is not modelled as a bar (the
  condition is asked only where it has members).
* Two legal orders, neither text yields (`unsettled_of_order_ne`); čl. V.4 ('Ustavi kantona moraju biti u skladu sa ovim ustavom') is `outranks`.
-/

namespace BihLaw.Findings.Bih1823

/-- The members of the Government of one group, and their votes. -/
structure Votes where
  members : Nat
  yes : Nat
  no : Nat
  deriving Repr, DecidableEq

/-- A vote of the Government on a decree with the force of law (čl. 52 st. 1). -/
structure Vote where
  croats : Votes
  bosniaks : Votes
  serbs : Votes
  others : Votes
  deriving Repr, DecidableEq

def Vote.members (v : Vote) : Nat :=
  v.croats.members + v.bosniaks.members + v.serbs.members + v.others.members

def Vote.yes (v : Vote) : Nat := v.croats.yes + v.bosniaks.yes + v.serbs.yes + v.others.yes

def Vote.no (v : Vote) : Nat := v.croats.no + v.bosniaks.no + v.serbs.no + v.others.no

/-- What the two thirds are taken of. -/
inductive Base where
  | allMembers
  | votesCast
  deriving Repr, DecidableEq

def Vote.base (v : Vote) : Base → Nat
  | .allMembers => v.members
  | .votesCast => v.yes + v.no

/-- A provision of the canton's Constitution. -/
def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .constitution,
    act := "Ustav Hercegovačko-neretvanskog kantona",
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 2/98, 3/98, 4/00, 7/04",
    article }

/-- A provision of the Constitution of the Federation. -/
def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution,
    act := "Ustav Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08",
    article }

/-- Čl. 52 st. 1: when the Government may adopt such a decree at all. -/
def emergency : OpenTerm Vote :=
  { term := "u vanrednim okolnostima kad Skupština nije u stanju djelovati"
    source := cantonal "čl. 52 st. 1"
    decidedBy := "the Government that adopts the decree, under review by the Constitutional Court of the Federation"
    why := "the Constitution does not say which circumstances are extraordinary or when the Assembly is unable to act" }

/-- More than half of the group's members voted for; nothing is asked of a group without members. -/
def Votes.Majority (g : Votes) : Prop := g.members = 0 ∨ g.members < 2 * g.yes

/-- Čl. 52 st. 4: two thirds, with the majorities of the three peoples' members. -/
def Qualified (b : Base) (v : Vote) : Prop :=
  2 * v.base b ≤ 3 * v.yes ∧ v.croats.Majority ∧ v.bosniaks.Majority ∧ v.serbs.Majority

/-- Ustav HNK čl. 52 st. 4 with st. 1 (quoted above). Condition encoded: a decree under st. 1 (open term). Compliant: the decree is
treated as adopted exactly when the qualified majority is reached. -/
def qualifiedMajority (b : Base) : Norm Vote Bool :=
  { source := cantonal "čl. 52 st. 4"
    scope := fun v => emergency.Holds v
    deontic := .duty fun v adopted => adopted = true ↔ Qualified b v }

/-- Ustav FBiH čl. V.9 tač. f (quoted above). Conditions encoded: none, 'sve odluke vlade'. Compliant: the act is treated as adopted
exactly when more of those present and voting are for than against. -/
def simpleMajority : Norm Vote Bool :=
  { source := federal "čl. V.9 tač. f"
    scope := fun _ => True
    outranks := fun src => (∃ n, src.jurisdiction = .canton n) ∧ src.rank = .constitution
    deontic := .duty fun v adopted => adopted = true ↔ v.no < v.yes }

/-- They collide on every decree with a simple majority and not the qualified one. -/
theorem collide_between (b : Base) (v : Vote) (he : emergency.Holds v) (hs : v.no < v.yes) (hq : ¬ Qualified b v) :
    Collide (qualifiedMajority b) simpleMajority v :=
  ⟨Norm.applies_of_no_exceptions rfl he, Norm.applies_of_no_exceptions rfl trivial,
    fun _ ⟨hc, hf⟩ => hq (hc.1 (hf.2 hs))⟩

theorem unsettled (b : Base) :
    ¬ Settled (qualifiedMajority b) simpleMajority ∧ ¬ Settled simpleMajority (qualifiedMajority b) :=
  unsettled_of_order_ne (by cases b <;> decide) (fun h => h) (fun h => h)

/-- Witness: all twelve members (Zakon o Vladi čl. 6 st. 1: a president and eleven ministers) vote, seven for and five against. Most members of
each people are for; the national composition is illustrative. -/
def witness : Vote :=
  { croats := ⟨4, 3, 1⟩, bosniaks := ⟨5, 3, 2⟩, serbs := ⟨1, 1, 0⟩, others := ⟨2, 0, 2⟩ }

/-- Seven of twelve are a simple majority, so the decree is adopted under čl. V.9 tač. f; they are not two thirds, so it is not adopted
under čl. 52 st. 4. The Government cannot treat it as both. -/
theorem conflict (h : Determined [emergency] witness) (b : Base) : GenuineConflict (qualifiedMajority b) simpleMajority :=
  ⟨witness, collide_between b witness (h _ (List.mem_singleton.2 rfl)) (by decide)
    (fun hq => absurd hq.1 (by cases b <;> decide)), unsettled b⟩

/-- Ten of twelve for, but the only Serb member against. -/
def vetoWitness : Vote :=
  { croats := ⟨5, 5, 0⟩, bosniaks := ⟨5, 5, 0⟩, serbs := ⟨1, 0, 1⟩, others := ⟨1, 0, 1⟩ }

/-- The majorities of the peoples alone also collide with the simple majority. -/
theorem conflict_peoples (h : Determined [emergency] vetoWitness) (b : Base) :
    GenuineConflictAt (qualifiedMajority b) simpleMajority vetoWitness :=
  ⟨collide_between b vetoWitness (h _ (List.mem_singleton.2 rfl)) (by decide)
    (fun hq => absurd hq.2.2.2 (by unfold Votes.Majority; decide)), unsettled b⟩

/-- Čl. V.9 tač. f read as a least majority: nothing is adopted without it. -/
def leastMajority : Norm Vote Bool :=
  { simpleMajority with deontic := .duty fun v adopted => adopted = true → v.no < v.yes }

/-- Control: on that reading refusing the decree meets both whenever the qualified majority is missing. -/
theorem no_collision_if_least (b : Base) (v : Vote) (hq : ¬ Qualified b v) :
    ¬ Collide (qualifiedMajority b) leastMajority v :=
  fun ⟨_, _, hc⟩ => hc false ⟨⟨fun h => Bool.noConfusion h, fun h => absurd h hq⟩, fun h => Bool.noConfusion h⟩

/-- Čl. V.9 tač. f read as naming only the acts called 'odluka', never a decree with the force of law. -/
def onlyActsCalledDecision : Norm Vote Bool :=
  { simpleMajority with scope := fun _ => False }

/-- Control: on that reading the federal rule reaches no such decree. -/
theorem no_collision_if_not_decisions (b : Base) (v : Vote) : ¬ Collide (qualifiedMajority b) onlyActsCalledDecision v :=
  fun ⟨_, hf, _⟩ => hf.1

end BihLaw.Findings.Bih1823
