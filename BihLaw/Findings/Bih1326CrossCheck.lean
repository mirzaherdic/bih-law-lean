import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1326, cross-check (MH-1318)

Second formalization, written without reading `BihLaw.Findings.Bih1326` or the finding's explanation
(`docs/method/cross-check.md`), from the claim and the articles in `corpus/canton-10/zakon-o-radu/articles.jsonl` and
`corpus/fbih/zakon-o-radu/articles.jsonl` (26/16 with 89/18, 23/20, 44/22 and 39/24 applied, see its meta).

**Kanton 10**, čl. 163 st. 1: "Za obavljanje privremenih i povremenih poslova može se zaključiti ugovor o
obavljanju privremenih i povremenih poslova, pod uvjetima: a. da su privremeni i povremeni poslovi utvrđeni u
kolektivnom ugovoru ili u pravilniku o radu, b. da privremeni i povremeni poslovi ne predstavljaju poslove za koje
se zaključuje ugovor o radu na određeno ili neodređeno vrijeme, s punim ili nepunim radnim vremenom i da ne traju
dulje od 60 dana u tijeku kalendarske godine." An employer who acts against čl. 163 is fined (čl. 168 st. 1 item
68), so the conditions bind: a contract outside them is forbidden. The law has no rule on students.

**Federation**, čl. 166a (inserted by 39/24): st. 1 "Izuzetno od člana 166. … može se zaključiti ugovor … i sa
studentom, odnosno sa licem upisanim na akreditovanu visokoškolsku ustanovu …"; st. 2 "isključivo za poslove koji
nisu poslovi sa povećanim rizikom …, te za poslove za koje se kod poslodavca zaključuje ugovor o radu na određeno
vrijeme (sezonski i pomoćni poslovi), sa punim ili nepunim radnim vremenom"; st. 3 "najviše dva puta u toku jedne
kalendarske godine, na period koji može ukupno trajati najduže 180 dana u toku kalendarske godine"; st. 4 proof of
status; st. 5 the person "ne može biti mlađe od 18 niti starije od 26 godina".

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

* St. 2 is read cumulatively, its narrowest sense: no increased risk **and** work for which the employer concludes
  fixed-term contracts. The witness meets a wider reading too.
* "Izuzetno od člana 166." is an exception to the federal čl. 166, not to a cantonal law. Whether condition a. of
  čl. 166 (work set in the collective agreement or the rulebook) still binds a student contract is left open by the
  text: the permission requires it, and the witness meets it, so the conflict does not depend on it.
* The days of st. 3 and of the cantonal b. are both counted per calendar year. The cantonal limit is on the work,
  the federal one on the contracts of the person; with one contract the two counts are the same number.
* Two cantonal conditions fail independently: the days (`over_sixty_unlawful`) and the kind of work
  (`fixed_term_work_unlawful`).
-/

namespace BihLaw.Findings.Bih1326CrossCheck

open BihLaw

/-- Who contracts, and where. -/
structure Situation where
  /-- the work is in Kanton 10 -/
  inCanton10 : Bool
  /-- another law or a treaty provides otherwise (čl. 1 of both laws) -/
  otherLaw : Bool
  /-- a contract for temporary and occasional work is at issue -/
  temporaryOccasional : Bool
  /-- enrolled at an accredited higher-education institution (FBiH čl. 166a st. 1) -/
  student : Bool
  /-- proof of the status was delivered (st. 4) -/
  proofDelivered : Bool
  age : Nat
  deriving Repr, DecidableEq

/-- The contract concluded, with the year's totals including it. -/
structure Contract where
  /-- such contracts of the person in the calendar year -/
  contractsInYear : Nat
  /-- days in the calendar year, in total -/
  daysInYear : Nat
  /-- the work is set in the collective agreement or the rulebook on work -/
  setInAgreementOrRulebook : Bool
  /-- the employer concludes fixed-term employment contracts for this work (seasonal, auxiliary) -/
  fixedTermContractWork : Bool
  /-- the employer concludes contracts for an indefinite term for this work -/
  indefiniteContractWork : Bool
  increasedRisk : Bool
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

/-- FBiH čl. 166a st. 1-5: a contract with a student aged 18 to 26 with proof of status, for work without increased
risk for which fixed-term contracts are concluded, at most twice and 180 days in all in the calendar year. -/
def fbihStudent : Norm Situation Contract :=
  { source := fbihSource "čl. 166a st. 1-5",
    scope := fun s => s.otherLaw = false ∧ s.temporaryOccasional = true ∧ s.student = true ∧
      s.proofDelivered = true ∧ 18 ≤ s.age ∧ s.age ≤ 26,
    yields := yieldsToOther,
    deontic := .permission fun _ c => c.contractsInYear ≤ 2 ∧ c.daysInYear ≤ 180 ∧ c.increasedRisk = false ∧
      c.fixedTermContractWork = true ∧ c.setInAgreementOrRulebook = true }

/-- K10 čl. 163 st. 1: any contract for temporary and occasional work, whoever the person is, must meet a. and b. -/
def cantonLimits : Norm Situation Contract :=
  { source := cantonSource "čl. 163 st. 1",
    enacted := 20220921,
    scope := fun s => s.inCanton10 = true ∧ s.otherLaw = false ∧ s.temporaryOccasional = true,
    yields := yieldsToOther,
    deontic := .duty fun _ c => c.setInAgreementOrRulebook = true ∧ c.fixedTermContractWork = false ∧
      c.indefiniteContractWork = false ∧ c.daysInYear ≤ 60 }

/-- A student aged 20 with proof of status, and an employer in Kanton 10. -/
def witness : Situation :=
  { inCanton10 := true, otherLaw := false, temporaryOccasional := true, student := true, proofDelivered := true,
    age := 20 }

/-- One contract for 90 days of seasonal auxiliary work named in the rulebook, without increased risk. -/
def seasonal : Contract :=
  { contractsInYear := 1, daysInYear := 90, setInAgreementOrRulebook := true, fixedTermContractWork := true,
    indefiniteContractWork := false, increasedRisk := false }

theorem collide : Collide fbihStudent cantonLimits witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, by decide, by decide⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    seasonal, ⟨by decide, by decide, rfl, rfl, rfl⟩, fun h => absurd h.2.2.2 (by decide)⟩

/-- What the cantonal norm requires of a contract. -/
def cantonLawful (c : Contract) : Prop :=
  c.setInAgreementOrRulebook = true ∧ c.fixedTermContractWork = false ∧
    c.indefiniteContractWork = false ∧ c.daysInYear ≤ 60

/-- Days 61 to 180 are enough for the collision, whatever the work. -/
theorem over_sixty_unlawful (c : Contract) (h : 60 < c.daysInYear) : ¬ cantonLawful c :=
  fun hc => Nat.not_le_of_lt h hc.2.2.2

/-- Work for which fixed-term contracts are concluded is enough too, however short. -/
theorem fixed_term_work_unlawful (c : Contract) (h : c.fixedTermContractWork = true) : ¬ cantonLawful c :=
  fun hc => Bool.noConfusion (Eq.trans (Eq.symm h) hc.2.1)

/-- Different legal orders, and neither law gives way to the other. -/
theorem unsettled : ¬ Settled fbihStudent cantonLimits ∧ ¬ Settled cantonLimits fbihStudent :=
  unsettled_of_order_ne (fun h => by cases h) (fun h => h.2 rfl) (fun h => h.2 rfl)

/-- The same if čl. 1 of each law reached the other labour law too: the clauses then point both ways. -/
theorem unsettled_if_both_yield :
    let p := { fbihStudent with yields := fun _ => True }
    let d := { cantonLimits with yields := fun _ => True }
    ¬ Settled p d ∧ ¬ Settled d p :=
  ⟨fun h => h.2 .express (Or.inl trivial), fun h => h.2 .express (Or.inl trivial)⟩

/-- In the witness the federal law allows a 90-day contract with the student for seasonal auxiliary work; the
cantonal law forbids it by its length and by the kind of work. No rule reconciles them. -/
theorem conflict : GenuineConflict fbihStudent cantonLimits :=
  ⟨witness, collide, unsettled⟩

end BihLaw.Findings.Bih1326CrossCheck
