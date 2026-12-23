import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0740: full-time status ends after the same year is renewed twice without success (Okvirni zakon o visokom obrazovanju čl. 41 st. 2) vs the student may go on, on request, as a self-financed full-time student (Bosansko-podrinjski kanton Goražde Закон о високом образовању čl. 119 st. 3)

Formalized in MH-763, in the shape of BIH-0669 (Tuzlanski kanton).

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09), čl. 41 st. 2, second
sentence: 'Status redovnog studenta prestaje i kada redovni student dva puta obnovi istu studijsku godinu i ne stekne uslove
za upis u višu godinu studija.'

Закон о високом образовању (Službene novine Bosansko-podrinjskog kantona Goražde 3/26; the Serbian edition, as adopted):
* čl. 119 st. 2: the framework's sentence. St. 3: 'Лице које је изгубило статус редовног студента на јавној високошколској
  установи из разлога утврђеног у ставу (2) овог члана, може на захтјев наставити започети студиј у статусу редовног
  студента који се сам финансира.' St. 6 calls this 'поново стекне статус редовног студента на основу става (3)'.
* čl. 2 st. 1 tač. у: 'Редован студент је студент који се финансира из Буџета Кантона или се самостално финансира, …'.

Modelling choices.
* Situation: a full-time student who has renewed one year twice and not met the conditions for the next: how he was
  financed, whether the institution is public, whether he asked to go on, whether the institution is theological.
* Conduct: the status in which he goes on with the study he began, if any. The fees of st. 6–10 are left out: they price
  the status and set no condition for getting it.
* The framework (`Reading`), the finding's main doubt:
  - `.fullTimeEnds`, on which `conflict` rests: he may not go on with that study as a full-time student. The framework has
    one 'status redovnog studenta' and does not divide it by financing.
  - `.asFinanced`: only the status he held, with its financing, ends. BPK st. 3 still collides for a student who was
    self-financed all along, as it returns the very status he lost (`conflict_asFinanced`); not for one financed from the
    budget (`no_collision_asFinanced_budget`).
  - `.regainable`: the status ends and the framework leaves open its immediate re-acquisition on request, a matter it
    does not regulate (čl. 63 st. 2). `no_collision_regainable` proves that then nothing collides.
  `.fullTimeEnds` is taken over `.regainable` because BPK st. 3 has the student 'наставити започети студиј', with no new
  enrolment, so on the latter the framework's sentence would have no effect on anyone who asks.
* Theological institutions are outside the framework law only (čl. 65 st. 1), an `Exception` of its norm: the BPK act has no
  such clause. The witness is not theological.
* Binding force: framework čl. 63 st. 1 ('kantonalni zakoni iz oblasti visokog obrazovanja uskladit će se s odredbama
  ovog zakona'). Whether the State could bind the cantons in higher education is a constitutional question this module
  does not decide (as in the certified BIH-0326 and BIH-0328). BPK čl. 15 ('На питања која нису уређена овим Законом
  примјењује се Оквирни закон') fills gaps and yields nothing the act does regulate, as here. Two legal orders and no
  clause that orders the norms: `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih0740

/-- The status in which a person studies. -/
inductive Status where
  /-- Full-time, financed from the canton's budget. -/
  | fullTimeBudget
  /-- Full-time, self-financed. -/
  | fullTimeSelf
  /-- 'Ванредан студент' (BPK čl. 2 st. 1 tač. в). -/
  | partTime
  /-- No student of the institution. -/
  | none
  deriving Repr, DecidableEq

/-- BPK čl. 2 st. 1 tač. у: both ways of financing make a full-time student. -/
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
  /-- The institution is theological, outside the framework law. -/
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

def bpkSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
    act := "Закон о високом образовању",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 3/26",
    article := article }

/-- Framework čl. 65 st. 1: 'Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije.' -/
def frameworkTheological : Exception Student :=
  { source := frameworkSource "čl. 65 st. 1", holds := fun s => s.theological = true }

/-- Framework čl. 41 st. 2, second sentence. Conditions encoded: a full-time student who renewed one year twice without
meeting the conditions for the next (the situation type). Exception: čl. 65 st. 1. Compliant: as the reading says. -/
def framework (r : Reading) : Norm Student Status :=
  { source := frameworkSource "čl. 41 st. 2"
    scope := fun _ => True
    exceptions := [frameworkTheological]
    deontic := .duty r.lawful }

/-- BPK čl. 119 st. 3. Conditions encoded: the status was lost for the reason of st. 2 (the situation type), at a public
institution, and the person asks. Allowed: going on as a self-financed full-time student. -/
def bpkContinue : Norm Student Status :=
  { source := bpkSource "čl. 119 st. 3"
    scope := fun s => s.publicInstitution = true ∧ s.request = true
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

theorem bpk_applies (b : Bool) : bpkContinue.applies { witness with selfFinanced := b } := by
  exact Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩

/-- The framework ends the student's full-time status; the BPK law lets him go on with the same study full-time, paying for
it himself. Different legal orders and no deferring clause: genuine, on the reading `.fullTimeEnds`. -/
theorem conflict : GenuineConflict (framework .fullTimeEnds) bpkContinue :=
  ⟨witness, ⟨framework_applies _ false, bpk_applies false,
    ⟨.fullTimeSelf, rfl, fun h => Bool.noConfusion (show true = false from h)⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Even if only the status as financed ends, a student who was self-financed gets back the status he lost. -/
theorem conflict_asFinanced : GenuineConflict (framework .asFinanced) bpkContinue :=
  ⟨{ witness with selfFinanced := true }, ⟨framework_applies _ true, bpk_applies true,
    ⟨.fullTimeSelf, rfl, fun h => h rfl⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- On that reading a student financed from the budget may go on self-financed. -/
theorem no_collision_asFinanced_budget (s : Student) (h : s.selfFinanced = false) :
    ¬ Collide (framework .asFinanced) bpkContinue s := by
  rintro ⟨_, _, c, hc, hn⟩
  cases (show c = Status.fullTimeSelf from hc)
  apply hn
  show Status.fullTimeSelf ≠ s.held
  simp [Student.held, h]

/-- If the framework leaves re-acquisition open, nothing collides. -/
theorem no_collision_regainable (s : Student) : ¬ Collide (framework .regainable) bpkContinue s :=
  fun ⟨_, _, _, _, hn⟩ => hn trivial

end BihLaw.Findings.Bih0740
