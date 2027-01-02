import BihLaw.Findings.Bih3398

/-!
# BIH-4371: permanent allowance, a woman counts as unable to work over 60, a man over 65 (SBK Zakon o socijalnoj zaštiti čl. 27 tač. 2) vs no different treatment by sex in social aid (state Zakon o zabrani diskriminacije čl. 2, 6)

Formalized in MH-3777, decided like BIH-2707. The result rests on the two open terms of čl. 5 of the state law.

**The cantonal law orders a refusal.** Čl. 26 st. 1: persons have the right 'pod sljedećim uvjetima: 1. ako su nesposobni za rad, odnosno spriječeni u ostvarivanju prava na rad'; čl. 27 says who counts as such, in a list of seven points.
The centre decides (čl. 167 st. 1) by the Zakon o upravnom postupku (čl. 11), whose čl. 4 st. 1 binds it to decide 'na osnovu zakona i drugih propisa', and the right lasts 'dok za to postoje uvjeti' (čl. 170). No provision lets it give
the allowance without the conditions. This is an inference; `no_collision_if_only_a_right` shows the other reading.

**'Starija od 60 godina'** is read as past the 60th birthday. If it meant 61 completed years (and 66 for him), only the edges of the band would move; the witness is 62.

**The federal law** 36/99 čl. 23 tač. 2 has one age, 65, for both. With one age for both nothing collides (`no_collision_with_one_age`): the difference is the canton's own.

**Priority.** Two legal orders, so neither *specialis* nor *posterior* reaches across. The cantonal law has no clause that it gives way to another law: čl. 11 is on the procedure. ZZD čl. 24 st. 1 puts the state law first 'u postupcima po
ovom zakonu'; a decision on the allowance is no such proceeding.

**ZZD čl. 5.** Tač. a needs 'privremene posebne mjere'; čl. 27 is not called temporary. Tač. d speaks of an age 'kao uslov za penzionisanje'; the allowance is no pension. Both are given their widest reach: the exception `proportionate`
supposes that the measure falls under the list.

**Text.** The amending law 2/06 was not found. No later law replaced čl. 26 and 27, so it may have changed them: proved as the text stands.

**Modelling choices.** Who acts: the centre for social work, on the claims of a woman and a man who are alike but for their sex. Pregnancy and childbirth (čl. 27 tač. 3) are outside the situation.
-/

namespace BihLaw.Findings.Bih4371

open BihLaw BihLaw.Findings.Bih3398

/-- What the woman and the man have in common; both claim the permanent allowance. -/
structure TwoClaimants where
  /-- completed years -/
  age : Nat
  /-- A point of čl. 27 that does not depend on sex: tač. 1 (70% disability), 4 (care of a child under one), 5 (child or pupil), 6 (lasting developmental difficulties), 7 (care of a disabled or gravely ill family member). -/
  otherIncapacity : Bool
  /-- 'nemaju prihoda ni imovine ili ako imaju, da nije dovoljno za izdržavanje' (čl. 26 st. 1 tač. 2, čl. 30) -/
  withoutMeans : Bool
  /-- no family member bound and able to maintain them (čl. 26 st. 1 tač. 3) -/
  withoutSupport : Bool
  /-- 'samo nosioci porodice' (čl. 26 st. 2) -/
  headOfFamily : Bool
  /-- čl. 8 (convictions), čl. 26 st. 3 (another form of social protection), čl. 173 st. 1, 2 (property; property given away) -/
  barred : Bool
  deriving Repr

/-- Who is given the allowance. -/
structure Granted where
  woman : Bool
  man : Bool
  deriving Repr

def cantonalSource (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodica s djecom",
    gazette := "Službene novine Srednjobosanskog kantona 10/05 (prečišćeni tekst), 2/06, 3/18, 9/22, 4/23, 9/25, 1/26, 4/26", article := article }

/-- Čl. 26 st. 1 and 2 with čl. 27, for a person who counts as unable to work by age from `limit` on. -/
def conditions (limit : Nat) (s : TwoClaimants) : Prop :=
  (limit ≤ s.age ∨ s.otherIncapacity = true) ∧ s.withoutMeans = true ∧ s.withoutSupport = true ∧ s.headOfFamily = true

/-- Čl. 26 and 27: the allowance is given to the one who meets the conditions and to no other, with the age `w` for the woman and `m` for the man. Exceptions: čl. 8, 26 st. 3, 173 st. 1 and 2. -/
def allowanceWith (w m : Nat) : Norm TwoClaimants Granted :=
  { source := cantonalSource "čl. 26 st. 1 i 2, čl. 27 tač. 2"
    scope := fun _ => True
    exceptions := [{ source := cantonalSource "čl. 8, čl. 26 st. 3, čl. 173 st. 1 i 2", holds := fun s => s.barred = true }]
    deontic := .duty fun s c => (c.woman = true ↔ conditions w s) ∧ (c.man = true ↔ conditions m s) }

/-- Čl. 27 tač. 2: 'žena starija od 60 godina i muškarac stariji od 65 godina'. -/
def allowance : Norm TwoClaimants Granted := allowanceWith 60 65

/-- ZZD čl. 2 st. 1: 'svako različito postupanje uključujući svako isključivanje, ograničavanje ili davanje prednosti … spola'; st. 2: 'primjenjuje se na sve javne organe'; čl. 6: 'svih javnih tijela na nivou … kantona' and 'pravnih lica
s javnim ovlaštenjima', tač. c 'socijalnu pomoć'. Two claimants alike but for their sex are treated alike; every case of the situation type is such a pair. Exceptions: čl. 5, both sentences. -/
def equalTreatment : Norm TwoClaimants Granted :=
  { source := stateSource "čl. 2 st. 1 i 2, čl. 6 tač. c"
    enacted := 20090805
    scope := fun _ => True
    exceptions := [{ source := stateSource "čl. 5", holds := fun s => (justified TwoClaimants).Holds s },
      { source := stateSource "čl. 5 tač. a do h", holds := fun s => (proportionate TwoClaimants).Holds s }]
    deontic := .duty fun _ c => c.woman = c.man }

/-- Both 62 years old, healthy, living alone, without income, property or relatives who could help. -/
def witness : TwoClaimants :=
  { age := 62, otherIncapacity := false, withoutMeans := true, withoutSupport := true, headOfFamily := true, barred := false }

/-- The witness in words: a woman and a man, both 62, healthy, each living alone without income or relatives who can help, claim the permanent allowance from the same centre. Čl. 27 counts her as unable to work by her age and not him, and
no other point covers either. The state law binds the centre and forbids it to treat them differently because of sex, unless a court finds the difference justified or proportionate under čl. 5. Whatever the centre decides breaks one of
the two laws. -/
theorem conflict (h1 : ¬ (justified TwoClaimants).Holds witness) (h2 : ¬ (proportionate TwoClaimants).Holds witness) :
    GenuineConflict allowance equalTreatment := by
  refine ⟨witness, ⟨⟨trivial, ?_⟩, ⟨trivial, ?_⟩, ?_⟩, unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  · intro e he hh
    simp only [allowance, allowanceWith, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    exact Bool.noConfusion hh
  · intro e he hh
    simp only [equalTreatment, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl
    · exact h1 hh
    · exact h2 hh
  · intro c ⟨⟨hw, hm⟩, heq⟩
    have hwoman : c.woman = true := hw.2 ⟨Or.inl (by decide), rfl, rfl, rfl⟩
    have heq' : c.woman = c.man := heq
    have hno : ¬ conditions 65 witness := by simp [conditions, witness]
    exact hno (hm.1 (heq' ▸ hwoman))

/-! ## Controls -/

/-- Where the two meet the conditions alike, nothing collides. -/
theorem no_collision_of_iff (w m : Nat) (s : TwoClaimants) (h : conditions w s ↔ conditions m s) : ¬ Collide (allowanceWith w m) equalTreatment s := by
  intro ⟨_, _, hc⟩
  by_cases hw : conditions w s
  · exact hc ⟨true, true⟩ ⟨⟨⟨fun _ => hw, fun _ => rfl⟩, ⟨fun _ => h.1 hw, fun _ => rfl⟩⟩, rfl⟩
  · exact hc ⟨false, false⟩ ⟨⟨⟨fun k => Bool.noConfusion k, fun k => absurd k hw⟩,
      ⟨fun k => Bool.noConfusion k, fun k => absurd (h.2 k) hw⟩⟩, rfl⟩

/-- Under 60, from 65 on, or with another point of čl. 27, the cantonal law treats the two alike. -/
theorem no_collision_outside_band (s : TwoClaimants) (h : s.age < 60 ∨ 65 ≤ s.age ∨ s.otherIncapacity = true) :
    ¬ Collide allowance equalTreatment s := by
  refine no_collision_of_iff 60 65 s ?_
  have key : (60 ≤ s.age ∨ s.otherIncapacity = true) ↔ (65 ≤ s.age ∨ s.otherIncapacity = true) := by
    rcases h with h | h | h
    · exact ⟨fun k => k.elim (fun k => absurd k (Nat.not_le.2 h)) Or.inr,
        fun k => k.elim (fun k => absurd (Nat.le_trans (by decide) k) (Nat.not_le.2 h)) Or.inr⟩
    · exact ⟨fun _ => Or.inl h, fun _ => Or.inl (Nat.le_trans (by decide) h)⟩
    · exact ⟨fun _ => Or.inr h, fun _ => Or.inr h⟩
  exact and_congr key Iff.rfl

/-- With one age for both, as the 65 of the federal law 36/99 čl. 23 tač. 2, nothing collides. -/
theorem no_collision_with_one_age (n : Nat) (s : TwoClaimants) : ¬ Collide (allowanceWith n n) equalTreatment s :=
  no_collision_of_iff n n s Iff.rfl

/-- If a court finds the difference justified, nothing collides. -/
theorem no_collision_if_justified (s : TwoClaimants) (h : (justified TwoClaimants).Holds s) : ¬ Collide allowance equalTreatment s :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_self _ _, h⟩

/-- If the measure falls under the list of čl. 5 and is proportionate, nothing collides. -/
theorem no_collision_if_proportionate (s : TwoClaimants) (h : (proportionate TwoClaimants).Holds s) : ¬ Collide allowance equalTreatment s :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_of_mem _ (List.mem_cons_self _ _), h⟩

/-- The reading not taken: čl. 26 and 27 only give rights to those who meet the conditions and order no refusal of the others. -/
def onlyARight : Norm TwoClaimants Granted :=
  { allowance with deontic := .duty fun s c => (conditions 60 s → c.woman = true) ∧ (conditions 65 s → c.man = true) }

/-- On that reading a centre that gives the allowance to both honours both laws. -/
theorem no_collision_if_only_a_right (s : TwoClaimants) : ¬ Collide onlyARight equalTreatment s :=
  fun hc => hc.2.2 ⟨true, true⟩ ⟨⟨fun _ => rfl, fun _ => rfl⟩, rfl⟩

end BihLaw.Findings.Bih4371
