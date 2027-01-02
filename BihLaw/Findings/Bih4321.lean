import BihLaw.Defeasible

/-!
# BIH-4321: the widow of a killed veteran and the child of a living one apply for one post, Posavina Canton

FBiH Zakon o pravima branilaca i članova njihovih porodica (33/04 to 6/26; **FVET**):

* čl. 28a st. 1 (29/22): 'Federalni, kantonalni, gradski organi i općinske službe za upravu …, javne ustanove i javna preduzeća čiji su osnivači Federacija, kanton,
  grad ili općina, dužni su prilikom prijema u radni odnos osigurati prednost licima iz člana 1. ovog zakona.' St. 3: they adopt the rules 'na način da se licima
  iz člana 1. ovog zakona osigura prednost'.
* čl. 1 st. 1 names 'članova porodica poginulih, umrlih i nestalih branilaca'; čl. 17 st. 1 tač. 1: 'bračni drug, djeca'. It names no family of a living veteran
  without disability. Čl. 36: persons who cannot have the rights; čl. 37 st. 1 tač. 4: a spouse's rights end with a new marriage or union.

FBiH Zakon o pravima demobiliziranih branilaca (54/19), čl. 2 st. 1: a demobilised veteran took part 'minimalno godinu dana'; čl. 3: children 'koja žive u zajedničkom
domaćinstvu sa demobiliziranim braniocem'; čl. 14 st. 1: both 'mogu ostvariti pravo na prednost prilikom zapošljavanja'; st. 2 obliges the bodies only for the veterans.

Posavina Canton, Zakon o dopunskim pravima branitelja (7/09 to 14/23), čl. 14 st. 2: cantonal and municipal bodies 'dužni su prilikom prijema u radni odnos dati prednost
neuposlenom ukoliko ispunjava tražene uvjete iz natječaja, i to slijedećim redoslijedom: -priznatom ratnom vojnom invalidu, -branitelju (dragovoljcu, veteranu, sudioniku
rata), -djetetu poginulog, odnosno umrlog branitelja, bez oba roditelja, -djetetu poginulog, odnosno umrlog branitelja, -djetetu branitelja'. The
spouse and the parents of a killed veteran are not in it.

**The witness.** Čl. 2 st. 4 of the cantonal law makes a 'dragovoljac', so a 'branitelj', of a person released after eight months by the competent body; 54/19 does not (a year).
Their child has a place in the cantonal order and no priority in federal law, which takes away the doubt that two federal priorities meet. The child is 24, in
regular schooling and lives with the parent, so čl. 5 st. 1 tač. e and f are met.

**The readings.** Priority is over whoever has no such priority in federal law. Inferences, each with its control: the order of čl. 14 st. 2 may rank only the persons it names
among themselves (`no_collision_if_order_is_internal`); čl. 28a st. 3 may leave the canton free to rank its own groups (`no_collision_if_canton_ranks`).

**Conduct.** Both duties bind 'prilikom prijema u radni odnos', so the conduct is the admission of one person; leaving the post empty is no admission.
-/

namespace BihLaw.Findings.Bih4321

open BihLaw

/-- One post; who applies and meets the conditions of the notice. -/
structure Hiring where
  /-- A cantonal or municipal body of administration. -/
  publicBody : Bool
  /-- The widow or widower of a killed veteran applies and meets the conditions. -/
  widowQualifies : Bool
  /-- A ground of FVET čl. 36 excludes her. -/
  widowExcluded : Bool
  /-- She has entered a new marriage or union. -/
  widowRemarried : Bool
  /-- The unemployed child of a living veteran (cantonal čl. 2) without disability (the family of a disabled one is in FVET čl. 1) applies, meets the conditions and those of čl. 5. -/
  childQualifies : Bool
  /-- Months the child's parent took part in the war. -/
  parentMonths : Nat
  /-- The child lives in one household with that parent. -/
  childWithParent : Bool
  /-- Somebody of an earlier group of cantonal čl. 14 st. 2 applies. -/
  earlierGroup : Bool

/-- Who is admitted. -/
inductive Admitted where
  | widow
  | child
  | other
  deriving DecidableEq

/-- The child may claim a priority under 54/19 čl. 14 st. 1 with čl. 2 and 3. -/
def Hiring.childHasFederalPriority (s : Hiring) : Prop := 12 ≤ s.parentMonths ∧ s.childWithParent = true

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o pravima branilaca i članova njihovih porodica"
    gazette := "Službene novine Federacije BiH 33/04, 56/05, 70/07, 9/10, 90/17, 29/22, 60/24, 6/26", article := article }

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o dopunskim pravima branitelja u Županiji Posavskoj"
    gazette := "Narodne novine Županije Posavske 7/09, 8/14, 13/20, 11/22, 14/23", article := article }

/-- Čl. 28a st. 1 with čl. 1 and 17: with the widow in the running, no one without a federal priority is admitted before her. -/
def widowFirst : Norm Hiring Admitted :=
  { source := federal "čl. 28a st. 1, čl. 1 st. 1, čl. 17 st. 1 tač. 1"
    scope := fun s => s.publicBody = true ∧ s.widowQualifies = true ∧ s.earlierGroup = false
    exceptions :=
      [ { source := federal "čl. 36", holds := fun s => s.widowExcluded = true },
        { source := federal "čl. 37 st. 1 tač. 4", holds := fun s => s.widowRemarried = true } ]
    deontic := .duty fun s c => c = .widow ∨ (c = .child ∧ s.childHasFederalPriority) }

/-- Čl. 14 st. 2: the child of a veteran is admitted when nobody of an earlier group applies. -/
def childFirst : Norm Hiring Admitted :=
  { source := cantonal "čl. 14 st. 2"
    scope := fun s => s.publicBody = true ∧ s.childQualifies = true ∧ s.earlierGroup = false
    deontic := .duty fun _ c => c = .child }

/-- Witness: the widow, not remarried, and the child of a volunteer released after eight months apply to a cantonal ministry; both meet the conditions. -/
def witness : Hiring :=
  { publicBody := true, widowQualifies := true, widowExcluded := false, widowRemarried := false, childQualifies := true
    parentMonths := 8, childWithParent := true, earlierGroup := false }

theorem widow_applies : widowFirst.applies witness := by
  refine ⟨⟨rfl, rfl, rfl⟩, ?_⟩
  intro e he
  simp only [widowFirst, List.mem_cons, List.mem_nil_iff, or_false] at he
  rcases he with h | h <;> subst h <;> simp [witness]

/-- The canton has the child admitted, the federal law the widow before anybody without a federal priority; there is one post. -/
theorem conflict : GenuineConflict childFirst widowFirst := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, widow_applies, ?_⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  intro c ⟨hc, hw⟩
  have hc' : c = .child := hc
  subst hc'
  rcases hw with h | h
  · cases h
  · exact absurd h.2.1 (by decide)

/-- Control: if the child has a federal priority too, federal law ranks neither and the canton may put the child first. -/
theorem no_collision_if_both_federal (s : Hiring) (h : s.childHasFederalPriority) : ¬ Collide childFirst widowFirst s :=
  fun hc => hc.2.2 .child ⟨rfl, Or.inr ⟨rfl, h⟩⟩

/-- The cantonal order if it ranks only the persons it names and is silent on others whom federal law prefers. -/
def internalOrder : Norm Hiring Admitted :=
  { childFirst with deontic := .duty fun s c => c = .child ∨ (c = .widow ∧ s.widowQualifies = true) }

/-- Control: on that reading the widow can be admitted. -/
theorem no_collision_if_order_is_internal (s : Hiring) : ¬ Collide internalOrder widowFirst s :=
  fun hc => hc.2.2 .widow ⟨Or.inr ⟨rfl, hc.2.1.1.2.1⟩, Or.inl rfl⟩

/-- Čl. 28a if its priority holds only over persons whom no law prefers, and the rules of st. 3 may rank the others. -/
def priorityOverOthers : Norm Hiring Admitted := { widowFirst with deontic := .duty fun _ c => c ≠ .other }

/-- Control: on that reading the child can be admitted. -/
theorem no_collision_if_canton_ranks (s : Hiring) : ¬ Collide childFirst priorityOverOthers s :=
  fun hc => hc.2.2 .child ⟨rfl, fun h => Admitted.noConfusion h⟩

end BihLaw.Findings.Bih4321
