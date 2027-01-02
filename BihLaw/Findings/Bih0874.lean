import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0874: teaching plans and programmes adopted by the senate (Okvirni zakon o visokom obrazovanju čl. 16 st. 2) vs by the units' councils, the senate and the Ministry consenting (Kanton 10 Zakon o visokom obrazovanju čl. 141 st. 1, čl. 62 st. 1 tač. e)

Formalized in MH-3028, on the reading of 'donosi' the certified BIH-0332 and BIH-0797 take.

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09):
* čl. 16 st. 2: 'Senat visokoškolske ustanove odlučuje o svim akademskim pitanjima, a posebno: … donosi nastavne planove i
  nastavne programe dodiplomskog, postdiplomskog i doktorskog studija;'
* čl. 16 st. 3: the senate decides 'na prijedlog stručnih tijela organizacionih jedinica'.

Zakon o visokom obrazovanju (Narodne novine Hercegbosanske županije 9/09; no amending act found):
* čl. 141 st. 1: 'Nastavne planove i nastavne programe svih ciklusa donose znanstveno-nastavna (fakultetska) vijeća, odnosno
  umjetničko-nastavna vijeća ustrojbenih jedinica na koje suglasnost daje senat i nadležno ministarstvo.'
* čl. 62 st. 1 tač. e: the senate 'daje suglasnost na nastavne planove i nastavne programe dodiplomskog, diplomskog i
  doktorskog studija' (printed 'studij a').
* čl. 155 st. 1 tač. c: a fine for teaching by a plan 'koji nije donio nadležni organ suprotno članku 141.'
* čl. 22 st. 2 tač. d: at the founding of an institution the povjerenstvo matičara 'donosi nastavni plan i program'.
* čl. 70 st. 2 tač. a: the unit's council 'predlaže nastavni plan i program za ustrojbenu jedinicu kao dio integralnog
  nastavnog plana i programa visokoškolske ustanove'.

Modelling choices.
* Situation: a teaching plan and programme of one of the three cycles is adopted, at a unit of a university or elsewhere,
  at the founding of the institution or later. Conduct: who adopts it and who consents.
* 'dodiplomski, postdiplomski i doktorski studij' of the framework are the three cycles of its čl. 5; the canton's 'svih
  ciklusa' the same three (čl. 127). The framework norm therefore has no condition within the situation type.
* The adoption is one act of one body. The canton keeps 'donose' and 'suglasnost' apart in one sentence, and čl. 62 st. 1
  tač. e replaces the framework's 'donosi' by 'daje suglasnost'; the framework names the unit's bodies as proposers (st. 3).
  So the senate's consent is not its adoption (`Reading.adopts`). If a consent without which the plan cannot apply were
  enough for the framework (`.consentSuffices`), both could be met (`no_collision_consentSuffices`).
* Čl. 70 st. 2 tač. a has the council only propose its part of an 'integralni' plan of the whole institution, and the act
  does not say who adopts that. A plan that is this integral one is left outside čl. 141 st. 1 (`integral`), which speaks of
  the plans the units' councils adopt; the theorem needs only the unit's own plan. If every unit's plan were adopted only as
  part of the integral one, nothing would be left of čl. 141 st. 1 (`no_collision_integral`).
* A visoka škola without units is outside čl. 141 st. 1. The founding (čl. 22 st. 2 tač. d) is its `Exception`.
* Whom the cantonal law governs: institutions in the canton, and those the canton (co-)founded elsewhere (čl. 1, čl. 2 st. 1);
  taken as given in the situation type. Theological institutions are outside both laws (framework čl. 65 st. 1, Kanton 10
  čl. 163). Several public founders may agree which laws apply to their institution (čl. 15 st. 5; for the Sveučilište u
  Mostaru čl. 157 st. 6). Each is an `Exception`; the witness has neither.
* Binding force: framework čl. 63 st. 1 ('kantonalni zakoni iz oblasti visokog obrazovanja uskladit će se s odredbama
  ovog zakona'). Whether the State could bind the cantons in higher education is a constitutional question this module
  does not decide. No clause of either act orders the norms: the Kanton 10 law does not name the framework law, and
  framework čl. 63 st. 2 leaves to the cantons only what the framework does not regulate. Hence `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih0874

inductive Cycle where
  | first
  | second
  | third
  deriving DecidableEq, Repr

/-- A teaching plan and programme that is to be adopted. -/
structure Plan where
  cycle : Cycle
  /-- Of a unit (faculty, academy, college) of a university, which has a council (Kanton 10 čl. 69 st. 1 tač. a). -/
  ofUnit : Bool
  /-- The 'integralni nastavni plan i program' of the whole institution (Kanton 10 čl. 70 st. 2 tač. a). -/
  integral : Bool
  /-- Adopted at the founding of the institution, before it may work (Kanton 10 čl. 22 st. 2). -/
  atFounding : Bool
  /-- The institution is a theological faculty, school or academy. -/
  theological : Bool
  /-- Its public founders agreed that other laws than this one apply to it (Kanton 10 čl. 15 st. 5, čl. 157 st. 6). -/
  otherLawAgreed : Bool
  deriving Repr

inductive Body where
  | senate
  | unitCouncil
  | foundingCommission
  deriving DecidableEq, Repr

/-- The adoption: who adopts, and who consents. -/
structure Adoption where
  adoptedBy : Body
  senateConsents : Bool
  ministryConsents : Bool
  deriving DecidableEq, Repr

/-- What the framework's 'donosi' asks of the senate. -/
inductive Reading where
  /-- That the senate itself adopts. -/
  | adopts
  /-- That nothing is adopted without it: its consent is enough. -/
  | consentSuffices
  deriving DecidableEq, Repr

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
def frameworkTheological : Exception Plan :=
  { source := frameworkSource "čl. 65 st. 1", holds := fun s => s.theological = true }

/-- Kanton 10 čl. 163: 'Odredbe ovog Zakona ne odnose se na teološke fakultete, visoke teološke škole i teološke akademije.' -/
def k10Theological : Exception Plan :=
  { source := k10Source "čl. 163", holds := fun s => s.theological = true }

/-- Kanton 10 čl. 15 st. 5: 'sporazumom osnivači (suosnivači) mogu odrediti koji će se zakonski propisi primjenjivati na tu
visokoškolsku ustanovu, bez obzira na njezino sjedište'; čl. 157 st. 6 says the same for the Sveučilište u Mostaru. -/
def k10Agreement : Exception Plan :=
  { source := k10Source "čl. 15 st. 5", holds := fun s => s.otherLawAgreed = true }

/-- Framework čl. 16 st. 2: 'Senat visokoškolske ustanove … donosi nastavne planove i nastavne programe dodiplomskog,
postdiplomskog i doktorskog studija;'.

Conditions encoded: none, the three studies are the three cycles. Exception: čl. 65 st. 1. Compliant: the senate adopts (on
`.consentSuffices`, or consents). -/
def framework (r : Reading) : Norm Plan Adoption :=
  { source := frameworkSource "čl. 16 st. 2"
    scope := fun _ => True
    exceptions := [frameworkTheological]
    deontic := .duty fun _ c => c.adoptedBy = .senate ∨ (r = .consentSuffices ∧ c.senateConsents = true) }

/-- Kanton 10 čl. 22 st. 2 tač. d: before the decision that the conditions for work are met the povjerenstvo matičara 'donosi
nastavni plan i program'. -/
def k10Founding : Exception Plan :=
  { source := k10Source "čl. 22 st. 2 tač. d", holds := fun s => s.atFounding = true }

/-- Kanton 10 čl. 141 st. 1: 'Nastavne planove i nastavne programe svih ciklusa donose znanstveno-nastavna (fakultetska)
vijeća, odnosno umjetničko-nastavna vijeća ustrojbenih jedinica na koje suglasnost daje senat i nadležno ministarstvo.'

Conditions encoded: a plan of a university's unit, any cycle, not the integral plan of the institution. Exceptions: čl. 22
st. 2 tač. d, čl. 163, čl. 15 st. 5. Compliant: the unit's council adopts, the senate and the Ministry consent. -/
def k10Law : Norm Plan Adoption :=
  { source := k10Source "čl. 141 st. 1"
    scope := fun s => s.ofUnit = true ∧ s.integral = false
    exceptions := [k10Founding, k10Theological, k10Agreement]
    deontic := .duty fun _ c =>
      c.adoptedBy = .unitCouncil ∧ c.senateConsents = true ∧ c.ministryConsents = true }

/-- Witness: the plan of a new second-cycle programme of a faculty of a working university (a hypothetical case). -/
def witness : Plan :=
  { cycle := .second, ofUnit := true, integral := false, atFounding := false, theological := false,
    otherLawAgreed := false }

theorem framework_applies (r : Reading) : (framework r).applies witness :=
  ⟨trivial, by simp [framework, frameworkTheological, witness]⟩

theorem k10Law_applies : k10Law.applies witness :=
  ⟨⟨rfl, rfl⟩, by simp [k10Law, k10Founding, k10Theological, k10Agreement, witness]⟩

/-- The teaching plan of a new second-cycle programme of a faculty is to be adopted. The framework law has the senate adopt
it, the cantonal law the faculty's council, the senate consenting. One act, one adopter: no conduct honours both. Two legal
orders and no clause that gives way: genuine. -/
theorem conflict : GenuineConflict (framework .adopts) k10Law :=
  ⟨witness, ⟨framework_applies _, k10Law_applies,
    fun _ h => h.1.elim (fun hs => Body.noConfusion (hs.symm.trans h.2.1)) (fun hr => Reading.noConfusion hr.1)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: if the senate's consent were enough for the framework, an adoption by the council with both consents would meet
both laws. -/
theorem no_collision_consentSuffices (s : Plan) : ¬ Collide (framework .consentSuffices) k10Law s :=
  fun ⟨_, _, h⟩ => h ⟨.unitCouncil, true, true⟩ ⟨Or.inr ⟨rfl, rfl⟩, rfl, rfl, rfl⟩

/-- Control: nothing collides over the integral plan of the institution, whose adopter the cantonal law does not name. -/
theorem no_collision_integral (r : Reading) (s : Plan) (h : s.integral = true) : ¬ Collide (framework r) k10Law s :=
  fun ⟨_, ⟨h', _⟩, _⟩ => Bool.noConfusion (h.symm.trans h'.2)

end BihLaw.Findings.Bih0874
