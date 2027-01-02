import BihLaw.Defeasible

/-!
# BIH-4235, cross-check (MH-3943)

Second formalization, written without reading `BihLaw.Findings.Bih4235` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the articles in `corpus/fbih/`.

* House rules čl. 72 st. 1: "Lakši disciplinski prekršaji su: … b) Neprijavljivanje i držanje kod sebe novca, … h) Nepravljenje kreveta".
  St. 2: often repeated, they are treated as serious. Čl. 74 st. 1: "Za lake disciplinske prekršaje mogu se izreći disciplinske kazne: a) Ukor,
  b) Javni ukor." A list of penalties is closed: another one has no ground.
* Law čl. 93 st. 4: serious are "6) posjedovanje kod sebe nedozvoljenih predmeta" and "13) neuredno održavanje prostorija za boravak,
  posteljine, odjeće i obuće". Money is such an object in this prison: čl. 60 st. 3 of the house rules, "Osuđene osobe ne smiju kod sebe
  imati novac", and the law's čl. 33 leaves to the house rules what a prisoner may not keep.
* Law čl. 96 st. 2: for serious breaches a fine or solitary confinement up to 20 days; st. 3: the fine at most 15%; st. 4: solitary confinement only
  for items 1 to 8.

The situations are single acts of an adult prisoner.

**Order.** This module was written and built before the first one was opened, but committed just after (a failed `git add`).
-/

namespace BihLaw.Findings.Bih4235CrossCheck

open BihLaw

/-- What the prisoner did. -/
structure Act where
  /-- the bed was not made (čl. 72 st. 1 h) -/
  bedUnmade : Bool
  /-- the bedding was kept untidily (law, item 13) -/
  beddingUntidy : Bool
  /-- money was kept (čl. 60 st. 3; law, item 6) -/
  moneyKept : Bool
  /-- and not reported (čl. 72 st. 1 b) -/
  moneyUnreported : Bool
  /-- light breaches are often repeated (čl. 72 st. 2) -/
  often : Bool
  healthEndangered : Bool

inductive Penalty where
  | reprimand | publicReprimand
  /-- a fine, in percent of the average pay for work -/
  | fine (percent : Nat)
  | solitary (days : Nat)

/-- The two penalties for light breaches: a reprimand or a public reprimand. -/
def LightPenalty : Penalty → Prop
  | .reprimand => True
  | .publicReprimand => True
  | _ => False

/-- čl. 74 st. 1 with čl. 72 st. 1 b and h: only a reprimand or a public reprimand; čl. 72 st. 2 takes out the frequent repeater. -/
def houseRules : Norm Act Penalty :=
  { source := { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o kućnom redu Kazneno popravnog zavoda poluotvorenog tipa Sarajevo",
                gazette := "not in the gazette: website of the prison in Sarajevo, broj 01-02-275-3/24 of 4. 10. 2024",
                article := "čl. 74 st. 1, čl. 72 st. 1 tač. b, h" },
    enacted := 20241004,
    scope := fun a => a.bedUnmade = true ∨ (a.moneyKept = true ∧ a.moneyUnreported = true),
    exceptions := [{ source := { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o kućnom redu Kazneno popravnog zavoda poluotvorenog tipa Sarajevo",
                                 gazette := "not in the gazette: website of the prison in Sarajevo, broj 01-02-275-3/24 of 4. 10. 2024",
                                 article := "čl. 72 st. 2" },
                     holds := fun a => a.often = true }],
    deontic := .duty fun _ p => LightPenalty p }

/-- čl. 96 st. 2 to 4 with čl. 93 st. 4 tač. 6 and 13. -/
def law : Norm Act Penalty :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o izvršenju krivičnih sankcija u Federaciji Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 44/98, 42/99 (ispr.), 12/09, 42/11, 39/24",
                article := "čl. 96 st. 2, čl. 93 st. 4 tač. 6, 13" },
    enacted := 19981201,
    scope := fun a => a.beddingUntidy = true ∨ a.moneyKept = true,
    deontic := .permission fun a p => match p with
      | .fine pct => pct ≤ 15
      | .solitary d => d ≤ 20 ∧ a.moneyKept = true ∧ a.healthEndangered = false
      | _ => False }

/-- A bed left unmade, the bedding in disorder, once. -/
def witness : Act := ⟨true, true, false, false, false, false⟩

/-- Money kept and not reported, once. -/
def witnessMoney : Act := ⟨false, false, true, true, false, false⟩

theorem not_often {a : Act} (h : a.often = false) : ∀ e ∈ houseRules.exceptions, ¬ e.holds a := by
  intro e he hh
  rw [List.mem_singleton.1 he] at hh
  have hh' : a.often = true := hh
  rw [h] at hh'
  cases hh'

theorem collide : Collide law houseRules witness :=
  ⟨Norm.applies_of_no_exceptions rfl (Or.inl rfl), ⟨Or.inl rfl, not_often rfl⟩, .fine 10, by show 10 ≤ 15; decide, fun h => h⟩

theorem collide_money : Collide law houseRules witnessMoney :=
  ⟨Norm.applies_of_no_exceptions rfl (Or.inr rfl), ⟨Or.inr ⟨rfl, rfl⟩, not_often rfl⟩, .fine 10, by show 10 ≤ 15; decide, fun h => h⟩

/-- A prisoner leaves the bed unmade once: the law lets the commission impose a fine, the house rules only a reprimand. The house rules are a
bylaw and neither text gives way: the conflict is genuine. -/
theorem conflict : GenuineConflict law houseRules :=
  ⟨witness, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same for money kept and not reported. -/
theorem conflict_money : GenuineConflictAt law houseRules witnessMoney :=
  ⟨collide_money, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The law is the norm to apply. -/
theorem law_prevails : Prevails law houseRules witness :=
  (superior_beats_posterior (a := law) (b := houseRules) rfl (by decide) (fun h => h) (fun h => h)
    collide.1 collide.2.1).2

/-! ## Controls -/

/-- The law if čl. 93 st. 5 ("Laki disciplinski prekršaji uređuju se pravilnikom o kućnom redu ustanove") let the house rules take acts out
of the list of st. 4. The reading not taken: st. 4 says which breaches are serious, and st. 5 leaves to the house rules the others. -/
def lawLettingReclassify : Norm Act Penalty :=
  { law with
    exceptions := [{ source := { jurisdiction := .fbih, rank := .law, act := "Zakon o izvršenju krivičnih sankcija u Federaciji Bosne i Hercegovine",
                                 gazette := "Službene novine Federacije BiH 44/98, 42/99 (ispr.), 12/09, 42/11, 39/24",
                                 article := "čl. 93 st. 5" },
                     holds := houseRules.scope }] }

theorem no_conflict_if_reclassified : ¬ GenuineConflict lawLettingReclassify houseRules := by
  intro ⟨s, hg⟩
  exact hg.1.1.2 _ (List.mem_singleton.2 rfl) hg.1.2.1.1

/-- The house rules' side if the list of penalties for light breaches did not exclude others. -/
def openList : Norm Act Penalty := { houseRules with deontic := .duty fun _ _ => True }

theorem no_conflict_if_list_open : ¬ GenuineConflict law openList := by
  intro ⟨_, ⟨_, _, _, _, hn⟩, _⟩
  exact hn trivial

end BihLaw.Findings.Bih4235CrossCheck
