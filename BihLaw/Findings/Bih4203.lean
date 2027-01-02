import BihLaw.Defeasible

/-!
# BIH-4203: the official card of an employee of the RS Agency for confiscated property who is moved to a post not on the list but still manages confiscated property

Formalized in MH-3676.

* **Law 65/18** čl. 7 st. 3: 'Запосленима у Агенцији који обављају послове у вези са управљањем одузетом имовином издаје се легитимација.' St. 4 leaves the content and look of the card to a rulebook, not who gets it.
  Čl. 8 st. 2: 'Управљање одузетом имовином обухвата преузимање одузете имовине, складиштење и чување, процјену вриједности …, продају …, давање у закуп … и друге послове'.
* **Rulebook 100/18** čl. 2 st. 2: the card is issued to employees who do such work, 'и то директору и замјенику директора Агенције, начелнику Одјељења за управљање одузетом имовином и вишем стручном сараднику за
  управљање одузетом имовином'. Čl. 6 st. 1: 'Ималац легитимације враћа легитимацију у случају … распоређивања на радно мјесто за које се не издаје легитимација.'

**What the situation rests on.** That an employee on another post does such work. The law's definition takes in storage and keeping, and rulebook 91/20 čl. 18 st. 3 knows an official in charge of the property in store.
Which posts the Agency has is laid down in its rulebook on organisation, which is not in the corpus. If only the four posts did such work, nothing would collide (`no_collision_if_only_listed_posts`).
-/

namespace BihLaw.Findings.Bih4203

inductive Post where
  | director
  | deputyDirector
  | headOfManagement
  | seniorAssociateForManagement
  | other
  deriving Repr, DecidableEq

/-- An employee of the Agency. -/
structure Employee where
  /-- employed at the Agency, not temporarily removed from work -/
  atWork : Bool
  post : Post
  /-- does work connected with the management of confiscated property (law čl. 8 st. 2), such as storing and keeping it -/
  manages : Bool
  /-- has a card from an earlier post -/
  holder : Bool
  /-- has been moved to the present post -/
  moved : Bool

/-- Whether the employee has a card. -/
abbrev HasCard := Bool

/-- Law 65/18 čl. 7 st. 3 (quoted above). Conditions: employed at the Agency; does work connected with managing confiscated property. Complying: the employee has a card. -/
def cardForManagers : Norm Employee HasCard :=
  { source :=
      { jurisdiction := .rs, rank := .law, act := "Zakon o oduzimanju imovine koja je proistekla izvršenjem krivičnog djela",
        gazette := "Službeni glasnik Republike Srpske 65/18", article := "čl. 7 st. 3" }
    scope := fun s => s.atWork = true ∧ s.manages = true
    deontic := .duty fun _ c => c = true }

/-- Rulebook 100/18 čl. 6 st. 1 with čl. 2 st. 2 (quoted above). Conditions: has a card; moved to a post for which none is issued, so one outside the list, which 'и то' closes. Complying: the card is given back. -/
def giveBack : Norm Employee HasCard :=
  { source :=
      { jurisdiction := .rs, rank := .bylaw, act := "Pravilnik o sadržaju i izgledu legitimacije za zaposlene u Agenciji za upravljanje oduzetom imovinom",
        gazette := "Službeni glasnik Republike Srpske 100/18", article := "čl. 2 st. 2, čl. 6 st. 1" }
    scope := fun s => s.atWork = true ∧ s.holder = true ∧ s.moved = true ∧ s.post = .other
    deontic := .duty fun _ c => c = false }

/-- A former senior associate, moved to a post in charge of the store. -/
def witness : Employee := { atWork := true, post := .other, manages := true, holder := true, moved := true }

/-- A senior associate for the management of confiscated property is moved to another post, where they keep the confiscated property in the Agency's store. Storage and keeping is management (law čl. 8 st. 2), so the
law has them hold a card; the post is not on the rulebook's list, so the card must be given back. The rulebook ranks below the law, so no reconciling rule decides. -/
theorem conflict : GenuineConflict cardForManagers giveBack :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩,
    fun _ h => Bool.noConfusion (h.1.symm.trans h.2)⟩, unsettled_of_rank_ne (by decide) id id⟩

/-- The law is the norm to apply. -/
theorem law_prevails : PrevailsBy .superior cardForManagers giveBack :=
  ⟨.inl ⟨rfl, by decide⟩, id⟩

/-- Control: where only the four listed posts do such work, nothing collides. -/
theorem no_collision_if_only_listed_posts (s : Employee) (h : s.manages = true → s.post ≠ .other) :
    ¬ Collide cardForManagers giveBack s :=
  fun hc => h hc.1.1.2 hc.2.1.1.2.2.2

end BihLaw.Findings.Bih4203
