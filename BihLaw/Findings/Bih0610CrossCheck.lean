import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-0610, cross-check (MH-693)

Second formalization, written without reading `BihLaw.Findings.Bih0610` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim in MH-693 (`scripts/show.py finding BIH-0610 --blind`) and
the text in
`corpus/fbih/pravilnik-o-nacinu-uplate-pripadnosti-i-raspodjele-javnih-prihoda-u-federaciji-bosne-i-hercegovine/`
(the Tax Administration's unofficial consolidation to 84/26; its `meta.json`: tač. 10.4–10.4.5 are the points
36/24 adds after 10.3, tač. 13 is word for word 54/20). The corpus cites tač. 10.4–10.4.5 as `čl. 10 st. 4` (the
deeper points are lines of 10.4).

**The texts** (Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u FBiH):

* tač. 10.4: "Način uplate javnih prihoda iz inostranstva, a koji pripadaju korisnicima u Federaciji iz tačke 1.2.
  ovog pravilnika vrši se na način propisan odredbama ovog pravilnika, na račune javnih prihoda i vrste javnih
  prihoda propisane ovim pravilnikom."
* tač. 10.4.1: "Platni nalog iz inostranstva sadrži sve elemente za uplatu javnih prihoda, a koji su sadržani i na
  platnom nalogu u zemlji."; tač. 10.4.2: the order "mora sadržavati elemente kao i platni nalog iz Uputstva o formi
  i sadržaju naloga za plaćanje …" mapped onto SWIFT and SEPA fields; tač. 10.4.3: "Prilikom uplate javnog prihoda
  Federacije koji se plaća u inostranstvu treba upisati BA39 (IBAN) ispred računa javnih prihoda koji su propisani
  ovim pravilnikom."; tač. 10.4.4: "Banke ne mogu prihvatati uplate iz inostranstva ukoliko nisu sva polja platnog
  naloga popunjena."
* tač. 10.4.5: "Obaveza po tač. 10.4. do 10.4.4. je u roku najduže šest (6) mjeseci od dana stupanja na snagu ovog
  pravilnika."
* tač. 13.3: "Ovaj Pravilnik stupa na snagu narednog dana od dana objavljivanja u "Službenim novinama Federacije
  BiH"."

**Dates.** 54/20 is the issue of 7 August 2020 (`meta.json` "published": the act list of Službene novine FBiH
54/20), so the rulebook entered into force on 8 August 2020 (tač. 13.3, `Date.addDays 1`). Six months from then
end on 8 February 2021 (`periodEnd`); six consecutive months have at most 184 days, and 184 days from 8 August 2020
are again 8 February 2021 (`periodEnd_eq_addDays`), so no count of the six months ends later. 36/24 is an issue
of 2024 (the gazette list of `meta.json`, `corpus/sources/fbih.md`); its exact day of entry into force (18 May
2024 in the claim, from a footnote of the consolidation that `corpus/` leaves out of the text) is not read here,
and the proof uses only that it falls in 2024 (`impossibleAt_of_in_force_2024`); the witness takes the claim's day.

**What complying means.** tač. 10.4.5 sets a time limit for meeting the obligations of tač. 10.4 to 10.4.4: the
addressee (a bank of the Federation receiving payments of public revenues from abroad, tač. 10.4.4; or a payer
paying them from abroad, tač. 10.4.1–10.4.3) meets them (`meets`) from a day (`startDay`) within the time limit.
What is possible: the obligations are those 36/24 wrote; before 36/24 entered into force there was no such
obligation to meet, so they are met from that day on (`amendmentInForce ≤ startDay`), as an alignment duty can be
met only once the rules to align with exist.

**The defect.** Such an addressee, on 36/24's entry into force, must have met the obligations by 8 February 2021
and can meet them only from a day of 2024: no conduct complies (`defect`).

**Reading.** tač. 10.4.5 is inserted into the rulebook, so "ovog pravilnika" is the rulebook 54/20, whose entry into
force tač. 13.3 fixes, as "ovog pravilnika" in tač. 10.4, 10.4.2 and 10.4.3, inserted by the same act, is the
rulebook whose accounts and revenue kinds a payment from abroad uses. Read as the entry into force of 36/24, the
duty is meetable (`amending_act_reading_meetable`), which very likely is what the Ministry meant. A third reading,
that the obligations last only six months (a sunset), would make them a dead letter since February 2021, not a
meetable duty either; it is not formalized. The finding rests on the text as written.
-/

namespace BihLaw.Findings.Bih0610CrossCheck

open BihLaw

/-- 54/20, the issue of 7 August 2020 (`meta.json` "published"). -/
def published54_20 : Date := ⟨2020, 8, 7⟩

/-- tač. 13.3: in force on the day after publication. -/
def inForce54_20 : Date := published54_20.addDays 1

theorem inForce54_20_eq : inForce54_20 = ⟨2020, 8, 8⟩ := by decide

/-- "u roku najduže šest (6) mjeseci od dana stupanja na snagu ovog pravilnika", read in the rulebook 54/20. -/
def periodEnd : Date := ⟨2021, 2, 8⟩

/-- 184 days, the most six consecutive months hold, end on the same day. -/
theorem periodEnd_eq_addDays : inForce54_20.addDays 184 = periodEnd := by decide +kernel

/-- The start of 2024: 36/24 entered into force on a day of that year or later. -/
def start2024 : Date := ⟨2024, 1, 1⟩

/-- An addressee of tač. 10.4–10.4.4 on the day they are inserted. -/
structure Situation where
  /-- a bank in the Federation that receives payments from abroad ("Banke ne mogu prihvatati uplate iz
  inostranstva", tač. 10.4.4) -/
  bankReceivingFromAbroad : Bool
  /-- a payer who pays from abroad ("Platni nalog iz inostranstva", tač. 10.4.1–10.4.3) -/
  payerFromAbroad : Bool
  /-- the payments are public revenues "koji pripadaju korisnicima u Federaciji iz tačke 1.2." -/
  revenuesOfFederationUsers : Bool
  /-- the day 36/24 entered into force, inserting tač. 10.4–10.4.5 -/
  amendmentInForce : Date

/-- What the addressee does: whether it meets the obligations of tač. 10.4–10.4.4, and from which day. -/
structure Conduct where
  meets : Bool
  startDay : Date

def pnu (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 54/20 … 84/26 (tač. 10.4–10.4.5 inserted by 36/24)", article }

/-- Complying with tač. 10.4.5 when the time limit ends on `p`: the obligations are met, from a day they exist on,
and within the time limit. -/
def CompliantBy (p : Date) (s : Situation) (c : Conduct) : Prop :=
  c.meets = true ∧ s.amendmentInForce ≤ c.startDay ∧ c.startDay ≤ p

/-- tač. 10.4.5 with the time limit ending on `p`. Conditions: a bank receiving, or a payer making, payments from
abroad of public revenues of users in the Federation (tač. 10.4, 1.2). No exception is written. -/
def dutyBy (p : Date) : Norm Situation Conduct :=
  { source := pnu "čl. 10 st. 4"
    scope := fun s => (s.bankReceivingFromAbroad = true ∨ s.payerFromAbroad = true) ∧
      s.revenuesOfFederationUsers = true
    deontic := .duty (CompliantBy p) }

/-- tač. 10.4.5 as written: six months from 54/20's entry into force. -/
def duty : Norm Situation Conduct := dutyBy periodEnd

/-- Every addressee is a case once 36/24 is in force after the time limit has ended. -/
theorem impossibleAt_of_after {p : Date} (s : Situation) (hp : p < s.amendmentInForce)
    (hs : (dutyBy p).scope s) : ImpossibleDutyAt (dutyBy p) s := by
  refine ⟨Norm.applies_of_no_exceptions rfl hs, ?_⟩
  intro c ⟨_, h1, h2⟩
  rw [Date.le_def] at h1 h2
  rw [Date.lt_def] at hp
  omega

/-- Any count of the six months (at most 184 days) and any day of entry into force of 36/24 in 2024 or later. -/
theorem impossibleAt_of_in_force_2024 {p : Date} (hp : p ≤ inForce54_20.addDays 184) (s : Situation)
    (h24 : start2024 ≤ s.amendmentInForce) (hs : (dutyBy p).scope s) : ImpossibleDutyAt (dutyBy p) s := by
  apply impossibleAt_of_after s _ hs
  rw [periodEnd_eq_addDays] at hp
  have e1 : periodEnd.key = 20210208 := rfl
  have e2 : start2024.key = 20240101 := rfl
  rw [Date.le_def] at hp h24
  rw [Date.lt_def]
  omega

/-- The witness: a bank in the Federation receiving payments of public revenues of the Federation from abroad,
on 36/24's entry into force (the claim's day; any day of 2024 serves). -/
def witness : Situation :=
  { bankReceivingFromAbroad := true, payerFromAbroad := false, revenuesOfFederationUsers := true,
    amendmentInForce := ⟨2024, 5, 18⟩ }

/-- tač. 10.4.5 as written is an impossible duty: the time limit ended on 8 February 2021, the obligations arose in
2024. -/
theorem defect : ImpossibleDuty duty :=
  ⟨witness, impossibleAt_of_in_force_2024 (by rw [periodEnd_eq_addDays]; try exact Nat.le_refl _) witness
    (by decide) ⟨Or.inl rfl, rfl⟩⟩

/-- The reading not taken: six months from 36/24's entry into force. Read so, the bank complies by meeting the
obligations from the day 36/24 enters into force. -/
theorem amending_act_reading_meetable {p : Date} (hp : witness.amendmentInForce ≤ p) :
    ¬ ImpossibleDutyAt (dutyBy p) witness := by
  intro ⟨_, hu⟩
  exact hu ⟨true, witness.amendmentInForce⟩ ⟨rfl, Nat.le_refl _, hp⟩

end BihLaw.Findings.Bih0610CrossCheck
