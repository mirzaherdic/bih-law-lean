import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0797: teaching plans and programmes adopted by the senate (Okvirni zakon o visokom obrazovanju čl. 16 st. 2) vs by the units' councils, the senate and the Ministry consenting (Zapadnohercegovački kanton Zakon o visokom obrazovanju čl. 138 st. 1, čl. 58 st. 1 tač. e)

Formalized in MH-801; two exceptions added in MH-1139.

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09):
* čl. 16 st. 2: 'Senat visokoškolske ustanove odlučuje o svim akademskim pitanjima, a posebno: … donosi nastavne planove i
  nastavne programe dodiplomskog, postdiplomskog i doktorskog studija;'
* čl. 16 st. 3: the senate decides 'na prijedlog stručnih tijela organizacionih jedinica'.
* čl. 63 st. 1: the cantonal laws on higher education 'uskladit će se s odredbama ovog zakona'.

Zakon o visokom obrazovanju (Narodne novine Županije Zapadnohercegovačke 10/09, no amendment found):
* čl. 138 st. 1: 'Nastavne planove i nastavne programe svih ciklusa donose znanstveno-nastavna (fakultetska) vijeća, odnosno
  umjetničko-nastavna vijeća ustrojbenih jedinica na koje suglasnost daje senat i nadležno ministarstvo.'
* čl. 58 st. 1 tač. e: the senate 'daje suglasnost na nastavne planove i nastavne programe dodiplomskog, diplomskog i
  doktorskog studija;'
* čl. 17 st. 2 tač. d: at the founding of an institution the povjerenstvo matičara 'donosi nastavni plan i program'.

Modelling choices.
* Situation: a teaching plan and programme of one of the three cycles is adopted, at a unit of a university or elsewhere,
  at the founding of the institution or later. Conduct: who adopts it and who consents.
* 'dodiplomski, postdiplomski i doktorski studij' of the framework are the three cycles of its čl. 5; the canton's 'svih
  ciklusa' the same three. The framework norm therefore has no condition within the situation type.
* The adoption is one act of one body. The canton keeps 'donose' and 'suglasnost' apart in one sentence, and čl. 58 st. 1
  tač. e replaces the framework's 'donosi' by 'daje suglasnost'; the framework names the unit's bodies as proposers (st. 3).
  So the senate's consent is not its adoption (`Reading.adopts`). If a consent without which the plan cannot apply were
  enough for the framework (`.consentSuffices`), both could be met (`no_collision_consentSuffices`).
* Čl. 138 st. 1 speaks of the councils of 'ustrojbenih jedinica': a visoka škola without units is outside it. The founding
  (čl. 17 st. 2 tač. d), theological institutions (čl. 160) and an agreement of the co-founders of the Sveučilište u
  Mostaru on other laws (čl. 154 st. 6) are its `Exception`s. The framework too leaves out theological institutions
  (čl. 65). Čl. 65 and čl. 154 st. 6 were added in the cross-check (MH-1139).
* Priority: two legal orders, so *specialis* and *posterior* do not apply, and neither act has a clause that gives way.
  Čl. 63 st. 1 of the framework tells the cantons to conform, which confirms the defect and does not settle it. Whether the
  State may bind the cantons in higher education is not decided here.
-/

namespace BihLaw.Findings.Bih0797

inductive Cycle where
  | first
  | second
  | third
  deriving DecidableEq, Repr

/-- A teaching plan and programme that is to be adopted. -/
structure Plan where
  cycle : Cycle
  /-- Of a unit (faculty, academy) of a university, which has a council (ŽZH čl. 65 st. 1 tač. a). -/
  ofUnit : Bool
  /-- Adopted at the founding of the institution, before it is allowed to work (ŽZH čl. 17 st. 2). -/
  atFounding : Bool
  /-- Of a theological institution (framework čl. 65, ŽZH čl. 160). -/
  theological : Bool
  /-- The co-founders of the Sveučilište u Mostaru agreed that other laws apply to it (ŽZH čl. 154 st. 6). -/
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
  { jurisdiction := .state, rank := .law, act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09", article }

/-- Framework čl. 65: 'Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije.' -/
def frameworkTheological : Exception Plan :=
  { source := frameworkSource "čl. 65", holds := fun s => s.theological = true }

/-- Framework čl. 16 st. 2: 'Senat visokoškolske ustanove … donosi nastavne planove i nastavne programe dodiplomskog,
postdiplomskog i doktorskog studija;'.

Conditions encoded: none, the three studies are the three cycles. Exception: čl. 65. Compliant: the senate adopts (on `.consentSuffices`, or
consents). -/
def framework (r : Reading) : Norm Plan Adoption :=
  { source := frameworkSource "čl. 16 st. 2"
    enacted := 20070815
    scope := fun _ => True
    exceptions := [frameworkTheological]
    deontic := .duty fun _ c => c.adoptedBy = .senate ∨ (r = .consentSuffices ∧ c.senateConsents = true) }

def zzhSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o visokom obrazovanju",
    gazette := "Narodne novine Županije Zapadnohercegovačke 10/09", article }

/-- ŽZH čl. 17 st. 2 tač. d: before the decision allowing the institution to work the povjerenstvo matičara 'donosi
nastavni plan i program'. -/
def foundingException : Exception Plan :=
  { source := zzhSource "čl. 17 st. 2 tač. d", holds := fun s => s.atFounding = true }

/-- ŽZH čl. 160: 'Odredbe ovog Zakona ne odnose se na teološke fakultete, visoke teološke škole i teološke akademije.' -/
def theologicalException : Exception Plan :=
  { source := zzhSource "čl. 160", holds := fun s => s.theological = true }

/-- ŽZH čl. 154 st. 6: 'Suosnivači Sveučilišta u Mostaru mogu sporazumom odrediti koji će se zakonski propisi primjenjivati
na Sveučilište u Mostaru, bez obzira na njegovo sjedište.' -/
def agreementException : Exception Plan :=
  { source := zzhSource "čl. 154 st. 6", holds := fun s => s.otherLawAgreed = true }

/-- ŽZH čl. 138 st. 1: 'Nastavne planove i nastavne programe svih ciklusa donose znanstveno-nastavna (fakultetska) vijeća,
odnosno umjetničko-nastavna vijeća ustrojbenih jedinica na koje suglasnost daje senat i nadležno ministarstvo.'

Conditions encoded: a plan of a university's unit, any cycle. Exceptions: čl. 17 st. 2 tač. d, čl. 160, čl. 154 st. 6. Compliant: the
unit's council adopts, the senate and the Ministry consent. -/
def zzhLaw : Norm Plan Adoption :=
  { source := zzhSource "čl. 138 st. 1"
    enacted := 20090714
    scope := fun s => s.ofUnit = true
    exceptions := [foundingException, theologicalException, agreementException]
    deontic := .duty fun _ c =>
      c.adoptedBy = .unitCouncil ∧ c.senateConsents = true ∧ c.ministryConsents = true }

/-- Witness: the plan of a new second-cycle programme of a faculty of a working university. -/
def witness : Plan :=
  { cycle := .second, ofUnit := true, atFounding := false, theological := false, otherLawAgreed := false }

theorem framework_applies (r : Reading) : (framework r).applies witness :=
  ⟨trivial, by simp [framework, frameworkTheological, witness]⟩

theorem zzhLaw_applies : zzhLaw.applies witness :=
  ⟨rfl, by simp [zzhLaw, foundingException, theologicalException, agreementException, witness]⟩

/-- The teaching plan of a new second-cycle programme of a faculty is to be adopted. The framework law has the senate adopt
it, the cantonal law the faculty's council, the senate consenting. One act, one adopter: no conduct honours both. Two legal
orders and no clause that gives way: genuine. -/
theorem conflict : GenuineConflict (framework .adopts) zzhLaw :=
  ⟨witness, ⟨framework_applies _, zzhLaw_applies,
    fun _ h => h.1.elim (fun hs => Body.noConfusion (hs.symm.trans h.2.1)) (fun hr => Reading.noConfusion hr.1)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: if the senate's consent were enough for the framework, an adoption by the council with both consents would meet
both laws. -/
theorem no_collision_consentSuffices (s : Plan) : ¬ Collide (framework .consentSuffices) zzhLaw s :=
  fun ⟨_, _, h⟩ => h ⟨.unitCouncil, true, true⟩ ⟨Or.inr ⟨rfl, rfl⟩, rfl, rfl, rfl⟩

end BihLaw.Findings.Bih0797
