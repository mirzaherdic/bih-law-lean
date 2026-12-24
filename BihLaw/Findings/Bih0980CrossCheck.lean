import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0980, cross-check (MH-1203)

Second formalization, written without reading `BihLaw.Findings.Bih0980` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1203 and the text in `corpus/` of Zeničko-dobojski kanton's Zakon o
predškolskom odgoju i obrazovanju (12/26, "ZDK") and the state Okvirni zakon o predškolskom odgoju i obrazovanju u BiH
(88/07, "OZ").

**OZ binds the canton.** Čl. 3: the cantons' authorities and the registered institutions "obavezni su primjenjivati i
poštivati principe i norme utvrđene ovim zakonom"; čl. 1 st. 2: its standards "ne mogu se smanjivati"; čl. 53 st. 2: it
covers private institutions too.

**Viša is not visoka.** OZ itself tells them apart: čl. 30 "s visokom, višom i srednjom stručnom spremom", čl. 54 st. 2
"sa višom i srednjom školskom spremom". ZDK čl. 42 st. 2 does too, naming the VI level beside "završeno visoko
obrazovanje najmanje prvog ciklusa". Whether a first cycle of 180 ECTS is enough for OZ is not asked here: it is higher
education, and the witness does not have it.

**Transition.** OZ čl. 54 st. 2 and st. 3 are exceptions of the state duty below. St. 3 leaves to the canton a
"prijelazni period za zaposlene s neodgovarajućom stručnom spremom"; ZDK čl. 42 st. 2 is no such period: it is the
permanent condition for every educator, also one first employed now (ZDK's own transition is čl. 84).

ZDK čl. 52 st. 4 and čl. 53 st. 1 only refer to these conditions ("osobu koja ispunjava uvjete utvrđene zakonom";
"uvjete iz člana 42. stav (2)"): a person of the VI level is qualified there, not an unqualified stand-in.
-/

namespace BihLaw.Findings.Bih0980CrossCheck

open BihLaw

/-- Stručna sprema, as both acts name its levels: srednja; viša (VI stepen); visoka (VII stepen, or a first cycle). -/
inductive Level where
  | srednja
  | visa
  | visoka
  deriving DecidableEq, Repr

/-- A person who is to work as an educator in a preschool institution of the canton, public or private. -/
structure Situation where
  /-- the day of the work, `YYYYMMDD` -/
  day : Nat
  level : Level
  /-- the qualification is in preschool education ('iz oblasti predškolskog odgoja i obrazovanja') -/
  preschoolField : Bool
  /-- ECTS points, for a Bologna degree (0 without one) -/
  ects : Nat
  /-- established health capability (ZDK čl. 42 st. 1) -/
  healthy : Bool
  /-- years of service as an educator -/
  yearsOfService : Nat
  /-- already employed, with a transitional period set for such employees by the canton's law still running
  (OZ čl. 54 st. 3) -/
  inTransition : Bool
  deriving DecidableEq, Repr

/-- Whether the person works as an educator with children in the educational process. -/
structure Conduct where
  worksAsEducator : Bool
  deriving DecidableEq, Repr

def zdk (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law
    act := "Zakon o predškolskom odgoju i obrazovanju"
    gazette := "Službene novine Zeničko-dobojskog kantona 12/26", article }

def oz (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 88/07", article }

/-- ZDK čl. 42 st. 2: "Odgajatelji koji rade u predškolskoj ustanovi trebaju imati najmanje VI stepen stručne spreme iz
oblasti predškolskog odgoja i obrazovanja ili završeno visoko obrazovanje najmanje prvog ciklusa Bolonjskog sistema
studiranja s najmanje 180 ECTS bodova." St. 1 adds "utvrđenu zdravstvenu sposobnost". Who meets this may work as an
educator. In force on the eighth day after 29. 5. 2026 (čl. 87). -/
def sixthLevelSuffices : Norm Situation Conduct :=
  { source := zdk "čl. 42 st. 2"
    enacted := 20260606
    scope := fun s => 20260606 ≤ s.day ∧ s.healthy = true ∧
      ((s.level ≠ .srednja ∧ s.preschoolField = true) ∨ (s.level = .visoka ∧ 180 ≤ s.ects))
    deontic := .permission fun _ c => c.worksAsEducator = true }

/-- OZ čl. 54 st. 2: "Odgajatelji koji imaju više od 20 godina staža sa višom i srednjom školskom spremom mogu ostati u
odgojno-obrazovnom procesu do odlaska u penziju." -/
def longService : Exception Situation :=
  { source := oz "čl. 54 st. 2", holds := fun s => 20 < s.yearsOfService ∧ s.level ≠ .visoka }

/-- OZ čl. 54 st. 3: "Prijelazni period za zaposlene s neodgovarajućom stručnom spremom regulira se zakonom koji utvrde
nadležne obrazovne vlasti." -/
def transition : Exception Situation :=
  { source := oz "čl. 54 st. 3", holds := fun s => s.inTransition = true }

/-- OZ čl. 54 st. 1: "Stupanjem na snagu ovog zakona, odgajatelji koji rade s djecom u odgojno-obrazovnom procesu moraju
imati visoku stručnu spremu u oblasti predškolskog odgoja." In force 21. 11. 2007 (čl. 55). -/
def higherEducationRequired : Norm Situation Conduct :=
  { source := oz "čl. 54 st. 1"
    enacted := 20071121
    scope := fun s => 20071121 ≤ s.day
    exceptions := [longService, transition]
    deontic := .duty fun s c =>
      c.worksAsEducator = true → s.level = .visoka ∧ s.preschoolField = true }

/-- A healthy person with a viša (VI level) qualification in preschool education, first employed as an educator today. -/
def witness : Situation :=
  { day := 20261224, level := .visa, preschoolField := true, ects := 0, healthy := true
    yearsOfService := 0, inTransition := false }

theorem state_applies : higherEducationRequired.applies witness := by
  refine ⟨by simp [higherEducationRequired, witness], ?_⟩
  intro e he
  simp [higherEducationRequired] at he
  rcases he with h | h <;> subst h <;> simp [longService, transition, witness]

/-- Witness: a person with a VI-level qualification in preschool education takes a first post as an educator. ZDK čl. 42
st. 2 calls that qualification enough; OZ čl. 54 st. 1 requires a higher one of every educator who works with children,
and neither the 20 years of service nor a transitional period covers a new educator. The norms belong to different
legal orders and neither yields. -/
theorem conflict : GenuineConflict sixthLevelSuffices higherEducationRequired := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl (by simp [sixthLevelSuffices, witness]),
    state_applies, ⟨true⟩, rfl, ?_⟩,
    unsettled_of_order_ne (by simp [sixthLevelSuffices, higherEducationRequired, zdk, oz]) id id⟩
  simp [witness]

/-- An educator who has more than 20 years of service and a viša qualification is no case of the conflict. -/
theorem no_conflict_long_service {s : Situation} (h : 20 < s.yearsOfService) (hl : s.level ≠ .visoka) :
    ¬ GenuineConflictAt sixthLevelSuffices higherEducationRequired s :=
  not_genuine_of_defeated (.inr ⟨longService, by simp [higherEducationRequired], h, hl⟩)

end BihLaw.Findings.Bih0980CrossCheck
