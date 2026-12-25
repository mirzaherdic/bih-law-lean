import BihLaw.Defeasible

/-!
# BIH-1374, cross-check (MH-1337)

An employee in Zapadnohercegovački kanton leaves work without approval: a pay cut allowed (canton) against a
warning or a public warning only (FBiH).

Written from the claim and the articles in `corpus/` alone, before the first module was opened.

The federal reading. Čl. 53 st. 3 makes severe the breaches the Zakon o državnoj službi sets for civil servants, among
them 'kršenje pravila radne discipline u državnoj službi' (its čl. 55 st. 2 i)), and čl. 54 tač. 2 allows a fine for
severe ones. Leaving work without approval is named as light in čl. 53 st. 2 tač. 2, which would never have an effect
if st. 3 covered it too; `light_settled_over_reference` proves the narrower item prevails within the act.

Čl. 52 of the federal law lets other laws and cantonal regulations set breaches; čl. 54 fixes the measures for the
breaches 'iz člana 53' itself, so it is no yielding clause.

Priority. ŽZH law čl. 62 says that on the canton's territory 'se prestaje primjenjivati' the federal law (49/05).
It is a clause of another legal order, so it settles nothing here (`Norm.overrides` works within one order); the
federal law does not yield to cantonal laws: its čl. 79 obliges the cantons to repeal ('staviti van snage') their
own laws on employees. Which law governs at all is a separate question and is not decided here.
-/

namespace BihLaw.Findings.Bih1374CrossCheck

open BihLaw

/-- The body the employee works in. ŽZH law čl. 1: 'tijelima državne uprave Županije Zapadnohercegovačke …,
grada i općina'; FBiH law čl. 1: 'organima državne uprave Federacije …, kantona, grada i općina'. Bodies of
another kind (courts, prosecutors, assemblies' services: ŽZH čl. 56, FBiH čl. 73) are `other`. -/
inductive Body where
  | federal | cantonal | city | municipal | other
  deriving DecidableEq

structure Situation where
  /-- the person is a namještenik (čl. 3 of both laws) -/
  employee : Bool
  body : Body
  /-- the body belongs to Zapadnohercegovački kanton, its cities or municipalities -/
  inCanton : Bool
  /-- left the workplace during working time -/
  leftDuringWork : Bool
  /-- the superior civil servant had approved it -/
  approved : Bool
  /-- left for unjustified reasons (the federal item's second alternative) -/
  unjustified : Bool
  /-- some other breach of the rules of work discipline -/
  otherDisciplineBreach : Bool
  /-- the breach is the result of the employee's fault ('njegove krivice', ŽZH civil servants law čl. 61 st. 1) -/
  atFault : Bool
  /-- criminal proceedings run on the same facts -/
  criminalProceedings : Bool
  /-- the disciplinary proceedings began before the amending law 14/13 entered into force -/
  begunBefore14_13 : Bool

/-- What the body imposes. A fine is a share of the pay, in whole percent, for a number of months. -/
inductive Sanction where
  | none | warning | publicWarning
  | fine (percent months : Nat)
  | raiseStop | dismissal
  deriving DecidableEq

def fedLaw (article : String) : Source where
  jurisdiction := .fbih
  rank := .law
  act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine"
  gazette := "Službene novine Federacije BiH 49/05, 103/21"
  article := article

def cantonLaw (article : String) : Source where
  jurisdiction := .canton "Zapadnohercegovački"
  rank := .law
  act := "Zakon o namještenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj"
  gazette := "Narodne novine Županije Zapadnohercegovačke 6/21 – pročišćeni tekst (16/08, 14/13, 6/20)"
  article := article

def cantonCivilLaw (article : String) : Source where
  jurisdiction := .canton "Zapadnohercegovački"
  rank := .law
  act := "Zakon o državnim službenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj"
  gazette := "Narodne novine Županije Zapadnohercegovačke 16/08, 7/09, 8/12, 8/13"
  article := article

/-- ŽZH law čl. 1: the body is an administrative body of the canton, or of a city or municipality in it. -/
def InCantonScope (s : Situation) : Prop :=
  s.inCanton = true ∧ (s.body = .cantonal ∨ s.body = .city ∨ s.body = .municipal)

/-- FBiH law čl. 1: the body is an administrative body of the Federation, a canton, a city or a municipality. -/
def InFederalScope (s : Situation) : Prop :=
  s.body = .federal ∨ s.body = .cantonal ∨ s.body = .city ∨ s.body = .municipal

/-- ŽZH civil servants law čl. 64 st. 1: 'U slučaju da se protiv državnog službenika pokrene kazneni postupak na
temelju istih činjenica …, svi pokrenuti stegovni postupci … se suspendiraju.' -/
def cantonCriminalStay : Exception Situation where
  source := cantonCivilLaw "čl. 64 st. 1"
  holds := fun s => s.criminalProceedings = true

/-- ŽZH law čl. 63: 'Započeti stegovni postupci … koji nisu okončani do dana stupanja na snagu [14/13] …, okončat će
se po dosadašnjim propisima.' -/
def cantonOldProceedings : Exception Situation where
  source := cantonLaw "čl. 63"
  holds := fun s => s.begunBefore14_13 = true

/-- FBiH law čl. 64 st. 1: 'Ako se protiv namještenika pokrene krivični postupak na osnovu istih činjenica …, svi
pokrenuti disciplinski postupci protiv tog namještenika se suspenduju (obustavljaju) do okončanja krivičnog postupka.' -/
def federalCriminalStay : Exception Situation where
  source := fedLaw "čl. 64 st. 1"
  holds := fun s => s.criminalProceedings = true

/-- ŽZH law čl. 51 st. 1: the provisions of the Zakon o državnim službenicima on disciplinary responsibility
'primjenjuju se i na namještenike'. That law, čl. 61 st. 3: 'Lake povrede službene dužnosti su: … b) napuštanje radnog
mjesta tijekom radnog vremena bez odobrenja nadređenog službenika'; čl. 61 st. 1: 'rezultat njegove krivice'; čl. 63
st. 1 a): 'mogu se izreći … 1. pismena opomena, 2. novčana kazna na vrijeme od jednog do tri mjeseca u visini do 15 %
plaće'. -/
def cantonFine : Norm Situation Sanction where
  source := cantonCivilLaw "čl. 61 st. 3 tač. b; čl. 63 st. 1; Zakon o namještenicima čl. 51 st. 1"
  enacted := 20130801
  scope := fun s => s.employee = true ∧ InCantonScope s ∧ s.leftDuringWork = true ∧ s.approved = false ∧
    s.atFault = true
  exceptions := [cantonCriminalStay, cantonOldProceedings]
  deontic := .permission fun _ c => c = .warning ∨ ∃ p m, c = .fine p m ∧ p ≤ 15 ∧ 1 ≤ m ∧ m ≤ 3

/-- FBiH law čl. 53 st. 2: 'Lahke povrede službene dužnosti su: … 2) napuštanje posla u toku radnog vremena bez
odobrenja, ili iz neopravdanih razloga;'. Čl. 54 st. 1 tač. 1: 'za lahke povrede službene dužnosti izriču se
disciplinske mjere: - opomena, - javna opomena'. The list is closed; imposing nothing stays lawful ('mogu se izreći'). -/
def federalWarningOnly : Norm Situation Sanction where
  source := fedLaw "čl. 53 st. 2 tač. 2; čl. 54 st. 1 tač. 1"
  enacted := 20050816
  scope := fun s => s.employee = true ∧ InFederalScope s ∧ s.leftDuringWork = true ∧
    (s.approved = false ∨ s.unjustified = true)
  exceptions := [federalCriminalStay]
  deontic := .duty fun _ c => c = .none ∨ c = .warning ∨ c = .publicWarning

/-- FBiH law čl. 53 st. 3 with čl. 55 st. 2 i) of the Zakon o državnoj službi ('kršenje pravila radne discipline'),
read as covering every breach of work discipline, and čl. 54 st. 1 tač. 2: 'novčana kazna do 40% od osnovne plaće … do
šest mjeseci', a stop on pay rises, or the end of employment. -/
def federalSevereByReference : Norm Situation Sanction where
  source := fedLaw "čl. 53 st. 3; čl. 54 st. 1 tač. 2"
  enacted := 20050816
  scope := fun s => s.employee = true ∧ InFederalScope s ∧
    ((s.leftDuringWork = true ∧ (s.approved = false ∨ s.unjustified = true)) ∨ s.otherDisciplineBreach = true)
  exceptions := [federalCriminalStay]
  deontic := .duty fun _ c => c = .none ∨ c = .raiseStop ∨ c = .dismissal ∨ ∃ p m, c = .fine p m ∧ p ≤ 40 ∧ m ≤ 6

/-- An employee of a cantonal ministry leaves the workplace during working time without the superior's approval, by own
fault; no criminal proceedings; the disciplinary proceedings are new. -/
def witness : Situation where
  employee := true
  body := .cantonal
  inCanton := true
  leftDuringWork := true
  approved := false
  unjustified := true
  otherDisciplineBreach := false
  atFault := true
  criminalProceedings := false
  begunBefore14_13 := false

/-- Within the federal act the light item, being narrower, prevails over the reference to the civil service law. -/
theorem light_settled_over_reference : Settled federalWarningOnly federalSevereByReference := by
  refine settled_specialis_within_act rfl rfl rfl ⟨?_, ?_⟩ (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · intro t ⟨h1, h2, h3, h4⟩
    exact ⟨h1, h2, Or.inl ⟨h3, h4⟩⟩
  · refine ⟨{ witness with leftDuringWork := false, otherDisciplineBreach := true }, ?_, ?_⟩
    · simp [federalSevereByReference, InFederalScope, witness]
    · simp [federalWarningOnly, witness]

theorem canton_applies : cantonFine.applies witness := by
  simp [Norm.applies, cantonFine, InCantonScope, witness, cantonCriminalStay, cantonOldProceedings]

theorem federal_applies : federalWarningOnly.applies witness := by
  simp [Norm.applies, federalWarningOnly, InFederalScope, witness, federalCriminalStay]

/-- Witness: an employee of a ministry of the canton leaves work during working time without approval. The canton's law
lets the head fine the employee 15 % of pay for one month; under the federal law the same light breach allows only a
warning or a public warning. -/
theorem conflict : GenuineConflict cantonFine federalWarningOnly := by
  refine ⟨witness, ⟨canton_applies, federal_applies, .fine 15 1, ?_, ?_⟩, ?_⟩
  · exact Or.inr ⟨15, 1, rfl, by decide, by decide, by decide⟩
  · simp
  · exact unsettled_of_order_ne (by simp [cantonFine, federalWarningOnly, cantonCivilLaw, fedLaw])
      (fun h => h) (fun h => h)

end BihLaw.Findings.Bih1374CrossCheck
