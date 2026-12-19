import BihLaw.Defects
import BihLaw.Temporal
import BihLaw.Findings.Bih0409

/-!
# BIH-0610: the duties on payments of public revenues from abroad to be met "u roku najduže šest (6) mjeseci od dana stupanja na snagu ovog pravilnika" (Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u FBiH tač. 10.4.5, inserted by 36/24), a period that ended three years before 36/24 wrote the duties

Federacija BiH, the Federal Ministry of Finance's Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u
Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 54/20 … 84/26; the Tax Administration's unofficial
consolidation to 84/26 in `corpus/`, MH-688), tač. 10.4 to 10.4.5 (the entry `čl. 10`, paragraph 4), which the amending
rulebook 36/24 added after tač. 10.3 (`meta.json`: "tač. 10.4-10.4.5 are the points 36/24 adds after 10.3").
Formalized in MH-690.

**The duties.** Tač. 10.4: "Način uplate javnih prihoda iz inostranstva, a koji pripadaju korisnicima u Federaciji iz
tačke 1.2. ovog pravilnika vrši se na način propisan odredbama ovog pravilnika, na račune javnih prihoda i vrste javnih
prihoda propisane ovim pravilnikom." 10.4.1: "Platni nalog iz inostranstva sadrži sve elemente za uplatu javnih
prihoda, a koji su sadržani i na platnom nalogu u zemlji." 10.4.2: the order "mora sadržavati elemente kao i platni
nalog iz Uputstva …", and "Kod uplata javnih prihoda, banke vrše unos informacija tačno onim redoslijedom kako slijedi"
(the SWIFT and SEPA fields). 10.4.3: "Prilikom uplate javnog prihoda Federacije koji se plaća u inostranstvu treba
upisati BA39 (IBAN) ispred računa javnih prihoda koji su propisani ovim pravilnikom." 10.4.4: "Banke ne mogu prihvatati
uplate iz inostranstva ukoliko nisu sva polja platnog naloga popunjena." 10.4.5: "Obaveza po tač. 10.4. do 10.4.4. je u
roku najduže šest (6) mjeseci od dana stupanja na snagu ovog pravilnika."

**The dates.** "Ovaj Pravilnik stupa na snagu narednog dana od dana objavljivanja u \"Službenim novinama Federacije
BiH\"." (tač. 13.3); 54/20 appeared on 7 August 2020 (the gazette's act list, `meta.json` `published`), so the rulebook
is in force from 8 August 2020 and six months from that day end on 8 February 2021 (`deadline_rulebook`). 36/24 appeared
on 17 May 2024 and entered into force on 18 May 2024 (the consolidation's footnote 2, in `corpus/` raw: "Objavljen u
\"Službenim novinama Federacije BiH\" 17.05.2024. godine – stupio na snagu 18.05.2024. godine"; MH-688 found the same
day of publication in the act list). Tač. 10.4 to 10.4.5 govern from 18 May 2024.

**The reading.** Text an amending act inserts into an act speaks as that act: in the rulebook, "ovog pravilnika" is the
Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda (tač. 1.1 "Ovim pravilnikom propisuju se …", 13.3
"Ovaj Pravilnik stupa na snagu …"), as BIH-0409, BIH-0597 and BIH-0598 read "ovog zakona" in inserted paragraphs
(`Reading.rulebook`). "U roku najduže šest (6) mjeseci" is the wording of a time limit within which an obligation is met
(the rulebook defers a duty in other words: "primjenjivat će se od 01.01.2021. godine", tač. 13.1). Read so, the six
months ended on 8 February 2021, more than three years before the duties existed. The other reading
(`Reading.amendingRulebook`) counts from 36/24's entry into force, to 18 November 2024; the duty is then meetable
(`amendingRulebook_meetable`). The finding rests on the first reading. A third reading, 10.4.5 as a deferral of the
duties' start (which, once run out, would only mean they apply at once), is not the one the words give and is not
modelled.

Modelling choices.
* **The addressee** is a bank in the Federation that receives payments of public revenues from abroad: the one 10.4.4
  names ("Banke"), and the one 10.4.2 binds ("banke vrše unos informacija"). 10.4.5 names none; the payer abroad of
  10.4.1 and 10.4.3 would give the same result.
* **The conduct** is the day from which the bank meets tač. 10.4 to 10.4.4 (accepts only complete orders, enters the
  fields in the order 10.4.2 gives). A bank that already did so before the points existed meets the time limit if it
  did so by its last day (`adaptedSince`); a bank that did not begins at the earliest when the points govern.
-/

namespace BihLaw.Findings.Bih0610

open BihLaw
open BihLaw.Findings.Bih0409 (not_between plusMonths)

/-- 54/20: the issue of 7 August 2020 (the gazette's act list), in force the next day (tač. 13.3). -/
def published54 : Date := ⟨2020, 8, 7⟩
def inForce54 : Date := published54.addDays 1
theorem inForce54_eq : inForce54 = ⟨2020, 8, 8⟩ := by decide

/-- 36/24: the issue of 17 May 2024, in force on 18 May 2024 (the consolidation's footnote 2). -/
def published36 : Date := ⟨2024, 5, 17⟩
def inForce36 : Date := ⟨2024, 5, 18⟩

/-- Which entry into force "od dana stupanja na snagu ovog pravilnika" in tač. 10.4.5 names. -/
inductive Reading where
  /-- the rulebook the point stands in (tač. 13.3): 8 August 2020 -/
  | rulebook
  /-- the amending rulebook 36/24 that inserted it: 18 May 2024 -/
  | amendingRulebook
  deriving DecidableEq

def start : Reading → Date
  | .rulebook => inForce54
  | .amendingRulebook => inForce36

/-- The last day of the six months, counted to the day of the same number in the sixth month. -/
def deadline (r : Reading) : Date := plusMonths (start r) 6

theorem deadline_rulebook : deadline .rulebook = ⟨2021, 2, 8⟩ := by decide
theorem deadline_amendingRulebook : deadline .amendingRulebook = ⟨2024, 11, 18⟩ := by decide

/-- A bank on a day. -/
structure Situation where
  /-- tač. 10.4.4: "Banke" -/
  bank : Bool
  /-- it receives payments of public revenues of the Federation from abroad (tač. 10.4) -/
  receivesFromAbroad : Bool
  /-- the day since which it already met tač. 10.4 to 10.4.4 before 36/24 entered into force, if it did -/
  adaptedSince : Option Date
  /-- the day of the situation -/
  day : Date

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 54/20, 55/20 (ispravka), 63/20, 88/20, 28/21, 56/21, 83/21, 1/22, 34/22, 57/22, 76/22, 93/22, 94/22, 10/23, 37/23, 81/23, 23/24, 36/24, 57/24, 80/24, 99/24, 29/25, 46/25, 74/25, 11/26, 48/26, 84/26",
    article }

/-- Tač. 10.4.5: "Obaveza po tač. 10.4. do 10.4.4. je u roku najduže šest (6) mjeseci od dana stupanja na snagu ovog
pravilnika."

Conditions encoded: the addressee is a bank receiving payments of public revenues from abroad (10.4, 10.4.2, 10.4.4),
on a day the points govern (from 36/24's entry into force, 18 May 2024; before, the rulebook had no such points). No
exception is written elsewhere.

Complying (conduct: the day from which the bank meets tač. 10.4 to 10.4.4): a practice already in place counts if it
began within the time limit; otherwise the bank meets them from a calendar day no later than the last day of the six
months and not before the points govern. -/
def meetAt (r : Reading) : Norm Situation Date :=
  { source := src "čl. 10 st. 4",
    enacted := 20240518,
    scope := fun s => s.bank = true ∧ s.receivesFromAbroad = true ∧ inForce36 ≤ s.day,
    deontic := .duty fun s d =>
      (∃ e, s.adaptedSince = some e ∧ e ≤ deadline r) ∨ (d.Valid ∧ d ≤ deadline r ∧ inForce36 ≤ d) }

/-- The point on the reading the finding rests on. -/
def meet : Norm Situation Date := meetAt .rulebook

/-- The witness: a bank in the Federation that receives payments of public revenues from abroad, on 18 May 2024, the
day 36/24 enters into force, which had not met tač. 10.4 to 10.4.4 before. The points govern it; complying would need
a day no later than 8 February 2021 and not before 18 May 2024, and no day is both. -/
def witness : Situation := { bank := true, receivesFromAbroad := true, adaptedSince := none, day := ⟨2024, 5, 18⟩ }

theorem defect : ImpossibleDuty meet := by
  refine (impossibleDuty_iff (n := meet) rfl).2
    ⟨witness, ⟨⟨rfl, rfl, by decide⟩, by simp [meet, meetAt]⟩, ?_⟩
  intro d h
  rcases h with ⟨e, he, _⟩ | ⟨_, h1, h2⟩
  · exact Option.noConfusion he
  · exact not_between (a := deadline .rulebook) (b := inForce36) (by decide) ⟨h1, h2⟩

/-- A bank that met the points' requirements of its own accord from a day after 8 February 2021 (say, from 2022) does
not meet the time limit either. -/
theorem defect_adapted_late : ImpossibleDuty meet := by
  refine (impossibleDuty_iff (n := meet) rfl).2
    ⟨{ witness with adaptedSince := some ⟨2022, 1, 1⟩ }, ⟨⟨rfl, rfl, by decide⟩, by simp [meet, meetAt]⟩, ?_⟩
  intro d h
  rcases h with ⟨e, he, hle⟩ | ⟨_, h1, h2⟩
  · cases he
    exact absurd hle (by decide)
  · exact not_between (a := deadline .rulebook) (b := inForce36) (by decide) ⟨h1, h2⟩

/-- Control: counted from 36/24's entry into force (to 18 November 2024), the duty can be met in every situation it
governs (meeting the points from 18 May 2024). -/
theorem amendingRulebook_meetable : ¬ ImpossibleDuty (meetAt .amendingRulebook) :=
  not_impossibleDuty_of_meetable (n := meetAt .amendingRulebook) rfl
    fun _ _ => ⟨inForce36, Or.inr ⟨by decide, by decide, by decide⟩⟩

end BihLaw.Findings.Bih0610
