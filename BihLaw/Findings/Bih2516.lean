import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2516: pay of the staff of the Commission for Concessions of BiH: by criteria of its own rulebook (concessions law čl. 10 st. 1) vs by the grades of the pay law (čl. 1, 22, 24, 56)

Zakon o koncesijama Bosne i Hercegovine (32/02, 56/04 applied in `corpus/`); Zakon o plaćama i naknadama u institucijama
Bosne i Hercegovine (unofficial consolidation to 30/25, 41/26 applied). Formalized in MH-1878. **Rejected**: the pay law says
which earlier pay laws still apply.

The provisions.
* Concessions law čl. 10 st. 1: 'Pravilnikom Komisije propisuju se kriteriji za određivanje visine plaće i drugih naknada po
  osnovu zaposlenosti.' Čl. 11 st. 1: the Commission is financed from the budget of the institutions of BiH.
* Pay law čl. 1 and 2 tač. a, d: the pay of everyone employed in an institution financed from that budget. Čl. 22: an expert
  adviser (B3) 2,93 to 3,48. Čl. 56 st. 1 tač. a: a pay decision 'koje nije zasnovano na odredbama ovog zakona' is an offence.
* Pay law čl. 58: 'Do donošenja podzakonskih akata iz člana 57. ovog zakona primjenjivat će se postojeći zakoni i podzakonski
  akti kojima su uređena pitanja obračuna plaća i naknada u institucijama Bosne i Hercegovine ako nisu u suprotnosti s ovim
  zakonom.' Čl. 59 st. 2: from 2009 'primjenjuje se obračun zasnovan isključivo na platnim razredima i koeficijentima
  utvrđenim ovim zakonom'.

Reading. Čl. 58 is about the laws in force on 1 July 2008 that set pay in an institution of BiH; čl. 10 st. 1 (2002) is one.
Such a law applies, and only for a time, 'ako nisu u suprotnosti': where it is contrary to the pay law it does not. That is
an inference from the condition, written as an `Exception` of čl. 10 st. 1. It reaches a special law: the laws on pay in
single institutions are what čl. 58 speaks of. The act points the same way: čl. 59 st. 2 says 'isključivo'; čl. 21 puts the
Commission's members into its own tables; and where an institution sets its own grades the law says so (čl. 23). Against it:
čl. 60 ends the pay rules of ten named laws and not čl. 10 st. 1. But čl. 60 ends rules whole, čl. 58 deals with the rest, and
čl. 10 st. 1 keeps a use, criteria inside a grade (`no_collision_within_grade`).

Reading not taken: čl. 58 orders nothing. Then the earlier special and the later general law disagree
(`conflict_without_clause`).
-/

namespace BihLaw.Findings.Bih2516

open BihLaw

/-- Who employs the person. -/
inductive Employer where
  | concessionsCommission | otherInstitution | outsideInstitutions
  deriving DecidableEq, Repr

/-- One employee's pay. Coefficients in hundredths. -/
structure Post where
  employer : Employer
  /-- The coefficients the pay law gives the post. -/
  grade : List Nat
  /-- The coefficient the criteria of the Commission's rulebook lead to. -/
  byRulebook : Nat
  deriving Repr

/-- The coefficient the decision on pay uses. -/
abbrev Coefficient := Nat

def payLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o plaćama i naknadama u institucijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 50/08, 35/09, 75/09, 80/10, 32/12, 42/12, 50/12, 32/13, 87/13, 75/15, 88/15, 16/16, 94/16, 72/17, 25/18, 32/20, 65/20, 59/22, 20/25, 30/25, 41/26", article }

/-- Concessions law čl. 10 st. 1, its own words (in force 15 November 2002). Condition: staff of the Commission. Allowed: the
pay the rulebook's criteria lead to. -/
def ownCriteriaAlone : Norm Post Coefficient :=
  { source := { jurisdiction := .state, rank := .law, act := "Zakon o koncesijama Bosne i Hercegovine",
                gazette := "Službeni glasnik BiH 32/02, 56/04", article := "čl. 10 st. 1" }
    enacted := 20021115
    scope := fun p => p.employer = .concessionsCommission
    deontic := .permission fun p c => c = p.byRulebook }

/-- Pay law čl. 1, 22, 24, 56 st. 1 tač. a (in force 1 July 2008). Condition: employed in an institution of BiH. Compliant: a
coefficient of the post's grade. -/
def grades : Norm Post Coefficient :=
  { source := payLaw "čl. 1, 22, 24, 56 st. 1 tač. a"
    enacted := 20080701
    scope := fun p => p.employer ≠ .outsideInstitutions
    deontic := .duty fun p c => c ∈ p.grade }

/-- Pay law čl. 58: existing laws on pay apply 'ako nisu u suprotnosti s ovim zakonom'. Contrary: the pay the rulebook leads to
is not one of the grade. -/
def clause58 : Exception Post :=
  { source := payLaw "čl. 58", holds := fun p => p.byRulebook ∉ p.grade }

/-- Čl. 10 st. 1 as it applies beside the pay law. -/
def ownCriteria : Norm Post Coefficient := { ownCriteriaAlone with exceptions := [clause58] }

/-- Criteria that stay inside the grade meet both laws. -/
theorem no_collision_within_grade (p : Post) (h : p.byRulebook ∈ p.grade) : ¬ Collide ownCriteriaAlone grades p := by
  intro ⟨_, _, c, hc, hn⟩
  have hc' : c = p.byRulebook := hc
  exact hn (show c ∈ p.grade from hc' ▸ h)

/-- No genuine conflict: where the rulebook leaves the grade, čl. 58 stops čl. 10 st. 1; where it does not, nothing collides. -/
theorem not_genuine : ¬ GenuineConflict ownCriteria grades := by
  intro ⟨p, ⟨ha, hb, hc⟩, _⟩
  have hin : p.byRulebook ∈ p.grade :=
    Decidable.byContradiction fun h => ha.2 clause58 (List.mem_singleton.mpr rfl) h
  exact no_collision_within_grade p hin ⟨Norm.applies_of_no_exceptions rfl ha.1, hb, hc⟩

/-- An expert adviser (B3) of the Commission whose pay the rulebook's criteria put at 4,00. -/
def witness : Post :=
  { employer := .concessionsCommission, grade := [293, 300, 310, 320, 330, 340, 348], byRulebook := 400 }

/-- In the finding's own case čl. 58 removes čl. 10 st. 1. -/
theorem displaced_in_witness : ownCriteria.Defeated witness :=
  ⟨clause58, List.mem_singleton.mpr rfl, show 400 ∉ [293, 300, 310, 320, 330, 340, 348] by decide⟩

/-- Control, the reading not taken: without čl. 58 the earlier special law and the later general one disagree. -/
theorem conflict_without_clause : GenuineConflict ownCriteriaAlone grades :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl (fun h => Employer.noConfusion h), 400, rfl,
      show 400 ∉ [293, 300, 310, 320, 330, 340, 348] by decide⟩,
    unsettled_specialis_posterior
      ⟨rfl, rfl, fun _ h h' => Employer.noConfusion (h.symm.trans h'), { witness with employer := .otherInstitution },
        fun h => Employer.noConfusion h, fun h => Employer.noConfusion h⟩
      ⟨rfl, rfl, by decide, by decide, by decide⟩⟩

end BihLaw.Findings.Bih2516
