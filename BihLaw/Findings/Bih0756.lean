import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0756: 'univerzitet' limited to five programmes in three listed scientific areas (Okvirni zakon o visokom obrazovanju čl. 10 st. 2) vs a university in the field of arts may be founded with all three levels of study in at least three areas of art (Srednjobosanski kanton Zakon o visokom obrazovanju čl. 11 st. 3)

Formalized in MH-774. The shape of BIH-0668 (Tuzlanski kanton) and BIH-0706 (Zeničko-dobojski kanton).

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09), čl. 10:
* st. 1: 'Visokoškolske ustanove u Bosni i Hercegovini su univerziteti i visoke škole.'
* st. 2: 'Termin «univerzitet»: - ograničen je na visokoškolske ustanove koje se bave i nastavnim i istraživačkim radom,
  koje nude akademske stepene sva tri ciklusa, …; - odnosi se na visokoškolsku ustanovu koja realizira najmanje pet
  različitih studijskih programa iz najmanje tri naučne oblasti – prirodne nauke, tehničke nauke, biomedicina i zdravstvo,
  biotehničke nauke, društvene nauke i humanističke nauke.'
* st. 3: a 'visoka škola' is limited to an institution accredited for degrees of the first cycle.

Zakon o visokom obrazovanju (Službene novine Srednjobosanskog kantona 4/13), čl. 11:
* st. 2: the framework's requirements, in nearly the same words.
* st. 3: 'Iznimno od stava (2) ovoga člana, univerzitet u polju umjetnosti može se osnovati ako ima sve tri nivoa studija iz
  najmanje triju područja umjetnosti.'
* čl. 35 st. 2: 'Licencom se utvrđuju vrsta visokoškolske ustanove i akreditirani studijski programi, …'.

Modelling choices.
* Situation: a founder sets up an institution as a 'univerzitet' in the canton; whether it is in the field of arts, and
  whether it is theological (an `Exception` of each norm).
* Conduct: the profile it is founded with: programmes, how many of the six listed areas they come from, areas of art, all
  three cycles, research.
* 'sve tri nivoa studija' are the three cycles (čl. 2 tač. c: 'Ciklusi studija su nivoi').
* St. 3 is an exception from st. 2 and lifts the programmes and areas; teaching with research is kept as a condition of what
  it allows, so the theorem does not rest on st. 3 lifting that too.
* The arts are none of the six areas, and the SBK law names scientific and artistic fields apart ('naučnonastavne, odnosno
  umjetničkonastavne oblasti', čl. 18 st. 2). The theorem does not need more: the witness counts no listed area.
* The framework (`Reading`), the finding's main doubt:
  - `.restriction`, on which the theorem rests: 'ograničen je na … odnosi se na' fixes which institutions may be
    universities. The framework knows two kinds of institution only (st. 1), and one offering all three cycles is not a
    'visoka škola' (st. 3), so there is no other kind it could be.
  - `.termOnly`: čl. 10 says only what the word means in the framework law and forbids no founding.
    `no_collision_termOnly` proves that then nothing collides.
* Binding force: framework čl. 63 st. 1 ('kantonalni zakoni iz oblasti visokog obrazovanja uskladit će se s odredbama
  ovog zakona'). Whether the State could bind the cantons in higher education is a constitutional question this module
  does not decide. No clause of either act orders the norms: SBK čl. 162 calls in the framework law only for matters the
  SBK law does not regulate, SBK čl. 3 st. 1 ('ustanovljuje osnovne principe i standarde … u skladu s Okvirnim zakonom')
  states what the law aims at and does not make čl. 11 st. 3 give way, and framework čl. 63 st. 2 leaves to the cantons only
  what the framework does not regulate. Hence `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih0756

/-- An institution being founded as a 'univerzitet' in the Srednjobosanski kanton. -/
structure Founding where
  /-- 'univerzitet u polju umjetnosti' (SBK čl. 11 st. 3). -/
  arts : Bool
  /-- A theological institution, outside both laws. -/
  theological : Bool
  deriving Repr

/-- What the institution is founded to do. -/
structure Profile where
  /-- Different study programmes. -/
  programmes : Nat
  /-- How many of the six listed scientific areas they come from. -/
  areas : Nat
  /-- Areas of art in which it has all three levels of study ('područja umjetnosti'). -/
  artAreas : Nat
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

def sbkSource (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law,
    act := "Zakon o visokom obrazovanju",
    gazette := "Službene novine Srednjobosanskog kantona 4/13",
    article := article }

/-- Framework čl. 65 st. 1: 'Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije.' -/
def frameworkTheological : Exception Founding :=
  { source := frameworkSource "čl. 65 st. 1", holds := fun s => s.theological = true }

/-- SBK čl. 158: 'Odredbe ovoga zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije.' -/
def sbkTheological : Exception Founding :=
  { source := sbkSource "čl. 158", holds := fun s => s.theological = true }

/-- Framework čl. 10 st. 2, both indents. Conditions encoded: an institution founded as a university (the situation type),
on the `.restriction` reading. Exception: čl. 65 st. 1. Compliant: teaching and research, all three cycles, at least five
programmes from at least three of the listed areas. -/
def framework (r : Reading) : Norm Founding Profile :=
  { source := frameworkSource "čl. 10 st. 2"
    scope := fun _ => r = .restriction
    exceptions := [frameworkTheological]
    deontic := .duty fun _ p => p.research = true ∧ p.threeCycles = true ∧ 5 ≤ p.programmes ∧ 3 ≤ p.areas }

/-- SBK čl. 11 st. 3: 'Iznimno od stava (2) ovoga člana, univerzitet u polju umjetnosti može se osnovati ako ima sve tri nivoa
studija iz najmanje triju područja umjetnosti.' Conditions encoded: a university in the field of arts. Exception: čl. 158.
Allowed: any profile with research and all three cycles in at least three areas of art. -/
def sbkArts : Norm Founding Profile :=
  { source := sbkSource "čl. 11 st. 3"
    scope := fun s => s.arts = true
    exceptions := [sbkTheological]
    deontic := .permission fun _ p => p.research = true ∧ p.threeCycles = true ∧ 3 ≤ p.artAreas }

/-- Witness: a founder sets up a university of music, fine arts and drama in the canton (a hypothetical case). -/
def witness : Founding := { arts := true, theological := false }

/-- Its profile: one programme of each cycle in music, in fine arts and in drama, nine in all, none in a listed area. -/
def artsOnly : Profile := { programmes := 9, areas := 0, artAreas := 3, threeCycles := true, research := true }

theorem framework_applies : (framework .restriction).applies witness :=
  ⟨rfl, by simp [framework, frameworkTheological, witness]⟩

theorem sbk_applies : sbkArts.applies witness :=
  ⟨rfl, by simp [sbkArts, sbkTheological, witness]⟩

/-- The SBK law lets the university of music, fine arts and drama be founded, having all three cycles in three areas of art;
under the framework an institution with no programme in a listed area cannot be a university. Different legal orders and no
deferring clause: genuine, on the reading that čl. 10 st. 2 restricts. -/
theorem conflict : GenuineConflict (framework .restriction) sbkArts :=
  ⟨witness, ⟨framework_applies, sbk_applies,
    ⟨artsOnly, ⟨rfl, rfl, by decide⟩, fun h => absurd (show 3 ≤ 0 from h.2.2.2) (by decide)⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- On the other reading the framework forbids nothing here. -/
theorem no_collision_termOnly (s : Founding) : ¬ Collide (framework .termOnly) sbkArts s :=
  fun ⟨⟨h, _⟩, _⟩ => Reading.noConfusion (show Reading.termOnly = Reading.restriction from h)

/-- Control: outside the arts the SBK permission does not apply. -/
theorem no_collision_other_field (r : Reading) (s : Founding) (h : s.arts = false) :
    ¬ Collide (framework r) sbkArts s :=
  fun ⟨_, ⟨h', _⟩, _⟩ => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih0756
