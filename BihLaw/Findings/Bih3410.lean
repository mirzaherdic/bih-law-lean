import BihLaw.Findings.Bih3405

/-!
# BIH-3410: restricted goods smuggled outside a border crossing by a legal person: 10.000 to 200.000 KM (state Zakon o carinskim prekršajima čl. 4 st. 1 tač. a) vs 5.000 to 100.000 KM (čl. 6 st. 1)

Formalized in MH-2417. Fine ranges, the reading of ZPIO čl. 103 st. 3 (it does not reach the courts in these cases) and the controls are those of `BihLaw.Findings.Bih3405`.

**Text**: Zakon o carinskim prekršajima Bosne i Hercegovine, Službeni glasnik BiH 28/22.
* čl. 4 st. 1 tač. a: 'Novčanom kaznom u iznosu od 10.000,00 KM do 200.000,00 KM kaznit će se za prekršaj pravno lice ili drugo lice ako: a) izbjegavajući mjere carinskog nadzora, preko
  carinske linije unese ili iznese, odnosno pokuša unijeti ili iznijeti robu čiji je uvoz ili izvoz zabranjen, ograničen ili zahtijeva posjedovanje dozvole prema važećim propisima (čl.
  48. i 202. ZCPBiH)'.
* čl. 6 st. 1: 'Novčanom kaznom u iznosu od 5.000,00 KM do 100.000,00 KM kaznit će se za prekršaj pravno lice ili drugo lice ako izvan graničnog prijelaza unese ili iznese, odnosno
  pokuša unijeti ili iznijeti robu preko carinske linije (čl. 48. i 202, u vezi s članom 3. ZCPBiH).'

**One misdemeanour.** Both punish one carrying of the same goods past customs supervision, by the same offender, and cite the same čl. 48 and 202 of the customs law.
**Specialis.** Čl. 4 is narrower by the goods, čl. 6 by the place (čl. 4 also reaches restricted goods taken past control at a crossing): the conditions cross. The doubt: čl. 6 is one of
three rules (with čl. 7, hidden goods, and čl. 8 st. 1 tač. a, undeclared goods) that together cover goods of every kind taken past control. Compared with the three as a whole čl. 4 is
strictly narrower and prevails (`settled_if_compared_with_all_smuggling`). Not taken: the three are separate articles with ranges of their own, and čl. 4 does not refer to them.
-/

namespace BihLaw.Findings.Bih3410

open BihLaw BihLaw.Findings.Bih3405

/-- Goods brought in or out over the customs line, or an attempt at it. -/
structure Case where
  /-- The offender is a legal person or 'drugo lice'. -/
  legalOrOther : Bool
  /-- 'izbjegavajući mjere carinskog nadzora' -/
  evading : Bool
  /-- Import or export banned, restricted or subject to a permit. -/
  restricted : Bool
  atCrossing : Bool
  deriving Repr

/-- Čl. 4 st. 1 tač. a (quoted above). -/
def scope4 (c : Case) : Prop := c.legalOrOther = true ∧ c.evading = true ∧ c.restricted = true
/-- Čl. 6 st. 1 (quoted above). -/
def scope6 (c : Case) : Prop := c.legalOrOther = true ∧ c.atCrossing = false

def cl4 : Norm Case FineKM := mayFine "čl. 4 st. 1 tač. a" scope4 10000 200000
def cl6 : Norm Case FineKM := mustFine "čl. 6 st. 1" scope6 5000 100000

def witness : Case := { legalOrOther := true, evading := true, restricted := true, atCrossing := false }

theorem collide : Collide cl4 cl6 witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    150000, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩

/-- The witness in words: a firm brings goods whose import is restricted into the country outside a border crossing, away from customs supervision. Čl. 4 allows 150.000 KM, čl. 6 no
more than 100.000 KM. -/
theorem conflict : GenuineConflict cl4 cl6 :=
  genuine_of_crossing (t := { witness with atCrossing := true }) (u := { witness with restricted := false }) collide rfl
    ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.2.2)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The other direction: čl. 6 allows 7.000 KM, čl. 4 no less than 10.000 KM (no mitigating circumstances supposed). -/
theorem conflict_lower : GenuineConflict (mayFine "čl. 6 st. 1" scope6 5000 100000) (mustFine "čl. 4 st. 1 tač. a" scope4 10000 200000) :=
  genuine_of_crossing (s := witness) (t := { witness with restricted := false }) (u := { witness with atCrossing := true })
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
      7000, ⟨by decide, by decide⟩, fun h => absurd h.1 (by decide)⟩ rfl
    ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.2.2) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Reading not taken: ZPIO čl. 103 st. 3 binds the courts. -/
theorem no_conflict_gravest : ¬ GenuineConflict cl4 (underGravestRule cl4 cl6) := no_conflict_if_gravest_rule _ _

/-- Reading not taken: two misdemeanours, each range bounding its own fine. -/
theorem no_collision_if_two (c : Case) :
    ¬ Collide (mayFineIfTwo "čl. 4 st. 1 tač. a" scope4 true 10000 200000) (mustFineIfTwo "čl. 6 st. 1" scope6 false 5000 100000) c :=
  permission_if_two c

/-- Čl. 6, 7 and 8 st. 1 tač. a as one rule: goods of any kind taken past customs control. -/
def smuggling : Norm Case FineKM := mustFine "čl. 6 st. 1" (fun c => c.legalOrOther = true ∧ c.evading = true) 5000 100000

/-- Reading not taken: compared with that rule as a whole, čl. 4 is strictly narrower and prevails. -/
theorem settled_if_compared_with_all_smuggling : Settled cl4 smuggling :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, h.2.1⟩, { witness with restricted := false }, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h.2.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih3410
