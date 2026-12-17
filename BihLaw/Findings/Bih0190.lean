import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0190: invalidity pension start, acquired from the day invalidity arises (FBiH ZPIO čl. 107 st. 1) vs recognised from the day invalidity is established (čl. 107 st. 2)

Zakon o penzijskom i invalidskom osiguranju (FBiH; Službene novine Federacije BiH 13/18, 90/21, 19/22, 47/24, 19/25,
6/26; not an official consolidated text, the corpus's consolidation). Čl. 83, 102, 107 and 112 are the 13/18 text; no
amending law changed them. Formalized in MH-460.

The norms. Čl. 107 (heading '(Momenat ostvarivanja prava na invalidsku penziju)') st. 1: 'Pravo na invalidsku penziju
osiguranik stiče od dana nastanka invalidnosti.' St. 2: 'Pravo na invalidsku penziju osiguraniku se priznaje od dana
utvrđivanja invalidnosti pod uslovom da je zahtjev za ostvarivanje prava podnio u roku od tri mjeseca od dana ispunjenja
uslova za ostvarivanje prava, a ukoliko je zahtjev za ostvarivanje prava podnio nakon isteka roka od tri mjeseca, pravo
na invalidsku penziju se priznaje od dana podnošenja zahtjeva za ostvarivanje prava i za tri mjeseca unazad.' Čl. 83:
'Pravo na starosnu i invalidsku penziju obezbjeđuje se nakon prestanka osiguranja.' Čl. 112: 'Penzija se isplaćuje od
dana ispunjenja uslova propisanih za sticanje penzije, ako je zahtjev podnijet u roku od tri mjeseca od dana ispunjenja
uslova, a ako je zahtjev podnijet po isteku tog roka, od dana podnošenja zahtjeva i za tri mjeseca unazad.'

The reading the finding rests on. 'Dan utvrđivanja invalidnosti' is the day the Institut establishes invalidity, the
day of its finding: the act uses 'utvrđuje' for exactly that act of the Institut ('Postojanje invalidnosti osiguranika
… utvrđuje Institut', čl. 102 st. 1; 'utvrđivanje invalidnosti osiguranika', čl. 102 st. 2), and st. 1 and st. 2 of
one article name two different days ('nastanka' / 'utvrđivanja'). The other reading, that 'dan utvrđivanja
invalidnosti' is the day of onset as the Institut's finding fixes it, makes the two paragraphs agree on every timely
request (`onset_reading_timely_agree`); it is supported by the parallel articles (čl. 106 and 108 give a timely
request the start day of their st. 1) and by a result of the date-of-finding reading that is hard to accept (a timely
applicant gets nothing for the months the Institut takes, while a late one gets three months before his request). A
third reading separates 'stiče' (the right arises) from 'priznaje' (it is recognised for payment), so that st. 1 fixes
no day of payment at all. The cross-check session must weigh both; neither is excluded by the text.

Why st. 2 is written as one norm. Its two clauses together cover every request, timely or late, so as one provision
its conditions equal those of st. 1, and neither is the narrower. Split into its clauses, each clause would be
narrower than st. 1 and *lex specialis* would leave st. 1 no case at all on the date-of-finding reading; a priority
rule that empties a whole paragraph of the same article is not a reconciling one (the argument by which BIH-0010 was
settled the other way). The finding's čl. 112, the general rule on payment, is settled under st. 2 by specialis
(`settled_over_112`): the genuine collision is within čl. 107.

Modelling choices.
* Situation: a request for a pension, with its kind; for an invalidity pension the day invalidity arose (as the
  Institut fixed it), the first day after insurance ended (čl. 83), the day of the Institut's finding, whether the
  request was filed within three months of the day the conditions were met, and the day three months before the
  request; for čl. 112 the day the conditions were met. Days are numbered from 1 January 2026.
* Čl. 83 is read into both paragraphs alike: no invalidity pension runs before the day after insurance ended
  (`max … dayAfterInsuranceEnds`). This keeps the witness clear of the RS question of BIH-0197.
* Conduct: the day from which the invalidity pension runs.
-/

namespace BihLaw.Findings.Bih0190

/-- The kinds of pension (čl. 39). -/
inductive Kind where
  | oldAge
  | invalidity
  | family
  deriving Repr, DecidableEq

/-- A request for a pension (days numbered from 1 January 2026). -/
structure Request where
  kind : Kind
  /-- The day invalidity arose, as the Institut's finding fixes it ('dan nastanka invalidnosti'). -/
  onsetDay : Nat
  /-- The first day after insurance ended (čl. 83). -/
  dayAfterInsuranceEnds : Nat
  /-- The day the Institut established invalidity (the day of its finding; čl. 102 st. 1). -/
  findingDay : Nat
  /-- The request was filed within three months of the day the conditions were met. -/
  timely : Bool
  /-- The day three months before the day of the request. -/
  threeMonthsBeforeRequest : Nat
  /-- The day the conditions of the pension were met (čl. 112). -/
  conditionsMetDay : Nat
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o penzijskom i invalidskom osiguranju",
    gazette := "Službene novine Federacije BiH 13/18, 90/21, 19/22, 47/24, 19/25, 6/26",
    article }

/-- čl. 107 st. 1: "Pravo na invalidsku penziju osiguranik stiče od dana nastanka invalidnosti.", read with čl. 83:
"Pravo na starosnu i invalidsku penziju obezbjeđuje se nakon prestanka osiguranja."

Conditions encoded: an invalidity pension. Compliant: the pension runs from the day invalidity arose, or from the day
after insurance ended if that is later. -/
def fromOnset : Norm Request Nat :=
  { source := src "čl. 107 st. 1"
    enacted := 20180301
    scope := fun r => r.kind = .invalidity
    deontic := .duty fun r start => start = max r.onsetDay r.dayAfterInsuranceEnds }

/-- čl. 107 st. 2 (quoted above), on the date-of-finding reading, read with čl. 83.

Conditions encoded: an invalidity pension (the paragraph's two clauses cover a timely and a late request). Compliant:
on a timely request the pension runs from the day of the Institut's finding, on a late one from three months before
the request; in both cases not before the day after insurance ended. -/
def fromFinding : Norm Request Nat :=
  { source := src "čl. 107 st. 2"
    enacted := 20180301
    scope := fun r => r.kind = .invalidity
    deontic := .duty fun r start =>
      start = max (if r.timely then r.findingDay else r.threeMonthsBeforeRequest) r.dayAfterInsuranceEnds }

/-- čl. 112 (quoted above).

Conditions encoded: any pension. Compliant: on a timely request the pension runs from the day the conditions were
met, on a late one from three months before the request. -/
def payment : Norm Request Nat :=
  { source := src "čl. 112"
    enacted := 20180301
    scope := fun _ => True
    deontic := .duty fun r start =>
      start = if r.timely then r.conditionsMetDay else r.threeMonthsBeforeRequest }

/-- The candidate's witness: a craftsman (čl. 12 tač. a) has a stroke on 2 March 2026 (day 60). He deregisters his
trade and his insurance ends on 31 March 2026, so the first day after it is 1 April (day 90). He files on 10 April
2026 (three months before: 10 January, day 9), within three months of 2 March and of 1 April. On 25 June 2026 (day
175) the Institut finds category I invalidity and puts its onset on 2 March 2026. -/
def witness : Request :=
  { kind := .invalidity, onsetDay := 60, dayAfterInsuranceEnds := 90, findingDay := 175, timely := true,
    threeMonthsBeforeRequest := 9, conditionsMetDay := 90 }

theorem collide : Collide fromOnset fromFinding witness :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    fun start ⟨h₁, h₂⟩ => by
      have e : max witness.onsetDay witness.dayAfterInsuranceEnds =
          max (if witness.timely then witness.findingDay else witness.threeMonthsBeforeRequest)
            witness.dayAfterInsuranceEnds := h₁.symm.trans h₂
      exact absurd e (by decide)⟩

/-- The witness in words: the insurer must fix one day from which the craftsman's invalidity pension runs. Čl. 107
st. 1, read with čl. 83, gives 1 April 2026 (onset on 2 March, insurance ended on 31 March); st. 2 gives 25 June 2026,
the day the Institut established invalidity, on a request filed in time. The arrears for April to June are owed under
one paragraph and not under the other. The two paragraphs belong to one article, have the same conditions (an
invalidity pension) and no clause on priority: no rule settles the collision. -/
theorem conflict : GenuineConflict fromOnset fromFinding :=
  ⟨witness, collide, unsettled_within_act rfl rfl (fun _ => Iff.rfl)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Čl. 107 st. 2 is strictly narrower than čl. 112 (an invalidity pension against every pension), so its
collision with the general rule on payment is settled for st. 2 by specialis. -/
theorem settled_over_112 : Settled fromFinding payment :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, ⟨{ witness with kind := .oldAge }, trivial, fun h => Kind.noConfusion h⟩⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- čl. 107 st. 2 on the onset reading ('dan utvrđivanja invalidnosti' the day of onset the Institut's finding
fixes), read with čl. 83. -/
def fromOnsetAsFound : Norm Request Nat :=
  { source := src "čl. 107 st. 2"
    enacted := 20180301
    scope := fun r => r.kind = .invalidity
    deontic := .duty fun r start =>
      start = max (if r.timely then r.onsetDay else r.threeMonthsBeforeRequest) r.dayAfterInsuranceEnds }

/-- On the onset reading the two paragraphs agree on every timely request: the collision rests on the
date-of-finding reading. (A late request still gets a later day under st. 2; there st. 2's late clause alone is the
narrower rule, and st. 1 keeps the timely requests.) -/
theorem onset_reading_timely_agree (r : Request) (ht : r.timely = true) :
    ¬ Collide fromOnset fromOnsetAsFound r := by
  intro ⟨_, _, hclash⟩
  apply hclash (max r.onsetDay r.dayAfterInsuranceEnds)
  refine ⟨rfl, ?_⟩
  show max r.onsetDay r.dayAfterInsuranceEnds =
    max (if r.timely then r.onsetDay else r.threeMonthsBeforeRequest) r.dayAfterInsuranceEnds
  rw [ht]
  rfl

end BihLaw.Findings.Bih0190
