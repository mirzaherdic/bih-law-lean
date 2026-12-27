import BihLaw.Findings.Bih3405

/-!
# BIH-3407: traveller who hides goods for personal use at a border crossing: up to 5.000 KM (state Zakon o carinskim prekršajima čl. 7 st. 1, 4) vs at most 3.000 KM (čl. 24)

Formalized in MH-2417. Fine ranges, the reading of ZPIO čl. 103 st. 3 (it does not reach the courts in these cases) and the controls are those of `BihLaw.Findings.Bih3405`.

**Text**: Zakon o carinskim prekršajima Bosne i Hercegovine, Službeni glasnik BiH 28/22.
* čl. 7 st. 1: '… ako preko graničnog prijelaza unese ili iznese, odnosno pokuša unijeti ili iznijeti skrivenu robu (čl. 48. i 202, u vezi s članom 3. ZCPBiH)'; st. 4: 'Za radnje iz
  stava (1) ovog člana kaznit će se za prekršaj fizičko lice novčanom kaznom u iznosu od 200,00 KM do 5.000,00 KM.'
* čl. 24: 'Novčanom kaznom u iznosu od 200,00 KM do 3.000,00 KM kaznit će se za prekršaj fizičko lice ako carinskom organu ne prijavi robu čiji uvoz nije zabranjen koju
  prenosi preko carinske linije, a koja je namijenjena za ličnu upotrebu ili za zadovoljavanje potreba članova njegovog domaćinstva (član 48. ZCPBiH).'

**One misdemeanour.** Both punish one carrying of the same goods past customs control and cite čl. 48 of the customs law; hiding is a way of not declaring.
**Ranges.** As in BIH-0096: čl. 7 leaves 200 to 5.000 KM to whoever fines, čl. 24 stops at 3.000 KM. As two duties only they would meet at 200 to 3.000 KM.
**Specialis.** Čl. 7 reaches goods for sale, čl. 24 goods not hidden: the conditions cross.
**Not modelled**: the goods of čl. 7 must be taken (čl. 34 st. 1), and čl. 34 does not name čl. 24. Attempts, which čl. 7 names, are left out of the situation.
-/

namespace BihLaw.Findings.Bih3407

open BihLaw BihLaw.Findings.Bih3405

/-- Goods carried over the customs line. -/
structure Case where
  /-- A natural person who does not act in a business of their own ('fizičko lice'; sole traders have ranges of their own). -/
  natural : Bool
  atCrossing : Bool
  hidden : Bool
  declared : Bool
  importBanned : Bool
  /-- For personal use or the needs of the household. -/
  personalUse : Bool
  deriving Repr

/-- Čl. 7 st. 1, 4 (quoted above). Conditions: natural person; over a border crossing; hidden goods. -/
def scope7 (c : Case) : Prop := c.natural = true ∧ c.atCrossing = true ∧ c.hidden = true
def cl7 : Norm Case FineKM := mayFine "čl. 7 st. 1, 4" scope7 200 5000

/-- Čl. 24 (quoted above). Conditions: natural person; goods not declared; their import not banned; for personal or household use. -/
def scope24 (c : Case) : Prop := c.natural = true ∧ c.declared = false ∧ c.importBanned = false ∧ c.personalUse = true
def cl24 : Norm Case FineKM := mustFine "čl. 24" scope24 200 3000

def witness : Case := { natural := true, atCrossing := true, hidden := true, declared := false, importBanned := false, personalUse := true }

theorem collide : Collide cl7 cl24 witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩,
    4000, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩

/-- The witness in words: a traveller hides a new telephone bought for personal use in the car, crosses at a border crossing and does not declare it. Čl. 7 st. 4 allows 4.000 KM,
čl. 24 no more than 3.000 KM. -/
theorem conflict : GenuineConflict cl7 cl24 :=
  genuine_of_crossing (t := { witness with personalUse := false }) (u := { witness with hidden := false }) collide rfl
    ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.2.2) ⟨rfl, rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.2)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Reading not taken: ZPIO čl. 103 st. 3 binds the courts. -/
theorem no_conflict_gravest : ¬ GenuineConflict cl7 (underGravestRule cl7 cl24) := no_conflict_if_gravest_rule _ _

/-- Reading not taken: two misdemeanours, each range bounding its own fine. -/
theorem no_collision_if_two (c : Case) :
    ¬ Collide (mayFineIfTwo "čl. 7 st. 1, 4" scope7 true 200 5000) (mustFineIfTwo "čl. 24" scope24 false 200 3000) c :=
  permission_if_two c

end BihLaw.Findings.Bih3407
