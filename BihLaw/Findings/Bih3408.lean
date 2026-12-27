import BihLaw.Findings.Bih3405

/-!
# BIH-3408: licensed weapon, ammunition or drug for personal use not declared at the border by a natural person: 3.000 to 10.000 KM (state Zakon o carinskim prekršajima čl. 5 st. 1, 4) vs at most 3.000 KM (čl. 24)

Formalized in MH-2417. Fine ranges, the reading of ZPIO čl. 103 st. 3 (it does not reach the courts in these cases) and the controls are those of `BihLaw.Findings.Bih3405`.

**Text**: Zakon o carinskim prekršajima Bosne i Hercegovine, Službeni glasnik BiH 28/22.
* čl. 5 st. 1: '… a) ne prijavi carinskom organu opojnu drogu ili sirovinu, u smislu propisa o opojnim drogama, koju unosi ili iznosi, za koju posjeduje urednu dozvolu za uvoz ili
  izvoz …; b) ne prijavi carinskom organu oružje, municiju ili eksploziv koje unosi ili iznosi preko carinske linije, za koje je pribavio dozvolu nadležnog organa za posjedovanje i
  prenošenje (čl. 48. i 202. ZCPBiH)'; st. 4: 'Za radnje iz stava (1) ovog člana kaznit će se za prekršaj fizičko lice novčanom kaznom u iznosu od 3.000,00 KM do 10.000,00 KM.'
* čl. 24: 'Novčanom kaznom u iznosu od 200,00 KM do 3.000,00 KM kaznit će se za prekršaj fizičko lice ako carinskom organu ne prijavi robu čiji uvoz nije zabranjen koju
  prenosi preko carinske linije, a koja je namijenjena za ličnu upotrebu ili za zadovoljavanje potreba članova njegovog domaćinstva (član 48. ZCPBiH).'

**One misdemeanour.** Both punish the same omission, not declaring the same thing at the same border, and cite čl. 48 of the customs law.
**Ranges.** Only 3.000 KM is in both; čl. 5 allows more, čl. 24 forbids it, and čl. 24 allows less, which čl. 5 forbids (`conflict_lower`).
**Specialis.** Čl. 5 is narrower by the goods, čl. 24 by the purpose: the conditions cross, for drugs and for weapons alike.
**Doubt.** 'Robu čiji uvoz nije zabranjen': the witness has the permit čl. 5 speaks of, so nothing bans the import. Were licensed weapons outside čl. 24 nothing would collide
(`no_collision_if_weapon_counts_as_banned`).
-/

namespace BihLaw.Findings.Bih3408

open BihLaw BihLaw.Findings.Bih3405

inductive Goods where
  | drug
  /-- weapon, ammunition or explosive -/
  | weapon
  | other
  deriving DecidableEq, Repr

/-- Goods carried over the customs line. -/
structure Case where
  /-- A natural person who does not act in a business of their own ('fizičko lice'; sole traders have ranges of their own). -/
  natural : Bool
  goods : Goods
  /-- The permit čl. 5 names for such goods is held. -/
  permit : Bool
  declared : Bool
  importBanned : Bool
  /-- For personal use or the needs of the household. -/
  personalUse : Bool
  deriving Repr

/-- Čl. 5 st. 1, 4 (quoted above). Conditions: natural person; drug or weapon, with the permit; not declared. -/
def scope5 (c : Case) : Prop := c.natural = true ∧ c.goods ≠ .other ∧ c.permit = true ∧ c.declared = false
def cl5 : Norm Case FineKM := mayFine "čl. 5 st. 1, 4" scope5 3000 10000

/-- Čl. 24 (quoted above). Conditions: natural person; goods not declared; their import not banned; for personal or household use. -/
def scope24 (c : Case) : Prop := c.natural = true ∧ c.declared = false ∧ c.importBanned = false ∧ c.personalUse = true
def cl24 : Norm Case FineKM := mustFine "čl. 24" scope24 200 3000

def witness : Case := { natural := true, goods := .weapon, permit := true, declared := false, importBanned := false, personalUse := true }

theorem collide : Collide cl5 cl24 witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩,
    6000, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩

/-- The witness in words: a hunter with the permit to possess and carry a hunting rifle brings it in for personal use and does not declare it. Čl. 5 st. 4 allows 6.000 KM, čl. 24 no
more than 3.000 KM. -/
theorem conflict : GenuineConflict cl5 cl24 :=
  genuine_of_crossing (t := { witness with personalUse := false }) (u := { witness with goods := .other }) collide rfl
    ⟨rfl, by decide, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.2.2) ⟨rfl, rfl, rfl, rfl⟩ (fun h => h.2.1 rfl)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The other direction: čl. 24 allows 1.000 KM, čl. 5 no less than 3.000 KM (no mitigating circumstances supposed). -/
theorem conflict_lower : GenuineConflict (mayFine "čl. 24" scope24 200 3000) (mustFine "čl. 5 st. 1, 4" scope5 3000 10000) :=
  genuine_of_crossing (s := witness) (t := { witness with goods := .other }) (u := { witness with personalUse := false })
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, rfl, rfl⟩,
      1000, ⟨by decide, by decide⟩, fun h => absurd h.1 (by decide)⟩ rfl
    ⟨rfl, rfl, rfl, rfl⟩ (fun h => h.2.1 rfl) ⟨rfl, by decide, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.2.2)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Reading not taken: ZPIO čl. 103 st. 3 binds the courts. -/
theorem no_conflict_gravest : ¬ GenuineConflict cl5 (underGravestRule cl5 cl24) := no_conflict_if_gravest_rule _ _

/-- Reading not taken: two misdemeanours, each range bounding its own fine. -/
theorem no_collision_if_two (c : Case) :
    ¬ Collide (mayFineIfTwo "čl. 5 st. 1, 4" scope5 true 3000 10000) (mustFineIfTwo "čl. 24" scope24 false 200 3000) c :=
  permission_if_two c

/-- Reading not taken: goods whose import counts as banned are outside čl. 24. -/
theorem no_collision_if_weapon_counts_as_banned {c : Case} (h : c.importBanned = true) : ¬ Collide cl5 cl24 c :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1.2.2.1)

end BihLaw.Findings.Bih3408
