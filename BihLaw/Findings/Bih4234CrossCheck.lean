import BihLaw.Defeasible

/-!
# BIH-4234, cross-check (MH-3943)

Second formalization, written without reading `BihLaw.Findings.Bih4234` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the articles in `corpus/fbih/`.

* House rules čl. 71: serious breaches are those of čl. 93 of the law; čl. 72 st. 2: light breaches often repeated are treated as serious.
  Čl. 74 st. 2: "Za teške disciplinske prekršaje mogu se izreći disciplinske kazne: a) Novčana kazna, b) Upućivanje u samicu do dvadeset
  dana." No item is singled out. Čl. 77 st. 3: not where the prisoner's health is endangered.
* Law čl. 96 st. 2: the same two penalties; st. 4: "Disciplinska kazna upućivanja u samicu može se izreći samo za disciplinske prekršaje iz
  stava 4. tač. 1. do 8. člana 93." Čl. 93 st. 4 tač. 16: gambling; tač. 13: untidy rooms and bedding. Čl. 98 st. 1: not where health is
  endangered.

The situations are those of an adult prisoner (čl. 107 has a five-day limit for juveniles) and of a disciplinary breach that is no new criminal
offence (čl. 95).

**Order.** This module was written and built before the first one was opened, but committed just after (a failed `git add`).
-/

namespace BihLaw.Findings.Bih4234CrossCheck

open BihLaw

/-- What the prisoner did. -/
inductive Breach where
  /-- an item of čl. 93 st. 4 of the law -/
  | item (n : Nat)
  /-- a light breach; `often` if often repeated (house rules čl. 72 st. 2) -/
  | light (often : Bool)

structure Case where
  breach : Breach
  /-- solitary confinement would endanger the prisoner's health -/
  healthEndangered : Bool

inductive Penalty where
  | reprimand | publicReprimand
  | fine (percent : Nat)
  | solitary (days : Nat)

/-- Serious under the house rules: čl. 71 (items 1 to 19 of the law) and čl. 72 st. 2. -/
def SeriousByHouseRules : Breach → Prop
  | .item n => 1 ≤ n ∧ n ≤ 19
  | .light often => often = true

/-- Items 1 to 8 of čl. 93 st. 4. -/
def SolitaryItem : Breach → Prop
  | .item n => 1 ≤ n ∧ n ≤ 8
  | .light _ => False

/-- čl. 74 st. 2 and 3, without the cases of čl. 77 st. 3 where the penalty is solitary confinement. -/
def houseRules : Norm Case Penalty :=
  { source := { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o kućnom redu Kazneno popravnog zavoda poluotvorenog tipa Sarajevo",
                gazette := "not in the gazette: website of the prison in Sarajevo, broj 01-02-275-3/24 of 4. 10. 2024",
                article := "čl. 74 st. 2" },
    enacted := 20241004,
    scope := fun c => SeriousByHouseRules c.breach,
    deontic := .permission fun c p => match p with
      | .fine pct => pct ≤ 15
      | .solitary d => d ≤ 20 ∧ c.healthEndangered = false
      | _ => False }

/-- čl. 96 st. 4, for every disciplinary breach: solitary confinement only for items 1 to 8 (up to 20 days, čl. 96 st. 2; not against health,
čl. 98 st. 1). -/
def law : Norm Case Penalty :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o izvršenju krivičnih sankcija u Federaciji Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 44/98, 42/99 (ispr.), 12/09, 42/11, 39/24",
                article := "čl. 96 st. 4" },
    enacted := 19981201,
    scope := fun _ => True,
    deontic := .duty fun c p => ∀ d, p = .solitary d →
      SolitaryItem c.breach ∧ d ≤ 20 ∧ c.healthEndangered = false }

/-- Gambling (item 16) by a healthy prisoner. -/
def witness : Case := ⟨.item 16, false⟩

/-- An untidy bed (item 13). -/
def witnessBed : Case := ⟨.item 13, false⟩

theorem collide_item (n : Nat) (h : 9 ≤ n) (h' : n ≤ 19) : Collide houseRules law ⟨.item n, false⟩ := by
  refine ⟨Norm.applies_of_no_exceptions rfl ?_, Norm.applies_of_no_exceptions rfl trivial, .solitary 10, ⟨by decide, rfl⟩, ?_⟩
  · show 1 ≤ n ∧ n ≤ 19
    omega
  · intro hd
    have h8 : 1 ≤ n ∧ n ≤ 8 := (hd 10 rfl).1
    omega

theorem collide : Collide houseRules law witness := collide_item 16 (by decide) (by decide)

theorem collide_bed : Collide houseRules law witnessBed := collide_item 13 (by decide) (by decide)

/-- A prisoner who gambled: the house rules let the commission send them to solitary confinement for ten days, the law keeps that penalty for items
1 to 8. The house rules are a bylaw and neither text gives way: the conflict is genuine. -/
theorem conflict : GenuineConflict houseRules law :=
  ⟨witness, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The law is the norm to apply. -/
theorem law_prevails : Prevails law houseRules witness :=
  (superior_beats_posterior (a := law) (b := houseRules) rfl (by decide) (fun h => h) (fun h => h)
    collide.2.1 collide.1).2

/-! ## Controls -/

/-- For items 1 to 8 nothing collides. -/
theorem no_collision_items_1_to_8 (c : Case) (h : SolitaryItem c.breach) : ¬ Collide houseRules law c := by
  intro ⟨_, _, p, hp, hn⟩
  apply hn
  intro d hd
  subst hd
  exact ⟨h, hp⟩

/-- Čl. 74 st. 2 if its silence on the items left the limit of čl. 96 st. 4 in place (the reading not taken: it gives the penalty for "teške
disciplinske prekršaje" without distinction and does not refer to the law there). -/
def houseRulesWithinLaw : Norm Case Penalty :=
  { houseRules with deontic := .permission fun c p => match p with
      | .fine pct => pct ≤ 15
      | .solitary d => d ≤ 20 ∧ c.healthEndangered = false ∧ SolitaryItem c.breach
      | _ => False }

theorem no_conflict_if_within_law : ¬ GenuineConflict houseRulesWithinLaw law := by
  intro ⟨_, ⟨_, _, p, hp, hn⟩, _⟩
  apply hn
  intro d hd
  subst hd
  exact ⟨hp.2.2, hp.1, hp.2.1⟩

end BihLaw.Findings.Bih4234CrossCheck
