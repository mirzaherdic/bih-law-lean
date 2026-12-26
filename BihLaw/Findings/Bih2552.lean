import BihLaw.Defeasible

/-!
# BIH-2552 (rejected): the tax office for an employee of a Brčko employer, by residence (čl. 9 st. 4) or Orašje (čl. 9 st. 5)

FBiH rulebook on applications for entry in the unified system of contributions (73/09 to 86/26; paragraphs by position). Formalized in MH-1897.

* Čl. 9 st. 3: 'Obveznici uplate doprinosa sa sjedištem na teritoriji Republike Srpske, Brčko Distrikta i … čije sjedište je izvan teritorije
  Bosne i Hercegovine, a poslovnice imaju na teritoriji Federacije, za zaposlenike sa prebivalištem u Federaciji kao i za zaposlenike koji imaju
  prebivalište izvan teritorije Federacije podnose prijavu prema sjedištu te poslovne jedinice u Federaciji.'
* Čl. 9 st. 4 (25/17): 'Obveznici uplate doprinosa sa sjedištem na teritoriji Republike Srpske i Brčko Distrikta za zaposlenike koji imaju
  prebivalište u Federaciji podnose prijavu prema prebivalištu zaposlenika.'
* Čl. 9 st. 5 (1/13): 'Obveznik uplate doprinosa sa sjedištem na teritoriji Brčko Distrikta za zaposlenike koji su se opredjelili za uplatu
  doprinosa i korištenje prava kod Federalnog zavoda za penzijsko i invalidsko osiguranje, prijavu iz stava 1. ovog člana, podnosi Poreznoj
  ispostavi Orašje.'

**Who 'chose' the federal institute.** St. 5 takes its words from the law it implements.
* Zakon o Jedinstvenom sistemu registracije, kontrole i naplate doprinosa čl. 3 tač. 5: 'osigurana lica sa područja Brčko Distrikta … koji su
  se opredijelili za uplatu doprinosa i korištenje prava kod Federalnog zavoda za penzijsko i invalidsko osiguranje'.
* Zakon o penzijskom i invalidskom osiguranju čl. 11 tač. d: 'lice zaposleno u Brčko Distriktu ili institucijama BiH sa prebivalištem u Brčko
  Distriktu, ako je prijavljeno u Jedinstveni sistem'. Only for them does the insurance depend on an application. Residents of the Federation
  (tač. b) and persons who work in a company in the Federation (tač. a) are insured with no choice.

So st. 5 is about employees who live and work in the District, st. 4 about residents of the Federation, st. 3 about the employees of the unit in
the Federation ('te poslovne jedinice'). No employee falls under st. 5 and one of the others (`not_genuine`, `not_genuine_unit`).

The control `genuine_if_anyone_chooses` takes the words of st. 5 alone. On that reading st. 4 would have no use for District employers: whoever
is registered in the federal system would have 'chosen' it.
-/

namespace BihLaw.Findings.Bih2552

open BihLaw

inductive Seat where
  | rs | brcko | abroad
  deriving DecidableEq

inductive Residence where
  | federation | district | elsewhere
  deriving DecidableEq

/-- A tax office: Orašje, or another one by number. -/
inductive Office where
  | orasje
  | other (n : Nat)
  deriving DecidableEq

/-- The application for one employee of an employer seated outside the Federation. -/
structure Filing where
  seat : Seat
  residence : Residence
  /-- the employee works in the employer's business unit in the Federation -/
  inUnit : Bool
  /-- the employee is registered in the federal system for contributions to the federal pension institute -/
  chose : Bool
  /-- the office of the employee's residence -/
  homeOffice : Office
  /-- the office of the unit's seat -/
  unitOffice : Office

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o podnošenju prijava za upis i promjene upisa u Jedinstveni sistem registracije, kontrole i naplate doprinosa",
    gazette := "Službene novine Federacije BiH 73/09, 38/10, 77/10, 9/11, 1/13, 83/14, 1/15, 48/16, 25/17, 53/19, 93/19, 105/21, 20/22, 77/23, 86/26",
    article }

/-- Čl. 9 st. 3 (quoted above). Conditions encoded: an employer of the three kinds, an employee of its unit in the Federation, any residence. -/
def byUnit : Norm Filing Office :=
  { source := src "čl. 9 st. 3", scope := fun s => s.inUnit = true, deontic := .duty fun s c => c = s.unitOffice }

/-- Čl. 9 st. 4 (quoted above). Conditions encoded: seat in Republika Srpska or the District, employee resident in the Federation. -/
def byResidence : Norm Filing Office :=
  { source := src "čl. 9 st. 4",
    scope := fun s => (s.seat = .rs ∨ s.seat = .brcko) ∧ s.residence = .federation,
    deontic := .duty fun s c => c = s.homeOffice }

/-- Čl. 9 st. 5 (quoted above), with the choice as the two laws give it. Conditions encoded: seat in the District; an employee who chose the
federal institute, lives in the District and works there, not in a unit in the Federation. -/
def orasje : Norm Filing Office :=
  { source := src "čl. 9 st. 5",
    scope := fun s => s.seat = .brcko ∧ s.chose = true ∧ s.residence = .district ∧ s.inUnit = false,
    deontic := .duty fun _ c => c = .orasje }

/-- St. 4 and 5 never govern the same employee. -/
theorem not_genuine : ¬ GenuineConflict byResidence orasje := by
  rintro ⟨s, ⟨ha, hb, _⟩, _⟩
  have h1 : s.residence = .federation := ha.1.2
  have h2 : s.residence = .district := hb.1.2.2.1
  rw [h1] at h2
  cases h2

/-- Nor do st. 3 and 5. -/
theorem not_genuine_unit : ¬ GenuineConflict byUnit orasje := by
  rintro ⟨s, ⟨ha, hb, _⟩, _⟩
  have h1 : s.inUnit = true := ha.1
  have h2 : s.inUnit = false := hb.1.2.2.2
  rw [h1] at h2
  cases h2

/-- The reading not taken: st. 5 for every employee who 'chose', wherever they live and work. -/
def orasjeLiteral : Norm Filing Office :=
  { orasje with scope := fun s => s.seat = .brcko ∧ s.chose = true }

/-- A firm seated in Brčko, an employee who lives in Tuzla. -/
def tuzla : Filing :=
  { seat := .brcko, residence := .federation, inUnit := false, chose := true, homeOffice := .other 1, unitOffice := .other 2 }

/-- Control: on the literal reading the pair would be genuine. -/
theorem genuine_if_anyone_chooses : GenuineConflict byResidence orasjeLiteral := by
  refine ⟨tuzla, ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inr rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ?_⟩, ?_⟩
  · intro c h
    have h1 : c = Office.other 1 := h.1
    have h2 : c = Office.orasje := h.2
    rw [h1] at h2
    cases h2
  · exact unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { tuzla with chose := false }) ⟨Or.inr rfl, rfl⟩ (fun h => Bool.noConfusion h.2))
      (not_moreSpecific_of (t := { tuzla with residence := .district }) ⟨rfl, rfl⟩ (fun h => Residence.noConfusion h.2))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih2552
