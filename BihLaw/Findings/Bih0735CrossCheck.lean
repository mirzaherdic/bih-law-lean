import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0735, cross-check (MH-1123)

Second formalization, written without reading `BihLaw.Findings.Bih0735` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim in MH-1123 and the text in `corpus/`: OZVO = Okvirni zakon o
visokom obrazovanju u BiH (59/07, 59/09), ZVO = Закон о високом образовању of Bosansko-podrinjski kanton Goražde (3/26).

**The text.** OZVO čl. 33 st. 1: "asistent na period od četiri godine bez mogućnosti reizbora; viši asistent na period
od pet godina s mogućnošću ponovnog izbora isključivo ako postigne stepen trećeg ciklusa"; st. 3 gives the assistant of a
college the same four years. ZVO čl. 75 st. 5: "Ако није стекао услове за избор у више звање, асистенту ће се, на његов
захтјев, период на који је изабран продужити за двије године"; st. 6: "вишем асистенту … за пет година".

**Extension or re-election?** ZVO st. 1 repeats the framework's periods, then prolongs the period itself. The framework
names the length of the period and shuts the one way to a longer stay in the title (re-election). A period
prolonged at request by right keeps the person in the title past four, or five, years without even an election, so the
word 'продужити' does not take it out of the rule. OZVO knows no extension.

**The senior assistant with a doctorate** may be re-elected for five more years under OZVO. Whether the cantonal
extension, given without an election, is then lawful is left open: the state norm below is written only for a senior
assistant without the third cycle, where OZVO's 'isključivo' leaves nothing open.

**Suspended time.** ZVO čl. 92 does not count maternity leave, long illness and the like in the election period. The
years below are years that count, so it changes neither norm.

**Which law the canton must follow.** OZVO čl. 63 st. 1: the cantonal laws on higher education "uskladit će se s
odredbama ovog zakona"; st. 2 leaves the cantons only "pitanja … koja nisu regulirana ovim zakonom". ZVO čl. 15 applies
the framework law to questions ZVO does not regulate, so it gives way in nothing it does regulate. Neither norm yields.
-/

namespace BihLaw.Findings.Bih0735CrossCheck

open BihLaw

inductive Title where
  /-- "asistent", at a university or a college -/
  | assistant
  /-- "viši asistent", at a university only -/
  | seniorAssistant
  deriving DecidableEq, Repr

/-- A person elected assistant or senior assistant, near the end of the period of election. -/
structure Situation where
  title : Title
  /-- an institution of Bosansko-podrinjski kanton Goražde -/
  inCanton : Bool
  /-- a theological faculty, school or academy (OZVO čl. 65) -/
  theological : Bool
  /-- holds the third-cycle degree ("stepen trećeg ciklusa") -/
  thirdCycle : Bool
  /-- meets the conditions for the next title: for senior assistant the second-cycle degree, for docent the doctorate,
  three papers and teaching ability (ZVO čl. 81 st. 1; čl. 82 for the arts) -/
  meetsHigher : Bool
  /-- "на његов захтјев" -/
  requested : Bool
  deriving DecidableEq, Repr

/-- Years, of those that count, for which the institution keeps the person in the title. -/
abbrev Conduct := Nat

/-- The period of one election, in years (OZVO čl. 33 st. 1 and 3; ZVO čl. 75 st. 1 and 3). -/
def Title.period : Title → Nat
  | .assistant => 4
  | .seniorAssistant => 5

/-- What ZVO čl. 75 st. 5 and 6 add. -/
def Title.extension : Title → Nat
  | .assistant => 2
  | .seniorAssistant => 5

def ozvo (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 59/07, 59/09", article }

def zvo (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Закон о високом образовању"
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 3/26", article }

/-- OZVO čl. 65: "Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije." -/
def theological : Exception Situation :=
  { source := ozvo "čl. 65", holds := fun s => s.theological = true }

/-- OZVO čl. 33 st. 1 (and st. 3 for a college's assistant), quoted above. Conditions: an assistant, or a senior
assistant without the third cycle. No stay in the title beyond the one period. Exception: čl. 65. -/
def stateNorm : Norm Situation Conduct :=
  { source := ozvo "čl. 33 st. 1"
    enacted := 20070815
    scope := fun s => s.title = .assistant ∨ (s.title = .seniorAssistant ∧ s.thirdCycle = false)
    exceptions := [theological]
    deontic := .duty fun s c => c ≤ s.title.period }

/-- ZVO čl. 75 st. 5 and 6 (quoted above). Conditions: assistant or senior assistant in the canton, the conditions for
the higher title not met, a request. The institution must prolong ('продужити ће се'). -/
def cantonNorm : Norm Situation Conduct :=
  { source := zvo "čl. 75 st. 5; čl. 75 st. 6"
    enacted := 20260227
    scope := fun s => s.inCanton = true ∧ s.meetsHigher = false ∧ s.requested = true
    deontic := .duty fun s c => c = s.title.period + s.title.extension }

theorem state_applies {s : Situation} (h : stateNorm.scope s) (ht : s.theological = false) : stateNorm.applies s := by
  refine ⟨h, ?_⟩
  intro e he
  have : e = theological := by simpa [stateNorm] using he
  subst this
  simp [theological, ht]

theorem unsettled : ¬ Settled cantonNorm stateNorm ∧ ¬ Settled stateNorm cantonNorm :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

theorem collides (s : Situation) (hc : cantonNorm.scope s) (hs : stateNorm.scope s) (ht : s.theological = false) :
    Collide cantonNorm stateNorm s := by
  refine ⟨Norm.applies_of_no_exceptions rfl hc, state_applies hs ht, ?_⟩
  intro c ⟨h₁, h₂⟩
  have h₁ : c = s.title.period + s.title.extension := h₁
  have h₂ : c ≤ s.title.period := h₂
  have h₃ : 0 < s.title.extension := by cases s.title <;> decide
  rw [h₁] at h₂
  exact absurd (Nat.le_antisymm h₂ (Nat.le_add_right _ _)) (Nat.ne_of_gt (Nat.lt_add_of_pos_right h₃))

/-- An assistant in Goražde at the end of the four years, without a second-cycle degree, who asks for the extension. -/
def assistant : Situation :=
  { title := .assistant, inCanton := true, theological := false, thirdCycle := false, meetsHigher := false
    requested := true }

/-- A senior assistant at the end of the five years, without a doctorate, who asks for the extension. -/
def senior : Situation := { assistant with title := .seniorAssistant }

/-- The assistant must be kept for six years under ZVO and may be kept for four under OZVO. Two legal orders, neither
norm yields: genuine. -/
theorem conflict : GenuineConflict cantonNorm stateNorm :=
  ⟨assistant, collides assistant ⟨rfl, rfl, rfl⟩ (Or.inl rfl) rfl, unsettled⟩

/-- The same for the senior assistant: ten years against five. -/
theorem conflict_senior : GenuineConflictAt cantonNorm stateNorm senior :=
  ⟨collides senior ⟨rfl, rfl, rfl⟩ (Or.inr ⟨rfl, rfl⟩) rfl, unsettled⟩

/-- Control: at a theological faculty the framework law does not apply (čl. 65), so nothing collides. -/
theorem no_collide_theological (s : Situation) (h : s.theological = true) : ¬ Collide cantonNorm stateNorm s :=
  not_collide_of_defeated_right ⟨theological, by simp [stateNorm], h⟩

end BihLaw.Findings.Bih0735CrossCheck
