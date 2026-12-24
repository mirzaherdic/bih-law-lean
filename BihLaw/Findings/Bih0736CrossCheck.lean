import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0736, cross-check (MH-1123)

Second formalization, written without reading `BihLaw.Findings.Bih0736` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim in MH-1123 and the text in `corpus/`: OZVO = Okvirni zakon o
visokom obrazovanju u BiH (59/07, 59/09), ZVO = Закон о високом образовању of Bosansko-podrinjski kanton Goražde (3/26).

**The text.** OZVO čl. 28, "Minimalni uslovi za izbor akademskog osoblja u naučnonastavna zvanja": associate professor
"proveden najmanje jedan izborni period u zvanju docenta, te najmanje pet naučnih radova …, objavljena knjiga i
originalni stručni uspjeh …, sve nakon izbora u zvanje docenta, mentorstvo kandidata za stepen drugog ciklusa"; full
professor "proveden najmanje jedan izborni period u zvanju vanrednog profesora, najmanje dvije objavljene knjige,
najmanje osam naučnih radova …, te uspješno mentorstvo kandidata za stepen drugog i trećeg ciklusa". ZVO čl. 81 st. 1
repeats both. St. 6: where the candidate "није могао испунити услов менторство … из разлога што у два изборна периода у
звању доцента, односно ванредног професора није био организован други, односно трећи циклус студија, уводи се
еквиваленција односно супституција менторства са три додатна научна рада …, у односу на минималне услове утврђене
законом". Čl. 78 st. 3 states the substitution in general; st. 6 gives its conditions.

**A minimum is a floor.** The canton may ask for more, not for something else: more papers are no mentorship, and
čl. 28 has no clause for a candidate who had no one to mentor. Čl. 34's "kriterijima određenim zakonom, statutom" governs
the competition and adds criteria; it does not lower the minimum.

**'други, односно трећи'**: read cycle by cycle. A missing mentorship is replaced only if that cycle was the one not
organised in the two periods. Čl. 2 st. 1 хх) and ии) of ZVO describe professional success and mentorship and add no
exemption. Arts titles (OZVO čl. 29) ask for no mentorship and are outside both norms.

**Which law the canton must follow.** OZVO čl. 63 st. 1: the cantonal laws on higher education "uskladit će se s
odredbama ovog zakona"; st. 2 leaves the cantons only "pitanja … koja nisu regulirana ovim zakonom". ZVO čl. 15 applies
the framework law to questions ZVO does not regulate, so it gives way in nothing it does regulate. Neither norm yields.
-/

namespace BihLaw.Findings.Bih0736CrossCheck

open BihLaw

inductive Target where
  /-- "vanredni profesor" -/
  | associate
  /-- "redovni profesor" -/
  | full
  deriving DecidableEq, Repr

/-- A candidate for associate or full professor in a scientific-teaching title. Everything counted here arose after
the election to the previous title. -/
structure Situation where
  target : Target
  inCanton : Bool
  /-- the election was not begun under the earlier law (ZVO čl. 155 st. 2 ends those under the old rules) -/
  begunUnderZvo : Bool
  /-- a theological faculty, school or academy (OZVO čl. 65) -/
  theological : Bool
  /-- election periods spent in the previous title -/
  periods : Nat
  papers : Nat
  books : Nat
  /-- "originalni stručni uspjeh kao što je projekat, patent ili originalni metod" -/
  professionalSuccess : Bool
  mentoredSecond : Bool
  mentoredThird : Bool
  /-- the second cycle was not organised in two election periods in the previous title -/
  noSecondCycle : Bool
  /-- the same for the third cycle -/
  noThirdCycle : Bool
  deriving DecidableEq, Repr

inductive Conduct where
  | elect | refuse
  deriving DecidableEq, Repr

/-- "najmanje pet", "najmanje osam naučnih radova" -/
def Target.papers : Target → Nat
  | .associate => 5
  | .full => 8

/-- The conditions other than papers and mentorship (OZVO čl. 28 = ZVO čl. 81 st. 1 а, б). -/
def OtherConditions (s : Situation) : Prop :=
  1 ≤ s.periods ∧
    match s.target with
    | .associate => 1 ≤ s.books ∧ s.professionalSuccess = true
    | .full => 2 ≤ s.books

/-- The mentorship the title asks for. -/
def Mentored (s : Situation) : Prop :=
  match s.target with
  | .associate => s.mentoredSecond = true
  | .full => s.mentoredSecond = true ∧ s.mentoredThird = true

/-- Each mentorship that is missing is missing because its cycle was not organised in two election periods. -/
def MissingExcused (s : Situation) : Prop :=
  2 ≤ s.periods ∧ (s.mentoredSecond = true ∨ s.noSecondCycle = true) ∧
    match s.target with
    | .associate => True
    | .full => s.mentoredThird = true ∨ s.noThirdCycle = true

def Minimum (s : Situation) : Prop := OtherConditions s ∧ s.target.papers ≤ s.papers ∧ Mentored s

def ozvo (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 59/07, 59/09", article }

def zvo (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Закон о високом образовању"
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 3/26", article }

/-- OZVO čl. 65: "Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije." -/
def theological : Exception Situation :=
  { source := ozvo "čl. 65", holds := fun s => s.theological = true }

/-- OZVO čl. 28 (quoted above). Every election to the two titles: no one is elected below the minimum.
Exception: čl. 65. -/
def stateNorm : Norm Situation Conduct :=
  { source := ozvo "čl. 28"
    enacted := 20070815
    scope := fun _ => True
    exceptions := [theological]
    deontic := .duty fun s c => c = .elect → Minimum s }

/-- ZVO čl. 81 st. 6 with st. 1 and čl. 78 st. 3 (quoted above). Conditions: an election in the canton begun under ZVO, all other
minimum conditions met, a mentorship missing because the cycle was not organised in two election periods, and three
papers more than the minimum. The candidate may then be elected. -/
def cantonNorm : Norm Situation Conduct :=
  { source := zvo "čl. 81 st. 6; čl. 78 st. 3"
    enacted := 20260227
    scope := fun s => s.inCanton = true ∧ s.begunUnderZvo = true ∧ OtherConditions s ∧ ¬ Mentored s ∧ MissingExcused s ∧
      s.target.papers + 3 ≤ s.papers
    deontic := .permission fun _ c => c = .elect }

theorem state_applies {s : Situation} (h : stateNorm.scope s) (ht : s.theological = false) : stateNorm.applies s := by
  refine ⟨h, ?_⟩
  intro e he
  have : e = theological := by simpa [stateNorm] using he
  subst this
  simp [theological, ht]

theorem unsettled : ¬ Settled cantonNorm stateNorm ∧ ¬ Settled stateNorm cantonNorm :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- Every use of the substitution is an election below the framework's minimum. -/
theorem collides (s : Situation) (h : cantonNorm.scope s) (ht : s.theological = false) :
    Collide cantonNorm stateNorm s :=
  ⟨Norm.applies_of_no_exceptions rfl h, state_applies trivial ht, .elect, rfl, fun hm => h.2.2.2.1 (hm rfl).2.2⟩

/-- A docent of two election periods at a university in Goražde that organised no second cycle in them, with eight
papers, a book and a project, and no candidate mentored, stands for associate professor. -/
def witness : Situation :=
  { target := .associate, inCanton := true, begunUnderZvo := true, theological := false, periods := 2, papers := 8, books := 1
    professionalSuccess := true, mentoredSecond := false, mentoredThird := false, noSecondCycle := true
    noThirdCycle := true }

/-- ZVO lets the docent be elected; OZVO forbids it without a mentorship. Two legal orders, neither norm yields:
genuine. -/
theorem conflict : GenuineConflict cantonNorm stateNorm :=
  ⟨witness, collides witness (by simp [cantonNorm, OtherConditions, Mentored, MissingExcused, Target.papers, witness])
    rfl, unsettled⟩

/-- An associate professor with eleven papers and two books who mentored in the second cycle, the third not being
organised. -/
def fullWitness : Situation :=
  { witness with target := .full, papers := 11, books := 2, mentoredSecond := true, noSecondCycle := false }

/-- The same for the full professor. -/
theorem conflict_full : GenuineConflictAt cantonNorm stateNorm fullWitness :=
  ⟨collides fullWitness
    (by simp [cantonNorm, OtherConditions, Mentored, MissingExcused, Target.papers, fullWitness, witness]) rfl,
    unsettled⟩

/-- Control: a candidate who has mentored needs no substitution. -/
theorem no_collide_mentored (s : Situation) (h : Mentored s) : ¬ Collide cantonNorm stateNorm s :=
  fun hc => hc.1.1.2.2.2.1 h

/-- Control: at a theological faculty the framework law does not apply (čl. 65), so nothing collides. -/
theorem no_collide_theological (s : Situation) (h : s.theological = true) : ¬ Collide cantonNorm stateNorm s :=
  not_collide_of_defeated_right ⟨theological, by simp [stateNorm], h⟩

end BihLaw.Findings.Bih0736CrossCheck
