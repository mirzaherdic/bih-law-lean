import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0627, cross-check (MH-718)

Second formalization, written without reading `BihLaw.Findings.Bih0627` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-718 and the text in
`corpus/fbih/uredba-o-sumama/` (83/09 with 26/10, 38/10 and 60/11 applied by the project; 60/11 čl. 1 replaced
čl. 4 st. 2 and 3, and no amending decree read touches čl. 55; the correction 33/10 is not read, `meta.json`
notes).

**The texts.**

* čl. 3 st. 1: "Šumama na određenom području se gospodari po odredbama šumsko privredne osnove, godišnjeg
  plana gospodarenja i projekta za izvođenje. … njihove odredbe su obavezne." čl. 3 st. 10 defines
  "korisnik šuma" as the cantonal forest company ("kantonalno šumskoprivredno društvo (u daljnjem tekstu:
  korisnik šuma)").
* čl. 4 st. 1: "Šumsko privredna osnova se realizuje godišnjim planovima koji sadrže prosječno jednu
  desetinu svih planiranih radova po osnovi."
* čl. 4 st. 2 (as replaced by 60/11 čl. 1): "Saglasnost, na godišnji plan gospodarenja šumama, koji je
  korisnik šuma dužan dostaviti nakasnije do 30.11. tekuće za narednu godinu, daje Federalna uprava za
  šumarstvo u roku od 30 dana od dana prijema plana za šumskoprivredna društva koja imaju važeću
  šumskoprivrednu osnovu. Za preduzeća koja nemaju važeću šumskoprivrednu osnovu saglasnost daje Federalno
  ministarstvo poljoprivrede, vodoprivrede i šumarstva uz prethodno pribavljenu saglasnost Federalne uprave
  za šumarstvo. Radovi predviđeni godišnjim planom gospodarenja ne mogu se započeti bez saglasnosti Federalne
  uprave za šumarstvo odnosno Federalnog ministarstva poljoprivrede, vodoprivrede i šumarstva."
* čl. 55: "Novčanom kaznom u iznosu od 5.000 do 10.000 KM kaznit će se za prekršaj korisnik šume ili drugo
  pravno lice ako: 1. vrši radove bez saglasnosti kantonalne uprave (član 4. stav 2.); …"

No provision of the Uredba gives the cantonal administration ("kantonalna uprava", čl. 2 st. 3) a consent
on the annual plan or its works: its tasks (čl. 44 st. 1 tač. f) are to follow ("prati") the realisation of
the plans, the adopted plan is only delivered to it (čl. 4 st. 3), and the transitional čl. 58 st. 4 has it
draw up felling plans for the cantonal ministry's consent. The witness below does not rest on this: it only
needs a case where the cantonal administration has given no consent.

**The norms.**

* *Permission* (čl. 4 st. 2, read with čl. 3 st. 1 and čl. 4 st. 1): the works of the annual plan, once the
  body st. 2 names has consented to the plan, may be carried out: the plan so consented is the one forests
  are managed by (čl. 3 st. 1, binding) and the one the osnova is realised by (čl. 4 st. 1), and st. 2's last
  sentence makes that consent the condition for starting its works. Conditions, as st. 2 words them: a
  forest company or enterprise managing forests under an annual plan (a legal person), the works are
  provided for by the annual plan, and the consent of the competent federal body: with a valid osnova the
  Federal Forestry Administration's; without one the Federal Ministry's, given with the Administration's
  prior consent.
* *Prohibition* (čl. 55 tač. 1, the penalty presupposing it): a forest user or another legal person may not
  carry out works without the cantonal administration's consent. "(član 4. stav 2.)" ties the works to
  those of čl. 4 st. 2, the works of the annual plan (the narrower reading; a wider one only widens the
  prohibition).

**The witness.** A cantonal forest company with a valid osnova submits its annual plan; the Federal
Forestry Administration consents; the cantonal administration gives no consent (no provision provides for
one); the company carries out works of the plan. čl. 4 st. 2 allows it, čl. 55 tač. 1 forbids it.

**Priority.** Both provisions are of one act (the consolidated Uredba: 60/11 is an amendment, so no
*posterior* between them), one rank and one legal order, and neither has a clause on priority. Neither's
conditions are narrower: works with both federal and cantonal consent fall under the permission only, works
with no consent at all under the prohibition only (`unsettled_within_act_of_incomparable`).
-/

namespace BihLaw.Findings.Bih0627CrossCheck

open BihLaw

/-- Works of a legal person in a forest. -/
structure Situation where
  /-- a legal person ("korisnik šume ili drugo pravno lice", čl. 55) -/
  legalPerson : Bool
  /-- it manages forests under an annual plan: a forest company ("šumskoprivredno društvo", the "korisnik
  šuma" of čl. 3 st. 10) or an enterprise ("preduzeće") of čl. 4 st. 2 -/
  planManager : Bool
  /-- the works are provided for by the annual plan ("Radovi predviđeni godišnjim planom gospodarenja") -/
  annualPlanWorks : Bool
  /-- it has a valid osnova ("važeću šumskoprivrednu osnovu") -/
  validOsnova : Bool
  /-- the Federal Forestry Administration has consented to the plan -/
  federalAdministrationConsent : Bool
  /-- the Federal Ministry has consented to the plan -/
  federalMinistryConsent : Bool
  /-- the cantonal administration has consented -/
  cantonalAdministrationConsent : Bool
  deriving DecidableEq, Repr

/-- Whether the works are carried out. -/
structure Conduct where
  performs : Bool
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Uredba o šumama"
    gazette := "Službene novine Federacije BiH 83/09, 26/10, 33/10, 38/10, 60/11", article }

/-- The consent čl. 4 st. 2 requires: "daje Federalna uprava za šumarstvo … za šumskoprivredna društva
koja imaju važeću šumskoprivrednu osnovu"; "Za preduzeća koja nemaju važeću šumskoprivrednu osnovu
saglasnost daje Federalno ministarstvo … uz prethodno pribavljenu saglasnost Federalne uprave". -/
def federalConsent (s : Situation) : Prop :=
  (s.validOsnova = true ∧ s.federalAdministrationConsent = true) ∨
    (s.validOsnova = false ∧ s.federalMinistryConsent = true ∧ s.federalAdministrationConsent = true)

/-- čl. 4 st. 2 (60/11), read with čl. 3 st. 1 and čl. 4 st. 1: "Radovi predviđeni godišnjim planom
gospodarenja ne mogu se započeti bez saglasnosti Federalne uprave za šumarstvo odnosno Federalnog
ministarstva …"; the plan so consented is binding (čl. 3 st. 1 "njihove odredbe su obavezne") and
realises the osnova (čl. 4 st. 1). Conditions: a legal person managing forests under an annual plan, works
of the plan, the competent federal body's consent. Allows: carrying out the works. -/
def startWithFederalConsent : Norm Situation Conduct :=
  { source := src "čl. 4 st. 2"
    enacted := 20091231
    scope := fun s => s.legalPerson = true ∧ s.planManager = true ∧ s.annualPlanWorks = true ∧
      federalConsent s
    deontic := .permission fun _ c => c.performs = true }

/-- čl. 55 tač. 1: "kaznit će se za prekršaj korisnik šume ili drugo pravno lice ako: 1. vrši radove bez
saglasnosti kantonalne uprave (član 4. stav 2.)". Conditions: a legal person, works of čl. 4 st. 2 (the
annual plan's), no consent of the cantonal administration. Complies: not carrying out the works. -/
def noWorksWithoutCantonalConsent : Norm Situation Conduct :=
  { source := src "čl. 55 tač. 1"
    enacted := 20091231
    scope := fun s => s.legalPerson = true ∧ s.annualPlanWorks = true ∧
      s.cantonalAdministrationConsent = false
    deontic := .duty fun _ c => c.performs = false }

/-- A cantonal forest company with a valid osnova, whose annual plan the Federal Forestry Administration
has consented to, the cantonal administration having given no consent. -/
def witness : Situation :=
  { legalPerson := true, planManager := true, annualPlanWorks := true, validOsnova := true
    federalAdministrationConsent := true, federalMinistryConsent := false
    cantonalAdministrationConsent := false }

/-- Works with both the federal and the cantonal consent: under the permission only. -/
def bothConsents : Situation := { witness with cantonalAdministrationConsent := true }

/-- Works with no consent at all: under the prohibition only. -/
def noConsent : Situation := { witness with federalAdministrationConsent := false }

/-- In the witness, a forest company whose annual plan the Federal Forestry Administration has consented to
(čl. 4 st. 2) carries out its works; čl. 4 st. 2 allows that, and čl. 55 tač. 1 punishes it because the
cantonal administration, which no provision of the Uredba (as 60/11 left it) asks to consent, has not
consented. The two provisions are of one act, rank and legal order, neither narrower and neither with a
priority clause, so no rule settles the collision. -/
theorem conflict : GenuineConflict startWithFederalConsent noWorksWithoutCantonalConsent := by
  refine ⟨witness, ⟨?_, ?_, ?_⟩, ?_⟩
  · exact Norm.applies_of_no_exceptions rfl
      ⟨rfl, rfl, rfl, Or.inl ⟨rfl, rfl⟩⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩
  · exact ⟨⟨true⟩, rfl, by decide⟩
  · refine unsettled_within_act_of_incomparable rfl ?_ ?_
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)
    · exact not_moreSpecific_of (t := bothConsents)
        ⟨rfl, rfl, rfl, Or.inl ⟨rfl, rfl⟩⟩ (fun h => by cases h.2.2)
    · exact not_moreSpecific_of (t := noConsent) ⟨rfl, rfl, rfl⟩
        (fun h => by
          rcases h.2.2.2 with ⟨_, h⟩ | ⟨h, _⟩ <;> cases h)

end BihLaw.Findings.Bih0627CrossCheck
