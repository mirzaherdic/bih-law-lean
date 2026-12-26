import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3214: a registered VAT taxpayer whose number was withdrawn and whose yearly turnover is between 50.000 and 100.000 KM: must apply for the number's return (Pravilnik o registraciji i upisu u Jedinstveni registar obveznika indirektnih poreza čl. 43 st. 4) vs a person below 100.000 KM is no taxable person (Zakon o porezu na dodatu vrijednost čl. 44 st. 1)

Rejected in MH-2215: čl. 44 st. 2 of the law takes a registered taxpayer out of st. 1, and the rulebook's duty reaches only
registered taxpayers.

Zakon o porezu na dodatu vrijednost (Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25; "ZPDV"):
* čl. 44 st. 1: 'Lice čiji ukupan promet … u prethodnoj godini ne prelazi ili nije vjerovatno da će preći iznos određen članom 57. stav 1.
  ovog zakona nije obveznik u smislu odredbi ovog zakona.' The amount is 100.000 KM (čl. 57 st. 1, as changed by 80/23).
* čl. 44 st. 2: 'Odredba stava 1. ovog člana ne odnosi se na obveznika koji je prethodno registriran, odnosno čiji je ukupan promet bio veći
  od iznosa određenog u članu 57. stav 1. ovog zakona.'
* čl. 62 st. 1: 'UIO, na zahtjev obveznika ili po službenoj dužnosti, može donijeti rješenje o brisanju obveznika iz jedinstvenog registra
  kada obveznik u prethodnoj kalendarskoj godini nije ostvario ukupan promet veći od iznosa …'.

Pravilnik o registraciji i upisu u Jedinstveni registar obveznika indirektnih poreza (Službeni glasnik BiH 51/12, 68/16; "rulebook"):
* čl. 2: '"obveznik indirektnih poreza" - lice registrovano po jednom ili više osnova registracije i upisano u Registar'.
* čl. 43 st. 3: 'U postupku prestanka registracije obveznika kod kojeg nije izvršena reviziona kontrola, Odsjek za podršku može oduzeti
  identifikacioni broj za obveznika koji je registriran po članu 57. stav (1) Zakona o PDV-u, a koji u prethodnoj kalendarskoj godini nije
  ostvario ukupan promet veći od 50.000,00 KM.'
* čl. 43 st. 4: 'Obveznik kojem je oduzet identifikacioni broj po osnovu PDV-a iz razloga navedenog u stavu (3) ovog člana, dužan je Odsjeku
  za podršku podnijeti zahtjev za vraćanje oduzetog identifikacionog broja, ukoliko ostvari oporezivi promet, u kalendarskoj godini, veći od
  50.000,00 KM, …'.
* čl. 43 st. 9: the procedure that ends the registration is finished later, by its own decision.

Readings.
* The number is withdrawn while the procedure to end the registration is still open (st. 3, 9), so its former holder is still registered.
* **'Odnosno' in čl. 44 st. 2 (`Reading`).** `either`: a person registered before, or one whose turnover was above the amount; each is
  outside st. 1. `both`: the second limb explains the first, so only a registered person whose turnover was once above the amount is
  outside. `either` is taken: čl. 62 st. 1 still calls the registered person below the amount 'obveznik' and has the registration end by
  a decision the UIO 'može' make, which would be pointless if such a person had already ceased to be one by čl. 44 st. 1. It is an
  inference from the law's words; `conflict_if_both_limbs` proves what the other reading gives.
-/

namespace BihLaw.Findings.Bih3214

open BihLaw

/-- How 'odnosno' in ZPDV čl. 44 st. 2 is read. -/
inductive Reading where
  | either
  | both
  deriving DecidableEq, Repr

/-- A trader. Turnovers in KM. -/
structure Trader where
  /-- registered and entered in the Register, no decision having ended it (rulebook čl. 2; ZPDV čl. 62) -/
  registered : Bool
  /-- the number was withdrawn on the ground of rulebook čl. 43 st. 3 -/
  numberWithdrawn : Bool
  /-- some earlier turnover was above the amount of ZPDV čl. 57 st. 1 (čl. 44 st. 2, second limb) -/
  onceAboveThreshold : Bool
  /-- turnover of the previous year -/
  previousYear : Nat
  /-- likely to pass the amount of ZPDV čl. 57 st. 1 -/
  likelyAbove : Bool
  /-- taxable turnover reached in the current calendar year -/
  currentYear : Nat
  deriving Repr

/-- ZPDV čl. 57 st. 1: 'prag od 100.000 KM'. -/
def threshold : Nat := 100000

def lawSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25", article }

/-- ZPDV čl. 44 st. 2 (quoted above): whom st. 1 does not concern. -/
def alreadyRegistered (r : Reading) : Exception Trader :=
  { source := lawSource "čl. 44 st. 2"
    holds := fun t => match r with
      | .either => t.registered = true ∨ t.onceAboveThreshold = true
      | .both => t.registered = true ∧ t.onceAboveThreshold = true }

/-- ZPDV čl. 44 st. 1 (quoted above): below the amount a person is no taxable person, and so may leave out any application for a number.

Conditions encoded: the previous year's turnover is not above the amount, or it is not likely to be passed ('ili', as printed).
Exception: st. 2. Conduct: whether the trader applies for the number. -/
def notTaxable (r : Reading) : Norm Trader Bool :=
  { source := lawSource "čl. 44 st. 1"
    scope := fun t => t.previousYear ≤ threshold ∨ t.likelyAbove = false
    exceptions := [alreadyRegistered r]
    deontic := .permission fun _ appliesForNumber => appliesForNumber = false }

/-- Rulebook čl. 43 st. 4 (quoted above), with čl. 2 and čl. 43 st. 3.

Conditions encoded: an 'obveznik' (registered and entered, čl. 2) whose number was withdrawn under st. 3 and whose taxable turnover in the
calendar year is above 50.000 KM. -/
def mustApply : Norm Trader Bool :=
  { source := { jurisdiction := .state, rank := .bylaw,
                act := "Pravilnik o registraciji i upisu u Jedinstveni registar obveznika indirektnih poreza",
                gazette := "Službeni glasnik BiH 51/12, 68/16", article := "čl. 43 st. 4" }
    scope := fun t => t.registered = true ∧ t.numberWithdrawn = true ∧ 50000 < t.currentYear
    deontic := .duty fun _ appliesForNumber => appliesForNumber = true }

/-- Whoever the rulebook's duty reaches is registered, and čl. 44 st. 2 takes a registered person out of st. 1: the two never govern one
person. -/
theorem no_conflict : ¬ GenuineConflict (notTaxable .either) mustApply := by
  intro ⟨t, h⟩
  exact not_genuine_of_defeated
    (Or.inl ⟨alreadyRegistered .either, List.mem_singleton.mpr rfl, Or.inl h.1.2.1.1.1⟩) h

/-- Control: once a decision has ended the registration (ZPDV čl. 62) the rulebook's duty no longer reaches the person, on either reading. -/
theorem no_collision_after_deregistration (r : Reading) (t : Trader) (h : t.registered = false) :
    ¬ Collide (notTaxable r) mustApply t := by
  intro hc
  have h' : t.registered = true := hc.2.1.1.1
  rw [h] at h'
  exact Bool.noConfusion h'

/-- Registered when the amount was 50.000 KM, never above 100.000 KM; number withdrawn after a year at 40.000 KM; now at 70.000 KM. -/
def smallTrader : Trader :=
  { registered := true, numberWithdrawn := true, onceAboveThreshold := false,
    previousYear := 40000, likelyAbove := false, currentYear := 70000 }

/-- Control, the reading not taken: if čl. 44 st. 2 needed both limbs, a registered trader never above 100.000 KM would fall under st. 1
and the rulebook's duty would collide with it. -/
theorem conflict_if_both_limbs : GenuineConflict (notTaxable .both) mustApply := by
  refine ⟨smallTrader, ⟨⟨Or.inl (by decide), ?_⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩,
    false, rfl, fun h => Bool.noConfusion h⟩, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩
  intro e he
  have he' : e = alreadyRegistered .both := List.mem_singleton.mp he
  subst he'
  intro h
  exact Bool.noConfusion (h.2 : false = true)

end BihLaw.Findings.Bih3214
