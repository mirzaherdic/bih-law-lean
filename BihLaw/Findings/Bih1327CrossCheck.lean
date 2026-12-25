import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1327, cross-check (MH-1318)

Second formalization, written without reading `BihLaw.Findings.Bih1327` or the finding's explanation
(`docs/method/cross-check.md`), from the claim and the articles in `corpus/canton-10/zakon-o-radu/articles.jsonl` and
`corpus/fbih/zakon-o-radu/articles.jsonl` (26/16 with 89/18, 23/20, 44/22 and 39/24 applied, see its meta).

**Kanton 10**, čl. 97 st. 1: "Poslodavac može otkazati ugovor o radu radniku, bez obveze poštivanja otkaznog roka,
u slučaju da je radnik odgovoran za teži prijestup ili za težu povredu radnih obveza iz ugovora o radu, a koji su
takve prirode da ne bi bilo utemeljeno očekivati od poslodavca da nastavi radni odnos"; čl. 100: within 60 days of
learning of the fact and at most a year from the breach; čl. 101: the worker must be heard. Čl. 103 st. 1:
"Sindikalnom povjereniku za vrijeme obnašanja njegove dužnosti i šest mjeseci nakon prestanka obnašanja te dužnosti,
poslodavac, bez prethodne suglasnosti županijskog ministarstva mjerodavnog za rad, ne može: a. otkazati ugovor o
radu, …"; st. 3: a court decision may replace a refused consent.

**Federation**, čl. 103 st. 1: "Sindikalnom povjereniku za vrijeme obavljanja njegove dužnosti i šest mjeseci nakon
prestanka obavljanja te dužnosti, poslodavac, bez prethodne saglasnosti federalnog ministarstva nadležnog za rad, ne
može: a. otkazati ugovor o radu, …"; st. 3: likewise the court. St. 2 of both defines the representative alike: a
worker who is the authorised representative of a union organised at the employer.

**Čl. 1.** Both laws regulate employment "ako drugim zakonom ili međunarodnim ugovorom nije drukčije
[drugačije] određeno". I read "drugi zakon" as a law on some other subject or group of workers (civil servants,
police, schools), not as the other level's general labour law: if the cantonal law gave way to every differing
provision of the federal law on the same subject, none of its own rules could have effect. The clause is `yields`
to acts other than the two, and `otherLaw = false` in the scopes. If instead both clauses reached the other law,
they would point both ways and still settle nothing (`unsettled_if_both_yield`). Only a reading in which the
cantonal clause reaches the federal law and the identical federal clause does not reach the cantonal one would
settle the pair, for the federal law; the identical words give no ground for it.

**Both bind in Kanton 10.** The federal law applies on the whole territory of the Federation; its čl. 181 orders
the cantons to adopt or align their regulations "sa ovim zakonom, u roku od tri mjeseca". The canton's law (in
force 21. 9. 2022, čl. 179) has no clause about the federal law. Different legal orders: neither specialis nor
posterior reaches across them.

**Readings.**

* The two čl. 103 alone are two prohibitions, and both can be met by getting both consents. The collision is with
  the permission of the cantonal čl. 97 st. 1, which čl. 103 opens once the cantonal ministry has consented: the
  cantonal law then allows the dismissal, the federal law forbids it until the federal ministry consents too.
* The federal prohibition has no exception for a serious breach, and none for a cantonal ministry's consent.
* The bar of čl. 60 st. 1 (pregnancy, maternity leave, čl. 63-65) is an exception to the permission here; the
  witness does not meet it. Čl. 71 st. 1 itself lets a serious breach through.
* The serious breach is an open term, so `conflict` takes its determination in the witness as a hypothesis.
-/

namespace BihLaw.Findings.Bih1327CrossCheck

open BihLaw

/-- A worker who may be a union representative, and the breach. -/
structure Situation where
  /-- the employment is in Kanton 10 -/
  inCanton10 : Bool
  /-- another law or a treaty provides otherwise (čl. 1 of both laws) -/
  otherLaw : Bool
  /-- authorised representative of a union organised at the employer (čl. 103 st. 2), now or formerly -/
  unionRepresentative : Bool
  inOffice : Bool
  /-- whole months passed since the office ended, when it has -/
  monthsSinceOffice : Nat
  /-- days since the employer learned of the fact (čl. 100) -/
  daysSinceKnown : Nat
  /-- no more than a year has passed since the breach (čl. 100) -/
  withinYearOfBreach : Bool
  /-- pregnancy, maternity leave or the rights of čl. 63-65 (čl. 60 st. 1) -/
  parentalProtection : Bool
  deriving Repr, DecidableEq

/-- What the employer does. -/
structure Conduct where
  dismisses : Bool
  /-- the worker could answer the charge (čl. 101) -/
  heard : Bool
  /-- prior consent of the cantonal ministry, or the court decision replacing it (K10 čl. 103 st. 1, 3) -/
  cantonalConsent : Bool
  /-- prior consent of the federal ministry, or the court decision replacing it (FBiH čl. 103 st. 1, 3) -/
  federalConsent : Bool
  deriving Repr, DecidableEq

def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o radu",
    gazette := "Narodne novine Hercegbosanske županije 10/22", article := article }

def fbihSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o radu",
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24",
    article := article }

/-- Čl. 1 of both laws: "ako drugim zakonom ili međunarodnim ugovorom nije drukčije određeno". Each gives way to
another law or a treaty; the two general labour laws are not "another law" to each other (module doc). -/
def yieldsToOther (src : Source) : Prop :=
  src.rank ≠ .bylaw ∧ src.act ≠ "Zakon o radu"

/-- "teži prijestup ili … teža povreda radnih obveza iz ugovora o radu, a koji su takve prirode da ne bi bilo
utemeljeno očekivati od poslodavca da nastavi radni odnos" (K10 čl. 97 st. 1): a judgment on the facts, for the
court in a dispute (čl. 102 puts the burden of proof on the employer); kinds of breach may be set by a collective
agreement or rulebook (čl. 97 st. 4). -/
def seriousBreach : OpenTerm Situation :=
  { term := "teži prijestup ili za težu povredu radnih obveza iz ugovora o radu, a koji su takve prirode da ne bi bilo utemeljeno očekivati od poslodavca da nastavi radni odnos",
    source := cantonSource "čl. 97 st. 1",
    decidedBy := "the employer, and the court in a dispute over the dismissal",
    why := "whether a breach is serious and continued employment cannot be expected is weighed case by case" }

/-- Čl. 103 st. 1 of both laws: a representative during the office and six months after it. -/
def protectedRepresentative (s : Situation) : Prop :=
  s.unionRepresentative = true ∧ (s.inOffice = true ∨ s.monthsSinceOffice < 6)

/-- K10 čl. 97 st. 1 with 100, 101 and 103 st. 1: a protected representative responsible for a serious breach may be
dismissed in time, after being heard, with the prior consent of the cantonal ministry (or its replacement). -/
def cantonDismissal : Norm Situation Conduct :=
  { source := cantonSource "čl. 97 st. 1, čl. 103 st. 1",
    enacted := 20220921,
    scope := fun s => s.inCanton10 = true ∧ s.otherLaw = false ∧ protectedRepresentative s ∧
      seriousBreach.Holds s ∧ s.daysSinceKnown ≤ 60 ∧ s.withinYearOfBreach = true,
    exceptions := [ { source := cantonSource "čl. 60 st. 1", holds := fun s => s.parentalProtection = true } ],
    yields := yieldsToOther,
    deontic := .permission fun _ c => c.dismisses = true ∧ c.heard = true ∧ c.cantonalConsent = true }

/-- FBiH čl. 103 st. 1: no dismissal of a protected representative without the prior consent of the federal ministry
(or the court decision of st. 3). -/
def fbihConsent : Norm Situation Conduct :=
  { source := fbihSource "čl. 103 st. 1",
    enacted := 20160414,
    scope := fun s => s.otherLaw = false ∧ protectedRepresentative s,
    yields := yieldsToOther,
    deontic := .duty fun _ c => c.dismisses = true → c.federalConsent = true }

/-- A union representative in office at an employer in Kanton 10; the employer learned of the breach 20 days ago,
less than a year after it; no parental protection. -/
def witness : Situation :=
  { inCanton10 := true, otherLaw := false, unionRepresentative := true, inOffice := true, monthsSinceOffice := 0,
    daysSinceKnown := 20, withinYearOfBreach := true, parentalProtection := false }

/-- The cantonal ministry consented, the federal ministry was not asked; the worker was heard and is dismissed. -/
theorem collide (h : Determined [seriousBreach] witness) : Collide cantonDismissal fbihConsent witness := by
  refine ⟨⟨⟨rfl, rfl, ⟨rfl, Or.inl rfl⟩, h _ (List.mem_singleton.2 rfl), by decide, rfl⟩, ?_⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl rfl⟩,
    ⟨true, true, true, false⟩, ⟨rfl, rfl, rfl⟩, fun hc => by cases hc rfl⟩
  intro e he
  rw [List.mem_singleton.1 he]
  intro hp
  cases hp

/-- Different legal orders, and neither law gives way to the other. -/
theorem unsettled : ¬ Settled cantonDismissal fbihConsent ∧ ¬ Settled fbihConsent cantonDismissal :=
  unsettled_of_order_ne (fun h => by cases h) (fun h => h.2 rfl) (fun h => h.2 rfl)

/-- The same if čl. 1 of each law reached the other labour law too: the clauses then point both ways. -/
theorem unsettled_if_both_yield :
    let p := { cantonDismissal with yields := fun _ => True }
    let d := { fbihConsent with yields := fun _ => True }
    ¬ Settled p d ∧ ¬ Settled d p :=
  ⟨fun h => h.2 .express (Or.inl trivial), fun h => h.2 .express (Or.inl trivial)⟩

/-- In the witness, once the breach is determined to be serious, the cantonal law allows the dismissal with the
cantonal ministry's consent; the federal law forbids it without the federal ministry's. No rule reconciles them. -/
theorem conflict (h : Determined [seriousBreach] witness) : GenuineConflict cantonDismissal fbihConsent :=
  ⟨witness, collide h, unsettled⟩

end BihLaw.Findings.Bih1327CrossCheck
