import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2926 (rejected): a weapon inherited by a minor, Bosansko-podrinjski kanton: kept by the police until the heir is 18 (čl. 49 st. 2) vs the Ministry's property after three years (čl. 49 st. 6)

Formalized in MH-2047. Закон о набављању, држању и ношењу оружја и муниције, Službene novine Bosansko-podrinjskog kantona Goražde 10/17, 13/19, 11/21, 16/23.
The same question as BIH-2789 (Zeničko-dobojski kanton), decided alike.

**The text.**
* čl. 48 st. 1: on the owner's death the weapon is handed over to the police. Čl. 49 st. 1: the heir has six months from the final decision on inheritance to sell it, apply for
  registration, have it disabled or give it up.
* čl. 49 st. 2: 'Изузетно од става (1) овог члана, оружје и муниција малољетног насљедника чуваће се код надлежне полицијске управе док не наврши 18 година живота.'
* čl. 49 st. 3: 'Насљедник оружја из става (2) овог члана с навршеном 18. годином живота дужан је с оружјем и муницијом поступити на начин прописан ставом (1) овог члана.'
* čl. 49 st. 6: 'Уколико законски насљедници умрлог лица не преузму оружје и муницију од надлежне полицијске управе у року од три године од дана предаје, оружје и муниција постају
  власништво Министарства.'

**Why it is settled.** Both paragraphs say how long the police hold an inherited weapon for the heirs: st. 6 for every heir, st. 2 for a minor. The second is the narrower rule of the same
article and prevails. St. 3 supports it: it supposes that at 18 the weapon is still there and the heir's to sell or register. So does st. 6, which speaks of heirs who 'не преузму' the
weapon, while st. 2 keeps it from the minor. An inference on one point: the three years are read as the length st. 6 sets, not as a condition met day by day
(`genuine_if_read_day_by_day`). That st. 2 names st. 1 alone as the rule it departs from does not make st. 6 the stronger rule: no words give it priority.

**Modelling choice.** The minor is the only heir, as in the finding; heirs of full age beside a minor are left out.
-/

namespace BihLaw.Findings.Bih2926

/-- The only heir of a weapon handed over to the police: the age in years on the day of the hand-over (čl. 48 st. 1, 49 st. 6 'од дана предаје'). -/
structure Heir where
  age : Nat
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Закон о набављању, држању и ношењу оружја и муниције",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 10/17, 13/19, 11/21, 16/23", article }

/-- čl. 49 st. 2 (quoted above). The conduct of the police is the number of years they hold the weapon for an heir who has not taken it over. Compliant: until the heir is 18. -/
def untilEighteen : Norm Heir Nat :=
  { source := src "čl. 49 st. 2"
    scope := fun h => h.age < 18
    deontic := .duty fun h years => 18 ≤ h.age + years }

/-- čl. 49 st. 6 (quoted above): every heir, so every case of this type. Compliant: held for the heir for three years, then the Ministry's. -/
def threeYears : Norm Heir Nat :=
  { source := src "čl. 49 st. 6"
    scope := fun _ => True
    deontic := .duty fun _ years => years = 3 }

/-- The owner dies when his daughter is 10. -/
def child : Heir := ⟨10⟩

/-- Read side by side the two rules collide for the heir of 10: eight years against three. -/
theorem collide : Collide untilEighteen threeYears child := by
  refine ⟨Norm.applies_of_no_exceptions rfl (by show (10 : Nat) < 18; decide), Norm.applies_of_no_exceptions rfl trivial, ?_⟩
  intro years ⟨h, h3⟩
  have h18 : 18 ≤ 10 + years := h
  have h3' : years = 3 := h3
  omega

theorem narrower : MoreSpecific untilEighteen threeYears := ⟨fun _ _ => trivial, ⟨40⟩, trivial, by show ¬ (40 : Nat) < 18; decide⟩

/-- The rule on the minor's weapon is the special one of the same article and prevails. -/
theorem settled : Settled untilEighteen threeYears :=
  settled_specialis_within_act rfl rfl rfl narrower (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine : ¬ GenuineConflict untilEighteen threeYears :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-! ## Controls -/

/-- From 15 on both can be kept even side by side. -/
theorem no_collision_from_fifteen (a : Nat) (h : 15 ≤ a) : ¬ Collide untilEighteen threeYears ⟨a⟩ := by
  intro ⟨_, _, hc⟩
  refine hc 3 ⟨?_, rfl⟩
  show 18 ≤ a + 3
  omega

/-- One day at the police, if the three years were a condition of st. 6 and not the length it sets. -/
structure Day where
  ageAtHandOver : Nat
  yearsHeld : Nat

/-- čl. 49 st. 2 day by day: the heir is not yet 18; the police keep the weapon for the heir (`true`). -/
def keepToday : Norm Day Bool :=
  { source := src "čl. 49 st. 2"
    scope := fun d => d.ageAtHandOver + d.yearsHeld < 18
    deontic := .duty fun _ c => c = true }

/-- čl. 49 st. 6 day by day: after three years the weapon is the Ministry's and no longer kept for the heir. -/
def ministryToday : Norm Day Bool :=
  { source := src "čl. 49 st. 6"
    scope := fun d => 3 < d.yearsHeld
    deontic := .duty fun _ c => c = false }

/-- The main objection: cut up so, the conditions cross and *specialis* is silent. Not taken: st. 6 sets one period for the heirs, counted 'од дана предаје', as st. 2 sets another for
some of them. -/
theorem genuine_if_read_day_by_day : GenuineConflict keepToday ministryToday := by
  refine ⟨⟨10, 4⟩, ⟨Norm.applies_of_no_exceptions rfl ?_, Norm.applies_of_no_exceptions rfl ?_, ?_⟩, ?_⟩
  · show (10 + 4 : Nat) < 18
    decide
  · show (3 : Nat) < 4
    decide
  · intro c ⟨h1, h2⟩
    have h1' : c = true := h1
    have h2' : c = false := h2
    rw [h1'] at h2'
    exact Bool.noConfusion h2'
  · exact unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨10, 0⟩) (by show (10 + 0 : Nat) < 18; decide) (by show ¬ (3 : Nat) < 0; decide))
      (not_moreSpecific_of (t := ⟨40, 4⟩) (by show (3 : Nat) < 4; decide) (by show ¬ (40 + 4 : Nat) < 18; decide))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih2926
