import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3227: own construction work worth up to 10.000 KM a year: a supply for consideration (Zakon o PDV čl. 9 st. 1 tač. 3) vs only above 10.000 KM (Pravilnik o primjeni Zakona o PDV čl. 19a)

Bosnia and Herzegovina: Zakon o porezu na dodatu vrijednost (Službeni glasnik BiH 9/05 to 20/25; the Parliamentary
Assembly's unofficial consolidation) and Pravilnik o primjeni Zakona o porezu na dodatu vrijednost (Službeni glasnik
BiH 93/05 with thirteen amending rulebooks to 45/26, applied by the project), adopted under čl. 70 of the law.
Formalized in MH-2212.

The texts.
* Law čl. 9 st. 1 tač. 3: 'Prometom usluga uz naknadu smatra se i: … pružanje usluga koje poreski obveznik vrši u svrhe
  njegovog poslovanja, kada PDV na takvu uslugu, da je pruža drugi poreski obveznik, ne bi bilo moguće u potpunosti
  odbiti.' No value is named. Čl. 24 tač. 10 exempts supplies persons with exempt activities under tač. 2 (health) and 9
  (culture) make only for their own needs.
* Rulebook čl. 19a (35/08 čl. 5): 'Član 9. stav (1) tačka 3. Zakona primjenjuje se na građevinske radove i bilo koje vrste
  renoviranja ili adaptacije nepokretne imovine čija vrijednost po nepokretnoj imovini prelazi 10.000 KM u jednoj
  kalendarskoj godini, a koje sam porezni obveznik ili njegovi uposleni izvode na nepokretnoj imovini čiji je vlasnik
  porezni obveznik ili koju on iznajmljuje.'

Readings.
* Čl. 19a has no 'samo'. It is read *a contrario* for building work only: smaller works are outside tač. 3. Otherwise the
  threshold would do nothing, since the law covers works of every value already. `no_collision_if_only_example` proves
  that nothing collides if čl. 19a only names a case. What it means for services other than building is left open and not
  used.
* The law's own 10.000 KM (čl. 6 st. 3) defines the 'izgradnja zgrada' of čl. 6 st. 2, a supply of goods (sale or letting
  of buildings built); it does not limit čl. 9.
* The conduct is whether the work is accounted for as a supply. Its base (čl. 20 st. 7 or 8) is BIH-3213's question.
* The witness is a bank, not a clinic: a clinic's work for its own needs is exempt under čl. 24 tač. 10.
-/

namespace BihLaw.Findings.Bih3227

/-- Services a taxable person performs with its own staff in one calendar year. -/
structure OwnWork where
  /-- For the purposes of its business. -/
  forBusiness : Bool
  /-- VAT on the same service from another taxable person would be fully deductible. -/
  fullyDeductible : Bool
  /-- Building work, renovation or adaptation of real property. -/
  construction : Bool
  /-- On property the taxable person owns or rents. -/
  ownOrRented : Bool
  /-- Value of the works on that property in the calendar year, in KM. -/
  yearlyValue : Nat
  /-- The person's activities are exempt under čl. 24 tač. 2 or 9 and the supply is only for its own needs, without
  disturbing competition (čl. 24 tač. 10). -/
  exemptOwnNeeds : Bool

/-- Whether the work is accounted for as a supply of services for consideration. -/
inductive Treatment where
  | supply
  | noSupply
  deriving DecidableEq, Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 93/05, 21/06, 60/06, 6/07, 100/07, 35/08, 65/10, 85/17, 44/20, 47/22, 87/22, 62/23, 25/25, 45/26",
    article }

/-- Law čl. 24 tač. 10. -/
def ownNeeds : Exception OwnWork :=
  { source := lawSrc "čl. 24 tač. 10", holds := fun s => s.exemptOwnNeeds = true }

/-- Law čl. 9 st. 1 tač. 3. Conditions: a service for the purposes of the business, VAT on which would not be fully
deductible if another taxable person supplied it. -/
def ownServiceTaxed : Norm OwnWork Treatment :=
  { source := lawSrc "čl. 9 st. 1 tač. 3"
    scope := fun s => s.forBusiness = true ∧ s.fullyDeductible = false
    exceptions := [ownNeeds]
    deontic := .duty fun _ t => t = .supply }

/-- Rulebook čl. 19a, a contrario: building work by the taxable person or its staff on property it owns or rents, worth
no more than 10.000 KM per property in a calendar year, need not be accounted for under čl. 9 st. 1 tač. 3. -/
def smallWorksFree : Norm OwnWork Treatment :=
  { source := rulebookSrc "čl. 19a"
    scope := fun s => s.construction = true ∧ s.ownOrRented = true ∧ s.yearlyValue ≤ 10000
    deontic := .permission fun _ t => t = .noSupply }

/-- A bank's own staff renovate two rooms of its branch, worth 8.000 KM in the year. -/
def witness : OwnWork :=
  { forBusiness := true, fullyDeductible := false, construction := true, ownOrRented := true, yearlyValue := 8000,
    exemptOwnNeeds := false }

theorem ownServiceTaxed_applies {s : OwnWork} (h : ownServiceTaxed.scope s) (he : s.exemptOwnNeeds = false) :
    ownServiceTaxed.applies s := by
  refine ⟨h, ?_⟩
  intro e hm
  simp only [ownServiceTaxed, List.mem_singleton] at hm
  subst hm
  show ¬ s.exemptOwnNeeds = true
  rw [he]
  exact Bool.noConfusion

theorem collide : Collide ownServiceTaxed smallWorksFree witness :=
  ⟨ownServiceTaxed_applies ⟨rfl, rfl⟩ rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩,
    .noSupply, rfl, fun h => Treatment.noConfusion h⟩

/-- The witness in words: a bank registered for VAT, whose loans are exempt and which so deducts only a part of its input
VAT, has its own maintenance staff renovate two rooms of a branch it owns, worth 8.000 KM, the only works there that
year. Had a builder done it, the VAT would not be fully deductible, so by the law the work is a supply of services for
consideration, whatever its value. By the rulebook that rule reaches building work above 10.000 KM, so the bank need
account for nothing. A bylaw against its law, neither yielding: no reconciling rule decides. -/
theorem conflict : GenuineConflict ownServiceTaxed smallWorksFree :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Čl. 19a read as naming a case without excluding others: it then only repeats the law above 10.000 KM. -/
def largeWorksTaxed : Norm OwnWork Treatment :=
  { source := rulebookSrc "čl. 19a"
    scope := fun s => s.construction = true ∧ s.ownOrRented = true ∧ 10000 < s.yearlyValue
    deontic := .duty fun _ t => t = .supply }

theorem no_collision_if_only_example : ¬ GenuineConflict ownServiceTaxed largeWorksTaxed :=
  fun ⟨_, ⟨_, _, h⟩, _⟩ => h .supply ⟨rfl, rfl⟩

/-- Control: above 10.000 KM the law and the rulebook agree. -/
theorem no_collision_above {s : OwnWork} (h : 10000 < s.yearlyValue) : ¬ Collide ownServiceTaxed smallWorksFree s :=
  fun hc => Nat.not_lt.mpr hc.2.1.1.2.2 h

/-- Control: the own work of a clinic or a cultural institution exempt under čl. 24 tač. 10 does not collide. -/
theorem no_collision_exempt {s : OwnWork} (h : s.exemptOwnNeeds = true) : ¬ Collide ownServiceTaxed smallWorksFree s :=
  not_collide_of_defeated_left ⟨ownNeeds, List.mem_singleton.mpr rfl, h⟩

end BihLaw.Findings.Bih3227
