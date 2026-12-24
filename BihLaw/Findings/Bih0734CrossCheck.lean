import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0734, cross-check (MH-1123)

Second formalization, written without reading `BihLaw.Findings.Bih0734` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim in MH-1123 and the text in `corpus/`: OZVO = Okvirni zakon o
visokom obrazovanju u BiH (59/07, 59/09), ZVO = Закон о високом образовању of Bosansko-podrinjski kanton Goražde (3/26).

**The text.** OZVO čl. 33 st. 4: "Akademsko osoblje zaključuje ugovor o radu s visokoškolskom ustanovom na određeno
vrijeme, i to na period na koji je izabran." ZVO čl. 86 st. 2 repeats it; st. 3: "Ако је то за њега повољније, са лицем
из става (2) овог члана, на његов захтјев, закључиће се уговор о раду на неодређено вријеме, с тим да такав уговор
престаје уколико лице није стекло услове за напредовање у више академско звање или није реизабрано у исто звање"; st.
4: the rector or director "дужан је исти закључити најкасније у року од три мјесеца од дана подношења захтјева".

**Is the cantonal contract a fixed-term one under another name?** It ends when the person has not met the conditions for
advancement or is not re-elected. It is still not concluded for the period of election: it carries no end date, and if
the person is re-elected it runs on, where OZVO has a new contract concluded after each period. The act itself calls it
'на неодређено вријеме' and sets it against the contract of st. 2.

**'Ако је то за њега повољније'** was a `Bool` of the situation in the blind version (commit 155be403e). After the
comparison it is an `OpenTerm`, as in the first module and as `docs/method/formalizing.md` asks: the act gives no measure
for comparing the two contracts. Nothing else was changed.

**Permanent titles.** A full professor (OZVO čl. 33 st. 2) and a professor of a college ("trajno", st. 3) have no
election period; st. 4 cannot be applied to them and both norms are written for the others.

**Which law the canton must follow.** OZVO čl. 63 st. 1: the cantonal laws on higher education "uskladit će se s
odredbama ovog zakona"; st. 2 leaves the cantons only "pitanja … koja nisu regulirana ovim zakonom". ZVO čl. 15 applies
the framework law to questions ZVO does not regulate, so it gives way in nothing it does regulate. Neither norm yields.
-/

namespace BihLaw.Findings.Bih0734CrossCheck

open BihLaw

/-- The titles of OZVO čl. 27 and ZVO čl. 74. -/
inductive Title where
  | assistant | seniorAssistant | lektor | docent | associate | full
  /-- "predavač visoke škole" -/
  | collegeLecturer
  /-- "profesor visoke škole" -/
  | collegeProfessor
  deriving DecidableEq, Repr

/-- The election period in years, `none` for "trajno": OZVO čl. 33 st. 1 and 3, the same in ZVO čl. 75 st. 1 and 3. -/
def Title.period : Title → Option Nat
  | .assistant => some 4
  | .seniorAssistant | .lektor | .docent | .collegeLecturer => some 5
  | .associate => some 6
  | .full | .collegeProfessor => none

/-- A person elected to an academic title who is to have an employment contract. -/
structure Situation where
  title : Title
  /-- a higher-education institution of Bosansko-podrinjski kanton Goražde -/
  inCanton : Bool
  /-- a theological faculty, school or academy (OZVO čl. 65) -/
  theological : Bool
  /-- employed, not engaged without an employment contract (ZVO čl. 77) -/
  employed : Bool
  /-- "на његов захтјев": a request for a contract of indefinite duration has been filed -/
  requested : Bool
  deriving DecidableEq, Repr

inductive Term where
  /-- "na određeno vrijeme", for so many years -/
  | fixed (years : Nat)
  /-- "на неодређено вријеме" -/
  | indefinite
  deriving DecidableEq, Repr

/-- The contract the institution concludes, and how many whole or begun months after the request. -/
structure Conduct where
  term : Term
  months : Nat
  deriving DecidableEq, Repr

def ozvo (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 59/07, 59/09", article }

def zvo (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Закон о високом образовању"
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 3/26", article }

/-- OZVO čl. 65: "Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije." -/
def theological : Exception Situation :=
  { source := ozvo "čl. 65", holds := fun s => s.theological = true }

/-- OZVO čl. 33 st. 4 (quoted above). Conditions: academic staff elected for a period, concluding an employment
contract. Exception: čl. 65. -/
def stateNorm : Norm Situation Conduct :=
  { source := ozvo "čl. 33 st. 4"
    enacted := 20070815
    scope := fun s => s.employed = true ∧ s.title.period ≠ none
    exceptions := [theological]
    deontic := .duty fun s c => ∃ y, s.title.period = some y ∧ c.term = .fixed y }

/-- ZVO čl. 86 st. 3: the condition that the indefinite contract is the better one for the person. -/
def moreFavourable : OpenTerm Situation :=
  { term := "Ако је то за њега повољније"
    source := zvo "čl. 86 st. 3"
    decidedBy := "the rector or director deciding on the request, under review by the court in an employment dispute"
    why := "the law gives no measure for comparing the fixed-term and the indefinite contract" }

/-- ZVO čl. 86 st. 3 and 4 (quoted above). Conditions: a person of st. 2 (academic staff elected for a period) in the
canton, the contract is more favourable to them, and they have asked for it. -/
def cantonNorm : Norm Situation Conduct :=
  { source := zvo "čl. 86 st. 3; čl. 86 st. 4"
    enacted := 20260227
    scope := fun s => s.inCanton = true ∧ s.employed = true ∧ s.title.period ≠ none ∧ s.requested = true ∧
      moreFavourable.Holds s
    deontic := .duty fun _ c => c.term = .indefinite ∧ c.months ≤ 3 }

theorem state_applies {s : Situation} (h : stateNorm.scope s) (ht : s.theological = false) : stateNorm.applies s := by
  refine ⟨h, ?_⟩
  intro e he
  have : e = theological := by simpa [stateNorm] using he
  subst this
  simp [theological, ht]

theorem unsettled : ¬ Settled cantonNorm stateNorm ∧ ¬ Settled stateNorm cantonNorm :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- Wherever the cantonal duty applies outside theological institutions, no contract honours both. -/
theorem collides (s : Situation) (h : cantonNorm.scope s) (ht : s.theological = false) :
    Collide cantonNorm stateNorm s := by
  refine ⟨Norm.applies_of_no_exceptions rfl h, state_applies ⟨h.2.1, h.2.2.1⟩ ht, ?_⟩
  intro c ⟨h₁, y, _, h₂⟩
  have := h₁.1.symm.trans h₂
  cases this

/-- A docent employed at a university in Goražde, elected for five years, asks for a contract of indefinite
duration. -/
def witness : Situation :=
  { title := .docent, inCanton := true, theological := false, employed := true, requested := true }

/-- If the indefinite contract is the more favourable one, the rector must sign it within three months; the framework law allows only one for
the five years of the election. Two legal orders, neither norm yields: genuine. -/
theorem conflict (h : Determined [moreFavourable] witness) : GenuineConflict cantonNorm stateNorm :=
  ⟨witness, collides witness ⟨rfl, rfl, by decide, rfl, h moreFavourable (List.mem_singleton.mpr rfl)⟩ rfl, unsettled⟩

/-- Control: without a request ZVO čl. 86 st. 2 alone governs and says what OZVO says. -/
theorem no_collide_without_request : ¬ Collide cantonNorm stateNorm { witness with requested := false } := by
  intro h
  exact absurd h.1.1.2.2.2.1 (by decide)

/-- Control: at a theological faculty the framework law does not apply (čl. 65), so nothing collides. -/
theorem no_collide_theological (s : Situation) (h : s.theological = true) : ¬ Collide cantonNorm stateNorm s :=
  not_collide_of_defeated_right ⟨theological, by simp [stateNorm], h⟩

end BihLaw.Findings.Bih0734CrossCheck
