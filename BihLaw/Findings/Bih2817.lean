import BihLaw.Findings.Bih3398

/-!
# BIH-2817: subsistence allowance for the widow of a demobilised veteran and none for a widower (FBiH Zakon o pravima demobiliziranih branilaca čl. 19 st. 4, 5) vs no different treatment by sex in social protection (state Zakon o zabrani diskriminacije čl. 2, 6)

Formalized in MH-2685, decided like BIH-2707. The result rests on the two open terms of čl. 5 of the state law.

**The entity law orders a refusal; two inferences.**
* 'Supruga' is the wife only. The act writes 'bračni partner' where it means both (čl. 3), and has no clause that its nouns stand for both sexes; the law on the control of legality (82/09 čl. 19) has one. If 'supruga' covered a husband,
  nothing would collide (`no_collision_if_husbands_covered`).
* The service may not go beyond the law. Family members have the rights 'pod uslovima utvrđenim ovim zakonom' (čl. 4), and the allowance 'pripada' to those who meet the conditions (čl. 24). The service decides by the Zakon o upravnom
  postupku (čl. 53), whose čl. 4 st. 1 binds it to decide 'na osnovu zakona i drugih propisa'; what is paid without a right is returned (čl. 28). Here the law is silent on the widower, where čl. 20 of the other veterans' law gave him an
  age. If the law only gave rights and ordered no refusal, nothing would collide (`no_collision_if_only_a_right`).

**No other way for the widower.** Čl. 19 st. 1 to 3 and čl. 20 are for the veterans themselves; čl. 19 st. 6 leaves to the cantons the 'supruga' under 57 only. Čl. 26 st. 2 excludes a transfer of the veteran's own right.

**Priority.** Two legal orders, so neither *specialis* nor *posterior* reaches across. The entity law has no clause that it gives way to another law: čl. 53 is on the procedure. ZZD čl. 24 st. 1 puts the state law first 'u postupcima po
ovom zakonu'; a decision on the allowance is no such proceeding.

**ZZD čl. 5.** Tač. a needs 'privremene posebne mjere' and names 'žene'; čl. 19 is not called temporary. Tač. g is on rights from family relations. Both are given their widest reach: the exception `proportionate` supposes that the measure
falls under the list.

**Text.** Čl. 19 st. 4 and 5 were added by 29/22. 59/26 changes only how the income limit is measured, from 1. 1. 2027; the limit is the same for both spouses, so the fact `withinIncomeLimit` stands for either text.

**Modelling choices.** Who acts: the municipal service (čl. 23), on the claims of a widow and a widower of demobilised veterans who are alike but for their sex. Neither is a veteran.
-/

namespace BihLaw.Findings.Bih2817

open BihLaw BihLaw.Findings.Bih3398

/-- What the widow and the widower have in common; both claim the allowance. -/
structure TwoSpouses where
  /-- 'na dan podnošenja zahtjeva ima navršenih … godina života' -/
  age : Nat
  /-- The deceased was a 'povratnik u entitet Republika Srpska ili Brčko Distrikt BiH'. -/
  returnee : Bool
  /-- 'ne ostvaruje mjesečne prihode u iznosu većem od 50% minimalne penzije' -/
  withinIncomeLimit : Bool
  /-- Months the deceased belonged to the Oružane snage. -/
  monthsServed : Nat
  deriving Repr

/-- Who is given the allowance. -/
structure Granted where
  widow : Bool
  widower : Bool
  deriving Repr

def veteransSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o pravima demobiliziranih branilaca i članova njihovih porodica",
    gazette := "Službene novine Federacije BiH 54/19, 29/22, 81/23, 60/24, 59/26", article := article }

/-- The conditions of čl. 19 but for the word 'supruga'. St. 5: 57 years; st. 4: 'bez obzira na godine života' where the deceased was a returnee; both: income within the limit and 'umrli bio pripadnik Oružanih snaga najmanje 12
mjeseci'. -/
def conditions (s : TwoSpouses) : Prop :=
  (57 ≤ s.age ∨ s.returnee = true) ∧ s.withinIncomeLimit = true ∧ 12 ≤ s.monthsServed

/-- Čl. 19 st. 4 and 5: 'Pravo na novčanu egzistencijalnu naknadu može ostvariti supruga umrlog demobiliziranog branioca …'. The allowance is given to the wife who meets the conditions and to no other surviving spouse. The two are
surviving spouses of demobilised veterans by the situation type. -/
def wivesOnly : Norm TwoSpouses Granted :=
  { source := veteransSource "čl. 19 st. 4 i 5"
    enacted := 20220422
    scope := fun _ => True
    deontic := .duty fun s c => (c.widow = true ↔ conditions s) ∧ c.widower = false }

/-- ZZD čl. 2 st. 1: 'svako različito postupanje uključujući svako isključivanje, ograničavanje ili davanje prednosti … spola'; st. 2: 'primjenjuje se na sve javne organe'; čl. 6: 'općinskih institucija i tijela', tač. c 'socijalne
naknade'. Two claimants alike but for their sex are treated alike; every case of the situation type is such a pair. Exceptions: čl. 5, both sentences. -/
def equalTreatment : Norm TwoSpouses Granted :=
  { source := stateSource "čl. 2 st. 1 i 2, čl. 6 tač. c"
    enacted := 20090805
    scope := fun _ => True
    exceptions := [{ source := stateSource "čl. 5", holds := fun s => (justified TwoSpouses).Holds s },
      { source := stateSource "čl. 5 tač. a do h", holds := fun s => (proportionate TwoSpouses).Holds s }]
    deontic := .duty fun _ c => c.widow = c.widower }

/-- Both 60 years old and without income; the deceased served 24 months each and were no returnees. -/
def witness : TwoSpouses := { age := 60, returnee := false, withinIncomeLimit := true, monthsServed := 24 }

theorem witness_conditions : conditions witness := ⟨Or.inl (by decide), rfl, by decide⟩

/-- The collision in every case in which the conditions are met, unless one of the exceptions of čl. 5 holds. -/
theorem collide (s : TwoSpouses) (hs : conditions s) (h1 : ¬ (justified TwoSpouses).Holds s) (h2 : ¬ (proportionate TwoSpouses).Holds s) :
    Collide wivesOnly equalTreatment s := by
  refine ⟨Norm.applies_of_no_exceptions rfl trivial, ⟨trivial, ?_⟩, ?_⟩
  · intro e he hh
    simp only [equalTreatment, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl
    · exact h1 hh
    · exact h2 hh
  · intro c ⟨⟨hw, hm⟩, heq⟩
    have heq' : c.widow = c.widower := heq
    exact Bool.noConfusion ((hw.2 hs).symm.trans (heq'.trans hm))

/-- The witness in words: a widow and a widower of demobilised veterans, both 60, without income, claim the allowance from the municipal service; each of the deceased had served 24 months. Čl. 19 st. 5 gives it to her, and no provision
gives it to him. The state law binds the municipal service and forbids it to treat them differently because of sex, unless a court finds the difference justified or proportionate under čl. 5. Whatever the service decides breaks one of the
two laws. -/
theorem conflict (h1 : ¬ (justified TwoSpouses).Holds witness) (h2 : ¬ (proportionate TwoSpouses).Holds witness) :
    GenuineConflict wivesOnly equalTreatment :=
  ⟨witness, collide witness witness_conditions h1 h2, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- Where the widow has no right under čl. 19 either (under 57 and no returnee, too much income, too short a service), both are refused and nothing collides. -/
theorem no_collision_without_conditions (s : TwoSpouses) (h : ¬ conditions s) : ¬ Collide wivesOnly equalTreatment s :=
  fun hc => hc.2.2 ⟨false, false⟩ ⟨⟨⟨fun k => Bool.noConfusion k, fun k => absurd k h⟩, rfl⟩, rfl⟩

/-- If a court finds the difference justified, nothing collides. -/
theorem no_collision_if_justified (s : TwoSpouses) (h : (justified TwoSpouses).Holds s) : ¬ Collide wivesOnly equalTreatment s :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_self _ _, h⟩

/-- If the measure falls under the list of čl. 5 and is proportionate, nothing collides. -/
theorem no_collision_if_proportionate (s : TwoSpouses) (h : (proportionate TwoSpouses).Holds s) : ¬ Collide wivesOnly equalTreatment s :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_of_mem _ (List.mem_cons_self _ _), h⟩

/-- A reading not taken: 'supruga' stands for the husband too. -/
def husbandsCovered : Norm TwoSpouses Granted :=
  { wivesOnly with deontic := .duty fun s c => (c.widow = true ↔ conditions s) ∧ (c.widower = true ↔ conditions s) }

theorem no_collision_if_husbands_covered (s : TwoSpouses) : ¬ Collide husbandsCovered equalTreatment s := by
  intro ⟨_, _, hc⟩
  by_cases h : conditions s
  · exact hc ⟨true, true⟩ ⟨⟨⟨fun _ => h, fun _ => rfl⟩, ⟨fun _ => h, fun _ => rfl⟩⟩, rfl⟩
  · exact hc ⟨false, false⟩ ⟨⟨⟨fun k => Bool.noConfusion k, fun k => absurd k h⟩, ⟨fun k => Bool.noConfusion k, fun k => absurd k h⟩⟩, rfl⟩

/-- A reading not taken: čl. 19 only gives the wife a right and orders no refusal of the husband. -/
def onlyARight : Norm TwoSpouses Granted :=
  { wivesOnly with deontic := .duty fun s c => conditions s → c.widow = true }

/-- On that reading a service that gives the allowance to both honours both laws. -/
theorem no_collision_if_only_a_right (s : TwoSpouses) : ¬ Collide onlyARight equalTreatment s :=
  fun hc => hc.2.2 ⟨true, true⟩ ⟨fun _ => rfl, rfl⟩

end BihLaw.Findings.Bih2817
