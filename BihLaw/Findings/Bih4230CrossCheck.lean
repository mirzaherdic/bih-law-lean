import BihLaw.Defeasible

/-!
# BIH-4230, cross-check (MH-3942)

Second formalization, written without reading `BihLaw.Findings.Bih4230` or the finding's explanation (`docs/method/cross-check.md`).
Written from the claim, `corpus/fbih/pravilnik-o-kucnom-redu-kazneno-popravnog-zavoda-poluotvorenog-tipa-sarajevo/` and
`corpus/fbih/zakon-o-izvrsenju-krivicnih-sankcija-u-federaciji-bosne-i-hercegovine/`.

* House rules čl. 61 st. 5: "Za vrijeme godišnjeg odmora osuđene osobe primaju naknadu u visini naknade za rad, koje su primale u posljednja
  tri mjeseca." Read as the monthly average of these three months; the witness was paid the same in each, so the kind of average does not matter.
* Law čl. 79 st. 2: "Naknada za odmor osuđenim osobama utvrđuje se po propisima o radnim odnosima."
* `corpus/fbih/zakon-o-radu/` čl. 52 st. 3: "Radnik za vrijeme korištenja godišnjeg odmora ima pravo na naknadu plaće, u visini plaće koju bi
  ostvario da je radio." For a prisoner the pay is the "naknada za rad" of čl. 72 of the law on execution. Čl. 19 lets a collective agreement,
  work rulebook or contract give more, never less; so the amount is also proved as a floor (`conflict_if_floor`).
* Law čl. 79 st. 3: "Visina i način korištenja godišnjeg odmora propisuje se pravilnikom o kućnom redu ustanove." This is the length ("visina …
  godišnjeg odmora") and the use of the rest. The pay has its own paragraph, which sends to the labour rules. `settled_if_delegated` is the
  reading in which "visina" is the amount of the pay.
* Conduct: what the prison pays for a month's rest, in fening.
-/

namespace BihLaw.Findings.Bih4230CrossCheck

open BihLaw

/-- A prisoner on annual rest in the prison in Sarajevo. -/
structure Rest where
  /-- the prisoner is using the annual rest -/
  onRest : Bool
  /-- pay for work received in each of the last three months, in fening -/
  month1 : Nat
  month2 : Nat
  month3 : Nat
  /-- the pay for work the prisoner would earn by working in the month of the rest, in fening -/
  wouldEarn : Nat

def houseRules : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o kućnom redu Kazneno popravnog zavoda poluotvorenog tipa Sarajevo",
    gazette := "not in the gazette: website of the prison in Sarajevo, broj 01-02-275-3/24 of 4. 10. 2024",
    article := "čl. 61 st. 5" }

def executionLaw : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o izvršenju krivičnih sankcija u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 44/98, 42/99 (ispr.), 12/09, 42/11, 39/24",
    article := "čl. 79 st. 2" }

/-- čl. 61 st. 5: the pay received in the last three months, as a monthly average. -/
def pastPay : Norm Rest Nat :=
  { source := houseRules,
    enacted := 20241004,
    scope := fun r => r.onRest = true,
    deontic := .duty fun r paid => paid = (r.month1 + r.month2 + r.month3) / 3 }

/-- čl. 79 st. 2 with Zakon o radu (Službene novine Federacije BiH 26/16, 89/18, 23/20, 44/22, 39/24) čl. 52 st. 3: what working would have
brought. -/
def payAsIfWorking : Norm Rest Nat :=
  { source := executionLaw,
    enacted := 19981201,
    scope := fun r => r.onRest = true,
    deontic := .duty fun r paid => paid = r.wouldEarn }

/-- Paid 200 KM in each of the last three months; since moved to other work that would bring 300 KM. -/
def witness : Rest := ⟨true, 20000, 20000, 20000, 30000⟩

theorem collide : Collide pastPay payAsIfWorking witness :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    fun paid h => absurd ((h.1 : paid = 20000).symm.trans (h.2 : paid = 30000)) (by decide)⟩

/-- A prisoner was paid 200 KM a month and then got work that brings 300 KM. During the rest the house rules give 200 KM, the law the 300 KM
they would have earned. The house rules are a bylaw and neither text gives way to the other: the conflict is genuine. -/
theorem conflict : GenuineConflict pastPay payAsIfWorking :=
  ⟨witness, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The law is the norm to apply. -/
theorem law_prevails : Prevails payAsIfWorking pastPay witness :=
  (superior_beats_posterior (a := payAsIfWorking) (b := pastPay) rfl (by decide) (fun h => h) (fun h => h)
    collide.2.1 collide.1).2

/-! ## Controls -/

/-- The law's amount as the least that is due. -/
def payFloor : Norm Rest Nat :=
  { payAsIfWorking with deontic := .duty fun r paid => r.wouldEarn ≤ paid }

theorem conflict_if_floor : GenuineConflict pastPay payFloor :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    fun paid h => absurd ((h.1 : paid = 20000) ▸ (h.2 : 30000 ≤ paid)) (by decide)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Where the pay has not changed, both give the same. -/
theorem no_collision_if_same (r : Rest) (h : (r.month1 + r.month2 + r.month3) / 3 = r.wouldEarn) : ¬ Collide pastPay payAsIfWorking r :=
  fun hc => hc.2.2 _ ⟨rfl, h⟩

/-- The law's rule if čl. 79 st. 3 left the amount of the pay to the house rules. -/
def payDelegated : Norm Rest Nat :=
  { payAsIfWorking with yields := fun src => src.act = houseRules.act }

theorem settled_if_delegated : Settled pastPay payDelegated := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.2.1 (fun e => nomatch (show Rank.law = Rank.bylaw from e))
  | posterior => exact absurd hp.2.1 (fun e => nomatch (show Rank.law = Rank.bylaw from e))
  | superior => exact hp.2 rfl
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1

end BihLaw.Findings.Bih4230CrossCheck
