import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0833: re-election of a lector and of a senior assistant: lector 'bez mogućnosti reizbora', senior assistant 'isključivo ako postigne stepen trećeg ciklusa' (Okvirni zakon o visokom obrazovanju čl. 33 st. 1) vs a lector re-elected, a senior assistant re-elected once without a doctorate (Kanton Sarajevo Zakon o visokom obrazovanju čl. 117 st. 1 tač. b, c, d)

Formalized in MH-815, in the shape of the certified BIH-0324 (Republika Srpska) and BIH-0276 (Unsko-sanski kanton).

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09):
* čl. 33 st. 1: 'Period na koji se bira akademsko osoblje na univerzitetu je: … viši asistent na period od pet godina s
  mogućnošću ponovnog izbora isključivo ako postigne stepen trećeg ciklusa; lektor na period od pet godina bez mogućnosti
  reizbora; …'
* čl. 27 st. 2 gives one list of titles for 'naučnonastavna i umjetnička zvanja'; čl. 29 lets an art-teaching senior
  assistant be elected without a doctorate.

Zakon o visokom obrazovanju (Službene novine Kantona Sarajevo 36/22, 28/25; 28/25 did not change these provisions):
* čl. 117 st. 1: 'b) viši asistent na period od pet godina s mogućnošću jednog ponovnog izbora u isto zvanje; c) viši
  asistent u umjetničko-nastavnom zvanju na period od pet godina sa mogućnošću jednog ponovnog izbora u isto zvanje
  isključivo ukoliko nakon izbora ostvari javno predstavljene oblike umjetničkog stvaralaštva, što se bliže uređuje statutom
  visokoškolske ustanove; d) lektor na period od pet godina s mogućnošću ponovnog izbora i mogućnosti napredovanja u višeg
  lektora uz uslov da objavi tri rada u relevantnim naučnim časopisima;'
* čl. 112 st. 2 tač. b, c: a senior assistant and a lector need the second cycle only.
* čl. 176 st. 1–3: staff elected under the earlier law keep, for one election period, the right to be elected under the
  conditions of that law; the competition under the present law follows after that.

Modelling choices.
* Situation: a member of a university's academic staff in Kanton Sarajevo whose term ends and who stands for the same title.
  `qualifies`: meets the general conditions of election (čl. 116, 119), which the KS possibility of re-election presupposes.
* Conduct: whether the senate re-elects (`Bool`).
* The condition of tač. d ('uz uslov da objavi tri rada') belongs to the advancement to senior lector, not to re-election.
  The possibility of re-election in tač. d has no number.
* Čl. 176 is written as an exception of the KS norms: a person elected under the earlier law first has one election under
  that law. This is the narrower reading of the KS side; the witnesses were first elected under 36/22.
* The framework's 'bez mogućnosti reizbora' is a prohibition, and 'isključivo ako' forbids re-election without the third
  cycle. Čl. 33 st. 1 fixes these rules itself; čl. 63 st. 2 leaves to the cantons only what it does not regulate.
* `Reading`: whether the framework's rule for a senior assistant also covers the art-teaching title. Its words make no
  difference, and čl. 27 st. 2 has one list for both (`.allTitles`); but čl. 29 asks no doctorate for art titles, so it
  could be meant for scientific-teaching ones only (`.scienceOnly`). `conflict_art` rests on the first,
  `no_collision_art_scienceOnly` shows the second removes that limb. The lector and the scientific-teaching senior assistant
  do not depend on it.
* Theological institutions are outside the framework (čl. 65 st. 1): an exception of its norms. The KS law has no such clause.
* Binding force: framework čl. 63 st. 1. Whether the State could bind the cantons in higher education is a constitutional
  question this module does not decide. No clause of either act orders the norms (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0833

/-- The titles concerned. -/
inductive Title where
  | lector
  /-- 'viši asistent' in a scientific-teaching title. -/
  | seniorAssistant
  /-- 'viši asistent u umjetničko-nastavnom zvanju'. -/
  | artSeniorAssistant
  deriving Repr, DecidableEq

/-- A member of a university's academic staff whose term ends and who stands for election to the same title. -/
structure Candidate where
  /-- The title held and stood for again. -/
  title : Title
  /-- How many times elected to that title so far. -/
  elections : Nat
  /-- Has reached the degree of the third cycle. -/
  thirdCycle : Bool
  /-- Has publicly presented artistic work since the election (KS čl. 117 st. 1 tač. c). -/
  publicWork : Bool
  /-- Meets the general conditions of election (KS čl. 116, 119). -/
  qualifies : Bool
  /-- Holds the title by an election under the law in force before 36/22 (KS čl. 176 st. 1). -/
  underEarlierLaw : Bool
  /-- Works at a theological faculty, school or academy (framework čl. 65 st. 1). -/
  theological : Bool
  deriving Repr

/-- Which senior assistants framework čl. 33 st. 1 indent 2 covers. -/
inductive Reading where
  /-- Every senior assistant, also in an art-teaching title. -/
  | allTitles
  /-- Those in a scientific-teaching title only. -/
  | scienceOnly
  deriving Repr, DecidableEq

/-- The senior assistants the reading covers. -/
def Reading.covers : Reading → Title → Prop
  | .allTitles, t => t = .seniorAssistant ∨ t = .artSeniorAssistant
  | .scienceOnly, t => t = .seniorAssistant

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09",
    article := article }

def ksSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law,
    act := "Zakon o visokom obrazovanju",
    gazette := "Službene novine Kantona Sarajevo 36/22, 28/25",
    article := article }

/-- Framework čl. 65 st. 1: 'Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije.' -/
def theologicalExempt : Exception Candidate :=
  { source := frameworkSource "čl. 65 st. 1", holds := fun s => s.theological = true }

/-- KS čl. 176 st. 1–3: one election under the conditions of the earlier law comes first. -/
def earlierLaw : Exception Candidate :=
  { source := ksSource "čl. 176 st. 1–3", holds := fun s => s.underEarlierLaw = true }

/-- Framework čl. 33 st. 1, indent 3: 'lektor na period od pet godina bez mogućnosti reizbora'.

Conditions encoded: a lector at a university elected to the title before. Exception: čl. 65 st. 1. Compliant: not
re-elected. -/
def frameworkLector : Norm Candidate Bool :=
  { source := frameworkSource "čl. 33 st. 1"
    scope := fun s => s.title = .lector ∧ 1 ≤ s.elections
    exceptions := [theologicalExempt]
    deontic := .duty fun _ reelected => reelected = false }

/-- Framework čl. 33 st. 1, indent 2: 'viši asistent na period od pet godina s mogućnošću ponovnog izbora isključivo ako
postigne stepen trećeg ciklusa'.

Conditions encoded: a senior assistant the reading covers, elected to the title before, without the third cycle.
Exception: čl. 65 st. 1. Compliant: not re-elected. -/
def frameworkSenior (r : Reading) : Norm Candidate Bool :=
  { source := frameworkSource "čl. 33 st. 1"
    scope := fun s => r.covers s.title ∧ 1 ≤ s.elections ∧ s.thirdCycle = false
    exceptions := [theologicalExempt]
    deontic := .duty fun _ reelected => reelected = false }

/-- KS čl. 117 st. 1 tač. d: 'lektor na period od pet godina s mogućnošću ponovnog izbora'.

Conditions encoded: a lector elected before (any number of times) who meets the general conditions. Exception: čl. 176.
Allowed: re-election. -/
def ksLector : Norm Candidate Bool :=
  { source := ksSource "čl. 117 st. 1 tač. d"
    scope := fun s => s.title = .lector ∧ 1 ≤ s.elections ∧ s.qualifies = true
    exceptions := [earlierLaw]
    deontic := .permission fun _ reelected => reelected = true }

/-- KS čl. 117 st. 1 tač. b: 'viši asistent na period od pet godina s mogućnošću jednog ponovnog izbora u isto zvanje'.

Conditions encoded: a senior assistant (the art-teaching one has its own rule, tač. c) elected once, who meets the general
conditions. Exception: čl. 176. Allowed: re-election. -/
def ksSenior : Norm Candidate Bool :=
  { source := ksSource "čl. 117 st. 1 tač. b"
    scope := fun s => s.title = .seniorAssistant ∧ s.elections = 1 ∧ s.qualifies = true
    exceptions := [earlierLaw]
    deontic := .permission fun _ reelected => reelected = true }

/-- KS čl. 117 st. 1 tač. c: an art-teaching senior assistant, 'isključivo ukoliko nakon izbora ostvari javno
predstavljene oblike umjetničkog stvaralaštva'.

Conditions encoded: that title, elected once, the public artistic work, the general conditions. Exception: čl. 176.
Allowed: re-election. -/
def ksArtSenior : Norm Candidate Bool :=
  { source := ksSource "čl. 117 st. 1 tač. c"
    scope := fun s => s.title = .artSeniorAssistant ∧ s.elections = 1 ∧ s.publicWork = true ∧ s.qualifies = true
    exceptions := [earlierLaw]
    deontic := .permission fun _ reelected => reelected = true }

/-- Witness: a lector of a foreign language at a faculty of a university in Kanton Sarajevo, first elected in 2023 under
36/22, whose five years end in 2028 and who applies for the same title. -/
def witness : Candidate :=
  { title := .lector, elections := 1, thirdCycle := false, publicWork := false, qualifies := true,
    underEarlierLaw := false, theological := false }

/-- Witness: a senior assistant first elected in 2023, with the second cycle only when the five years end. -/
def witnessSenior : Candidate := { witness with title := .seniorAssistant }

/-- Witness: the same in an art-teaching title, with publicly presented artistic work since the election. -/
def witnessArt : Candidate := { witness with title := .artSeniorAssistant, publicWork := true }

/-- In the lector witness both norms govern: the KS law allows re-election, the framework forbids any re-election of a
lector. Different legal orders and no deferring clause: genuine. -/
theorem conflict : GenuineConflict frameworkLector ksLector :=
  ⟨witness,
    ⟨⟨⟨rfl, show 1 ≤ 1 by decide⟩, by simp [frameworkLector, theologicalExempt, witness]⟩,
      ⟨⟨rfl, show 1 ≤ 1 by decide, rfl⟩, by simp [ksLector, earlierLaw, witness]⟩,
      ⟨true, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- In the senior-assistant witness the KS law allows one re-election without a doctorate; the framework allows it only
with the third cycle. This holds on either reading. Genuine as above. -/
theorem conflict_senior (r : Reading) : GenuineConflict (frameworkSenior r) ksSenior :=
  ⟨witnessSenior,
    ⟨⟨⟨by cases r <;> simp [Reading.covers, witnessSenior], show 1 ≤ 1 by decide, rfl⟩,
        by simp [frameworkSenior, theologicalExempt, witnessSenior, witness]⟩,
      ⟨⟨rfl, rfl, rfl⟩, by simp [ksSenior, earlierLaw, witnessSenior, witness]⟩,
      ⟨true, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (show Jurisdiction.state ≠ .canton "Sarajevo" by decide) (fun h => h) (fun h => h)⟩

/-- The same for an art-teaching senior assistant, if the framework's rule covers art titles. -/
theorem conflict_art : GenuineConflict (frameworkSenior .allTitles) ksArtSenior :=
  ⟨witnessArt,
    ⟨⟨⟨Or.inr rfl, show 1 ≤ 1 by decide, rfl⟩,
        by simp [frameworkSenior, theologicalExempt, witnessArt, witness]⟩,
      ⟨⟨rfl, rfl, rfl, rfl⟩, by simp [ksArtSenior, earlierLaw, witnessArt, witness]⟩,
      ⟨true, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- If it covers scientific-teaching titles only, KS tač. c collides with nothing in it. -/
theorem no_collision_art_scienceOnly (s : Candidate) :
    ¬ Collide (frameworkSenior .scienceOnly) ksArtSenior s := by
  intro ⟨⟨⟨h1, _⟩, _⟩, ⟨⟨h2, _⟩, _⟩, _⟩
  exact Title.noConfusion ((show s.title = .seniorAssistant from h1).symm.trans h2)

/-- Control: a senior assistant who has reached the third cycle is outside the framework's prohibition. -/
theorem no_collision_with_doctorate (r : Reading) :
    ¬ Collide (frameworkSenior r) ksSenior { witnessSenior with thirdCycle := true } := by
  intro ⟨⟨⟨_, _, h⟩, _⟩, _⟩
  exact Bool.noConfusion h

/-- Control: the first election of a lector is under neither re-election rule. -/
theorem no_collision_first : ¬ Collide frameworkLector ksLector { witness with elections := 0 } := by
  intro ⟨⟨⟨_, h⟩, _⟩, _⟩
  exact absurd h (show ¬ 1 ≤ 0 by decide)

/-- Control: a lector elected under the earlier law is first re-elected under that law (KS čl. 176), outside tač. d. -/
theorem no_collision_earlier_law :
    ¬ Collide frameworkLector ksLector { witness with underEarlierLaw := true } :=
  not_collide_of_defeated_right ⟨earlierLaw, by simp [ksLector], rfl⟩

end BihLaw.Findings.Bih0833
