import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0728, cross-check (MH-1121)

Second formalization, written without reading `BihLaw.Findings.Bih0728` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1121 and the text in `corpus/`: OZ = Okvirni zakon o osnovnom i
srednjem obrazovanju u BiH (18/03), ZOOO = Закон о основном одгоју и образовању of Bosansko-podrinjski kanton Goražde
(5/16, 9/20, 8/23, 6/25).

**What the state law fixes.** Čl. 12 st. 1 sends every pupil of compulsory age to the school of the enrolment area where
they live, st. 2 makes attending that school compulsory "osim ako učenik ne pohađa privatnu školu ili je izuzet od
pohađanja škole kao što je to predviđeno ovim zakonom". "Ovim zakonom" is the framework law: the only exemption it knows
is st. 3, by the ministry, on the parents' request, to protect the child's rights. It has no provision on disciplinary
transfer (no 'premještaj' or 'isključenje' in the act), and a cantonal law cannot add an exemption to a closed list that
binds it (čl. 1 st. 16). ZOOO čl. 18 st. 3–5 repeats the same rules, so the cantonal law itself has the area school as
the rule.

**What could reconcile them.** The other school may serve the pupil's home too (areas that overlap): then the transfer
keeps the pupil in "školu u upisnom području", and nothing collides (`no_clash_same_area`). The Ministry's decision on
the parents' appeal (čl. 67 st. 9) is no exemption under st. 3: the parents contest the transfer, they do not ask for it.
-/

namespace BihLaw.Findings.Bih0728CrossCheck

open BihLaw

/-- One pupil of a regular primary school in the canton. -/
structure Situation where
  /-- in the age of compulsory schooling (OZ čl. 12 st. 1) -/
  compulsoryAge : Bool
  /-- the school is in Bosansko-podrinjski kanton Goražde -/
  inCanton : Bool
  /-- attends a private school (OZ čl. 12 st. 2) -/
  privateSchool : Bool
  /-- the ministry exempted the pupil on the parents' request (OZ čl. 12 st. 3) -/
  exemptedOnRequest : Bool
  /-- 1 to 9 -/
  grade : Nat
  /-- recorded unexcused absence from classes (ZOOO čl. 67 st. 1) -/
  unexcusedAbsence : Bool
  /-- the lighter measures of čl. 67 st. 2 tač. a–e were imposed before (st. 4) -/
  lighterMeasuresImposed : Bool
  /-- an appeal against the measure is pending and suspends it (st. 5, 6, 9) -/
  appealPending : Bool
  /-- the pupil's home is also in the enrolment area of the nearest other school -/
  homeInOtherArea : Bool
  deriving DecidableEq, Repr

/-- The school the pupil attends. -/
inductive Conduct where
  /-- the public school of the enrolment area in which the pupil lives -/
  | areaSchool
  /-- the nearest other primary school in the canton -/
  | nearestOther
  deriving DecidableEq, Repr

def oz (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 18/03", article }

def zooo (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Закон о основном одгоју и образовању"
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 5/16, 9/20, 8/23, 6/25", article }

/-- "који се непримјерено односи према учењу, наставницима, другим ученицима, слободним активностима, школској
имовини". -/
def improperConduct : OpenTerm Situation :=
  { term := "непримјерено односи према учењу, наставницима, другим ученицима, слободним активностима, школској имовини"
    source := zooo "čl. 67 st. 1"
    decidedBy := "the school that imposes the measure, on appeal the school board and the Ministry"
    why := "what conduct is improper is a judgement on each case; the school's rules say more (st. 10)" }

/-- "осим у случајевима теже повреде ученичких дужности". -/
def seriousBreach : OpenTerm Situation :=
  { term := "теже повреде ученичких дужности"
    source := zooo "čl. 67 st. 4"
    decidedBy := "the school that imposes the measure, on appeal the school board and the Ministry"
    why := "the law does not list the serious breaches; the school's rules say more (st. 10)" }

/-- OZ čl. 12 st. 1: "Sve javne osnovne škole imaju upisno područje. Svi učenici u dobi obaveznog pohađanja nastave
upisuju se u školu u upisnom području u kojem su nastanjeni." St. 2: "Pohađanje određene škole je obavezno, osim ako
učenik ne pohađa privatnu školu ili je izuzet od pohađanja škole kao što je to predviđeno ovim zakonom." St. 3: "Na
zahtjev roditelja djeteta, nadležno ministarstvo može, u iznimnim slučajevima, dijete izuzeti …, ako je to potrebno da bi
se zaštitila prava djeteta i ako se nađe da je to najbolje u interesu djeteta." The field records the exemption given. -/
def stateAreaSchool : Norm Situation Conduct :=
  { source := oz "čl. 12 st. 1, 2"
    enacted := 20030701
    scope := fun s => s.compulsoryAge = true
    exceptions :=
      [{ source := oz "čl. 12 st. 2", holds := fun s => s.privateSchool = true },
       { source := oz "čl. 12 st. 3", holds := fun s => s.exemptedOnRequest = true }]
    deontic := .duty fun s c => c = .areaSchool ∨ (c = .nearestOther ∧ s.homeInOtherArea = true) }

/-- ZOOO čl. 67 st. 1: a pupil "који се непримјерено односи …, као и неоправданом изостајању са наставе"; st. 2 tač. ф:
"премјештај у другу најближу основну школу на подручју кантона (ова мјера се може изрећи само за ученике од vi до iX
разреда)"; st. 4: "изричу се поступно, осим у случајевима теже повреде ученичких дужности"; st. 5, 6, 9: the parents'
appeal to the school board, then to the Ministry, whose decision is final, and which puts the measure off. -/
def cantonTransfer : Norm Situation Conduct :=
  { source := zooo "čl. 67 st. 1, 2, 4, 6, 9"
    enacted := 20160506
    scope := fun s => s.inCanton = true ∧ (improperConduct.Holds s ∨ s.unexcusedAbsence = true) ∧
      (6 ≤ s.grade ∧ s.grade ≤ 9) ∧ (s.lighterMeasuresImposed = true ∨ seriousBreach.Holds s) ∧ s.appealPending = false
    deontic := .permission fun _ c => c = .nearestOther }

/-- Every pupil of compulsory age in a public school, not exempted on the parents' request, on whom the transfer may be
imposed and whose home the other school does not serve. -/
theorem collides_every (s : Situation) (hs : cantonTransfer.scope s) (ha : s.compulsoryAge = true)
    (hp : s.privateSchool = false) (he : s.exemptedOnRequest = false) (ho : s.homeInOtherArea = false) :
    Collide cantonTransfer stateAreaSchool s := by
  refine ⟨Norm.applies_of_no_exceptions rfl hs, ⟨ha, ?_⟩, .nearestOther, rfl, ?_⟩
  · intro e hm
    simp only [stateAreaSchool, List.mem_cons, List.not_mem_nil, or_false] at hm
    rcases hm with rfl | rfl
    · simp [hp]
    · simp [he]
  · intro h
    rcases h with h | ⟨_, h⟩
    · cases h
    · rw [ho] at h; cases h

/-- A seventh-grade pupil of the public school of their area, with unexcused absences after all the lighter measures; the
parents asked for nothing, no appeal is pending, and the other school has another area. -/
def witness : Situation :=
  { compulsoryAge := true, inCanton := true, privateSchool := false, exemptedOnRequest := false, grade := 7
    unexcusedAbsence := true, lighterMeasuresImposed := true, appealPending := false, homeInOtherArea := false }

/-- The cantonal law lets the school move the witness to the nearest other school; the state law keeps attendance of the
area school compulsory, and neither of its exceptions holds. Two legal orders, neither norm yields: genuine. The witness
rests on absences and earlier measures, so no open term is needed. -/
theorem conflict : GenuineConflict cantonTransfer stateAreaSchool :=
  ⟨witness,
    collides_every witness ⟨rfl, Or.inr rfl, by decide, Or.inl rfl, rfl⟩ rfl rfl rfl rfl,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: where the other school serves the pupil's home too, nothing collides. -/
theorem no_clash_same_area (s : Situation) (h : s.homeInOtherArea = true) :
    ¬ Collide cantonTransfer stateAreaSchool s := by
  intro ⟨_, _, c, hc, hn⟩
  exact hn (Or.inr ⟨hc, h⟩)

/-- Control: a pupil the ministry exempted on the parents' request is outside the state duty. -/
theorem no_collide_exempted (s : Situation) (h : s.exemptedOnRequest = true) :
    ¬ Collide cantonTransfer stateAreaSchool s :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_of_mem _ (List.mem_singleton.2 rfl), h⟩

end BihLaw.Findings.Bih0728CrossCheck
