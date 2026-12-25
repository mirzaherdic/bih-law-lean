import BihLaw.Defeasible

/-!
# BIH-1906 (rejected): price of a diplomatic passport, 40 KM (state travel documents law čl. 28, price rulebook 86/14 čl. 2 tač. c) vs proof of paying the real cost of the form, not asked of the Ministry's employees (rulebook 95/14 čl. 6 tač. b)

Formalized in MH-1393. State Zakon o putnim ispravama BiH (Službeni glasnik BiH 4/97 to 60/13), Pravilnik o cijeni putnih isprava (86/14, in force 12. 11. 2014),
Pravilnik o izdavanju diplomatskih pasoša (95/14 with 28/18 and 36/20, in force 17. 12. 2014).

* Price rulebook čl. 2 tač. c: 'Diplomatski pasoš 40 KM'; čl. 3: the money is paid to a special account within the single treasury account. It was adopted by the Council of
  Ministers under čl. 28 st. 4 of the law ('Vijeće ministara Bosne i Hercegovine utvrđuje cijenu putnih isprava'), not, as the candidate said, by the Ministry of Civil
  Affairs, which st. 5 names (that clash is BIH-1725).
* Rulebook 95/14 čl. 6: 'Za izdavanje diplomatskog pasoša prilaže se sljedeće: … b) dokaz o izvršenoj uplati stvarnih troškova za obrazac diplomatskog pasoša na račun
  Ministarstva, izuzev za zaposlene u Ministarstvu'.

**Why it is rejected: both can be followed.** Čl. 6 is a list of what is enclosed with the application. Tač. b sets no price and gives no amount, and its exception
takes the employees out of the duty to enclose a proof. It does not say that nothing is due for their passports. The application is made by the head of the unit
or of the mission (čl. 5 st. 2 and 3), not by the employee, and the price rulebook does not say who bears the price: the Ministry can pay it for its staff, and
needs no proof of a payment to its own account. For the others, the price can be paid to the treasury and the cost of the form to the Ministry, with the proof
enclosed (`both_honoured`). Whether the Ministry has a legal basis for collecting the cost of the form next to the price is a question about its power, not two
duties that exclude each other.

**The reading not taken.** If tač. b meant that an employee's passport is free, it would collide with the price the law has the Council of Ministers set
(`conflict_if_free_for_employees`). A list of enclosures does not say so.
-/

namespace BihLaw.Findings.Bih1906

open BihLaw

/-- An application for a diplomatic passport. -/
structure Application where
  /-- for an employee of the Ministry of Foreign Affairs -/
  employee : Bool
  /-- the real cost of the form, in fening -/
  formCost : Nat
  deriving Repr

/-- What is paid, by whomever, and enclosed; amounts in fening. -/
structure Payment where
  /-- paid to the treasury account as the price -/
  price : Nat
  /-- paid to the Ministry's account for the form -/
  form : Nat
  /-- proof of the second payment enclosed -/
  proof : Bool
  deriving Repr

def travelLaw : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o putnim ispravama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 4/97, 1/99, 9/99, 27/00, 32/00, 19/01, 47/04, 53/07, 15/08, 33/08, 39/08, 60/13", article := "čl. 28 st. 4" }

def priceRulebook : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o cijeni putnih isprava",
    gazette := "Službeni glasnik BiH 86/14", article := "čl. 2 tač. c" }

def diplomaticRulebook : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o izdavanju diplomatskih pasoša",
    gazette := "Službeni glasnik BiH 95/14, 28/18, 36/20", article := "čl. 6 tač. b" }

/-- Price rulebook čl. 2 tač. c with čl. 3: 40 KM for every diplomatic passport. -/
def price : Norm Application Payment :=
  { source := priceRulebook
    enacted := 20141112
    scope := fun _ => True
    deontic := .duty fun _ c => c.price = 4000 }

/-- The law's rule behind it: the price is the one the Council of Ministers sets (čl. 28 st. 4), 40 KM. -/
def priceUnderLaw : Norm Application Payment :=
  { price with source := travelLaw, enacted := 19971231 }

/-- Rulebook 95/14 čl. 6 tač. b (quoted above), with its exception. -/
def proofOfFormCost : Norm Application Payment :=
  { source := diplomaticRulebook
    enacted := 20141217
    scope := fun _ => True
    exceptions := [{ source := diplomaticRulebook, holds := fun a => a.employee = true }]
    deontic := .duty fun a c => c.form = a.formCost ∧ c.proof = true }

/-- One conduct meets all the duties, whatever the form costs. -/
theorem both_honoured (a : Application) :
    ∃ c : Payment, c.price = 4000 ∧ c.form = a.formCost ∧ c.proof = true :=
  ⟨⟨4000, a.formCost, true⟩, rfl, rfl, rfl⟩

/-- **The rejection**, against the price rulebook and against the law. -/
theorem not_genuine : ¬ GenuineConflict price proofOfFormCost ∧ ¬ GenuineConflict priceUnderLaw proofOfFormCost :=
  ⟨fun ⟨a, hc, _⟩ => hc.2.2 ⟨4000, a.formCost, true⟩ ⟨rfl, rfl, rfl⟩,
    fun ⟨a, hc, _⟩ => hc.2.2 ⟨4000, a.formCost, true⟩ ⟨rfl, rfl, rfl⟩⟩

/-- For an employee, the case of the candidate, tač. b asks nothing at all. -/
theorem asks_nothing_of_employees (a : Application) (h : a.employee = true) : ¬ proofOfFormCost.applies a :=
  Norm.not_applies_of_defeated ⟨_, List.mem_singleton.2 rfl, h⟩

/-- The reading not taken: the passport of an employee is free. -/
def freeForEmployees : Norm Application Payment :=
  { source := diplomaticRulebook
    enacted := 20141217
    scope := fun a => a.employee = true
    deontic := .duty fun _ c => c.price = 0 }

theorem conflict_if_free_for_employees : GenuineConflict priceUnderLaw freeForEmployees := by
  refine ⟨⟨true, 3000⟩, ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl rfl, ?_⟩,
    unsettled_of_rank_ne (by simp [priceUnderLaw, freeForEmployees, travelLaw, diplomaticRulebook]) (fun h => h) (fun h => h)⟩
  intro c ⟨h1, h2⟩
  have h1' : c.price = 4000 := h1
  have h2' : c.price = 0 := h2
  omega

end BihLaw.Findings.Bih1906
