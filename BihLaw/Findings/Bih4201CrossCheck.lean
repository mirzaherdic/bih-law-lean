import BihLaw.Defeasible

/-!
# BIH-4201, cross-check (MH-3944)

Second formalization, written without reading `BihLaw.Findings.Bih4201` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim in MH-3944 and the texts in
`corpus/rs/zakon-o-oduzimanju-imovine-koja-je-proistekla-izvrsenjem-krivicnog-djela/` (65/18) and
`corpus/rs/pravilnik-o-nacinu-obavljanja-poslova-upravljanja-oduzetom-imovinom/` (91/20).

**The texts.** The law, čl. 52:

* st. 1: "Привремено одузета непокретна имовина може се дати у закуп у складу са њеном намјеном."
* st. 2: "Уговор о закупу закључује се по тржишним условима са већ постојећим закупцем или власником имовине, ако
  закупац или власник имовине поднесе захтјев." No time limit for the request.
* st. 3: only "у случају да нема закупаца из става 2" may the Agency advertise.

The rulebook, čl. 74:

* st. 1: a person found in the property who claims to be the existing tenant is told in writing "да у року од пет дана од
  дана пријема обавјештења може да поднесе захтјев за закуп".
* st. 5 tač. 1: the Agency tells the body that hands the property over "да имовину преда ослобођену од лица и ствари ако
  … није поднесен захтјев из става 1. овог члана".

**What the proof rests on.** That the lease of čl. 52 st. 2 with the "већ постојећи закупац" leaves that tenant in the
property. The law does not say so in words. If a lease concluded after the property was cleared is enough, one conduct
honours both (`no_conflict_if_lease_may_follow`), and the rulebook has no words against such a lease: čl. 75 st. 2 treats
the *owner* who lets the time pass as having given up, čl. 74 says nothing of the kind about the tenant.
For the reading in `conflict`: čl. 4 st. 3 of the rulebook sets the handover only after the tenant's request is decided,
čl. 11 st. 7 leaves let property unsealed, and čl. 74 st. 5 clears it only where no lease follows.
-/

namespace BihLaw.Findings.Bih4201CrossCheck

open BihLaw

/-- One immovable property and the person found in it. Days are numbered from any common origin. -/
structure Situation where
  /-- "Привремено одузета непокретна имовина" -/
  temporarilySeizedImmovable : Bool
  /-- "надлежни орган треба предати на управљање Агенцији": not yet handed over (rulebook čl. 74 st. 1) -/
  awaitingHandover : Bool
  /-- "налази [се] … лице које тврди да је већ постојећи закупац" -/
  claimantInside : Bool
  /-- "већ постојећи закупац": the lease existed when the property was seized (law čl. 52 st. 2, rulebook čl. 74 st. 3) -/
  existingTenant : Bool
  /-- the Agency lets the property ("може се дати у закуп", čl. 52 st. 1) and nothing in its purpose stands against it -/
  agencyLets : Bool
  /-- the tenant takes the market terms ("по тржишним условима") -/
  acceptsMarketTerms : Bool
  /-- the day the tenant received the written notice, if any -/
  noticeDay : Option Nat
  /-- the day the tenant asked for the lease, if ever -/
  requestDay : Option Nat

structure Handling where
  /-- the Agency concludes the lease with the tenant -/
  leaseWithTenant : Bool
  /-- the property is handed over "ослобођену од лица и ствари" -/
  handedOverCleared : Bool

/-- The conditions of čl. 52 st. 1 and 2, for the tenant. -/
def LawScope (s : Situation) : Prop :=
  s.temporarilySeizedImmovable = true ∧ s.agencyLets = true ∧ s.existingTenant = true ∧
    s.acceptsMarketTerms = true ∧ s.requestDay.isSome = true

/-- "захтјев из става 1": a request within five days of the day the notice was received. -/
def TimelyRequest (s : Situation) : Prop :=
  ∃ n r, s.noticeDay = some n ∧ s.requestDay = some r ∧ r ≤ n + 5

/-- The conditions of čl. 74 st. 1 and st. 5 tač. 1. -/
def BylawScope (s : Situation) : Prop :=
  s.temporarilySeizedImmovable = true ∧ s.awaitingHandover = true ∧ s.claimantInside = true ∧
    s.noticeDay.isSome = true ∧ ¬ TimelyRequest s

def lawSource : Source :=
  { jurisdiction := .rs, rank := .law,
    act := "Zakon o oduzimanju imovine koja je proistekla izvršenjem krivičnog djela",
    gazette := "Službeni glasnik Republike Srpske 65/18", article := "čl. 52 st. 2" }

def bylawSource : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Pravilnik o načinu obavljanja poslova upravljanja oduzetom imovinom",
    gazette := "Službeni glasnik Republike Srpske 91/20", article := "čl. 74 st. 1, st. 5 tač. 1" }

/-- čl. 52 st. 2: the lease is concluded with the existing tenant who asks, who stays in the property. -/
def leaseToTenant : Norm Situation Handling :=
  { source := lawSource, enacted := 20180724, scope := LawScope,
    deontic := .duty fun _ c => c.leaseWithTenant = true ∧ c.handedOverCleared = false }

/-- čl. 74 st. 5 tač. 1: without a request in time the property is handed over cleared. -/
def clearProperty : Norm Situation Handling :=
  { source := bylawSource, enacted := 20200924, scope := BylawScope,
    deontic := .duty fun _ c => c.handedOverCleared = true }

/-- The notice reaches the existing tenant on day 10; the request is made on day 16, the sixth day after it. -/
def witness : Situation :=
  { temporarilySeizedImmovable := true, awaitingHandover := true, claimantInside := true, existingTenant := true,
    agencyLets := true, acceptsMarketTerms := true, noticeDay := some 10, requestDay := some 16 }

theorem witness_law : LawScope witness := by
  unfold LawScope witness; decide

theorem witness_late : ¬ TimelyRequest witness := by
  intro ⟨n, r, hn, hr, h⟩
  cases hn
  cases hr
  omega

theorem witness_bylaw : BylawScope witness := ⟨rfl, rfl, rfl, rfl, witness_late⟩

/-- The tenant asks on the sixth day. The law knows no time limit, so the lease is concluded with that tenant, who stays;
by the rulebook there is no request "из става 1", so the property is handed over cleared of the tenant. -/
theorem conflict : GenuineConflict leaseToTenant clearProperty :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl witness_law, Norm.applies_of_no_exceptions rfl witness_bylaw,
      fun _ h => Bool.noConfusion (Eq.trans h.1.2.symm h.2)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- The law read by its words alone: a lease is concluded with the tenant, whenever. -/
def leaseAtAnyTime : Norm Situation Handling :=
  { leaseToTenant with deontic := .duty fun _ c => c.leaseWithTenant = true }

/-- On that reading nothing collides: the property is handed over cleared, and then let to the same tenant. -/
theorem no_conflict_if_lease_may_follow : ¬ GenuineConflict leaseAtAnyTime clearProperty :=
  fun ⟨_, ⟨_, _, h⟩, _⟩ => h ⟨true, true⟩ ⟨rfl, rfl⟩

/-- The five days read as an instruction only: any request is one "из става 1". Then nothing collides. -/
theorem no_conflict_if_time_only_instructs :
    ¬ GenuineConflict leaseToTenant
      { clearProperty with scope := fun s => BylawScope s ∧ s.requestDay = none } := by
  intro ⟨s, ⟨ha, hb, _⟩, _⟩
  have h : s.requestDay.isSome = true := ha.1.2.2.2.2
  have hn : s.requestDay = none := hb.1.2
  rw [hn] at h
  cases h

/-- With a request in time the rulebook's rule does not govern the case. -/
theorem no_collision_in_time (s : Situation) (h : TimelyRequest s) : ¬ Collide leaseToTenant clearProperty s :=
  fun hc => hc.2.1.1.2.2.2.2 h

/-- Where the Agency does not let the property at all (čl. 52 st. 1 "може"), the law asks for no lease. -/
theorem no_collision_if_not_let (s : Situation) (h : s.agencyLets = false) :
    ¬ Collide leaseToTenant clearProperty s :=
  fun hc => Bool.noConfusion (Eq.trans h.symm hc.1.1.2.1)

end BihLaw.Findings.Bih4201CrossCheck
