import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1165, cross-check (MH-1236)

Second formalization, written without reading `BihLaw.Findings.Bih1165` or the finding's explanation
(`docs/method/cross-check.md`), from the claim and the texts in
`corpus/canton-srednjobosanski/zakon-o-unutarnjim-poslovima/` (3/97 with the amendments to 4/05 applied) and
`corpus/fbih/zakon-o-namjestenicima-u-organima-drzavne-sluzbe-u-federaciji-bosne-i-hercegovine/` (49/05, 103/21).

**Why both laws govern the employee.** Canton čl. 1 regulates the "radni odnosi, disciplinska odgovornost i stručno
osposobljavanje i usavršavanje djelatnika Ministarstva", every employee. Federal čl. 1 regulates the status of employees
(namještenici) in the administrative bodies "Federacije …, kantona, grada i općina"; čl. 79 told the cantons to repeal
their laws on it. A police official is not a namještenik (čl. 3, 6) and has a law of their own (12/06).

**Readings.**

* Same act: canton "samovoljno napuštanje radnog mjesta" is leaving the workplace of one's own will, without approval or
  other legal ground; the federal "napuštanje posla u toku radnog vremena bez odobrenja, ili iz neopravdanih razloga" is
  met by the lack of approval alone. The canton's class (outside working hours there is no workplace to leave) is inside
  the federal one. Whether the reasons were unjustified is not needed: `collide_of` holds either way.
* Same question: how grave the breach is. The canton counts it "kao teža povreda radne dužnosti", the federal law lists it
  among the "lahke povrede službene dužnosti" (čl. 53 st. 2) and allows for these only a warning or a public warning
  (čl. 54 st. 1 tač. 1). Čl. 53 st. 1 knows two degrees and the lists are separate, so one breach has one degree.
* Čl. 52 holds the employee liable also for breaches set "ovim ili drugim zakonom". It lets another law add breaches; it
  does not say that a breach this law itself calls light may be made severe, and čl. 53 st. 3 defines the severe ones
  as those of the Zakon o državnoj službi. It is therefore not read as a clause by which čl. 53 yields.
* Čl. 53 st. 3: leaving that is at the same time a breach of the Zakon o državnoj službi čl. 55 (a criminal offence, great
  damage, …) is severe under the federal law too: an exception here. That list also has the general "kršenje pravila
  radne discipline"; the bare leaving, named among the light breaches, is not read into it.
* Police officials: their law 12/06 (čl. 107, 137) replaced canton čl. 69 for them; kept as an exception.

**Priority.** Two legal orders: `unsettled_of_order_ne`. Canton čl. 55 applies the laws on the labour relations of the
canton's administration to the Ministry's employees "ako zakonom nije drugačije propisano"; it makes those general laws
subsidiary to a special provision such as this one, and does not make this article yield. The federal law has a clause of
that kind only for other bodies (čl. 73: "ako posebnim zakonom nije drugačije određeno"; legislative, executive, judicial
bodies and prisons), not for the administrative bodies of čl. 1. `enacted` of the federal law is left unset (the day of
publication of 49/05 is not in the corpus); between two legal orders no date matters.
-/

namespace BihLaw.Findings.Bih1165CrossCheck

open BihLaw

def sbkSrc (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law,
    act := "Zakon o unutarnjim poslovima Kantona Središnja Bosna",
    gazette := "Službene novine Kantona Središnja Bosna 3/97, 8/02, 10/02, 17/02, 2/03, 4/05", article }

def fbihSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/05, 103/21", article }

/-- An employee's leaving of the workplace, established in a disciplinary procedure. -/
structure Situation where
  /-- employed in the SBK Ministry of Internal Affairs, a cantonal administrative body -/
  sbkMinistry : Bool
  /-- a namještenik (federal čl. 3, 6) -/
  namjestenik : Bool
  /-- a police official (Zakon o policijskim službenicima 12/06) -/
  policeOfficial : Bool
  /-- the employee left the workplace during working hours -/
  leftDuringHours : Bool
  /-- with approval -/
  approved : Bool
  /-- of the employee's own will, without another legal ground for leaving ("samovoljno") -/
  ownWill : Bool
  /-- federal, second alternative: "iz neopravdanih razloga" -/
  unjustifiedReasons : Bool
  /-- the act is also a breach set for civil servants by the Zakon o državnoj službi čl. 55 -/
  civilServiceBreach : Bool
  deriving Repr, DecidableEq

inductive Degree where
  | light | severe
  deriving Repr, DecidableEq

inductive Sanction where
  | warning | publicWarning
  /-- federal čl. 54 st. 1 tač. 2 -/
  | fine | noPayRise | dismissal
  deriving Repr, DecidableEq

/-- The disciplinary decision: the degree given to the breach and the sanction, if any. -/
structure Conduct where
  degree : Degree
  sanction : Option Sanction
  deriving Repr, DecidableEq

/-- Canton čl. 69 st. 1 tač. 2: "Pored težih povreda radne dužnosti utvrđenih zakonom, kao teža povreda radne dužnosti
smatra se i: … 2. samovoljno napuštanje radnog mjesta …". Any employee of the Ministry but a police official. -/
def cantonSevere : Norm Situation Conduct :=
  { source := sbkSrc "čl. 69 st. 1 tač. 2",
    enacted := 19970314,
    scope := fun s => s.sbkMinistry = true ∧ s.leftDuringHours = true ∧ s.approved = false ∧ s.ownWill = true,
    exceptions :=
      [{ source := { jurisdiction := .canton "Srednjobosanski", rank := .law,
                     act := "Zakon o policijskim službenicima Kantona Središnja Bosna",
                     gazette := "Službene novine Kantona Središnja Bosna 12/06, 1/08, 12/09, 9/18, 7/24", article := "čl. 107; čl. 137 st. 1" },
         holds := fun s => s.policeOfficial = true }],
    deontic := .duty fun _ c => c.degree = .severe }

/-- Federal čl. 53 st. 2: "Lahke povrede službene dužnosti su: … 2) napuštanje posla u toku radnog vremena bez odobrenja,
ili iz neopravdanih razloga"; čl. 54 st. 1 tač. 1: "za lahke povrede službene dužnosti izriču se disciplinske mjere: -
opomena, - javna opomena". Exception: čl. 53 st. 3. -/
def federalLight : Norm Situation Conduct :=
  { source := fbihSrc "čl. 1; čl. 53 st. 2 tač. 2; čl. 54 st. 1 tač. 1",
    scope := fun s => s.sbkMinistry = true ∧ s.namjestenik = true ∧ s.leftDuringHours = true ∧
      (s.approved = false ∨ s.unjustifiedReasons = true),
    exceptions := [{ source := fbihSrc "čl. 53 st. 3", holds := fun s => s.civilServiceBreach = true }],
    deontic := .duty fun _ c => c.degree = .light ∧
      (c.sanction = none ∨ c.sanction = some .warning ∨ c.sanction = some .publicWarning) }

/-- An archive clerk of the Ministry, a namještenik, goes home in the middle of the working day without asking. -/
def witness : Situation :=
  { sbkMinistry := true, namjestenik := true, policeOfficial := false, leftDuringHours := true, approved := false,
    ownWill := true, unjustifiedReasons := true, civilServiceBreach := false }

/-- The two collide wherever both govern: a breach is not both severe and light. -/
theorem collide_of (s : Situation) (ha : cantonSevere.applies s) (hb : federalLight.applies s) :
    Collide cantonSevere federalLight s := by
  refine ⟨ha, hb, ?_⟩
  intro c ⟨h1, h2, _⟩
  have h : Degree.severe = Degree.light := h1.symm.trans h2
  cases h

theorem canton_applies : cantonSevere.applies witness := by
  refine ⟨⟨rfl, rfl, rfl, rfl⟩, ?_⟩
  intro e he
  simp [cantonSevere] at he
  subst he
  intro h
  cases h

theorem federal_applies : federalLight.applies witness := by
  refine ⟨⟨rfl, rfl, rfl, Or.inl rfl⟩, ?_⟩
  intro e he
  simp [federalLight] at he
  subst he
  intro h
  cases h

theorem unsettled : ¬ Settled cantonSevere federalLight ∧ ¬ Settled federalLight cantonSevere :=
  unsettled_of_order_ne (fun h => by cases h) (fun h => h) (fun h => h)

/-- The clerk who goes home without asking: canton čl. 69 tač. 2 makes it a severe breach, federal čl. 53 st. 2 tač. 2 a
light one that carries only a warning or a public warning. No decision gives it both degrees. -/
theorem conflict : GenuineConflict cantonSevere federalLight :=
  ⟨witness, collide_of witness canton_applies federal_applies, unsettled⟩

/-! ## Control -/

/-- Where the leaving is also a breach of the Zakon o državnoj službi, the federal law calls it severe too. -/
theorem no_collision_civil_service_breach (s : Situation) (h : s.civilServiceBreach = true) :
    ¬ Collide cantonSevere federalLight s :=
  not_collide_of_defeated_right ⟨_, List.Mem.head _, h⟩

end BihLaw.Findings.Bih1165CrossCheck
