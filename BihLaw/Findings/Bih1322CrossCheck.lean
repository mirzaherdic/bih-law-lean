import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1322, cross-check (MH-1318)

Second formalization, written without reading `BihLaw.Findings.Bih1322` or the finding's explanation
(`docs/method/cross-check.md`), from the claim and the articles in `corpus/canton-10/zakon-o-radu/articles.jsonl` and
`corpus/fbih/zakon-o-radu/articles.jsonl` (26/16 with 89/18, 23/20, 44/22 and 39/24 applied, see its meta).

**Kanton 10**, čl. 72 st. 3-6: "Ukoliko ne postoji mogućnost da se radnik koji je bio privremeno spriječen za rad
dulje od šest mjeseci vrati na poslove na kojima je radio ili na druge odgovarajuće poslove, poslodavac ga može
rasporediti na druge poslove …"; "Ukoliko ne postoji mogućnost raspoređivanja iz stavka 3. ovoga članka, poslodavac
može, samo uz prethodnu suglasnost vijeća uposlenika, odnosno sindikata otkazati ugovor o radu radniku." A refused
consent goes to arbitration (st. 5); an employer not satisfied with the award may ask "da predmetnu suglasnost
nadomjesti sudska odluka" (st. 6).

**Federation**, čl. 72 st. 4: "Ukoliko ne postoji mogućnost raspoređivanja iz stava 3. ovog člana, poslodavac može,
nakon provedenih konsultacija sa vijećem zaposlenika, otkazati radniku ugovor o radu." St. 3 is the same as the
canton's. No consent, arbitration or court is mentioned.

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

* 'samo uz prethodnu suglasnost' forbids the dismissal without consent: a duty. An award for the employer and a
  court decision (st. 5, 6) are counted as consent, which only makes the duty easier to meet.
* The six months and the lack of other work bind both norms alike. The unfitness has ended ('bio … spriječen').
* The federal permission has carve-outs elsewhere: pregnancy and parental rights (čl. 60 st. 1), continuing
  unfitness from an injury at work (čl. 71 st. 1), changed working ability, where consent is needed (čl. 74 st. 1),
  and a union representative (čl. 103 st. 1). They are `exceptions`; the witness meets none.
* Illness is an unjustified reason for dismissal in both laws (čl. 98 tač. a). Čl. 72 st. 4 rests on the lack of
  work the worker can do after a long unfitness, so it is not that case.
* Without a works council the union has its powers (čl. 119 st. 2 in both). The council may be formed from 20
  workers in the canton and from 30 under the federal law (čl. 119 st. 1); the witness has 40 and a formed council,
  so nothing depends on that, nor on whether consent is needed where neither body exists.
-/

namespace BihLaw.Findings.Bih1322CrossCheck

open BihLaw

/-- A worker and employer in the Federation. -/
structure Situation where
  /-- the employment is in Kanton 10 -/
  inCanton10 : Bool
  /-- another law or a treaty provides otherwise (čl. 1 of both laws) -/
  otherLaw : Bool
  workers : Nat
  councilFormed : Bool
  /-- the past temporary unfitness lasted longer than six months (čl. 72 st. 3) -/
  unfitOverSixMonths : Bool
  /-- return to the former or other suitable work is possible (st. 3) -/
  returnPossible : Bool
  /-- assignment to other work by qualification and ability is possible (st. 3) -/
  assignmentPossible : Bool
  /-- pregnancy, maternity leave or the rights of čl. 63-65 (čl. 60 st. 1) -/
  parentalProtection : Bool
  /-- still unfit because of an injury at work or occupational disease (čl. 71 st. 1) -/
  workInjuryStillUnfit : Bool
  /-- established changed working ability (čl. 73, 74) -/
  changedAbility : Bool
  /-- union representative, in office or within six months after (čl. 103) -/
  unionRepresentative : Bool
  deriving Repr, DecidableEq

/-- What the employer does. -/
structure Conduct where
  dismisses : Bool
  /-- consultations with the works council were held first -/
  consulted : Bool
  /-- prior consent of the works council or the union -/
  consent : Bool
  /-- an arbitration award or court decision in place of a refused consent (K10 čl. 72 st. 5, 6) -/
  consentReplaced : Bool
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

/-- The case of čl. 72 st. 3 and 4, worded alike in both laws: unfit for longer than six months, no return to the
former or other suitable work, no assignment to other work. -/
def longUnfitNoWork (s : Situation) : Prop :=
  s.unfitOverSixMonths = true ∧ s.returnPossible = false ∧ s.assignmentPossible = false

/-- FBiH čl. 72 st. 4: "poslodavac može, nakon provedenih konsultacija sa vijećem zaposlenika, otkazati radniku
ugovor o radu", in the case of st. 3 and 4; with the carve-outs of čl. 60, 71, 74 and 103. -/
def fbihDismissal : Norm Situation Conduct :=
  { source := fbihSource "čl. 72 st. 4",
    enacted := 20160414,
    scope := fun s => s.otherLaw = false ∧ longUnfitNoWork s,
    exceptions :=
      [ { source := fbihSource "čl. 60 st. 1", holds := fun s => s.parentalProtection = true },
        { source := fbihSource "čl. 71 st. 1", holds := fun s => s.workInjuryStillUnfit = true },
        { source := fbihSource "čl. 74 st. 1", holds := fun s => s.changedAbility = true },
        { source := fbihSource "čl. 103 st. 1", holds := fun s => s.unionRepresentative = true } ],
    yields := yieldsToOther,
    deontic := .permission fun _ c => c.dismisses = true ∧ c.consulted = true }

/-- K10 čl. 72 st. 4: "može, samo uz prethodnu suglasnost vijeća uposlenika, odnosno sindikata otkazati": in the
same case a dismissal needs the prior consent, or what st. 5 and 6 put in its place. -/
def cantonConsent : Norm Situation Conduct :=
  { source := cantonSource "čl. 72 st. 4",
    enacted := 20220921,
    scope := fun s => s.inCanton10 = true ∧ s.otherLaw = false ∧ longUnfitNoWork s,
    yields := yieldsToOther,
    deontic := .duty fun _ c => c.dismisses = true → c.consent = true ∨ c.consentReplaced = true }

/-- An employer in Kanton 10 with 40 workers and a works council; a worker was unfit for eight months through an
ordinary illness and has recovered; there is no work to return or be assigned to; no special protection applies. -/
def witness : Situation :=
  { inCanton10 := true, otherLaw := false, workers := 40, councilFormed := true, unfitOverSixMonths := true,
    returnPossible := false, assignmentPossible := false, parentalProtection := false,
    workInjuryStillUnfit := false, changedAbility := false, unionRepresentative := false }

theorem fbih_applies : fbihDismissal.applies witness := by
  refine ⟨⟨rfl, rfl, rfl, rfl⟩, ?_⟩
  intro e he
  simp only [fbihDismissal, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl | rfl <;> (intro h; cases h)

/-- The employer consults the council, which opposes the dismissal, and dismisses. -/
theorem collide : Collide fbihDismissal cantonConsent witness :=
  ⟨fbih_applies, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl⟩,
    ⟨true, true, false, false⟩, ⟨rfl, rfl⟩, fun h => by rcases h rfl with h | h <;> cases h⟩

/-- Different legal orders, and neither law gives way to the other. -/
theorem unsettled : ¬ Settled fbihDismissal cantonConsent ∧ ¬ Settled cantonConsent fbihDismissal :=
  unsettled_of_order_ne (fun h => by cases h) (fun h => h.2 rfl) (fun h => h.2 rfl)

/-- The same if čl. 1 of each law reached the other labour law too: the clauses then point both ways. -/
theorem unsettled_if_both_yield :
    let p := { fbihDismissal with yields := fun _ => True }
    let d := { cantonConsent with yields := fun _ => True }
    ¬ Settled p d ∧ ¬ Settled d p :=
  ⟨fun h => h.2 .express (Or.inl trivial), fun h => h.2 .express (Or.inl trivial)⟩

/-- In the witness the federal law lets the employer dismiss after consulting the council; the cantonal law forbids
it without the council's or the union's prior consent. No rule reconciles them. -/
theorem conflict : GenuineConflict fbihDismissal cantonConsent :=
  ⟨witness, collide, unsettled⟩

end BihLaw.Findings.Bih1322CrossCheck
