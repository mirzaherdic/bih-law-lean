import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0664: an assistant's (senior assistant's) period of election extended by two (five) years at request (Tuzlanski kanton Zakon o visokom obrazovanju čl. 74 st. 5–6) vs assistant for four years 'bez mogućnosti reizbora', senior assistant for five, re-elected only with a third-cycle degree (Okvirni zakon o visokom obrazovanju čl. 33 st. 1, 4)

Formalized in MH-734.

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09; the corpus text is 59/07
with 59/09 applied by hand; 59/09 changed only čl. 6 and čl. 61), čl. 33:
* st. 1: 'Period na koji se bira akademsko osoblje na univerzitetu je: - asistent na period od četiri godine bez mogućnosti
  reizbora; - viši asistent na period od pet godina s mogućnošću ponovnog izbora isključivo ako postigne stepen trećeg
  ciklusa; …'
* st. 4: 'Akademsko osoblje zaključuje ugovor o radu … na određeno vrijeme, i to na period na koji je izabran. …'

Zakon o visokom obrazovanju (Službene novine Tuzlanskog kantona 21/21 – prečišćeni tekst, 22/21 – autentično tumačenje,
5/22, 11/22, 16/22, 5/25, 14/25; the amending laws applied to the consolidated text), čl. 74:
* st. 1: 'a) asistent na period od četiri godine bez mogućnosti reizbora; b) viši asistent na period od pet godina s
  mogućnošću ponovnog izbora ako postigne stepen trećeg ciklusa'.
* st. 5: 'Ako nije stekao uslove za izbor u više zvanje asistentu će se, na njegov zahtjev, period na koji je izabran
  produžiti za dvije godine.'
* st. 6: 'Ako nije stekao uslove za izbor u više zvanje višem asistentu će se, na njegov zahtjev, period na koji je izabran
  produžiti za pet godina.'
* čl. 77 st. 6: the proposal for the 'produženje perioda na koji je izabran asistent, odnosno viši asistent' goes to the
  senate.

Modelling choices.
* Situation: an assistant or senior assistant at a university in the canton whose period of election ends: whether the
  conditions for the higher title are met, whether the person asks for the extension, whether the third-cycle degree is
  attained.
* Conduct: the length in months of the one period of election the institution lets run ('period na koji je izabran'),
  a possible later re-election not counted.
* Unlike the USK law of the certified BIH-0280 ('moguće je produžiti saradnički staž'), the TK law speaks of the very
  quantity the framework fixes, 'period na koji je izabran', and makes its extension a duty on request ('će se …
  produžiti'). So the doubt whether an extension is a re-election does not matter: the framework fixes the period at four
  (five) years, and the TK law makes it six (ten). St. 4 of the framework ties the contract to the same period.
* The framework states a value, not a minimum ('na period od četiri godine'); read here as a ceiling (at most), the weaker
  duty, which is enough.
* TK čl. 91 st. 1 (time limits stand still during maternity leave, long illness and the like) is not in play: months are
  counted without such time, and the witness has had none.
* The university case only: for an assistant at a college the framework has the same four years in st. 3; not needed.
* Theological institutions are outside both laws (framework čl. 65 st. 1, TK čl. 160 st. 1): an `Exception` of each norm.
* Binding force: framework čl. 63 st. 1 ('kantonalni zakoni iz oblasti visokog obrazovanja uskladit će se s odredbama
  ovog zakona'). Whether the State could bind the cantons in higher education is a constitutional question this module
  does not decide (as in the certified BIH-0278, BIH-0280, BIH-0326 and BIH-0328). Two legal orders and no clause of
  either act by which one norm yields to the other: `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih0664

/-- An assistant or senior assistant in Tuzlanski kanton whose period of election ends. -/
structure Staff where
  /-- At a university, not a college (framework čl. 33 st. 1; TK čl. 74 st. 1). -/
  atUniversity : Bool
  /-- In the title of senior assistant ('viši asistent'); otherwise assistant. -/
  senior : Bool
  /-- Has met the conditions for election to the higher title ('stekao uslove za izbor u više zvanje'). -/
  conditionsForHigher : Bool
  /-- Has asked for the extension ('na njegov zahtjev'). -/
  requested : Bool
  /-- Has attained the third-cycle degree. -/
  thirdCycleDegree : Bool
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

def tkSource (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law,
    act := "Zakon o visokom obrazovanju",
    gazette := "Službene novine Tuzlanskog kantona 21/21 – prečišćeni tekst, 22/21 – autentično tumačenje, 5/22, 11/22, 16/22, 5/25, 14/25",
    article := article }

/-- Framework čl. 65 st. 1: 'Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije.' -/
def frameworkTheological : Exception Staff :=
  { source := frameworkSource "čl. 65 st. 1", holds := fun s => s.theological = true }

/-- TK čl. 160 st. 1: 'Odredbe ovog zakona ne odnose se na teološke fakultete i visoke teološke škole.' -/
def tkTheological : Exception Staff :=
  { source := tkSource "čl. 160 st. 1", holds := fun s => s.theological = true }

/-- Framework čl. 33 st. 1, indent 1, with st. 4: 'asistent na period od četiri godine bez mogućnosti reizbora'.

Conditions encoded: an assistant at a university. Exception: čl. 65. Compliant: a period of at most four years. -/
def frameworkAssistant : Norm Staff Nat :=
  { source := frameworkSource "čl. 33 st. 1, st. 4"
    scope := fun s => s.atUniversity = true ∧ s.senior = false
    exceptions := [frameworkTheological]
    deontic := .duty fun _ months => months ≤ assistantPeriod }

/-- TK čl. 74 st. 5: 'Ako nije stekao uslove za izbor u više zvanje asistentu će se, na njegov zahtjev, period na koji je
izabran produžiti za dvije godine.'

Conditions encoded: an assistant (at a university or a college) who has not met the conditions for the higher title and
asks. Exception: čl. 160 st. 1. Compliant: the period is four years and two more. -/
def tkAssistant : Norm Staff Nat :=
  { source := tkSource "čl. 74 st. 5"
    scope := fun s => s.senior = false ∧ s.conditionsForHigher = false ∧ s.requested = true
    exceptions := [tkTheological]
    deontic := .duty fun _ months => months = assistantPeriod + 24 }

/-- Witness: an assistant at a faculty of the University of Tuzla (a hypothetical case), elected for four years, who has
not finished the second cycle by their end and asks for the extension. -/
def witness : Staff :=
  { atUniversity := true, senior := false, conditionsForHigher := false, requested := true,
    thirdCycleDegree := false, theological := false }

theorem framework_applies : frameworkAssistant.applies witness := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he
  cases List.mem_singleton.mp he
  exact Bool.noConfusion

theorem tk_applies : tkAssistant.applies witness := by
  refine ⟨⟨rfl, rfl, rfl⟩, ?_⟩
  intro e he
  cases List.mem_singleton.mp he
  exact Bool.noConfusion

/-- In the witness both norms govern: the TK law obliges the institution to extend the assistant's period to six years; the
framework fixes it at four, without re-election. Different legal orders and no deferring clause: genuine. -/
theorem conflict : GenuineConflict frameworkAssistant tkAssistant := by
  refine ⟨witness, ⟨framework_applies, tk_applies, ?_⟩,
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

/-- TK čl. 74 st. 6: 'Ako nije stekao uslove za izbor u više zvanje višem asistentu će se, na njegov zahtjev, period na koji
je izabran produžiti za pet godina.'

Conditions encoded: a senior assistant who has not met the conditions for the higher title and asks. Exception: čl. 160
st. 1. Compliant: the period is five years and five more. -/
def tkSenior : Norm Staff Nat :=
  { source := tkSource "čl. 74 st. 6"
    scope := fun s => s.senior = true ∧ s.conditionsForHigher = false ∧ s.requested = true
    exceptions := [tkTheological]
    deontic := .duty fun _ months => months = seniorPeriod + 60 }

/-- The same collision for a senior assistant without a doctorate: ten years under the TK law, at most five under the
framework. -/
theorem conflict_senior : GenuineConflict frameworkSenior tkSenior := by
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
    ¬ Collide frameworkAssistant tkAssistant { witness with requested := false } := by
  intro ⟨_, ⟨⟨_, _, h⟩, _⟩, _⟩
  exact Bool.noConfusion h

end BihLaw.Findings.Bih0664
