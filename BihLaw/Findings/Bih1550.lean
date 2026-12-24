import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1550 (rejected): seniority increase of an attorney's salary in Županija Posavska, each completed year of work (Zakon o pravobraniteljstvu čl. 32 st. 2) vs each started year of insurance service (Zakon o plaćama i naknadama u tijelima vlasti čl. 7 st. 2)

Rejected in MH-1076. Acts: Zakon o pravobraniteljstvu (Narodne novine Županije Posavske 4/21, 11/25; "ZOP", in force 27. 3. 2021);
Zakon o plaćama i naknadama u tijelima vlasti Županije Posavske (9/23, 2/25; "pay law", in force 22. 7. 2023).

* ZOP čl. 32 st. 2: the basic salary 'uvećava se za svaku navršenu godinu radnog staža u postotku, kao i za državne službenike u
  županijskim tijelima, s tim da ukupno povećanje ne može biti veće od 20 %'.
* Pay law čl. 7 st. 2: 'Plaća izabranih dužnosnika …, županijskog pravobranitelja i zamjenika županijskog pravobranitelja, općinskih
  pravobranitelja i zamjenika općinskih pravobranitelja i državnih službenika i namještenika povećava se za 0,50 % za svaku započetu
  godinu mirovinskog staža, s tim da ukupno povećanje ne može biti veće od 20 %.'

**The collision.** With ten and a half years of work, all insured, the first gives 5,0 % and the second 5,5 % (`collide`).

**Why it is no defect.** Both are laws of one canton, and the pay law is the later act. An earlier special law survives a later one only
where the later is general, that is, where it does not deal with the special case. The pay law deals with it: attorneys and
their deputies are named in its subject (čl. 1), its funds (čl. 3), the rule itself (čl. 7 st. 2) and the table of coefficients (čl. 11).
For them it is as special as the ZOP, so *lex posterior* decides for the started year (`settled`).
* 11/25 (in force 13. 9. 2025) amended the ZOP after the pay law, but wrote nothing in čl. 32; the rule there is of 4/21. What it did write,
  čl. 33 st. 2, sends the coefficient to the pay law, so it does not turn away from that law.
* The pay law's list of repealed provisions (čl. 49) does not name čl. 32. *Lex posterior* needs no express repeal.

**What the result rests on.** `Reading` holds two choices on the scope of čl. 7 st. 2.
* `attorneysAlone`: the list is several rules under one verb, one for each post it names, and the ZOP meets the attorneys' rule. This is the
  reading adopted.
* `city`: whether 'općinski pravobranitelj' also reaches the city attorney (Orašje, since 11/25), whom the pay law does not name (BIH-1552).
The pair is settled on three of the four combinations (`settled`). In the fourth the whole list is one general rule that also covers the city
attorney; then the ZOP is strictly narrower, specialis and posterior point opposite ways, and nothing settles the pair
(`unsettled_if_one_general_rule`). That combination is not adopted: a rule that names the attorneys is not general towards them.

**The other reading of the ZOP** ('kao i za državne službenike' takes over the civil servants' whole rule, the started year included): the two
then ask for the same increase and nothing collides (`no_collision_if_taken_over`).

Modelling choices. Service is counted in full months. The increase is counted in steps of 0,50 %, so the cap of 20 % is 40 steps; the ZOP's
percentage is the civil servants', 0,50 %.
-/

namespace BihLaw.Findings.Bih1550

/-- Whose salary is worked out. A deputy goes with the attorney. -/
inductive Post where
  | cantonalAttorney
  | municipalAttorney
  /-- The city attorney (ZOP čl. 6 item 3, since 11/25). -/
  | cityAttorney
  /-- The others of pay law čl. 7 st. 2: elected officials, holders of executive functions, advisers, civil servants, employees. -/
  | other
  deriving Repr, DecidableEq

structure Case where
  post : Post
  /-- Full months of 'radni staž'. -/
  workMonths : Nat
  /-- Full months of 'mirovinski staž'. -/
  insuredMonths : Nat
  deriving Repr

/-- The seniority increase of the salary, in steps of 0,50 %. -/
abbrev Increase := Nat

def completedYears (months : Nat) : Nat := months / 12

def startedYears (months : Nat) : Nat := (months + 11) / 12

/-- ZOP čl. 32 st. 2 (quoted above). Conditions encoded: any attorney or deputy ('Pravobranitelj odnosno njegov zamjenik', st. 1). -/
def attorneyLaw : Norm Case Increase :=
  { source :=
      { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o pravobraniteljstvu",
        gazette := "Narodne novine Županije Posavske 4/21, 11/25", article := "čl. 32 st. 2" }
    enacted := 20210327
    scope := fun s => s.post ≠ .other
    deontic := .duty fun s c => c = min 40 (completedYears s.workMonths) }

/-- How the scope of pay law čl. 7 st. 2 is read (see above). -/
structure Reading where
  attorneysAlone : Bool
  city : Bool
  deriving Repr

/-- Pay law čl. 7 st. 2 (quoted above). Conditions encoded: the cantonal or a municipal attorney or a deputy, all named; the city attorney
and the other posts of the list according to the reading. -/
def payLaw (r : Reading) : Norm Case Increase :=
  { source :=
      { jurisdiction := .canton "Posavski", rank := .law,
        act := "Zakon o plaćama i naknadama u tijelima vlasti Županije Posavske",
        gazette := "Narodne novine Županije Posavske 9/23, 2/25", article := "čl. 7 st. 2" }
    enacted := 20230722
    scope := fun s => s.post = .cantonalAttorney ∨ s.post = .municipalAttorney ∨
      (r.city = true ∧ s.post = .cityAttorney) ∨ (r.attorneysAlone = false ∧ s.post = .other)
    deontic := .duty fun s c => c = min 40 (startedYears s.insuredMonths) }

/-- The cantonal attorney after ten years and six months of work, all of it insured. -/
def witness : Case := { post := .cantonalAttorney, workMonths := 126, insuredMonths := 126 }

/-- The raw collision, on every reading of the pay law's scope: ten steps (5,0 %) against eleven (5,5 %). -/
theorem collide (r : Reading) : Collide attorneyLaw (payLaw r) witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl (fun h => Post.noConfusion h),
    Norm.applies_of_no_exceptions rfl (Or.inl rfl), ?_⟩
  intro c ⟨h₁, h₂⟩
  have h₁ : c = 10 := h₁
  have h₂ : c = 11 := h₂
  exact absurd (h₁.symm.trans h₂) (by decide)

theorem acts_ne (r : Reading) : (payLaw r).source.act ≠ attorneyLaw.source.act := by
  show "Zakon o plaćama i naknadama u tijelima vlasti Županije Posavske" ≠ "Zakon o pravobraniteljstvu"
  decide

/-- *Lex posterior* points to the pay law on every reading. -/
theorem posterior (r : Reading) : PrevailsBy .posterior (payLaw r) attorneyLaw :=
  ⟨rfl, rfl, acts_ne r, (by decide : 0 < 20210327), (by decide : 20210327 < 20230722)⟩

/-- The ZOP is not the narrower rule, unless the pay law's list is one general rule that covers the city attorney too: a city attorney falls
under the ZOP alone, or the two rules are both on attorneys only. -/
theorem attorneyLaw_not_moreSpecific (r : Reading) (h : r.attorneysAlone = true ∨ r.city = false) :
    ¬ MoreSpecific attorneyLaw (payLaw r) := by
  intro ⟨hsub, t, ht, hn⟩
  rcases h with h | h
  · apply hn
    intro ho
    rcases ht with ht | ht | ⟨_, ht⟩ | ⟨ha, _⟩
    · rw [ho] at ht; cases ht
    · rw [ho] at ht; cases ht
    · rw [ho] at ht; cases ht
    · rw [h] at ha; cases ha
  · have := hsub { post := .cityAttorney, workMonths := 0, insuredMonths := 0 } (fun h => Post.noConfusion h)
    rcases this with ht | ht | ⟨hc, _⟩ | ⟨_, ht⟩
    · cases ht
    · cases ht
    · rw [h] at hc; cases hc
    · cases ht

/-- The later pay law settles the pair: it names the attorneys, so the ZOP is not the special rule against it. -/
theorem settled (r : Reading) (h : r.attorneysAlone = true ∨ r.city = false) : Settled (payLaw r) attorneyLaw := by
  refine ⟨⟨.posterior, rfl, posterior r⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact attorneyLaw_not_moreSpecific r h hp.2.2
  | posterior => exact absurd hp.2.2.2.2 (by decide : ¬ 20230722 < 20210327)
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact Nat.lt_irrefl _ h
    · exact Jurisdiction.noConfusion h
    · exact h
  | express =>
    rcases hp with h | ⟨h, _⟩ <;> exact h

/-- The rejection: no genuine conflict, on the adopted reading (`attorneysAlone`) whether or not the city attorney is covered, and on the
whole list where the city attorney is not. -/
theorem not_genuine (r : Reading) (h : r.attorneysAlone = true ∨ r.city = false) :
    ¬ GenuineConflict attorneyLaw (payLaw r) :=
  fun ⟨_, hg⟩ => not_genuine_of_settled (Or.inr (settled r h)) hg

/-- Control, the combination not adopted: the whole list as one general rule that also covers the city attorney. The earlier special law and
the later general one then leave the pair open. -/
theorem unsettled_if_one_general_rule :
    ¬ Settled attorneyLaw (payLaw ⟨false, true⟩) ∧ ¬ Settled (payLaw ⟨false, true⟩) attorneyLaw := by
  refine unsettled_specialis_posterior ⟨rfl, rfl, ?_, ?_⟩ (posterior _)
  · intro t ht
    have ht : t.post ≠ .other := ht
    show t.post = .cantonalAttorney ∨ t.post = .municipalAttorney ∨ (true = true ∧ t.post = .cityAttorney) ∨
      (false = false ∧ t.post = .other)
    cases hp : t.post <;> simp_all
  · exact ⟨{ post := .other, workMonths := 0, insuredMonths := 0 }, Or.inr (Or.inr (Or.inr ⟨rfl, rfl⟩)), fun h => h rfl⟩

/-- ZOP čl. 32 st. 2 on the reading that 'kao i za državne službenike' takes over the civil servants' whole rule. -/
def attorneyLawTakenOver : Norm Case Increase :=
  { attorneyLaw with deontic := .duty fun s c => c = min 40 (startedYears s.insuredMonths) }

theorem no_collision_if_taken_over (r : Reading) (s : Case) : ¬ Collide attorneyLawTakenOver (payLaw r) s :=
  fun ⟨_, _, h⟩ => h (min 40 (startedYears s.insuredMonths)) ⟨rfl, rfl⟩

end BihLaw.Findings.Bih1550
