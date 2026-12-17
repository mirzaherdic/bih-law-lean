import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Findings.Bih0190

/-!
# BIH-0190, cross-check (MH-463)

Second formalization, written without reading `BihLaw.Findings.Bih0190` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim in MH-463 and the text in
`corpus/fbih/zakon-o-penzijskom-i-invalidskom-osiguranju/`.

**The act.** Zakon o penzijskom i invalidskom osiguranju (Službene novine Federacije BiH 13/18,
90/21, 19/22, 47/24, 19/25, 6/26; čl. 58, 83, 89, 107 and 112 are not changed by the amending laws):

* čl. 107 st. 1: "Pravo na invalidsku penziju osiguranik stiče od dana nastanka invalidnosti."
* čl. 107 st. 2: "Pravo na invalidsku penziju osiguraniku se priznaje od dana utvrđivanja
  invalidnosti pod uslovom da je zahtjev za ostvarivanje prava podnio u roku od tri mjeseca od dana
  ispunjenja uslova za ostvarivanje prava, a ukoliko je zahtjev za ostvarivanje prava podnio nakon
  isteka roka od tri mjeseca, pravo na invalidsku penziju se priznaje od dana podnošenja zahtjeva za
  ostvarivanje prava i za tri mjeseca unazad."
* čl. 83: "Pravo na starosnu i invalidsku penziju obezbjeđuje se nakon prestanka osiguranja."
  čl. 89 st. 2: "Pravo na invalidsku penziju obezbjeđuje se korisniku koji nije u obaveznom
  osiguranju."
* čl. 58 st. 1: the insured "kod koga je utvrđena I. kategorija invalidnosti" acquires the right
  (a) if the invalidity is caused by an injury at work or a professional disease, whatever the
  pension period, (b) if caused by an injury outside work or an illness, with a pension period
  covering at least a third of the working life; st. 2: before the age of 30, that third and
  "najmanje jednu godinu staža osiguranja". čl. 48 st. 3 defines the I. kategorija; čl. 102 st. 1:
  the Institut establishes ("utvrđuje") invalidity; čl. 59: the insurer decides on the Institut's
  findings.
* čl. 84: a beneficiary of an old-age pension cannot obtain an invalidity pension for a later change
  of health.
* čl. 112 (support, not a norm below): "Penzija se isplaćuje od dana ispunjenja uslova propisanih za
  sticanje penzije, ako je zahtjev podnijet u roku od tri mjeseca od dana ispunjenja uslova, …".

**The collision.** An insured person's insurance ended; later, invalidity of the I. kategorija arises
from an injury at work. The person applies within three months. The Institut assesses the person
and establishes the invalidity some weeks after the day it arose. The insurer must state in its
decision from which day the invalidity pension runs. čl. 107 st. 1 (with čl. 83: insurance had
ended, so nothing postpones the right) gives the day invalidity arose; čl. 107 st. 2, the request
being in time, gives the day invalidity was established. One decision cannot fix both days.

**Readings.**

* *Both paragraphs fix the same thing: the day from which the pension runs.* "stiče od dana …" is the
  act's wording for the start of a pension in čl. 106 st. 1 (old-age) and čl. 108 st. 1 (family
  pension), each tied to a request in time, and čl. 112 pays a pension from the day the conditions are
  met. A reading in which st. 1 only names the moment of the insured event and st. 2 the day payments
  start would leave the right "acquired" for days it is never recognised, and would set st. 2 against
  čl. 112 instead; it is noted in the finding, not encoded.
* *st. 2 covers every request.* Its two branches (a request within three months, or later) together
  cover every request; the proceedings for an invalidity pension start only on a request (čl. 97 st. 1:
  of the insured, the doctor or the employer; st. 2: a representative). "zahtjev … podnio" is read as
  the request of čl. 97, whoever filed it. So both paragraphs govern exactly the same cases (the
  request's timing is a fact of every situation, not a condition one norm adds), and *lex specialis*
  has nothing to order. A reading confining st. 2 to the insured's own request would make it narrower
  than st. 1; it is noted in the finding.
* *čl. 83 and čl. 89 st. 2* are conditions of every invalidity pension, so both norms carry them
  alike: insurance ended before invalidity arose. Cases in which insurance ends later (when čl. 83
  postpones the right) are left out of both norms alike; the conditions of čl. 58 and the exclusion of
  čl. 84 are carried alike too.
* *"dan ispunjenja uslova"*, in the situations modelled (insurance already ended, čl. 58 met when
  invalidity arises), is the day invalidity arose; whether the request came within three months of it
  is a calendar fact (`requestInTime`), and so is the day three months before the request.
* *Days* are whole calendar days counted from a fixed day.
* *No priority clause:* neither paragraph says which prevails ('ako ovim zakonom nije drugačije
  određeno' or the like is absent); two paragraphs of one article are not ordered by *lex posterior*.
-/

namespace BihLaw.Findings.Bih0190CrossCheck

open BihLaw

/-- What caused the invalidity (čl. 48 st. 4). -/
inductive Cause where
  | workInjury
  | professionalDisease
  | injuryOutsideWork
  | illness
  deriving Repr, DecidableEq

/-- An insured person's claim to an invalidity pension, as the insurer decides it. Days are whole
calendar days counted from a fixed day. -/
structure Claim where
  /-- the Institut established the I. kategorija invalidnosti (čl. 48 st. 3, čl. 58, čl. 102 st. 1) -/
  firstCategory : Bool
  /-- the cause of the invalidity (čl. 48 st. 4, čl. 58 st. 1) -/
  cause : Cause
  /-- before invalidity arose, the pension period covered at least a third of the working life
  (čl. 58 st. 1 tač. b, st. 2) -/
  thirdOfWorkingLife : Bool
  /-- invalidity arose before the age of 30 (čl. 58 st. 2) -/
  under30 : Bool
  /-- at least one year of insurance period (čl. 58 st. 2) -/
  oneYearInsurance : Bool
  /-- the person is a beneficiary of an old-age pension (čl. 84) -/
  oldAgePensioner : Bool
  /-- the last day of insurance (čl. 83, čl. 89 st. 2) -/
  insuranceEnded : Nat
  /-- "dan nastanka invalidnosti" -/
  arose : Nat
  /-- "dan utvrđivanja invalidnosti" -/
  established : Nat
  /-- the request came "u roku od tri mjeseca od dana ispunjenja uslova za ostvarivanje prava" -/
  requestInTime : Bool
  /-- the day three months before the request ("od dana podnošenja zahtjeva … i za tri mjeseca
  unazad") -/
  threeMonthsBeforeRequest : Nat
  deriving Repr, DecidableEq

/-- The insurer's decision: the day from which the invalidity pension runs. -/
structure Decision where
  start : Nat
  deriving Repr, DecidableEq

def zpio (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o penzijskom i invalidskom osiguranju",
    gazette := "Službene novine Federacije BiH 13/18, 90/21, 19/22, 47/24, 19/25, 6/26", article }

/-- The conditions of čl. 58 st. 1 and 2: I. kategorija; caused by an injury at work or a
professional disease, or else a third of the working life covered (and, before 30, one year of
insurance). -/
def entitled (c : Claim) : Prop :=
  c.firstCategory = true ∧
    (c.cause = .workInjury ∨ c.cause = .professionalDisease ∨
      (c.thirdOfWorkingLife = true ∧ (c.under30 = true → c.oneYearInsurance = true)))

/-- What both paragraphs of čl. 107 need, alike: the right exists (čl. 58), čl. 84 does not exclude
it, and insurance ended before invalidity arose (čl. 83, čl. 89 st. 2). -/
def governed (c : Claim) : Prop :=
  entitled c ∧ c.oldAgePensioner = false ∧ c.insuranceEnded < c.arose

/-- čl. 107 st. 1, with čl. 83: "Pravo na invalidsku penziju osiguranik stiče od dana nastanka
invalidnosti." Conditions: `governed`. Duty: the pension runs from the day invalidity arose. -/
def fromArising : Norm Claim Decision :=
  { source := zpio "čl. 107 st. 1; čl. 83"
    scope := governed
    deontic := .duty fun c d => d.start = c.arose }

/-- čl. 107 st. 2: "… se priznaje od dana utvrđivanja invalidnosti pod uslovom da je zahtjev … podnio
u roku od tri mjeseca od dana ispunjenja uslova …, a ukoliko je zahtjev … podnio nakon isteka roka od
tri mjeseca, … se priznaje od dana podnošenja zahtjeva … i za tri mjeseca unazad." Conditions:
`governed` (both branches together cover every request). Duty: in time, from the day invalidity was
established; late, from three months before the request. -/
def fromEstablishment : Norm Claim Decision :=
  { source := zpio "čl. 107 st. 2"
    scope := governed
    deontic := .duty fun c d =>
      (c.requestInTime = true → d.start = c.established) ∧
        (c.requestInTime = false → d.start = c.threeMonthsBeforeRequest) }

/-- The witness: insurance ended on day 90; invalidity of the I. kategorija arose from an injury at
work on day 100; the request came in time (day 110); the Institut established the invalidity on day
160. -/
def witness : Claim :=
  { firstCategory := true, cause := .workInjury, thirdOfWorkingLife := false, under30 := false,
    oneYearInsurance := true, oldAgePensioner := false, insuranceEnded := 90, arose := 100,
    established := 160, requestInTime := true, threeMonthsBeforeRequest := 20 }

theorem governed_witness : governed witness :=
  ⟨⟨rfl, Or.inl rfl⟩, rfl, by decide⟩

/-- Two paragraphs of one article with the same conditions and no priority clause: not settled
either way. -/
theorem unsettled :
    ¬ Settled fromArising fromEstablishment ∧ ¬ Settled fromEstablishment fromArising :=
  unsettled_within_act rfl rfl (fun _ => Iff.rfl)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem collide : Collide fromArising fromEstablishment witness :=
  ⟨Norm.applies_of_no_exceptions rfl governed_witness,
    Norm.applies_of_no_exceptions rfl governed_witness,
    fun d ⟨h1, h2⟩ => by
      have h3 : d.start = 160 := h2.1 rfl
      have h4 : d.start = 100 := h1
      omega⟩

/-- An insured person whose insurance had ended becomes an invalid of the I. kategorija through an
injury at work on day 100 and applies in time; the Institut establishes the invalidity on day 160.
čl. 107 st. 1 (with čl. 83) makes the pension run from day 100, čl. 107 st. 2 from day 160; no
decision can do both, and no priority rule orders two paragraphs of one article with the same
conditions. -/
theorem conflict : GenuineConflict fromArising fromEstablishment :=
  ⟨witness, collide, unsettled⟩

/-- The collision needs only that invalidity is established on another day than it arose: wherever
both govern, a request in time and the two days apart give no lawful decision. -/
theorem collide_of_ne {c : Claim} (hg : governed c) (ht : c.requestInTime = true)
    (hne : c.arose ≠ c.established) : Collide fromArising fromEstablishment c :=
  ⟨Norm.applies_of_no_exceptions rfl hg, Norm.applies_of_no_exceptions rfl hg,
    fun _ ⟨h1, h2⟩ => hne (h1.symm.trans (h2.1 ht))⟩

/-- Where the Institut establishes invalidity on the day it arose, the two paragraphs agree. -/
theorem agree_of_eq {c : Claim} (ht : c.requestInTime = true) (he : c.arose = c.established) :
    ¬ Deontic.Clash fromArising.deontic fromEstablishment.deontic c :=
  fun h => h ⟨c.arose⟩ ⟨rfl, fun _ => he, fun hf => by rw [ht] at hf; cases hf⟩

/-! ## Comparison with the first module (added after the blind version above was committed)

`BihLaw.Findings.Bih0190` reads čl. 83 into both paragraphs as a floor on the start
(`max … dayAfterInsuranceEnds`) and takes every invalidity pension; this module keeps only the
cases where insurance ended before invalidity arose (both norms alike) and carries čl. 58 and čl. 84.
This module's witness, stated in the first module's terms, is a collision there too. The first
module's witness (insurance ending after onset) lies outside `governed`, which leaves that case out
for both norms alike. -/

/-- This module's witness in the first module's situation type: onset day 100, first day after
insurance day 91, finding day 160, a timely request. -/
def witnessAsFirst : BihLaw.Findings.Bih0190.Request :=
  { kind := .invalidity, onsetDay := 100, dayAfterInsuranceEnds := 91, findingDay := 160,
    timely := true, threeMonthsBeforeRequest := 20, conditionsMetDay := 100 }

theorem first_collides_on_witness :
    Collide BihLaw.Findings.Bih0190.fromOnset BihLaw.Findings.Bih0190.fromFinding witnessAsFirst :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    fun start ⟨h₁, h₂⟩ => by
      have e : max witnessAsFirst.onsetDay witnessAsFirst.dayAfterInsuranceEnds =
          max (if witnessAsFirst.timely then witnessAsFirst.findingDay
            else witnessAsFirst.threeMonthsBeforeRequest) witnessAsFirst.dayAfterInsuranceEnds :=
        h₁.symm.trans h₂
      exact absurd e (by decide)⟩

end BihLaw.Findings.Bih0190CrossCheck
