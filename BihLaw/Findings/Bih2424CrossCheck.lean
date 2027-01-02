import BihLaw.Defeasible

/-!
# BIH-2424, cross-check (MH-2269): a supplement of 40 %, or of at most 30 %

Decree of Bosansko-podrinjski kanton Goražde on police pay, čl. 9 st. 3, against čl. 99 st. 3 and 4 of the canton's police
officials law.

**Who may go over 30 %.** Čl. 99 st. 4: the minister, on the commissioner's proposal and with the Government's consent, for
single posts, in special circumstances and only while they last. The decree gives the 40 % itself, with no decision, and
without an end. A decree of the Government is no decision of the minister; on the other reading nothing collides
(`no_collision_if_decree_is_decision`).
Written from the claim and the corpus text, before the first module was opened.
-/

namespace BihLaw.Findings.Bih2424CrossCheck

open BihLaw

def decreeSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .bylaw
    act := "Uredba o plaćama, naknadama i platnoj listi policijskih službenika"
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 6/22, 16/23"
    article }

def lawSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law
    act := "Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde"
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 13/19, 7/20 – ispravka, 2/21 – ispravka, 11/21"
    article }

/-- One officer's supplement for special working conditions in one month. -/
structure Case where
  month : Nat
  officer : Bool
  /-- 'raspoređen u Jedinici za podršku' -/
  supportUnit : Bool
  /-- 'radi na poslovima kontradiverzione zaštite' -/
  counterSabotage : Bool
  /-- the percentage the minister's decision of law čl. 99 st. 1 sets for the post -/
  postRate : Nat
  /-- a decision of the minister under law čl. 99 st. 4 is in force for the post -/
  increaseDecided : Bool
  /-- the special circumstances for which it was made still last -/
  circumstancesLast : Bool

/-- The supplement in percent of the basic salary. -/
abbrev Percent := Nat

/-- Čl. 9 st. 3: 'Izuzetno od stava (1) ovog člana, zbog posebnih okolnosti rada, policijskom službeniku raspoređenom u Jedinici
za podršku i policijskom službeniku koji radi na poslovima kontradiverzione zaštite pripada dodatak za posebne uvjete rada u
iznosu od 40% od osnovne plaće policijskog službenika.' The 'posebne okolnosti rada' are the reason given for the two groups,
not a further condition. -/
def decree : Norm Case Percent :=
  { source := decreeSource "čl. 9 st. 3", enacted := 20220716
    scope := fun s => s.officer = true ∧ 202206 ≤ s.month ∧ (s.supportUnit = true ∨ s.counterSabotage = true)
    deontic := .duty fun _ c => c = 40 }

/-- Čl. 99 st. 4: 'U posebnim okolnostima i na prijedlog policijskog komesara, ministar će uz saglasnost Vlade, za pojedina
radna mjesta odredit veći dodatak … u iznosu od 10% od osnovne plaće policijskog službenika, a koji traje dok traju okolnosti
zbog kojih je određen.' -/
def increase : Exception Case :=
  { source := lawSource "čl. 99 st. 4"
    holds := fun s => s.increaseDecided = true ∧ s.circumstancesLast = true }

/-- Čl. 99 st. 3: 'Dodatak za posebne uvjete rada određuje se u iznosu do 30% od osnovne plaće.' -/
def law : Norm Case Percent :=
  { source := lawSource "čl. 99 st. 3", enacted := 20191113
    scope := fun s => s.officer = true ∧ 201912 ≤ s.month
    exceptions := [increase]
    deontic := .duty fun _ c => c ≤ 30 }

theorem unsettled : ¬ Settled decree law ∧ ¬ Settled law decree :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The cantonal law is the norm to apply (*lex superior*). -/
theorem law_prevails : PrevailsBy .superior law decree :=
  ⟨Or.inl ⟨rfl, by decide⟩, fun h => h⟩

/-- Every officer of the two groups while no increase under st. 4 is in force. -/
theorem collide_of {s : Case} (h : decree.scope s) (hn : ¬ increase.holds s) : Collide decree law s := by
  refine ⟨Norm.applies_of_no_exceptions rfl h, ⟨⟨h.1, Nat.le_trans (by decide) h.2.1⟩, ?_⟩, ?_⟩
  · intro e he
    have he : e = increase := by simpa [law] using he
    subst he
    exact hn
  · intro (c : Nat) ⟨ha, hb⟩
    have ha : c = 40 := ha
    have hb : c ≤ 30 := hb
    omega

/-- An officer of the Support Unit in September 2026; the post has 30 % under the minister's decision, no increase. -/
def witness : Case := ⟨202609, true, true, false, 30, false, false⟩

/-- **Conflict.** The decree orders 40 %, the law allows at most 30 %. -/
theorem conflict : GenuineConflict decree law :=
  ⟨witness, collide_of ⟨rfl, by decide, Or.inl rfl⟩ (fun h => Bool.noConfusion h.1), unsettled⟩

/-- Control: while the minister's increase is in force the limit of st. 3 gives way, and nothing collides with it. -/
theorem no_collision_with_increase {s : Case} (h : increase.holds s) : ¬ Collide decree law s :=
  not_collide_of_defeated_right ⟨increase, by simp [law], h⟩

/-- Even then the 40 % of the decree is the law's figure only where the post's own rate is the full 30 % (with the 10 % read
as added to that rate). -/
theorem increase_gives_forty_iff (s : Case) : s.postRate + 10 = 40 ↔ s.postRate = 30 := by omega

/-- Control: if the decree itself counted as the decision of st. 4, the limit would never meet it. -/
theorem no_collision_if_decree_is_decision (s : Case) :
    ¬ Collide decree { law with exceptions := [{ increase with holds := decree.scope }] } s :=
  fun hc => hc.2.1.2 _ (List.mem_singleton.mpr rfl) hc.1.1

end BihLaw.Findings.Bih2424CrossCheck
