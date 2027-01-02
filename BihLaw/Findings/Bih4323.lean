import BihLaw.Defeasible

/-!
# BIH-4323: one household with a killed veteran, Posavina Canton

FBiH Zakon o pravima branilaca i članova njihovih porodica (33/04 to 6/26), čl. 20a (29/22): 'Djeca šehida i poginulih branilaca, rođena u braku ili u vanbračnoj zajednici, i
nakon prestanka prava na porodičnu invalidninu imaju status člana porodice poginulog branioca i ostvaruju sva druga prava propisana zakonima o dopunskim pravima branilaca i
članova njihovih porodica kantona, …'. Čl. 17 st. 1 tač. 1 asks no common household of a child born in or out of wedlock. Čl. 36: excluded persons.

Posavina Canton, Zakon o dopunskim pravima branitelja (7/09 to 14/23):

* čl. 5 st. 1 tač. f (added by 8/14): 'Ako nije drugačije propisano ovim Zakonom, da osobe koje ostvaruju pravo kao članovi obitelji, žive u zajedničkom kućanstvu sa osobom iz
  članka 2. odnosno 3. ovog Zakona.'
* čl. 6: 'Pod zajedničkim kućanstvom … smatra se zajednica života, privređivanja i trošenja ostvarenih prihoda.'
* čl. 5 st. 2: children without legal capacity 'mogu koristiti sva prava iz ovog Zakona, kao i djeca do 18 godina života' (so the age limit of tač. e does not stop them).
* čl. 1 covers 'članova obitelji poginulih, umrlih, nestalih i zatočenih branitelja'; čl. 4 tač. a asks no household of children.

**The readings.** Of tač. f: (1) its words, a household now, which nobody has with a dead person; (2) a household until the death; (3) a condition for families of living
veterans only. Of čl. 20a: the rights themselves, or the rights as the canton prescribes them (BIH-4322). The witness never lived with the father, so (1) and (2) both stop
them (`conflict`, `conflict_if_until_death`). Nothing collides on (3) (`no_collision_if_living_only`), for which speaks that čl. 1 names these families and the
rulebook on health insurance (14/20, 6/26, čl. 9) keeps data of beneficiaries 'kao članovi obitelji poginulog branitelja'; nor if čl. 20a takes over the canton's conditions
(`no_collision_if_as_prescribed`). No clause decides either question.

**The witness.** Every child of a veteran killed by 23. 12. 1996 is over 25 today, so tač. e stops all of them but those of st. 2: take one of these, so that only tač. f is left.

**Priority.** Two legal orders, no clause by which the federal law yields.
-/

namespace BihLaw.Findings.Bih4323

open BihLaw

/-- A child of a veteran who asks for a right of the cantonal law as a member of the family. -/
structure Child where
  /-- The parent was killed in the war, and the child was born in or out of wedlock. -/
  ofKilled : Bool
  benefitEnded : Bool
  /-- A ground of federal čl. 36 excludes the family. -/
  excluded : Bool
  /-- The other conditions of the cantonal law are met, the age limit included (here through čl. 5 st. 2). -/
  otherConditions : Bool
  /-- Lives now in one household with the veteran. -/
  livesTogether : Bool
  /-- Lived in one household with the veteran when the veteran died. -/
  livedTogetherAtDeath : Bool
  /-- The law provides otherwise for this right, as čl. 14, 19a st. 3 and 25 st. 4 may. -/
  otherwiseProvided : Bool

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o pravima branilaca i članova njihovih porodica"
    gazette := "Službene novine Federacije BiH 33/04, 56/05, 70/07, 9/10, 90/17, 29/22, 60/24, 6/26", article := article }

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o dopunskim pravima branitelja u Županiji Posavskoj"
    gazette := "Narodne novine Županije Posavske 7/09, 8/14, 13/20, 11/22, 14/23", article := article }

/-- Čl. 20a, read as the rights themselves. The conduct is whether the right is granted. -/
def keepsRights : Norm Child Bool :=
  { source := federal "čl. 20a"
    scope := fun s => s.ofKilled = true ∧ s.benefitEnded = true ∧ s.otherConditions = true
    exceptions := [ { source := federal "čl. 36", holds := fun s => s.excluded = true } ]
    deontic := .permission fun _ granted => granted = true }

/-- The exception in the opening words of tač. f. -/
def otherwise : Exception Child :=
  { source := cantonal "čl. 5 st. 1 tač. f ('Ako nije drugačije propisano')", holds := fun s => s.otherwiseProvided = true }

/-- Čl. 5 st. 1 tač. f with čl. 6, by its words: granted only to who lives in one household with the veteran. -/
def household : Norm Child Bool :=
  { source := cantonal "čl. 5 st. 1 tač. f"
    scope := fun _ => True
    exceptions := [otherwise]
    deontic := .duty fun s granted => granted = true → s.livesTogether = true }

/-- Tač. f read as a household until the veteran's death. -/
def householdUntilDeath : Norm Child Bool :=
  { household with deontic := .duty fun s granted => granted = true → s.livesTogether = true ∨ s.livedTogetherAtDeath = true }

/-- Witness: 32 years old, deprived of legal capacity, born out of wedlock to a veteran killed in 1994 and never in one household with him; asks for help with housing (čl. 17). -/
def witness : Child :=
  { ofKilled := true, benefitEnded := true, excluded := false, otherConditions := true, livesTogether := false
    livedTogetherAtDeath := false, otherwiseProvided := false }

theorem keeps_applies : keepsRights.applies witness := by
  refine ⟨⟨rfl, rfl, rfl⟩, ?_⟩
  intro e he
  simp only [keepsRights, List.mem_singleton] at he
  subst he
  simp [witness]

theorem household_applies : household.applies witness := by
  refine ⟨trivial, ?_⟩
  intro e he
  simp only [household, List.mem_singleton] at he
  subst he
  simp [otherwise, witness]

/-- Federal law keeps the child's rights, the canton refuses them for want of a household with the dead parent. -/
theorem conflict : GenuineConflict keepsRights household :=
  ⟨witness, ⟨keeps_applies, household_applies, true, rfl, fun h => absurd (h rfl) (by decide)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The same child is refused if a household until the death is enough. -/
theorem conflict_if_until_death : GenuineConflict keepsRights householdUntilDeath :=
  ⟨witness, ⟨keeps_applies, household_applies, true, rfl, fun h => absurd (h rfl) (by decide)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Tač. f if it is meant for the families of living veterans. -/
def householdOfLiving : Norm Child Bool :=
  { household with exceptions := [otherwise, { source := cantonal "čl. 1", holds := fun s => s.ofKilled = true }] }

/-- Control: on that reading nothing collides. -/
theorem no_collision_if_living_only (s : Child) : ¬ Collide keepsRights householdOfLiving s :=
  fun hc => hc.2.1.2 _ (List.mem_cons_of_mem _ (List.mem_singleton.mpr rfl)) hc.1.1.1

/-- Čl. 20a if it gives the rights with the conditions the canton sets. -/
def rightsAsPrescribed : Norm Child Bool :=
  { keepsRights with deontic := .permission fun s granted => granted = true ∧ s.livesTogether = true }

/-- Control: on that reading nothing collides. -/
theorem no_collision_if_as_prescribed (s : Child) : ¬ Collide rightsAsPrescribed household s :=
  fun ⟨_, _, _, hp, hn⟩ => hn fun _ => hp.2

end BihLaw.Findings.Bih4323
