import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0199: a widow whose child was born after the husband's death, filing late, has the family pension from the day of death (RS ZPIO čl. 135 st. 3) and from the day of the request and three months back (čl. 133 st. 3)

Zakon o penzijskom i invalidskom osiguranju (RS; Službeni glasnik Republike Srpske 134/11, 82/13, 96/13 (odluka
Ustavnog suda RS), 103/15, 111/21, 15/22, 132/22, 43/23 (odluka Ustavnog suda RS), 105/24 (odluka Ustavnog suda RS);
not an official consolidated text, the corpus's consolidation). Čl. 71, 133 and 135 are the 134/11 text, unchanged.
Formalized in MH-454.

The norms. 'Udovica ima pravo na porodičnu penziju i kad je dijete osiguranika, odnosno korisnika penzije rođeno nakon
njegove smrti' (čl. 71 st. 9). 'Ako ostvaruje pravo u skladu sa članom 71. stav 9. ovog zakona, udovica ima pravo na
porodičnu penziju od dana smrti osiguranika, odnosno korisnika penzije' (čl. 135 st. 3): no time limit, no reference to
čl. 133. 'Ako je zahtjev za ostvarivanje prava podnesen poslije isteka roka iz st. 1. i 2. ovog člana, pravo na
porodičnu penziju član porodice ima od dana podnošenja zahtjeva i za tri mjeseca unazad ako su na taj dan ispunjeni
uslovi za ostvarivanje prava' (čl. 133 st. 3); the time limit of st. 1 and 2 is three months 'od dana ispunjenja
uslova'.

Modelling choices.
* Situation: a family member's claim to a family pension whose conditions are met on the day of the request; whether
  the claimant is a widow exercising the right under čl. 71 st. 9; whether the request was filed after three months
  from the day the conditions were met; the day of death and the day three months before the request, as day numbers.
* Conduct: the day from which the family pension belongs.
* The reading the finding rests on: čl. 135 st. 3 fixes the start day of this widow's pension whatever the time of her
  request, as its words say. The other reading, that it only replaces 'od dana kad su ispunjeni uslovi' in čl. 133
  st. 1 and leaves the time limit and st. 3 in force, removes the collision; the text does not state it. For
  comparison, the FBiH twin (FBiH ZPIO čl. 110 st. 3) adds 'ukoliko je zahtjev podnijela u roku od tri mjeseca od dana
  rođenja djeteta'; the RS paragraph has no such words. The cross-check must weigh the reading.
* No priority clause: neither article excepts the other. The conditions cross: a timely request of such a widow falls
  only under čl. 135 st. 3 (where it is the special rule against čl. 133 st. 1 and 2, not in question here), and a late
  request of a child or another widow only under čl. 133 st. 3; one act, so posterior does not apply.
-/

namespace BihLaw.Findings.Bih0199

/-- A family member's claim to a family pension. -/
structure Claim where
  /-- The claimant meets the conditions of a family pension on the day of the request. -/
  conditionsMetOnRequest : Bool
  /-- The claimant is a widow exercising the right under čl. 71 st. 9 (the child was born after the death). -/
  posthumousChildWidow : Bool
  /-- The request was filed after three months from the day the conditions were met (čl. 133 st. 3). -/
  late : Bool
  /-- The day of the death of the insured person or pensioner, as a day number. -/
  deathDay : Nat
  /-- The day three months before the request, as a day number. -/
  threeMonthsBack : Nat
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o penzijskom i invalidskom osiguranju",
    gazette := "Službeni glasnik Republike Srpske 134/11, 82/13, 96/13 (odluka Ustavnog suda RS), 103/15, 111/21, 15/22, 132/22, 43/23 (odluka Ustavnog suda RS), 105/24 (odluka Ustavnog suda RS)",
    article }

/-- čl. 135 st. 3: "Ako ostvaruje pravo u skladu sa članom 71. stav 9. ovog zakona, udovica ima pravo na porodičnu
penziju od dana smrti osiguranika, odnosno korisnika penzije."

Conditions encoded: the conditions are met; a widow exercising the right under čl. 71 st. 9. Compliant: the pension
belongs from the day of death. -/
def fromDeath : Norm Claim Nat :=
  { source := src "čl. 135 st. 3"
    enacted := 20120101
    scope := fun c => c.conditionsMetOnRequest = true ∧ c.posthumousChildWidow = true
    deontic := .duty fun c d => d = c.deathDay }

/-- čl. 133 st. 3: "Ako je zahtjev za ostvarivanje prava podnesen poslije isteka roka iz st. 1. i 2. ovog člana, pravo
na porodičnu penziju član porodice ima od dana podnošenja zahtjeva i za tri mjeseca unazad ako su na taj dan ispunjeni
uslovi za ostvarivanje prava."

Conditions encoded: a request after the time limit of st. 1 and 2 (three months from meeting the conditions); the
conditions met on the day of the request. Compliant: the pension belongs from three months before the request. -/
def lateRequest : Norm Claim Nat :=
  { source := src "čl. 133 st. 3"
    enacted := 20120101
    scope := fun c => c.conditionsMetOnRequest = true ∧ c.late = true
    deontic := .duty fun c d => d = c.threeMonthsBack }

/-- Witness: an insured worker dies on 10 January 2025 (day 10 of 2025). His widow, 30, has no other ground (čl. 71
st. 1). Their child is born on 20 June 2025, so her conditions under čl. 71 st. 9 are met that day. She files on 15
December 2025, more than three months later; three months back is 15 September 2025 (day 258). -/
def witness : Claim :=
  { conditionsMetOnRequest := true, posthumousChildWidow := true, late := true, deathDay := 10, threeMonthsBack := 258 }

/-- The same widow filing on 1 July 2025, within three months: only čl. 135 st. 3. -/
def timelyWidow : Claim := { witness with late := false }

/-- A child of the deceased filing late: only čl. 133 st. 3. -/
def lateChild : Claim := { witness with posthumousChildWidow := false }

theorem collide : Collide fromDeath lateRequest witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    fun d ⟨h₁, h₂⟩ => by
      have h₁' : d = 10 := h₁
      have h₂' : d = 258 := h₂
      rw [h₁'] at h₂'; exact absurd h₂' (by decide)⟩

/-- The witness in words: the widow claims under čl. 71 st. 9 and files late. Under čl. 135 st. 3 she has the family
pension from 10 January 2025; under čl. 133 st. 3 from 15 September 2025. For 10 January – 14 September the Fund must
pay under the one and may not pay under the other (čl. 3 st. 1); no decision honours both. The articles are of one act
with no priority clause, and their conditions cross (`timelyWidow`, `lateChild`): no rule settles the collision. -/
theorem conflict : GenuineConflict fromDeath lateRequest :=
  ⟨witness, collide, unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (show fromDeath.scope timelyWidow from ⟨rfl, rfl⟩)
      (fun h => Bool.noConfusion h.2))
    (not_moreSpecific_of (show lateRequest.scope lateChild from ⟨rfl, rfl⟩)
      (fun h => Bool.noConfusion h.2))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih0199
