import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0869: 'univerzitet' limited to five programmes in three listed scientific areas (Okvirni zakon o visokom obrazovanju čl. 10 st. 2) vs a university in the field of arts may be founded with all three levels of study in at least three areas of art (Kanton 10 Zakon o visokom obrazovanju čl. 10 st. 3)

Formalized in MH-3028, on the reading the certified BIH-0668, BIH-0706, BIH-0739 and BIH-0792 take.

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09), čl. 10:
* st. 1: 'Visokoškolske ustanove u Bosni i Hercegovini su univerziteti i visoke škole.'
* st. 2: 'Termin «univerzitet»: - ograničen je na visokoškolske ustanove koje se bave i nastavnim i istraživačkim radom,
  koje nude akademske stepene sva tri ciklusa, …; - odnosi se na visokoškolsku ustanovu koja realizira najmanje pet
  različitih studijskih programa iz najmanje tri naučne oblasti – prirodne nauke, tehničke nauke, biomedicina i zdravstvo,
  biotehničke nauke, društvene nauke i humanističke nauke.'
* st. 3: a 'visoka škola' is limited to an institution accredited for degrees of the first cycle.

Zakon o visokom obrazovanju (Narodne novine Hercegbosanske županije 9/09; no amending act found):
* čl. 10 st. 1: 'Djelatnost visokog obrazovanja obavljaju sveučilišta i visoke škole.' st. 2: the framework's requirements
  for a 'sveučilište', in nearly the same words.
* čl. 10 st. 3: 'Izuzetno od stavka (1) ovog članka sveučilište u polju umjetnosti može se osnovati ako ima sve tri razine
  studija iz najmanje tri područja umjetnosti.'
* čl. 33 st. 2: 'Licencom se utvrđuju vrsta visokoškolske ustanove, …'.

Modelling choices.
* Situation: a founder sets up an institution as a 'sveučilište' under the Kanton 10 law. Conduct: the profile it is founded
  with: programmes, how many of the six listed areas they come from, areas of art, all three cycles, research.
* 'sve tri razine studija' are the three cycles (Kanton 10 čl. 127 st. 1).
* St. 3 is written as an exception from st. 1, which only says who carries out higher education; it can only mean st. 2,
  where the requirements stand. It is an exception within the cantonal law only. Teaching with research is kept as a
  condition of what it allows, so the theorem does not rest on st. 3 lifting that too.
* The arts are none of the six areas, and the cantonal law names scientific and artistic areas apart (čl. 144 st. 3:
  'znanstvena, odnosno umjetnička područja'). If they were counted among the humanities they would make one listed area, not
  three: `allowed_but_no_university`.
* The framework (`Reading`), the finding's main doubt:
  - `.restriction`, on which the theorem rests: 'ograničen je na … odnosi se na' fixes which institutions may be
    universities. The framework knows two kinds of institution only (st. 1), and one offering all three cycles is not a
    'visoka škola' (st. 3), so there is no other kind it could be.
  - `.termOnly`: čl. 10 says only what the word means in the framework law and forbids no founding.
    `no_collision_termOnly` proves that then nothing collides.
* Whom the cantonal law governs: institutions in the canton, and those the canton (co-)founded elsewhere (čl. 1, čl. 2 st. 1);
  taken as given in the situation type. Theological institutions are outside both laws (framework čl. 65 st. 1, Kanton 10
  čl. 163). Several public founders may agree which laws apply to their institution (čl. 15 st. 5; for the Sveučilište u
  Mostaru čl. 157 st. 6). Each is an `Exception`; the witness has neither.
* Binding force: framework čl. 63 st. 1 ('kantonalni zakoni iz oblasti visokog obrazovanja uskladit će se s odredbama
  ovog zakona'). Whether the State could bind the cantons in higher education is a constitutional question this module
  does not decide. No clause of either act orders the norms: the Kanton 10 law does not name the framework law, and
  framework čl. 63 st. 2 leaves to the cantons only what the framework does not regulate. Hence `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih0869

/-- An institution being founded as a 'sveučilište' under the Kanton 10 law. -/
structure Founding where
  /-- 'sveučilište u polju umjetnosti' (Kanton 10 čl. 10 st. 3). -/
  arts : Bool
  /-- The institution is a theological faculty, school or academy. -/
  theological : Bool
  /-- Its public founders agreed that other laws than this one apply to it (Kanton 10 čl. 15 st. 5, čl. 157 st. 6). -/
  otherLawAgreed : Bool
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

def k10Source (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law,
    act := "Zakon o visokom obrazovanju",
    gazette := "Narodne novine Hercegbosanske županije 9/09",
    article := article }

/-- Framework čl. 65 st. 1: 'Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije.' -/
def frameworkTheological : Exception Founding :=
  { source := frameworkSource "čl. 65 st. 1", holds := fun s => s.theological = true }

/-- Kanton 10 čl. 163: 'Odredbe ovog Zakona ne odnose se na teološke fakultete, visoke teološke škole i teološke akademije.' -/
def k10Theological : Exception Founding :=
  { source := k10Source "čl. 163", holds := fun s => s.theological = true }

/-- Kanton 10 čl. 15 st. 5: 'sporazumom osnivači (suosnivači) mogu odrediti koji će se zakonski propisi primjenjivati na tu
visokoškolsku ustanovu, bez obzira na njezino sjedište'; čl. 157 st. 6 says the same for the Sveučilište u Mostaru. -/
def k10Agreement : Exception Founding :=
  { source := k10Source "čl. 15 st. 5", holds := fun s => s.otherLawAgreed = true }

/-- What framework čl. 10 st. 2 asks of a university. -/
def Profile.meetsFramework (p : Profile) : Prop :=
  p.research = true ∧ p.threeCycles = true ∧ 5 ≤ p.programmes ∧ 3 ≤ p.areas

/-- What Kanton 10 čl. 10 st. 3 asks of a university in the field of arts. -/
def Profile.meetsArtsRule (p : Profile) : Prop :=
  p.research = true ∧ p.threeCycles = true ∧ 3 ≤ p.artAreas

/-- Framework čl. 10 st. 2, both indents. Conditions encoded: an institution founded as a university (the situation type),
on the `.restriction` reading. Exception: čl. 65 st. 1. Compliant: teaching and research, all three cycles, at least five
programmes from at least three of the listed areas. -/
def framework (r : Reading) : Norm Founding Profile :=
  { source := frameworkSource "čl. 10 st. 2"
    scope := fun _ => r = .restriction
    exceptions := [frameworkTheological]
    deontic := .duty fun _ p => p.meetsFramework }

/-- Kanton 10 čl. 10 st. 3: 'sveučilište u polju umjetnosti može se osnovati ako ima sve tri razine studija iz najmanje tri
područja umjetnosti'. Conditions encoded: a university in the field of arts. Exceptions: čl. 163, čl. 15 st. 5. Allowed: any
profile with research and all three cycles in at least three areas of art. -/
def k10Arts : Norm Founding Profile :=
  { source := k10Source "čl. 10 st. 3"
    scope := fun s => s.arts = true
    exceptions := [k10Theological, k10Agreement]
    deontic := .permission fun _ p => p.meetsArtsRule }

/-- Witness: a founder sets up a university of music, fine arts and drama under the Kanton 10 law (a hypothetical case). -/
def witness : Founding := { arts := true, theological := false, otherLawAgreed := false }

/-- Its profile: one programme of each cycle in music, in fine arts and in drama, nine in all. `areas` is the number of
listed scientific areas they are counted in. -/
def artsOnly (areas : Nat) : Profile :=
  { programmes := 9, areas := areas, artAreas := 3, threeCycles := true, research := true }

/-- The cantonal law allows this university and the framework does not, as long as the arts count for fewer than three of
the listed areas: none, or one if they were counted among the humanities. -/
theorem allowed_but_no_university (areas : Nat) (h : areas < 3) :
    (artsOnly areas).meetsArtsRule ∧ ¬ (artsOnly areas).meetsFramework :=
  ⟨⟨rfl, rfl, show 3 ≤ 3 by decide⟩, fun hc => absurd (show 3 ≤ areas from hc.2.2.2) (by omega)⟩

theorem collide_arts : Collide (framework .restriction) k10Arts witness :=
  ⟨⟨rfl, by simp [framework, frameworkTheological, witness]⟩,
    ⟨rfl, by simp [k10Arts, k10Theological, k10Agreement, witness]⟩,
    ⟨artsOnly 0, allowed_but_no_university 0 (by decide)⟩⟩

/-- The Kanton 10 law lets the university of music, fine arts and drama be founded, having all three cycles in three areas of
art; under the framework an institution with no programme in a listed area cannot be a university. Different legal orders and
no deferring clause: genuine, on the reading that čl. 10 st. 2 restricts. -/
theorem conflict : GenuineConflict (framework .restriction) k10Arts :=
  ⟨witness, collide_arts, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- On the other reading the framework forbids nothing here. -/
theorem no_collision_termOnly (s : Founding) : ¬ Collide (framework .termOnly) k10Arts s :=
  fun ⟨⟨h, _⟩, _⟩ => Reading.noConfusion (show Reading.termOnly = Reading.restriction from h)

/-- Control: outside the arts the cantonal permission does not apply. -/
theorem no_collision_other_field (r : Reading) (s : Founding) (h : s.arts = false) :
    ¬ Collide (framework r) k10Arts s :=
  fun ⟨_, ⟨h', _⟩, _⟩ => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih0869
