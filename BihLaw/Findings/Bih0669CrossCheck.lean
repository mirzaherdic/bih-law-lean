import BihLaw.Defeasible

/-!
# BIH-0669, cross-check (MH-1101)

Independent second formalization, written from the claim and the articles only.

The framework law ends the full-time status of a student who renews the same year twice without meeting
the conditions for the next one. Tuzlanski kanton repeats the rule (čl. 117 st. 2) and then lets that
person, at a public institution, continue the started study on request as a self-financing full-time
student (st. 3).

**Reading.** Čl. 41 st. 2 says that the status ends ('prestaje'); it does not say in words whether it can be
acquired again. `conflict` rests on the reading that the ending lasts for the study in which it occurred.
`no_collision_if_reacquirable` shows the other reading, under which the canton's rule comes after an ending
that did take place.
-/

namespace BihLaw.Findings.Bih0669CrossCheck

structure Student where
  /-- 'redovni student' (cantonal čl. 2 st. 1 tač. u: financed from the budget or self-financing) -/
  fullTime : Bool
  /-- how often the same year of study was renewed ('dva puta obnovi istu studijsku godinu') -/
  renewalsOfSameYear : Nat
  /-- 'stekne uslove za upis u višu godinu studija' -/
  meetsConditionsForNextYear : Bool
  /-- 'na javnoj visokoškolskoj ustanovi' -/
  publicInstitution : Bool
  /-- 'na zahtjev' -/
  requestsToContinue : Bool
  /-- enrolled at a theological faculty or school (framework čl. 65, cantonal čl. 160) -/
  theological : Bool

/-- What happens to the student in the started study after the second failed renewal. -/
inductive Outcome where
  | continuesFullTimeBudget
  | continuesFullTimeSelfFinancing
  | continuesPartTime
  | leaves
  deriving DecidableEq

/-- Both kinds of financing are full-time status (cantonal čl. 2 st. 1 tač. u: "Redovan student je
student koji se finansira iz budžeta Kantona ili se samostalno finansira"); the framework law makes no
difference by financing. -/
def Outcome.FullTime (o : Outcome) : Prop :=
  o = .continuesFullTimeBudget ∨ o = .continuesFullTimeSelfFinancing

/-- The common condition of framework čl. 41 st. 2 and cantonal čl. 117 st. 2. -/
def LosesStatus (s : Student) : Prop :=
  s.fullTime = true ∧ 2 ≤ s.renewalsOfSameYear ∧ s.meetsConditionsForNextYear = false

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 59/07, 59/09", article }

def cantonalSource (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law
    act := "Zakon o visokom obrazovanju"
    gazette := "Službene novine Tuzlanskog kantona 21/21 – prečišćeni tekst, 22/21 – autentično tumačenje, 5/22, 11/22, 16/22, 5/25, 14/25"
    article }

/-- Framework law čl. 41 st. 2: "Status redovnog studenta prestaje i kada redovni student dva puta
obnovi istu studijsku godinu i ne stekne uslove za upis u višu godinu studija." No exception by
financing or on request; čl. 65 excludes theological institutions; čl. 63 st. 1 binds the cantons. -/
def framework : Norm Student Outcome where
  source := frameworkSource "čl. 41 st. 2"
  scope := LosesStatus
  exceptions := [{ source := frameworkSource "čl. 65", holds := fun s => s.theological = true }]
  deontic := .duty fun _ o => ¬ o.FullTime

/-- Cantonal law čl. 117 st. 3: "Lice koje je izgubilo status redovnog studenta na javnoj visokoškolskoj
ustanovi iz razloga utvrđenog u stavu (2) ovog člana, može na zahtjev nastaviti započeti studij u statusu
redovnog studenta koji se sam finansira." St. 2 has the framework law's condition word for word. -/
def cantonal : Norm Student Outcome where
  source := cantonalSource "čl. 117 st. 3"
  scope := fun s => LosesStatus s ∧ s.publicInstitution = true ∧ s.requestsToContinue = true
  exceptions := [{ source := cantonalSource "čl. 160 st. 1", holds := fun s => s.theological = true }]
  deontic := .permission fun _ o => o = .continuesFullTimeSelfFinancing

def student : Student :=
  { fullTime := true, renewalsOfSameYear := 2, meetsConditionsForNextYear := false
    publicInstitution := true, requestsToContinue := true, theological := false }

theorem student_loses : LosesStatus student := ⟨rfl, by decide, rfl⟩

/-- Witness: a full-time student of a public university in Tuzla who renewed the second year twice, still
does not meet the conditions for the third, and asks to continue. The canton lets the student go on with the
same study as a full-time student; under the framework law that status has ended. -/
theorem conflict : GenuineConflict cantonal framework := by
  refine ⟨student, ⟨⟨⟨student_loses, rfl, rfl⟩, ?_⟩, ⟨student_loses, ?_⟩,
    .continuesFullTimeSelfFinancing, rfl, fun h => h (Or.inr rfl)⟩, ?_⟩
  · intro e he
    simp only [cantonal, List.mem_singleton] at he
    subst he
    simp [student]
  · intro e he
    simp only [framework, List.mem_singleton] at he
    subst he
    simp [student]
  · exact unsettled_of_order_ne (by simp [cantonal, framework, cantonalSource, frameworkSource])
      (fun h => h) (fun h => h)

/-! ## The other reading: an ended status may be acquired again -/

/-- The course of events: whether the status ended, and what the student did after that. -/
structure Course where
  statusEnded : Bool
  after : Outcome

/-- Čl. 41 st. 2 read as requiring only that the status ends. -/
def endingOnly : Norm Student Course where
  source := frameworkSource "čl. 41 st. 2"
  scope := LosesStatus
  exceptions := framework.exceptions
  deontic := .duty fun _ c => c.statusEnded = true

/-- Čl. 117 st. 3 over courses: it speaks of a person who has lost the status ('izgubilo status'). -/
def cantonalAfterLoss : Norm Student Course where
  source := cantonal.source
  scope := cantonal.scope
  exceptions := cantonal.exceptions
  deontic := .permission fun _ c => c.statusEnded = true ∧ c.after = .continuesFullTimeSelfFinancing

/-- On that reading everything the canton allows honours čl. 41 st. 2, so nothing collides. -/
theorem no_collision_if_reacquirable : ¬ GenuineConflict cantonalAfterLoss endingOnly := by
  intro ⟨_, ⟨_, _, _, hp, hn⟩, _⟩
  exact hn hp.1

end BihLaw.Findings.Bih0669CrossCheck
