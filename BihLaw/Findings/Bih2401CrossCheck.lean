import BihLaw.Patterns.Numeric

/-!
# BIH-2401, blind cross-check (MH-2209)

Written from the claim and the corpus text, before the first formalization was opened.

* Pravilnik o primjeni Zakona o PDV čl. 132 st. 1: 'Poreski obveznik koji prekrši obavezu prema članu 128. stavovi 2 i 3, i članu 129. ovog
  pravilnika, podliježe novčanoj kazni u iznosu od 1.000,00 do 10.000,00 KM.' One range for every taxable person. St. 2 has its own range for the
  'odgovorna osoba u pravnom subjektu'.
* Zakon o PDV čl. 12 st. 1: 'Poreski obveznik je svako lice koje samostalno obavlja privrednu djelatnost'; čl. 71 st. 13 adds that it is a person
  obliged to register under čl. 57 ('Svako lice čiji oporezivi promet …'). Natural persons are included. The rulebook has no definition of its own:
  it lays down 'način primjene' of that law (čl. 1).
* Zakon o PDV čl. 70 st. 3: 'UIO može propisima izdatim u skladu s ovim zakonom propisati da svako fizičko lice koje krši odredbe propisa podliježe
  novčanoj kazni do 3.000 KM, da odgovorno lice u pravnom licu podliježe novčanoj kazni do 5.000 KM i da svako pravno lice podliježe novčanoj kazni do
  10.000 KM.' The rulebook's range is that of the legal person, given to every taxable person.
* Zakon o prekršajima BiH čl. 19 st. 5: 'Za prekršaj, koji počini pojedinac obavljajući samostalnu poslovnu djelatnost, zakonom se može propisati
  novčana kazna u najvećem iznosu od 20.000,00 KM, a drugim propisom novčana kazna u najvećem iznosu od 6.000,00 KM.' St. 4 has 3.000 KM for another
  natural person; st. 6 lets tax fines be set as a multiple or percentage, which this range is not.
-/

namespace BihLaw.Findings.Bih2401CrossCheck

open BihLaw BihLaw.Patterns

/-- The offender. -/
inductive Person where
  | legal
  | responsible
  /-- 'pojedinac obavljajući samostalnu poslovnu djelatnost' -/
  | entrepreneur
  /-- any other natural person, as a farmer with taxable turnover -/
  | otherNatural
  deriving DecidableEq, Repr

/-- 'fizičko lice' of čl. 70 st. 3, which has no separate class for the entrepreneur. -/
def Person.Natural (p : Person) : Prop := p = .entrepreneur ∨ p = .otherNatural

/-- The provision breached. -/
inductive Breach where
  /-- rulebook čl. 128 st. 2 or 3: the debtor under the special scheme; st. 3 is the clause on invoices -/
  | debtorDuties
  /-- rulebook čl. 129: the buyer pays the VAT to the Authority and sends the list -/
  | buyerDuties
  /-- another provision of a regulation issued under the VAT law -/
  | otherVatRegulation
  /-- the VAT law itself (its čl. 67 has the fines) or a rule outside VAT -/
  | otherRule
  deriving DecidableEq, Repr

/-- 'krši odredbe propisa': the 'propisi' of the VAT law are those the Authority issues under it (čl. 71 st. 9). -/
def Breach.OfRegulation (b : Breach) : Prop := b ≠ .otherRule

/-- What lays the fine down. -/
inductive Instrument where
  | law
  /-- a regulation the Authority issued under the VAT law -/
  | vatRegulation
  | otherRegulation
  deriving DecidableEq, Repr

/-- One misdemeanour under a rule of BiH and the fine laid down for it. -/
structure Case where
  person : Person
  /-- carries on an economic activity independently and must be registered for VAT (VAT law čl. 12 st. 1, 71 st. 13) -/
  taxable : Bool
  breach : Breach
  instrument : Instrument
  /-- the fine is set as a multiple or percentage of the tax or of the value of goods (misdemeanour law čl. 19 st. 6) -/
  proportional : Bool
  deriving DecidableEq, Repr

def rulebook : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dodatu vrijednost"
    gazette := "Službeni glasnik BiH 93/05, 21/06, 60/06, 6/07, 100/07, 35/08, 65/10, 85/17, 44/20, 47/22, 87/22, 62/23, 25/25, 45/26"
    article := "čl. 132 st. 1" }

def vatLaw : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o porezu na dodatu vrijednost"
    gazette := "Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25"
    article := "čl. 70 st. 3" }

def misdemeanourLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o prekršajima"
    gazette := "Službeni glasnik BiH 41/07, 18/12, 36/14, 81/15, 65/20", article }

/-- Čl. 132 st. 1: a taxable person who breaches čl. 128 st. 2 or 3 or čl. 129 may be fined any amount from 1.000 to 10.000 KM. 'I' between the
two articles lists the duties, each of which can be breached alone: the first bind the debtor, the second the buyer. (Read as asking for all the breaches together, the
range still reaches a debtor who also buys from another debtor, the witness of the first module.) -/
def range : Norm Case (Qty .fening) where
  source := rulebook
  enacted := 20060107
  scope s := s.taxable = true ∧ s.person ≠ .responsible ∧ (s.breach = .debtorDuties ∨ s.breach = .buyerDuties) ∧
    s.instrument = .vatRegulation ∧ s.proportional = false
  deontic := .permission fun _ c => km 1000 ≤ c ∧ c ≤ km 10000

/-- Čl. 70 st. 3: a natural person who breaches a regulation issued under the VAT law is liable, by such a regulation, to at most 3.000 KM. -/
def vatCeiling : Norm Case (Qty .fening) where
  source := vatLaw
  enacted := 20050311
  scope s := s.person.Natural ∧ s.breach.OfRegulation ∧ s.instrument = .vatRegulation
  deontic := atMost fun _ => km 3000

/-- Misdemeanour law čl. 19 st. 6: fines set as a multiple or percentage have their own limit. -/
def proportionalFines : Exception Case :=
  { source := misdemeanourLaw "čl. 19 st. 6", holds := fun s => s.proportional = true }

/-- Čl. 19 st. 5: the entrepreneur is liable to at most 6.000 KM where a regulation other than a law lays the fine down. -/
def entrepreneurCeiling : Norm Case (Qty .fening) where
  source := misdemeanourLaw "čl. 19 st. 5"
  enacted := 20070612
  scope s := s.person = .entrepreneur ∧ s.instrument ≠ .law
  exceptions := [proportionalFines]
  deontic := atMost fun _ => km 6000

/-- An entrepreneur registered for VAT, under the special scheme for debtors, issues invoices without the clause of čl. 128 st. 3. -/
def witness : Case := ⟨.entrepreneur, true, .debtorDuties, .vatRegulation, false⟩

theorem range_witness : range.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, Or.inl rfl, rfl, rfl⟩

/-- Every natural person under čl. 132 st. 1: 8.000 KM is within the rulebook's range and above the VAT law's limit. -/
theorem conflict_each {s : Case} (hr : range.scope s) (hn : s.person.Natural) : GenuineConflictAt range vatCeiling s := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl hr, Norm.applies_of_no_exceptions rfl ⟨hn, ?_, hr.2.2.2.1⟩,
    km 8000, ⟨by decide, by decide⟩, ?_⟩, unsettled_of_rank_ne (by simp [range, vatCeiling, rulebook, vatLaw]) (fun h => h) (fun h => h)⟩
  · rcases hr.2.2.1 with h | h <;> simp [Breach.OfRegulation, h]
  · intro h
    exact absurd (show (km 8000).val ≤ (km 3000).val from h) (by decide)

/-- The rulebook lets the entrepreneur be fined 8.000 KM for the missing clause. The entrepreneur is a natural person and the rulebook a regulation
issued under the VAT law, so čl. 70 st. 3 allows no more than 3.000 KM. A bylaw is never settled over its law. -/
theorem conflict : GenuineConflict range vatCeiling :=
  ⟨witness, conflict_each range_witness.1 (Or.inl rfl)⟩

/-- The same fine is above the 6.000 KM of the misdemeanour law. -/
theorem conflict_misdemeanour_law : GenuineConflict range entrepreneurCeiling := by
  refine ⟨witness, ⟨range_witness, ⟨⟨rfl, by decide⟩, ?_⟩, km 8000, ⟨by decide, by decide⟩, ?_⟩,
    unsettled_of_rank_ne (by simp [range, entrepreneurCeiling, rulebook, misdemeanourLaw]) (fun h => h) (fun h => h)⟩
  · intro e he
    simp only [entrepreneurCeiling, List.mem_singleton] at he
    subst he
    simp [proportionalFines, witness]
  · intro h
    exact absurd (show (km 8000).val ≤ (km 6000).val from h) (by decide)

/-- The law is the one to apply. -/
theorem law_prevails : PrevailsBy .superior vatCeiling range :=
  ⟨Or.inl ⟨rfl, by decide⟩, fun h => h⟩

/-! ## Controls -/

/-- Nothing collides for a legal person, whose limit is the 10.000 KM of the rulebook. -/
theorem no_collision_legal {s : Case} (h : s.person = .legal) : ¬ Collide range vatCeiling s := by
  intro hc
  have hn : s.person.Natural := hc.2.1.1.1
  rcases hn with hn | hn <;> rw [h] at hn <;> cases hn

/-- The rulebook's range cut to 3.000 KM. -/
def rangeRepaired : Norm Case (Qty .fening) :=
  { range with deontic := .permission fun _ c => km 1000 ≤ c ∧ c ≤ km 3000 }

theorem no_conflict_repaired : ¬ GenuineConflict rangeRepaired vatCeiling :=
  not_genuine_of_no_clash fun _ ⟨_, hc, hn⟩ => hn hc.2

end BihLaw.Findings.Bih2401CrossCheck
