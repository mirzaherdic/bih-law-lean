import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0983, cross-check (MH-1204)

Second formalization, written without reading `BihLaw.Findings.Bih0983` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1204 and the text in `corpus/`.

**What does not collide.** A carer with secondary medical school may give care (framework law čl. 29 st. 3) and may
assist in the programme (čl. 30). The cantonal law could be saved if its carers did only that; čl. 3 tač. l defines
them as qualified "da se bavi njegom i zaštitom". But čl. 41 st. 1 has them perform "odgojno-obrazovni rad", st. 2
makes "odgoj, obrazovanje" their primary task, and čl. 28 st. 4 names them, beside the educators and not under them,
as those who carry the programme out. Assistants are a separate category (čl. 43 st. 1, 'saradnik').
-/

namespace BihLaw.Findings.Bih0983CrossCheck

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

/-- A worker in a group in which the comprehensive development programme is carried out. -/
structure Situation where
  /-- the institution is a registered preschool institution, public or private -/
  preschool : Bool
  /-- it is in Zeničko-dobojski kanton -/
  inCanton : Bool
  /-- the programme is the Cjeloviti razvojni program (cantonal čl. 28; framework law čl. 23 tač. a) -/
  comprehensive : Bool
  post : Post
  schooling : Schooling
  /-- the schooling is of the medical or paediatric branch -/
  medical : Bool
  /-- established fitness for the work (cantonal čl. 42 st. 1) -/
  healthFit : Bool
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

/-- Cantonal čl. 41 st. 1: "Odgojno-obrazovni rad u predškolskoj ustanovi obavljaju odgajatelji, njegovatelji i
stručni saradnici."; čl. 28 st. 4: "Cjeloviti razvojni program realizuju njegovatelji i odgajatelji."; čl. 42 st. 4:
"Posao njegovatelja mogu obavljati lica sa najmanje srednjom stručnom spremom medicinskog ili pedijatrijskog
smjera/medicinskog usmjerenja."; st. 1: health fitness. In force from 6. 6. 2026 (čl. 87). -/
def carersCarryOut : Norm Situation Conduct :=
  { source := zdk "čl. 41 st. 1, čl. 28 st. 4, čl. 42 st. 1 i 4"
    enacted := 20260606
    scope := fun s => 20260606 ≤ s.day ∧ s.preschool = true ∧ s.inCanton = true ∧ s.comprehensive = true ∧
      s.post = .carer ∧ s.medical = true ∧ s.healthFit = true
    deontic := .permission fun _ c => c = .carriesOutProgramme ∨ c = .careOnly }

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

/-- A carer with secondary medical school, first employed in 2026 (the date only an example). -/
def witness : Situation :=
  { preschool := true, inCanton := true, comprehensive := true, post := .carer, schooling := .secondary
    medical := true, healthFit := true, over20Years := false, employedBeforeFramework := false, day := 20261224 }

theorem state_applies : programmesByHigherEducated.applies witness := by
  refine ⟨by simp [programmesByHigherEducated, witness], ?_⟩
  intro e he
  simp [programmesByHigherEducated] at he
  rcases he with rfl | rfl <;> simp [longServingEducator, transitional, witness]

/-- Witness: a carer with secondary medical school, newly employed in a preschool institution of the canton, carries
out the educational content of the comprehensive programme. The cantonal law allows it; the framework law reserves it
to educators and specialists with higher education, and the carer is neither, nor covered by the transitional rules.
The two laws belong to different legal orders and neither yields to the other. -/
theorem conflict : GenuineConflict carersCarryOut programmesByHigherEducated := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl (by simp [carersCarryOut, witness]), state_applies, ?_⟩,
    unsettled_of_order_ne (by simp [carersCarryOut, programmesByHigherEducated, zdk, okvirni]) id id⟩
  exact ⟨.carriesOutProgramme, Or.inl rfl, fun h => by simpa [witness] using h rfl⟩

end BihLaw.Findings.Bih0983CrossCheck
