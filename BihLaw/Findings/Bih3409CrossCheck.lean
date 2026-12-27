import BihLaw.Patterns.Numeric

/-!
# BIH-3409, blind cross-check (MH-2509)

Written from the claim and the corpus text, before the first formalization was opened. Zakon o carinskim prekršajima BiH (28/22):

* Čl. 6 st. 1 fines whoever 'izvan graničnog prijelaza unese ili iznese, odnosno pokuša unijeti ili iznijeti robu preko carinske linije (čl. 48. i 202, u vezi s
  članom 3. ZCPBiH)'. St. 4: 'Za radnje iz stava (1) ovog člana kaznit će se fizičko lice novčanom kaznom u iznosu od 500,00 KM do 10.000,00 KM.'
* Čl. 24: 'Novčanom kaznom u iznosu od 200,00 KM do 3.000,00 KM kaznit će se za prekršaj fizičko lice ako carinskom organu ne prijavi robu čiji uvoz nije zabranjen
  koju prenosi preko carinske linije, a koja je namijenjena za ličnu upotrebu ili za zadovoljavanje potreba članova njegovog domaćinstva (član 48. ZCPBiH).'

Čl. 24 is read as covering goods carried over anywhere on the customs line, the state border (čl. 2 tač. a): it says 'preko carinske linije', where čl. 7 says 'preko
graničnog prijelaza'. The other reading: `no_overlap_if_only_at_crossing`. Čl. 6 makes no exception for personal goods and čl. 24 none for the place.

One misdemeanour or two: both articles name čl. 48 of the customs policy law, the customs supervision of goods brought in, as the rule breached, and here one person
withdraws the same goods from it by the same passage. It is read as one misdemeanour described twice. An inference, weaker than where the two descriptions
share their words, since one names the place and the other the silence: `no_collision_if_two` is the other reading (state Zakon o prekršajima čl. 21 st. 1).

Čl. 103 st. 3 of the Zakon o postupku indirektnog oporezivanja (89/05), 'primjenjuje se propis za najveću sankciju', is read as not governing customs misdemeanours
(its čl. 106 st. 1 and 108 st. 3; 28/22 čl. 43). An inference, and not a safe one, since čl. 103 st. 1 names 'carinska pitanja': `no_conflict_if_gravest_rule`.
-/

namespace BihLaw.Findings.Bih3409CrossCheck

open BihLaw BihLaw.Patterns

/-- The offenders the law tells apart (čl. 2 tač. g). -/
inductive Offender where
  | legalPerson
  | otherPerson
  | responsiblePerson
  | soleTrader
  /-- 'fizičko lice' -/
  | naturalPerson
  deriving DecidableEq, Repr

inductive Passage where
  | none
  /-- 'pokuša unijeti ili iznijeti' -/
  | attempted
  /-- brought in or out over the customs line -/
  | done
  deriving DecidableEq, Repr

/-- Someone takes goods over the customs line and is fined for it. -/
structure Case where
  offender : Offender
  passage : Passage
  /-- 'izvan graničnog prijelaza' -/
  outsideCrossing : Bool
  /-- the goods were declared to a customs authority -/
  declared : Bool
  /-- the import of the goods is banned -/
  importBanned : Bool
  /-- 'za ličnu upotrebu ili za zadovoljavanje potreba članova njegovog domaćinstva' -/
  personalUse : Bool
  deriving DecidableEq, Repr

def customs (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o carinskim prekršajima Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 28/22", article }

/-- Čl. 6 st. 4 with st. 1: a natural person who takes goods over the line outside a border crossing, or tries to, may be fined any amount from 500 to 10.000 KM. -/
def outsideFine : Norm Case (Qty .fening) where
  source := customs "čl. 6 st. 1, 4"
  enacted := 20220514
  scope s := s.offender = .naturalPerson ∧ s.passage ≠ .none ∧ s.outsideCrossing = true
  deontic := .permission fun _ c => km 500 ≤ c ∧ c ≤ km 10000

/-- Čl. 24: a natural person who carries over the line, undeclared, goods whose import is not banned and which are for personal or household use is fined
200 to 3.000 KM. -/
def personalFine : Norm Case (Qty .fening) where
  source := customs "čl. 24"
  enacted := 20220514
  scope s := s.offender = .naturalPerson ∧ s.passage = .done ∧ s.declared = false ∧ s.importBanned = false ∧ s.personalUse = true
  deontic := within (fun _ => km 200) (fun _ => km 3000)

/-- A person brings shopping for the household over a forest path and declares it to nobody. -/
def witness : Case := ⟨.naturalPerson, .done, true, false, false, true⟩

/-- In every common case a fine of 5.000 KM is allowed by čl. 6 and too high for čl. 24. The clash is above a ceiling, which mitigating circumstances do not lift. -/
theorem collide_each {s : Case} (ha : outsideFine.applies s) (hb : personalFine.applies s) : Collide outsideFine personalFine s :=
  ⟨ha, hb, km 5000, (by decide : km 500 ≤ km 5000 ∧ km 5000 ≤ km 10000), fun h => absurd h.2 (by decide : ¬ km 5000 ≤ km 3000)⟩

theorem outside_applies : outsideFine.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, rfl⟩

theorem personal_applies : personalFine.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl⟩

/-- The witness meets both articles. Goods for sale taken over the same path fall under čl. 6 alone, personal goods not declared at a crossing under čl. 24 alone, so
neither rule is the special one. -/
theorem conflict : GenuineConflict outsideFine personalFine :=
  genuine_of_one_act (collide_each outside_applies personal_applies) rfl
    (t₁ := { witness with personalUse := false }) (t₂ := { witness with outsideCrossing := false })
    ⟨rfl, by decide, rfl⟩ (fun h => absurd h.2.2.2.2 (by decide))
    ⟨rfl, rfl, rfl, rfl, rfl⟩ (fun h => absurd h.2.2 (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Controls: the other readings -/

/-- Were these two misdemeanours, each would have its own fine: any fine čl. 6 allows can stand beside one within čl. 24. -/
theorem no_collision_if_two (f : Qty .fening) (hf : km 500 ≤ f ∧ f ≤ km 10000) : ∃ g : Qty .fening,
    (km 500 ≤ f ∧ f ≤ km 10000) ∧ (km 200 ≤ g ∧ g ≤ km 3000) :=
  ⟨km 200, hf, by decide⟩

/-- Čl. 24 read as a rule for border crossings only. -/
def personalFineAtCrossing : Norm Case (Qty .fening) :=
  { personalFine with scope := fun s => personalFine.scope s ∧ s.outsideCrossing = false }

theorem no_overlap_if_only_at_crossing : ¬ GenuineConflict outsideFine personalFineAtCrossing := by
  intro ⟨s, ⟨ha, hb, _⟩, _⟩
  have h₁ : s.outsideCrossing = true := ha.1.2.2
  have h₂ : s.outsideCrossing = false := hb.1.2
  rw [h₁] at h₂
  cases h₂

/-- Čl. 103 st. 3 of the procedure law, if it governs customs misdemeanours: the lighter rule is not applied to an act the graver one covers. -/
def gravestRule : Exception Case where
  source := { jurisdiction := .state, rank := .law, act := "Zakon o postupku indirektnog oporezivanja"
              gazette := "Službeni glasnik BiH 89/05, 100/13", article := "čl. 103 st. 3" }
  holds := outsideFine.scope

theorem no_conflict_if_gravest_rule : ¬ GenuineConflict outsideFine { personalFine with exceptions := [gravestRule] } := by
  intro ⟨s, h⟩
  exact not_genuine_of_defeated (Or.inr ⟨gravestRule, by simp, h.1.1.1⟩) h

end BihLaw.Findings.Bih3409CrossCheck
