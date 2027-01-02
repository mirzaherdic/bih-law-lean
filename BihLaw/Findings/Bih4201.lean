import BihLaw.Defeasible

/-!
# BIH-4201: five days for the existing tenant of temporarily confiscated real estate to ask for a lease (RS rulebook 91/20 čl. 74 st. 1, 5), and law 65/18 čl. 52 st. 2, which sets no time limit

Formalized in MH-3676.

* **Law 65/18** čl. 52 st. 1: 'Привремено одузета непокретна имовина може се дати у закуп у складу са њеном намјеном.' St. 2: 'Уговор о закупу закључује се по тржишним условима са већ постојећим закупцем или
  власником имовине, ако закупац или власник имовине поднесе захтјев.' St. 3: only where there is no such tenant may the Agency advertise the lease.
* **Rulebook 91/20** čl. 74 st. 1: the Agency tells the person found in the property who says they are its tenant 'да у року од пет дана од дана пријема обавјештења може да поднесе захтјев за закуп непокретне
  имовине од Агенције'. St. 5: 'Агенција обавјештава орган надлежан за предају привремено одузете непокретне имовине Агенцији да имовину преда ослобођену од лица и ствари ако: 1) није поднесен захтјев из става 1.
  овог члана'.

**Readings**, each a parameter with a control for the other side:
* `Request`: 'захтјев из става 1' is a request within the five days (taken: otherwise the time limit would have no effect) or any request. On the second nothing collides (`no_collision_if_any_request`).
* `Tenancy`: a lease with the 'већ постојећи закупац' leaves the tenant and their things in the property (taken: čl. 74 st. 5 orders the clearing exactly where no lease with the applicant comes about, so the rulebook
  itself treats the two as alternatives) or the property may be cleared first and let to the same person afterwards. On the second both norms can be met (`both_met_if_relet`).
* 'Може' in čl. 52 st. 1: the Agency need not let at all. St. 2 is therefore written only for the case in which it lets (`agencyLets`); where it does not, nothing collides (`no_collision_if_not_let`).
-/

namespace BihLaw.Findings.Bih4201

/-- Real estate temporarily confiscated while somebody lives or works in it; days are counted from the day the Agency's notice was received. -/
structure Property where
  /-- It is temporarily confiscated and still to be handed over to the Agency (čl. 74 st. 1). -/
  awaitingHandover : Bool
  /-- The person in it is its tenant under a lease with the owner, in line with its purpose (čl. 74 st. 3). -/
  existingTenant : Bool
  /-- The day the tenant asks the Agency for a lease at market terms, if they ask. -/
  tenantAsks : Option Nat
  /-- The owner asks for a lease. -/
  ownerAsks : Bool
  /-- The Agency lets the property: it can be let, and the Agency uses its power of čl. 52 st. 1. -/
  agencyLets : Bool

inductive Lessee where
  | tenant
  | owner
  | bidder
  | nobody
  deriving Repr, DecidableEq

/-- What the Agency brings about. -/
structure Outcome where
  /-- with whom it concludes the lease -/
  lessee : Lessee
  /-- the property is handed over free of people and things -/
  cleared : Bool
  deriving Repr

inductive Request where
  | withinFiveDays
  | anyTime
  deriving Repr, DecidableEq

inductive Tenancy where
  | staysIn
  | reletAfterClearing
  deriving Repr, DecidableEq

/-- Law 65/18 čl. 52 st. 2 (quoted above), with st. 1.

Conditions encoded: temporarily confiscated real estate; the Agency lets it (st. 1); the existing tenant or the owner has asked. Complying: the lease is concluded with one of them who asked; on `.staysIn` the
tenant who gets it is not cleared out. -/
def leaseToTenant (t : Tenancy) : Norm Property Outcome :=
  { source :=
      { jurisdiction := .rs, rank := .law, act := "Zakon o oduzimanju imovine koja je proistekla izvršenjem krivičnog djela",
        gazette := "Službeni glasnik Republike Srpske 65/18", article := "čl. 52 st. 2" }
    scope := fun s => s.awaitingHandover = true ∧ s.agencyLets = true ∧
      ((s.existingTenant = true ∧ s.tenantAsks.isSome = true) ∨ s.ownerAsks = true)
    deontic := .duty fun s c =>
      (s.existingTenant = true ∧ s.tenantAsks.isSome = true ∧ c.lessee = .tenant ∧ (t = .staysIn → c.cleared = false)) ∨
        (s.ownerAsks = true ∧ c.lessee = .owner) }

/-- A request of čl. 74 st. 1 was filed. -/
def Filed (r : Request) (s : Property) : Prop :=
  ∃ d, s.tenantAsks = some d ∧ (r = .withinFiveDays → d ≤ 5)

/-- Rulebook čl. 74 st. 5 tač. 1 with st. 1 (quoted above).

Conditions encoded: temporarily confiscated real estate still to be handed over; an existing tenant in it, who was told of the five days; no request of st. 1 filed. Complying: the property is handed over cleared. -/
def clearOut (r : Request) : Norm Property Outcome :=
  { source :=
      { jurisdiction := .rs, rank := .bylaw, act := "Pravilnik o načinu obavljanja poslova upravljanja oduzetom imovinom",
        gazette := "Službeni glasnik Republike Srpske 91/20", article := "čl. 74 st. 1, st. 5 tač. 1" }
    scope := fun s => s.awaitingHandover = true ∧ s.existingTenant = true ∧ ¬ Filed r s
    deontic := .duty fun _ c => c.cleared = true }

/-- The tenant asks on the sixth day, before the handover; the owner does not ask; the Agency lets the property. -/
def witness : Property :=
  { awaitingHandover := true, existingTenant := true, tenantAsks := some 6, ownerAsks := false, agencyLets := true }

/-- A shop is confiscated from its owner while a tenant works in it. The tenant gets the Agency's notice and asks for a lease at the market rent on the sixth day, before the handover. The law has the lease concluded
with them, since they are the existing tenant and asked; the rulebook has the property handed over without them and their things, since nothing was filed in five days. The rulebook ranks below the law, so no
reconciling rule decides. -/
theorem conflict : GenuineConflict (leaseToTenant .staysIn) (clearOut .withinFiveDays) := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, .inl ⟨rfl, rfl⟩⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, ?_⟩, ?_⟩, unsettled_of_rank_ne (by decide) id id⟩
  · intro ⟨d, hd, h5⟩
    have h := h5 rfl
    cases hd
    exact absurd h (by decide)
  · intro c ⟨h, hc⟩
    cases h with
    | inl h => exact Bool.noConfusion ((h.2.2.2 rfl).symm.trans hc)
    | inr h => exact Bool.noConfusion h.1

/-- The law is the norm to apply. -/
theorem law_prevails : PrevailsBy .superior (leaseToTenant .staysIn) (clearOut .withinFiveDays) :=
  ⟨.inl ⟨rfl, by decide⟩, id⟩

/-- Control: if a late request were a 'захтјев из става 1' too, nothing would collide where only the tenant asks. -/
theorem no_collision_if_any_request (t : Tenancy) (s : Property) (ho : s.ownerAsks = false) :
    ¬ Collide (leaseToTenant t) (clearOut .anyTime) s := by
  intro ⟨ha, hb, _⟩
  cases ha.1.2.2 with
  | inl h =>
    obtain ⟨d, hd⟩ := Option.isSome_iff_exists.mp h.2
    exact hb.1.2.2 ⟨d, hd, fun e => Request.noConfusion e⟩
  | inr h => exact Bool.noConfusion (ho.symm.trans h)

/-- Control: if the property could be cleared first and let to the same tenant afterwards, one course would meet both norms in every case where the tenant asks. -/
theorem both_met_if_relet (r : Request) (s : Property) (ht : s.existingTenant = true) (ha : s.tenantAsks.isSome = true) :
    ¬ Deontic.Clash (leaseToTenant .reletAfterClearing).deontic (clearOut r).deontic s :=
  fun h => h ⟨.tenant, true⟩ ⟨.inl ⟨ht, ha, rfl, fun e => Tenancy.noConfusion e⟩, rfl⟩

/-- Control: where the Agency does not let the property, čl. 52 st. 2 orders nothing. -/
theorem no_collision_if_not_let (t : Tenancy) (r : Request) (s : Property) (h : s.agencyLets = false) :
    ¬ Collide (leaseToTenant t) (clearOut r) s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.1.1.2.1)

/-- Control: a request on the fifth day is in time. -/
theorem no_collision_in_time : ¬ Collide (leaseToTenant .staysIn) (clearOut .withinFiveDays) { witness with tenantAsks := some 5 } :=
  fun hc => hc.2.1.1.2.2 ⟨5, rfl, fun _ => Nat.le_refl 5⟩

end BihLaw.Findings.Bih4201
