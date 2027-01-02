import BihLaw.Defeasible

/-!
# BIH-4236, cross-check (MH-3943)

Second formalization, written without reading `BihLaw.Findings.Bih4236` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the articles in `corpus/fbih/`.

* House rules čl. 94: "Lahki disciplinski prekršaji su: … 3. neurednost spavaonice i kreveta". They name no penalties themselves: čl. 95 sends
  to the law, and no article treats a repeated light breach as serious.
* Law čl. 96 st. 1: "Za lake disciplinske prekršaje mogu se izreći kazne: 1) ukor; 2) javni ukor." A list of penalties is closed.
* Law čl. 93 st. 4 tač. 13: serious is "neuredno održavanje prostorija za boravak, posteljine, odjeće i obuće"; čl. 96 st. 2: a fine or
  solitary confinement; st. 3: the fine at most 15%; st. 4: solitary confinement not for item 13.

The limit to a reprimand has its source in the house rules: without čl. 94 tač. 3 the law would not treat the act as light. So that norm is given the
rank of the bylaw. The situations are single acts of an adult prisoner.

**Order.** This module was written and built before the first one was opened, but committed just after (a failed `git add`).
-/

namespace BihLaw.Findings.Bih4236CrossCheck

open BihLaw

/-- What the prisoner did. -/
structure Act where
  /-- the dormitory is untidy -/
  dormitoryUntidy : Bool
  /-- the bed and its bedding are untidy -/
  bedUntidy : Bool
  /-- another room where prisoners stay, or clothes or shoes, are untidy -/
  otherUntidy : Bool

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

/-- čl. 94 tač. 3 with čl. 96 st. 1 of the law: only a reprimand or a public reprimand. 'Spavaonice i kreveta' is read as either of them; the
witness has both, so the result does not depend on it. -/
def houseRules : Norm Act Penalty :=
  { source := { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o kućnom redu Kazneno-popravnog zavoda zatvorenog tipa Zenica",
                gazette := "not in the gazette: website of the prison in Zenica, broj 01-02-5103/17 of 7. 12. 2017",
                article := "čl. 94 st. 1 tač. 3" },
    scope := fun a => a.dormitoryUntidy = true ∨ a.bedUntidy = true,
    deontic := .duty fun _ p => LightPenalty p }

/-- čl. 96 st. 2 to 4 with čl. 93 st. 4 tač. 13: a fine up to 15%. A dormitory is a 'prostorija za boravak'. -/
def law : Norm Act Penalty :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o izvršenju krivičnih sankcija u Federaciji Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 44/98, 42/99 (ispr.), 12/09, 42/11, 39/24",
                article := "čl. 96 st. 2, čl. 93 st. 4 tač. 13" },
    enacted := 19981201,
    scope := fun a => a.dormitoryUntidy = true ∨ a.bedUntidy = true ∨ a.otherUntidy = true,
    deontic := .permission fun _ p => match p with
      | .fine pct => pct ≤ 15
      | _ => False }

/-- Dormitory and bed untidy. -/
def witness : Act := ⟨true, true, false⟩

theorem collide : Collide law houseRules witness :=
  ⟨Norm.applies_of_no_exceptions rfl (Or.inl rfl), Norm.applies_of_no_exceptions rfl (Or.inl rfl), .fine 10,
    by show 10 ≤ 15; decide, fun h => h⟩

/-- A prisoner in Zenica leaves the dormitory and the bed untidy: a serious breach by the law, so a fine is allowed; a light one by the house rules,
so only a reprimand. The house rules are a bylaw and neither text gives way: the conflict is genuine. -/
theorem conflict : GenuineConflict law houseRules :=
  ⟨witness, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Only the bed untidy is enough. -/
theorem collide_bed_only : Collide law houseRules ⟨false, true, false⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl (Or.inr (Or.inl rfl)), Norm.applies_of_no_exceptions rfl (Or.inr rfl), .fine 10,
    by show 10 ≤ 15; decide, fun h => h⟩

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

end BihLaw.Findings.Bih4236CrossCheck
