import BihLaw.Defeasible

/-!
# BIH-4203, cross-check (MH-3944)

Second formalization, written without reading `BihLaw.Findings.Bih4203` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim in MH-3944 and the texts in
`corpus/rs/zakon-o-oduzimanju-imovine-koja-je-proistekla-izvrsenjem-krivicnog-djela/` (65/18) and
`corpus/rs/pravilnik-o-sadrzaju-i-izgledu-legitimacije-za-zaposlene-u-agenciji-za-upravljanje-oduzetom-imovinom/` (100/18).

**The texts.** The law:

* čl. 7 st. 3: "Запосленима у Агенцији који обављају послове у вези са управљањем одузетом имовином издаје се
  легитимација." The work decides, not the post.
* čl. 7 st. 4: the minister's rulebook lays down "садржај и изглед легитимације", not who gets one.
* čl. 8 st. 2: management covers taking over, storing, valuing, selling, letting, returning "и друге послове".

The rulebook:

* čl. 2 st. 2: "Легитимација се издаје запосленима који обављају послове у вези са управљањем одузетом имовином у
  Агенцији, и то директору и замјенику директора Агенције, начелнику Одјељења за управљање одузетом имовином и вишем
  стручном сараднику за управљање одузетом имовином". "И то" introduces a full list, not examples.
* čl. 6 st. 1: "Ималац легитимације враћа легитимацију у случају … распоређивања на радно мјесто за које се не издаје
  легитимација."
* čl. 8 st. 3: a card given back on such a move is destroyed.

**What complying with the law means.** The employee has a card while doing the work: the duty is put in the present and
tied to the work, and the card proves the holder's capacity during it (rulebook čl. 2 st. 1 and 3). The reading on which
one issue, before the move, is enough for good is a control (`no_conflict_if_one_issue_suffices`); it does not help an
employee who starts on such a post (`conflict_new_employee`).
-/

namespace BihLaw.Findings.Bih4203CrossCheck

open BihLaw

/-- One employee of the Agency, after the last assignment to a post. -/
structure Situation where
  /-- "запослени у Агенцији" -/
  employedByAgency : Bool
  /-- "обављају послове у вези са управљањем одузетом имовином" (law čl. 7 st. 3, 8 st. 2) -/
  doesManagementWork : Bool
  /-- the present post is one of the four of rulebook čl. 2 st. 2 -/
  postOnList : Bool
  /-- "ималац легитимације": a card was issued on an earlier post -/
  holder : Bool
  /-- "распоређивања на радно мјесто": moved to the present post -/
  reassigned : Bool

/-- What is done about the card after the assignment. -/
structure Handling where
  /-- the earlier card is given back -/
  givenBack : Bool
  /-- a card is issued for the work on the present post -/
  issuedNow : Bool

/-- The employee has a card while working on the present post. -/
def HasCard (s : Situation) (c : Handling) : Prop :=
  c.issuedNow = true ∨ (s.holder = true ∧ c.givenBack = false)

def LawScope (s : Situation) : Prop :=
  s.employedByAgency = true ∧ s.doesManagementWork = true

/-- čl. 6 st. 1 with čl. 2 st. 2: a holder moved to a post that is not on the list. -/
def BylawScope (s : Situation) : Prop :=
  s.employedByAgency = true ∧ s.holder = true ∧ s.reassigned = true ∧ s.postOnList = false

def lawSource : Source :=
  { jurisdiction := .rs, rank := .law,
    act := "Zakon o oduzimanju imovine koja je proistekla izvršenjem krivičnog djela",
    gazette := "Službeni glasnik Republike Srpske 65/18", article := "čl. 7 st. 3" }

def bylawSource : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Pravilnik o sadržaju i izgledu legitimacije za zaposlene u Agenciji za upravljanje oduzetom imovinom",
    gazette := "Službeni glasnik Republike Srpske 100/18", article := "čl. 2 st. 2, čl. 6 st. 1" }

/-- čl. 7 st. 3: whoever does the work has a card for it. -/
def cardForWork : Norm Situation Handling :=
  { source := lawSource, enacted := 20180724, scope := LawScope, deontic := .duty HasCard }

/-- čl. 6 st. 1: the card is given back; čl. 2 st. 2: none is issued for a post that is not on the list. -/
def giveBackCard : Norm Situation Handling :=
  { source := bylawSource, enacted := 20181107, scope := BylawScope,
    deontic := .duty fun _ c => c.givenBack = true ∧ c.issuedNow = false }

/-- A senior associate for the management of confiscated property is moved to another post of the Agency and goes on
valuing and letting confiscated property there. -/
def witness : Situation :=
  { employedByAgency := true, doesManagementWork := true, postOnList := false, holder := true, reassigned := true }

theorem unsettled (a b : Norm Situation Handling) (ha : a.source = lawSource) (hb : b.source = bylawSource)
    (hya : ¬ a.yields b.source) (hyb : ¬ b.yields a.source) : ¬ Settled a b ∧ ¬ Settled b a :=
  unsettled_of_rank_ne (by rw [ha, hb]; decide) hya hyb

/-- The witness does the work of čl. 7 st. 3, so must have a card; the post is not on the list, so the card goes back and
no other is issued. -/
theorem conflict : GenuineConflict cardForWork giveBackCard := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, ?_⟩,
    unsettled _ _ rfl rfl (fun h => h) (fun h => h)⟩
  intro c ⟨h1, hback, hnow⟩
  cases h1 with
  | inl h => exact Bool.noConfusion (Eq.trans h.symm hnow)
  | inr h => exact Bool.noConfusion (Eq.trans hback.symm h.2)

/-! ## Controls -/

/-- čl. 2 st. 2 alone: no card is issued for a post that is not on the list. -/
def onlyListedPosts : Norm Situation Handling :=
  { source := bylawSource, enacted := 20181107,
    scope := fun s => s.employedByAgency = true ∧ s.postOnList = false,
    deontic := .duty fun _ c => c.issuedNow = false }

/-- An employee who starts on such a post and never had a card meets the same conflict, without čl. 6. -/
theorem conflict_new_employee : GenuineConflict cardForWork onlyListedPosts := by
  refine ⟨{ witness with holder := false, reassigned := false },
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ?_⟩,
    unsettled _ _ rfl rfl (fun h => h) (fun h => h)⟩
  intro c ⟨h1, hnow⟩
  cases h1 with
  | inl h => exact Bool.noConfusion (Eq.trans h.symm hnow)
  | inr h => exact Bool.noConfusion h.1

/-- The reading not taken: one issue, before the move, meets the law for good. -/
theorem no_conflict_if_one_issue_suffices :
    ¬ GenuineConflict
      { cardForWork with deontic := .duty fun s (c : Handling) => s.holder = true ∨ c.issuedNow = true }
      giveBackCard :=
  fun ⟨_, ⟨_, hb, h⟩, _⟩ => h ⟨true, false⟩ ⟨Or.inl hb.1.2.1, rfl, rfl⟩

/-- The reading not taken: "радно мјесто за које се не издаје легитимација" is a post without such work. Čl. 2 st. 2 ties
the card to four named posts, so it is not. -/
theorem no_conflict_if_post_without_work :
    ¬ GenuineConflict cardForWork
      { giveBackCard with scope := fun s => BylawScope s ∧ s.doesManagementWork = false } :=
  fun ⟨_, ⟨ha, hb, _⟩, _⟩ => Bool.noConfusion (Eq.trans hb.1.2.symm ha.1.2)

/-- On a listed post nothing is given back. -/
theorem no_collision_on_listed_post (s : Situation) (h : s.postOnList = true) :
    ¬ Collide cardForWork giveBackCard s :=
  fun hc => Bool.noConfusion (Eq.trans h.symm hc.2.1.1.2.2.2)

end BihLaw.Findings.Bih4203CrossCheck
