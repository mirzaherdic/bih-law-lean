import BihLaw.Findings.Bih4104

/-!
# BIH-4109: the letter of expectation in an accreditation in Kanton Sarajevo: for a period of up to one year, set by the Ministry (accreditation rulebook 48/23 čl. 28 st. 1) vs for one year at the least and two at the most (state minimum standards 100/11, as amended by 26/19, Prilog)

Formalized in MH-3650. Periods are counted in months.

* Standards, Prilog, 'Izvještaj Komisije': the report should contain 'mišljenje o ishodu akreditacije i to: … b) upućivanje pisma očekivanja, na period od jedne do najduže dvije godine, u slučaju kada je
  više od polovine kriterija ocijenjeno kao u potpunosti ili znatno ispunjeno, a svi ostali kao djelimično ispunjeni'.
* Rulebook čl. 28 st. 1, for the same assessment: 'upućuje se pismo očekivanja za period do jedne godine, što se bliže određuje rješenjem Ministarstva.'

**The reading taken.** The standards fix what the outcome 'letter of expectation' is, its period included, for whoever gives that outcome, so for the Ministry's ruling too. Ground: the framework law has the
cantonal ministries make the 'postupak i rješenje o akreditaciji' in accordance with the Agency's standards (čl. 49 al. 6, 48 al. 1), and the Agency may go as far as having a ruling annulled that departs
from them (al. 7). It is an inference: the sentence itself stands in the list of what the commission's report contains.

**The readings not taken**, each a control. No words decide between them and the one taken:
* the sentence binds only the report (`no_collision_if_report_only`);
* 'treba', which opens the sentence on the report, is a recommendation (`no_collision_if_recommended`);
* 'do jedne godine' means one year, no less (`no_collision_if_exactly_one_year`); then nothing would be left for the ruling to set 'bliže';
* rulebook čl. 4 st. 2 ('Standardi i kriteriji koji se primjenjuju … određeni su Odlukom …') is a clause by which the rulebook gives way (`settled_if_rulebook_yields`). It is not taken: it says where the
  standards and criteria are found and not which text prevails.

**Dates.** The state wording is that of 26/19, in force from 8. 3. 2019; 36/26 left it alone. The rulebook is in force from 17. 11. 2023, čl. 28 only for procedures begun after that day where an institution is accredited (čl. 35 st. 1),
and its text is known only up to the amendments in 21/25 of 29. 5. 2025.
-/

namespace BihLaw.Findings.Bih4109

open BihLaw Bih4104

/-- The accreditation of an institution whose assessment is done. Months as in `Bih4104.ym`. -/
structure Assessment where
  /-- How many criteria were assessed. -/
  criteria : Nat
  /-- Assessed as fully or largely met. -/
  met : Nat
  /-- Assessed as partly met. -/
  partly : Nat
  /-- The procedure began after the rulebook entered into force. -/
  begunUnderRulebook : Bool
  /-- The month of the Ministry's ruling. -/
  ruling : Nat
  /-- The period, in months, that the commission's report proposes. -/
  proposed : Nat

/-- The result that leads to a letter in both texts: more than half fully or largely met, all the others, at least one, partly. -/
def Assessment.LetterCase (s : Assessment) : Prop := s.criteria < 2 * s.met ∧ 0 < s.partly ∧ s.met + s.partly = s.criteria

/-- What the Ministry sets: the period of the letter in months. -/
abbrev Period := Nat

def standardsSource : Source :=
  { jurisdiction := .state, rank := .bylaw
    act := "Odluka o normama kojima se određuju minimalni standardi u području visokog obrazovanja u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 100/11, 26/19, 36/26", article := "Prilog" }

/-- The state standards, quoted above. Condition: the result that leads to a letter, after 26/19. Compliant: from one to two years. -/
def oneToTwoYears : Norm Assessment Period :=
  { source := standardsSource
    enacted := 20190308
    scope := fun s => s.LetterCase ∧ ym 2019 4 ≤ s.ruling
    deontic := .duty fun _ m => 12 ≤ m ∧ m ≤ 24 }

/-- Rulebook čl. 28 st. 1, quoted above. Conditions: the same result, in a procedure the rulebook governs, while its text is known. Allowed: any period up to one year. -/
def upToOneYear : Norm Assessment Period :=
  { source := rulebookSource "čl. 28 st. 1"
    enacted := 20231117
    scope := fun s => s.LetterCase ∧ s.begunUnderRulebook = true ∧ rulebookFrom ≤ s.ruling ∧ s.ruling ≤ knownUntil
    deontic := .permission fun _ m => 0 < m ∧ m ≤ 12 }

/-- An institution assessed on 34 criteria, 20 of them fully or largely met and 14 partly; ruling of 1. 3. 2025 in a procedure begun in 2024. The report proposes one year. -/
def institution : Assessment :=
  { criteria := 34, met := 20, partly := 14, begunUnderRulebook := true, ruling := ym 2025 3, proposed := 12 }

theorem institution_letterCase : institution.LetterCase := by unfold Assessment.LetterCase; decide

/-- **Witness**: the Ministry sends that institution a letter for six months. The rulebook allows it; the standards want at least a year. -/
theorem conflict : GenuineConflict upToOneYear oneToTwoYears :=
  ⟨institution,
    ⟨Norm.applies_of_no_exceptions rfl ⟨institution_letterCase, rfl, by decide, by decide⟩,
      Norm.applies_of_no_exceptions rfl ⟨institution_letterCase, by decide⟩,
      6, by decide, by decide⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- Exactly the periods under one year are allowed by the one and barred by the other. -/
theorem clash_iff (m : Nat) : ((0 < m ∧ m ≤ 12) ∧ ¬ (12 ≤ m ∧ m ≤ 24)) ↔ 0 < m ∧ m < 12 := by omega

/-- A letter for exactly one year honours both. -/
theorem one_year_honours_both : (0 < 12 ∧ 12 ≤ 12) ∧ (12 ≤ 12 ∧ 12 ≤ 24) := by decide

/-! ## Controls -/

/-- The standards read as a rule on the commission's report only. -/
def reportOnly : Norm Assessment Period :=
  { oneToTwoYears with deontic := .duty fun s _ => 12 ≤ s.proposed ∧ s.proposed ≤ 24 }

/-- A report that keeps to the standards leaves the Ministry free. -/
theorem no_collision_if_report_only {s : Assessment} (h : 12 ≤ s.proposed ∧ s.proposed ≤ 24) : ¬ Collide upToOneYear reportOnly s := by
  rintro ⟨_, _, _, _, hn⟩
  exact hn h

/-- The standards read as a recommendation: one to two years may be given, nothing is ordered. -/
def recommended : Norm Assessment Period :=
  { oneToTwoYears with deontic := .permission fun _ m => 12 ≤ m ∧ m ≤ 24 }

theorem no_collision_if_recommended (s : Assessment) : ¬ Collide upToOneYear recommended s := fun h => h.2.2

/-- 'Do jedne godine' read as one year. -/
def exactlyOneYear : Norm Assessment Period :=
  { upToOneYear with deontic := .permission fun _ m => m = 12 }

theorem no_collision_if_exactly_one_year (s : Assessment) : ¬ Collide exactlyOneYear oneToTwoYears s := by
  rintro ⟨_, _, m, hm, hn⟩
  have hm' : m = 12 := hm
  subst hm'
  exact hn (show 12 ≤ 12 ∧ 12 ≤ 24 by decide)

/-- Rulebook čl. 4 st. 2 read as a clause by which the rulebook gives way to the standards. -/
def rulebookYields : Norm Assessment Period :=
  { upToOneYear with yields := fun src => src.act = standardsSource.act }

theorem settled_if_rulebook_yields : Settled oneToTwoYears rulebookYields := by
  have hne : rulebookYields.source.jurisdiction ≠ oneToTwoYears.source.jurisdiction := fun h => Jurisdiction.noConfusion h
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, fun β hp => ?_⟩
  cases β with
  | specialis => exact hne hp.1
  | posterior => exact hne hp.1
  | superior => exact hp.2 rfl
  | express => exact hp.elim id fun h => hne h.2.1

end BihLaw.Findings.Bih4109
