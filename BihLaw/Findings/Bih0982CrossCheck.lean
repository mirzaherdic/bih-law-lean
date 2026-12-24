import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0982, cross-check (MH-1203)

Second formalization, written without reading `BihLaw.Findings.Bih0982` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1203 and the text in `corpus/` of Zeničko-dobojski kanton's Zakon o
predškolskom odgoju i obrazovanju (12/26, "ZDK") and the state Okvirni zakon o predškolskom odgoju i obrazovanju u BiH
(88/07, "OZ"), which binds the canton and its institutions (OZ čl. 3, čl. 53 st. 2).

**One programme.** ZDK's Obavezni program is for children in the year before school "koja nisu obuhvaćena Cjelovitim
razvojnim programom" (čl. 29 st. 1); OZ čl. 23 tač. e lists among the programmes of preschool institutions "programi za
djecu pred polazak u školu ako nisu obuhvaćena nekim oblikom predškolskog odgoja i obrazovanja". OZ čl. 29 st. 2 speaks
of "različite programe predškolskog odgoja i obrazovanja", so of this one too. Only the programme held in a preschool
institution (ZDK čl. 29 st. 3) is modelled; in a primary school (st. 4) it could be asked whether čl. 29 st. 2 applies.

**What rests on a determination.** ZDK does not say that 'druga stručna lica' may lack higher education; it names no
level. The two collide only where a person without it counts as a 'stručno lice' and the case as 'iznimni'. Both are
open terms, which the Ministry decides when it gives consent. The act does not bar the reading: its own definition of
the educator is "stručno lice kvalificirano za realizaciju …" (čl. 3 tač. k), and an educator may have the VI level
(čl. 42 st. 2). If the Ministry consents only to people with higher education, that part of the collision never arises.

**OZ čl. 24 st. 2** has the programmes set "profili i školska sprema zaposlenih" with the authorities' consent. It is
read within čl. 29 st. 2 and čl. 1 st. 2 ("standardi … ne mogu se smanjivati"): the programmes specify who among those
qualified, they do not lower the level.
-/

namespace BihLaw.Findings.Bih0982CrossCheck

open BihLaw

inductive Level where
  | srednja
  | visa
  | visoka
  deriving DecidableEq, Repr

/-- What the person is by profession, as OZ čl. 29 st. 2 lists it. -/
inductive Profession where
  | educator
  /-- 'pedagozi, specijalni pedagozi, logopedi, psiholozi, ljekari, socijalni radnici' -/
  | listedSpecialist
  | other
  deriving DecidableEq, Repr

/-- In what capacity the person takes part in the programme. -/
inductive Role where
  /-- 'realizator' -/
  | carriesOut
  | assistantOrVolunteer
  deriving DecidableEq, Repr

/-- The compulsory programme before school held in a preschool institution of the canton, and a person for it. -/
structure Situation where
  /-- the day of the work, `YYYYMMDD` -/
  day : Nat
  profession : Profession
  level : Level
  /-- the Ministry consents to this person carrying out the programme -/
  ministryConsent : Bool
  yearsOfService : Nat
  /-- already employed, with a transitional period of the canton's law still running (OZ čl. 54 st. 3) -/
  inTransition : Bool
  deriving DecidableEq, Repr

structure Conduct where
  role : Role
  deriving DecidableEq, Repr

def zdk (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law
    act := "Zakon o predškolskom odgoju i obrazovanju"
    gazette := "Službene novine Zeničko-dobojskog kantona 12/26", article }

def oz (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 88/07", article }

def exceptionalCase : OpenTerm Situation :=
  { term := "u iznimnim slučajevima", source := zdk "čl. 29 st. 6"
    decidedBy := "the canton's Ministry of education, when it decides on the consent"
    why := "the act names no criteria for an exceptional case" }

def expertPerson : OpenTerm Situation :=
  { term := "druga stručna lica", source := zdk "čl. 29 st. 6"
    decidedBy := "the canton's Ministry of education, when it decides on the consent"
    why := "the act names neither a profession nor a level of education for them" }

/-- ZDK čl. 29 st. 6: "Obavezni program realizuju odgajatelji, a u iznimnim slučajevima realizatori ovog programa mogu
biti i druga stručna lica uz saglasnost Ministarstva." The second half: people who are not educators. In force
6. 6. 2026 (čl. 87). -/
def otherExpertsAllowed : Norm Situation Conduct :=
  { source := zdk "čl. 29 st. 6"
    enacted := 20260606
    scope := fun s => 20260606 ≤ s.day ∧ s.profession ≠ .educator ∧ s.ministryConsent = true ∧
      exceptionalCase.Holds s ∧ expertPerson.Holds s
    deontic := .permission fun _ c => c.role = .carriesOut }

/-- OZ čl. 54 st. 2: educators with "više od 20 godina staža sa višom i srednjom školskom spremom mogu ostati". -/
def longService : Exception Situation :=
  { source := oz "čl. 54 st. 2"
    holds := fun s => s.profession = .educator ∧ 20 < s.yearsOfService ∧ s.level ≠ .visoka }

/-- OZ čl. 54 st. 3: "Prijelazni period za zaposlene s neodgovarajućom stručnom spremom regulira se zakonom koji utvrde
nadležne obrazovne vlasti." -/
def transition : Exception Situation :=
  { source := oz "čl. 54 st. 3", holds := fun s => s.inTransition = true }

/-- OZ čl. 29 st. 2: "Različite programe predškolskog odgoja i obrazovanja u javnom i privatnom sektoru realiziraju
odgajatelji, specijalizirani stručnjaci različitih profila (pedagozi, specijalni pedagozi, logopedi, psiholozi, ljekari,
socijalni radnici) s visokom stručnom spremom." Others only take part, "u svojstvu asistenta i volontera" (čl. 30).
Only the level is encoded, for everyone who carries out a programme; whether the list of professions is closed is left
out, so the duty is the weakest reading. -/
def higherEducationRequired : Norm Situation Conduct :=
  { source := oz "čl. 29 st. 2, čl. 30"
    enacted := 20071121
    scope := fun s => 20071121 ≤ s.day
    exceptions := [longService, transition]
    deontic := .duty fun s c => c.role = .carriesOut → s.level = .visoka }

/-- A person of another profession with a viša qualification, for whom the Ministry has given its consent. -/
def witness : Situation :=
  { day := 20261224, profession := .other, level := .visa, ministryConsent := true
    yearsOfService := 0, inTransition := false }

theorem state_applies : higherEducationRequired.applies witness := by
  refine ⟨by simp [higherEducationRequired, witness], ?_⟩
  intro e he
  simp [higherEducationRequired] at he
  rcases he with h | h <;> subst h <;> simp [longService, transition, witness]

/-- Witness: the Ministry consents that a person with a viša qualification, not an educator, carries out the compulsory
programme in a preschool institution, having found the case exceptional and the person a 'stručno lice' (hypothesis
`h`). ZDK čl. 29 st. 6 then allows it; OZ čl. 29 st. 2 leaves carrying out the programmes to people with higher
education, and čl. 30 lets others take part only as assistants and volunteers. -/
theorem conflict (h : Determined [exceptionalCase, expertPerson] witness) :
    GenuineConflict otherExpertsAllowed higherEducationRequired := by
  have h1 : exceptionalCase.Holds witness := h _ (by simp)
  have h2 : expertPerson.Holds witness := h _ (by simp)
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl
      ⟨by simp [witness], by simp [witness], rfl, h1, h2⟩, state_applies, ⟨.carriesOut⟩, rfl, ?_⟩,
    unsettled_of_order_ne (by simp [otherExpertsAllowed, higherEducationRequired, zdk, oz]) id id⟩
  intro hc
  exact absurd (hc rfl) (by simp [witness])

/-- With higher education the person breaks nothing encoded here: a consent limited to such people avoids it. -/
theorem no_conflict_with_higher_education {s : Situation} (h : s.level = .visoka) :
    ¬ GenuineConflictAt otherExpertsAllowed higherEducationRequired s := by
  intro ⟨⟨_, _, c, _, hn⟩, _⟩
  exact hn fun _ => h

end BihLaw.Findings.Bih0982CrossCheck
