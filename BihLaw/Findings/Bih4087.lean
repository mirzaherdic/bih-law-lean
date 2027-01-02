import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-4087: 'univerzitet' limited to five programmes in three listed scientific areas (Okvirni zakon o visokom obrazovanju čl. 10 st. 2) vs a university in the field of arts may be founded with all three levels of study in at least three areas of art (Brčko Zakon o visokom obrazovanju čl. 16 st. 2)

Formalized in MH-3552. The shape of BIH-0706 (Zeničko-dobojski kanton), whose cantonal provision has the same words.

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09), čl. 10:
* st. 1: 'Visokoškolske ustanove u Bosni i Hercegovini su univerziteti i visoke škole.'
* st. 2: 'Termin «univerzitet»: - ograničen je na visokoškolske ustanove koje se bave i nastavnim i istraživačkim radom,
  koje nude akademske stepene sva tri ciklusa, …; - odnosi se na visokoškolsku ustanovu koja realizira najmanje pet
  različitih studijskih programa iz najmanje tri naučne oblasti – prirodne nauke, tehničke nauke, biomedicina i zdravstvo,
  biotehničke nauke, društvene nauke i humanističke nauke.'
* st. 3: a 'visoka škola' is limited to an institution accredited for degrees of the first cycle.

Zakon o visokom obrazovanju u Brčko distriktu Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH 21/24 (prečišćeni
tekst), 4/26; 4/26 did not change these provisions):
* čl. 16 st. 1: the framework's programmes and areas, in the same words, and all three cycles.
* čl. 16 st. 2: 'Izuzetno od stava 1 ovog člana, univerzitet u polju umjetnosti se može osnovati ako ima sva tri nivoa studija
  iz najmanje tri oblasti umjetnosti.'
* čl. 36 st. 4: 'Licencom se utvrđuje vrsta visokoškolske ustanove, …'.

Modelling choices.
* Situation: a founder sets up an institution as a 'univerzitet' in the District; whether it is in the field of arts, and
  whether it is theological (an `Exception` of each norm).
* Conduct: the profile it is founded with: programmes, how many of the six listed areas they come from, areas of art, all
  three cycles, research.
* 'sva tri nivoa studija' are the three cycles (čl. 2 tač. d: 'ciklusi studija' are 'nivoi').
* Čl. 2 tač. t defines a university with the programmes and areas and without the exception. Čl. 16 st. 2 is the express
  exception from the same requirements in čl. 16 st. 1 and would never apply if the definition still asked for them.
* Čl. 16 st. 2 lifts the programmes and areas; teaching with research (čl. 2 tač. t) is kept as a condition of what it
  allows, so the theorem does not rest on its lifting that too.
* The arts are none of the six areas, and the District law names them apart ('iz jedne naučne ili umjetničke oblasti', čl. 18
  st. 2). The theorem does not need more: the witness counts no listed area.
* The framework (`Reading`), the finding's main doubt:
  - `.restriction`, on which the theorem rests: 'ograničen je na … odnosi se na' fixes which institutions may be
    universities. The framework knows two kinds of institution only (st. 1), and one offering all three cycles is not a
    'visoka škola' (st. 3), so there is no other kind it could be.
  - `.termOnly`: čl. 10 says only what the word means in the framework law and forbids no founding.
    `no_collision_termOnly` proves that then nothing collides.
* Binding force: framework čl. 63 names only Republika Srpska and the cantons. For the District the duty to conform rests on
  Statut čl. 1 st. 4: the laws of the institutions of BiH 'direktno su primjenljivi na cijeloj teritoriji Distrikta. Zakoni i
  odluke svih vlasti Distrikta moraju biti u skladu s važećim zakonima i odlukama institucija Bosne i Hercegovine.' It says
  the District law is wrong where it differs and does not make the collision disappear (as in the certified BIH-0333, 0334).
  Whether the State may regulate higher education in this detail is not decided here. District čl. 158 calls in the framework
  law only for matters the District law does not regulate. No clause orders the norms: `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih4087

/-- An institution being founded as a 'univerzitet' in Brčko District. -/
structure Founding where
  /-- 'univerzitet u polju umjetnosti' (Brčko čl. 16 st. 2). -/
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
  /-- Areas of art in which it has all three levels of study ('oblasti umjetnosti'). -/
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

def brckoSource (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law,
    act := "Zakon o visokom obrazovanju u Brčko distriktu Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 21/24 (prečišćeni tekst), 4/26",
    article := article }

/-- Framework čl. 65 st. 1: 'Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije.' -/
def frameworkTheological : Exception Founding :=
  { source := frameworkSource "čl. 65 st. 1", holds := fun s => s.theological = true }

/-- Brčko čl. 163 st. 1: 'Ovaj zakon ne primjenjuje se na teološke fakultete, visoke teološke škole i akademije.' -/
def brckoTheological : Exception Founding :=
  { source := brckoSource "čl. 163 st. 1", holds := fun s => s.theological = true }

/-- Framework čl. 10 st. 2, both indents. Conditions encoded: an institution founded as a university (the situation type),
on the `.restriction` reading. Exception: čl. 65 st. 1. Compliant: teaching and research, all three cycles, at least five
programmes from at least three of the listed areas. -/
def framework (r : Reading) : Norm Founding Profile :=
  { source := frameworkSource "čl. 10 st. 2"
    scope := fun _ => r = .restriction
    exceptions := [frameworkTheological]
    deontic := .duty fun _ p => p.research = true ∧ p.threeCycles = true ∧ 5 ≤ p.programmes ∧ 3 ≤ p.areas }

/-- Brčko čl. 16 st. 2: 'univerzitet u polju umjetnosti se može osnovati ako ima sva tri nivoa studija iz najmanje tri oblasti
umjetnosti'. Conditions encoded: a university in the field of arts. Exception: čl. 163 st. 1. Allowed: any profile with
research and all three cycles in at least three areas of art. -/
def brckoArts : Norm Founding Profile :=
  { source := brckoSource "čl. 16 st. 2"
    scope := fun s => s.arts = true
    exceptions := [brckoTheological]
    deontic := .permission fun _ p => p.research = true ∧ p.threeCycles = true ∧ 3 ≤ p.artAreas }

/-- Witness: a founder sets up a university of music, fine arts and drama in the District (a hypothetical case). -/
def witness : Founding := { arts := true, theological := false }

/-- Its profile: one programme of each cycle in music, in fine arts and in drama, nine in all, none in a listed area. -/
def artsOnly : Profile := { programmes := 9, areas := 0, artAreas := 3, threeCycles := true, research := true }

theorem framework_applies : (framework .restriction).applies witness :=
  ⟨rfl, by simp [framework, frameworkTheological, witness]⟩

theorem brcko_applies : brckoArts.applies witness :=
  ⟨rfl, by simp [brckoArts, brckoTheological, witness]⟩

/-- The District law lets the university of music, fine arts and drama be founded, having all three cycles in three areas of art;
under the framework an institution with no programme in a listed area cannot be a university. Different legal orders and no
deferring clause: genuine, on the reading that čl. 10 st. 2 restricts. -/
theorem conflict : GenuineConflict (framework .restriction) brckoArts :=
  ⟨witness, ⟨framework_applies, brcko_applies,
    ⟨artsOnly, ⟨rfl, rfl, by decide⟩, fun h => absurd (show 3 ≤ 0 from h.2.2.2) (by decide)⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- On the other reading the framework forbids nothing here. -/
theorem no_collision_termOnly (s : Founding) : ¬ Collide (framework .termOnly) brckoArts s :=
  fun ⟨⟨h, _⟩, _⟩ => Reading.noConfusion (show Reading.termOnly = Reading.restriction from h)

/-- Control: outside the arts the District permission does not apply. -/
theorem no_collision_other_field (r : Reading) (s : Founding) (h : s.arts = false) :
    ¬ Collide (framework r) brckoArts s :=
  fun ⟨_, ⟨h', _⟩, _⟩ => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih4087
