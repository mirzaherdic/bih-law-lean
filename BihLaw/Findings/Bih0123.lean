import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0123 (rejected): external AML audit: not required of obliged entities with four or fewer employees that are not financial institutions (AML law čl. 55 st. 2, 5) vs required of every obliged entity under the FBiH Agency, exchange offices included (FBiH Agency AML decision čl. 12 st. 1, čl. 3 st. 1 tač. b)

Zakon o sprečavanju pranja novca i finansiranja terorističkih aktivnosti (Službeni glasnik BiH 13/24) and the
FBiH banking agency's Odluka o upravljanju rizikom od pranja novca i finansiranja terorističkih aktivnosti
(Službene novine Federacije BiH 79/24). Examined in MH-332.

The law: 'Obveznik iz člana 5. ovog zakona dužan je, najmanje jedanput godišnje, osigurati nezavisnu internu i
eksternu reviziju procjene adekvatnosti, pouzdanosti i efikasnosti sistema upravljanja rizikom od pranja novca
…, koja može biti sastavni dio propisane eksterne revizije, kada obveznik ili nadzorni organ obveznika procijeni
da je, imajući u vidu veličinu i prirodu posla, potrebno da postoji nezavisna interna i eksterna revizija iz
ovog stava, a obavezno kada je zakonom ili podzakonskim aktima kojima se uređuje djelatnost obveznika
propisana obaveza postojanja interne i eksterne revizije' (čl. 55 st. 2); 'Obaveze iz stava (2) ovog člana ne
odnose se na obveznike s četiri i manje zaposlenih, ako obveznik nije finansijska institucija' (st. 5). The
decision: 'Obveznici su dužni da sa nezavisnim vanjskim revizorskim društvima ugovore i obavljanje revizije i
ocjene usklađenosti poslovanja sa zahtjevima za sprečavanje pranja novca …' (čl. 12 st. 1), applying to
'mikrokreditne organizacije, lizing društva, mjenjače, faktoring društva' (čl. 3 st. 1 tač. b).

Why rejected. The candidate reads st. 5 as a permission: a small obliged entity that is not a financial
institution may go without an external AML audit, which the decision takes away (`literal_collides`,
`literal_genuine` record that reading). But st. 5 says only that 'obaveze iz stava (2)' do not apply to it: it
removes the law's own duty and grants no freedom from audit. St. 2 itself expects the audit to be required by
others: by the supervisor ('kada … nadzorni organ obveznika procijeni da je … potrebno') and by bylaws ('a
obavezno kada je … podzakonskim aktima … propisana obaveza'). An exchange office that contracts the audit the
decision requires honours both texts in every situation (`compatible`). Whether the Agency's decision may
impose the audit on an entity the law exempts is a question of the Agency's competence, not a conflict of
norms.

Modelling choices.
* Situation: an obliged entity under the FBiH Agency; its number of employees; whether it is a financial
  institution (law čl. 4 tač. pp: legal persons in the financial sector); whether it or its supervisor has
  assessed an audit to be necessary, and whether a law or bylaw on its activity prescribes an internal and
  external audit (čl. 55 st. 2).
* Conduct: whether the entity has the external AML audit done.
-/

namespace BihLaw.Findings.Bih0123

/-- An obliged entity under the FBiH banking agency (decision čl. 3 st. 1), e.g. an exchange office. -/
structure Case where
  /-- Number of employees (law čl. 55 st. 5). -/
  employees : Nat
  /-- A financial institution (law čl. 4 tač. pp). -/
  financialInstitution : Bool
  /-- The entity or its supervisor has assessed an independent audit to be necessary (čl. 55 st. 2). -/
  assessedNecessary : Bool
  /-- A law or bylaw on the entity's activity prescribes an internal and external audit (čl. 55 st. 2). -/
  auditPrescribed : Bool
  deriving Repr

/-- Conduct: whether the entity has the independent external AML audit done. -/
abbrev Audits := Bool

def lawSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Zakon o sprečavanju pranja novca i finansiranja terorističkih aktivnosti",
    gazette := "Službeni glasnik BiH 13/24", article }

def odlukaSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Odluka o upravljanju rizikom od pranja novca i finansiranja terorističkih aktivnosti",
    gazette := "Službene novine Federacije BiH 79/24", article }

/-- The entity is small and not a financial institution (čl. 55 st. 5). -/
def smallNonFinancial (s : Case) : Prop := s.employees ≤ 4 ∧ s.financialInstitution = false

/-- Law čl. 55 st. 5: "Obaveze iz stava (2) ovog člana ne odnose se na obveznike s četiri i manje zaposlenih,
ako obveznik nije finansijska institucija." -/
def smallExempt : Exception Case :=
  { source := lawSource "čl. 55 st. 5", holds := smallNonFinancial }

/-- Law čl. 55 st. 2 with st. 5 as its exception (the reading adopted).

Conditions encoded: an assessment that an audit is necessary, or an audit prescribed for the activity;
exception: st. 5. Compliant: the audit is done. -/
def lawDuty : Norm Case Audits :=
  { source := lawSource "čl. 55 st. 2"
    scope := fun s => s.assessedNecessary = true ∨ s.auditPrescribed = true
    exceptions := [smallExempt]
    deontic := .duty fun _ c => c = true }

/-- Law čl. 55 st. 5 read as a permission (the candidate's reading): a small entity that is not a financial
institution may go without the audit. -/
def literalPermission : Norm Case Audits :=
  { source := lawSource "čl. 55 st. 5"
    scope := smallNonFinancial
    deontic := .permission fun _ c => c = false }

/-- Decision čl. 12 st. 1: "Obveznici su dužni da sa nezavisnim vanjskim revizorskim društvima ugovore i
obavljanje revizije i ocjene usklađenosti poslovanja sa zahtjevima za sprečavanje pranja novca i finansiranja
terorističkih aktivnosti i širenja oružja za masovno uništenje, uz obavezno korištenje tehnike testiranja."

Conditions encoded: an obliged entity of čl. 3 st. 1 (the type). Compliant: the audit is done. -/
def decisionDuty : Norm Case Audits :=
  { source := odlukaSource "čl. 12 st. 1"
    scope := fun _ => True
    deontic := .duty fun _ c => c = true }

/-- An exchange office run by a sole trader with two employees. -/
def witness : Case :=
  { employees := 2, financialInstitution := false, assessedNecessary := false, auditPrescribed := false }

/-- The candidate's reading: the permission and the decision's duty collide for the small exchange office. -/
theorem literal_collides : Collide literalPermission decisionDuty witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, rfl⟩, Norm.applies_of_no_exceptions rfl trivial,
    ⟨false, rfl, Bool.noConfusion⟩⟩

/-- On that reading the collision would be genuine: a state law against an entity bylaw, neither yielding. -/
theorem literal_genuine : GenuineConflict literalPermission decisionDuty :=
  ⟨witness, literal_collides, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Why rejected: st. 5 only removes the law's own duty. The law's duty and the decision's both ask for the
audit, so doing it honours both, in every situation. -/
theorem compatible (s : Case) : ¬ Collide lawDuty decisionDuty s :=
  fun ⟨_, _, h⟩ => h true ⟨rfl, rfl⟩

end BihLaw.Findings.Bih0123
