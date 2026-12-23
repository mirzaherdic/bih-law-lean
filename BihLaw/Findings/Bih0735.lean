import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0735: an assistant's (senior assistant's) period of election extended by two (five) years at request (Bosansko-podrinjski kanton Goražde Закон о високом образовању čl. 75 st. 5–6) vs assistant for four years 'bez mogućnosti reizbora', senior assistant for five, re-elected only with a third-cycle degree (Okvirni zakon o visokom obrazovanju čl. 33 st. 1, 4)

Formalized in MH-762.

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09; the corpus text is 59/07
with 59/09 applied by hand; 59/09 changed only čl. 6 and čl. 61), čl. 33:
* st. 1: 'Period na koji se bira akademsko osoblje na univerzitetu je: - asistent na period od četiri godine bez mogućnosti
  reizbora; - viši asistent na period od pet godina s mogućnošću ponovnog izbora isključivo ako postigne stepen trećeg
  ciklusa; …'
* st. 4: 'Akademsko osoblje zaključuje ugovor o radu … na određeno vrijeme, i to na period na koji je izabran. …'

Закон о високом образовању (Službene novine Bosansko-podrinjskog kantona Goražde 3/26; one version, no amending act found;
the gazette prints the Serbian edition, in Cyrillic), čl. 75:
* st. 1: 'а) асистент на период од четири године без могућности реизбора; б) виши асистент на период од пет година с
  могућношћу поновног избора ако постигне степен трећег циклуса'.
* st. 5: 'Ако није стекао услове за избор у више звање, асистенту ће се, на његов захтјев, период на који је изабран
  продужити за двије године.'
* st. 6: 'Ако није стекао услове за избор у више звање, вишем асистенту ће се, на његов захтјев, период на који је изабран
  продужити за пет година.'
* čl. 78 st. 6: the proposal for the 'продужење периода на који је изабран асистент, односно виши асистент' goes to the
  senate.

Modelling choices.
* Situation: an assistant or senior assistant at a university in the canton whose period of election ends: whether the
  conditions for the higher title are met, whether the person asks for the extension, whether the third-cycle degree is
  attained.
* Conduct: the length in months of the one period of election the institution lets run ('period na koji je izabran'),
  a possible later re-election not counted.
* Unlike the USK law of the certified BIH-0280 ('moguće je produžiti saradnički staž'), the BPK law speaks of the very
  quantity the framework fixes, 'период на који је изабран', and makes its extension a duty on request ('ће се …
  продужити'). So the doubt whether an extension is a re-election does not matter: the framework fixes the period at four
  (five) years, and the BPK law makes it six (ten). St. 4 of the framework ties the contract to the same period.
* The framework states a value, not a minimum ('na period od četiri godine'); read here as a ceiling (at most), the weaker
  duty, which is enough.
* BPK čl. 92 (time limits stand still during maternity leave, long illness and the like) is not in play: months are
  counted without such time, and the witness has had none.
* People elected before the BPK law came into force keep their titles 'до истека периода на које су бирани' (čl. 155 st. 1);
  whether st. 5–6 may extend that period is left open: an `Exception` of the BPK norms. The witness is elected under the
  new law.
* The university case only: for an assistant at a college the framework has the same four years in st. 3; not needed.
* Theological institutions are outside the framework law (čl. 65 st. 1): an `Exception` of its norm. The BPK law has no such clause.
* Binding force: framework čl. 63 st. 1 ('kantonalni zakoni iz oblasti visokog obrazovanja uskladit će se s odredbama
  ovog zakona'). Whether the State could bind the cantons in higher education is a constitutional question this module
  does not decide (as in the certified BIH-0278, BIH-0280, BIH-0326 and BIH-0328). Two legal orders and no clause of
  either act by which one norm yields to the other: `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih0735

/-- An assistant or senior assistant in Bosansko-podrinjski kanton Goražde whose period of election ends. -/
structure Staff where
  /-- At a university, not a college (framework čl. 33 st. 1; BPK čl. 75 st. 1). -/
  atUniversity : Bool
  /-- In the title of senior assistant ('viši asistent'); otherwise assistant. -/
  senior : Bool
  /-- Has met the conditions for election to the higher title ('стекао услове за избор у више звање'). -/
  conditionsForHigher : Bool
  /-- Has asked for the extension ('на његов захтјев'). -/
  requested : Bool
  /-- Has attained the third-cycle degree. -/
  thirdCycleDegree : Bool
  /-- Elected to the title before the BPK law came into force (čl. 155 st. 1). -/
  electedBeforeLaw : Bool
  /-- The institution is a theological faculty or school. -/
  theological : Bool
  deriving Repr

/-- Four years in months. -/
def assistantPeriod : Nat := 48

/-- Five years in months. -/
def seniorPeriod : Nat := 60

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09",
    article := article }

def bpkSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
    act := "Закон о високом образовању",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 3/26",
    article := article }

/-- Framework čl. 65 st. 1: 'Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije.' -/
def frameworkTheological : Exception Staff :=
  { source := frameworkSource "čl. 65 st. 1", holds := fun s => s.theological = true }

/-- BPK čl. 155 st. 1: 'Лица изабрана у академска звања … која та звања имају на дан ступања на снагу овог Закона задржавају та
звања до истека периода на које су бирани.' -/
def earlierElected : Exception Staff :=
  { source := bpkSource "čl. 155 st. 1", holds := fun s => s.electedBeforeLaw = true }

/-- Framework čl. 33 st. 1, indent 1, with st. 4: 'asistent na period od četiri godine bez mogućnosti reizbora'.

Conditions encoded: an assistant at a university. Exception: čl. 65. Compliant: a period of at most four years. -/
def frameworkAssistant : Norm Staff Nat :=
  { source := frameworkSource "čl. 33 st. 1, st. 4"
    scope := fun s => s.atUniversity = true ∧ s.senior = false
    exceptions := [frameworkTheological]
    deontic := .duty fun _ months => months ≤ assistantPeriod }

/-- BPK čl. 75 st. 5: 'Ако није стекао услове за избор у више звање, асистенту ће се, на његов захтјев, период на који је
изабран продужити за двије године.'

Conditions encoded: an assistant (at a university or a college) who has not met the conditions for the higher title and
asks. Exception: čl. 155 st. 1. Compliant: the period is four years and two more. -/
def bpkAssistant : Norm Staff Nat :=
  { source := bpkSource "čl. 75 st. 5"
    scope := fun s => s.senior = false ∧ s.conditionsForHigher = false ∧ s.requested = true
    exceptions := [earlierElected]
    deontic := .duty fun _ months => months = assistantPeriod + 24 }

/-- Witness: an assistant at a faculty of a university in the canton (a hypothetical case), elected for four years under
the BPK law, who has not finished the second cycle by their end and asks for the extension. -/
def witness : Staff :=
  { atUniversity := true, senior := false, conditionsForHigher := false, requested := true,
    thirdCycleDegree := false, electedBeforeLaw := false, theological := false }

theorem framework_applies : frameworkAssistant.applies witness := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he
  cases List.mem_singleton.mp he
  exact Bool.noConfusion

theorem bpk_applies : bpkAssistant.applies witness := by
  refine ⟨⟨rfl, rfl, rfl⟩, ?_⟩
  intro e he
  cases List.mem_singleton.mp he
  exact Bool.noConfusion

/-- In the witness both norms govern: the BPK law obliges the institution to extend the assistant's period to six years; the
framework fixes it at four, without re-election. Different legal orders and no deferring clause: genuine. -/
theorem conflict : GenuineConflict frameworkAssistant bpkAssistant := by
  refine ⟨witness, ⟨framework_applies, bpk_applies, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro m ⟨hf, ht⟩
  have hf' : m ≤ 48 := hf
  have ht' : m = 48 + 24 := ht
  omega

/-- Framework čl. 33 st. 1, indent 2, with st. 4: 'viši asistent na period od pet godina s mogućnošću ponovnog izbora
isključivo ako postigne stepen trećeg ciklusa'.

Conditions encoded: a senior assistant at a university without the third-cycle degree (with it a second period is open by
re-election). Exception: čl. 65. Compliant: a period of at most five years. -/
def frameworkSenior : Norm Staff Nat :=
  { source := frameworkSource "čl. 33 st. 1, st. 4"
    scope := fun s => s.atUniversity = true ∧ s.senior = true ∧ s.thirdCycleDegree = false
    exceptions := [frameworkTheological]
    deontic := .duty fun _ months => months ≤ seniorPeriod }

/-- BPK čl. 75 st. 6: 'Ако није стекао услове за избор у више звање, вишем асистенту ће се, на његов захтјев, период на који
је изабран продужити за пет година.'

Conditions encoded: a senior assistant who has not met the conditions for the higher title and asks. Exception: čl. 155
st. 1. Compliant: the period is five years and five more. -/
def bpkSenior : Norm Staff Nat :=
  { source := bpkSource "čl. 75 st. 6"
    scope := fun s => s.senior = true ∧ s.conditionsForHigher = false ∧ s.requested = true
    exceptions := [earlierElected]
    deontic := .duty fun _ months => months = seniorPeriod + 60 }

/-- The same collision for a senior assistant without a doctorate: ten years under the BPK law, at most five under the
framework. -/
theorem conflict_senior : GenuineConflict frameworkSenior bpkSenior := by
  refine ⟨{ witness with senior := true }, ⟨⟨⟨rfl, rfl, rfl⟩, ?_⟩, ⟨⟨rfl, rfl, rfl⟩, ?_⟩, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · intro e he
    cases List.mem_singleton.mp he
    exact Bool.noConfusion
  · intro e he
    cases List.mem_singleton.mp he
    exact Bool.noConfusion
  · intro m ⟨hf, ht⟩
    have hf' : m ≤ 60 := hf
    have ht' : m = 60 + 60 := ht
    omega

/-- Control: without a request there is no extension and nothing collides. -/
theorem no_collision_without_request :
    ¬ Collide frameworkAssistant bpkAssistant { witness with requested := false } := by
  intro ⟨_, ⟨⟨_, _, h⟩, _⟩, _⟩
  exact Bool.noConfusion h

end BihLaw.Findings.Bih0735
