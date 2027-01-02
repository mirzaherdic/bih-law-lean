import BihLaw.Findings.Bih3398

/-!
# BIH-4481: supplement for the third child of a lone parent, divorced or never married, Zapadnohercegovački kanton

* ZZ: Županija Zapadnohercegovačka, Zakon o zaštiti obitelji s djecom (22/22, 14/23, 2/25). Čl. 15 st. 1: 'a) da roditelji djeteta … imaju prebivalište na području Županije najmanje tri godine prije
  podnošenja zahtjeva, b) da prvo, drugo i dijete za koje se podnosi zahtjev žive u zajedničkom kućanstvu s roditeljima na području Županije, c) da dijete nije smješteno …'. St. 2: one of the parents may
  have lived there for less than three years, with proof of no earlier rights. St. 3: a first or second child who left the household for a good reason does no harm. St. 4: 'u slučaju razvoda braka
  roditelja, uvjet prebivališta u Županiji, odnosno zajedničkog kućanstva, traži se samo za roditelja kojem je odlukom suda ili tijela skrbništva povjerena skrb nad djetetom i s kojim dijete živi'.
  Čl. 17 st. 3 repeats the difference for the time after the grant, the instruction (24/22 čl. 5 st. 5, 6 st. 4) for the proof.
* ZZD: state Zakon o zabrani diskriminacije (59/09, 66/16), čl. 2, 5, 6.

**The two parents are alike.** Each has the child by decision of a court, which decides with whom a child lives whether or not its parents were married (FBiH Porodični zakon čl. 142 st. 1, 2: 'Ako roditelji ne žive u
porodičnoj zajednici'). They differ only in that one was married.

**The cantonal law orders a refusal.** The right is had 'pod uvjetima … utvrđenim ovim Zakonom' (čl. 10 st. 2), and a centre that lets a person use a right that does not belong to them is fined (čl. 50 st. 1 b). If it only
gave a right, nothing would collide (`no_collision_if_only_a_right`).

**'Roditelji' are both parents.** St. 4 frees the divorced parent from the conditions on the other one, which would be needless if they bound the caring parent alone; and čl. 30 st. 5 frees 'samohrane majke' by name
where the law wants that. An inference; other reading, also by analogy to st. 4: `no_collision_if_caring_parent_only`.

**The ground.** Čl. 2 st. 1 ZZD does not name marital status. It ends with 'svaka druga okolnost koja ima za svrhu ili posljedicu da bilo kojem licu onemogući … ostvarivanje na ravnopravnoj osnovi, prava'. Whether never
having been married is one is left to the court (`marriageHistory`).

**Čl. 5 ZZD.** Both sentences are exceptions and open terms, as in BIH-2817. Tač. g (rights from family relations, 'pogodovanju braka') is given its widest reach: `proportionate` supposes that the measure falls under the list.

**Priority.** Two legal orders. ZZD čl. 24 st. 1 puts the state law first 'u postupcima po ovom zakonu'; a decision on the supplement is no such proceeding.
-/

namespace BihLaw.Findings.Bih4481

open BihLaw BihLaw.Findings.Bih3398

/-- What two lone parents have in common: one is divorced, the other was never married. Each has three children from one relationship, the third under seven, has the care of them by decision of a court,
lives with them in the canton, and claims the supplement for the third. -/
structure TwoParents where
  /-- Full months of the claimant's residence in the canton before the claim. -/
  ownMonths : Nat
  /-- Months of the other parent's residence in the canton; 0 if they have none there. -/
  otherMonths : Nat
  /-- The other parent has proof of no rights to family support in the last three years at the earlier residence (ZZ čl. 15 st. 2). -/
  otherProof : Bool
  /-- The other parent lives in the household too. -/
  otherInHousehold : Bool
  /-- The first and the second child live in the household, or left it for a reason of ZZ čl. 15 st. 3. -/
  olderChildrenHome : Bool
  /-- The third child is placed at the canton's cost (ZZ čl. 15 st. 1 c). -/
  placed : Bool

/-- Who is given the supplement. -/
structure Granted where
  divorced : Bool
  neverMarried : Bool

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o zaštiti obitelji s djecom"
    gazette := "Narodne novine Županije Zapadnohercegovačke 22/22, 14/23, 2/25", article := article }

/-- The conditions on the claimant and the children (ZZ čl. 15 st. 1 a to c, 3). -/
def ownConditions (s : TwoParents) : Prop := 36 ≤ s.ownMonths ∧ s.olderChildrenHome = true ∧ s.placed = false

/-- The conditions on the other parent (ZZ čl. 15 st. 1 a, b, 2): residence in the canton, for three years or with the proof of st. 2, and the common household. -/
def otherConditions (s : TwoParents) : Prop :=
  (36 ≤ s.otherMonths ∨ (0 < s.otherMonths ∧ s.otherProof = true)) ∧ s.otherInHousehold = true

/-- ZZ čl. 15 st. 1 to 4 (quoted above): the divorced parent has the supplement on the conditions about themselves and the children, the other one only if the other parent meets theirs too. A claimant who has lived in the
canton for less than three years (st. 2) is left out of both norms. -/
def supplement : Norm TwoParents Granted :=
  { source := cantonal "čl. 15 st. 1, 2, 3, 4"
    enacted := 20220810
    scope := fun s => 36 ≤ s.ownMonths
    deontic := .duty fun s c => (c.divorced = true ↔ ownConditions s) ∧ (c.neverMarried = true ↔ ownConditions s ∧ otherConditions s) }

/-- `Holds`: never having been married to the other parent is such a circumstance. -/
def marriageHistory : OpenTerm TwoParents :=
  { term := "svaka druga okolnost koja ima za svrhu ili posljedicu da bilo kojem licu onemogući ili ugrožava priznavanje, uživanje ili ostvarivanje na ravnopravnoj osnovi, prava i sloboda"
    source := stateSource "čl. 2 st. 1"
    decidedBy := "the court in the suit of čl. 12"
    why := "the list of grounds is open and does not name marital or family status" }

/-- ZZD čl. 2 st. 1: 'svako različito postupanje uključujući svako isključivanje, ograničavanje ili davanje prednosti'; st. 2: 'primjenjuje se na sve javne organe'; čl. 6: 'javnih tijela na nivou … kantona', 'općinskih
institucija i tijela', tač. c 'socijalne naknade'. Condition: the circumstance in which the two differ is a ground. Exceptions: čl. 5, both sentences. Compliant: both are treated alike. -/
def equalTreatment : Norm TwoParents Granted :=
  { source := stateSource "čl. 2 st. 1 i 2, čl. 6 tač. c"
    enacted := 20090805
    scope := fun s => 36 ≤ s.ownMonths ∧ marriageHistory.Holds s
    exceptions := [{ source := stateSource "čl. 5", holds := fun s => (justified TwoParents).Holds s },
      { source := stateSource "čl. 5 tač. a do h", holds := fun s => (proportionate TwoParents).Holds s }]
    deontic := .duty fun _ c => c.divorced = c.neverMarried }

/-- Each has lived in the canton for five years with the three children; the other parent lives in Zagreb. -/
def witness : TwoParents :=
  { ownMonths := 60, otherMonths := 0, otherProof := false, otherInHousehold := false, olderChildrenHome := true, placed := false }

/-- The collision wherever the claimant meets the conditions and the other parent does not, if the ground counts and neither exception of čl. 5 holds. -/
theorem collide (s : TwoParents) (ho : ownConditions s) (hn : ¬ otherConditions s) (hg : marriageHistory.Holds s)
    (h1 : ¬ (justified TwoParents).Holds s) (h2 : ¬ (proportionate TwoParents).Holds s) : Collide supplement equalTreatment s := by
  refine ⟨Norm.applies_of_no_exceptions rfl ho.1, ⟨⟨ho.1, hg⟩, ?_⟩, ?_⟩
  · intro e he hh
    simp only [equalTreatment, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl
    · exact h1 hh
    · exact h2 hh
  · intro c ⟨⟨hd, hm⟩, heq⟩
    have heq' : c.divorced = c.neverMarried := heq
    exact hn (hm.1 (heq'.symm.trans (hd.2 ho))).2

/-- The witness in words: two mothers of three children, each with the care of them by decision of a court, live with them in Grude for five years; the father lives in Zagreb. The divorced one has the supplement for
the third child, the one who was never married does not. The state law binds the centre and forbids the difference, if never having been married is a ground and a court finds the difference neither justified nor
proportionate under čl. 5. Whatever the centre decides breaks one of the two laws. -/
theorem conflict (hg : marriageHistory.Holds witness) (h1 : ¬ (justified TwoParents).Holds witness) (h2 : ¬ (proportionate TwoParents).Holds witness) :
    GenuineConflict supplement equalTreatment :=
  ⟨witness, collide witness ⟨by decide, rfl, rfl⟩ (fun h => Bool.noConfusion h.2) hg h1 h2, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- Where the other parent meets the conditions too, both claimants have the supplement. -/
theorem no_collision_if_other_parent_qualifies (s : TwoParents) (h : ownConditions s) (ho : otherConditions s) : ¬ Collide supplement equalTreatment s :=
  fun hc => hc.2.2 ⟨true, true⟩ ⟨⟨⟨fun _ => h, fun _ => rfl⟩, ⟨fun _ => ⟨h, ho⟩, fun _ => rfl⟩⟩, rfl⟩

/-- If marital history is no ground of ZZD čl. 2, that law does not speak. -/
theorem no_collision_if_no_ground (s : TwoParents) (h : ¬ marriageHistory.Holds s) : ¬ Collide supplement equalTreatment s :=
  fun hc => h hc.2.1.1.2

/-- If a court finds the difference justified, nothing collides. -/
theorem no_collision_if_justified (s : TwoParents) (h : (justified TwoParents).Holds s) : ¬ Collide supplement equalTreatment s :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_self _ _, h⟩

/-- If the measure falls under the list of čl. 5 and is proportionate, nothing collides. -/
theorem no_collision_if_proportionate (s : TwoParents) (h : (proportionate TwoParents).Holds s) : ¬ Collide supplement equalTreatment s :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_of_mem _ (List.mem_cons_self _ _), h⟩

/-- A reading not taken: where the parents live apart, 'roditelji' is the one who has the care, or st. 4 is extended to parents who were never married. -/
def caringParentOnly : Norm TwoParents Granted :=
  { supplement with deontic := .duty fun s c => (c.divorced = true ↔ ownConditions s) ∧ (c.neverMarried = true ↔ ownConditions s) }

theorem no_collision_if_caring_parent_only (s : TwoParents) : ¬ Collide caringParentOnly equalTreatment s := by
  intro ⟨_, _, hc⟩
  by_cases h : ownConditions s
  · exact hc ⟨true, true⟩ ⟨⟨⟨fun _ => h, fun _ => rfl⟩, ⟨fun _ => h, fun _ => rfl⟩⟩, rfl⟩
  · exact hc ⟨false, false⟩ ⟨⟨⟨fun k => Bool.noConfusion k, fun k => absurd k h⟩, ⟨fun k => Bool.noConfusion k, fun k => absurd k h⟩⟩, rfl⟩

/-- A reading not taken: čl. 15 only gives rights and orders no refusal. -/
def onlyARight : Norm TwoParents Granted :=
  { supplement with deontic := .duty fun s c => ownConditions s → c.divorced = true }

/-- On that reading a centre that gives the supplement to both honours both laws. -/
theorem no_collision_if_only_a_right (s : TwoParents) : ¬ Collide onlyARight equalTreatment s :=
  fun hc => hc.2.2 ⟨true, true⟩ ⟨fun _ => rfl, rfl⟩

end BihLaw.Findings.Bih4481
