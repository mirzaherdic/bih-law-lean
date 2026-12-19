import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0280, cross-check (MH-645)

Second formalization, written without reading `BihLaw.Findings.Bih0280` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-645 and the texts in
`corpus/canton-unsko-sanski/zakon-o-visokom-obrazovanju-na-podrucju-unsko-sanskog-kantona/` (Službeni glasnik
Unsko-sanskog kantona 26/24) and `corpus/state/okvirni-zakon-o-visokom-obrazovanju-u-bosni-i-hercegovini/`
(Službeni glasnik BiH 59/07, 59/09; the 2009 amendment, applied in the corpus, does not touch čl. 33, 63 or 65).

**The cantonal law** (Zakon o visokom obrazovanju na području USK, 26/24).

* čl. 90 st. 5: the cooperative titles at a university include "d) asistent" and "b) viši asistent".
* čl. 96 st. 1: "b) asistent – na period od četiri godine bez mogućnosti ponovnog izbora; … d) viši asistent – na
  period od pet godina s mogućnošću jednog ponovnog izbora isključivo ako postigne stepen trećeg ciklusa;".
* čl. 96 st. 3: "Period na koji se može produžiti saradnički staž: a) akademskom osoblju u zvanju asistenta moguće je
  produžiti saradnički staž u trajanju od dvije godine nakon isteka postojećeg izbornog mandatnog perioda, uz uslov
  da su upisali drugi ili treći ciklus studija; b) akademskom osoblju u zvanju višeg asistenta moguće je produžiti
  saradnički staž u trajanju od tri godine nakon isteka postojećeg izbornog mandatnog perioda, uz uslov da su upisali
  treći ciklus studija ili prijavili doktorsku tezu." A permission: the assistant may be kept, as an assistant, two
  years past the election period.
* čl. 1 st. 2 says the law sets principles and standards "u skladu sa relevantnim odredbama i principima Okvirnog
  zakona": a statement of conformity, not a clause by which the canton's norms give way ('ako … nije drugačije
  određeno'); `yields` is left empty.

**The state framework law** (Okvirni zakon o visokom obrazovanju u BiH, 59/07, 59/09).

* čl. 33 st. 1: "Period na koji se bira akademsko osoblje na univerzitetu je: - asistent na period od četiri godine
  bez mogućnosti reizbora; - viši asistent na period od pet godina s mogućnošću ponovnog izbora isključivo ako
  postigne stepen trećeg ciklusa; …".
* čl. 33 st. 4: "Akademsko osoblje zaključuje ugovor o radu s visokoškolskom ustanovom na određeno vrijeme, i to na
  period na koji je izabran. Nakon isteka tog perioda visokoškolska ustanova dužna je zaključiti novi ugovor o radu sa
  svakim članom akademskog osoblja koji je izabran u isto ili više akademsko zvanje." Read with st. 1: an assistant
  works as an assistant for the four years of the election and no longer; only an election to a higher title (the
  same title is closed to an assistant) carries the employment on.
* čl. 63 st. 1: "Zakoni Republike Srpske i kantonalni zakoni iz oblasti visokog obrazovanja uskladit će se s
  odredbama ovog zakona …": the framework law binds the cantonal legislature on the matters it regulates, and čl. 33
  is one (čl. 63 st. 2 leaves the canton only what the law does not regulate).
* čl. 65: "Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije." An exception
  to čl. 33 (`Exception`).

**The collision.** An assistant at a (non-theological) university whose four-year election period has expired, who
has enrolled in the third cycle and has not been elected to a higher title: čl. 96 st. 3 tač. a lets the university
keep the assistant two more years; čl. 33 st. 1 and 4 end the assistant's employment as such with the period.

**Priority.** A cantonal law against a state law: specialis, posterior and an override clause work only within one
legal order, and neither text yields to the other (`unsettled_of_order_ne`). The conflict is genuine; whether the
state norm is the one to apply (`Prevails`) is not proved: neither is a constitution, and no constitutional clause
giving the state law priority is encoded (the canton's own law professes conformity with it, čl. 1 st. 2).

The senior assistant (tač. b against čl. 33 st. 1 second indent) collides the same way where the senior assistant has
not obtained the third-cycle degree; `seniorCollide` shows it.

Not modelled: the suspension of election deadlines (čl. 111 st. 1 of the cantonal law, during a public office) and
the transitional periods (čl. 139); the witness holds no public office and was elected under the 26/24 law.
-/

namespace BihLaw.Findings.Bih0280CrossCheck

open BihLaw

/-- The cooperative titles at a university the two laws name. -/
inductive Title where
  | assistant
  | seniorAssistant
  | other
  deriving Repr, DecidableEq

/-- A member of the academic staff of a higher-education institution in the Una-Sana Canton when the period of
election expires. -/
structure Situation where
  /-- the institution is a university (čl. 96 st. 1 cantonal; čl. 33 st. 1 state) -/
  university : Bool
  /-- a theological faculty, school or academy (čl. 65 state) -/
  theological : Bool
  title : Title
  /-- the period of election in the title has expired -/
  periodExpired : Bool
  /-- enrolled in the second cycle -/
  enrolledSecond : Bool
  /-- enrolled in the third cycle -/
  enrolledThird : Bool
  /-- has submitted a doctoral thesis -/
  thesisSubmitted : Bool
  /-- has obtained the third-cycle degree -/
  thirdCycleDegree : Bool
  /-- elected to a higher academic title on the expiry of the period -/
  electedHigher : Bool
  deriving Repr, DecidableEq

/-- Whether the institution keeps the person in the cooperative title and employment past the period. -/
structure Conduct where
  keptInTitle : Bool
  deriving Repr, DecidableEq

def usk (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o visokom obrazovanju na području Unsko-sanskog kantona",
    gazette := "Službeni glasnik Unsko-sanskog kantona 26/24", article }

def ozvo (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09", article }

/-- čl. 65 of the framework law: "Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i
akademije." -/
def theologicalException : Exception Situation :=
  { source := ozvo "čl. 65", holds := fun s => s.theological = true }

/-- čl. 96 st. 3 tač. a (cantonal). Conditions: "akademskom osoblju u zvanju asistenta" at a university (st. 1),
"nakon isteka postojećeg izbornog mandatnog perioda", "uz uslov da su upisali drugi ili treći ciklus studija".
Permission: "moguće je produžiti saradnički staž u trajanju od dvije godine": keeping the assistant, or not. -/
def extension : Norm Situation Conduct :=
  { source := usk "čl. 96 st. 3 tač. a"
    scope := fun s => s.university = true ∧ s.title = .assistant ∧ s.periodExpired = true ∧
      (s.enrolledSecond || s.enrolledThird) = true
    deontic := .permission fun _ _ => True }

/-- čl. 33 st. 1 and 4 (state). Conditions: an "asistent" at a university, elected "na period od četiri godine bez
mogućnosti reizbora", with a contract "na period na koji je izabran", the period expired and no election "u … više
akademsko zvanje"; not at a theological institution (čl. 65). Duty: the person is not kept as an assistant past the
period. -/
def termLimit : Norm Situation Conduct :=
  { source := ozvo "čl. 33 st. 1, 4"
    scope := fun s => s.university = true ∧ s.title = .assistant ∧ s.periodExpired = true ∧
      s.electedHigher = false
    exceptions := [theologicalException]
    deontic := .duty fun _ c => c.keptInTitle = false }

/-- The witness: an assistant at a non-theological university of the canton, four-year period expired, enrolled in
the third cycle, not elected to a higher title. -/
def witness : Situation :=
  { university := true, theological := false, title := .assistant, periodExpired := true,
    enrolledSecond := false, enrolledThird := true, thesisSubmitted := false, thirdCycleDegree := false,
    electedHigher := false }

theorem termLimit_applies : termLimit.applies witness := by
  refine ⟨⟨rfl, rfl, rfl, rfl⟩, ?_⟩
  intro e he
  simp [termLimit] at he
  subst he
  intro h
  cases h

theorem collide : Collide extension termLimit witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, termLimit_applies, ⟨true⟩, trivial,
    fun h => Bool.noConfusion h⟩

/-- In the case of the claim an assistant of a university in the Una-Sana Canton reaches the end of the four-year
election period, enrolled in the third cycle and not elected to a higher title. The cantonal čl. 96 st. 3 tač. a lets
the university extend the assistant's cooperative service by two years; the state čl. 33 st. 1 and 4, binding on the
canton by its čl. 63 st. 1, limit the assistant to four years without re-election and the contract to the period of
election. Two legal orders, neither text yielding: the conflict is genuine. -/
theorem conflict : GenuineConflict extension termLimit :=
  ⟨witness, collide, unsettled_of_order_ne (fun h => by cases h) (fun h => h) (fun h => h)⟩

/-! ## The senior assistant -/

/-- čl. 96 st. 3 tač. b (cantonal). Conditions: "akademskom osoblju u zvanju višeg asistenta", at a university,
"nakon isteka postojećeg izbornog mandatnog perioda", "uz uslov da su upisali treći ciklus studija ili prijavili
doktorsku tezu". Permission: the three-year extension. -/
def seniorExtension : Norm Situation Conduct :=
  { source := usk "čl. 96 st. 3 tač. b"
    scope := fun s => s.university = true ∧ s.title = .seniorAssistant ∧ s.periodExpired = true ∧
      (s.enrolledThird || s.thesisSubmitted) = true
    deontic := .permission fun _ _ => True }

/-- čl. 33 st. 1 and 4 (state) for the "viši asistent": re-elected "isključivo ako postigne stepen trećeg ciklusa",
contract for the period of election. Without the degree and without election to a higher title, not kept past the
period. -/
def seniorTermLimit : Norm Situation Conduct :=
  { source := ozvo "čl. 33 st. 1, 4"
    scope := fun s => s.university = true ∧ s.title = .seniorAssistant ∧ s.periodExpired = true ∧
      s.thirdCycleDegree = false ∧ s.electedHigher = false
    exceptions := [theologicalException]
    deontic := .duty fun _ c => c.keptInTitle = false }

def seniorWitness : Situation := { witness with title := .seniorAssistant }

theorem seniorCollide : Collide seniorExtension seniorTermLimit seniorWitness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, ⟨⟨rfl, rfl, rfl, rfl, rfl⟩, ?_⟩, ⟨true⟩,
    trivial, fun h => Bool.noConfusion h⟩
  intro e he
  simp [seniorTermLimit] at he
  subst he
  intro h
  cases h

theorem seniorConflict : GenuineConflict seniorExtension seniorTermLimit :=
  ⟨seniorWitness, seniorCollide, unsettled_of_order_ne (fun h => by cases h) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0280CrossCheck
