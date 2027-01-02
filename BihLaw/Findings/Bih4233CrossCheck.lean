import BihLaw.Defeasible

/-!
# BIH-4233, cross-check (MH-3943)

Second formalization, written without reading `BihLaw.Findings.Bih4233` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the articles in `corpus/fbih/`.

* House rules čl. 80 st. 1: "Pripadnici Službe osiguranja mogu upotrijebiti fizičku snagu prema osuđenim osobama, gumena palica, hemijska
  sredstva i vatreno oružje, radi savladavanja otpora osuđenih osoba koja narušavaju odredbe Pravilnika o kućnom redu …, zakona i
  drugih propisa". One purpose for all four means, no order between them. St. 2 leaves "bliže odredbe" to a ministerial rulebook
  that is not in the corpus.
* Law čl. 144: means of force only when necessary, among others against "otpor osuđene osobe prema zakonitom postupanju službene osobe".
* Law čl. 145 st. 1: "Pri vršenju službenih poslova iz člana 144. … mogu upotrijebiti vatreno oružje samo ako drugačije ne mogu", then five
  aims; st. 2: in those cases only if physical force, the baton or other means do not do; st. 3: with the head of the guard present,
  only on order.

**Order.** This module was written and built before the first one was opened, but committed just after (a failed `git add`).
-/

namespace BihLaw.Findings.Bih4233CrossCheck

open BihLaw

/-- A guard facing a prisoner. -/
structure Encounter where
  /-- the prisoner resists a lawful act of an official (čl. 144) -/
  resists : Bool
  /-- the prisoner breaks the house rules, the law or another regulation -/
  breaksRules : Bool
  /-- čl. 145 st. 1 tač. 1: human life has to be protected -/
  lifeInDanger : Bool
  /-- tač. 2: a direct attack endangering the life of the guard or of officials -/
  attackOnStaff : Bool
  /-- tač. 3: an attack on the guarded building -/
  attackOnBuilding : Bool
  /-- tač. 4: escape from a closed prison or a closed ward -/
  escapeFromClosed : Bool
  /-- tač. 5: escape of a prisoner being escorted or guarded -/
  escapeFromEscort : Bool
  /-- st. 1 and 2: physical force, the baton and the other means cannot do -/
  otherMeansFail : Bool
  /-- st. 3: the head of the guard is present -/
  headPresent : Bool
  /-- st. 3: the head of the guard or the deputy has ordered it -/
  ordered : Bool

inductive Means where
  | physicalForce | baton | chemical | firearm
  deriving DecidableEq

/-- One of the five cases of čl. 145 st. 1. -/
def Listed (e : Encounter) : Prop :=
  e.lifeInDanger = true ∨ e.attackOnStaff = true ∨ e.attackOnBuilding = true ∨ e.escapeFromClosed = true ∨ e.escapeFromEscort = true

/-- čl. 80 st. 1: to overcome the resistance of prisoners who break the rules, each of the four means. -/
def houseRules : Norm Encounter Means :=
  { source := { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o kućnom redu Kazneno popravnog zavoda poluotvorenog tipa Sarajevo",
                gazette := "not in the gazette: website of the prison in Sarajevo, broj 01-02-275-3/24 of 4. 10. 2024",
                article := "čl. 80 st. 1" },
    enacted := 20241004,
    scope := fun e => e.resists = true ∧ e.breaksRules = true,
    deontic := .permission fun _ _ => True }

/-- čl. 145 st. 1 to 3, in the work of čl. 144: a firearm only in a listed case, as the last means, and on order where the head is
present. Of the aims of čl. 144 the situation type holds resistance and the escapes and attacks also named in čl. 145. -/
def law : Norm Encounter Means :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o izvršenju krivičnih sankcija u Federaciji Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 44/98, 42/99 (ispr.), 12/09, 42/11, 39/24",
                article := "čl. 145 st. 1, 2" },
    enacted := 19981201,
    scope := fun e => e.resists = true ∨ Listed e,
    deontic := .duty fun e m => m = .firearm →
      Listed e ∧ e.otherMeansFail = true ∧ (e.headPresent = true → e.ordered = true) }

/-- A prisoner resists an order and breaks the house rules; nobody is in danger, nothing is attacked, nobody escapes. To grant the house rules
the most, the other means have failed. -/
def witness : Encounter := ⟨true, true, false, false, false, false, false, true, false, false⟩

theorem collide : Collide houseRules law witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl (Or.inl rfl), .firearm, trivial,
    fun h => by have h' := (h rfl).1; simp [Listed, witness] at h'⟩

/-- The guard may shoot under the house rules (resistance of a prisoner who breaks them) and may not under the law (none of the five cases).
The house rules are a bylaw and neither text gives way: the conflict is genuine. -/
theorem conflict : GenuineConflict houseRules law :=
  ⟨witness, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The law is the norm to apply. -/
theorem law_prevails : Prevails law houseRules witness :=
  (superior_beats_posterior (a := law) (b := houseRules) rfl (by decide) (fun h => h) (fun h => h)
    collide.2.1 collide.1).2

/-! ## Controls -/

/-- In a listed case, as the last means and on any order needed, nothing collides. -/
theorem no_collision_in_listed_case (e : Encounter) (hl : Listed e) (hf : e.otherMeansFail = true)
    (ho : e.headPresent = true → e.ordered = true) : ¬ Collide houseRules law e := by
  intro ⟨_, _, _, _, hn⟩
  exact hn fun _ => ⟨hl, hf, ho⟩

/-- Čl. 80 st. 1 if it only named the means and took the conditions of each from the law (the reading not taken: it states its own
condition, and st. 2 sends only to a rulebook for closer rules). -/
def houseRulesWithinLaw : Norm Encounter Means :=
  { houseRules with
    deontic := .permission fun e m => m = .firearm →
      Listed e ∧ e.otherMeansFail = true ∧ (e.headPresent = true → e.ordered = true) }

theorem no_conflict_if_within_law : ¬ GenuineConflict houseRulesWithinLaw law := by
  intro ⟨_, ⟨_, _, _, hp, hn⟩, _⟩
  exact hn hp

end BihLaw.Findings.Bih4233CrossCheck
