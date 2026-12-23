import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0739: 'univerzitet' limited to five programmes in three listed scientific areas (Okvirni zakon o visokom obrazovanju čl. 10 st. 2) vs a university in the field of arts may be founded if it offers all three cycles (Bosansko-podrinjski kanton Goražde Закон о високом образовању čl. 12 st. 2)

Formalized in MH-763, in the shape of BIH-0668 (Tuzlanski kanton).

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09), čl. 10:
* st. 1: 'Visokoškolske ustanove u Bosni i Hercegovini su univerziteti i visoke škole.'
* st. 2: 'Termin «univerzitet»: - ograničen je na visokoškolske ustanove koje se bave i nastavnim i istraživačkim radom,
  koje nude akademske stepene sva tri ciklusa, …; - odnosi se na visokoškolsku ustanovu koja realizira najmanje pet
  različitih studijskih programa iz najmanje tri naučne oblasti – prirodne nauke, tehničke nauke, biomedicina i zdravstvo,
  biotehničke nauke, društvene nauke i humanističke nauke.'
* st. 3: a 'visoka škola' is limited to an institution accredited for degrees of the first cycle.

Закон о високом образовању (Službene novine Bosansko-podrinjskog kantona Goražde 3/26; the Serbian edition, as adopted):
* čl. 12 st. 2: 'Универзитет је високошколска установа која се бави наставним, научним и научно-истраживачким радом, која
  нуди академске степене сва три циклуса, … и која реализује најмање пет различитих студијских програма из најмање три
  научне области …, осим универзитета у области умјетности, који се може основати ако нуди академске степене сва три
  циклуса.'
* čl. 23 st. 7: 'Лиценцом се утврђују врста установе, …'.

Modelling choices.
* Situation: a founder sets up an institution as a 'универзитет' in the canton; its field, and whether it is theological.
* Conduct: the profile it is founded with: programmes, how many of the six listed areas they come from, whether it offers
  all three cycles, whether it does research as well as teaching.
* BPK čl. 12 st. 2 defines; 'који се може основати' is read as a permission. It lifts only the requirement of programmes
  and areas; teaching with research is kept as a condition of what it allows.
* The arts are none of the six areas. The theorem does not need more: the witness counts no listed area.
* The framework (`Reading`), the finding's main doubt:
  - `.restriction`, on which the theorem rests: 'ograničen je na … odnosi se na' fixes which institutions may be
    universities. The framework knows two kinds of institution only (st. 1), and one offering all three cycles is not a
    'visoka škola' (st. 3), so there is no other kind it could be.
  - `.termOnly`: čl. 10 says only what the word means in the framework law and forbids no founding.
    `no_collision_termOnly` proves that then nothing collides.
* Theological institutions are outside the framework law only (čl. 65 st. 1), an `Exception` of its norm: the BPK act has no
  such clause. The witness is not theological.
* Binding force: framework čl. 63 st. 1 ('kantonalni zakoni iz oblasti visokog obrazovanja uskladit će se s odredbama
  ovog zakona'). Whether the State could bind the cantons in higher education is a constitutional question this module
  does not decide (as in the certified BIH-0326 and BIH-0328). BPK čl. 15 ('На питања која нису уређена овим Законом
  примјењује се Оквирни закон') fills gaps and yields nothing the act does regulate, as here. Two legal orders and no
  clause that orders the norms: `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih0739

/-- An institution being founded as a 'univerzitet' in the canton. -/
structure Founding where
  /-- 'универзитет у области умјетности' (BPK čl. 12 st. 2). -/
  arts : Bool
  /-- A theological institution, outside the framework law. -/
  theological : Bool
  deriving Repr

/-- What the institution is founded to do. -/
structure Profile where
  /-- Different study programmes. -/
  programmes : Nat
  /-- How many of the six listed scientific areas they come from. -/
  areas : Nat
  /-- Offers the degrees of all three cycles. -/
  threeCycles : Bool
  /-- Does research as well as teaching. -/
  research : Bool
  deriving Repr

/-- How framework čl. 10 st. 2 is read. -/
inductive Reading where
  /-- It limits which institutions may be founded and licensed as universities. -/
  | restriction
  /-- It only gives the word's meaning in the framework law. -/
  | termOnly
  deriving Repr, DecidableEq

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
def frameworkTheological : Exception Founding :=
  { source := frameworkSource "čl. 65 st. 1", holds := fun s => s.theological = true }

/-- Framework čl. 10 st. 2, both indents. Conditions encoded: an institution founded as a university (the situation type),
on the `.restriction` reading. Exception: čl. 65 st. 1. Compliant: teaching and research, all three cycles, at least five
programmes from at least three of the listed areas. -/
def framework (r : Reading) : Norm Founding Profile :=
  { source := frameworkSource "čl. 10 st. 2"
    scope := fun _ => r = .restriction
    exceptions := [frameworkTheological]
    deontic := .duty fun _ p => p.research = true ∧ p.threeCycles = true ∧ 5 ≤ p.programmes ∧ 3 ≤ p.areas }

/-- BPK čl. 12 st. 2: 'осим универзитета у области умјетности, који се може основати ако нуди академске степене сва три
циклуса'. Conditions encoded: a university in the field of arts. Allowed: any profile with
all three cycles and research. -/
def bpkArts : Norm Founding Profile :=
  { source := bpkSource "čl. 12 st. 2"
    scope := fun s => s.arts = true
    deontic := .permission fun _ p => p.threeCycles = true ∧ p.research = true }

/-- Witness: a founder sets up a university of music and fine arts in the canton (a hypothetical case). -/
def witness : Founding := { arts := true, theological := false }

/-- Its profile: four programmes, all in the arts, in all three cycles. -/
def artsOnly : Profile := { programmes := 4, areas := 0, threeCycles := true, research := true }

theorem framework_applies : (framework .restriction).applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  cases List.mem_singleton.mp he
  exact Bool.noConfusion

theorem bpk_applies : bpkArts.applies witness := by
  exact Norm.applies_of_no_exceptions rfl rfl

/-- The BPK law lets the university of music and fine arts be founded because it offers all three cycles; under the
framework an institution with no programme in a listed area cannot be a university. Different legal orders and no deferring
clause: genuine, on the reading that čl. 10 st. 2 restricts. -/
theorem conflict : GenuineConflict (framework .restriction) bpkArts :=
  ⟨witness, ⟨framework_applies, bpk_applies,
    ⟨artsOnly, ⟨rfl, rfl⟩, fun h => absurd (show 3 ≤ 0 from h.2.2.2) (by decide)⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- On the other reading the framework forbids nothing here. -/
theorem no_collision_termOnly (s : Founding) : ¬ Collide (framework .termOnly) bpkArts s :=
  fun ⟨⟨h, _⟩, _⟩ => Reading.noConfusion (show Reading.termOnly = Reading.restriction from h)

/-- Control: outside the arts the BPK permission does not apply. -/
theorem no_collision_other_field (r : Reading) (s : Founding) (h : s.arts = false) :
    ¬ Collide (framework r) bpkArts s :=
  fun ⟨_, ⟨h', _⟩, _⟩ => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih0739
