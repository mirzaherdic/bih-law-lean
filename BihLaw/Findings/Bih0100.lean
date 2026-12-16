import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0100: limit of five companies for a supervisory board member: since 22/25 memberships within one group count as one (ZoB čl. 49 st. 4) vs every company counts (Odluka o saglasnostima čl. 6 st. 12)

Zakon o bankama (Službene novine Federacije BiH 27/17, 22/25, 59/26; the corpus's rebuild, no official
consolidated text; čl. 49 st. 4 as amended by 22/25 čl. 5) and the Agency's Odluka o uslovima i postupku
za izdavanje i odbijanje izdavanja saglasnosti za izbor odnosno imenovanje članova nadzornog odbora i
uprave banke i ukidanje izdatih saglasnosti (Službene novine Federacije BiH 90/17, not amended).
Formalized in MH-326.

The law: 'Član nadzornog odbora ne može biti lice koje je član nadzornog odbora ili uprave u više od pet
privrednih društava, shodno članu 48. stav (6) tačka e) ovog zakona, s tim da se članstvo unutar grupe
tretira kao članstvo u jednom pravnom licu, pri tome vodeći računa o procjeni raspoloživog vremena …'
(čl. 49 st. 4; 27/17 ended at 'ovog zakona.', 22/25 čl. 5 added the rest). The decision of 2017 keeps the
old count: 'Član nadzornog odbora treba biti spreman i u mogućnosti da u svakom trenutku posveti
dovoljno vremena …, što između ostalog znači da to lice ne može biti član nadzornog odbora ili uprave u
više od pet privrednih društava' (čl. 6 st. 12), and the Agency 'će odbiti zahtjev za izdavanje
prethodne saglasnosti … ako ocijeni: a) da kandidat … ne ispunjava uslove iz Zakona i ove odluke'
(čl. 6 st. 17 tač. a).

Modelling choices.
* Situation: a candidate for the supervisory board of a bank with its seat in FBiH (both acts' scope:
  ZoB čl. 1, Odluka čl. 1), by the seats he holds on supervisory boards or managements of companies:
  those in companies of one group (grupa društava, ZoB čl. 2 tač. p) and those in other companies, no
  two of which are in one group. Other cases (seats in several groups) are left out of the type, for
  both norms alike.
* Conduct: whether the Agency holds the candidate to be over the five-company limit, the ground on which
  it then refuses consent (Odluka čl. 6 st. 17 tač. a). Other grounds of refusal are not this conduct.
* The law's limit is a duty on how the limit is applied in both directions: a candidate over five legal
  persons is barred, and memberships within a group 'tretira se' as one, so a candidate over five
  companies but not over five legal persons so counted is not over the limit. The decision's limit, as
  written, counts companies.
* Both concern one limit: the law ties its own count to the same assessment of available time ('pri tome
  vodeći računa o procjeni raspoloživog vremena') that the decision's st. 12 spells out. The decision's
  bases in the law (ZoB čl. 48 st. 15: conditions of st. 4 on collective expertise, the procedure, the
  policy, reputation and experience) authorise no other count of seats; neither act has a clause by which
  one yields to the other.
* Priority: the law outranks the decision (`superior`), which decides but does not reconcile. A bylaw
  against its law: genuine (`unsettled_of_rank_ne`).
-/

namespace BihLaw.Findings.Bih0100

/-- A candidate for the supervisory board of an FBiH bank, by the seats (memberships of supervisory
boards or managements) he holds. -/
structure Candidate where
  /-- Seats in companies of one group (grupa društava, ZoB čl. 2 tač. p). -/
  groupSeats : Nat
  /-- Seats in other companies, no two of them in one group. -/
  otherSeats : Nat
  deriving Repr

/-- Conduct: the Agency holds the candidate to be over the five-company limit. -/
abbrev OverLimit := Bool

/-- Seats counted as the law counts them: the group as one legal person. -/
def legalPersons (c : Candidate) : Nat := (if c.groupSeats = 0 then 0 else 1) + c.otherSeats

/-- Seats counted company by company. -/
def companies (c : Candidate) : Nat := c.groupSeats + c.otherSeats

def zobSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o bankama",
    gazette := "Službene novine Federacije BiH 27/17, 22/25, 59/26", article }

def odlukaSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Odluka o uslovima i postupku za izdavanje i odbijanje izdavanja saglasnosti za izbor odnosno imenovanje članova nadzornog odbora i uprave banke i ukidanje izdatih saglasnosti",
    gazette := "Službene novine Federacije BiH 90/17", article }

/-- ZoB čl. 49 st. 4 (as amended by 22/25): "Član nadzornog odbora ne može biti lice koje je član
nadzornog odbora ili uprave u više od pet privrednih društava, shodno članu 48. stav (6) tačka e) ovog
zakona, s tim da se članstvo unutar grupe tretira kao članstvo u jednom pravnom licu, …"

Conditions encoded: a candidate for the supervisory board of an FBiH bank (the situation type).
Compliant: the candidate is held over the limit exactly when his seats, the group counted as one legal
person, are more than five. -/
def groupCountedOnce : Norm Candidate OverLimit :=
  { source := zobSource "čl. 49 st. 4"
    scope := fun _ => True
    deontic := .duty fun c over => (over = true ↔ 5 < legalPersons c) }

/-- Odluka o saglasnostima čl. 6 st. 12: "Član nadzornog odbora treba biti spreman i u mogućnosti da u
svakom trenutku posveti dovoljno vremena za ispunjavanje obaveza i odgovornosti iz nadležnosti nadzornog
odbora, što između ostalog znači da to lice ne može biti član nadzornog odbora ili uprave u više od pet
privrednih društava." With st. 17 tač. a: the Agency refuses consent to a candidate who 'ne ispunjava
uslove iz Zakona i ove odluke'.

Conditions encoded: a candidate for the supervisory board of an FBiH bank (the situation type).
Compliant: a candidate with seats in more than five companies is held over the limit. -/
def everyCompanyCounts : Norm Candidate OverLimit :=
  { source := odlukaSource "čl. 6 st. 12"
    scope := fun _ => True
    deontic := .duty fun c over => 5 < companies c → over = true }

/-- Witness: seats in four companies of one group and in two other companies. -/
def witness : Candidate := { groupSeats := 4, otherSeats := 2 }

theorem collide : Collide groupCountedOnce everyCompanyCounts witness :=
  ⟨Norm.applies_of_no_exceptions rfl trivial,
    Norm.applies_of_no_exceptions rfl trivial,
    fun over h => by
      have h₁ : over = true ↔ 5 < legalPersons witness := h.1
      have h₂ : 5 < companies witness → over = true := h.2
      have hc : 5 < companies witness := by decide
      have hl : ¬ 5 < legalPersons witness := by decide
      exact hl (h₁.mp (h₂ hc))⟩

/-- The witness in words: a candidate for the supervisory board of an FBiH bank sits on the boards of
four companies of one group and of two other companies. The law, since 22/25, counts the group as one
legal person: three, within the limit of five (ZoB čl. 49 st. 4). The Agency's decision of 2017 counts
six companies, over the limit, and the Agency must then refuse consent (Odluka čl. 6 st. 12, st. 17
tač. a). No ruling on the limit honours both. A bylaw against its law, neither yielding: the conflict is
genuine. -/
theorem conflict : GenuineConflict groupCountedOnce everyCompanyCounts :=
  ⟨witness, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0100
