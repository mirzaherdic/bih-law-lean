import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0669: full-time status ends after the same year is renewed twice without success (Okvirni zakon o visokom obrazovanju čl. 41 st. 2) vs the student may go on, on request, as a self-financed full-time student (Tuzlanski kanton Zakon o visokom obrazovanju čl. 117 st. 3)

Formalized in MH-735.

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09), čl. 41 st. 2, second
sentence: 'Status redovnog studenta prestaje i kada redovni student dva puta obnovi istu studijsku godinu i ne stekne uslove
za upis u višu godinu studija.'

Zakon o visokom obrazovanju (Službene novine Tuzlanskog kantona 21/21 – prečišćeni tekst, 22/21 – autentično tumačenje,
5/22, 11/22, 16/22, 5/25, 14/25):
* čl. 117 st. 2: the framework's sentence. St. 3: 'Lice koje je izgubilo status redovnog studenta na javnoj visokoškolskoj
  ustanovi iz razloga utvrđenog u stavu (2) ovog člana, može na zahtjev nastaviti započeti studij u statusu redovnog
  studenta koji se sam finansira.' St. 7 calls this 'ponovo stekne status redovnog studenta na osnovu stava (3)'.
* čl. 2 st. 1 tač. u: 'Redovan student je student koji se finansira iz budžeta Kantona ili se samostalno finansira, …'.

Modelling choices.
* Situation: a full-time student who has renewed one year twice and not met the conditions for the next: how he was
  financed, whether the institution is public, whether he asked to go on, whether the institution is theological (outside
  both laws: framework čl. 65 st. 1, TK čl. 160 st. 1).
* Conduct: the status in which he goes on with the study he began, if any.
* The framework (`Reading`), the finding's main doubt:
  - `.fullTimeEnds`, on which `conflict` rests: he may not go on with that study as a full-time student. The framework has
    one 'status redovnog studenta' and does not divide it by financing.
  - `.asFinanced`: only the status he held, with its financing, ends. TK st. 3 still collides for a student who was
    self-financed all along, as it returns the very status he lost (`conflict_asFinanced`); not for one financed from the
    budget (`no_collision_asFinanced_budget`).
  - `.regainable`: the status ends and the framework leaves open its immediate re-acquisition on request, a matter it
    does not regulate (čl. 63 st. 2). `no_collision_regainable` proves that then nothing collides.
  `.fullTimeEnds` is taken over `.regainable` because TK st. 3 has the student 'nastaviti započeti studij', with no new
  enrolment, so on the latter the framework's sentence would have no effect on anyone who asks.
* Binding force: framework čl. 63 st. 1. Whether the State could bind the cantons in higher education is a constitutional
  question this module does not decide (as in the certified BIH-0326 and BIH-0328). No clause of either act orders the
  norms: `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih0669

/-- The status in which a person studies. -/
inductive Status where
  /-- Full-time, financed from the canton's budget. -/
  | fullTimeBudget
  /-- Full-time, self-financed. -/
  | fullTimeSelf
  /-- 'Vanredan student'. -/
  | partTime
  /-- No student of the institution. -/
  | none
  deriving Repr, DecidableEq

/-- TK čl. 2 st. 1 tač. u: both ways of financing make a full-time student. -/
def Status.fullTime : Status → Bool
  | .fullTimeBudget => true
  | .fullTimeSelf => true
  | _ => false

/-- A full-time student who renewed the same year twice and did not meet the conditions for the next. -/
structure Student where
  /-- He was self-financed (otherwise financed from the budget). -/
  selfFinanced : Bool
  /-- The institution is public. -/
  publicInstitution : Bool
  /-- He asked to go on with the study. -/
  request : Bool
  /-- The institution is theological, outside both laws. -/
  theological : Bool
  deriving Repr

/-- The status he held. -/
def Student.held (s : Student) : Status := if s.selfFinanced then .fullTimeSelf else .fullTimeBudget

/-- What framework čl. 41 st. 2 excludes. -/
inductive Reading where
  /-- Going on with the study in any full-time status. -/
  | fullTimeEnds
  /-- Going on in the status held, with its financing. -/
  | asFinanced
  /-- Nothing about what follows on request. -/
  | regainable
  deriving Repr, DecidableEq

/-- The statuses in which he may go on, under each reading. -/
def Reading.lawful : Reading → Student → Status → Prop
  | .fullTimeEnds, _, c => c.fullTime = false
  | .asFinanced, s, c => c ≠ s.held
  | .regainable, _, _ => True

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09",
    article := article }

def tkSource (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law,
    act := "Zakon o visokom obrazovanju",
    gazette := "Službene novine Tuzlanskog kantona 21/21 – prečišćeni tekst, 22/21 – autentično tumačenje, 5/22, 11/22, 16/22, 5/25, 14/25",
    article := article }

/-- Framework čl. 65 st. 1: 'Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije.' -/
def frameworkTheological : Exception Student :=
  { source := frameworkSource "čl. 65 st. 1", holds := fun s => s.theological = true }

/-- TK čl. 160 st. 1: 'Odredbe ovog zakona ne odnose se na teološke fakultete i visoke teološke škole.' -/
def tkTheological : Exception Student :=
  { source := tkSource "čl. 160 st. 1", holds := fun s => s.theological = true }

/-- Framework čl. 41 st. 2, second sentence. Conditions encoded: a full-time student who renewed one year twice without
meeting the conditions for the next (the situation type). Exception: čl. 65 st. 1. Compliant: as the reading says. -/
def framework (r : Reading) : Norm Student Status :=
  { source := frameworkSource "čl. 41 st. 2"
    scope := fun _ => True
    exceptions := [frameworkTheological]
    deontic := .duty r.lawful }

/-- TK čl. 117 st. 3. Conditions encoded: the status was lost for the reason of st. 2 (the situation type), at a public
institution, and the person asks. Exception: čl. 160 st. 1. Allowed: going on as a self-financed full-time student. -/
def tkContinue : Norm Student Status :=
  { source := tkSource "čl. 117 st. 3"
    scope := fun s => s.publicInstitution = true ∧ s.request = true
    exceptions := [tkTheological]
    deontic := .permission fun _ c => c = .fullTimeSelf }

/-- Witness: a budget-financed student at a public institution in the canton renewed the second year twice, did not meet
the conditions for the third, and asks to go on. -/
def witness : Student :=
  { selfFinanced := false, publicInstitution := true, request := true, theological := false }

theorem framework_applies (r : Reading) (b : Bool) :
    (framework r).applies { witness with selfFinanced := b } := by
  refine ⟨trivial, ?_⟩
  intro e he
  cases List.mem_singleton.mp he
  exact Bool.noConfusion

theorem tk_applies (b : Bool) : tkContinue.applies { witness with selfFinanced := b } := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he
  cases List.mem_singleton.mp he
  exact Bool.noConfusion

/-- The framework ends the student's full-time status; the TK law lets him go on with the same study full-time, paying for
it himself. Different legal orders and no deferring clause: genuine, on the reading `.fullTimeEnds`. -/
theorem conflict : GenuineConflict (framework .fullTimeEnds) tkContinue :=
  ⟨witness, ⟨framework_applies _ false, tk_applies false,
    ⟨.fullTimeSelf, rfl, fun h => Bool.noConfusion (show true = false from h)⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Even if only the status as financed ends, a student who was self-financed gets back the status he lost. -/
theorem conflict_asFinanced : GenuineConflict (framework .asFinanced) tkContinue :=
  ⟨{ witness with selfFinanced := true }, ⟨framework_applies _ true, tk_applies true,
    ⟨.fullTimeSelf, rfl, fun h => h rfl⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- On that reading a student financed from the budget may go on self-financed. -/
theorem no_collision_asFinanced_budget (s : Student) (h : s.selfFinanced = false) :
    ¬ Collide (framework .asFinanced) tkContinue s := by
  rintro ⟨_, _, c, hc, hn⟩
  cases (show c = Status.fullTimeSelf from hc)
  apply hn
  show Status.fullTimeSelf ≠ s.held
  simp [Student.held, h]

/-- If the framework leaves re-acquisition open, nothing collides. -/
theorem no_collision_regainable (s : Student) : ¬ Collide (framework .regainable) tkContinue s :=
  fun ⟨_, _, _, _, hn⟩ => hn trivial

end BihLaw.Findings.Bih0669
