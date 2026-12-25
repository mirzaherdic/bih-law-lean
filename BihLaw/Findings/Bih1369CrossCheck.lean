import BihLaw.Defeasible

/-!
# BIH-1369, cross-check (MH-1337)

Two days' unexcused absence of an employee in Zapadnohercegovački kanton: severe (canton) against light (FBiH).

Written from the claim and the articles in `corpus/` alone, before the first module was opened.

The federal reading. Čl. 53 st. 3 makes severe the breaches 'utvrđene za državne službenike u Zakonu o državnoj
službi', and that law's čl. 55 st. 2 h) names 'neopravdan izostanak s posla' without a length. Read alone it would make
the two days severe too. But čl. 53 st. 2 tač. 4 names exactly two days in a row (or three in a month) as light, for
employees; with st. 3 covering them as well, it would never have an effect. `light_settled_over_reference` proves that
within the federal act the narrower item prevails. Absences longer than the ones named are left out of the item here.

Changed after the comparison with the first module: 'neopravdan' was a plain fact in the blind version. Whether reasons
excuse an absence is for the disciplinary body, so it is now an open term, one for each law, as in the first module.

Čl. 52 of the federal law lets other laws and cantonal regulations set breaches; it does not let them reclassify those
its own čl. 53 names, and čl. 54 fixes the measures for the breaches 'iz člana 53', so it is no yielding clause.

Priority. ŽZH law čl. 62 says that on the canton's territory 'se prestaje primjenjivati' the federal law (49/05).
It is a clause of another legal order, so it settles nothing here (`Norm.overrides` works within one order); the
federal law does not yield to cantonal laws: its čl. 79 obliges the cantons to repeal ('staviti van snage') their
own laws on employees. Which law governs at all is a separate question and is not decided here.
-/

namespace BihLaw.Findings.Bih1369CrossCheck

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
  /-- longest run of days absent one after another -/
  daysInRow : Nat
  /-- days absent in one month -/
  daysInMonth : Nat
  /-- the breach is the result of the employee's fault ('njegove krivice', ŽZH civil servants law čl. 61 st. 1) -/
  atFault : Bool
  /-- criminal proceedings run on the same facts -/
  criminalProceedings : Bool
  /-- the disciplinary proceedings began before the amending law 14/13 entered into force -/
  begunBefore14_13 : Bool

inductive Grade where
  | light | severe
  deriving DecidableEq

inductive Sanction where
  | none | warning | publicWarning | fine | rankingBan | raiseStop | demotion | dismissal
  deriving DecidableEq

/-- How the body deals with the breach: the grade it finds and the sanction it imposes. -/
structure Decision where
  grade : Grade
  sanction : Sanction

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

/-- 'neopravdan' in ŽZH civil servants law čl. 61 st. 4 g). -/
def cantonUnexcused : OpenTerm Situation where
  term := "neopravdan izostanak"
  source := cantonCivilLaw "čl. 61 st. 4 tač. g"
  decidedBy := "the disciplinary council (Stegovno vijeće, čl. 62 st. 3)"
  why := "the law gives no list of reasons that excuse an absence"

/-- 'neopravdan' in the federal law. -/
def federalUnexcused : OpenTerm Situation where
  term := "neopravdan izostanak"
  source := fedLaw "čl. 53 st. 2 tač. 4"
  decidedBy := "the first-instance disciplinary commission (čl. 56 st. 1)"
  why := "the law gives no list of reasons that excuse an absence"

/-- ŽZH law čl. 51 st. 1: 'Odredbe Zakona o državnim službenicima … koje se odnose na stegovnu odgovornost državnih
službenika, primjenjuju se i na namještenike'. That law, čl. 61 st. 4: 'Teške povrede službene dužnosti su: … g)
neopravdan izostanak s posla dva ili više dana.' Čl. 61 st. 1: 'nastale kao rezultat njegove krivice'. Čl. 63 st. 2:
for severe breaches a ban on competitions, a fine, a move to a lower post or 'd) prestanak radnog odnosa'; they 'mogu
se izreći', so no sanction is open too. -/
def cantonSevere : Norm Situation Decision where
  source := cantonCivilLaw "čl. 61 st. 4 tač. g; čl. 63 st. 2; Zakon o namještenicima čl. 51 st. 1"
  enacted := 20130801
  scope := fun s => s.employee = true ∧ InCantonScope s ∧ cantonUnexcused.Holds s ∧ s.atFault = true ∧
    (2 ≤ s.daysInRow ∨ 2 ≤ s.daysInMonth)
  exceptions := [cantonCriminalStay, cantonOldProceedings]
  deontic := .duty fun _ d => d.grade = .severe ∧
    (d.sanction = .none ∨ d.sanction = .rankingBan ∨ d.sanction = .fine ∨ d.sanction = .demotion ∨
      d.sanction = .dismissal)

/-- FBiH law čl. 53 st. 2: 'Lahke povrede službene dužnosti su: … 4) neopravdan izostanak sa posla dva dana uzastopno
ili tri dana tokom jednog mjeseca;'. Čl. 54 st. 1 tač. 1: 'za lahke povrede službene dužnosti izriču se disciplinske
mjere: - opomena, - javna opomena'. -/
def federalLight : Norm Situation Decision where
  source := fedLaw "čl. 53 st. 2 tač. 4; čl. 54 st. 1 tač. 1"
  enacted := 20050816
  scope := fun s => s.employee = true ∧ InFederalScope s ∧ federalUnexcused.Holds s ∧
    (s.daysInRow = 2 ∨ s.daysInMonth = 3)
  exceptions := [federalCriminalStay]
  deontic := .duty fun _ d => d.grade = .light ∧
    (d.sanction = .none ∨ d.sanction = .warning ∨ d.sanction = .publicWarning)

/-- FBiH law čl. 53 st. 3 with čl. 55 st. 2 h) of the Zakon o državnoj službi ('neopravdan izostanak s posla'): the
general rule for any unexcused absence. -/
def federalSevereByReference : Norm Situation Decision where
  source := fedLaw "čl. 53 st. 3; čl. 54 st. 1 tač. 2"
  enacted := 20050816
  scope := fun s => s.employee = true ∧ InFederalScope s ∧ federalUnexcused.Holds s ∧ 1 ≤ s.daysInMonth + s.daysInRow
  exceptions := [federalCriminalStay]
  deontic := .duty fun _ d => d.grade = .severe ∧
    (d.sanction = .none ∨ d.sanction = .fine ∨ d.sanction = .raiseStop ∨ d.sanction = .dismissal)

/-- An employee of a cantonal ministry, by own fault, stays away from work without excuse on two days in a row; no
criminal proceedings; the disciplinary proceedings are new. -/
def witness : Situation where
  employee := true
  body := .cantonal
  inCanton := true
  daysInRow := 2
  daysInMonth := 2
  atFault := true
  criminalProceedings := false
  begunBefore14_13 := false

/-- Within the federal act the light item, being narrower, prevails over the reference to the civil service law
(given that some unexcused absence of another length exists, which the open term keeps from being proved). -/
theorem light_settled_over_reference (h : ∃ s : Situation, federalSevereByReference.scope s ∧
    s.daysInRow ≠ 2 ∧ s.daysInMonth ≠ 3) : Settled federalLight federalSevereByReference := by
  refine settled_specialis_within_act rfl rfl rfl ⟨?_, ?_⟩ (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · intro t ⟨h1, h2, h3, h4⟩
    exact ⟨h1, h2, h3, by omega⟩
  · obtain ⟨s, hs, h1, h2⟩ := h
    exact ⟨s, hs, fun hl => hl.2.2.2.elim h1 h2⟩

theorem canton_applies (h : cantonUnexcused.Holds witness) : cantonSevere.applies witness := by
  refine ⟨⟨rfl, ⟨rfl, Or.inl rfl⟩, h, rfl, Or.inl (by decide)⟩, ?_⟩
  simp [cantonSevere, witness, cantonCriminalStay, cantonOldProceedings]

theorem federal_applies (h : federalUnexcused.Holds witness) : federalLight.applies witness := by
  refine ⟨⟨rfl, Or.inr (Or.inl rfl), h, Or.inl rfl⟩, ?_⟩
  simp [federalLight, witness, federalCriminalStay]

/-- Witness: an employee of a ministry of the canton misses work without excuse on two days in a row. Čl. 61 st. 4 g)
('dva ili više dana'), applied to employees by čl. 51 st. 1, makes it a severe breach; čl. 53 st. 2 tač. 4 of the
federal law makes the same two days a light one. No decision grades it both ways.
The theorem takes as given that the absence is found unexcused under both laws. -/
theorem conflict (h : Determined [cantonUnexcused, federalUnexcused] witness) :
    GenuineConflict cantonSevere federalLight := by
  refine ⟨witness, ⟨canton_applies (h _ (by simp)), federal_applies (h _ (by simp)), ?_⟩, ?_⟩
  · intro d ⟨⟨h1, _⟩, ⟨h2, _⟩⟩
    rw [h1] at h2
    cases h2
  · exact unsettled_of_order_ne (by simp [cantonSevere, federalLight, cantonCivilLaw, fedLaw]) (fun h => h) (fun h => h)

/-- Even without the grade, a dismissal the canton's law permits is one the federal law excludes. -/
theorem dismissal_only_in_canton :
    ∃ d : Decision, (d.grade = .severe ∧ d.sanction = .dismissal) ∧
      ¬ (d.sanction = .none ∨ d.sanction = .warning ∨ d.sanction = .publicWarning) :=
  ⟨⟨.severe, .dismissal⟩, ⟨rfl, rfl⟩, by simp⟩

end BihLaw.Findings.Bih1369CrossCheck
