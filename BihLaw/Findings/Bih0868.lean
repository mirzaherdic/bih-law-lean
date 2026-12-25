import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0868: a scientific institute, a unit of the university, may be a legal person (Kanton 10 Zakon o visokom obrazovanju čl. 65 st. 3, 5) vs the units of an institution have no legal personality independent of it (Okvirni zakon o visokom obrazovanju čl. 20 st. 1–2)

Formalized in MH-1452. The shape of BIH-0757 (Srednjobosanski kanton) and BIH-0791 (Zapadnohercegovački kanton); the
conditions below are those of the Kanton 10 law itself.

Zakon o visokom obrazovanju (Narodne novine Hercegbosanske županije 9/09; no amending act found; the slips are the gazette file's), čl. 65:
* st. 3: 'Znanstveni institut je znanstveno istraživačka ustrojbena jedinica sveučilišta koja obavlja fundamenta1na,
  primijenjena i razvojna istraživanja iz odgovarajućeg znanstvenog područja.'
* st. 4: 'Ustroj bene jedinice ne mogu imati status pravne osobe.'
* st. 5: 'Znanstveni institut može imati status pravne osobe što se utvrđuje osnivačkim aktom.'

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09), čl. 20:
* st. 1: 'Statut visokoškolske ustanove predviđa organizacionu strukturu unutar ustanove koju čine jedinice koje mogu biti
  fakulteti, instituti, centri, akademije ili škole.'
* st. 2: 'S ciljem promocije i osiguranja integracije akademskog, finansijskog i prostornog planiranja i razvoja ustanove,
  godinu dana nakon stupanja na snagu ovog zakona, takve jedinice neće imati pravni subjektivitet nezavisno od ustanove.
  U prijelaznom periodu, …, fakulteti koji već imaju status pravnog lica … mogu taj status zadržati, …'

Modelling choices.
* Situation: on a given day the founding act of a higher education institution settles the status of one of its units.
* Conduct: the status the act gives the unit: whether it is a legal person, and whether it stays subject to the
  institution's statute and organs.
* Dates. The framework law was published on 7. 8. 2007 and entered into force on the eighth day (čl. 66), 15. 8. 2007; its
  year ended on 15. 8. 2008. The Kanton 10 law was published on 20. 11. 2009 and entered into force on 28. 11. 2009 (čl. 169).
  The framework's transitional sentence concerns faculties within that year only, so it reaches no case of the duty.
* Transition: Kanton 10 čl. 157 st. 1 lets the units of the Sveučilište u Mostaru, its institutes included, go on under the
  earlier rules until they are aligned, and st. 4 ends the integration by 30. 9. 2011 at the latest. An institute still under
  the earlier rules is taken out of the permission (`transitional`); the witness is not one.
* Choice of law: čl. 15 st. 5 lets the co-founders of a public institution, and čl. 157 st. 6 those of the Sveučilište u
  Mostaru, agree which law applies to it: an `Exception` (`otherLaw`). Without an agreement the law of the seat applies
  (čl. 15 st. 5), which `underCantonalLaw` presupposes. Čl. 167 keeps the law on the Sveučilište u Mostaru in force where it
  is not contrary to this one; that law is not in the corpus, and the witness is a university in general.
* Theological institutions are outside both laws (framework čl. 65 st. 1, Kanton 10 čl. 163): an `Exception` of each norm.
* Kanton 10 st. 5 against st. 4 is settled inside the Kanton 10 law (st. 5 is the narrower rule) and is not at issue here.
* The framework (`Reading`), the finding's main doubt:
  - `.noPersonality`, on which the theorem rests: units have no legal personality of their own; 'nezavisno od ustanove' says
    that the only legal person is the institution. For it: the stated purpose (one academic, financial and spatial
    planning), and the transitional sentence, which treats a faculty's 'status pravnog lica' as such as what ends.
  - `.independentOnly`: only a personality free of the institution is forbidden, so a unit may be a legal person within the
    university. `subordinate_complies_independentOnly` proves that the witness's status is then lawful. Kanton 10 čl. 72 gives
    the institute organs 'u skladu s osnivačkim aktom i statutom sveučilišta', so the Kanton 10 law itself keeps it subject to
    the university, which makes the doubt real.
* Kanton 10 st. 5 is read of the institute st. 3 defines, a unit of the university (also čl. 64 st. 1), not of a separate legal
  person founded beside it (framework čl. 14 st. 2 leaves that possible).
* Binding force: framework čl. 63 st. 1 ('kantonalni zakoni iz oblasti visokog obrazovanja uskladit će se s odredbama
  ovog zakona'). Whether the State could bind the cantons in higher education is a constitutional question this module
  does not decide. No clause of either act orders the norms: the Kanton 10 law does not name the framework law, and framework čl. 63 st. 2 leaves to
  the cantons only what the framework does not regulate. Hence `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih0868

/-- The kinds of unit framework čl. 20 st. 1 lists. -/
inductive UnitKind where
  | faculty
  | institute
  | centre
  | academy
  | school
  deriving Repr, DecidableEq

/-- A unit of a higher education institution, whose status its founding act settles. -/
structure Unit where
  /-- The day the status is settled, `YYYYMMDD`. -/
  day : Nat
  kind : UnitKind
  /-- The institution is a university (Kanton 10 čl. 65 st. 3: 'ustrojbena jedinica sveučilišta'). -/
  ofUniversity : Bool
  /-- It does the research st. 3 names ('obavlja fundamenta1na, primijenjena i razvojna istraživanja'). -/
  doesResearch : Bool
  /-- The institution is in the Županija, or was founded or co-founded by it (Kanton 10 čl. 1, čl. 2 st. 1). -/
  underCantonalLaw : Bool
  /-- An institute of the existing Sveučilište still working under the earlier rules (Kanton 10 čl. 157 st. 1). -/
  underEarlierRules : Bool
  /-- The co-founders agreed that another law applies (Kanton 10 čl. 15 st. 5; čl. 157 st. 6 for the Sveučilište u Mostaru). -/
  otherLawAgreed : Bool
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

def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law,
    act := "Zakon o visokom obrazovanju",
    gazette := "Narodne novine Hercegbosanske županije 9/09",
    article := article }

/-- Framework čl. 65 st. 1: 'Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije.' -/
def frameworkTheological : Exception Unit :=
  { source := frameworkSource "čl. 65 st. 1", holds := fun s => s.theological = true }

/-- Kanton 10 čl. 163: 'Odredbe ovog Zakona ne odnose se na teološke fakultete, visoke teološke škole i teološke akademije.' -/
def cantonTheological : Exception Unit :=
  { source := cantonSource "čl. 163", holds := fun s => s.theological = true }

/-- Kanton 10 čl. 157 st. 1: the units of the Sveučilište, 'kao i znanstvene ustroj bene jedinice (instituti) i druge pravne osobe
u sastavu Sveučilišta, nastavljaju s radom prema dosadašnjim popisima do usklađivanja istih s novim propisima'. -/
def transitional : Exception Unit :=
  { source := cantonSource "čl. 157 st. 1", holds := fun s => s.underEarlierRules = true }

/-- Kanton 10 čl. 15 st. 5: '… ili sporazumom osnivači (suosnivači) mogu odrediti koji će se zakonski propisi primjenjivati na
tu visokoškolsku ustanovu, bez obzira na njezino sjedište.' Čl. 157 st. 6 says the same of the Sveučilište u Mostaru. -/
def otherLaw : Exception Unit :=
  { source := cantonSource "čl. 15 st. 5, čl. 157 st. 6", holds := fun s => s.otherLawAgreed = true }

/-- Kanton 10 čl. 65 st. 5, with st. 3. Conditions encoded: the law is in force and applies to the institution (čl. 1, čl. 2
st. 1, čl. 169); the unit is a scientific institute ('Znanstveni institut'), a research unit of a university. Exceptions:
čl. 163, čl. 157 st. 1, čl. 15 st. 5, čl. 157 st. 6. Allowed: the status of a legal person, set by the founding act. -/
def cantonInstitute : Norm Unit Status :=
  { source := cantonSource "čl. 65 st. 5"
    enacted := 20091128
    scope := fun s => 20091128 ≤ s.day ∧ s.underCantonalLaw = true ∧ s.kind = .institute ∧ s.ofUniversity = true ∧
      s.doesResearch = true
    exceptions := [cantonTheological, transitional, otherLaw]
    deontic := .permission fun _ c => c.legalPerson = true }

/-- What framework čl. 20 st. 2 asks of a unit's status, on each reading. -/
def Integrated : Reading → Status → Prop
  | .noPersonality, c => c.legalPerson = false
  | .independentOnly, c => c.legalPerson = true → c.subordinate = true

/-- Framework čl. 20 st. 2, with st. 1. Conditions encoded: a unit of any listed kind of any institution (the situation
type), from a year after the framework law entered into force ('godinu dana nakon stupanja na snagu ovog zakona').
Exception: čl. 65 st. 1. -/
def framework (r : Reading) : Norm Unit Status :=
  { source := frameworkSource "čl. 20 st. 2"
    enacted := 20070815
    scope := fun s => 20080815 ≤ s.day
    exceptions := [frameworkTheological]
    deontic := .duty fun _ c => Integrated r c }

/-- Witness (hypothetical): in 2026 the founder of a university under the Kanton 10 law settles the status of its scientific
institute; no earlier rules and no agreement on another law are in play. -/
def witness : Unit :=
  { day := 20260101, kind := .institute, ofUniversity := true, doesResearch := true, underCantonalLaw := true
    underEarlierRules := false, otherLawAgreed := false, theological := false }

/-- The institute is made a legal person and stays subject to the university's statute. -/
def legalPersonWithin : Status := { legalPerson := true, subordinate := true }

theorem canton_applies : cantonInstitute.applies witness :=
  ⟨by simp [cantonInstitute, witness],
    by simp [cantonInstitute, cantonTheological, transitional, otherLaw, witness]⟩

theorem framework_applies (r : Reading) : (framework r).applies witness :=
  ⟨by simp [framework, witness], by simp [framework, frameworkTheological, witness]⟩

/-- The founding act makes the university's scientific institute a legal person: Kanton 10 čl. 65 st. 5 allows it for just such
a unit, and framework čl. 20 st. 2 lets no unit, institutes included (st. 1), have legal personality once the year has
passed. Different legal orders and no deferring clause: genuine, on the reading that units have no legal personality of
their own. -/
theorem conflict : GenuineConflict cantonInstitute (framework .noPersonality) :=
  ⟨witness, ⟨canton_applies, framework_applies _,
    ⟨legalPersonWithin, rfl, fun h => Bool.noConfusion (show true = false from h)⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- On the same reading every case of the permission collides: the Kanton 10 law entered into force after the framework's year
had ended, so st. 5 never had a lawful use. -/
theorem always_collides (s : Unit) (h : cantonInstitute.applies s) :
    Collide cantonInstitute (framework .noPersonality) s := by
  have hd : 20091128 ≤ s.day := h.1.1
  have ht : ¬ s.theological = true := h.2 cantonTheological (by simp [cantonInstitute])
  refine ⟨h, ⟨show 20080815 ≤ s.day by omega, ?_⟩,
    legalPersonWithin, rfl, fun h => Bool.noConfusion (show true = false from h)⟩
  intro e he
  have : e = frameworkTheological := by simpa [framework] using he
  subst this
  exact ht

/-- On the other reading an institute that is a legal person within the university, subject to its statute, is lawful under
the framework too. -/
theorem subordinate_complies_independentOnly : Integrated .independentOnly legalPersonWithin :=
  fun _ => rfl

/-- Control: for a unit other than a scientific institute the Kanton 10 permission does not apply (st. 4 forbids the status). -/
theorem no_collision_other_unit (r : Reading) (s : Unit) (h : s.kind ≠ .institute) :
    ¬ Collide cantonInstitute (framework r) s :=
  fun hc => h hc.1.1.2.2.1

end BihLaw.Findings.Bih0868
