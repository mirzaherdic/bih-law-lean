import BihLaw.Findings.Bih2396

/-!
# BIH-2399: fine for a legal person from 200 KM (state Zakon o zaštiti i dobrobiti životinja čl. 42 st. 1), and from 30 KM for a legal person that keeps an animal (čl. 41) vs not less than 500 KM (state Zakon o prekršajima čl. 19 st. 2)

Formalized in MH-1810. The situation type, the limits of čl. 19 of the state Zakon o prekršajima ("ZP"; Službeni glasnik BiH 41/07, 18/12, 36/14,
81/15, 65/20, quoted there), the decision that they reach the power to fine under an older law, with its grounds, and the control for the other
reading (`no_conflict_if_legislator_only`) are in `BihLaw.Findings.Bih2396`.

**The animal welfare law**: Zakon o zaštiti i dobrobiti životinja, Službeni glasnik BiH 25/09, 9/18 (25/09 published 31. 3. 2009, in force on the
eighth day, čl. 44; 9/18 changed čl. 9 and 43 only).
* čl. 42 st. 1: 'Novčanom kaznom u iznosu od 200,00 KM do 200.000,00 KM kaznit će se za prekršaj pravno lice ako: …'
* čl. 41: 'Novčanom kaznom u iznosu od 30,00 KM do 10.000,00 KM kaznit će se za prekršaj imalac životinje ako: …'
* čl. 2 tač. e: 'imalac ili vlasnik životinje je fizičko ili pravno lice koje je vlasnik životinje, ili bilo koje drugo lice …'

**Dates.** The 500 KM of ZP čl. 19 st. 2 were written by 36/14 (in force 20. 5. 2014); the 200 KM of 41/07 were the limit when the animal welfare
law was adopted, and its čl. 42 kept to them. The limit is dated by the amendment that wrote it (`docs/method/conflicts.md`, "The limits of the
state misdemeanour law"). Dated by 41/07, the animal welfare law would be the later and the narrower one and the pair settled
(`settled_if_dated_2007`).

**Priority.** One legal order, one rank, no clause on either side; the animal welfare law is narrower and earlier than 36/14: unsettled. Čl. 41
reaches natural and legal persons and st. 2 of ZP čl. 19 has a figure for each, so čl. 41 is compared whole with st. 2 whole (`conflict_keeper`),
and its case of legal persons with the figure for legal persons (`conflict_keeper_by_class`); the result is the same.
-/

namespace BihLaw.Findings.Bih2399

open BihLaw BihLaw.Patterns BihLaw.Findings.Bih2396

def animalSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zaštiti i dobrobiti životinja",
    gazette := "Službeni glasnik BiH 25/09, 9/18", article := article }

/-- Čl. 42 st. 1 (quoted above). Conditions: a legal person, an offence of st. 1. -/
def cl42 : Norm Case Fine :=
  fineRange (animalSource "čl. 42 st. 1") 20090408 (fun o => o = .legal) .animal42 200 200000

/-- Čl. 41 with čl. 2 tač. e (quoted above). Conditions: the keeper of an animal, whether a natural or a legal person; an offence of čl. 41. -/
def cl41 : Norm Case Fine :=
  fineRange (animalSource "čl. 41") 20090408 (fun o => o = .natural ∨ o = .trader ∨ o = .legal) .animal41 30 10000

/-- A legal person that committed an offence of čl. 42 st. 1. -/
def witness : Case := { offender := .legal, provision := .animal42, taxOrCustoms := false }

/-- A legal person that keeps an animal and committed an offence of čl. 41. -/
def keeper : Case := { offender := .legal, provision := .animal41, taxOrCustoms := false }

theorem narrower : MoreSpecific cl42 floor :=
  ⟨fun _ _ => trivial, { witness with provision := .otherLaw }, trivial, fun h => Provision.noConfusion h.2⟩

/-- The witness in words: a legal person acts against čl. 4 (čl. 42 st. 1 tač. b) and is fined 200 KM, the least amount of the range and the only one
a misdemeanour order may impose (ZP čl. 27 st. 2). Čl. 42 st. 1 allows it; under ZP čl. 19 st. 2 a legal person's fine is at least 500 KM. -/
theorem conflict : GenuineConflict cl42 floor :=
  genuine_of_earlier_special (c := witness)
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl trivial, km 200, by decide, by decide⟩
    rfl rfl (by decide) (by decide) (by decide) narrower

/-- The same for čl. 41: a firm that keeps an animal and does not do its duties of čl. 5 (čl. 41 tač. c) is fined 30 KM. -/
theorem conflict_keeper : GenuineConflict cl41 floor :=
  genuine_of_earlier_special (c := keeper)
    ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inr (Or.inr rfl), rfl⟩, Norm.applies_of_no_exceptions rfl trivial, km 30, by decide, by decide⟩
    rfl rfl (by decide) (by decide) (by decide)
    ⟨fun _ _ => trivial, { keeper with provision := .otherLaw }, trivial, fun h => Provision.noConfusion h.2⟩

/-- Čl. 41 for legal persons alone. -/
def cl41Legal : Norm Case Fine := { cl41 with scope := fun c => c.offender = .legal ∧ c.provision = .animal41 }

/-- ZP čl. 19 st. 2 for legal persons alone. -/
def floorLegal : Norm Case Fine := { floor with scope := fun c => c.offender = .legal }

theorem conflict_keeper_by_class : GenuineConflict cl41Legal floorLegal :=
  genuine_of_earlier_special (c := keeper)
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl, km 30, by decide, by decide⟩
    rfl rfl (by decide) (by decide) (by decide)
    ⟨fun _ h => h.1, { keeper with provision := .otherLaw }, rfl, fun h => Provision.noConfusion h.2⟩

/-- If ZP čl. 19 st. 2 were dated by 41/07, the animal welfare law would be both later and narrower: settled. -/
theorem settled_if_dated_2007 : Settled cl42 { floor with enacted := 20070612 } := by
  refine ⟨⟨.specialis, rfl, rfl, rfl, narrower⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact hp.2.2.2.elim fun t h => h.2 trivial
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | express => exact hp.elim id (fun h => h.1)
  | superior =>
    rcases hp.1 with h | h | h
    · exact Rank.above_ne h.2 rfl
    · exact Rank.noConfusion h.2.1
    · exact h

end BihLaw.Findings.Bih2399
