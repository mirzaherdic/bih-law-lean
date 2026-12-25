import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-1995: an employer, producer or importer who is a natural person, fined 4.000 to 15.000 KM (FBiH Zakon o zaštiti na radu čl. 84 st. 1) vs at most 10.000 KM for a natural person (FBiH Zakon o prekršajima čl. 22 st. 5)

Formalized in MH-1439.

**"ZP"**: Zakon o prekršajima, Službene novine Federacije BiH 63/14, 19/25, in force 14. 8. 2014 (19/25 changed čl. 18, 56, 75 and 97 only).
* čl. 22 st. 5: 'Za prekršaj propisan zakonom novčana kazna može se propisati za fizičko lice do 10.000,00 KM, …'; st. 6: for 'osoba koja obavlja samostalnu
  poslovnu djelatnost - obrt' up to 20.000,00 KM.
* čl. 22 st. 2 names safety at work and allows more, but only for fines set as a multiple or a percentage of an obligation or of the value of goods. Čl. 84 sets a range in KM.
* čl. 12 st. 2: bodies may prescribe penalties only 'u granicama koje određuje ovaj zakon'.
* čl. 113 st. 2: 'U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon.'
St. 5 is worded for the legislator; through čl. 113 st. 2 it meets the power to fine (`docs/method/conflicts.md`, "Čl. 113 of the FBiH misdemeanour law"). If it did
not, nothing would collide (`no_conflict_if_ceiling_does_not_reach`).

**"ZZNR"**: Zakon o zaštiti na radu, Službene novine Federacije BiH 79/20, in force 7. 11. 2020.
* čl. 84 st. 1: 'Novčanom kaznom od 4.000,00 do 15.000,00 KM kaznit će se za prekršaj: 1. poslodavac koji izrađuje tehničku dokumentaciju …, 2. poslodavac ako
  stavi u upotrebu sredstva za rad, koja podliježu obavezi periodičnih pregleda i ispitivanja, bez pribavljenog zapisnika, odnosno isprave …, 3. proizvođač i
  uvoznik radne opreme …, 4. proizvođač i uvoznik opasnih materija …'; st. 2 fines the responsible person in a legal person.
* čl. 3 st. 1 tač. a: 'poslodavac je pravno ili fizičko lice koje zapošljava jednog ili više radnika … Poslodavcem, u smislu ovog zakona, smatra se i
  poljoprivrednik …'.

**Does čl. 84 st. 1 cover a natural person? Yes.** By the law's own definition the 'poslodavac' is a legal or a natural person. Čl. 83 st. 3, 85 st. 3 and 86 st. 2
give 'poslodavac fizičko lice' a lower range for the offences of those articles; čl. 84 has no such paragraph, so the general range stays. That those
paragraphs say 'i' ('kaznit će se i poslodavac fizičko lice') may suggest that a first paragraph means legal persons; then čl. 84 would fine no natural
person and nothing would collide (`no_conflict_if_legal_persons_only`). The definition is express and the inference is not.

**The witness is a farmer**, whom čl. 3 names. A farmer is no craftsman: the Zakon o obrtu i srodnim djelatnostima (75/21) čl. 2 tač. f puts activities of
agriculture among the 'srodne djelatnosti', 'koje se ne smatraju obrtom', and ZP čl. 22 st. 6 names only 'obrt'.

**Priority.** Both are laws of the Federation. The ZZNR is later; the clause of ZP čl. 113 st. 2 is aimed at contrary laws and points to the ZP. The rules point
opposite ways, which `docs/method/conflicts.md` keeps as a finding (as BIH-1600). If the clause did not reach later laws, the ZZNR would prevail
(`settled_if_clause_not_prospective`).

Conduct: the amount of the fine, where one is imposed. The range is a permission: the court fixes the amount within it (ZP čl. 22 st. 3). A fine of 4.000 to
10.000 KM honours both (`shared_amounts`).
-/

namespace BihLaw.Findings.Bih1995

open BihLaw BihLaw.Patterns

abbrev Fine := Qty .fening

/-- The offences of ZZNR čl. 84 st. 1, by point. -/
inductive Offence where
  /-- tač. 1: technical documentation without the safety measures and the document -/
  | design
  /-- tač. 2: means of work put into use without the record of the periodic inspection -/
  | equipmentWithoutRecord
  /-- tač. 3: work or protective equipment without the document or the instructions -/
  | equipmentSuppliedWithoutPapers
  /-- tač. 4: dangerous materials without the instructions -/
  | dangerousMaterialWithoutInstructions
  | other
  deriving DecidableEq, Repr

/-- An offender on whom a fine is imposed. -/
structure Offender where
  /-- 'fizičko lice', not fined as the responsible person in a legal person (ZZNR čl. 84 st. 2) -/
  naturalPerson : Bool
  /-- runs a trade ('obrt') and is fined as such (ZP čl. 22 st. 6) -/
  craftsman : Bool
  /-- 'poslodavac' (ZZNR čl. 3 st. 1 tač. a) -/
  employer : Bool
  /-- 'proizvođač i uvoznik' of the goods in question -/
  producerOrImporter : Bool
  offence : Offence
  deriving Repr

/-- The offender is the person the point of čl. 84 st. 1 names. -/
def Offender.Named (s : Offender) : Prop :=
  match s.offence with
  | .design | .equipmentWithoutRecord => s.employer = true
  | .equipmentSuppliedWithoutPapers | .dangerousMaterialWithoutInstructions => s.producerOrImporter = true
  | .other => False

/-- ZZNR čl. 84 st. 1. Conditions: the offence of a point, by the person it names, legal or natural. Allowed: 4.000 to 15.000 KM. -/
def range : Norm Offender Fine :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti na radu",
        gazette := "Službene novine Federacije BiH 79/20", article := "čl. 84 st. 1" }
    enacted := 20201107
    scope := Offender.Named
    deontic := .permission fun _ f => km 4000 ≤ f ∧ f ≤ km 15000 }

/-- ZP čl. 22 st. 5 with čl. 12 st. 2 and 113 st. 2. Conditions: a natural person, not a craftsman fined as such (st. 6). Compliant: at most 10.000 KM. It
overrides contrary laws of the Federation (čl. 113 st. 2). -/
def ceiling : Norm Offender Fine :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima",
        gazette := "Službene novine Federacije BiH 63/14, 19/25", article := "čl. 22 st. 5" }
    enacted := 20140814
    scope := fun s => s.naturalPerson = true ∧ s.craftsman = false
    overrides := fun src => src.jurisdiction = .fbih ∧ src.rank = .law ∧ src.act ≠ "Zakon o prekršajima"
    deontic := .duty fun _ f => f ≤ km 10000 }

/-- A farmer who employs two workers and puts a machine into use without the record of its periodic inspection. -/
def farmer : Offender :=
  { naturalPerson := true, craftsman := false, employer := true, producerOrImporter := false, offence := .equipmentWithoutRecord }

/-- The clause of čl. 113 st. 2 points to the ZP. -/
theorem clause_for_misdemeanour_law : PrevailsBy .express ceiling range :=
  Or.inr ⟨⟨rfl, rfl, by decide⟩, rfl, rfl⟩

/-- *Lex posterior* points to the ZZNR. -/
theorem later_safety_law : PrevailsBy .posterior range ceiling :=
  ⟨rfl, rfl, by decide, by decide, by decide⟩

/-- The rules point opposite ways, so neither norm is settled over the other. -/
theorem unsettled : ¬ Settled range ceiling ∧ ¬ Settled ceiling range :=
  ⟨fun h => h.2 .express clause_for_misdemeanour_law, fun h => h.2 .posterior later_safety_law⟩

/-- The witness in words: a farmer with two workers puts a machine into use without the record of its periodic inspection and is fined 12.000 KM. ZZNR čl. 84
st. 1 tač. 2 allows that amount; ZP čl. 22 st. 5 allows at most 10.000 KM for a natural person. -/
theorem conflict : GenuineConflict range ceiling :=
  ⟨farmer,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      km 12000, ⟨by decide, by decide⟩, by show ¬ km 12000 ≤ km 10000; decide⟩,
    unsettled⟩

/-- Both laws allow 4.000 to 10.000 KM. -/
theorem shared_amounts (f : Fine) : (km 4000 ≤ f ∧ f ≤ km 15000) ∧ f ≤ km 10000 ↔ km 4000 ≤ f ∧ f ≤ km 10000 := by
  show (4000 * 100 + 0 ≤ f.val ∧ f.val ≤ 15000 * 100 + 0) ∧ f.val ≤ 10000 * 100 + 0 ↔ 4000 * 100 + 0 ≤ f.val ∧ f.val ≤ 10000 * 100 + 0
  omega

/-- The ZZNR is not the special law: its range also covers legal persons, and the ceiling every other offence. -/
theorem not_special : ¬ MoreSpecific range ceiling ∧ ¬ MoreSpecific ceiling range :=
  ⟨not_moreSpecific_of (t := { farmer with naturalPerson := false }) rfl (fun h => Bool.false_ne_true h.1),
    not_moreSpecific_of (t := { farmer with offence := .other }) ⟨rfl, rfl⟩ id⟩

/-! ## Readings not taken -/

/-- Čl. 84 st. 1 for legal persons only. -/
def rangeLegalOnly : Norm Offender Fine :=
  { range with scope := fun s => s.Named ∧ s.naturalPerson = false }

theorem no_conflict_if_legal_persons_only : ¬ GenuineConflict rangeLegalOnly ceiling :=
  fun ⟨_, h, _⟩ => Bool.false_ne_true (h.1.1.2.symm.trans h.2.1.1.1)

/-- The ceiling if it did not reach the power to fine (`reaches` false). -/
def ceilingIf (reaches : Bool) : Norm Offender Fine :=
  { ceiling with scope := fun s => ceiling.scope s ∧ reaches = true }

theorem no_conflict_if_ceiling_does_not_reach : ¬ GenuineConflict range (ceilingIf false) :=
  fun ⟨_, h, _⟩ => Bool.false_ne_true h.2.1.1.2

/-- Čl. 113 st. 2 not binding a later legislator. -/
def ceilingNoClause : Norm Offender Fine := { ceiling with overrides := fun _ => False }

/-- On that reading the later ZZNR prevails and the collision is no defect. -/
theorem settled_if_clause_not_prospective : Settled range ceilingNoClause := by
  refine ⟨⟨.posterior, rfl, later_safety_law⟩, ?_⟩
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

end BihLaw.Findings.Bih1995
