import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0984, cross-check (MH-1204)

Second formalization, written without reading `BihLaw.Findings.Bih0984` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1204 and the text in `corpus/`.

**Two groups of workers.** Čl. 31 st. 4 of the cantonal law lets the workers of čl. 3 tač. k, l, n and o carry out
specialised programmes. For the *carer* (tač. l) nothing puts the work under an educator, so the collision needs no
further reading. The *associate* (tač. o) works "pod stručnim nadzorom odgajatelja" and čl. 43 st. 1 has them take part
"uz odgajatelja", as the framework law's čl. 30 has assistants do. The associate collides only if carrying out the
programme (čl. 31 st. 4 'realizuju') is more than that participation. The main theorem therefore rests on the
carer; `conflict_associate` states the other case on that reading.

**Changed after the comparison** (the blind version is the branch's first commit): the additional training was a `Bool`
and is now an `OpenTerm`, as `docs/method/formalizing.md` requires; the associate's supervision (čl. 3 tač. o), only
described before, is now a condition of the cantonal norm.
-/

namespace BihLaw.Findings.Bih0984CrossCheck

open BihLaw

/-- The workers čl. 3 of the cantonal law defines; the state law's names differ (see the norms). -/
inductive Post where
  /-- odgajatelj, čl. 3 tač. k -/
  | educator
  /-- njegovatelj, čl. 3 tač. l -/
  | carer
  /-- stručni saradnik, čl. 3 tač. n -/
  | specialist
  /-- saradnik, čl. 3 tač. o -/
  | associate
  deriving DecidableEq, Repr

inductive Schooling where
  /-- srednja -/
  | secondary
  /-- viša -/
  | college
  /-- visoka -/
  | higher
  deriving DecidableEq, Repr

/-- A worker of a preschool institution and a specialised development programme it offers. -/
structure Situation where
  /-- the institution is a registered preschool institution, public or private -/
  preschool : Bool
  /-- it is in Zeničko-dobojski kanton -/
  inCanton : Bool
  /-- the programme is a Specijalizirani razvojni program (cantonal čl. 31; framework law čl. 23 tač. b) -/
  specialised : Bool
  /-- the Ministry has approved the programme for the year (cantonal čl. 31 st. 3) -/
  approved : Bool
  post : Post
  schooling : Schooling
  /-- the schooling is of the medical (or paediatric) branch -/
  medical : Bool
  /-- the schooling is of the educational branch -/
  educational : Bool
  healthFit : Bool
  /-- works "pod stručnim nadzorom odgajatelja" (čl. 3 tač. o) -/
  supervised : Bool
  over20Years : Bool
  employedBeforeFramework : Bool
  day : Nat
  deriving DecidableEq, Repr

/-- What the worker does in the group. -/
inductive Conduct where
  /-- carries out (realizuje) the educational content of the programme in their own right -/
  | carriesOutProgramme
  /-- gives care and health protection only (framework law čl. 29 st. 3) -/
  | careOnly
  /-- takes part as an assistant or volunteer beside those who carry it out (framework law čl. 30) -/
  | assists
  deriving DecidableEq, Repr

def zdk (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law
    act := "Zakon o predškolskom odgoju i obrazovanju"
    gazette := "Službene novine Zeničko-dobojskog kantona 12/26", article }

def okvirni (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 88/07", article }

/-- Čl. 54 st. 2 of the framework law: "Odgajatelji koji imaju više od 20 godina staža sa višom i srednjom školskom
spremom mogu ostati u odgojno-obrazovnom procesu do odlaska u penziju." -/
def longServingEducator : Exception Situation :=
  { source := okvirni "čl. 54 st. 2"
    holds := fun s => s.post = .educator ∧ s.over20Years = true }

/-- Čl. 54 st. 3 of the framework law: "Prijelazni period za zaposlene s neodgovarajućom stručnom spremom regulira se
zakonom koji utvrde nadležne obrazovne vlasti." Read as widely as it can be: everyone already employed when the law
entered into force (21. 11. 2007) is left out. -/
def transitional : Exception Situation :=
  { source := okvirni "čl. 54 st. 3", holds := fun s => s.employedBeforeFramework = true }

/-- Cantonal čl. 31 st. 4: no level, length or certificate of the training is named. -/
def additionalTraining : OpenTerm Situation :=
  { term := "dodatnu edukaciju iz oblasti koje obuhvata specijalizirani razvojni program"
    source := zdk "čl. 31 st. 4"
    decidedBy := "the Ministry of the canton, when it consents to the specialised programme (čl. 31 st. 3)"
    why := "the law names no level, length or certificate of the additional training" }

/-- The cantonal law's schooling for each post: educators at least level VI or a first-cycle degree and specialists at
least level VII (čl. 42 st. 2, 3; simplified here to 'not secondary' and 'higher', which no theorem below uses); carers "najmanje srednjom stručnom spremom medicinskog ili pedijatrijskog smjera" (čl. 42 st. 4); associates
"s visokom, višom i srednjom stručnom spremom odgojno-obrazovnog i medicinskog smjera" (čl. 43 st. 1, either
branch), under an educator's supervision (čl. 3 tač. o). -/
def qualified (s : Situation) : Prop :=
  match s.post with
  | .educator => s.schooling ≠ .secondary
  | .specialist => s.schooling = .higher
  | .carer => s.medical = true
  | .associate => (s.medical = true ∨ s.educational = true) ∧ s.supervised = true

/-- Cantonal čl. 31 st. 4: "Specijalizirane razvojne programe realizuju radnici iz člana 3. tačaka k), l), n), o)
predškolske ustanove koji imaju dodatnu edukaciju iz oblasti koje obuhvata specijalizirani razvojni program za koji se
traži saglasnost Ministarstva." St. 3: the Ministry's approval. In force from 6. 6. 2026 (čl. 87). -/
def workersCarryOut : Norm Situation Conduct :=
  { source := zdk "čl. 31 st. 4"
    enacted := 20260606
    scope := fun s => 20260606 ≤ s.day ∧ s.preschool = true ∧ s.inCanton = true ∧ s.specialised = true ∧
      s.approved = true ∧ additionalTraining.Holds s ∧ s.healthFit = true ∧ qualified s
    deontic := .permission fun _ c => c = .carriesOutProgramme }

/-- Čl. 29 st. 2 of the framework law: "Različite programe predškolskog odgoja i obrazovanja u javnom i privatnom
sektoru realiziraju odgajatelji, specijalizirani stručnjaci različitih profila (pedagozi, specijalni pedagozi,
logopedi, psiholozi, ljekari, socijalni radnici) s visokom stručnom spremom." It covers the programmes of čl. 23.
What it leaves to others is inside `compliant`: care and health protection (čl. 29 st. 3, medical workers, also with
secondary school), and taking part "u svojstvu asistenta i volontera" (čl. 30). Čl. 3 obliges the cantons and the
institutions to apply the law's norms; čl. 53 st. 2 extends it to private institutions. -/
def programmesByHigherEducated : Norm Situation Conduct :=
  { source := okvirni "čl. 29 st. 2"
    enacted := 20071121
    scope := fun s => 20071121 ≤ s.day ∧ s.preschool = true
    exceptions := [longServingEducator, transitional]
    deontic := .duty fun s c =>
      c = .carriesOutProgramme →
        (s.post = .educator ∨ s.post = .specialist) ∧ s.schooling = .higher }

/-- A carer with secondary medical school and additional training in the programme's field, first employed in 2026. -/
def witness : Situation :=
  { preschool := true, inCanton := true, specialised := true, approved := true, post := .carer
    schooling := .secondary, medical := true, educational := false, healthFit := true, supervised := false
    over20Years := false, employedBeforeFramework := false, day := 20261224 }

/-- The same with an associate. -/
def associateWitness : Situation := { witness with post := .associate, supervised := true }

theorem state_applies (s : Situation) (hd : 20071121 ≤ s.day) (hp : s.preschool = true)
    (hy : s.over20Years = false) (he : s.employedBeforeFramework = false) :
    programmesByHigherEducated.applies s := by
  refine ⟨⟨hd, hp⟩, ?_⟩
  intro e hm
  simp [programmesByHigherEducated] at hm
  rcases hm with rfl | rfl <;> simp [longServingEducator, transitional, hy, he]

/-- Witness: a carer with secondary medical school and additional training, say in music, newly employed in a preschool
institution of the canton, carries out an approved specialised music programme. Čl. 31 st. 4 allows it; the framework
law reserves its programmes, the specialised ones included (čl. 23 tač. b), to educators and specialists with higher
education. It is neither care nor assistance. Different legal orders, and neither law yields to the other.
It holds if the Ministry judges the training sufficient. -/
theorem conflict (h : additionalTraining.Holds witness) :
    GenuineConflict workersCarryOut programmesByHigherEducated := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl
    ⟨by decide, rfl, rfl, rfl, rfl, h, rfl, rfl⟩,
    state_applies _ (by decide) rfl rfl rfl, ?_⟩,
    unsettled_of_order_ne (by simp [workersCarryOut, programmesByHigherEducated, zdk, okvirni]) id id⟩
  exact ⟨.carriesOutProgramme, rfl, fun h => by simpa [witness] using h rfl⟩

/-- The associate: the same collision, on the reading that 'realizuju' in čl. 31 st. 4 lets the associate carry the
programme out and not only take part in it beside an educator. -/
theorem conflict_associate (h : additionalTraining.Holds associateWitness) :
    GenuineConflictAt workersCarryOut programmesByHigherEducated associateWitness := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl
    ⟨by decide, rfl, rfl, rfl, rfl, h, rfl, Or.inl rfl, rfl⟩,
    state_applies _ (by decide) rfl rfl rfl, ?_⟩,
    unsettled_of_order_ne (by simp [workersCarryOut, programmesByHigherEducated, zdk, okvirni]) id id⟩
  exact ⟨.carriesOutProgramme, rfl, fun h => by simpa [associateWitness, witness] using h rfl⟩

end BihLaw.Findings.Bih0984CrossCheck
