import BihLaw.Defeasible

/-!
# BIH-2356: record of a person of special benefit: only the twelve data of the instruction on the central record (rulebook 67/09 čl. 6 with Uputstvo 27/00 čl. 2 st. 3) vs further data (records rulebook 7/14 čl. 7): no genuine conflict

Formalized in MH-1772. **Rejected.**

* Rulebook 67/09 čl. 6 st. 1 (Council of Ministers, in force 26. 8. 2009): 'Evidencije lica koja su stekla državljanstvo Bosne i Hercegovine na osnovu odluka
  Vijeća ministara Bosne i Hercegovine vode se u skladu sa Uputstvom o vođenju centralne evidencije …'; st. 2: their data are entered in the central record.
* Uputstvo 27/00 čl. 2 st. 3: 'Osim podataka predviđenih ovim uputstvom u centralnu evidenciju se ne mogu unositi drugi podaci.' čl. 3 lists twelve.
* Records rulebook 7/14 (minister, in force 29. 1. 2014) čl. 2 tač. c: the Ministry keeps the record of acquisition for 'lica od naročite koristi za BiH'; čl. 7:
  that record 'sadrži sljedeće podatke: … pređašnje prezime i ime, spol, … prebivalište/boravište ako ga lice ima, … datum sticanja državljanstva …'.

**Does the Uputstvo still govern?** Nothing repeals it expressly. It gives way where a later act of the same rank regulates the same thing: the content of the
records of the persons in čl. 2 of the rulebook 7/14. What that rulebook does not touch (giving out data, persons outside its čl. 2) stays (BIH-2357, BIH-2360).

**Two readings, one result.**
1. *Two records* (`Records.two`): the central record, a 'knjiga državljana' (Uputstvo čl. 2 st. 1), and the electronic record of 7/14 (čl. 6). The ban of čl. 2 st. 3
   speaks of the central record only, so both are kept, each with its own data (`both_honoured`).
2. *One record* (`Records.one`): the contents collide (`collide_if_one`), and the later act prevails (`settled_if_one`). All are bylaws of state bodies; 67/09 was not
   issued under 7/14 nor 7/14 under 67/09. 67/09 is not narrower: čl. 2 of 7/14 lists three different groups of persons, tač. c names exactly these, and different
   facts in a list are compared one by one (`docs/method/conflicts.md`, "Two fine ranges for one act").

Not taken: comparing the whole of čl. 2, which makes 67/09 the narrower and earlier act (`conflict_if_list_whole`).
-/

namespace BihLaw.Findings.Bih2356

open BihLaw

/-- Data at issue. -/
inductive Datum where
  /-- any of the twelve data of the Uputstvo čl. 3 -/
  | listed (n : Fin 12)
  | sex
  | formerName
  | residence
  | dateOfAcquisition
  deriving DecidableEq, Repr

def Datum.inInstruction : Datum → Bool
  | .listed _ => true
  | _ => false

/-- The groups of persons of čl. 2 of the records rulebook. -/
inductive Group where
  /-- tač. a -/
  | treaty
  /-- tač. b -/
  | naturalised1992to2006
  /-- tač. c -/
  | specialBenefit
  deriving DecidableEq, Repr

/-- What the Ministry enters for the person in each record. -/
structure Entry where
  central : Datum → Bool
  acquisition : Datum → Bool

inductive Records where
  | one
  | two
  deriving DecidableEq, Repr

/-- 67/09 čl. 6 with Uputstvo čl. 2 st. 3 and čl. 3 (quoted above). Condition: a person of special benefit, admitted by the Council of Ministers. Compliant: the
central record has the twelve data and no other. -/
def twelveOnly : Norm Group Entry :=
  { source :=
      { jurisdiction := .state, rank := .bylaw,
        act := "Pravilnik o postupku prijema u državljanstvo Bosne i Hercegovine lica koja se smatraju od naročite koristi za Bosnu i Hercegovinu",
        gazette := "Službeni glasnik BiH 67/09", article := "čl. 6 (Uputstvo 27/00 čl. 2 st. 3, čl. 3)" }
    enacted := 20090826
    scope := fun g => g = .specialBenefit
    deontic := .duty fun _ c => ∀ d, c.central d = d.inInstruction }

def recordsRulebook : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravilnik o vođenju evidencija o sticanju i prestanku državljanstva Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 7/14", article := "čl. 2 tač. c, čl. 7" }

/-- 7/14 čl. 7 for the persons of čl. 2 tač. c (quoted above), for a person whose former name and residence exist. Compliant: the further data are in the record of
acquisition; on the reading `one` that is the central record. -/
def furtherData (r : Records) : Norm Group Entry :=
  { source := recordsRulebook
    enacted := 20140129
    scope := fun g => g = .specialBenefit
    deontic := .duty fun _ c =>
      c.acquisition .sex = true ∧ c.acquisition .formerName = true ∧ c.acquisition .residence = true ∧ c.acquisition .dateOfAcquisition = true ∧
        (r = .one → ∀ d, c.central d = c.acquisition d) }

/-- Two records: each has its own data and both acts are obeyed. -/
theorem both_honoured (g : Group) : ¬ Collide (furtherData .two) twelveOnly g := by
  intro ⟨_, _, h⟩
  exact h ⟨Datum.inInstruction, fun _ => true⟩ ⟨⟨rfl, rfl, rfl, rfl, fun e => nomatch e⟩, fun _ => rfl⟩

/-- One record: the contents do collide. -/
theorem collide_if_one : Collide (furtherData .one) twelveOnly .specialBenefit := by
  refine ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, ?_⟩
  intro c ⟨⟨hs, _, _, _, h⟩, ht⟩
  have h1 : c.central .sex = false := ht .sex
  rw [h rfl .sex, hs] at h1
  cases h1

/-- One record: the later rulebook of 2014 prevails and no rule points back. -/
theorem settled_if_one (r : Records) : Settled (furtherData r) twelveOnly := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by show ("Pravilnik o vođenju evidencija o sticanju i prestanku državljanstva Bosne i Hercegovine" : String) ≠ _; decide,
    by decide, by show 20090826 < 20140129; decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact hp.2.2.2.elim fun _ ⟨h1, h2⟩ => h2 h1
  | posterior => exact absurd hp.2.2.2.2 (by show ¬ 20140129 < 20090826; decide)
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨_, h, _⟩ | h
    · exact absurd h (by show ¬ Rank.Above .bylaw .bylaw; decide)
    · cases h
    · exact h
  | express => exact hp.elim id fun h => h.1

/-- The rejection, on either reading. -/
theorem not_genuine (r : Records) : ¬ GenuineConflict (furtherData r) twelveOnly :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl (settled_if_one r)) h

/-- The reading **not** taken: čl. 2 of 7/14 compared whole. -/
def furtherDataWhole : Norm Group Entry := { furtherData .one with scope := fun _ => True }

theorem conflict_if_list_whole : GenuineConflict furtherDataWhole twelveOnly := by
  refine ⟨.specialBenefit, ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl rfl, collide_if_one.2.2⟩, ?_⟩
  have h := unsettled_specialis_posterior (a := twelveOnly) (b := furtherDataWhole)
    ⟨rfl, rfl, fun _ _ => trivial, .treaty, trivial, fun e => nomatch e⟩
    ⟨rfl, rfl, by show ("Pravilnik o vođenju evidencija o sticanju i prestanku državljanstva Bosne i Hercegovine" : String) ≠ _; decide, by decide, by decide⟩
  exact ⟨h.2, h.1⟩

end BihLaw.Findings.Bih2356
