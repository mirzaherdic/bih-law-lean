import BihLaw.Findings.Bih3398

/-!
# BIH-2707: family benefit of a killed veteran's spouse, for a widow at 45, for a widower at 60 (FBiH Zakon o pravima branilaca čl. 20 st. 1 tač. 1) vs no different treatment by sex in social protection (state Zakon o zabrani diskriminacije čl. 2, 6)

Formalized in MH-2675. The result rests on the two open terms of čl. 5 of the state law.

**The entity law orders a refusal, it is not merely silent.** Čl. 20 st. 1: the family members 'imaju pravo na porodičnu invalidninu pod sljedećim uvjetima'. The municipal service decides on the right (čl. 38) by the Zakon o
upravnom postupku (čl. 53 st. 1), whose čl. 4 st. 1 binds it to decide 'na osnovu zakona i drugih propisa'. No provision lets it give the benefit without the conditions, so it must refuse the widower. An employer is different: the
labour law lets it give more than the law orders (BIH-3183). This is an inference; `no_collision_if_only_a_right` shows the other reading.

**All the ways to the benefit** (`commonGround`), each of them the same for both sexes: incapable of earning, or the children's right has ended (čl. 20 st. 1 tač. 1; čl. 21 st. 3); together with children who have the right (čl. 20
st. 2); under 45, capable and without children (čl. 21 st. 7). Only the age of čl. 20 st. 1 tač. 1 differs. Čl. 21a is on the spouses of deceased war invalids and is outside the situation.

**Priority.** Two legal orders, so neither *specialis* nor *posterior* reaches across. The veterans' law has no clause that it gives way to another law: čl. 53 st. 1 sends to the Zakon o upravnom postupku for the procedure only. ZZD
čl. 24 st. 1 puts the state law first 'u postupcima po ovom zakonu'; a decision on the benefit is no such proceeding.

**ZZD čl. 5.** Tač. a needs 'privremene posebne mjere' and names 'žene'; čl. 20 is not called temporary. Tač. d speaks of an age 'kao uslov za penzionisanje'; the benefit is no pension. Tač. g is on rights from family relations.
All are given their widest reach: the exception `proportionate` supposes that the measure falls under the list.

**Modelling choices.** Who acts: the municipal service, on the claims of two surviving spouses of killed, deceased or missing veterans who are alike but for their sex.
-/

namespace BihLaw.Findings.Bih2707

open BihLaw BihLaw.Findings.Bih3398

/-- What the widow and the widower have in common; both claim the benefit. -/
structure TwoSpouses where
  /-- 'godina života' -/
  age : Nat
  /-- 'trajno nesposobnim za privređivanje', found by the medical commission -/
  incapable : Bool
  /-- 'nemaju djece' (čl. 21 st. 7) -/
  noChildren : Bool
  /-- 'djeci prestalo pravo prema ovom Zakonu' -/
  childrensRightEnded : Bool
  /-- One or more children of čl. 20 st. 1 tač. 2 have the right (čl. 20 st. 2). -/
  withChildren : Bool
  /-- No right, or its end: čl. 36 st. 1 (desertion, self-inflicted wounds, convictions), čl. 37 st. 1 tač. 4 (a new marriage or union) and 5 (parental duties not carried out). -/
  barred : Bool
  deriving Repr

/-- Who is given the benefit. -/
structure Granted where
  widow : Bool
  widower : Bool
  deriving Repr

def veteransSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o pravima branilaca i članova njihovih porodica",
    gazette := "Službene novine Federacije BiH 33/04, 56/05, 70/07, 9/10, 90/17, 29/22, 60/24, 6/26", article := article }

/-- The grounds that do not depend on sex: čl. 20 st. 1 tač. 1 ('ako ih nadležna ljekarska komisija proglasi trajno nesposobnim za privređivanje, ili ako je djeci prestalo pravo'), čl. 20 st. 2 ('bez obzira na uvjete iz stava 1.
tačka 1.'), čl. 21 st. 7 ('mlađi od 45 godina i sposobni za privređivanje a nemaju djece', with or without income; only the amount differs). -/
def commonGround (s : TwoSpouses) : Prop :=
  s.incapable = true ∨ s.childrensRightEnded = true ∨ s.withChildren = true ∨
    (s.age < 45 ∧ s.incapable = false ∧ s.noChildren = true)

/-- 'udovica kada navrši 45 godina života', or a common ground. -/
def widowsConditions (s : TwoSpouses) : Prop := 45 ≤ s.age ∨ commonGround s

/-- 'udovac kada navrši 60 godina života', or a common ground. -/
def widowersConditions (s : TwoSpouses) : Prop := 60 ≤ s.age ∨ commonGround s

/-- Čl. 20 st. 1 tač. 1 and st. 2 with čl. 21 st. 7: the benefit is given to the one who meets the conditions and to no other. The two are spouses of killed, deceased or missing veterans by the situation type. Exceptions: čl. 36
and 37. -/
def benefitByAge : Norm TwoSpouses Granted :=
  { source := veteransSource "čl. 20 st. 1 tač. 1"
    enacted := 20040620
    scope := fun _ => True
    exceptions := [{ source := veteransSource "čl. 36 st. 1, čl. 37 st. 1 tač. 4 i 5", holds := fun s => s.barred = true }]
    deontic := .duty fun s c => (c.widow = true ↔ widowsConditions s) ∧ (c.widower = true ↔ widowersConditions s) }

/-- ZZD čl. 2 st. 1: 'svako različito postupanje uključujući svako isključivanje, ograničavanje ili davanje prednosti … spola'; st. 2: 'primjenjuje se na sve javne organe'; čl. 6: 'općinskih institucija i tijela', tač. c 'socijalne
naknade'. Two claimants alike but for their sex are treated alike; every case of the situation type is such a pair. Exceptions: čl. 5, both sentences. -/
def equalTreatment : Norm TwoSpouses Granted :=
  { source := stateSource "čl. 2 st. 1 i 2, čl. 6 tač. c"
    enacted := 20090805
    scope := fun _ => True
    exceptions := [{ source := stateSource "čl. 5", holds := fun s => (justified TwoSpouses).Holds s },
      { source := stateSource "čl. 5 tač. a do h", holds := fun s => (proportionate TwoSpouses).Holds s }]
    deontic := .duty fun _ c => c.widow = c.widower }

/-- Both 50 years old, capable of earning, without children, not remarried. -/
def witness : TwoSpouses :=
  { age := 50, incapable := false, noChildren := true, childrensRightEnded := false, withChildren := false, barred := false }

/-- The witness in words: a widow and a widower of killed veterans, both 50, capable of earning and without children, claim the family benefit from the municipal service. Čl. 20 gives it to her, who is over 45, and not to him, who is
under 60; čl. 21 st. 7 helps neither, since both are over 45. The state law binds the municipal service and forbids it to treat them differently because of sex, unless a court finds the difference justified or proportionate under
čl. 5. Whatever the service decides breaks one of the two laws. -/
theorem conflict (h1 : ¬ (justified TwoSpouses).Holds witness) (h2 : ¬ (proportionate TwoSpouses).Holds witness) :
    GenuineConflict benefitByAge equalTreatment := by
  refine ⟨witness, ⟨⟨trivial, ?_⟩, ⟨trivial, ?_⟩, ?_⟩, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · intro e he hh
    simp only [benefitByAge, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    exact Bool.noConfusion hh
  · intro e he hh
    simp only [equalTreatment, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl
    · exact h1 hh
    · exact h2 hh
  · intro c ⟨⟨hw, hm⟩, heq⟩
    have hwidow : c.widow = true := hw.2 (Or.inl (by decide))
    have heq' : c.widow = c.widower := heq
    have hno : ¬ widowersConditions witness := by simp [widowersConditions, commonGround, witness]
    exact hno (hm.1 (heq' ▸ hwidow))

/-! ## Controls -/

/-- Outside the ages 45 to 59, or with a ground common to both, the entity law treats the two alike and nothing collides. -/
theorem no_collision_outside_band (s : TwoSpouses) (h : s.age < 45 ∨ 60 ≤ s.age ∨ commonGround s) :
    ¬ Collide benefitByAge equalTreatment s := by
  intro ⟨_, _, hc⟩
  have hiff : widowsConditions s ↔ widowersConditions s := by
    unfold widowsConditions widowersConditions
    rcases h with h | h | h
    · exact ⟨fun k => k.elim (fun k => absurd k (Nat.not_le.2 h)) Or.inr,
        fun k => k.elim (fun k => absurd (Nat.le_trans (by decide) k) (Nat.not_le.2 h)) Or.inr⟩
    · exact ⟨fun _ => Or.inl h, fun _ => Or.inl (Nat.le_trans (by decide) h)⟩
    · exact ⟨fun _ => Or.inr h, fun _ => Or.inr h⟩
  by_cases hw : widowsConditions s
  · exact hc ⟨true, true⟩ ⟨⟨⟨fun _ => hw, fun _ => rfl⟩, ⟨fun _ => hiff.1 hw, fun _ => rfl⟩⟩, rfl⟩
  · exact hc ⟨false, false⟩ ⟨⟨⟨fun k => Bool.noConfusion k, fun k => absurd k hw⟩,
      ⟨fun k => Bool.noConfusion k, fun k => absurd (hiff.2 k) hw⟩⟩, rfl⟩

/-- If a court finds the difference justified, nothing collides. -/
theorem no_collision_if_justified (s : TwoSpouses) (h : (justified TwoSpouses).Holds s) : ¬ Collide benefitByAge equalTreatment s :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_self _ _, h⟩

/-- If the measure falls under the list of čl. 5 and is proportionate, nothing collides. -/
theorem no_collision_if_proportionate (s : TwoSpouses) (h : (proportionate TwoSpouses).Holds s) :
    ¬ Collide benefitByAge equalTreatment s :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_of_mem _ (List.mem_cons_self _ _), h⟩

/-- The reading not taken: čl. 20 only gives rights to those who meet the conditions and orders no refusal of the others. -/
def onlyARight : Norm TwoSpouses Granted :=
  { benefitByAge with
    deontic := .duty fun s c => (widowsConditions s → c.widow = true) ∧ (widowersConditions s → c.widower = true) }

/-- On that reading a service that gives the benefit to both honours both laws, and nothing collides. -/
theorem no_collision_if_only_a_right (s : TwoSpouses) : ¬ Collide onlyARight equalTreatment s :=
  fun hc => hc.2.2 ⟨true, true⟩ ⟨⟨fun _ => rfl, fun _ => rfl⟩, rfl⟩

end BihLaw.Findings.Bih2707
