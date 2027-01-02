import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2517: pay of the staff of the Secretariat of the High Judicial and Prosecutorial Council whom the judicial pay law does not name: by decision of the Council (čl. 15 st. 8) vs by the grades of the pay law

Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine (unofficial consolidation of January 2025); Zakon o plaćama i
naknadama u institucijama Bosne i Hercegovine (unofficial consolidation to 30/25, 41/26 applied). Formalized in MH-1878.
**Rejected**: either the pay law excludes these employees, or it says that the earlier rule does not apply against it.

The provisions.
* Council law čl. 15 st. 8: 'Vijeće, u dogovoru s Vijećem ministara Bosne i Hercegovine, odlučuje o plaćama uposlenika
  Sekretarijata koji nisu pomenuti u Zakonu o plaćama i drugim naknadama u sudskim i tužilačkim institucijama na nivou Bosne i
  Hercegovine.' The text of 25/04 (in force 1 June 2004).
* Pay law čl. 1: pay in the institutions financed from the budget, 'izuzev plaća i naknada sudija, tužilaca i određenih
  kategorija stručnog osoblja u pravosudnim institucijama koje se uređuju posebnim zakonom'. Čl. 24: a clerk with secondary
  education (C3) 1,69 to 1,79. Čl. 56 st. 1 tač. a: a pay decision not based on the law is an offence.
* Pay law čl. 58: until its bylaws, 'postojeći zakoni … kojima su uređena pitanja obračuna plaća i naknada u institucijama
  Bosne i Hercegovine' apply 'ako nisu u suprotnosti s ovim zakonom'. Čl. 59 st. 2: from 2009 'isključivo' by its grades.

Reading. Two readings of čl. 1 are open, and neither leaves a conflict. (a) 'Posebnim zakonom' means a law that sets the pay
itself, the judicial pay law: čl. 15 st. 8 speaks of exactly those it does not name, so the pay law covers them, and čl. 58
stops the earlier čl. 15 st. 8 where its decision is contrary to the grades (`not_genuine`; an inference, as in BIH-2516,
written as an `Exception`). (b) 'Posebnim zakonom' includes the Council law: then the pay law does not cover them
(`no_collision_if_excluded`). Inside the grades the Council's decision meets both (`no_collision_within_grade`).

Not checked: the judicial pay law of the state is not in `corpus/`, so the clerk is taken as one it does not name.
Reading not taken: (a) without čl. 58, the earlier special against the later general law (`conflict_without_clause`).
-/

namespace BihLaw.Findings.Bih2517

open BihLaw

/-- Who employs the person. -/
inductive Employer where
  | councilSecretariat | otherInstitution | outsideInstitutions
  deriving DecidableEq, Repr

/-- One employee's pay. Coefficients in hundredths. -/
structure Post where
  employer : Employer
  /-- The judicial pay law names the employee's category. -/
  namedInJudicialPayLaw : Bool
  /-- The coefficients the pay law gives the post. -/
  grade : List Nat
  /-- The coefficient the Council and the Council of Ministers decide on. -/
  byCouncil : Nat
  deriving Repr

/-- The coefficient the decision on pay uses. -/
abbrev Coefficient := Nat

def payLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o plaćama i naknadama u institucijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 50/08, 35/09, 75/09, 80/10, 32/12, 42/12, 50/12, 32/13, 87/13, 75/15, 88/15, 16/16, 94/16, 72/17, 25/18, 32/20, 65/20, 59/22, 20/25, 30/25, 41/26", article }

/-- Council law čl. 15 st. 8, its own words. Conditions: an employee of the Secretariat whom the judicial pay law does not
name. Allowed: the pay decided on. -/
def councilDecidesAlone : Norm Post Coefficient :=
  { source := { jurisdiction := .state, rank := .law,
                act := "Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine",
                gazette := "Službeni glasnik BiH 25/04, 93/05, 48/07, 15/08, 63/23, 9/24, 50/24", article := "čl. 15 st. 8" }
    enacted := 20040601
    scope := fun p => p.employer = .councilSecretariat ∧ p.namedInJudicialPayLaw = false
    deontic := .permission fun p c => c = p.byCouncil }

/-- Pay law čl. 1, 22, 24, 56 st. 1 tač. a, on reading (a). Conditions: employed in an institution of BiH, pay not set by the
judicial pay law. Compliant: a coefficient of the post's grade. -/
def grades : Norm Post Coefficient :=
  { source := payLaw "čl. 1, 22, 24, 56 st. 1 tač. a"
    enacted := 20080701
    scope := fun p => p.employer ≠ .outsideInstitutions ∧ p.namedInJudicialPayLaw = false
    deontic := .duty fun p c => c ∈ p.grade }

/-- Pay law čl. 58: existing laws on pay apply 'ako nisu u suprotnosti s ovim zakonom'. -/
def clause58 : Exception Post :=
  { source := payLaw "čl. 58", holds := fun p => p.byCouncil ∉ p.grade }

/-- Čl. 15 st. 8 as it applies beside the pay law. -/
def councilDecides : Norm Post Coefficient := { councilDecidesAlone with exceptions := [clause58] }

/-- A decision inside the grade meets both laws. -/
theorem no_collision_within_grade (p : Post) (h : p.byCouncil ∈ p.grade) : ¬ Collide councilDecidesAlone grades p := by
  intro ⟨_, _, c, hc, hn⟩
  have hc' : c = p.byCouncil := hc
  exact hn (show c ∈ p.grade from hc' ▸ h)

/-- No genuine conflict on reading (a): where the decision leaves the grade, čl. 58 stops čl. 15 st. 8. -/
theorem not_genuine : ¬ GenuineConflict councilDecides grades := by
  intro ⟨p, ⟨ha, hb, hc⟩, _⟩
  have hin : p.byCouncil ∈ p.grade :=
    Decidable.byContradiction fun h => ha.2 clause58 (List.mem_singleton.mpr rfl) h
  exact no_collision_within_grade p hin ⟨Norm.applies_of_no_exceptions rfl ha.1, hb, hc⟩

/-- Reading (b): čl. 1 leaves the Secretariat's staff to the Council law. -/
def gradesExcluding : Norm Post Coefficient :=
  { grades with exceptions := [{ source := payLaw "čl. 1, 'izuzev … koje se uređuju posebnim zakonom'",
                                 holds := fun p => p.employer = .councilSecretariat }] }

/-- On reading (b) nothing collides, čl. 58 or not. -/
theorem no_collision_if_excluded : ¬ GenuineConflict councilDecidesAlone gradesExcluding :=
  fun ⟨_, hg⟩ => not_genuine_of_defeated (Or.inr ⟨_, List.mem_singleton.mpr rfl, hg.1.1.1.1⟩) hg

/-- A clerk with secondary education (C3) whose pay the two Councils put at 2,20. -/
def witness : Post :=
  { employer := .councilSecretariat, namedInJudicialPayLaw := false, grade := [169, 172, 174, 177, 179], byCouncil := 220 }

/-- In the finding's own case čl. 58 removes čl. 15 st. 8. -/
theorem displaced_in_witness : councilDecides.Defeated witness :=
  ⟨clause58, List.mem_singleton.mpr rfl, show 220 ∉ [169, 172, 174, 177, 179] by decide⟩

/-- Control, the reading not taken: reading (a) without čl. 58. -/
theorem conflict_without_clause : GenuineConflict councilDecidesAlone grades :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨fun h => Employer.noConfusion h, rfl⟩, 220, rfl,
      show 220 ∉ [169, 172, 174, 177, 179] by decide⟩,
    unsettled_specialis_posterior
      ⟨rfl, rfl, fun _ h => ⟨fun h' => Employer.noConfusion (h.1.symm.trans h'), h.2⟩,
        { witness with employer := .otherInstitution }, ⟨fun h => Employer.noConfusion h, rfl⟩,
        fun h => Employer.noConfusion h.1⟩
      ⟨rfl, rfl, by decide, by decide, by decide⟩⟩

end BihLaw.Findings.Bih2517
