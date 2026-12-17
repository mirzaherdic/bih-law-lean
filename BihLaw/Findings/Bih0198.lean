import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0198: the family pension after a pensioner who was insured again when he died belongs from the day the conditions are met (RS ZPIO čl. 133 st. 1, 'iza umrlog osiguranika') and from the first day of the next month (st. 2, 'iza korisnika prava')

Zakon o penzijskom i invalidskom osiguranju (RS; Službeni glasnik Republike Srpske 134/11, 82/13, 96/13 (odluka
Ustavnog suda RS), 103/15, 111/21, 15/22, 132/22, 43/23 (odluka Ustavnog suda RS), 105/24 (odluka Ustavnog suda RS);
not an official consolidated text, the corpus's consolidation). Čl. 133 and 145 are the 134/11 text, unchanged; čl. 142
st. 1 as amended by 103/15 čl. 15. Formalized in MH-454.

The norms. 'Pravo na porodičnu penziju iza umrlog osiguranika član porodice ima od dana kad su ispunjeni uslovi za
ostvarivanje prava, pod uslovom da je zahtjev … podnesen u roku od tri mjeseca od dana ispunjenja uslova' (čl. 133
st. 1). 'Pravo na porodičnu penziju iza korisnika prava član porodice ima od prvog dana narednog mjeseca od dana
ispunjenja uslova …' under the same time limit (st. 2).

Why one person can be both. An osiguranik is anyone insured in compulsory (or voluntary) insurance (čl. 9). The act
lets a pensioner be insured again and keep his pension: 'Korisniku starosne ili invalidske penzije …, koji stekne
status osiguranika u obaveznom osiguranju, na njegov zahtjev će se odrediti novi iznos penzije' (čl. 142 st. 1). Only
a family pensioner's payment is suspended while insured (čl. 141); nothing suspends an old-age pension. The family of
such a person has the right under both limbs of čl. 69 ('članovi porodice umrlog osiguranika koji je na dan smrti
ispunjavao uslove za starosnu ili invalidsku penziju i članovi porodice umrlog korisnika starosne ili invalidske
penzije').

Modelling choices.
* Situation: a family member's timely claim (within three months of meeting the conditions, as both paragraphs
  require) to a family pension whose conditions are met; whether the deceased was an insured person at death, whether
  he was a pension beneficiary; the day the conditions were met and the first day of the next month, as day numbers
  (the second strictly later, a fact of the calendar the type records). Late claims (st. 3) are left out of the type.
* Conduct: the day from which the family pension belongs.
* The reading: 'umrli osiguranik' and 'korisnik prava' are read as the act defines them, so a pensioner insured at
  death is both. The purposive reading, that st. 2 governs every deceased pensioner because čl. 145 st. 2 pays his own
  pension for the whole month of death, is not stated in the text; the cross-check must weigh it.
* No priority clause: neither paragraph excepts the other. The conditions cross (a deceased insured person who drew
  no pension falls only under st. 1, a deceased pensioner not insured only under st. 2), so neither is the narrower;
  one act, so posterior does not apply.
-/

namespace BihLaw.Findings.Bih0198

/-- A family member's timely claim to a family pension. -/
structure Claim where
  /-- The family member meets the conditions of a family pension (čl. 69–74). -/
  conditionsMet : Bool
  /-- The claim was filed within three months of the day the conditions were met (čl. 133 st. 1 and 2). -/
  timely : Bool
  /-- The deceased was an osiguranik (čl. 9) on the day of death. -/
  deceasedInsured : Bool
  /-- The deceased was a beneficiary of a pension (korisnik prava). -/
  deceasedPensioner : Bool
  /-- The day the conditions were met (for a widow over 50, the day of death), as a day number. -/
  conditionsDay : Nat
  /-- The first day of the month after that day, as a day number. -/
  nextMonthFirst : Nat
  /-- The first day of the next month is later than the day itself. -/
  later : conditionsDay < nextMonthFirst

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o penzijskom i invalidskom osiguranju",
    gazette := "Službeni glasnik Republike Srpske 134/11, 82/13, 96/13 (odluka Ustavnog suda RS), 103/15, 111/21, 15/22, 132/22, 43/23 (odluka Ustavnog suda RS), 105/24 (odluka Ustavnog suda RS)",
    article }

/-- čl. 133 st. 1: "Pravo na porodičnu penziju iza umrlog osiguranika član porodice ima od dana kad su ispunjeni
uslovi za ostvarivanje prava, pod uslovom da je zahtjev za ostvarivanje prava podnesen u roku od tri mjeseca od dana
ispunjenja uslova."

Conditions encoded: the conditions of a family pension are met; the deceased was an osiguranik; a claim within three
months. Compliant: the pension belongs from the day the conditions were met. -/
def afterInsured : Norm Claim Nat :=
  { source := src "čl. 133 st. 1"
    enacted := 20120101
    scope := fun c => c.conditionsMet = true ∧ c.timely = true ∧ c.deceasedInsured = true
    deontic := .duty fun c d => d = c.conditionsDay }

/-- čl. 133 st. 2: "Pravo na porodičnu penziju iza korisnika prava član porodice ima od prvog dana narednog mjeseca od
dana ispunjenja uslova za ostvarivanje prava pod uslovom da je zahtjev za ostvarivanje prava podnesen u roku od tri
mjeseca od dana ispunjenja uslova."

Conditions encoded: the conditions of a family pension are met; the deceased was a pension beneficiary; a claim
within three months. Compliant: the pension belongs from the first day of the next month. -/
def afterPensioner : Norm Claim Nat :=
  { source := src "čl. 133 st. 2"
    enacted := 20120101
    scope := fun c => c.conditionsMet = true ∧ c.timely = true ∧ c.deceasedPensioner = true
    deontic := .duty fun c d => d = c.nextMonthFirst }

/-- Witness: an old-age pensioner (right recognised under this law in 2020) takes a job in 2023 and is insured again.
He dies on 10 March 2025 (day 69 of 2025). His widow, 58, meets čl. 71 st. 1 tač. a that day and files on 2 April
2025. The first day of the next month is 1 April 2025 (day 91). -/
def witness : Claim :=
  { conditionsMet := true, timely := true, deceasedInsured := true, deceasedPensioner := true,
    conditionsDay := 69, nextMonthFirst := 91, later := by decide }

/-- A deceased insured person who drew no pension: only st. 1. -/
def insuredOnly : Claim := { witness with deceasedPensioner := false }

/-- A deceased pensioner who was not insured: only st. 2. -/
def pensionerOnly : Claim := { witness with deceasedInsured := false }

theorem collide : Collide afterInsured afterPensioner witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    fun d ⟨h₁, h₂⟩ => by
      have h₁' : d = 69 := h₁
      have h₂' : d = 91 := h₂
      rw [h₁'] at h₂'; exact absurd h₂' (by decide)⟩

/-- Wherever both govern they collide: the day the conditions were met is never the first day of the next month. -/
theorem collide_of_both (c : Claim) (h₁ : afterInsured.scope c) (h₂ : afterPensioner.scope c) :
    Collide afterInsured afterPensioner c :=
  ⟨Norm.applies_of_no_exceptions rfl h₁, Norm.applies_of_no_exceptions rfl h₂,
    fun d ⟨e₁, e₂⟩ => by
      have e₁' : d = c.conditionsDay := e₁
      have e₂' : d = c.nextMonthFirst := e₂
      have := c.later
      omega⟩

/-- The witness in words: on 10 March 2025 the deceased was an insured person and a pension beneficiary. Under st. 1
his widow has the family pension from 10 March; under st. 2 from 1 April. For 10–31 March the Fund must pay under the
one and has no basis to pay under the other (čl. 3 st. 1); no decision honours both. The two paragraphs are of one
act with no priority clause, and their conditions cross (`insuredOnly`, `pensionerOnly`): no rule settles the
collision. -/
theorem conflict : GenuineConflict afterInsured afterPensioner :=
  ⟨witness, collide, unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (show afterInsured.scope insuredOnly from ⟨rfl, rfl, rfl⟩)
      (fun h => Bool.noConfusion h.2.2))
    (not_moreSpecific_of (show afterPensioner.scope pensionerOnly from ⟨rfl, rfl, rfl⟩)
      (fun h => Bool.noConfusion h.2.2))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih0198
