import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1597: household help in a craft performed as a supplementary occupation (FBiH Zakon o obrtu i srodnim djelatnostima čl. 7 st. 2 vs čl. 23 st. 1)

Formalized in MH-1166. The act: Službene novine Federacije BiH 75/21, no amendment.

* Čl. 7 st. 2: 'Fizičko lice koje ispunjava opšte uslove i ima zasnovan radni odnos, može obavljati obrt kao dopunsko zanimanje,
  isključivo samostalnim radom i to najduže 20 sati sedmično.'
* Čl. 78 st. 1 tač. a fines the craftsman who 'ne obavlja obrt ili srodnu djelatnost kao dopunsko zanimanje isključivo svojim radom
  (član 7.)'; under čl. 37 tač. a the craft ends.
* Čl. 23 st. 1: 'Članovi zajedničkog domaćinstva mogu u obavljanju obrta pomagati obrtniku bez zasnivanja radnog odnosa na način da rade
  u njegovom prisustvu.' St. 2 lists the members.

**'Isključivo samostalnim radom' is the craftsman's own work.** 'Samostalno' alone need not mean 'alone' (čl. 2 tač. a uses it of every
craft, also one with employees). But čl. 78 st. 1 tač. a restates the duty as 'isključivo svojim radom', and čl. 39 st. 2 sets 'samostalno'
against 'uz pomoć članova zajedničkog domaćinstva'. Household help is work of others: čl. 23 st. 1 itself says that the members 'rade'. The
reading not taken, 'without employees', leaves no collision (`apart_if_only_employees_barred`).

**Neither article is the special one.** The situation is a piece of work somebody else would do in a craft. Čl. 7 st. 2 is narrower as to the
craftsman (employed elsewhere, supplementary occupation) and covers every helper; čl. 23 st. 1 covers every craftsman and is narrower as to the
helper (a household member, no employment, in the craftsman's presence). The conditions cross. Neither article names the other. If čl. 23 were
taken as a rule on craftsmen only, with who helps and how as part of the conduct, čl. 7 st. 2 would be *lex specialis* and the pair settled
(`settled_if_help_is_conduct`). It is not read so: st. 1 grants the right to the members of the household and says of whom and when it holds.

Left out: the limit of 20 hours (kept by the witness); a pensioner's supplementary craft (čl. 7 st. 3 lifts only the limit of hours, so the
same question arises there, but st. 2 speaks of employed persons).
-/

namespace BihLaw.Findings.Bih1597

/-- Work that a person other than the craftsman would do in a craft. -/
structure HelpCase where
  /-- The craftsman meets the 'opšti uslovi' (čl. 5). -/
  generalConditions : Bool
  /-- The craftsman 'ima zasnovan radni odnos' elsewhere. -/
  craftsmanEmployed : Bool
  /-- The craft is performed 'kao dopunsko zanimanje'. -/
  supplementary : Bool
  /-- The other person is a member of the common household (čl. 23 st. 2: spouse, children, parents, adoptees and adopters, stepchildren
  and dependants). -/
  householdMember : Bool
  /-- The other person has an employment contract with the craftsman. -/
  helperEmployed : Bool
  /-- The work is done 'u njegovom prisustvu'. -/
  craftsmanPresent : Bool
  deriving Repr

/-- Whether the other person works in the craft. -/
inductive Conduct where
  | helps
  | craftsmanAlone
  deriving Repr, DecidableEq

def source (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o obrtu i srodnim djelatnostima u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 75/21", article }

/-- Čl. 7 st. 2 with čl. 78 st. 1 tač. a (quoted above). Conditions: the general conditions, employment elsewhere, a supplementary
occupation. Compliant: only the craftsman works. -/
def ownWorkOnly : Norm HelpCase Conduct :=
  { source := source "čl. 7 st. 2"
    enacted := 20210930
    scope := fun s => s.generalConditions = true ∧ s.craftsmanEmployed = true ∧ s.supplementary = true
    deontic := .duty fun _ c => c = .craftsmanAlone }

/-- Čl. 23 st. 1 (quoted above). Conditions: a member of the common household, no employment with the craftsman, work in the craftsman's
presence. Any craft, whatever the occupation. Allowed: to help. -/
def householdHelp : Norm HelpCase Conduct :=
  { source := source "čl. 23 st. 1"
    enacted := 20210930
    scope := fun s => s.householdMember = true ∧ s.helperEmployed = false ∧ s.craftsmanPresent = true
    deontic := .permission fun _ c => c = .helps }

/-- An employed joiner works fifteen hours a week in their own workshop; their spouse helps there in their presence, without a contract. -/
def witness : HelpCase :=
  { generalConditions := true, craftsmanEmployed := true, supplementary := true, householdMember := true, helperEmployed := false,
    craftsmanPresent := true }

/-- The same spouse helping in a craft that is the joiner's main occupation. -/
def mainOccupation : HelpCase := { witness with craftsmanEmployed := false, supplementary := false }

/-- A friend helping in the supplementary craft. -/
def friend : HelpCase := { witness with householdMember := false }

/-- One act, conditions that cross, no clause on priority. -/
theorem unsettled : ¬ Settled householdHelp ownWorkOnly ∧ ¬ Settled ownWorkOnly householdHelp :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := mainOccupation) ⟨rfl, rfl, rfl⟩ (fun h => Bool.false_ne_true h.2.1))
    (not_moreSpecific_of (t := friend) ⟨rfl, rfl, rfl⟩ (fun h => Bool.false_ne_true h.1))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The witness in words: a joiner employed elsewhere performs the craft as a supplementary occupation, and their spouse helps in the workshop
in their presence without an employment contract. Čl. 23 st. 1 allows the help; čl. 7 st. 2 lets the craft be performed only by the
joiner's own work, and čl. 78 st. 1 tač. a fines the joiner for the help. -/
theorem conflict : GenuineConflict householdHelp ownWorkOnly :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
      .helps, rfl, fun h => Conduct.noConfusion h⟩,
    unsettled⟩

/-- Control: in a main occupation the help collides with nothing. -/
theorem main_occupation_apart : ¬ Collide householdHelp ownWorkOnly mainOccupation :=
  fun h => Bool.false_ne_true h.2.1.1.2.1

/-- The reading not taken: 'samostalnim radom' bars only employees. -/
def noEmployees : Norm HelpCase Conduct :=
  { ownWorkOnly with deontic := .duty fun s c => c = .helps → s.helperEmployed = false }

theorem apart_if_only_employees_barred (s : HelpCase) : ¬ Collide householdHelp noEmployees s := by
  intro ⟨ha, _, c, _, hn⟩
  exact hn fun _ => ha.1.2.1

/-- The reading not taken: čl. 23 st. 1 as a rule on every craft, with who helps and how as part of what it allows. -/
def helpInEveryCraft : Norm HelpCase Conduct :=
  { householdHelp with
    scope := fun _ => True
    deontic := .permission fun s c =>
      c = .helps ∧ s.householdMember = true ∧ s.helperEmployed = false ∧ s.craftsmanPresent = true }

/-- On that reading čl. 7 st. 2 is *lex specialis* and prevails. -/
theorem settled_if_help_is_conduct : Settled ownWorkOnly helpInEveryCraft :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, mainOccupation, trivial, fun h => Bool.false_ne_true h.2.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih1597
