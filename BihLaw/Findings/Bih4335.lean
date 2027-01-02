import BihLaw.Findings.Bih3398

/-!
# BIH-4335: care allowance for a woman over 60 and none for a man before 65 (Zeničko-dobojski kanton, Zakon o socijalnoj zaštiti čl. 30 st. 1, 2) vs no different treatment by sex in social protection (state Zakon o zabrani diskriminacije čl. 2, 6)

Formalized in MH-3748, decided like BIH-2707 and BIH-2817. The result rests on the two open terms of čl. 5 of the state law ("ZZD").

**The cantonal law** (4/25, official consolidated text).
* čl. 30 st. 1: 'Pravo na novčanu naknadu za pomoć i njegu od strane drugog lica … ostvaruju stara i nemoćna lica, pod uvjetom da im je zbog trajnih promjena u zdravstvenom stanju, prijeko potrebna pomoć i njega …, i da nemaju članove
  porodice niti srodnike koji su po zakonu obavezni da ih izdržavaju, ili ako ih imaju, da ta lica nisu u mogućnosti …'. 'Stara i nemoćna': both.
* čl. 30 st. 2: 'Starim licem … smatra se lice starije od 65 godina (muškarac), odnosno 60 godina (žena).'
* čl. 31: not placed in an institution; household income up to 50 % of the average pay; no home care; residence in the Canton. Čl. 6 st. 2: nobody who has or can have such a right under other rules.

**No other way for the man.** The federal law 36/99 čl. 26 st. 1 gives this allowance only above 65, to both sexes. The federal allowance for persons with disabilities needs 90 % of bodily damage and is open to both sexes; whoever can have it is out under
čl. 6 st. 2 (`noOtherRight`).

**The cantonal law orders a refusal.** It says who is an old person; the first-instance body decides under the law. An inference, as in BIH-2707: if čl. 30 only gave a right and ordered no refusal, granting both would honour both laws
(`no_collision_if_only_a_right`).

**Priority.** Two legal orders, and the cantonal law has no clause that it gives way; its own čl. 2 st. 2 forbids discrimination by sex too. ZZD čl. 24 st. 1 puts the state law first only 'u postupcima po ovom zakonu'.

**ZZD čl. 5.** Tač. a needs 'privremene posebne mjere', tač. d is on ages for retirement; the allowance is called neither. `proportionate` supposes that the list can apply.
-/

namespace BihLaw.Findings.Bih4335

open BihLaw BihLaw.Findings.Bih3398

/-- A woman and a man who claim the allowance and are alike but for their sex. -/
structure TwoClaimants where
  /-- Full years of age. 'Starije od 60' is read as having completed 60. -/
  age : Nat
  /-- 'nemoćna lica', in need of care because of lasting changes of health (čl. 30 st. 1, 3) -/
  needsCare : Bool
  /-- no relatives bound and able to maintain them (čl. 30 st. 1) -/
  noMaintenance : Bool
  /-- čl. 31 a) to d): not in an institution, household income within the limit, no home care, residence in the Canton -/
  meetsArticle31 : Bool
  /-- no such right under other rules (čl. 6 st. 2), and no conviction of čl. 6 st. 1 -/
  noOtherRight : Bool
  deriving Repr

/-- Who is given the allowance. -/
structure Granted where
  woman : Bool
  man : Bool
  deriving Repr

def cantonalSource (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom"
    gazette := "Službene novine Zeničko-dobojskog kantona 4/25 – prečišćeni tekst (13/07, 13/11, 14/12, 3/15, 2/16, 3/17, 16/22, 8/24)", article := article }

/-- Every condition of the allowance but the age. -/
def otherConditions (s : TwoClaimants) : Prop :=
  s.needsCare = true ∧ s.noMaintenance = true ∧ s.meetsArticle31 = true ∧ s.noOtherRight = true

/-- Čl. 30 st. 1, 2 and čl. 31 (quoted above): the woman has the allowance exactly when she is over 60 and meets the other conditions, the man exactly when he is over 65 and meets them. -/
def agesBySex : Norm TwoClaimants Granted :=
  { source := cantonalSource "čl. 30 st. 1 i 2"
    scope := fun _ => True
    deontic := .duty fun s c => (c.woman = true ↔ 60 ≤ s.age ∧ otherConditions s) ∧ (c.man = true ↔ 65 ≤ s.age ∧ otherConditions s) }

/-- ZZD čl. 2 st. 1: 'svako različito postupanje uključujući svako isključivanje, ograničavanje ili davanje prednosti … spola'; st. 2: 'primjenjuje se na sve javne organe'; čl. 6 tač. c: 'socijalne naknade, socijalnu pomoć'. Two claimants alike but
for their sex are treated alike. Exceptions: čl. 5, both sentences. -/
def equalTreatment : Norm TwoClaimants Granted :=
  { source := stateSource "čl. 2 st. 1 i 2, čl. 6 tač. c"
    enacted := 20090805
    scope := fun _ => True
    exceptions := [{ source := stateSource "čl. 5", holds := fun s => (justified TwoClaimants).Holds s },
      { source := stateSource "čl. 5 tač. a do h", holds := fun s => (proportionate TwoClaimants).Holds s }]
    deontic := .duty fun _ c => c.woman = c.man }

/-- Both 62, both in need of care and meeting every other condition. -/
def witness : TwoClaimants := { age := 62, needsCare := true, noMaintenance := true, meetsArticle31 := true, noOtherRight := true }

/-- The collision at every age from 60 to 64, unless one of the exceptions of ZZD čl. 5 holds. -/
theorem collide (s : TwoClaimants) (hlo : 60 ≤ s.age) (hhi : s.age < 65) (ho : otherConditions s)
    (h1 : ¬ (justified TwoClaimants).Holds s) (h2 : ¬ (proportionate TwoClaimants).Holds s) : Collide agesBySex equalTreatment s := by
  refine ⟨Norm.applies_of_no_exceptions rfl trivial, ⟨trivial, ?_⟩, ?_⟩
  · intro e he hh
    simp only [equalTreatment, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl
    · exact h1 hh
    · exact h2 hh
  · intro c ⟨⟨hw, hm⟩, heq⟩
    have heq' : c.woman = c.man := heq
    have := (hm.1 (heq'.symm.trans (hw.2 ⟨hlo, ho⟩))).1
    omega

/-- The witness in words: a woman and a man, both 62, both in lasting need of care, without relatives able to maintain them, with the same low income and no such right under other rules, claim the allowance. Čl. 30 gives it to her and refuses it to
him. The state law forbids the body to treat them differently because of sex, unless a court finds the difference justified or proportionate under čl. 5. -/
theorem conflict (h1 : ¬ (justified TwoClaimants).Holds witness) (h2 : ¬ (proportionate TwoClaimants).Holds witness) :
    GenuineConflict agesBySex equalTreatment :=
  ⟨witness, collide witness (by decide) (by decide) ⟨rfl, rfl, rfl, rfl⟩ h1 h2,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-! ## Controls -/

/-- Below 60 and from 65 on the two are treated alike. -/
theorem no_collision_outside_band (s : TwoClaimants) (h : s.age < 60 ∨ 65 ≤ s.age) : ¬ Collide agesBySex equalTreatment s := by
  intro ⟨_, _, hc⟩
  by_cases hs : 65 ≤ s.age ∧ otherConditions s
  · have hs60 : 60 ≤ s.age ∧ otherConditions s := ⟨Nat.le_trans (by decide) hs.1, hs.2⟩
    exact hc ⟨true, true⟩ ⟨⟨⟨fun _ => hs60, fun _ => rfl⟩, ⟨fun _ => hs, fun _ => rfl⟩⟩, rfl⟩
  · have hs60 : ¬ (60 ≤ s.age ∧ otherConditions s) := by
      intro ⟨ha, ho⟩
      rcases h with h | h
      · omega
      · exact hs ⟨h, ho⟩
    exact hc ⟨false, false⟩ ⟨⟨⟨fun k => Bool.noConfusion k, fun k => absurd k hs60⟩, ⟨fun k => Bool.noConfusion k, fun k => absurd k hs⟩⟩, rfl⟩

/-- If a court finds the difference justified, nothing collides. -/
theorem no_collision_if_justified (s : TwoClaimants) (h : (justified TwoClaimants).Holds s) : ¬ Collide agesBySex equalTreatment s :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_self _ _, h⟩

/-- If the measure falls under the list of čl. 5 and is proportionate, nothing collides. -/
theorem no_collision_if_proportionate (s : TwoClaimants) (h : (proportionate TwoClaimants).Holds s) : ¬ Collide agesBySex equalTreatment s :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_of_mem _ (List.mem_cons_self _ _), h⟩

/-- A reading not taken: čl. 30 only gives rights and orders no refusal. -/
def onlyARight : Norm TwoClaimants Granted :=
  { agesBySex with deontic := .duty fun s c => (60 ≤ s.age ∧ otherConditions s → c.woman = true) ∧ (65 ≤ s.age ∧ otherConditions s → c.man = true) }

theorem no_collision_if_only_a_right (s : TwoClaimants) : ¬ Collide onlyARight equalTreatment s :=
  fun hc => hc.2.2 ⟨true, true⟩ ⟨⟨fun _ => rfl, fun _ => rfl⟩, rfl⟩

end BihLaw.Findings.Bih4335
