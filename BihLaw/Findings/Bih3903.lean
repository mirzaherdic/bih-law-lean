import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-3903: a natural person fined up to 20.000 KM (FBiH Zakon o privrednim društvima čl. 371) vs at most 10.000 KM for a natural person (FBiH Zakon o prekršajima čl. 22 st. 5)

Formalized in MH-2599.

**"ZP"**: Zakon o prekršajima, Službene novine Federacije BiH 63/14, 19/25, in force 14. 8. 2014 (19/25 changed čl. 18, 56, 75 and 97 only).
* čl. 22 st. 5: 'Za prekršaj propisan zakonom novčana kazna može se propisati za fizičko lice do 10.000,00 KM, za odgovornu osobu u pravnom licu do 20.000,00 KM, a za pravno lice do 200.000,00 KM.' St. 6: up to 20.000 KM for 'osoba koja obavlja samostalnu poslovnu djelatnost - obrt'.
* čl. 12 st. 2: penalties only 'u granicama koje određuje ovaj zakon'. Čl. 113 st. 2: 'U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon.'
St. 5 is worded for the legislator; through čl. 113 st. 2 it meets the power to fine (`docs/method/conflicts--fines-and-penalties.md`). If it did not, nothing would collide (`no_conflict_if_ceiling_does_not_reach`).

**"ZPD"**: Zakon o privrednim društvima, Službene novine Federacije BiH 81/15, 75/21, published 21. 10. 2015, in force the next day (čl. 374).
* čl. 371 ('Kaznene odredbe za određena lica'): 'Za prekršaj bit će kažnjeno novčanom kaznom u iznosu od 50,00 KM do 20.000,00 KM lice koje: a) u društvu osnuje ili organizira osnivanje organizacija, ili provodi aktivnosti protivno odredbama člana 43. ovog zakona; b) ne obrazloži
  nepotpisivanje zapisnika ili neosnovano odbije potpisati zapisnik suprotno odredbama člana 241. ovog zakona.'
* čl. 241 st. 4: 'Zapisnik potpisuju predsjednik skupštine, zapisničar i lica koja ovjeravaju zapisnik.' St. 5: whoever of them refuses must give the reasons in writing.

**Whom čl. 371 fines.** 'Lice koje' is anyone. Čl. 368 fines the 'odgovorno lice', čl. 369 the members of the supervisory board and the secretary, čl. 370 the director and the management; čl. 371 names no function, and item a can be met by any worker. Its range is that of a responsible person
(ZP čl. 22 st. 4 and 5: 50 and 20.000 KM), which may suggest that such persons were meant; then nothing would collide (`no_conflict_if_responsible_persons_only`). The words do not say so. The witness is a worker without any function, so the doubt whether those who sign the minutes are responsible persons does not matter.

**Priority.** Two laws of the Federation. The ZPD is later, the clause of ZP čl. 113 st. 2 points to the ZP: the rules point opposite ways, which the method keeps as a finding (as BIH-1600, BIH-1995). If the clause did not reach later laws, the ZPD would prevail (`settled_if_clause_not_prospective`).

Conduct: the amount of the fine, where one is imposed. The range is a permission (ZP čl. 22 st. 3: the court fixes the amount). 50 to 10.000 KM honours both (`shared_amounts`).
-/

namespace BihLaw.Findings.Bih3903

open BihLaw BihLaw.Patterns

abbrev Fine := Qty .fening

/-- An offender on whom a fine is imposed. -/
structure Offender where
  naturalPerson : Bool
  /-- fined as 'odgovorna osoba u pravnom licu' -/
  responsible : Bool
  /-- fined as a person who runs a trade ('obrt', ZP čl. 22 st. 6) -/
  craftsman : Bool
  /-- ZPD čl. 371 tač. a -/
  foundsAgainstArt43 : Bool
  /-- one of those who sign the minutes (ZPD čl. 241 st. 4) -/
  signatory : Bool
  /-- ZPD čl. 371 tač. b: refuses to sign without ground, or gives no reasons -/
  refusesWithoutGround : Bool
  deriving Repr

/-- ZPD čl. 371. Conditions: any person who commits the offence of item a or b. Allowed: 50 to 20.000 KM. -/
def range : Norm Offender Fine :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o privrednim društvima",
        gazette := "Službene novine Federacije BiH 81/15, 75/21", article := "čl. 371" }
    enacted := 20151022
    scope := fun s => s.foundsAgainstArt43 = true ∨ (s.signatory = true ∧ s.refusesWithoutGround = true)
    deontic := .permission fun _ f => km 50 ≤ f ∧ f ≤ km 20000 }

/-- ZP čl. 22 st. 5 with čl. 12 st. 2 and 113 st. 2. Conditions: a natural person, fined neither as responsible person in a legal person (the same paragraph) nor as craftsman (st. 6). Compliant: at most 10.000 KM. It overrides contrary laws of the Federation (čl. 113 st. 2). -/
def ceiling : Norm Offender Fine :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima",
        gazette := "Službene novine Federacije BiH 63/14, 19/25", article := "čl. 22 st. 5" }
    enacted := 20140814
    scope := fun s => s.naturalPerson = true ∧ s.responsible = false ∧ s.craftsman = false
    overrides := fun src => src.jurisdiction = .fbih ∧ src.rank = .law ∧ src.act ≠ "Zakon o prekršajima"
    deontic := .duty fun _ f => f ≤ km 10000 }

/-- A worker with no function in the company who founds a club of the staff there. -/
def worker : Offender :=
  { naturalPerson := true, responsible := false, craftsman := false, foundsAgainstArt43 := true, signatory := false, refusesWithoutGround := false }

/-- The clause of čl. 113 st. 2 points to the ZP. -/
theorem clause_for_misdemeanour_law : PrevailsBy .express ceiling range :=
  Or.inr ⟨⟨rfl, rfl, by decide⟩, rfl, rfl⟩

/-- *Lex posterior* points to the ZPD. -/
theorem later_company_law : PrevailsBy .posterior range ceiling :=
  ⟨rfl, rfl, by decide, by decide, by decide⟩

theorem unsettled : ¬ Settled range ceiling ∧ ¬ Settled ceiling range :=
  ⟨fun h => h.2 .express clause_for_misdemeanour_law, fun h => h.2 .posterior later_company_law⟩

/-- The witness in words: a worker without any function founds a club of the staff in the company, which is no union, and is fined 15.000 KM. ZPD čl. 371 tač. a allows that amount; ZP čl. 22 st. 5 allows at most 10.000 KM for a natural person. -/
theorem conflict : GenuineConflict range ceiling :=
  ⟨worker,
    ⟨Norm.applies_of_no_exceptions rfl (Or.inl rfl), Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
      km 15000, ⟨by decide, by decide⟩, by show ¬ km 15000 ≤ km 10000; decide⟩,
    unsettled⟩

/-- The same for item b: a shareholder chosen to certify the minutes who refuses to sign without ground. -/
theorem collision_minutes : Collide range ceiling { worker with foundsAgainstArt43 := false, signatory := true, refusesWithoutGround := true } :=
  ⟨Norm.applies_of_no_exceptions rfl (Or.inr ⟨rfl, rfl⟩), Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    km 15000, ⟨by decide, by decide⟩, by show ¬ km 15000 ≤ km 10000; decide⟩

/-- Both laws allow 50 to 10.000 KM. -/
theorem shared_amounts (f : Fine) : (km 50 ≤ f ∧ f ≤ km 20000) ∧ f ≤ km 10000 ↔ km 50 ≤ f ∧ f ≤ km 10000 := by
  show (50 * 100 + 0 ≤ f.val ∧ f.val ≤ 20000 * 100 + 0) ∧ f.val ≤ 10000 * 100 + 0 ↔ 50 * 100 + 0 ≤ f.val ∧ f.val ≤ 10000 * 100 + 0
  omega

/-- Neither is the special law: the range also covers responsible persons, the ceiling every other offence. -/
theorem not_special : ¬ MoreSpecific range ceiling ∧ ¬ MoreSpecific ceiling range :=
  ⟨not_moreSpecific_of (t := { worker with responsible := true }) (Or.inl rfl) (fun h => Bool.noConfusion h.2.1),
    not_moreSpecific_of (t := { worker with foundsAgainstArt43 := false }) ⟨rfl, rfl, rfl⟩
      (fun h => h.elim (fun h => Bool.noConfusion h) (fun h => Bool.noConfusion h.1))⟩

/-! ## Readings not taken -/

/-- Čl. 371 for responsible persons in the company only. -/
def rangeResponsibleOnly : Norm Offender Fine :=
  { range with scope := fun s => range.scope s ∧ s.responsible = true }

theorem no_conflict_if_responsible_persons_only : ¬ GenuineConflict rangeResponsibleOnly ceiling :=
  fun ⟨_, h, _⟩ => Bool.false_ne_true (h.2.1.1.2.1.symm.trans h.1.1.2)

/-- The ceiling if it did not reach the power to fine (`reaches` false). -/
def ceilingIf (reaches : Bool) : Norm Offender Fine :=
  { ceiling with scope := fun s => ceiling.scope s ∧ reaches = true }

theorem no_conflict_if_ceiling_does_not_reach : ¬ GenuineConflict range (ceilingIf false) :=
  fun ⟨_, h, _⟩ => Bool.false_ne_true h.2.1.1.2

/-- Čl. 113 st. 2 not binding a later legislator. -/
def ceilingNoClause : Norm Offender Fine := { ceiling with overrides := fun _ => False }

theorem settled_if_clause_not_prospective : Settled range ceilingNoClause := by
  refine ⟨⟨.posterior, rfl, later_company_law⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact not_special.2 hp.2.2
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact Jurisdiction.noConfusion h.1
    · exact h

end BihLaw.Findings.Bih3903
