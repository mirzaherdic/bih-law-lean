import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-4090: study rules: the senate decides all academic matters (Okvirni zakon o visokom obrazovanju čl. 16 st. 2) vs the senate adopts them and the governing board approves them (Brčko Zakon o visokom obrazovanju čl. 68 st. 1)

Formalized in MH-3552, on a stated reading of the framework; the other reading is proved to remove the collision.

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09):
* čl. 16 st. 1: 'Odgovornost za akademska pitanja u visokoškolskoj ustanovi ima senat kao najviše akademsko tijelo …'.
* čl. 16 st. 2: 'Senat visokoškolske ustanove odlučuje o svim akademskim pitanjima, a posebno: - odlučuje o pitanjima nastavne,
  naučne, umjetničke i stručne djelatnosti …; - donosi opće akte u skladu sa zakonom i statutom visokoškolske ustanove;
  - donosi nastavne planove i nastavne programe dodiplomskog, postdiplomskog i doktorskog studija; …'.
* čl. 14 st. 1, 2: the board is responsible 'za poslovanje'; among its tasks none concerns studies, the last is 'obavlja i druge
  poslove u skladu sa zakonom, aktom o osnivanju i statutom'.

Zakon o visokom obrazovanju u Brčko distriktu Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH 21/24 (prečišćeni
tekst), 4/26; 4/26 did not change these provisions):
* čl. 68 st. 1: the organisation and length of studies, 'postupak ispitivanja i ocjenjivanja', the final thesis and other
  questions 'utvrđuju se za svaki ciklus studija pravilima studiranja koja donosi senat, a odobrava upravni odbor
  visokoškolske ustanove.'
* čl. 75 st. 1: 'Nastavni plan ciklusa studija sastavni je dio pravila studiranja visokoškolske ustanove koja organizuje studij.'
* čl. 27 st. 2 tač. b: at the founding the komisija matičara 'donosi opći akt o pravilima studiranja'.

Modelling choices.
* Situation: study rules the senate has adopted for a cycle: whether the board has approved them, whether the curriculum of
  the cycle is part of them, whether the institution is only being founded, whether it is theological.
* Conduct: whether the rules are put into force (`Bool`).
* 'donosi senat, a odobrava upravni odbor': without the approval the rules are not in force. Čl. 68 does not limit what the
  board may refuse for.
* The framework (`Reading`), the finding's main doubt:
  - `.senateDecides`, on which `conflict` rests: the senate decides 'o svim akademskim pitanjima', and a decision another body can
    stop is not its own. The framework parts the academic matters (senate) from the business (board: čl. 14, 16, also čl. 17
    st. 2), and where it wants the board heard on an act of the senate it says so and asks for an opinion (čl. 12 st. 2).
  - `.lawMayAdd`: study rules are a general act (čl. 27 st. 2 tač. b calls them so), which the senate adopts 'u skladu sa
    zakonom', and the law may be the one that asks for the approval; čl. 14 st. 2 lets a law give the board other tasks. Then
    `no_collision_lawMayAdd` proves that nothing collides. No words of the framework decide between the two.
* The curriculum (`conflict_curriculum`): čl. 75 st. 1 makes it part of the rules the board approves, and the framework gives its
  adoption to the senate in an item of its own, without 'u skladu sa zakonom'. There the doubt is smaller; the board's 'drugi
  poslovi' remain.
* Exceptions: framework čl. 65 and District čl. 163 (theological institutions), District čl. 27 st. 2 tač. b (founding).
* Binding force: framework čl. 63 names only Republika Srpska and the cantons; for the District the duty to conform rests on
  Statut čl. 1 st. 4 ('Zakoni i odluke svih vlasti Distrikta moraju biti u skladu s važećim zakonima i odlukama institucija
  Bosne i Hercegovine'), which does not make the collision disappear (as in the certified BIH-0333, 0334). Whether the State
  may regulate higher education in this detail is not decided here. District čl. 158 calls in the framework law only for
  matters the District law does not regulate. No clause orders the norms: `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih4090

/-- Study rules the senate has adopted for a cycle of studies. -/
structure Rules where
  /-- The governing board has approved them. -/
  boardApproved : Bool
  /-- The curriculum of the cycle is part of them (čl. 75 st. 1). -/
  withCurriculum : Bool
  /-- The institution is only being founded (čl. 27 st. 2). -/
  atFounding : Bool
  /-- Of a theological institution. -/
  theological : Bool
  deriving Repr

/-- How the framework's 'odlučuje o svim akademskim pitanjima' is read for study rules. -/
inductive Reading where
  /-- The senate's decision is enough. -/
  | senateDecides
  /-- A law may make the decision depend on the board's approval. -/
  | lawMayAdd
  deriving DecidableEq, Repr

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09", article }

def brckoSource (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law,
    act := "Zakon o visokom obrazovanju u Brčko distriktu Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 21/24 (prečišćeni tekst), 4/26", article }

/-- Framework čl. 65 st. 1: 'Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije.' -/
def frameworkTheological : Exception Rules :=
  { source := frameworkSource "čl. 65 st. 1", holds := fun s => s.theological = true }

/-- District čl. 163 st. 1: 'Ovaj zakon ne primjenjuje se na teološke fakultete, visoke teološke škole i akademije.' -/
def brckoTheological : Exception Rules :=
  { source := brckoSource "čl. 163 st. 1", holds := fun s => s.theological = true }

/-- District čl. 27 st. 2 tač. b: 'Komisija matičara … donosi opći akt o pravilima studiranja'. -/
def brckoFounding : Exception Rules :=
  { source := brckoSource "čl. 27 st. 2 tač. b", holds := fun s => s.atFounding = true }

/-- Framework čl. 16 st. 2, 'odlučuje o svim akademskim pitanjima'. Conditions encoded: study rules the senate has adopted (the
situation type); on `.lawMayAdd` also the approval the law asks for. Exception: čl. 65 st. 1. Allowed: the rules are put into
force. -/
def framework (r : Reading) : Norm Rules Bool :=
  { source := frameworkSource "čl. 16 st. 2"
    scope := fun s => r = .lawMayAdd → s.boardApproved = true
    exceptions := [frameworkTheological]
    deontic := .permission fun _ inForce => inForce = true }

/-- Framework čl. 16 st. 2, 'donosi nastavne planove i nastavne programe …'. Condition encoded: the rules carry the curriculum of
the cycle. Exception: čl. 65 st. 1. Allowed: the rules are put into force. -/
def frameworkCurriculum : Norm Rules Bool :=
  { source := frameworkSource "čl. 16 st. 2"
    scope := fun s => s.withCurriculum = true
    exceptions := [frameworkTheological]
    deontic := .permission fun _ inForce => inForce = true }

/-- District čl. 68 st. 1, with čl. 75 st. 1 (quoted above). Conditions encoded: none beyond the situation type. Exceptions: čl. 27
st. 2 tač. b, čl. 163 st. 1. Compliant: the rules are in force only if the board has approved them. -/
def brckoLaw : Norm Rules Bool :=
  { source := brckoSource "čl. 68 st. 1"
    scope := fun _ => True
    exceptions := [brckoFounding, brckoTheological]
    deontic := .duty fun s inForce => inForce = true → s.boardApproved = true }

/-- Witness: the senate of a working university adopts study rules for the second cycle, with its curriculum and a new
examination procedure, and the board refuses its approval (a hypothetical case). -/
def witness : Rules := { boardApproved := false, withCurriculum := true, atFounding := false, theological := false }

theorem framework_applies : (framework .senateDecides).applies witness :=
  ⟨fun h => Reading.noConfusion h, by simp [framework, frameworkTheological, witness]⟩

theorem curriculum_applies : frameworkCurriculum.applies witness :=
  ⟨rfl, by simp [frameworkCurriculum, frameworkTheological, witness]⟩

theorem brcko_applies : brckoLaw.applies witness :=
  ⟨trivial, by simp [brckoLaw, brckoFounding, brckoTheological, witness]⟩

/-- The senate has decided, so under the framework the rules may be put into force; under the District law they may not, the
board having refused. Different legal orders and no clause that gives way: genuine, on the reading `.senateDecides`. -/
theorem conflict : GenuineConflict (framework .senateDecides) brckoLaw :=
  ⟨witness, ⟨framework_applies, brcko_applies, true, rfl, fun h => Bool.noConfusion (h rfl)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same for the curriculum the rules carry, on the framework's own item about curricula. -/
theorem conflict_curriculum : GenuineConflict frameworkCurriculum brckoLaw :=
  ⟨witness, ⟨curriculum_applies, brcko_applies, true, rfl, fun h => Bool.noConfusion (h rfl)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- On the other reading nothing collides in any situation. -/
theorem no_collision_lawMayAdd (s : Rules) : ¬ Collide (framework .lawMayAdd) brckoLaw s :=
  fun ⟨⟨h, _⟩, _, _, _, hn⟩ => hn fun _ => h rfl

/-- Control: once the board has approved, both laws are followed. -/
theorem no_collision_approved (r : Reading) (s : Rules) (h : s.boardApproved = true) :
    ¬ Collide (framework r) brckoLaw s ∧ ¬ Collide frameworkCurriculum brckoLaw s :=
  ⟨fun ⟨_, _, _, _, hn⟩ => hn fun _ => h, fun ⟨_, _, _, _, hn⟩ => hn fun _ => h⟩

end BihLaw.Findings.Bih4090
