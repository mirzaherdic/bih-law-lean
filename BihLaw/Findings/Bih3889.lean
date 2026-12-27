import BihLaw.Defeasible

/-!
# BIH-3889: guaranteed salary above 1.000 KM a month: enforcement without limit on the part above 1.000 KM (Brčko Zakon o izvršnom postupku čl. 157 st. 2) vs at most a third or a fourth of the salary (čl. 157 st. 3)

Formalized in MH-2615. Službeni glasnik Brčko distrikta BiH 29/26 (official consolidated text); the articles read as in the law as adopted (39/13).

* Čl. 157 st. 1: enforcement on salaries, what replaces them, and pensions: up to one half for maintenance and claims for damage to health or lost maintenance, up to one third for other claims.
* Čl. 157 st. 2: 'Ograničenje izvršenja na novčanim potraživanjima izvršenika iz stava 1 ovog člana primjenjuje se samo ako potraživanje ne prelazi 1.000,00 KM mjesečno. Ako su potraživanja veća od 1.000,00 KM mjesečno, ograničenje se primjenjuje do iznosa potraživanja od 1.000,00 KM mjesečno, a na preostalom dijelu potraživanja može se provesti izvršenje bez ograničenja.'
* Čl. 157 st. 3: 'Ako izvršenik prima zagarantovanu platu u skladu s kolektivnim ugovorom ili zakonom, izvršenje radi naplate potraživanja iz stava 1 ovog člana može se provesti do iznosa od jedne trećine odnosno do iznosa jedne četvrtine takve plate.'

**What collides.** By čl. 157 st. 2 the part of the salary above 1.000 KM can be taken whole, by čl. 157 st. 3 never more than a third (a fourth) of the whole salary. They collide for every guaranteed salary above 1.000 KM (`collides_above_1000`).

**Choices.**
1. *The first 1.000 KM.* The permission is given the smaller share čl. 157 st. 3 allows there, not that of čl. 157 st. 1. This is the reading of čl. 157 st. 2 that takes least; with the shares of čl. 157 st. 1 more could be taken.
2. *Workers under a labour law with its own limit.* A worker's salary is left out where a later labour law of the same legal order sets its own limit: Zakon o radu Brčko distrikta čl. 97 st. 3 (one half or one third of the salary), which prevails over čl. 157 st. 2 (BIH-3892). Written as an exception of čl. 157 st. 2 (`no_collision_under_labour_law`). This leaves debtors who live in the District, where the court is competent by their residence, and work under another legal order: the labour laws of the FBiH (čl. 83) and RS (čl. 136 st. 2) have no limit and send to the enforcement law.
3. *Two limits of st. 1 or of the article.* If čl. 157 st. 2 lifts only the limit of čl. 157 st. 1 ('iz stava 1'), a guaranteed salary, which has its own limit in čl. 157 st. 3, stays outside it and nothing collides (`no_collision_if_st2_lifts_only_st1`). Not taken as decided: 'iz stava 1' can also belong to
   'potraživanjima', and a guaranteed salary is one of those; the last sentence frees 'preostali dio potraživanja' without naming a paragraph. This is the main objection.
4. *What is compared.* čl. 157 st. 2 alone against čl. 157 st. 3: the conditions cross (an ordinary salary above 1.000 KM; a guaranteed one below). St. 1 and 2 taken as one rule for all income: čl. 157 st. 3 is narrower and prevails (`settled_if_one_scheme`). Čl. 157 st. 2 only as far as it speaks of guaranteed salaries: čl. 157 st. 2 is
   narrower and prevails (`settled_if_only_guaranteed`). No words decide.

No text in `corpus/` gives the amount of a guaranteed salary, so whether one above 1.000 KM exists was not checked.
-/

namespace BihLaw.Findings.Bih3889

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
  /-- the debtor's employment is under the labour law of Brčko District -/
  ownLimit : Bool
  /-- in fening -/
  monthly : Nat
  deriving Repr

/-- The amount taken each month, in fening. -/
abbrev Taken := Nat

/-- Čl. 157 st. 3: one third for the claims of the first half of st. 1, one fourth for others. -/
def den (i : Income) : Nat := if i.threeClaims then 3 else 4

theorem den_cases (i : Income) : den i = 3 ∨ den i = 4 := by
  unfold den; split
  · exact Or.inl rfl
  · exact Or.inr rfl

def law (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o izvršnom postupku Brčko distrikta Bosne i Hercegovine", gazette := "Službeni glasnik Brčko distrikta BiH 29/26", article }

/-- Choice 2: Zakon o radu Brčko distrikta čl. 97 st. 3, 'za ostale obaveze može se prisilno obustaviti najviše jedna trećina plate radnika'. -/
def labourLimit : Exception Income :=
  { source := { jurisdiction := .brcko, rank := .law, act := "Zakon o radu Brčko distrikta Bosne i Hercegovine", gazette := "Službeni glasnik Brčko distrikta BiH 12/25 (prečišćeni tekst: 34/19, 2/21, 6/21, 15/22)", article := "čl. 97 st. 3" }
    holds := fun i => i.kind = .salary ∧ i.ownLimit = true }

/-- Čl. 157 st. 2 (quoted above): income of st. 1 above 1.000 KM; all of the part above, and the limited share of the first 1.000 KM (choice 1). -/
def restWithoutLimit : Norm Income Taken :=
  { source := law "čl. 157 st. 2"
    scope := fun i => 100000 < i.monthly
    exceptions := [labourLimit]
    deontic := .permission fun i c => c ≤ (i.monthly - 100000) + 100000 / den i }

/-- Čl. 157 st. 3 (quoted above): a guaranteed salary of any amount; at most a third or a fourth of it. -/
def guaranteedLimit : Norm Income Taken :=
  { source := law "čl. 157 st. 3"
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

/-- The witness in words: a debtor's salary, guaranteed by a collective agreement, is 1.200 KM a month, and a creditor enforces a claim from a loan. čl. 157 st. 2 lets the 200 KM above 1.000 KM be taken whole, and a share of the first 1.000 KM: 450 KM even with a fourth. By čl. 157 st. 3 no more than a fourth
of the salary can be taken, 300 KM. The debtor lives in the District and works in the FBiH. -/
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

/-- Choice 3: čl. 157 st. 2 lifts the limit of st. 1 only, so not that of st. 3. -/
def liftsOnlySt1 : Norm Income Taken :=
  { restWithoutLimit with
    exceptions := [labourLimit, { source := law "čl. 157 st. 3", holds := fun i => i.kind = .salary ∧ i.guaranteed = true }] }

theorem no_collision_if_st2_lifts_only_st1 (i : Income) : ¬ Collide liftsOnlySt1 guaranteedLimit i :=
  fun hc => hc.1.2 _ (List.mem_cons_of_mem _ (List.mem_singleton.2 rfl)) hc.2.1.1

/-- Choice 4: st. 1 and 2 as one rule for all income of st. 1. -/
def oneScheme : Norm Income Taken :=
  { source := law "čl. 157 st. 1, 2"
    scope := fun _ => True
    exceptions := [labourLimit]
    deontic := .permission fun i c =>
      c ≤ (i.monthly - 100000) + min i.monthly 100000 / (if i.threeClaims then 2 else 3) }

theorem settled_if_one_scheme : Settled guaranteedLimit oneScheme :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, ⟨.pension, false, false, false, 0⟩, trivial, fun h => Kind.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Choice 4: Čl. 157 st. 2 only as far as it speaks of guaranteed salaries. -/
def restOfGuaranteed : Norm Income Taken :=
  { restWithoutLimit with scope := fun i => (i.kind = .salary ∧ i.guaranteed = true) ∧ 100000 < i.monthly }

theorem settled_if_only_guaranteed : Settled restOfGuaranteed guaranteedLimit :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, ⟨.salary, true, false, false, 0⟩, ⟨rfl, rfl⟩, fun h => absurd h.2 (by decide : ¬ (100000 : Nat) < 0)⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih3889
