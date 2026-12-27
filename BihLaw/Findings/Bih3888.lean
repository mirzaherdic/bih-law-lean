import BihLaw.Defeasible

/-!
# BIH-3888: guaranteed salary above 1.000 KM a month: enforcement without limit on the part above 1.000 KM (state Zakon o izvršnom postupku pred Sudom BiH čl. 135 st. 2) vs at most a third or a fourth of the salary (čl. 135 st. 3)

Formalized in MH-2615. Službeni glasnik BiH 18/03.

* Čl. 135 st. 1: enforcement on salaries, what replaces them, and pensions: up to one half for maintenance and claims for damage to health or lost maintenance, up to one third for other claims.
* Čl. 135 st. 2: 'Ograničenje izvršenja na novčanim potraživanjima dužnika iz stava 1. ovog člana primjenjuje se samo ako potraživanja ne prelaze 1.000 KM mjesečno. Ako su potraživanja veća od 1.000 KM mjesečno, ograničenja se primjenjuju od iznosa potraživanja od 1.000 KM mjesečno, a na preostalom dijelu potraživanja može se provesti izvršenje bez ograničenja.'
* Čl. 135 st. 3: 'Ako dužnik prima zagarantiranu plaću u skladu s kolektivnim ugovorom ili zakonom, izvršenje radi naplate potraživanja iz stava 1. ovog člana može se provesti do iznosa od jedne trećine, odnosno do iznosa od jedne četvrtine takve plaće.'

**What collides.** By čl. 135 st. 2 the part of the salary above 1.000 KM can be taken whole, by čl. 135 st. 3 never more than a third (a fourth) of the whole salary. They collide for every guaranteed salary above 1.000 KM (`collides_above_1000`).

**Choices.**
1. *The first 1.000 KM.* The permission is given the smaller share čl. 135 st. 3 allows there, not that of čl. 135 st. 1. This is the reading of čl. 135 st. 2 that takes least; with the shares of čl. 135 st. 1 more could be taken. The law writes that the limits apply 'od iznosa' of 1.000 KM; since the rest is free of limits, this can only mean up to that amount.
2. *Workers under a labour law with its own limit.* A worker's salary is left out where a later labour law of the same legal order sets its own limit: Zakon o radu u institucijama BiH čl. 52 (26/04, one half or one third of the salary). It is later, special for these employees, and čl. 1 st. 1 of the enforcement law gives way to a special law. Written as an exception of čl. 135 st. 2 (`no_collision_under_labour_law`). The labour laws of the FBiH (čl. 83) and RS (čl. 136 st. 2) have no limit and send to the enforcement law, so the witness works under one of them.
3. *Two limits of st. 1 or of the article.* If čl. 135 st. 2 lifts only the limit of čl. 135 st. 1 ('iz stava 1'), a guaranteed salary, which has its own limit in čl. 135 st. 3, stays outside it and nothing collides (`no_collision_if_st2_lifts_only_st1`). Not taken as decided: 'iz stava 1' can also belong to
   'potraživanjima', and a guaranteed salary is one of those; the last sentence frees 'preostali dio potraživanja' without naming a paragraph. This is the main objection.
4. *What is compared.* čl. 135 st. 2 alone against čl. 135 st. 3: the conditions cross (an ordinary salary above 1.000 KM; a guaranteed one below). St. 1 and 2 taken as one rule for all income: čl. 135 st. 3 is narrower and prevails (`settled_if_one_scheme`). Čl. 135 st. 2 only as far as it speaks of guaranteed salaries: čl. 135 st. 2 is
   narrower and prevails (`settled_if_only_guaranteed`). No words decide. St. 4 applies only st. 1 and 2 to military pay, which shows that the act can treat the two as a unit, but not whether they reach a guaranteed salary.

No text in `corpus/` gives the amount of a guaranteed salary, so whether one above 1.000 KM exists was not checked.
-/

namespace BihLaw.Findings.Bih3888

inductive Kind where
  | salary
  | pension
  deriving Repr, DecidableEq

/-- Enforcement on a debtor's monthly income of st. 1. -/
structure Income where
  kind : Kind
  /-- a salary guaranteed by a collective agreement or by law -/
  guaranteed : Bool
  /-- the claim is for maintenance, for damage to health or lost ability to work, or for maintenance lost by the provider's death -/
  threeClaims : Bool
  /-- the debtor is an employee under the labour law of the institutions of BiH -/
  ownLimit : Bool
  /-- in fening -/
  monthly : Nat
  deriving Repr

/-- The amount taken each month, in fening. -/
abbrev Taken := Nat

/-- Čl. 135 st. 3: one third for the claims of the first half of st. 1, one fourth for others. -/
def den (i : Income) : Nat := if i.threeClaims then 3 else 4

theorem den_cases (i : Income) : den i = 3 ∨ den i = 4 := by
  unfold den; split
  · exact Or.inl rfl
  · exact Or.inr rfl

def law (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o izvršnom postupku pred Sudom Bosne i Hercegovine", gazette := "Službeni glasnik BiH 18/03", article }

/-- Choice 2: Zakon o radu u institucijama BiH čl. 52, 'za ostale obaveze može se prisilno obustaviti najviše jedna trećina plaće zaposlenika'. -/
def labourLimit : Exception Income :=
  { source := { jurisdiction := .state, rank := .law, act := "Zakon o radu u institucijama Bosne i Hercegovine", gazette := "Službeni glasnik BiH 26/04, 7/05, 48/05, 60/10, 32/13, 93/17, 59/22, 88/23", article := "čl. 52" }
    holds := fun i => i.kind = .salary ∧ i.ownLimit = true }

/-- Čl. 135 st. 2 (quoted above): income of st. 1 above 1.000 KM; all of the part above, and the limited share of the first 1.000 KM (choice 1). -/
def restWithoutLimit : Norm Income Taken :=
  { source := law "čl. 135 st. 2"
    scope := fun i => 100000 < i.monthly
    exceptions := [labourLimit]
    deontic := .permission fun i c => c ≤ (i.monthly - 100000) + 100000 / den i }

/-- Čl. 135 st. 3 (quoted above): a guaranteed salary of any amount; at most a third or a fourth of it. -/
def guaranteedLimit : Norm Income Taken :=
  { source := law "čl. 135 st. 3"
    scope := fun i => i.kind = .salary ∧ i.guaranteed = true
    deontic := .duty fun i c => c * den i ≤ i.monthly }

/-- A guaranteed salary of 1.200 KM, an ordinary claim, no labour law with its own limit. -/
def witness : Income := ⟨.salary, true, false, false, 120000⟩

theorem collides_above_1000 (i : Income) (hs : i.kind = .salary) (hg : i.guaranteed = true) (ho : i.ownLimit = false) (hm : 100000 < i.monthly) :
    Collide restWithoutLimit guaranteedLimit i := by
  refine ⟨⟨hm, fun e he => ?_⟩, Norm.applies_of_no_exceptions rfl ⟨hs, hg⟩, (i.monthly - 100000) + 100000 / den i, Nat.le_refl _, ?_⟩
  · simp only [restWithoutLimit, List.mem_singleton] at he
    subst he
    exact fun h => Bool.noConfusion (ho.symm.trans h.2)
  · show ¬ ((i.monthly - 100000) + 100000 / den i) * den i ≤ i.monthly
    cases den_cases i with
    | inl h => rw [h]; omega
    | inr h => rw [h]; omega

/-- The witness in words: a debtor's salary, guaranteed by a collective agreement, is 1.200 KM a month, and a creditor enforces a claim from a loan. čl. 135 st. 2 lets the 200 KM above 1.000 KM be taken whole, and a share of the first 1.000 KM: 450 KM even with a fourth. By čl. 135 st. 3 no more than a fourth
of the salary can be taken, 300 KM. The debtor works for an employer in the FBiH, not for an institution of BiH. -/
theorem conflict : GenuineConflict restWithoutLimit guaranteedLimit :=
  ⟨witness, collides_above_1000 witness rfl rfl rfl (by decide),
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨.salary, false, false, false, 120000⟩) (by decide : (100000 : Nat) < 120000) (fun h => Bool.noConfusion h.2))
      (not_moreSpecific_of (t := ⟨.salary, true, false, false, 90000⟩) ⟨rfl, rfl⟩ (by decide : ¬ (100000 : Nat) < 90000))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls -/

/-- Up to 1.000 KM a month nothing collides. -/
theorem no_collision_up_to_1000 (i : Income) (h : i.monthly ≤ 100000) : ¬ Collide restWithoutLimit guaranteedLimit i :=
  fun hc => absurd hc.1.1 (Nat.not_lt.2 h)

/-- Nor under a labour law with its own limit. -/
theorem no_collision_under_labour_law (i : Income) (h : labourLimit.holds i) : ¬ Collide restWithoutLimit guaranteedLimit i :=
  not_collide_of_defeated_left ⟨labourLimit, List.mem_singleton.2 rfl, h⟩

/-- Choice 3: čl. 135 st. 2 lifts the limit of st. 1 only, so not that of st. 3. -/
def liftsOnlySt1 : Norm Income Taken :=
  { restWithoutLimit with
    exceptions := [labourLimit, { source := law "čl. 135 st. 3", holds := fun i => i.kind = .salary ∧ i.guaranteed = true }] }

theorem no_collision_if_st2_lifts_only_st1 (i : Income) : ¬ Collide liftsOnlySt1 guaranteedLimit i :=
  fun hc => hc.1.2 _ (List.mem_cons_of_mem _ (List.mem_singleton.2 rfl)) hc.2.1.1

/-- Choice 4: st. 1 and 2 as one rule for all income of st. 1. -/
def oneScheme : Norm Income Taken :=
  { source := law "čl. 135 st. 1, 2"
    scope := fun _ => True
    exceptions := [labourLimit]
    deontic := .permission fun i c =>
      c ≤ (i.monthly - 100000) + min i.monthly 100000 / (if i.threeClaims then 2 else 3) }

theorem settled_if_one_scheme : Settled guaranteedLimit oneScheme :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, ⟨.pension, false, false, false, 0⟩, trivial, fun h => Kind.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Choice 4: Čl. 135 st. 2 only as far as it speaks of guaranteed salaries. -/
def restOfGuaranteed : Norm Income Taken :=
  { restWithoutLimit with scope := fun i => (i.kind = .salary ∧ i.guaranteed = true) ∧ 100000 < i.monthly }

theorem settled_if_only_guaranteed : Settled restOfGuaranteed guaranteedLimit :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, ⟨.salary, true, false, false, 0⟩, ⟨rfl, rfl⟩, fun h => absurd h.2 (by decide : ¬ (100000 : Nat) < 0)⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih3888
