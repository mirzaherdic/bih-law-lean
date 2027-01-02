import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-4089: the programme of a professional or elective subject: adopted by the senate (Okvirni zakon o visokom obrazovanju čl. 16 st. 2) vs by the organisational unit with the university's prior consent (Brčko Zakon o visokom obrazovanju čl. 74 st. 2)

Formalized in MH-3552. The shape of BIH-0797 (Zapadnohercegovački kanton), with one more doubt: čl. 74 speaks of subjects.

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09):
* čl. 16 st. 2: 'Senat visokoškolske ustanove odlučuje o svim akademskim pitanjima, a posebno: … donosi nastavne planove i
  nastavne programe dodiplomskog, postdiplomskog i doktorskog studija;'
* čl. 16 st. 3: the senate decides 'na prijedlog stručnih tijela organizacionih jedinica'.

Zakon o visokom obrazovanju u Brčko distriktu Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH 21/24 (prečišćeni
tekst), 4/26; 4/26 did not change these provisions):
* čl. 74 st. 2: 'Nastavni plan i program ostalih predmeta utvrđuje i donosi organizaciona jedinica, uz prethodnu saglasnost
  univerziteta, a što se preciznije uređuje statutom, odnosno drugim općim aktom univerziteta.' St. 1 has the institution
  adopt those of the general subjects ('općih predmeta').
* čl. 72 st. 3, 4: 'Nastavnim planom utvrđuju se nastavni predmeti i ukupan broj časova …'; 'Nastavnim programom utvrđuje se
  sadržaj nastavnog predmeta, način izvođenja nastave, polaganja ispita …'.
* čl. 53 st. 1 tač. f repeats the framework; čl. 72 st. 1: studies follow plans and programmes 'koje svojom odlukom odobrava
  Senat'; čl. 61 st. 2 tač. a: the unit's council 'predlaže nastavni plan i program za organizacionu jedinicu kao dio
  integralnog nastavnog plana i programa visokoškolske ustanove'.
* čl. 27 st. 2 tač. a: at the founding the komisija matičara 'donosi nastavni plan i nastavne programe'.

Modelling choices.
* Situation: the programme of one subject is adopted (or changed: čl. 76 st. 2, the same procedure): whether the subject is a
  general one, whether it is taught at a unit of a university, whether the institution is only being founded, whether it is
  theological.
* Conduct: who adopts the subject's programme, which body of the university consented before, and whether the senate adopts the
  plan and programme of the whole study.
* Who gives the 'saglasnost univerziteta' is left to the statute; the senate and another body (the rector) are both possible.
* The framework (`Reading`), the finding's two doubts:
  - `.adoptsEach`, on which the theorem rests: the senate itself adopts the programmes, those of the subjects included. What a
    'nastavni program' is the framework does not say; in the District law it is the content of a subject (čl. 72 st. 4), so the
    programmes of a study are those of its subjects. The District law keeps 'donosi' and 'saglasnost' apart in one sentence.
  - `.consentSuffices`: nothing is adopted without the senate, and its prior consent is enough
    (`no_collision_consentSuffices`).
  - `.wholeOnly`: the senate adopts the plan and programme of the study as a whole, and the parts may be adopted below. The
    unit's role in čl. 61 st. 2 tač. a points this way. Then both can be honoured (`no_collision_wholeOnly`).
* Exceptions: framework čl. 65 and District čl. 163 (theological institutions), District čl. 27 st. 2 tač. a (founding).
* Binding force: framework čl. 63 names only Republika Srpska and the cantons; for the District the duty to conform rests on
  Statut čl. 1 st. 4 ('Zakoni i odluke svih vlasti Distrikta moraju biti u skladu s važećim zakonima i odlukama institucija
  Bosne i Hercegovine'), which does not make the collision disappear (as in the certified BIH-0333, 0334). Whether the State
  may regulate higher education in this detail is not decided here. District čl. 158 calls in the framework law only for
  matters the District law does not regulate. No clause orders the norms: `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih4089

/-- The programme of one subject that is to be adopted or changed. -/
structure Programme where
  /-- A general subject ('opći predmet', čl. 73 st. 2, 74 st. 1). -/
  general : Bool
  /-- Taught at an organisational unit of a university. -/
  ofUnit : Bool
  /-- The institution is only being founded (čl. 27 st. 2). -/
  atFounding : Bool
  /-- Of a theological institution. -/
  theological : Bool
  deriving Repr

inductive Adopter where
  | senate
  | unit
  | foundingCommission
  deriving DecidableEq, Repr

/-- The body that gives the university's consent. -/
inductive Consenter where
  | senate
  | otherBody
  deriving DecidableEq, Repr

structure Adoption where
  /-- Who adopts the subject's programme. -/
  adoptedBy : Adopter
  /-- Which body of the university consented before, if any. -/
  priorConsent : Option Consenter
  /-- The senate adopts the plan and programme of the whole study. -/
  wholeBySenate : Bool
  deriving DecidableEq, Repr

/-- What the framework's 'donosi nastavne planove i nastavne programe' asks of the senate. -/
inductive Reading where
  | adoptsEach
  | consentSuffices
  | wholeOnly
  deriving DecidableEq, Repr

/-- What honours the framework on each reading. -/
def Reading.met : Reading → Adoption → Prop
  | .adoptsEach, c => c.adoptedBy = .senate
  | .consentSuffices, c => c.adoptedBy = .senate ∨ c.priorConsent = some .senate
  | .wholeOnly, c => c.wholeBySenate = true

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09", article }

def brckoSource (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law,
    act := "Zakon o visokom obrazovanju u Brčko distriktu Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 21/24 (prečišćeni tekst), 4/26", article }

/-- Framework čl. 65 st. 1: 'Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije.' -/
def frameworkTheological : Exception Programme :=
  { source := frameworkSource "čl. 65 st. 1", holds := fun s => s.theological = true }

/-- District čl. 163 st. 1: 'Ovaj zakon ne primjenjuje se na teološke fakultete, visoke teološke škole i akademije.' -/
def brckoTheological : Exception Programme :=
  { source := brckoSource "čl. 163 st. 1", holds := fun s => s.theological = true }

/-- District čl. 27 st. 2 tač. a: 'Komisija matičara … donosi nastavni plan i nastavne programe'. -/
def brckoFounding : Exception Programme :=
  { source := brckoSource "čl. 27 st. 2 tač. a", holds := fun s => s.atFounding = true }

/-- Framework čl. 16 st. 2 (quoted above). Conditions encoded: none, the three studies are all the cycles (čl. 5). Exception:
čl. 65 st. 1. Compliant: `Reading.met`. -/
def framework (r : Reading) : Norm Programme Adoption :=
  { source := frameworkSource "čl. 16 st. 2"
    scope := fun _ => True
    exceptions := [frameworkTheological]
    deontic := .duty fun _ c => r.met c }

/-- District čl. 74 st. 2 (quoted above). Conditions encoded: a subject other than a general one, at a unit of a university.
Exceptions: čl. 27 st. 2 tač. a, čl. 163 st. 1. Compliant: the unit adopts, and the university consented before. -/
def brckoLaw : Norm Programme Adoption :=
  { source := brckoSource "čl. 74 st. 2"
    scope := fun s => s.general = false ∧ s.ofUnit = true
    exceptions := [brckoFounding, brckoTheological]
    deontic := .duty fun _ c => c.adoptedBy = .unit ∧ c.priorConsent.isSome = true }

/-- Witness: the programme of a new professional subject at a faculty of a working university (a hypothetical case). -/
def witness : Programme := { general := false, ofUnit := true, atFounding := false, theological := false }

theorem framework_applies (r : Reading) : (framework r).applies witness :=
  ⟨trivial, by simp [framework, frameworkTheological, witness]⟩

theorem brcko_applies : brckoLaw.applies witness :=
  ⟨⟨rfl, rfl⟩, by simp [brckoLaw, brckoFounding, brckoTheological, witness]⟩

/-- The programme of a new professional subject is to be adopted. The framework has the senate adopt it, the District law the
faculty. One act, one adopter: no conduct honours both. Different legal orders and no clause that gives way: genuine, on the
reading `.adoptsEach`. -/
theorem conflict : GenuineConflict (framework .adoptsEach) brckoLaw :=
  ⟨witness, ⟨framework_applies _, brcko_applies,
    fun _ h => Adopter.noConfusion ((show _ = Adopter.senate from h.1).symm.trans h.2.1)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: if the senate's prior consent were enough, the unit's adoption with that consent honours both laws. -/
theorem no_collision_consentSuffices (s : Programme) : ¬ Collide (framework .consentSuffices) brckoLaw s :=
  fun ⟨_, _, h⟩ => h ⟨.unit, some .senate, false⟩ ⟨Or.inr rfl, rfl, rfl⟩

/-- Control: if the framework meant only the plan and programme of the whole study, the unit could adopt the subject's programme
and the senate the whole. -/
theorem no_collision_wholeOnly (s : Programme) : ¬ Collide (framework .wholeOnly) brckoLaw s :=
  fun ⟨_, _, h⟩ => h ⟨.unit, some .otherBody, true⟩ ⟨rfl, rfl, rfl⟩

/-- Control: čl. 74 st. 2 does not govern the general subjects, which the institution adopts (st. 1). -/
theorem no_collision_general (r : Reading) (s : Programme) (h : s.general = true) : ¬ Collide (framework r) brckoLaw s :=
  fun ⟨_, ⟨⟨h', _⟩, _⟩, _⟩ => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih4089
