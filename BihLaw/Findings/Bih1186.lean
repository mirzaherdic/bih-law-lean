import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1186: fee for the compulsory preschool year in Zapadnohercegovački kanton: a municipal kindergarten charges parents for its services (Zakon o predškolskom odgoju i naobrazbi čl. 44 st. 4) vs parents may support the programmes except compulsory preschool education (state Okvirni zakon o predškolskom odgoju i obrazovanju čl. 41 tač. a, čl. 16 st. 1)

Formalized in MH-943.

Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 88/07):
* čl. 16 st. 1: 'U godini pred polazak u osnovnu školu, predškolski odgoj i obrazovanje obavezno je za svu djecu predškolskog
  uzrasta.' st. 2: 'Uvjete i načine finansiranja, programe i vrijeme trajanja predškolskog odgoja i obrazovanja, reguliraju
  odgovarajućim zakonom nadležne obrazovne vlasti.'
* čl. 40 st. 1: 'Osnivač predškolske ustanove osigurava sredstva potrebna za osnivanje, rad i provođenje programa …'.
* čl. 41: 'Programi predškolskog odgoja i obrazovanja, izuzev obaveznog predškolskog odgoja, finansijski se mogu podržavati i
  na sljedeći način: a) od roditelja djece predškolske dobi zavisno od socijalnog statusa i b) donacijama.'
* čl. 42: 'Sredstva za realizaciju kraćih i specijaliziranih programa rada i troškove ishrane djece osiguravaju korisnici
  usluga.'

Zakon o predškolskom odgoju i naobrazbi (Narodne novine Županije Zapadnohercegovačke 7/98; paragraphs counted by
position), čl. 44 st. 4: 'Dječji vrtić, koji je osnovala općina, naplaćuje svoje usluge od roditelja - korisnika usluga,
sukladno mjerilima koje utvrđuje općinsko vijeće.' The law of 1998 knows no compulsory year; it only gives children in
the year before school priority in enrolment (čl. 19 st. 1).

Modelling choices.
* Situation: a service a kindergarten gives a child, and the price the council's criteria give for it (`councilPrice`).
  Conduct: the amount the parents are charged, in fening (`Nat`).
* 'Naplaćuje' is a duty: the kindergarten charges what the criteria give, and has no choice to waive it. The council does:
  where its price is nothing both laws are met (`no_collision_free`). The conflict is there whenever the council has set a
  price for the regular programme without exempting the year before school, which čl. 44 st. 4 does not ask it to do.
* The framework duty. Čl. 40 puts the funds on the founder; čl. 41 opens a further source ('i na sljedeći način'), the
  parents, and takes compulsory preschool education out of it. So parents may not be charged for it. This is a reading
  a contrario, but of an express exception: 'izuzev obaveznog predškolskog odgoja' has no other effect.
* Meals and the shorter and specialised programmes are paid by users (čl. 42): an `Exception`. The witness pays for the
  regular educational programme.
* A child in the year before school who attends a regular group receives there the education čl. 16 st. 1 makes
  compulsory (čl. 23 tač. e keeps the separate programme for children 'ako nisu obuhvaćena nekim oblikom predškolskog
  odgoja'). How many hours are compulsory is left to cantonal law (čl. 16 st. 2), which sets none here; a fee only for
  hours beyond the compulsory programme is not reached (`service`).
* Čl. 16 st. 2 on two readings (`Reading`). `.withinFramework`: the cantons regulate financing by an 'odgovarajući zakon'
  within the framework law's own rules, čl. 41 among them (čl. 3, čl. 51). `.handsOver`: the framework law gives way to
  whatever cantonal law says on financing. On the second the cantonal norm prevails (`settled_handsOver`) and there is no
  defect. The first is taken, because the second would leave the exception in čl. 41 without effect.
* Binding force: framework čl. 3, čl. 51. No provision in corpus ranks the framework law above cantonal law; whether the State
  could bind the cantons in preschool education is a constitutional question this module does not decide.
-/

namespace BihLaw.Findings.Bih1186

/-- What the kindergarten provides and the charge would be for. -/
inductive Service where
  /-- The regular educational programme. -/
  | regularProgramme
  /-- Hours of stay beyond the compulsory programme. -/
  | extraHours
  /-- Meals (framework čl. 42). -/
  | meals
  /-- A shorter or specialised programme (framework čl. 42). -/
  | shorterOrSpecialised
  deriving Repr, DecidableEq

/-- A service given to a child in a kindergarten of Zapadnohercegovački kanton. -/
structure ServiceToChild where
  /-- The child is in the year before starting primary school. -/
  yearBeforeSchool : Bool
  service : Service
  /-- The kindergarten was founded by a municipality (ZZH čl. 44 st. 4). -/
  municipal : Bool
  /-- What the parents owe for this service under the municipal council's criteria (ZZH čl. 44 st. 4), in fening. -/
  councilPrice : Nat
  deriving Repr

/-- The two readings of framework čl. 16 st. 2. -/
inductive Reading where
  /-- The cantons regulate financing within the framework law's own rules. -/
  | withinFramework
  /-- The framework law gives way to cantonal law on financing. -/
  | handsOver
  deriving Repr, DecidableEq

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 88/07",
    article := article }

def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o predškolskom odgoju i naobrazbi",
    gazette := "Narodne novine Županije Zapadnohercegovačke 7/98",
    article := article }

/-- Framework čl. 42: 'Sredstva za realizaciju kraćih i specijaliziranih programa rada i troškove ishrane djece osiguravaju
korisnici usluga.' -/
def usersPay : Exception ServiceToChild :=
  { source := frameworkSource "čl. 42"
    holds := fun s => s.service = .meals ∨ s.service = .shorterOrSpecialised }

/-- Framework čl. 41 tač. a, with čl. 16 st. 1 and čl. 40 st. 1: 'Programi predškolskog odgoja i obrazovanja, izuzev obaveznog
predškolskog odgoja, finansijski se mogu podržavati i na sljedeći način: a) od roditelja djece predškolske dobi …'.

Conditions encoded: a child in the year before school, and a service other than hours beyond the compulsory programme.
Compliant: the parents are charged nothing. Exception: čl. 42. `yields`: only on the reading `.handsOver` of čl. 16 st. 2
('Uvjete i načine finansiranja … reguliraju odgovarajućim zakonom nadležne obrazovne vlasti'), to cantonal laws. -/
def frameworkFree (r : Reading) : Norm ServiceToChild Nat :=
  { source := frameworkSource "čl. 41 tač. a"
    scope := fun s => s.yearBeforeSchool = true ∧ s.service ≠ .extraHours
    exceptions := [usersPay]
    yields := fun src => r = .handsOver ∧ (∃ n, src.jurisdiction = .canton n) ∧ src.rank = .law
    deontic := .duty fun _ charged => charged = 0 }

/-- ZZH čl. 44 st. 4: 'Dječji vrtić, koji je osnovala općina, naplaćuje svoje usluge od roditelja - korisnika usluga, sukladno
mjerilima koje utvrđuje općinsko vijeće.'

Conditions encoded: a kindergarten founded by a municipality. Compliant: the parents are charged what the council's criteria
give. -/
def cantonFee : Norm ServiceToChild Nat :=
  { source := cantonSource "čl. 44 st. 4"
    scope := fun s => s.municipal = true
    deontic := .duty fun s charged => charged = s.councilPrice }

/-- Witness: a child of five and a half, in the year before school, attends a regular group of the municipal kindergarten in
Široki Brijeg; under the municipal council's criteria the parents owe 100 KM a month for the educational programme. -/
def witness : ServiceToChild :=
  { yearBeforeSchool := true, service := .regularProgramme, municipal := true, councilPrice := 10000 }

theorem framework_applies (r : Reading) : (frameworkFree r).applies witness := by
  refine ⟨⟨rfl, by decide⟩, ?_⟩
  intro e he
  simp only [frameworkFree, List.mem_cons, List.mem_nil_iff, or_false] at he
  subst he
  simp [usersPay, witness]

theorem canton_applies : cantonFee.applies witness :=
  Norm.applies_of_no_exceptions rfl rfl

/-- With čl. 16 st. 2 read within the framework law, both norms govern the witness: the cantonal law has the kindergarten
charge the council's price, 100 KM; the framework law keeps parents' money away from compulsory preschool education. No
charge is both 100 KM and nothing. Different legal orders and no deferring clause: genuine. -/
theorem conflict : GenuineConflict (frameworkFree .withinFramework) cantonFee :=
  ⟨witness, ⟨framework_applies _, canton_applies, fun _ ⟨h1, h2⟩ => absurd (h1.symm.trans h2) (by decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => Reading.noConfusion h.1) (fun h => h)⟩

/-- With čl. 16 st. 2 read as handing financing over, the cantonal norm prevails and there is no defect. -/
theorem settled_handsOver : Settled cantonFee (frameworkFree .handsOver) := by
  refine ⟨⟨.express, rfl, Or.inl ⟨rfl, ⟨_, rfl⟩, rfl⟩⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.1 (by simp [SameOrder, frameworkFree, cantonFee, frameworkSource, cantonSource])
  | posterior => exact absurd hp.1 (by simp [SameOrder, frameworkFree, cantonFee, frameworkSource, cantonSource])
  | superior => exact hp.2 ⟨rfl, ⟨_, rfl⟩, rfl⟩
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1

/-- Control: a charge for meals is the users' under framework čl. 42. -/
theorem no_collision_meals (r : Reading) :
    ¬ Collide (frameworkFree r) cantonFee { witness with service := .meals } :=
  not_collide_of_defeated_left ⟨usersPay, by simp [frameworkFree], Or.inl rfl⟩

/-- Control: where the council's criteria ask nothing for the service, charging nothing honours both. -/
theorem no_collision_free (r : Reading) :
    ¬ Collide (frameworkFree r) cantonFee { witness with councilPrice := 0 } :=
  fun ⟨_, _, h⟩ => h 0 ⟨rfl, rfl⟩

end BihLaw.Findings.Bih1186
