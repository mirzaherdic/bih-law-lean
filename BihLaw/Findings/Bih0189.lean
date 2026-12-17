import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0189 (rejected): compensation for a lower wage after redeployment, exactly the wage difference (FBiH ZPIO čl. 57 st. 3) vs never less than the lowest wage of the general collective agreement (čl. 56 st. 3)

Zakon o penzijskom i invalidskom osiguranju (FBiH; Službene novine Federacije BiH 13/18, 90/21, 19/22, 47/24, 19/25,
6/26; not an official consolidated text, the corpus's consolidation). Čl. 55, 56 and 57 are the 13/18 text; no amending
law changed them. Formalized in MH-460.

The norms. Čl. 55 names three compensations, each a 'naknada plaće': while waiting (tač. a), during retraining (tač.
b) and 'naknadu plaće zbog manje plaće na drugom radnom mjestu' (tač. c, where the changed working capacity came from
an injury at work or an occupational disease). Čl. 56 is headed '(Osnovica za određivanje naknade plaće i
valorizacija plaće)': st. 1 fixes the base ('Osnovica za određivanje naknade plaće (u daljnjem tekstu: osnovica
naknade) je prosječna neto plaća koju je osiguranik ostvario u godini koja prethodi godini nastanka invalidnosti,
valorizacijom dovedena na nivo plaća …'), st. 2 the valorisation, and st. 3 says 'Naknada plaće ne može biti manja od
najniže plaće utvrđene Općim kolektivnim ugovorom za teritorij Federacije BiH.' Čl. 57 st. 3: 'Naknada zbog manje plaće
pripada od dana rasporeda na drugo radno mjesto i isplaćuje se u visini razlike između osnovice naknade i neto plaće
osiguranika na drugom radnom mjestu.'

Why the candidate is rejected, on two independent grounds.
* Read literally and apart, čl. 56 st. 3 floors every compensation at the lowest wage and čl. 57 st. 3 fixes the
  lower-wage compensation at the difference; where the difference is below the lowest wage they collide
  (`literal_collides`). But čl. 57 st. 3 governs one of the three compensations, all of which čl. 56 st. 3 governs:
  its conditions are strictly narrower, the two are provisions of one act, and neither has a clause on priority.
  *Lex specialis* settles the collision for čl. 57 st. 3 (`settled`).
* The heading of čl. 56, part of the enacted text, says what the article is about: the base of the compensation. Read
  in that article, st. 3 is a floor on the base: the base of st. 1 is raised to the lowest wage where it falls below
  it. Then the waiting and retraining compensations, paid 'u visini osnovice naknade' (čl. 57 st. 1, 2), never fall
  below the lowest wage, and the lower-wage compensation is the difference between the (floored) base and the new net
  wage, so wage and compensation together never fall below the lowest wage either. On that reading the two provisions
  collide in no situation (`compatible`). The same reading of a heading decided BIH-0187 (MH-454).

Why specialis does not empty čl. 56 st. 3 here. A literal floor over every computed amount would be overridden by
čl. 57 st. 1 and 2 as well (each fixes its compensation 'u visini osnovice naknade', each strictly narrower), which
would leave st. 3 no case; that is the doubt the candidate raised. On the heading's reading st. 3 is not a rule on the
amount at all but on the base, and it keeps its whole content. The candidate's literal collision thus rests on a
reading that both a priority rule and the article's own heading exclude.

Modelling choices.
* Situation: an insured person with changed working capacity who receives one of the compensations of čl. 55 for a
  month: which one, the base computed under čl. 56 st. 1 and 2, the lowest wage of the general collective agreement
  (set outside this act) and, for the lower-wage compensation, the net wage on the new post. Amounts in fening.
* Conduct: the base the payer uses and the amount it pays.
-/

namespace BihLaw.Findings.Bih0189

/-- The compensations of čl. 55. -/
inductive Kind where
  /-- tač. a: 'naknada zbog čekanja'. -/
  | waiting
  /-- tač. b: 'naknada za vrijeme prekvalifikacije ili dokvalifikacije'. -/
  | retraining
  /-- tač. c: 'naknada zbog manje plaće' (only where the changed capacity came from an injury at work or an
  occupational disease; the type holds only such cases for this kind). -/
  | lowerWage
  deriving Repr, DecidableEq

/-- A month of compensation for an insured person with changed working capacity. -/
structure Month where
  kind : Kind
  /-- The base computed under čl. 56 st. 1 and 2 (previous year's average net wage, valorised), in fening. -/
  computedBase : Nat
  /-- The lowest wage fixed by the general collective agreement for the Federation, in fening. -/
  lowestWage : Nat
  /-- The insured person's net wage on the post he was redeployed to (čl. 57 st. 3), in fening. -/
  newNetWage : Nat
  deriving Repr

/-- What the payer does for the month. -/
structure Payment where
  /-- The base ('osnovica naknade') used. -/
  base : Nat
  /-- The compensation paid. -/
  amount : Nat
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o penzijskom i invalidskom osiguranju",
    gazette := "Službene novine Federacije BiH 13/18, 90/21, 19/22, 47/24, 19/25, 6/26",
    article }

/-! ## The literal reading -/

/-- čl. 56 st. 3 read as a floor on every amount: "Naknada plaće ne može biti manja od najniže plaće utvrđene Općim
kolektivnim ugovorom za teritorij Federacije BiH."

Conditions encoded: a compensation of čl. 55 (every `Month` is one; čl. 55 calls all three 'naknada plaće').
Compliant: the amount is at least the lowest wage. -/
def floorLiteral : Norm Month Payment :=
  { source := src "čl. 56 st. 3"
    enacted := 20180301
    scope := fun _ => True
    deontic := .duty fun m p => m.lowestWage ≤ p.amount }

/-- čl. 57 st. 3: "Naknada zbog manje plaće pripada od dana rasporeda na drugo radno mjesto i isplaćuje se u visini
razlike između osnovice naknade i neto plaće osiguranika na drugom radnom mjestu."

Conditions encoded: the lower-wage compensation (čl. 55 tač. c). Compliant (literal reading, base as computed under
čl. 56 st. 1 and 2): the amount is the computed base less the new net wage. -/
def differenceLiteral : Norm Month Payment :=
  { source := src "čl. 57 st. 3"
    enacted := 20180301
    scope := fun m => m.kind = .lowerWage
    deontic := .duty fun m p => p.amount = m.computedBase - m.newNetWage }

/-- The candidate's witness: after an injury at work a worker whose valorised base is 1,400 KM is redeployed to a
post paying 1,300 KM net. The lowest wage is set by the general collective agreement, outside this act; the figure
here (600 KM) is illustrative, and the collision needs only that it exceeds the 100 KM difference
(`literal_collides_of`). -/
def witness : Month :=
  { kind := .lowerWage, computedBase := 140000, lowestWage := 60000, newNetWage := 130000 }

/-- Read literally, the two collide wherever the difference is below the lowest wage. -/
theorem literal_collides_of (m : Month) (hk : m.kind = .lowerWage)
    (hlow : m.computedBase - m.newNetWage < m.lowestWage) :
    Collide differenceLiteral floorLiteral m :=
  ⟨Norm.applies_of_no_exceptions rfl hk, Norm.applies_of_no_exceptions rfl trivial,
    fun p ⟨h₁, h₂⟩ => by
      show False
      have h₁' : p.amount = m.computedBase - m.newNetWage := h₁
      have h₂' : m.lowestWage ≤ p.amount := h₂
      omega⟩

theorem literal_collides : Collide differenceLiteral floorLiteral witness :=
  literal_collides_of witness rfl (by decide)

/-- Čl. 57 st. 3 is strictly narrower: every lower-wage compensation is a 'naknada plaće', and a waiting
compensation is one that is not a lower-wage compensation. -/
theorem more_specific : MoreSpecific differenceLiteral floorLiteral :=
  ⟨fun _ _ => trivial, ⟨{ witness with kind := .waiting }, trivial, fun h => Kind.noConfusion h⟩⟩

/-- *Lex specialis* settles the literal collision for čl. 57 st. 3: one act, rank and legal order, čl. 57 st. 3
strictly narrower, no clause saying otherwise. -/
theorem settled : Settled differenceLiteral floorLiteral :=
  settled_specialis_within_act rfl rfl rfl more_specific (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine : ∀ m, ¬ GenuineConflictAt differenceLiteral floorLiteral m :=
  fun _ => not_genuine_of_settled (.inl settled)

/-! ## The reading the heading of čl. 56 gives -/

/-- čl. 56 (heading '(Osnovica za određivanje naknade plaće i valorizacija plaće)'), st. 1–2 with st. 3 read as a
floor on the base: the base is the computed base, raised to the lowest wage where it is below it.

Conditions encoded: a compensation of čl. 55. Compliant: the base used is the larger of the computed base and the
lowest wage. -/
def baseWithFloor : Norm Month Payment :=
  { source := src "čl. 56 st. 1–3"
    enacted := 20180301
    scope := fun _ => True
    deontic := .duty fun m p => p.base = max m.computedBase m.lowestWage }

/-- čl. 57 st. 3 with 'osnovica naknade' the base čl. 56 fixes. Compliant: the amount is the base used less the new
net wage. -/
def difference : Norm Month Payment :=
  { source := src "čl. 57 st. 3"
    enacted := 20180301
    scope := fun m => m.kind = .lowerWage
    deontic := .duty fun m p => p.amount = p.base - m.newNetWage }

/-- On the heading's reading the two never collide: the floored base, and the difference between it and the new net
wage, honour both in every month. -/
theorem compatible : ∀ m, ¬ Collide difference baseWithFloor m := by
  intro m ⟨_, _, hclash⟩
  exact hclash ⟨max m.computedBase m.lowestWage, max m.computedBase m.lowestWage - m.newNetWage⟩ ⟨rfl, rfl⟩

theorem no_genuine : ∀ m, ¬ GenuineConflictAt difference baseWithFloor m :=
  fun m h => compatible m h.1

/-- On that reading the worker's new net wage and the compensation together never fall below the lowest wage (where
the new wage does not exceed the base): the floor of st. 3 keeps its purpose for the lower-wage compensation too. -/
theorem total_at_least_lowest (m : Month) (h : m.newNetWage ≤ max m.computedBase m.lowestWage) :
    m.lowestWage ≤ m.newNetWage + (max m.computedBase m.lowestWage - m.newNetWage) := by
  have : m.lowestWage ≤ max m.computedBase m.lowestWage := Nat.le_max_right _ _
  omega

end BihLaw.Findings.Bih0189
