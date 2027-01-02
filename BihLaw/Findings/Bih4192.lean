import BihLaw.Defeasible

/-!
# BIH-4192: a person over 70 with a single prison sentence for several offences: reduced by 25 % (RS Zakon o amnestiji čl. 3) vs by 40 % (čl. 4)

Formalized in MH-3674. The result rests on a reading (`Reading`); no words of the law decide it.

**The amnesty law** (Službeni glasnik Republike Srpske 61/18, in force 14. 7. 2018, čl. 12):
* čl. 1: amnesty for persons finally sentenced by the courts in Republika Srpska who on the day of entry into force serve a prison sentence or have not yet been sent to serve it.
* čl. 2: 'изречена казна умањује се за 25% од изречене казне затвора, за кривична дјела обухваћена амнестијом'.
* čl. 3: 'Лицима којима је правоснажном пресудом изречена јединствена казна затвора, изречена казна умањује се за 25% претходно утврђене казне затвора, за кривична дјела обухваћена амнестијом у складу са овим законом.'
* čl. 4: 'Лицима која су правоснажном пресудом осуђена на казну затвора, а која су у вријеме ступања на снагу овог закона навршила 70 година живота, изречена казна умањује се за 40% од изречене казне затвора.'
* čl. 5: the persons listed there have no right to the amnesty 'из чл. 2, 3. и 4.'.
* čl. 7 st. 2: the court fixes the part taken off and the rest to be served.

The single sentence: Krivični zakonik čl. 56. The court first determines ('претходно утврдити') a sentence for each offence and then imposes one, larger than each and smaller than their sum (st. 2 tač. 3). So čl. 3 counts from the determined sentences, čl. 4 from the one imposed.

**Readings**
* `.sideBySide`, the theorem's: čl. 3 and 4 each name their persons and their reduction. Čl. 3 asks nothing about age, čl. 4 nothing about a single sentence; the conditions cross and no clause orders them.
* `.articleThreeForTheYounger`: čl. 2 and 3 are one general rule of 25 %, said for one sentence and for a single sentence, or čl. 3 only tells from what čl. 2 is counted; čl. 4 is the exception for the old. This fits the evident purpose, to favour
  the old, but it is an inference. Against it: čl. 4 writes no 'изузетно' and names neither article.
-/

namespace BihLaw.Findings.Bih4192

open BihLaw

/-- A person finally sentenced to prison by a court in Republika Srpska who was in prison, or not yet sent there, on 14. 7. 2018 (čl. 1). -/
structure Sentenced where
  /-- one single sentence was imposed for several offences -/
  single : Bool
  /-- full years of life on 14. 7. 2018 -/
  age : Nat
  /-- listed in čl. 5 -/
  excluded : Bool
  /-- the sum of the sentences determined for the offences the amnesty covers, in months -/
  determined : Nat
  /-- the sentence imposed, in months -/
  imposed : Nat
  deriving Repr

/-- What the court takes off, in hundredths of a month. -/
abbrev Reduction := Nat

inductive Reading where
  | sideBySide
  | articleThreeForTheYounger
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o amnestiji", gazette := "Službeni glasnik Republike Srpske 61/18", article }

/-- Čl. 5: no right to the amnesty of čl. 2, 3 and 4. -/
def exclusion : Exception Sentenced := { source := src "čl. 5", holds := fun s => s.excluded = true }

/-- Čl. 3 (quoted above). Condition: a single prison sentence. Compliant: 25 % of the sentences determined before is taken off. On the second reading čl. 4 is an exception. -/
def singleSentence (r : Reading) : Norm Sentenced Reduction :=
  { source := src "čl. 3"
    enacted := 20180714
    scope := fun s => s.single = true
    exceptions := [exclusion, { source := src "čl. 4", holds := fun s => r = .articleThreeForTheYounger ∧ 70 ≤ s.age }]
    deontic := .duty fun s c => c = 25 * s.determined }

/-- Čl. 4 (quoted above). Condition: at least 70 full years on the day of entry into force. Compliant: 40 % of the sentence imposed is taken off. -/
def over70 : Norm Sentenced Reduction :=
  { source := src "čl. 4"
    enacted := 20180714
    scope := fun s => 70 ≤ s.age
    exceptions := [exclusion]
    deontic := .duty fun s c => c = 40 * s.imposed }

/-- Aged 72, two offences with six years each, a single sentence of ten years. -/
def witness : Sentenced := ⟨true, 72, false, 144, 120⟩

theorem over70_applies (s : Sentenced) (ha : 70 ≤ s.age) (he : s.excluded = false) : over70.applies s := by
  refine ⟨ha, ?_⟩
  intro e h
  cases List.mem_singleton.1 h
  exact fun h => Bool.noConfusion (he.symm.trans h)

theorem singleSentence_applies (s : Sentenced) (hs : s.single = true) (he : s.excluded = false) : (singleSentence .sideBySide).applies s := by
  refine ⟨hs, ?_⟩
  intro e h
  rcases List.mem_cons.1 h with h | h
  · subst h; exact fun h => Bool.noConfusion (he.symm.trans h)
  · cases List.mem_singleton.1 h; exact fun h => Reading.noConfusion h.1

/-- The witness in words: a person aged 72 on 14. 7. 2018 was finally sentenced for two offences the amnesty covers; the court determined six years for each and imposed a single sentence of ten. Čl. 3 takes off 25 % of the twelve years determined, three
years. Čl. 4 takes off 40 % of the ten years imposed, four years. The court fixes one reduction (čl. 7 st. 2). -/
theorem conflict : GenuineConflict (singleSentence .sideBySide) over70 := by
  refine ⟨witness, ⟨singleSentence_applies _ rfl rfl, over70_applies _ (show 70 ≤ 72 by decide) rfl, ?_⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨true, 40, false, 144, 120⟩) rfl (show ¬ 70 ≤ 40 by decide))
      (not_moreSpecific_of (t := ⟨false, 72, false, 120, 120⟩) (show 70 ≤ 72 by decide) (fun h => Bool.noConfusion h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  intro c ⟨h3, h4⟩
  exact absurd (h3.symm.trans h4) (by decide)

/-! ## Controls -/

/-- If čl. 4 is the exception for the old from one general rule of 25 %, nothing collides. -/
theorem no_collision_if_general_rule (s : Sentenced) : ¬ Collide (singleSentence .articleThreeForTheYounger) over70 s :=
  fun h => h.1.2 _ (List.mem_cons_of_mem _ (List.mem_singleton.2 rfl)) ⟨rfl, h.2.1.1⟩

/-- Čl. 3 and 4 collide exactly where the two amounts differ; the base of čl. 3 is the larger one, so its lower share can even take off as much. -/
theorem collide_iff (s : Sentenced) (hs : s.single = true) (ha : 70 ≤ s.age) (he : s.excluded = false) :
    Collide (singleSentence .sideBySide) over70 s ↔ 25 * s.determined ≠ 40 * s.imposed := by
  constructor
  · intro h heq
    exact h.2.2 _ ⟨rfl, heq⟩
  · intro hne
    exact ⟨singleSentence_applies s hs he, over70_applies s ha he, fun c hc => hne (hc.1.symm.trans hc.2)⟩

/-- Sixteen years determined in all and ten imposed: both articles take off four years. -/
theorem no_collision_at_equal_amounts : ¬ Collide (singleSentence .sideBySide) over70 ⟨true, 72, false, 192, 120⟩ :=
  fun h => h.2.2 4800 ⟨rfl, rfl⟩

end BihLaw.Findings.Bih4192
