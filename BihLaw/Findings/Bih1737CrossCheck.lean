import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1737, cross-check (MH-1534)

Second formalization, written without reading `BihLaw.Findings.Bih1737` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1534 and the text in `corpus/fbih/zakon-o-maticnim-knjigama`
(Službene novine Federacije BiH 37/12, 80/14).

**The texts**, čl. 27:

* st. 3: "Ako se ne zna gdje je smrt nastupila činjenica smrti upisat će se u matičnu knjigu umrlih koja se vodi za
  mjesto gdje je nađeno tijelo umrlog lica."
* st. 4: "Činjenica smrti koja je nastupila u saobraćajnom sredstvu u toku prijevoza kao i smrt koja je nastupila zbog
  saobraćajne nezgode, upisuje se u matičnu knjigu umrlih koja se vodi za mjesto gdje se umrli sahranjuje."
* st. 5: whoever died in the Federation and is buried abroad, in the other entity or in Brčko District is entered in
  the register of the place of death. It takes such burials out of st. 3 and 4 alike: an exception to both.
* čl. 54: deaths abroad have rules of their own on the place of entry: an exception to both.
* st. 2 (last residence, else last known stay, else the place of burial) is the general rule both paragraphs depart from.

**One entry.** A death is entered once: where a person is entered in two or more municipalities, every entry after the
first is annulled (čl. 51 st. 2; st. 1 within one municipality). Entering the death in both registers therefore does not
honour both paragraphs.

**Do they overlap?** St. 3 asks whether the *place* of death is known, st. 4 *in what circumstances* it occurred. A
passenger found dead when a train or bus arrives died in the vehicle during the journey, but nobody knows in which
place on the route. Neither paragraph mentions the other, and čl. 113a st. 2 of the Uputstvo o načinu vođenja matičnih
knjiga (51/13 … 6/15) repeats them side by side (tač. b and c) without an order.

**Priority.** The conditions cross: st. 3 also covers a body found in a field, st. 4 also a death in a vehicle at a known
place. So neither is *lex specialis*, and one act has no *lex posterior*.
-/

namespace BihLaw.Findings.Bih1737CrossCheck

open BihLaw

/-- A municipality of the Federation, whose register of deaths is kept for its places. -/
abbrev Place := Nat

/-- In what circumstances the death occurred. -/
inductive Circumstance where
  /-- "u saobraćajnom sredstvu u toku prijevoza" -/
  | inVehicleDuringTransport
  /-- "zbog saobraćajne nezgode" -/
  | trafficAccident
  | other
  deriving DecidableEq

/-- A death to be entered in a register of deaths. -/
structure Situation where
  circumstance : Circumstance
  /-- it is known in which place the death occurred -/
  placeOfDeathKnown : Bool
  /-- where the body was found; `none` when it was not found, the person having died before others -/
  bodyFoundAt : Option Place
  /-- where the deceased is buried; `none` when outside the Federation (abroad, the other entity, Brčko) -/
  buriedAt : Option Place
  /-- the death occurred abroad -/
  diedAbroad : Bool

/-- The registers in which the death is entered. -/
abbrev Conduct := List Place

/-- The death is entered in the register for `p` and, as čl. 51 requires, only there. -/
def EnteredOnlyAt (p : Place) (c : Conduct) : Prop := p ∈ c ∧ c.length = 1

theorem entered_unique {p q : Place} {c : Conduct} (hp : EnteredOnlyAt p c) (hq : EnteredOnlyAt q c) : p = q := by
  obtain ⟨hp, hl⟩ := hp
  obtain ⟨x, rfl⟩ := List.length_eq_one.1 hl
  exact (List.mem_singleton.1 hp).trans (List.mem_singleton.1 hq.1).symm

def source (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o matičnim knjigama"
    gazette := "Službene novine Federacije BiH 37/12, 80/14"
    article := article }

/-- čl. 27 st. 5: "Ako se lice koje je umrlo na teritoriji Federacije sahranjuje u inozemstvu ili u drugom entitetu ili
Brčko Distriku …". -/
def buriedOutside : Exception Situation :=
  { source := source "čl. 27 st. 5", holds := fun s => s.diedAbroad = false ∧ s.buriedAt = none }

/-- čl. 54: facts that arose abroad ("nastale su u inozemstvu") have their own place of entry. -/
def deathAbroad : Exception Situation :=
  { source := source "čl. 54", holds := fun s => s.diedAbroad = true }

/-- čl. 27 st. 3. Conditions: it is not known where the death occurred ("ako se ne zna gdje je smrt nastupila") and
the body was found. Entry in the register for the place where it was found. -/
def placeFound : Norm Situation Conduct :=
  { source := source "čl. 27 st. 3"
    enacted := 20120511
    scope := fun s => s.placeOfDeathKnown = false ∧ s.bodyFoundAt.isSome = true
    exceptions := [buriedOutside, deathAbroad]
    deontic := .duty fun s c => ∀ p, s.bodyFoundAt = some p → EnteredOnlyAt p c }

/-- čl. 27 st. 4. Conditions: the death occurred in a means of transport during transport, or because of a traffic
accident. Entry in the register for the place of burial. -/
def placeBuried : Norm Situation Conduct :=
  { source := source "čl. 27 st. 4"
    enacted := 20120511
    scope := fun s => s.circumstance = .inVehicleDuringTransport ∨ s.circumstance = .trafficAccident
    exceptions := [buriedOutside, deathAbroad]
    deontic := .duty fun s c => ∀ p, s.buriedAt = some p → EnteredOnlyAt p c }

/-- A passenger found dead when the train arrives at place 1, after a journey through several places of the Federation,
and buried at place 2. -/
def witness : Situation :=
  { circumstance := .inVehicleDuringTransport, placeOfDeathKnown := false
    bodyFoundAt := some 1, buriedAt := some 2, diedAbroad := false }

theorem no_exception (e : Exception Situation) (he : e ∈ [buriedOutside, deathAbroad]) : ¬ e.holds witness := by
  simp only [List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · exact fun h => nomatch h.2
  · exact fun h => nomatch h

theorem collide : Collide placeFound placeBuried witness :=
  ⟨⟨⟨rfl, rfl⟩, no_exception⟩, ⟨Or.inl rfl, no_exception⟩,
    fun _ h => absurd (entered_unique (h.1 1 rfl) (h.2 2 rfl)) (by decide)⟩

/-- A body found in a field: st. 3 without st. 4. -/
theorem found_not_narrower : ¬ MoreSpecific placeFound placeBuried :=
  not_moreSpecific_of (t := { witness with circumstance := .other }) ⟨rfl, rfl⟩
    (fun h => h.elim (fun h => nomatch h) (fun h => nomatch h))

/-- A death in a vehicle at a known place: st. 4 without st. 3. -/
theorem buried_not_narrower : ¬ MoreSpecific placeBuried placeFound :=
  not_moreSpecific_of (t := { witness with placeOfDeathKnown := true }) (Or.inl rfl) (fun h => nomatch h.1)

/-- Witness: a passenger found dead on the arrival of a train that ran through several places of the Federation, buried
in another municipality of the Federation. Nobody knows where on the route the death occurred, so st. 3 requires
entry in the register for the place where the body was found; the death occurred in a means of transport during
transport, so st. 4 requires entry in the register for the place of burial. Only one entry is valid (čl. 51). -/
theorem conflict : GenuineConflict placeFound placeBuried :=
  ⟨witness, collide, unsettled_within_act_of_incomparable rfl found_not_narrower buried_not_narrower
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Where the deceased is buried in the place where the body was found, one entry honours both. -/
theorem no_clash_same_place (s : Situation) (p : Place) (hf : s.bodyFoundAt = some p) (hb : s.buriedAt = some p) :
    ¬ Collide placeFound placeBuried s := by
  intro ⟨_, _, h⟩
  have key : ∀ q, some p = some q → EnteredOnlyAt q [p] := by
    intro q hq
    cases hq
    exact ⟨List.mem_singleton.2 rfl, rfl⟩
  exact h [p] ⟨fun q hq => key q (hf ▸ hq), fun q hq => key q (hb ▸ hq)⟩

end BihLaw.Findings.Bih1737CrossCheck
