import BihLaw.Findings.Bih3398

/-!
# BIH-4372: family benefit of a killed civilian's spouse, for a widow at 55, for a widower at 65 (SBK Zakon o socijalnoj zaštiti čl. 112 st. 1 tač. 1) vs no different treatment by sex in social protection (state Zakon o zabrani diskriminacije čl. 2, 6)

Formalized in MH-3777, decided like BIH-2707. The result rests on the two open terms of čl. 5 of the state law.

**The cantonal law orders a refusal.** Čl. 111 st. 1: the family members have the right 'uz uvjete propisane ovim zakonom'; čl. 112 st. 1 tač. 1 gives the ages. The centre decides (čl. 130) by the Zakon o upravnom postupku (čl. 11), whose
čl. 4 st. 1 binds it to decide 'na osnovu zakona i drugih propisa'. No provision lets it give the benefit without the conditions. This is an inference; `no_collision_if_only_a_right` shows the other reading.

**All the ways to the benefit** (`commonGround`), each the same for both sexes: 'nesposobni za privređivanje' (čl. 112 st. 1 tač. 1), together with a child who has the right (st. 3), the spouse of an invalid who had the care supplement (st. 4).
Only the age differs.

**Čl. 122 st. 1 and the federal law** (added in MH-3964). The cantonal right is not for whoever 'zadovoljava kriterije za ostvarenje prava prema nekim drugim propisima'. The federal law 60/23 gives the same benefit to a widow from 50 and a
widower from 60 for deaths from 30. 4. 1991 to 14. 2. 1996 or from left-over war material (čl. 8, 34 tač. a), so by these words the widow of 57 has no cantonal benefit there. The witness is therefore a death only the cantonal law covers: a terrorist
attack after the war (čl. 103 st. 1 tač. 4, without a period). See `no_collision_for_federal_victim` in the second module.

**Priority.** Two legal orders, so neither *specialis* nor *posterior* reaches across. The cantonal law has no clause that it gives way to another law: čl. 11 is on the procedure. ZZD čl. 24 st. 1 puts the state law first 'u postupcima po
ovom zakonu'; a decision on the benefit is no such proceeding. The federal law 60/23 (čl. 34 tač. a: 50 and 60 years) keeps a difference of ten years too; the ages themselves are BIH-4354.

**ZZD čl. 5.** Tač. a needs 'privremene posebne mjere'; čl. 112 is not called temporary. It names 'žene' and 'civilne žrtve rata', but the latter include the widower as much as the widow. Tač. g is on rights from family relations. All are
given their widest reach: the exception `proportionate` supposes that the measure falls under the list.

**Text.** The amending law 2/06 was not found. No later law replaced čl. 112, so it may have changed it: proved as the text stands.

**Modelling choices.** Who acts: the centre for social work, on the claims of two surviving spouses of civilian victims of war who are alike but for their sex.
-/

namespace BihLaw.Findings.Bih4372

open BihLaw BihLaw.Findings.Bih3398

/-- What the widow and the widower have in common; both claim the benefit. -/
structure TwoSpouses where
  /-- 'navrši … godina života' -/
  age : Nat
  /-- 'nesposobni za privređivanje', found by the medical commission (čl. 132) -/
  incapable : Bool
  /-- A child of the immediate family has the right (čl. 112 st. 3). -/
  withEntitledChild : Bool
  /-- The conditions of čl. 112 st. 4: the deceased was an invalid with the care supplement, five years of common household, no work, no pension. -/
  spouseOfCaredInvalid : Bool
  /-- No right, or its end: čl. 8 and 127 (convictions), 106 (citizenship, residence), 122 (a right under another law), 126 (prison), 128 (new marriage, children neglected). -/
  barred : Bool
  deriving Repr

/-- Who is given the benefit. -/
structure Granted where
  widow : Bool
  widower : Bool
  deriving Repr

def cantonalSource (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodica s djecom",
    gazette := "Službene novine Srednjobosanskog kantona 10/05 (prečišćeni tekst), 2/06, 3/18, 9/22, 4/23, 9/25, 1/26, 4/26", article := article }

/-- The grounds that do not depend on sex. -/
def commonGround (s : TwoSpouses) : Prop := s.incapable = true ∨ s.withEntitledChild = true ∨ s.spouseOfCaredInvalid = true

/-- The age `limit`, or a common ground. -/
def conditions (limit : Nat) (s : TwoSpouses) : Prop := limit ≤ s.age ∨ commonGround s

/-- Čl. 112 st. 1 tač. 1: 'udovica kad navrši 55 godina života ili udovac kad navrši 65 godina života, a i prije … ako su nesposobni za privređivanje', with st. 3 and 4. The benefit is given to the one who meets the conditions and to no
other. The two are surviving spouses of civilian victims of war (čl. 103 st. 3, 111) by the situation type. -/
def benefitByAge : Norm TwoSpouses Granted :=
  { source := cantonalSource "čl. 112 st. 1 tač. 1"
    scope := fun _ => True
    exceptions := [{ source := cantonalSource "čl. 8, 106, 122, 126, 127, 128", holds := fun s => s.barred = true }]
    deontic := .duty fun s c => (c.widow = true ↔ conditions 55 s) ∧ (c.widower = true ↔ conditions 65 s) }

/-- ZZD čl. 2 st. 1: 'svako različito postupanje uključujući svako isključivanje, ograničavanje ili davanje prednosti … spola'; st. 2: 'primjenjuje se na sve javne organe'; čl. 6: 'svih javnih tijela na nivou … kantona' and 'pravnih lica
s javnim ovlaštenjima', tač. c 'socijalne naknade'. Two claimants alike but for their sex are treated alike; every case of the situation type is such a pair. Exceptions: čl. 5, both sentences. -/
def equalTreatment : Norm TwoSpouses Granted :=
  { source := stateSource "čl. 2 st. 1 i 2, čl. 6 tač. c"
    enacted := 20090805
    scope := fun _ => True
    exceptions := [{ source := stateSource "čl. 5", holds := fun s => (justified TwoSpouses).Holds s },
      { source := stateSource "čl. 5 tač. a do h", holds := fun s => (proportionate TwoSpouses).Holds s }]
    deontic := .duty fun _ c => c.widow = c.widower }

/-- Both 57 years old, able to earn, without a child who has the benefit; the federal law 60/23 does not cover the deaths, so čl. 122 bars neither. -/
def witness : TwoSpouses := { age := 57, incapable := false, withEntitledChild := false, spouseOfCaredInvalid := false, barred := false }

/-- The witness in words: a widow and a widower of civilians killed in a terrorist attack after the war, both 57, able to earn, whose children are grown, claim the family benefit from the centre. Čl. 112 gives it to her, who is over 55, and not to him, who is under
65. The state law binds the centre and forbids it to treat them differently because of sex, unless a court finds the difference justified or proportionate under čl. 5. Whatever the centre decides breaks one of the two laws. -/
theorem conflict (h1 : ¬ (justified TwoSpouses).Holds witness) (h2 : ¬ (proportionate TwoSpouses).Holds witness) :
    GenuineConflict benefitByAge equalTreatment := by
  refine ⟨witness, ⟨⟨trivial, ?_⟩, ⟨trivial, ?_⟩, ?_⟩, unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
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
    have hno : ¬ conditions 65 witness := by simp [conditions, commonGround, witness]
    exact hno (hm.1 (heq' ▸ hwidow))

/-! ## Controls -/

/-- Outside the ages 55 to 64, or with a ground common to both, the cantonal law treats the two alike and nothing collides. -/
theorem no_collision_outside_band (s : TwoSpouses) (h : s.age < 55 ∨ 65 ≤ s.age ∨ commonGround s) :
    ¬ Collide benefitByAge equalTreatment s := by
  intro ⟨_, _, hc⟩
  have hiff : conditions 55 s ↔ conditions 65 s := by
    unfold conditions
    rcases h with h | h | h
    · exact ⟨fun k => k.elim (fun k => absurd k (Nat.not_le.2 h)) Or.inr,
        fun k => k.elim (fun k => absurd (Nat.le_trans (by decide) k) (Nat.not_le.2 h)) Or.inr⟩
    · exact ⟨fun _ => Or.inl h, fun _ => Or.inl (Nat.le_trans (by decide) h)⟩
    · exact ⟨fun _ => Or.inr h, fun _ => Or.inr h⟩
  by_cases hw : conditions 55 s
  · exact hc ⟨true, true⟩ ⟨⟨⟨fun _ => hw, fun _ => rfl⟩, ⟨fun _ => hiff.1 hw, fun _ => rfl⟩⟩, rfl⟩
  · exact hc ⟨false, false⟩ ⟨⟨⟨fun k => Bool.noConfusion k, fun k => absurd k hw⟩,
      ⟨fun k => Bool.noConfusion k, fun k => absurd (hiff.2 k) hw⟩⟩, rfl⟩

/-- If a court finds the difference justified, nothing collides. -/
theorem no_collision_if_justified (s : TwoSpouses) (h : (justified TwoSpouses).Holds s) : ¬ Collide benefitByAge equalTreatment s :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_self _ _, h⟩

/-- If the measure falls under the list of čl. 5 and is proportionate, nothing collides. -/
theorem no_collision_if_proportionate (s : TwoSpouses) (h : (proportionate TwoSpouses).Holds s) : ¬ Collide benefitByAge equalTreatment s :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_of_mem _ (List.mem_cons_self _ _), h⟩

/-- The reading not taken: čl. 112 only gives rights to those who meet the conditions and orders no refusal of the others. -/
def onlyARight : Norm TwoSpouses Granted :=
  { benefitByAge with deontic := .duty fun s c => (conditions 55 s → c.widow = true) ∧ (conditions 65 s → c.widower = true) }

/-- On that reading a centre that gives the benefit to both honours both laws. -/
theorem no_collision_if_only_a_right (s : TwoSpouses) : ¬ Collide onlyARight equalTreatment s :=
  fun hc => hc.2.2 ⟨true, true⟩ ⟨⟨fun _ => rfl, fun _ => rfl⟩, rfl⟩

end BihLaw.Findings.Bih4372
