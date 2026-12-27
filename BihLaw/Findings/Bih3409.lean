import BihLaw.Findings.Bih3405

/-!
# BIH-3409: goods for personal use carried over the border outside a crossing by a natural person: 500 to 10.000 KM (state Zakon o carinskim prekršajima čl. 6 st. 1, 4) vs 200 to 3.000 KM (čl. 24)

Formalized in MH-2417. Fine ranges, the reading of ZPIO čl. 103 st. 3 (it does not reach the courts in these cases) and the controls are those of `BihLaw.Findings.Bih3405`.

**Text**: Zakon o carinskim prekršajima Bosne i Hercegovine, Službeni glasnik BiH 28/22.
* čl. 6 st. 1: '… ako izvan graničnog prijelaza unese ili iznese, odnosno pokuša unijeti ili iznijeti robu preko carinske linije (čl. 48. i 202, u vezi s članom 3. ZCPBiH)'; st. 4: 'Za
  radnje iz stava (1) ovog člana kaznit će se fizičko lice novčanom kaznom u iznosu od 500,00 KM do 10.000,00 KM.'
* čl. 24: 'Novčanom kaznom u iznosu od 200,00 KM do 3.000,00 KM kaznit će se za prekršaj fizičko lice ako carinskom organu ne prijavi robu čiji uvoz nije zabranjen koju
  prenosi preko carinske linije, a koja je namijenjena za ličnu upotrebu ili za zadovoljavanje potreba članova njegovog domaćinstva (član 48. ZCPBiH).'

**One misdemeanour.** For goods brought in both cite the same rule, čl. 48 of the customs law (58/15: goods are under customs supervision from the moment they enter), and one carrying of the
same goods past that supervision breaks it. Against: the duty to take the ordered route (čl. 49 st. 1 of that law) is another rule than the duty to declare; but čl. 6 does not
cite it. If a court saw two misdemeanours nothing would collide: `no_collision_if_two`.
**Čl. 24 outside a crossing.** It speaks of goods carried 'preko carinske linije', the border itself, where čl. 7 says 'preko graničnog prijelaza'. If it meant crossings only, nothing would
collide (`no_collision_if_cl24_only_at_crossings`).
**Specialis.** Čl. 6 reaches goods for sale, čl. 24 goods carried over a crossing: the conditions cross.
**Not modelled**: the goods of čl. 6 must be taken (čl. 34 st. 1). Attempts, which čl. 6 names, are left out of the situation.
-/

namespace BihLaw.Findings.Bih3409

open BihLaw BihLaw.Findings.Bih3405

/-- Goods carried over the customs line. -/
structure Case where
  /-- A natural person who does not act in a business of their own ('fizičko lice'; sole traders have ranges of their own). -/
  natural : Bool
  atCrossing : Bool
  declared : Bool
  importBanned : Bool
  /-- For personal use or the needs of the household. -/
  personalUse : Bool
  deriving Repr

/-- Čl. 6 st. 1, 4 (quoted above). Conditions: natural person; outside a border crossing. -/
def scope6 (c : Case) : Prop := c.natural = true ∧ c.atCrossing = false
def cl6 : Norm Case FineKM := mayFine "čl. 6 st. 1, 4" scope6 500 10000

/-- Čl. 24 (quoted above). Conditions: natural person; goods not declared; their import not banned; for personal or household use. -/
def scope24 (c : Case) : Prop := c.natural = true ∧ c.declared = false ∧ c.importBanned = false ∧ c.personalUse = true
def cl24 : Norm Case FineKM := mustFine "čl. 24" scope24 200 3000

def witness : Case := { natural := true, atCrossing := false, declared := false, importBanned := false, personalUse := true }

theorem collide : Collide cl6 cl24 witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩,
    5000, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩

/-- The witness in words: a resident of a border village brings household goods in over the border, away from any crossing, and declares them to nobody. Čl. 6 st. 4 allows 5.000 KM,
čl. 24 no more than 3.000 KM. -/
theorem conflict : GenuineConflict cl6 cl24 :=
  genuine_of_crossing (t := { witness with personalUse := false }) (u := { witness with atCrossing := true }) collide rfl
    ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.2.2.2) ⟨rfl, rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Reading not taken: ZPIO čl. 103 st. 3 binds the courts. -/
theorem no_conflict_gravest : ¬ GenuineConflict cl6 (underGravestRule cl6 cl24) := no_conflict_if_gravest_rule _ _

/-- Reading not taken: two misdemeanours, each range bounding its own fine. -/
theorem no_collision_if_two (c : Case) :
    ¬ Collide (mayFineIfTwo "čl. 6 st. 1, 4" scope6 true 500 10000) (mustFineIfTwo "čl. 24" scope24 false 200 3000) c :=
  permission_if_two c

/-- Reading not taken: čl. 24 for goods carried over a border crossing only. -/
theorem no_collision_if_cl24_only_at_crossings (c : Case) :
    ¬ Collide cl6 (mustFine "čl. 24" (fun c : Case => scope24 c ∧ c.atCrossing = true) 200 3000) c :=
  fun hc => Bool.noConfusion (hc.1.1.2.symm.trans hc.2.1.1.2)

end BihLaw.Findings.Bih3409
