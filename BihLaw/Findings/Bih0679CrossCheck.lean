import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0679, cross-check (MH-1108)

Second formalization, written without reading `BihLaw.Findings.Bih0679` or the finding's explanation
(docs/method/cross-check.md). Written from the claim and the two acts in `corpus/`.

**The texts.**

* Закон о здравственој заштити Тузланског кантона (Službene novine Tuzlanskog kantona 12/25, 2/26), čl. 106 st. 1:
  "Факултет здравственог усмјерења може, у складу са овим законом, основати унутрашње организацијске цјелине у којима
  се обавља здравствена дјелатност за потребе факултетске наставе."; st. 2: "Испуњеност услова за обављање
  здравствене дјелатности из става (1) овог члана утврђује Министарство." The Ministry is the canton's: the act names
  the federal one apart ("Федералном министарству здравства", čl. 163 st. 1). čl. 1: the act governs health care "на
  подручју Тузланског кантона".
* Zakon o zdravstvenoj zaštiti (Službene novine Federacije BiH 46/10, 75/13), čl. 112 st. 1, the same words; st. 2:
  "Ispunjenost uslova za obavljanje zdravstvene djelatnosti iz stava 1. ovog člana utvrđuje Federalno ministarstvo."
  čl. 1: the act governs health care "na teritoriji Federacije Bosne i Hercegovine", so also in the canton.

**The collision.** A faculty of health studies in Tuzlanski kanton founds an internal unit that provides health care
for its teaching. The same finding, that the unit meets the conditions, is given to the cantonal Ministry by the one
act and to the Federal Ministry by the other. Each says who 'утврђује / utvrđuje' it: it names the one competent body
for the one finding. The conditions themselves are the same in both (the federal minister's rulebook, čl. 106 st. 3
and čl. 112 st. 3), so these are not two findings on two sets of conditions that could stand side by side.

**Why nothing settles it.** The norms are of two legal orders, so neither *lex posterior* nor *lex specialis* (the
canton's narrower territory) orders them, and neither act yields: čl. 220 of the cantonal act leaves bodies to other
regulations only where it says "надлежни орган", and does not list čl. 106; čl. 112 of the federal act has no
reservation for cantonal regulations, unlike its čl. 53 st. 7 and čl. 113 st. 4. No priority of federal law over
cantonal law is encoded; it would name the norm to apply, not remove the collision.
-/

namespace BihLaw.Findings.Bih0679CrossCheck

open BihLaw

/-- Who makes the finding that the conditions are met. -/
inductive Organ where
  /-- "Министарство": the health ministry of Tuzlanski kanton -/
  | kantonalnoMinistarstvo
  /-- "Federalno ministarstvo (zdravstva)" -/
  | federalnoMinistarstvo
  | drugi
  deriving DecidableEq, Repr

/-- Where the unit is. -/
inductive Podrucje where
  | tuzlanskiKanton
  | drugdjeUFederaciji
  | izvanFederacije
  deriving DecidableEq, Repr

/-- An organisational unit whose fitness to provide health care is to be found. -/
structure Situation where
  podrucje : Podrucje
  /-- founded by a "факултет здравственог усмјерења" -/
  osnivacFakultet : Bool
  /-- an internal organisational unit of the faculty, not a health institution of its own -/
  unutrasnjaCjelina : Bool
  /-- it provides health care "за потребе факултетске наставе" -/
  zaPotrebeNastave : Bool
  deriving DecidableEq, Repr

/-- st. 1 of both articles: a unit of a faculty of health studies providing health care for teaching. -/
def jedinicaIzStava1 (s : Situation) : Prop :=
  s.osnivacFakultet = true ∧ s.unutrasnjaCjelina = true ∧ s.zaPotrebeNastave = true

/-- TK čl. 106 st. 2 with st. 1 and čl. 1: in Tuzlanski kanton, the cantonal Ministry makes the finding. -/
def kantonalni : Duty Situation Organ :=
  fixes
    { jurisdiction := .canton "Tuzlanski", rank := .law
      act := "Закон о здравственој заштити Тузланског кантона"
      gazette := "Službene novine Tuzlanskog kantona 12/25, 2/26", article := "čl. 106 st. 2" }
    (fun s => s.podrucje = .tuzlanskiKanton ∧ jedinicaIzStava1 s) .kantonalnoMinistarstvo

/-- FBiH čl. 112 st. 2 with st. 1 and čl. 1: in the Federation, the Federal Ministry makes the finding. -/
def federalni : Duty Situation Organ :=
  fixes
    { jurisdiction := .fbih, rank := .law
      act := "Zakon o zdravstvenoj zaštiti"
      gazette := "Službene novine Federacije BiH 46/10, 75/13", article := "čl. 112 st. 2" }
    (fun s => s.podrucje ≠ .izvanFederacije ∧ jedinicaIzStava1 s) .federalnoMinistarstvo

def a : Norm Situation Organ := { kantonalni.toNorm with enacted := 20250821 }
def b : Norm Situation Organ := { federalni.toNorm with enacted := 20100810 }

/-- A clinic a faculty of health studies in Tuzlanski kanton founds as its internal unit, for its teaching. -/
def witness : Situation :=
  { podrucje := .tuzlanskiKanton, osnivacFakultet := true, unutrasnjaCjelina := true, zaPotrebeNastave := true }

theorem collide : Collide a b witness :=
  ⟨⟨⟨rfl, rfl, rfl, rfl⟩, fun _ he => by cases he⟩,
    ⟨⟨by decide, rfl, rfl, rfl⟩, fun _ he => by cases he⟩,
    fun _ h => by
      have h1 := h.1
      have h2 := h.2
      exact absurd (Eq.trans (Eq.symm h1) h2) (by decide)⟩

/-- A clinic a faculty in Tuzlanski kanton founds for its teaching: the canton's law has the cantonal Ministry find
that it meets the conditions, the Federation's law the Federal Ministry. The finding cannot be made by the one
competent body of both; two legal orders, no clause giving way: genuine. -/
theorem conflict : GenuineConflict a b :=
  ⟨witness, collide, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0679CrossCheck
