import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0791: a scientific institute, a unit of the university, may be a legal person (Zapadnohercegovački kanton Zakon o visokom obrazovanju čl. 61 st. 4, 6) vs the units of an institution have no legal personality independent of it (Okvirni zakon o visokom obrazovanju čl. 20 st. 1–2)

Formalized in MH-800. The shape of BIH-0757 (Srednjobosanski kanton).

Zakon o visokom obrazovanju (Narodne novine Županije Zapadnohercegovačke 10/09; no amending act found), čl. 61, whose
paragraphs are printed (1), (3), (4), (5), (6), cited by the printed numbers:
* st. 4: 'Znanstveni institut je znanstvenoistraživačka ustrojbena jedinica sveučilišta koja obavlja fundamentalna,
  primijenjena i razvojna istraživanja iz odgovarajućeg znanstvenog područja.'
* st. 5: 'Ustrojbene jedinice ne mogu imati status pravne osobe.'
* st. 6: 'Znanstveni institut može imati status pravne osobe što se utvrđuje osnivačkim aktom.'

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09), čl. 20:
* st. 1: 'Statut visokoškolske ustanove predviđa organizacionu strukturu unutar ustanove koju čine jedinice koje mogu biti
  fakulteti, instituti, centri, akademije ili škole.'
* st. 2: 'S ciljem promocije i osiguranja integracije akademskog, finansijskog i prostornog planiranja i razvoja ustanove,
  godinu dana nakon stupanja na snagu ovog zakona, takve jedinice neće imati pravni subjektivitet nezavisno od ustanove.
  U prijelaznom periodu, …, fakulteti koji već imaju status pravnog lica … mogu taj status zadržati, …'

Modelling choices.
* Situation: the founding act of an institution under the ŽZH law settles the status of one of its units: the unit's kind,
  whether the institution is a university, whether the framework's year has passed, and whether the unit is theological.
* Conduct: the status the act gives the unit: whether it is a legal person, and whether it stays subject to the university's
  statute and organs.
* The framework's year (59/07) had passed before the ŽZH law of 2009 entered into force; the field `yearPassed` keeps the
  condition visible. The transitional sentence concerns faculties within that year only.
* ŽZH st. 6 against st. 5 is settled inside the ŽZH law (st. 6 is the narrower rule) and is not at issue here.
* The framework (`Reading`), the finding's main doubt:
  - `.noPersonality`, on which the theorem rests: units have no legal personality of their own; 'nezavisno od ustanove' says
    that the only legal person is the institution. For it: the stated purpose (one academic, financial and spatial
    planning), and the transitional sentence, which treats a faculty's 'status pravnog lica' as such as what ends.
  - `.independentOnly`: only a personality free of the institution is forbidden, so a unit may be a legal person within the
    university. `subordinate_complies_independentOnly` proves that the witness's status is then lawful. ŽZH čl. 68 gives the
    institute organs 'u skladu sa osnivačkim aktom i statutom sveučilišta', so the ŽZH law itself keeps it subject to the
    university, and the theorem does not rest on a freer status.
* ŽZH st. 6 is read of the institute st. 4 defines, a unit of the university, not of a separate legal person founded beside
  it: čl. 154 st. 1 too speaks of 'znanstvene ustrojbene jedinice (instituti) i druge pravne osobe u sastavu Sveučilišta'.
* Theological institutions are outside both laws (framework čl. 65 st. 1, ŽZH čl. 160): an `Exception` of each norm.
* Binding force: framework čl. 63 st. 1 ('kantonalni zakoni iz oblasti visokog obrazovanja uskladit će se s odredbama
  ovog zakona'). Whether the State could bind the cantons in higher education is a constitutional question this module
  does not decide. No clause of either act orders the norms: the ŽZH law does not name the framework law, and framework
  čl. 63 st. 2 leaves to the cantons only what the framework does not regulate. Hence `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih0791

/-- The kinds of unit framework čl. 20 st. 1 lists. -/
inductive UnitKind where
  | faculty
  | institute
  | centre
  | academy
  | school
  deriving Repr, DecidableEq

/-- A unit of a higher education institution under the ŽZH law, whose status its founding act settles. -/
structure Unit where
  kind : UnitKind
  /-- The institution is a university (ŽZH čl. 61 st. 4: 'ustrojbena jedinica sveučilišta'). -/
  ofUniversity : Bool
  /-- A year has passed since the framework law entered into force. -/
  yearPassed : Bool
  /-- A theological faculty, school or academy, outside both laws. -/
  theological : Bool
  deriving Repr

/-- The status given to the unit. -/
structure Status where
  /-- It has the status of a legal person. -/
  legalPerson : Bool
  /-- It stays subject to the institution's statute and organs. -/
  subordinate : Bool
  deriving Repr

/-- How 'pravni subjektivitet nezavisno od ustanove' (framework čl. 20 st. 2) is read. -/
inductive Reading where
  /-- A unit has no legal personality of its own. -/
  | noPersonality
  /-- A unit has no legal personality free of the institution. -/
  | independentOnly
  deriving Repr, DecidableEq

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09",
    article := article }

def zzhSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o visokom obrazovanju",
    gazette := "Narodne novine Županije Zapadnohercegovačke 10/09",
    article := article }

/-- Framework čl. 65 st. 1: 'Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije.' -/
def frameworkTheological : Exception Unit :=
  { source := frameworkSource "čl. 65 st. 1", holds := fun s => s.theological = true }

/-- ŽZH čl. 160: 'Odredbe ovog Zakona ne odnose se na teološke fakultete, visoke teološke škole i teološke akademije.' -/
def zzhTheological : Exception Unit :=
  { source := zzhSource "čl. 160", holds := fun s => s.theological = true }

/-- ŽZH čl. 61 st. 6, with st. 4. Conditions encoded: the unit is a scientific institute ('Znanstveni institut') of a
university ('ustrojbena jedinica sveučilišta'). Exception: čl. 160. Allowed: the status of a legal person. -/
def zzhInstitute : Norm Unit Status :=
  { source := zzhSource "čl. 61 st. 6"
    scope := fun s => s.kind = .institute ∧ s.ofUniversity = true
    exceptions := [zzhTheological]
    deontic := .permission fun _ c => c.legalPerson = true }

/-- What framework čl. 20 st. 2 asks of a unit's status, on each reading. -/
def Integrated : Reading → Status → Prop
  | .noPersonality, c => c.legalPerson = false
  | .independentOnly, c => c.legalPerson = true → c.subordinate = true

/-- Framework čl. 20 st. 2, with st. 1. Conditions encoded: a unit of any listed kind (the situation type), a year after the
framework law entered into force ('godinu dana nakon stupanja na snagu ovog zakona'). Exception: čl. 65 st. 1. -/
def framework (r : Reading) : Norm Unit Status :=
  { source := frameworkSource "čl. 20 st. 2"
    scope := fun s => s.yearPassed = true
    exceptions := [frameworkTheological]
    deontic := .duty fun _ c => Integrated r c }

/-- Witness: in 2026 the founder of a university under the ŽZH law settles the status of its scientific institute (a
hypothetical case). -/
def witness : Unit := { kind := .institute, ofUniversity := true, yearPassed := true, theological := false }

/-- The institute is made a legal person and stays subject to the university's statute. -/
def legalPersonWithin : Status := { legalPerson := true, subordinate := true }

theorem zzh_applies : zzhInstitute.applies witness :=
  ⟨⟨rfl, rfl⟩, by simp [zzhInstitute, zzhTheological, witness]⟩

theorem framework_applies (r : Reading) : (framework r).applies witness :=
  ⟨rfl, by simp [framework, frameworkTheological, witness]⟩

/-- The founding act makes the university's scientific institute a legal person: ŽZH čl. 61 st. 6 allows it for just such a
unit, and framework čl. 20 st. 2 lets no unit, institutes included (st. 1), have legal personality once the year has passed.
Different legal orders and no deferring clause: genuine, on the reading that units have no legal personality of their own. -/
theorem conflict : GenuineConflict zzhInstitute (framework .noPersonality) :=
  ⟨witness, ⟨zzh_applies, framework_applies _,
    ⟨legalPersonWithin, rfl, fun h => Bool.noConfusion (show true = false from h)⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- On the other reading an institute that is a legal person within the university, subject to its statute, is lawful under
the framework too. -/
theorem subordinate_complies_independentOnly : Integrated .independentOnly legalPersonWithin :=
  fun _ => rfl

/-- Control: for a unit other than a scientific institute the ŽZH permission does not apply (st. 5 forbids the status). -/
theorem no_collision_other_unit (r : Reading) (s : Unit) (h : s.kind ≠ .institute) :
    ¬ Collide zzhInstitute (framework r) s :=
  fun ⟨⟨⟨hk, _⟩, _⟩, _⟩ => h hk

end BihLaw.Findings.Bih0791
