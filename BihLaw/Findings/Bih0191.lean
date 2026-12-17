import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0191 (rejected): survivor's pension after a deceased pensioner, from the first day of the month after death (FBiH ZPIO čl. 108 st. 2) vs paid from the day the conditions are met (čl. 112)

Zakon o penzijskom i invalidskom osiguranju (FBiH; Službene novine Federacije BiH 13/18, 90/21, 19/22, 47/24, 19/25,
6/26; not an official consolidated text, the corpus's consolidation). Čl. 70, 108 and 112 are the 13/18 text,
unchanged by 90/21–6/26. Formalized in MH-460.

The norms. Čl. 108 (heading '(Momenat ostvarivanja prava na porodičnu penziju)') st. 2: 'Pravo na porodičnu penziju
iza umrlog korisnika prava član porodice stiče od prvog dana narednog mjeseca od dana smrti, pod uslovom da je zahtjev
za ostvarivanje prava podnesen u roku od tri mjeseca od dana ispunjenja uslova.' Čl. 112 (heading '(Isplata
penzija)'): 'Penzija se isplaćuje od dana ispunjenja uslova propisanih za sticanje penzije, ako je zahtjev podnijet u
roku od tri mjeseca od dana ispunjenja uslova, a ako je zahtjev podnijet po isteku tog roka, od dana podnošenja
zahtjeva i za tri mjeseca unazad.'

Why the candidate is rejected. The two fix different start days wherever the family member of a deceased pensioner
files in time and the conditions were met on a day that is not the first day of the month after death
(`collide_of`); the candidate's witness is a widow who turns 50 years after her husband's death (čl. 70 st. 6), and
the ordinary case, conditions met on the day of death, collides too. But čl. 108 st. 2 governs one kind of pension
(the family pension), after one kind of deceased (a pension beneficiary), on a timely request; čl. 112 governs every
pension on a timely request. Čl. 108 st. 2's conditions are strictly narrower, the two are provisions of one act, and
neither has a clause on priority: *lex specialis* settles the collision for čl. 108 st. 2 (`settled`). That is how
the act itself reads them: čl. 110 st. 3 gives the posthumous child's mother the same 'prvog dana narednog mjeseca od
dana smrti korisnika penzije', and čl. 118 st. 2 pays the deceased's own pension for the whole month of death, so the
family pension of čl. 108 st. 2 follows it without a gap or an overlap, which čl. 112's day of death would not.

What remains is not this pair. Once čl. 108 st. 2 prevails, the candidate's widow gets a family pension from the
month after the death, for years in which čl. 70 st. 6 says she has no right yet ('ima pravo na porodičnu penziju kad
navrši 50 godina života'). That collision is between čl. 108 st. 2 and čl. 70 st. 6, which this finding cites only for
its witness, and specialis does not settle it (the two provisions' conditions cross: čl. 70 st. 6 also covers the widow
of a deceased insured person who was not a beneficiary, čl. 108 st. 2 every family member). It is recorded as its own
candidate (BIH-0256), with the reading that čl. 108 st. 2 presupposes conditions met at the death as its main doubt.

Modelling choices.
* Situation: a request for a pension filed within three months of the day its conditions were met: the kind of
  pension, for a family pension whether the deceased was a pension beneficiary, the day the conditions were met and
  the first day of the month after the death, as day numbers (days from 1 January 2023). The late-request branches
  (čl. 108 st. 3, čl. 112 second clause) are left out of the type, for both norms alike.
* Conduct: the day from which the pension runs.
-/

namespace BihLaw.Findings.Bih0191

/-- The kinds of pension (čl. 39: old-age, invalidity, family). -/
inductive Kind where
  | oldAge
  | invalidity
  | family
  deriving Repr, DecidableEq

/-- A pension request filed within three months of the day the conditions were met. -/
structure Request where
  kind : Kind
  /-- For a family pension: the deceased was a pension beneficiary ('korisnik prava'), not an insured person. -/
  deceasedWasBeneficiary : Bool
  /-- The day the conditions of the pension were met (day number from 1 January 2023). -/
  conditionsMetDay : Nat
  /-- The first day of the month after the death (day number from 1 January 2023; used only for a family pension). -/
  firstDayAfterDeathMonth : Nat
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o penzijskom i invalidskom osiguranju",
    gazette := "Službene novine Federacije BiH 13/18, 90/21, 19/22, 47/24, 19/25, 6/26",
    article }

/-- čl. 108 st. 2: "Pravo na porodičnu penziju iza umrlog korisnika prava član porodice stiče od prvog dana narednog
mjeseca od dana smrti, pod uslovom da je zahtjev za ostvarivanje prava podnesen u roku od tri mjeseca od dana
ispunjenja uslova."

Conditions encoded: a family pension; the deceased was a pension beneficiary; the request was filed within three
months of the day the conditions were met (every `Request` is). Compliant: the pension runs from the first day of the
month after the death. -/
def afterDeceasedBeneficiary : Norm Request Nat :=
  { source := src "čl. 108 st. 2"
    enacted := 20180301
    scope := fun r => r.kind = .family ∧ r.deceasedWasBeneficiary = true
    deontic := .duty fun r start => start = r.firstDayAfterDeathMonth }

/-- čl. 112: "Penzija se isplaćuje od dana ispunjenja uslova propisanih za sticanje penzije, ako je zahtjev podnijet
u roku od tri mjeseca od dana ispunjenja uslova, …"

Conditions encoded: any pension; the request was filed within three months of the day the conditions were met
(every `Request` is). Compliant: the pension runs from the day the conditions were met. -/
def fromConditionsMet : Norm Request Nat :=
  { source := src "čl. 112"
    enacted := 20180301
    scope := fun _ => True
    deontic := .duty fun r start => start = r.conditionsMetDay }

/-- The candidate's witness: an old-age pensioner dies on 10 May 2023; his widow, 47 then, turns 50 on 3 February 2026
(day 1129) and files on 20 March 2026. The first day of the month after the death is 1 June 2023 (day 151). -/
def witness : Request :=
  { kind := .family, deceasedWasBeneficiary := true, conditionsMetDay := 1129, firstDayAfterDeathMonth := 151 }

/-- The two collide wherever the family member of a deceased pensioner files in time and the conditions were met on
another day than the first day of the month after the death. -/
theorem collide_of (r : Request) (hk : r.kind = .family) (hb : r.deceasedWasBeneficiary = true)
    (hne : r.firstDayAfterDeathMonth ≠ r.conditionsMetDay) :
    Collide afterDeceasedBeneficiary fromConditionsMet r :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨hk, hb⟩, Norm.applies_of_no_exceptions rfl trivial,
    fun _ ⟨h₁, h₂⟩ => hne (h₁.symm.trans h₂)⟩

theorem collide : Collide afterDeceasedBeneficiary fromConditionsMet witness :=
  collide_of witness rfl rfl (by decide)

/-- Čl. 108 st. 2 is strictly narrower: every request it covers čl. 112 covers, and an old-age pension request is
covered by čl. 112 only. -/
theorem more_specific : MoreSpecific afterDeceasedBeneficiary fromConditionsMet :=
  ⟨fun _ _ => trivial, ⟨{ witness with kind := .oldAge }, trivial, fun h => Kind.noConfusion h.1⟩⟩

/-- *Lex specialis* settles the collision for čl. 108 st. 2: one act, rank and legal order, čl. 108 st. 2 strictly
narrower, no clause saying otherwise. The rejection of BIH-0191, proved. -/
theorem settled : Settled afterDeceasedBeneficiary fromConditionsMet :=
  settled_specialis_within_act rfl rfl rfl more_specific (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine : ∀ r, ¬ GenuineConflictAt afterDeceasedBeneficiary fromConditionsMet r :=
  fun _ => not_genuine_of_settled (.inl settled)

end BihLaw.Findings.Bih0191
