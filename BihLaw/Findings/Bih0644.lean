import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-0644: charge for the obligatory examination when animals are loaded into a vehicle, load of exactly 10 tonnes: 20 KM 'od 10 do 25 t' vs 16 KM 'od 5 do 10 t' (FBiH Pravilnik o visini i načinu raspodjele naknada za svjedodžbu o zdravstvenom stanju životinja, čl. 6 st. 1 tač. a points 1–2)

Pravilnik o visini i načinu raspodjele naknada za svjedodžbu o zdravstvenom stanju životinja (Službene novine
Federacije BiH 55/12, the original text; no amending act). A rulebook of the Federal Minister of Agriculture, Water
Management and Forestry, in force on the day after publication (čl. 17). Formalized in MH-720.

Čl. 6 st. 1: 'Utovar životinja u namjensko prevozno sredstvo podliježe obaveznom veterinarskom pregledu i kontroli za
koji se plaća naknada u visini: a) za kopitare, papkare, perad, kuniće, divljač i ptice i to: 1.. od 10 do 25 t
20 KM 2. od 5 do 10 t 16 KM 3. od 2,5 do 5 t 11 KM 4. do 2,5 t 8 KM b) za ribe, rakove, školjke, kornjače, puževe,
žabe, pčele, svilene bube, pijavice, kalifornijske gliste i laboratorijske životinje i to: …'.

Čl. 1 (the rulebook's subject): '… visina naknade za obavljeni veterinarski pregled i kontrolu životinja prilikom
utovara radi prijevoza u unutrašnjem prometu …'.

Modelling choices.
* Situation: one loading of animals: whether the animals are loaded into a vehicle intended for them ('utovar
  životinja u namjensko prevozno sredstvo'), whether the transport is in internal trade (čl. 1: 'prilikom utovara
  radi prijevoza u unutrašnjem prometu'; a condition of both points alike), which list of čl. 6 st. 1 the animals
  fall under (`Group`: tač. a or b), and the weight of the load in kilograms (the 't' of the points; the rulebook
  defines no weight, so the weight of the animals loaded). Kilograms, so the bands' ends are whole numbers
  (2,5 t = 2 500 kg, 10 t = 10 000 kg).
* Conduct: the charge for the examination, in fening (`Qty .fening`). Each point fixes one amount ('se plaća naknada
  u visini … 20 KM'); the owner of the animals pays it (čl. 13), to the veterinary organisation whose veterinarian
  examined the loading (čl. 8 st. 1, čl. 10). The rulebook has no surcharge or reduction for čl. 6; its amounts
  include VAT (čl. 9), for both points alike.
* Endpoints (the reading the finding rests on): 'od 10 do 25 t' includes 10 t and 25 t, 'od 5 do 10 t' includes 5 t
  and 10 t (the ordinary meaning of 'od' and 'do'). The points run downwards, so the higher band begins 'od 10'
  where the lower one ends 'do 10'. Read 'do 10 t' as stopping below 10 t where the other point begins 'od 10' (a
  continuous ladder, likely the intent), the overlap disappears (`no_conflict_on_exclusive_reading`). The text does
  not say so. The same holds at 5 and 2,5 t in tač. a and in tač. b; they are not part of this finding.
* Priority: one act and one article, so *lex posterior* does not order the points; no clause of the rulebook says
  which prevails; neither band contains the other (20 t is in point 1 only, 7 t in point 2 only).
-/

namespace BihLaw.Findings.Bih0644

open BihLaw.Patterns

/-- The lists of čl. 6 st. 1, by the animals loaded. -/
inductive Group where
  /-- tač. a: 'za kopitare, papkare, perad, kuniće, divljač i ptice' -/
  | solipedsClovenPoultryRabbitsGameBirds
  /-- tač. b: 'za ribe, rakove, školjke, kornjače, puževe, žabe, pčele, svilene bube, pijavice, kalifornijske gliste
  i laboratorijske životinje' -/
  | fishAndOthers
  deriving DecidableEq, Repr

/-- One loading of animals, for the charge of čl. 6 st. 1. -/
structure Loading where
  /-- 'utovar životinja u namjensko prevozno sredstvo' -/
  intoDedicatedVehicle : Bool
  /-- 'radi prijevoza u unutrašnjem prometu' (čl. 1) -/
  internalTransport : Bool
  group : Group
  /-- the weight of the animals loaded, in kilograms -/
  weightKg : Nat
  deriving Repr

/-- Conduct: the charge for the examination, in fening. -/
abbrev Charge := Qty .fening

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o visini i načinu raspodjele naknada za svjedodžbu o zdravstvenom stanju životinja",
    gazette := "Službene novine Federacije BiH 55/12", article }

/-- The conditions of čl. 6 st. 1's lead-in (with čl. 1) and of tač. a, common to its points. -/
def listA (l : Loading) : Prop :=
  l.intoDedicatedVehicle = true ∧ l.internalTransport = true ∧ l.group = .solipedsClovenPoultryRabbitsGameBirds

/-- Čl. 6 st. 1 tač. a point 1: "Utovar životinja u namjensko prevozno sredstvo podliježe obaveznom veterinarskom
pregledu i kontroli za koji se plaća naknada u visini: a) za kopitare, papkare, perad, kuniće, divljač i ptice i
to: 1.. od 10 do 25 t 20 KM"

Conditions encoded: animals of tač. a loaded into a dedicated vehicle for transport in internal trade, a load from
10 000 to 25 000 kg, both included. Compliant: 20 KM. -/
def point1 : Norm Loading Charge :=
  { source := src "čl. 6 st. 1 tač. a"
    scope := fun l => listA l ∧ 10000 ≤ l.weightKg ∧ l.weightKg ≤ 25000
    deontic := .duty fun _ x => x = km 20 }

/-- Čl. 6 st. 1 tač. a point 2: "2. od 5 do 10 t 16 KM"

Conditions encoded: the lead-in's and tač. a's, a load from 5 000 to 10 000 kg, both included. Compliant: 16 KM. -/
def point2 : Norm Loading Charge :=
  { source := src "čl. 6 st. 1 tač. a"
    scope := fun l => listA l ∧ 5000 ≤ l.weightKg ∧ l.weightKg ≤ 10000
    deontic := .duty fun _ x => x = km 16 }

/-- Witness: cattle weighing exactly 10 tonnes loaded into a livestock vehicle for transport within the country. -/
def witness : Loading :=
  { intoDedicatedVehicle := true, internalTransport := true, group := .solipedsClovenPoultryRabbitsGameBirds,
    weightKg := 10000 }

theorem collide : Collide point1 point2 witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, rfl⟩, by decide⟩,
    Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, rfl⟩, by decide⟩,
    fun x ⟨(h1 : x = km 20), (h2 : x = km 16)⟩ => absurd (h1.symm.trans h2) (by decide)⟩

/-- The witness in words: cattle (papkari) weighing exactly 10 tonnes are loaded into a livestock vehicle for
transport within the country, and a veterinarian examines the loading. The load is 'od 10 do 25 t', so point 1 of
tač. a fixes 20 KM; it is 'od 5 do 10 t', so point 2 fixes 16 KM. One examination carries one charge, and no amount
is both. One article, neither band narrower than the other (20 t falls under point 1 only, 7 t under point 2 only),
no clause on priority: the collision is genuine. -/
theorem conflict : GenuineConflict point1 point2 :=
  genuine_of_one_act collide rfl
    (t₁ := { witness with weightKg := 20000 }) (t₂ := { witness with weightKg := 7000 })
    ⟨⟨rfl, rfl, rfl⟩, by decide⟩ (fun h => absurd h.2.2 (by decide))
    ⟨⟨rfl, rfl, rfl⟩, by decide⟩ (fun h => absurd h.2.1 (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The overlap is that one weight: above 10 t only point 1 governs, below it only point 2. -/
theorem overlap_only_at_10t (l : Loading) (h1 : point1.scope l) (h2 : point2.scope l) : l.weightKg = 10000 := by
  have a := h1.2.1
  have b := h2.2.2
  omega

/-- Control: on the exclusive reading of 'do 10 t' in point 2 (below 10 000 kg) the two points never meet. -/
def point2Exclusive : Norm Loading Charge :=
  { point2 with scope := fun l => listA l ∧ 5000 ≤ l.weightKg ∧ l.weightKg < 10000 }

theorem no_conflict_on_exclusive_reading : ¬ GenuineConflict point1 point2Exclusive :=
  not_genuine_of_no_collide fun _ ⟨h1, h2, _⟩ => by
    have a := h1.1.2.1
    have b := h2.1.2.2
    omega

end BihLaw.Findings.Bih0644
