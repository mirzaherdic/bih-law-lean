import BihLaw.Patterns.HouseRules

/-!
# BIH-4217: all visits to prisoners forbidden during an epidemic (RS house rules for prison sentences čl. 18 st. 1) vs two family visits a month and no limit a law does not provide (RS law on the execution of sanctions čl. 97 st. 1, čl. 3 st. 3)

Formalized in MH-3679.

* **House rules** (58/20; read from the prison's site) čl. 18 st. 1: 'У случају појаве епидемије или из безбједносних разлога, директор установе може привремено да забрани посјете док трају разлози који су довели до такве забране.'
* **Law** (63/18, 55/23, 29/26) čl. 97 st. 1: 'Zatvorenici imaju pravo da primaju posjetu članova uže porodice dva puta u toku mjeseca'. Čl. 3 st. 3: 'Licima iz stava 2. ovog člana neće biti nametnuto nijedno ograničenje koje
  nije predviđeno zakonom'.
* **What a law does provide.** Čl. 96 st. 4: 'direktor Ustanove može iz razloga bezbjednosti uskratiti posjete, dopisivanje i telefonske razgovore, za vrijeme dok svi razlozi, traju'. And measures ordered by the minister of health or
  the mayor in an epidemic (law on protection from infectious diseases čl. 43, 44), which čl. 2 of the law lets in ('ako drugim zakonom nije drugačije propisano').

**What the result rests on.** Whether the epidemic is a 'razlog bezbjednosti' is an open term (`security`): the law does not define it, and the director who forbids the visits decides it. The theorem assumes that it is not one in the
witness. For that speaks that the house rules name the epidemic beside the security reasons; against it, that an illness in a closed institution may endanger the persons in it. `no_collision_if_security` is the other case.
Čl. 97 st. 6 leaves to the house rules 'vrijeme, način i dužina trajanja posjete', not whether there is one; `no_conflict_if_left` is the other reading.
-/

namespace BihLaw.Findings.Bih4217

open BihLaw.Patterns

/-- One month in a prison, for a prisoner whose close family comes twice. -/
structure Month where
  /-- an epidemic lasts the whole month -/
  epidemic : Bool
  /-- a competent health body has ordered a measure that stops visits -/
  healthOrder : Bool

/-- Family visits let in during the month. -/
abbrev Visits := Nat

def lawSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o izvršenju krivičnih i prekršajnih sankcija Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 63/18, 55/23, 29/26", article }

/-- 'Razlozi bezbjednosti' (law čl. 96 st. 4). -/
def security : OpenTerm Month :=
  { term := "iz razloga bezbjednosti", source := lawSource "čl. 96 st. 4"
    decidedBy := "the director of the prison, who may withhold visits on that ground"
    why := "the law does not say what counts as a reason of security, nor whether the danger of an infection is one" }

/-- Law čl. 97 st. 1 with čl. 3 st. 3 (quoted above): the two visits are let in. Exceptions, the limits a law provides: reasons of security (čl. 96 st. 4); a measure ordered by a health body. -/
def twoVisits : Norm Month Visits :=
  { source := lawSource "čl. 97 st. 1, čl. 3 st. 3"
    scope := fun _ => True
    exceptions :=
      [{ source := lawSource "čl. 96 st. 4", holds := security.Holds },
       { source :=
           { jurisdiction := .rs, rank := .law, act := "Закон о заштити становништва од заразних болести"
             gazette := "Službeni glasnik Republike Srpske 90/17, 42/20, 98/20, 63/22", article := "čl. 43, čl. 44" }
         holds := fun s => s.healthOrder = true }]
    deontic := .duty fun _ c => 2 ≤ c }

/-- House rules čl. 18 st. 1 (quoted above), the limb on the epidemic. Condition: an epidemic, as long as it lasts. Allowed: no visits. -/
def epidemicBan : Norm Month Visits :=
  { source :=
      { jurisdiction := .rs, rank := .bylaw, act := "Правилник о кућном реду за издржавање казне затвора"
        gazette := "Službeni glasnik Republike Srpske 58/20", article := "čl. 18 st. 1" }
    scope := fun s => s.epidemic = true
    deontic := .permission fun _ c => c = 0 }

/-- An epidemic lasts the month; no health body has ordered anything on visits. -/
def witness : Month := { epidemic := true, healthOrder := false }

theorem collide (h : ¬ security.Holds witness) : Collide twoVisits epidemicBan witness := by
  refine ⟨⟨trivial, ?_⟩, Norm.applies_of_no_exceptions rfl rfl, 0, rfl, Nat.not_succ_le_zero 1⟩
  intro e he
  cases he with
  | head => exact h
  | tail _ he =>
    cases he with
    | head => exact Bool.noConfusion
    | tail _ he => cases he

/-- An epidemic lasts a whole month, no health body has ordered measures, and the director forbids all visits. The house rules allow it. If the epidemic is no reason of security, no law provides the limit, and the prisoner has a right to
two family visits in that month. The house rules rank below the law, so no reconciling rule decides. -/
theorem conflict (h : ¬ security.Holds witness) : GenuineConflict twoVisits epidemicBan :=
  HouseRules.genuine (collide h) rfl rfl id id

/-- The law is the norm to apply. -/
theorem law_prevails (h : ¬ security.Holds witness) : Prevails twoVisits epidemicBan witness :=
  HouseRules.law_prevails (collide h) rfl rfl rfl id id

/-- Control: where the epidemic is a reason of security, the law itself allows the ban. -/
theorem no_collision_if_security (s : Month) (h : security.Holds s) : ¬ Collide twoVisits epidemicBan s :=
  fun hc => hc.1.2 _ (List.Mem.head _) h

/-- Control: nor does anything collide where a health body has stopped visits. -/
theorem no_collision_if_ordered (s : Month) (h : s.healthOrder = true) : ¬ Collide twoVisits epidemicBan s :=
  fun hc => hc.1.2 _ (List.Mem.tail _ (List.Mem.head _)) h

/-- Control, the reading not taken: čl. 97 st. 6 leaves to the house rules also whether there are visits. -/
theorem no_conflict_if_left : ¬ GenuineConflict (HouseRules.leftTo epidemicBan.source.act twoVisits) epidemicBan :=
  HouseRules.not_genuine_if_left_to rfl rfl rfl id

end BihLaw.Findings.Bih4217
