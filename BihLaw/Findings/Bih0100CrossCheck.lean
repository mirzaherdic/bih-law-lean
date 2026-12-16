import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0100, cross-check (MH-327)

Second formalization, written without reading `BihLaw.Findings.Bih0100` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the texts in
`corpus/fbih/zakon-o-bankama/` (27/17, 22/25, 59/26) and
`corpus/fbih/odluka-o-uslovima-i-postupku-za-izdavanje-i-odbijanje-izdavanja-saglasnosti-za-izbor-odnosno-imenovanje-clanova-nadzornog-odbora-i-uprave-banke-i-ukidanje-izdatih-saglasnosti/`
(90/17, not amended).

**The provisions.** Zakon o bankama (Službene novine Federacije BiH 27/17, 22/25, 59/26):

* čl. 49 st. 4 (as replaced by 22/25 čl. 5): "Član nadzornog odbora ne može biti lice koje je član
  nadzornog odbora ili uprave u više od pet privrednih društava, shodno članu 48. stav (6) tačka e)
  ovog zakona, s tim da se članstvo unutar grupe tretira kao članstvo u jednom pravnom licu, pri tome
  vodeći računa o procjeni raspoloživog vremena …".
* čl. 2 tač. p: "Grupa društava je grupa koju čine matično društvo pravnog lica, njegova podređena
  društva i pridružena društva društava pravnog lica."
* čl. 51 st. 1: only a person with the Agency's prior consent may be appointed; st. 6 tač. a: the
  Agency refuses consent if the candidate does not meet the conditions of čl. 48.
* 22/25 entered into force on the eighth day after its publication of 26. 3. 2025 (its čl. 23), so on
  3. 4. 2025.

Odluka o uslovima i postupku za izdavanje i odbijanje izdavanja saglasnosti za izbor odnosno imenovanje
članova nadzornog odbora i uprave banke i ukidanje izdatih saglasnosti (Službene novine Federacije BiH
90/17), binding banks with their seat in FBiH (čl. 1):

* čl. 6 st. 12: "Član nadzornog odbora treba biti spreman i u mogućnosti da u svakom trenutku posveti
  dovoljno vremena …, što između ostalog znači da to lice ne može biti član nadzornog odbora ili uprave u
  više od pet privrednih društava."
* čl. 6 st. 17 tač. a: "Agencija će odbiti zahtjev za izdavanje prethodne saglasnosti za kandidate za
  članove nadzornog odbora banke ako ocijeni: a) da kandidat za člana nadzornog odbora ne ispunjava uslove
  iz Zakona i ove odluke".
* čl. 11: in force on the eighth day after publication (22. 11. 2017), so 30. 11. 2017.

**The collision.** A bank asks the Agency for prior consent for a candidate who sits on the supervisory
boards or managements of six companies, two of them in one group. Counted as čl. 49 st. 4 commands (the
group's memberships as one), that is five: the law's limit is not exceeded, and the law forbids treating
the candidate as over it. Counted as čl. 6 st. 12 of the decision words it (every company), it is six:
the condition of the decision is not met and čl. 6 st. 17 tač. a obliges the Agency to refuse. No
decision of the Agency on the limit honours both.

**Priority.** A law and a bylaw of the Federation: specialis and posterior do not reach across ranks, and
neither text yields to the other (čl. 6 st. 17 tač. a cites "uslove iz Zakona i ove odluke"
cumulatively, which is no yielding clause). Genuine (`unsettled_of_rank_ne`); the law prevails as the
higher norm (`law_prevails`), so st. 12 is unlawful where it counts group memberships separately.

**Readings.**

* "s tim da se članstvo unutar grupe tretira kao članstvo u jednom pravnom licu" is a mandatory rule of
  counting for the limit, addressed to whoever applies it, the Agency included: refusing consent because
  of a count that ignores it is applying the limit against the law. Modelled as a duty of the Agency not
  to refuse on the ground of the number of memberships where the group-counted number is at most five.
* "pri tome vodeći računa o procjeni raspoloživog vremena" is read as the separate assessment of time
  (čl. 48 st. 6 tač. d), which the Agency may still make; a refusal on that ground is a different
  conduct, not modelled for either norm. Only the refusal on the number of memberships is.
* The decision's "više od pet privrednih društava" counts every company: it has no group rule, and the
  law's own text shows that counting a group as one needs an express fiction ("tretira kao"). A reading
  of the 2017 decision in conformity with the 2025 law would remove the collision; it is not what the
  decision says.
* "Grupa" is read with čl. 2 tač. p of the law (a parent, its subsidiaries and associates).
* The situation is a request for prior consent for a candidate of a bank with its seat in FBiH; other
  conditions of eligibility are left out, for both norms alike.
-/

namespace BihLaw.Findings.Bih0100CrossCheck

open BihLaw

/-- A request for the Agency's prior consent to a candidate for a bank's supervisory board. -/
structure Situation where
  /-- the bank has its seat in FBiH and the Agency's licence (decision čl. 1; ZoB čl. 2 tač. a) -/
  fbihBank : Bool
  /-- the Agency decides on a request for prior consent for a supervisory board candidate (ZoB čl. 51,
  decision čl. 6) -/
  consentRequested : Bool
  /-- the number of companies on whose supervisory board or management the candidate sits, each counted -/
  memberships : Nat
  /-- the same number with the memberships within one group counted as one (ZoB čl. 49 st. 4) -/
  countedByGroup : Nat
  deriving Repr, DecidableEq

/-- What the Agency does about the five-company limit. -/
structure Conduct where
  /-- it refuses consent on the ground that the candidate sits on more than five companies' organs -/
  refuseForMemberships : Bool
  deriving Repr, DecidableEq

def zobSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o bankama",
    gazette := "Službene novine Federacije BiH 27/17, 22/25, 59/26", article }

def odlukaAct : String :=
  "Odluka o uslovima i postupku za izdavanje i odbijanje izdavanja saglasnosti za izbor odnosno " ++
  "imenovanje članova nadzornog odbora i uprave banke i ukidanje izdatih saglasnosti"

def odlukaSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := odlukaAct,
    gazette := "Službene novine Federacije BiH 90/17", article }

/-- ZoB čl. 49 st. 4: "… ne može biti lice koje je član nadzornog odbora ili uprave u više od pet
privrednih društava, … s tim da se članstvo unutar grupe tretira kao članstvo u jednom pravnom licu".
Conditions: a supervisory board candidate of an FBiH bank before the Agency; with group memberships
counted as one, at most five companies. Duty: do not treat the candidate as over the limit (no refusal
on the number of memberships). -/
def lawLimit : Norm Situation Conduct :=
  { source := zobSrc "čl. 49 st. 4",
    enacted := 20250403,
    scope := fun s => s.fbihBank = true ∧ s.consentRequested = true ∧ s.countedByGroup ≤ 5,
    deontic := .duty fun _ c => c.refuseForMemberships = false }

/-- Decision čl. 6 st. 12 with st. 17 tač. a: the candidate "ne može biti član nadzornog odbora ili
uprave u više od pet privrednih društava"; "Agencija će odbiti zahtjev … ako ocijeni: a) da kandidat …
ne ispunjava uslove iz Zakona i ove odluke". Conditions: a supervisory board candidate of an FBiH bank
before the Agency; more than five companies, each counted. Duty: refuse. -/
def decisionLimit : Norm Situation Conduct :=
  { source := odlukaSrc "čl. 6 st. 12, st. 17 tač. a",
    enacted := 20171130,
    scope := fun s => s.fbihBank = true ∧ s.consentRequested = true ∧ 5 < s.memberships,
    deontic := .duty fun _ c => c.refuseForMemberships = true }

/-- The witness: six companies, two of them in one group, so five counted as the law counts. -/
def witness : Situation :=
  { fbihBank := true, consentRequested := true, memberships := 6, countedByGroup := 5 }

theorem collide : Collide lawLimit decisionLimit witness := by
  refine ⟨⟨⟨rfl, rfl, by decide⟩, ?_⟩, ⟨⟨rfl, rfl, by decide⟩, ?_⟩, ?_⟩
  · intro e he; cases he
  · intro e he; cases he
  · intro c ⟨h1, h2⟩
    have h1 : c.refuseForMemberships = false := h1
    have h2 : c.refuseForMemberships = true := h2
    rw [h1] at h2
    cases h2

theorem unsettled : ¬ Settled lawLimit decisionLimit ∧ ¬ Settled decisionLimit lawLimit :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The law is applied where they collide: it is the higher norm of one legal order. -/
theorem law_prevails : Prevails lawLimit decisionLimit witness :=
  (superior_beats_posterior (a := lawLimit) (b := decisionLimit) rfl (by decide) (fun h => h)
    (fun h => h) collide.1 collide.2.1).2

/-- A bank asks for consent for a candidate who sits on the organs of six companies, two of them in one
group. ZoB čl. 49 st. 4 counts the group as one, so five, within the limit; decision čl. 6 st. 12 counts
six and st. 17 tač. a obliges the Agency to refuse. A law against an older bylaw that was not aligned
with it: no reconciling rule decides it. -/
theorem conflict : GenuineConflict lawLimit decisionLimit :=
  ⟨witness, collide, unsettled⟩

end BihLaw.Findings.Bih0100CrossCheck
