import BihLaw.Patterns.Numeric

/-!
# BIH-3410, blind cross-check (MH-2509)

Written from the claim and the corpus text, before the first formalization was opened. Zakon o carinskim prekršajima BiH (28/22):

* Čl. 4 st. 1: 'Novčanom kaznom u iznosu od 10.000,00 KM do 200.000,00 KM kaznit će se za prekršaj pravno lice ili drugo lice ako: a) izbjegavajući mjere carinskog
  nadzora, preko carinske linije unese ili iznese, odnosno pokuša unijeti ili iznijeti robu čiji je uvoz ili izvoz zabranjen, ograničen ili zahtijeva posjedovanje
  dozvole prema važećim propisima (čl. 48. i 202. ZCPBiH)'.
* Čl. 6 st. 1: 'Novčanom kaznom u iznosu od 5.000,00 KM do 100.000,00 KM kaznit će se za prekršaj pravno lice ili drugo lice ako izvan graničnog prijelaza unese ili
  iznese, odnosno pokuša unijeti ili iznijeti robu preko carinske linije (čl. 48. i 202, u vezi s članom 3. ZCPBiH).'

Čl. 4 asks what the goods are and that supervision (čl. 2 tač. d) is avoided, anywhere on the line; čl. 6 asks where the line is crossed, whatever the goods. The conditions
cross, and neither article mentions the other.

One misdemeanour or two: both articles name čl. 48 and 202 of the customs policy law, the customs supervision of goods brought in or out, as the rule breached, and the same
passage of the same goods breaches it. It is read as one misdemeanour described twice. An inference: `no_collision_if_two` is the other reading (state Zakon o
prekršajima čl. 21 st. 1).

Čl. 103 st. 3 of the Zakon o postupku indirektnog oporezivanja (89/05), 'primjenjuje se propis za najveću sankciju', is read as not governing customs misdemeanours
(its čl. 106 st. 1 and 108 st. 3; 28/22 čl. 43). An inference, and not a safe one, since čl. 103 st. 1 names 'carinska pitanja': `no_conflict_if_gravest_rule`.
-/

namespace BihLaw.Findings.Bih3410CrossCheck

open BihLaw BihLaw.Patterns

/-- The offenders the law tells apart (čl. 2 tač. g). -/
inductive Offender where
  | legalPerson
  /-- 'drugo lice': an association without legal personality -/
  | otherPerson
  | responsiblePerson
  | soleTrader
  | naturalPerson
  deriving DecidableEq, Repr

/-- What the rules in force say of the import or export of the goods. -/
inductive Goods where
  | free
  | banned
  | restricted
  | needsLicence
  deriving DecidableEq, Repr

inductive Passage where
  | none
  | attempted
  | done
  deriving DecidableEq, Repr

/-- Someone takes goods over the customs line and is fined for it. -/
structure Case where
  offender : Offender
  goods : Goods
  passage : Passage
  /-- 'izbjegavajući mjere carinskog nadzora' -/
  avoidsSupervision : Bool
  /-- 'izvan graničnog prijelaza' -/
  outsideCrossing : Bool
  deriving DecidableEq, Repr

def customs (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o carinskim prekršajima Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 28/22", article }

/-- Čl. 4 st. 1 tač. a: a legal or other person who, avoiding customs supervision, takes over the line, or tries to, goods that are banned, restricted or need a licence
may be fined any amount from 10.000 to 200.000 KM. -/
def restrictedGoodsFine : Norm Case (Qty .fening) where
  source := customs "čl. 4 st. 1 tač. a"
  enacted := 20220514
  scope s := (s.offender = .legalPerson ∨ s.offender = .otherPerson) ∧ s.avoidsSupervision = true ∧ s.passage ≠ .none ∧ s.goods ≠ .free
  deontic := .permission fun _ c => km 10000 ≤ c ∧ c ≤ km 200000

/-- Čl. 6 st. 1: the same persons, taking any goods over the line outside a border crossing, or trying to, are fined 5.000 to 100.000 KM. -/
def outsideFine : Norm Case (Qty .fening) where
  source := customs "čl. 6 st. 1"
  enacted := 20220514
  scope s := (s.offender = .legalPerson ∨ s.offender = .otherPerson) ∧ s.passage ≠ .none ∧ s.outsideCrossing = true
  deontic := within (fun _ => km 5000) (fun _ => km 100000)

/-- A company brings goods that need an import licence over a field track, to keep them from customs. -/
def witness : Case := ⟨.legalPerson, .needsLicence, .done, true, true⟩

/-- In every common case a fine of 150.000 KM is allowed by čl. 4 and too high for čl. 6. The clash is above a ceiling, which mitigating circumstances do not lift. -/
theorem collide_each {s : Case} (ha : restrictedGoodsFine.applies s) (hb : outsideFine.applies s) :
    Collide restrictedGoodsFine outsideFine s :=
  ⟨ha, hb, km 150000, (by decide : km 10000 ≤ km 150000 ∧ km 150000 ≤ km 200000), fun h => absurd h.2 (by decide : ¬ km 150000 ≤ km 100000)⟩

theorem restricted_applies : restrictedGoodsFine.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl, by decide, by decide⟩

theorem outside_applies : outsideFine.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, by decide, rfl⟩

/-- The witness meets both articles. The same goods hidden from customs at a crossing fall under čl. 4 alone, ordinary goods taken over the track under čl. 6 alone, so
neither rule is the special one. That holds also if every passage outside a crossing avoids supervision (`t₂` below avoids it). -/
theorem conflict : GenuineConflict restrictedGoodsFine outsideFine :=
  genuine_of_one_act (collide_each restricted_applies outside_applies) rfl
    (t₁ := { witness with outsideCrossing := false }) (t₂ := { witness with goods := .free })
    ⟨Or.inl rfl, rfl, by decide, by decide⟩ (fun h => absurd h.2.2 (by decide))
    ⟨Or.inl rfl, by decide, rfl⟩ (fun h => absurd rfl h.2.2.2)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Controls: the other readings -/

/-- Were these two misdemeanours, each would have its own fine: any fine čl. 4 allows can stand beside one within čl. 6. -/
theorem no_collision_if_two (f : Qty .fening) (hf : km 10000 ≤ f ∧ f ≤ km 200000) : ∃ g : Qty .fening,
    (km 10000 ≤ f ∧ f ≤ km 200000) ∧ (km 5000 ≤ g ∧ g ≤ km 100000) :=
  ⟨km 5000, hf, by decide⟩

/-- Čl. 103 st. 3 of the procedure law, if it governs customs misdemeanours: the lighter rule is not applied to an act the graver one covers. -/
def gravestRule : Exception Case where
  source := { jurisdiction := .state, rank := .law, act := "Zakon o postupku indirektnog oporezivanja"
              gazette := "Službeni glasnik BiH 89/05, 100/13", article := "čl. 103 st. 3" }
  holds := restrictedGoodsFine.scope

theorem no_conflict_if_gravest_rule :
    ¬ GenuineConflict restrictedGoodsFine { outsideFine with exceptions := [gravestRule] } := by
  intro ⟨s, h⟩
  exact not_genuine_of_defeated (Or.inr ⟨gravestRule, by simp, h.1.1.1⟩) h

end BihLaw.Findings.Bih3410CrossCheck
