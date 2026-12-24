import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1161, cross-check (MH-1235)

Second formalization, written without reading `BihLaw.Findings.Bih1161` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the text in `corpus/`.

**Cantonal law.** Zakon o unutrašnjim poslovima Hercegovačko-neretvanskog kantona:

* čl. 68 st. 1 tač. 2: "Pored težih povreda radne dužnosti utvrđenih zakonom kao teža povreda radne dužnosti smatra se i: …
  samovoljno napuštanje radnog mjesta ili mjesta obezbjeđenja određenih lica ili objekata".
* It names no group of staff. Čl. 1 has the law govern the "disciplinska odgovornost … službenika i namještenika
  Ministarstva", and čl. 68 tač. 5 and 6 speak of "drugim službenicima i namještenicima": employees are meant too.
* The law sets no penalties for the breach. Čl. 55 applies the laws on the staff of the canton's administration "ako zakonom
  nije drugačije propisano"; that sentence yields to čl. 68, not čl. 68 to it.

**Federal law.** Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine:

* čl. 1: employees in the administrative bodies of the cantons, so also of this Ministry; čl. 73 ("ako posebnim zakonom nije
  drugačije određeno") is about other bodies.
* čl. 53 st. 2 tač. 2: a light breach is "napuštanje posla u toku radnog vremena bez odobrenja, ili iz neopravdanih razloga".
* čl. 53 st. 3: the severe breaches are those the Zakon o državnoj službi sets for civil servants. Its čl. 55 st. 2 has
  the general item "kršenje pravila radne discipline"; čl. 53 st. 2 names leaving work itself, so that item is not read as
  making the same act severe.
* čl. 54 st. 1: "za lahke povrede … izriču se disciplinske mjere: opomena, javna opomena" (tač. 1), "za teške povrede …
  disciplinske kazne": a fine, suspension of the right to a pay increase, the end of the employment (tač. 2).
* čl. 52: an employee answers for breaches "utvrđene ovim ili drugim zakonom". Another law may add breaches; the clause does
  not say that it may regrade one čl. 53 st. 2 lists as light, so it is not read as a yield clause.
* čl. 79 told the cantons to repeal their laws on the employment of employees; it does not make čl. 53 give way.

**The conduct** is the decision on a proven breach: the class it is put in and the measure imposed, if any (čl. 54: "mogu se
izreći").
-/

namespace BihLaw.Findings.Bih1161CrossCheck

open BihLaw

/-- An established act of a member of staff. -/
structure Situation where
  /-- the body is the Ministry of Internal Affairs of Hercegovačko-neretvanski kanton -/
  hnkMinistry : Bool
  /-- the body is an 'organ državne uprave' of the Federation, a canton, a city or a municipality (federal čl. 1) -/
  administrativeBody : Bool
  /-- the person is an employee (namještenik, federal čl. 3) -/
  employee : Bool
  /-- the person left the workplace ('napuštanje radnog mjesta', 'napuštanje posla') -/
  leftWorkplace : Bool
  /-- on their own will ('samovoljno', cantonal čl. 68 st. 1 tač. 2) -/
  arbitrarily : Bool
  /-- during working hours ('u toku radnog vremena') -/
  duringWorkingHours : Bool
  /-- with permission; its absence is 'bez odobrenja' -/
  permission : Bool
  /-- for reasons that do not justify it ('iz neopravdanih razloga') -/
  unjustifiedReasons : Bool
  deriving Repr, DecidableEq

/-- Light or severe ('lahke i teške', federal čl. 53 st. 1; 'teža povreda', cantonal čl. 68). -/
inductive BreachClass where
  | light | severe
  deriving Repr, DecidableEq

/-- The measures and penalties of federal čl. 54 st. 1. -/
inductive Measure where
  | warning | publicWarning
  | fine | noPayIncrease | dismissal
  deriving Repr, DecidableEq

/-- Tač. 1 gives the measures for a light breach, tač. 2 the penalties for a severe one. -/
def Measure.breachClass : Measure → BreachClass
  | .warning | .publicWarning => .light
  | .fine | .noPayIncrease | .dismissal => .severe

/-- The decision on the breach: its class and the measure imposed, if any. -/
structure Decision where
  breach : BreachClass
  measure : Option Measure
  deriving Repr, DecidableEq

/-- Cantonal čl. 68 st. 1 tač. 2: "kao teža povreda radne dužnosti smatra se i: … samovoljno napuštanje radnog mjesta …".
Conditions: staff of the Ministry, civil servant or employee alike; left the workplace; arbitrarily. The other limb ('mjesta
obezbjeđenja određenih lica ili objekata') is outside the claim. The provision fixes the class and says nothing of the
measure. The day the act entered into force is not in the corpus; the legal orders differ, so no rule needs it. -/
def cantonalSevere : Norm Situation Decision :=
  { source :=
      { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law,
        act := "Zakon o unutrašnjim poslovima Hercegovačko-neretvanskog kantona",
        gazette := "Službene novine Hercegovačko-neretvanskog kantona 2/98, 4/01, 2/02, 3/02, 4/02, 1/03, 2/06, 5/08, 6/08, 5/22, 12/25",
        article := "čl. 68 st. 1 tač. 2" }
    scope := fun s => s.hnkMinistry = true ∧ s.leftWorkplace = true ∧ s.arbitrarily = true
    deontic := .duty fun _ d => d.breach = .severe }

/-- Federal čl. 53 st. 2 tač. 2: "Lahke povrede službene dužnosti su: … napuštanje posla u toku radnog vremena bez odobrenja,
ili iz neopravdanih razloga", with čl. 54 st. 1 tač. 1: "za lahke povrede službene dužnosti izriču se disciplinske mjere:
opomena, javna opomena". Conditions: a body of čl. 1, an employee, leaving work during working hours, without permission or
for unjustified reasons. Published on 8 August 2005, in force on the eighth day (čl. 81). -/
def federalLight : Norm Situation Decision :=
  { source :=
      { jurisdiction := .fbih, rank := .law,
        act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 49/05, 103/21",
        article := "čl. 53 st. 2 tač. 2, čl. 54 st. 1 tač. 1" }
    enacted := 20050816
    scope := fun s => s.administrativeBody = true ∧ s.employee = true ∧ s.leftWorkplace = true ∧
      s.duringWorkingHours = true ∧ (s.permission = false ∨ s.unjustifiedReasons = true)
    deontic := .duty fun _ d => d.breach = .light ∧ ∀ m, d.measure = some m → m.breachClass = .light }

/-- The witness: an employee of the Ministry who leaves the workplace during working hours on their own will, without
permission and without a good reason. -/
def witness : Situation :=
  { hnkMinistry := true, administrativeBody := true, employee := true, leftWorkplace := true, arbitrarily := true,
    duringWorkingHours := true, permission := false, unjustifiedReasons := true }

/-- The limit of the conflict: a member of staff who is not an employee (a police officer, a civil servant) is outside the
federal norm. -/
theorem others_outside {s : Situation} (h : s.employee = false) : ¬ federalLight.applies s := by
  intro ⟨hs, _⟩
  have := hs.2.1
  rw [h] at this
  cases this

/-- An employee of the Ministry leaves the workplace during working hours, on their own will and without permission. Cantonal
čl. 68 st. 1 tač. 2 covers it (the Ministry's staff, 'samovoljno') and makes it a severe breach. Federal čl. 53 st. 2 tač. 2
covers it (an employee of a cantonal administrative body, no permission) and makes it a light one, with a warning at most.
No decision puts the breach in both classes. Different legal orders, and neither norm yields: genuine. -/
theorem conflict : GenuineConflict cantonalSevere federalLight :=
  ⟨witness,
    ⟨⟨⟨rfl, rfl, rfl⟩, by intro e he; cases he⟩,
      ⟨⟨rfl, rfl, rfl, rfl, Or.inl rfl⟩, by intro e he; cases he⟩, by
        intro d ⟨hsev, hlight, _⟩
        rw [hsev] at hlight
        cases hlight⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih1161CrossCheck
