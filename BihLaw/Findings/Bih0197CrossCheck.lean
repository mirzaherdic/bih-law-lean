import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0197, cross-check (MH-453)

Second formalization, written without reading `BihLaw.Findings.Bih0197` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim in MH-453 and the text in
`corpus/rs/zakon-o-penzijskom-i-invalidskom-osiguranju/` (134/11 with the later laws and decisions
applied by the corpus scripts) and `corpus/rs/zakon-o-radu/`.

**The texts.** Zakon o penzijskom i invalidskom osiguranju (Službeni glasnik Republike Srpske 134/11,
82/13, 96/13, 103/15, 111/21, 15/22, 132/22, 43/23, 105/24):

* čl. 87 st. 1 (as 103/15 čl. 9 amended it): "Pravo na penziju obezbjeđuje se nakon prestanka
  osiguranja." 134/11 read "Pravo na starosnu i invalidsku penziju obezbjeđuje se …"; 103/15 also
  added st. 2: "Na osiguranike iz čl. 12, 13. i 14. ovog zakona u postupku ostvarivanja prava na
  starosnu penziju ne primjenjuje se stav 1. ovog člana."
* čl. 132 st. 1: "Pravo na invalidsku penziju osiguranik ima od dana nastanka invalidnosti."
  st. 2: "Kao dan nastanka invalidnosti, kao osnov za invalidsku penziju, organ vještačenja Fonda
  može utvrditi najranije dan podnošenja zahtjeva."
* čl. 60 (who has the right to an invalidity pension), čl. 124 st. 1 (the Fund's expert bodies
  establish invalidity), čl. 11 tač. a (a person employed under a contract of employment is an insured
  worker, insured while employed), čl. 131 st. 1 (the old-age pension runs "od prvog narednog dana
  nakon prestanka osiguranja"), čl. 137 st. 1: "Penzija se isplaćuje od dana priznavanja prava."

Zakon o radu (Službeni glasnik Republike Srpske 1/16, 66/18, 91/21, 119/21, 112/23, 39/24, 28/26,
59/26), čl. 176 tač. 1: the employment ends "ako je na način propisan zakonom utvrđeno da je kod
radnika došlo do gubitka radne sposobnosti, danom dostavljanja formalnog obavještenja o gubitku radne
sposobnosti poslodavcu od strane nadležnog organa".

**The collision.** A worker employed under a contract applies for an invalidity pension on day 100.
The expert body finds a loss of work capacity meeting čl. 60 and fixes the day invalidity arose at
the earliest day it may, the day of the request (čl. 132 st. 2). The notice reaches the employer on
day 160, and only then does the employment, and with it the insurance, end (ZoR čl. 176 tač. 1; the
insurance as a worker lasts while the employment does, ZPIO čl. 11 tač. a). The Fund must decide from
which day the pension belongs. čl. 132 st. 1: from day 100. čl. 87 st. 1: only after the insurance
ended, so not before day 161. No starting day does both. The ordering is not an accident of the
example: the notice follows the Fund's finding, which follows the request, so whenever the expert body
fixes the day of invalidity before the notice reaches the employer, the two collide (`collide_iff`).
Two provisions of one act with the same conditions on this situation type and no priority clause:
genuine (`conflict`).

**Readings.**

* *The conduct is the day from which the Fund recognises the pension.* čl. 137 st. 1 pays the
  pension "od dana priznavanja prava", so the act gives no room to recognise the right from one day
  and pay it from another; "obezbjeđuje se" (čl. 87) and "ima od dana" (čl. 132) both fix when the
  pension runs.
* *"nakon prestanka osiguranja"*: the first day after the last day of insurance, as čl. 131 st. 1
  says for the old-age pension ("od prvog narednog dana nakon prestanka osiguranja"). Days are counted
  as whole calendar days from any fixed day; only their order matters.
* *Why not lex specialis.* čl. 132 concerns invalidity pensions only, čl. 87 st. 1 any pension, so
  on a situation type with all pensions čl. 132 would look narrower. It is not meant to displace
  čl. 87 for invalidity pensions: 134/11 named them in čl. 87 st. 1 ("Pravo na starosnu i invalidsku
  penziju"), and 103/15, rewriting it, excepted only the old-age pension of the insured of čl. 12–14
  (st. 2), leaving invalidity pensions under st. 1. Read as *lex specialis*, čl. 132 would leave the
  invalidity pension part of čl. 87 st. 1 with no case at all, against that history. So the situation
  type is the claim to an invalidity pension, both norms are read on it alike, and their scopes are
  equal. This is the main reading the finding rests on.
* *čl. 132 st. 2* binds the expert body (the earliest day it may fix); it is not a condition of the
  right and is not encoded in the scope; the witness fixes the day at the request, as st. 2 allows.
* *čl. 87 st. 2* is not an exception here: it concerns the old-age pension only.
* *Entitlement* (čl. 60: loss of capacity, its cause, age and staž) is one `Bool`, the same in both
  norms; the expert body's finding is a fact of the case, not an open term of either provision.
-/

namespace BihLaw.Findings.Bih0197CrossCheck

open BihLaw

/-- An insured person's claim to an invalidity pension. Days are whole calendar days counted from a
fixed day. -/
structure Claim where
  /-- the claimant is an "osiguranik" in compulsory insurance when invalidity arises -/
  insured : Bool
  /-- the expert body found a loss of work capacity that gives the right to an invalidity pension
  under čl. 60 -/
  entitled : Bool
  /-- the day the request was filed -/
  requestDay : Nat
  /-- the day invalidity arose, as the expert body fixed it (čl. 132 st. 2) -/
  invalidityDay : Nat
  /-- the last day of insurance (for a worker, the day the employment ends, ZoR čl. 176 tač. 1) -/
  lastInsuredDay : Nat
  deriving Repr, DecidableEq

/-- The Fund's decision: the day from which the invalidity pension belongs (and is paid, čl. 137
st. 1). -/
structure Decision where
  startDay : Nat
  deriving Repr, DecidableEq

def zpio (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o penzijskom i invalidskom osiguranju",
    gazette := "Službeni glasnik Republike Srpske 134/11, 82/13, 96/13 (odluka Ustavnog suda RS), 103/15, 111/21, 15/22, 132/22, 43/23 (odluka Ustavnog suda RS), 105/24 (odluka Ustavnog suda RS)",
    article }

/-- čl. 87 st. 1: "Pravo na penziju obezbjeđuje se nakon prestanka osiguranja." Conditions: an insured
person with the right to an (invalidity) pension; st. 2 excepts only old-age pensions. Duty: the
pension runs from a day after the last day of insurance. -/
def afterInsurance : Norm Claim Decision :=
  { source := zpio "čl. 87 st. 1"
    scope := fun s => s.insured = true ∧ s.entitled = true
    deontic := .duty fun s d => s.lastInsuredDay < d.startDay }

/-- čl. 132 st. 1 (with st. 2): "Pravo na invalidsku penziju osiguranik ima od dana nastanka
invalidnosti." Conditions: an insured person with the right to an invalidity pension. Duty: the
pension runs from the day invalidity arose, as the expert body fixed it. -/
def fromInvalidity : Norm Claim Decision :=
  { source := zpio "čl. 132 st. 1; čl. 132 st. 2"
    scope := fun s => s.insured = true ∧ s.entitled = true
    deontic := .duty fun s d => d.startDay = s.invalidityDay }

/-- The witness: request on day 100, invalidity fixed at day 100, the notice reaches the employer on
day 160, the last day of employment and insurance. -/
def witness : Claim :=
  { insured := true, entitled := true, requestDay := 100, invalidityDay := 100, lastInsuredDay := 160 }

theorem collide : Collide afterInsurance fromInvalidity witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    fun d ⟨h1, h2⟩ => by simp only [witness] at h1 h2; omega⟩

/-- Same act, same conditions, no priority clause: not settled either way. -/
theorem unsettled : ¬ Settled afterInsurance fromInvalidity ∧ ¬ Settled fromInvalidity afterInsurance :=
  unsettled_within_act rfl rfl (fun _ => Iff.rfl)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- An employed worker's invalidity is fixed at the day of the request, and the employment (and the
insurance) ends only when the notice reaches the employer, later. čl. 132 st. 1 makes the pension run
from the day of invalidity, čl. 87 st. 1 only after the insurance ended: no starting day does both. -/
theorem conflict : GenuineConflict afterInsurance fromInvalidity :=
  ⟨witness, collide, unsettled⟩

/-- Exactly where they collide: an entitled insured person whose insurance lasts to or past the day
invalidity arose. -/
theorem collide_iff (s : Claim) :
    Collide afterInsurance fromInvalidity s ↔
      s.insured = true ∧ s.entitled = true ∧ s.invalidityDay ≤ s.lastInsuredDay := by
  constructor
  · intro ⟨⟨⟨hi, he⟩, _⟩, _, h⟩
    refine ⟨hi, he, Nat.le_of_not_lt fun hlt => h ⟨s.invalidityDay⟩ ⟨hlt, rfl⟩⟩
  · intro ⟨hi, he, hle⟩
    exact ⟨Norm.applies_of_no_exceptions rfl ⟨hi, he⟩, Norm.applies_of_no_exceptions rfl ⟨hi, he⟩,
      fun d ⟨h1, h2⟩ => by simp only at h1 h2; omega⟩

/-- Control: where the insurance ended before invalidity arose (the worker had already left), the
day of invalidity satisfies both. -/
theorem no_collision_after_end (s : Claim) (h : s.lastInsuredDay < s.invalidityDay) :
    ¬ Collide afterInsurance fromInvalidity s :=
  fun ⟨_, _, hc⟩ => hc ⟨s.invalidityDay⟩ ⟨h, rfl⟩

end BihLaw.Findings.Bih0197CrossCheck
