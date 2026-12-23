import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0705: an assistant's or senior assistant's election period extended by up to 36 months during a declared natural disaster, epidemic, pandemic or war (Zeničko-dobojski kanton Zakon o visokom obrazovanju čl. 92 st. 2) vs assistant for four years 'bez mogućnosti reizbora', senior assistant for five, re-elected only with a third-cycle degree (Okvirni zakon o visokom obrazovanju čl. 33 st. 1, 4)

Formalized in MH-748; the shape of the certified BIH-0280.

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09; the corpus text is 59/07
with 59/09 applied by hand; 59/09 changed only čl. 6 and čl. 61), čl. 33:
* st. 1: 'Period na koji se bira akademsko osoblje na univerzitetu je: - asistent na period od četiri godine bez mogućnosti
  reizbora; - viši asistent na period od pet godina s mogućnošću ponovnog izbora isključivo ako postigne stepen trećeg
  ciklusa; …'
* st. 4: 'Akademsko osoblje zaključuje ugovor o radu s visokoškolskom ustanovom na određeno vrijeme, i to na period na koji je
  izabran. …'

Zakon o visokom obrazovanju (Službene novine Zeničko-dobojskog kantona 12/22, 15/24 – autentično tumačenje, 5/25, 12/26,
19/26; the amending laws applied to 12/22 in corpus, no official consolidated text):
* čl. 78 st. 1 tač. a, b: the framework's words for assistant and senior assistant.
* čl. 92 st. 2: 'Izuzetno, za vrijeme trajanja proglašenja stanja prirodne nesreće ili stanja epidemije ili pandemije ili
  ratnog stanja, asistent i viši asistent mogu produžiti izborni period, a najduže 36 mjeseci od dana isteka izbornog
  perioda, o čemu konačnu odluku donosi senat visokoškoske ustanove.'
* čl. 80 st. 2 speaks of staff 'kojem je produžen izborni period' and of the 'rok predviđen odlukom o produženju izbornog
  perioda'. čl. 2 tač. i: the 'izborni period' ends 'istekom perioda izbora u akademsko zvanje'.

Modelling choices.
* Situation: an assistant or senior assistant at a university in the canton whose election period ends: for how many months
  from that day such a state stays declared (`declaredMonths`, 0 if none is), whether the senate has granted the
  extension, whether the third-cycle degree is attained.
* Conduct: the length in months of the one election period, extension included; a possible later re-election is not counted.
* ZDK čl. 92 st. 2 is read narrowly: an extension lasts no longer than the declared state and never over 36 months. If it
  may run the full 36 months once granted during the state, the permission is wider and collides the more.
* The framework states a value ('na period od četiri godine'); read as a ceiling, the weaker duty, which is enough. The
  ZDK law extends the very quantity the framework fixes, 'izborni period', so whether an extension is a re-election does
  not matter; st. 4 ties the contract to the same period. The framework has no exception for a disaster, an epidemic or war.
* ZDK čl. 92 st. 1 (time limits stand still during leave, long illness and public office) is not in play: months are
  counted without such time, and the witness has had none.
* The university case only: for an assistant at a college the framework has the same four years in st. 3; not needed.
* Theological institutions are outside both laws (framework čl. 65 st. 1, ZDK čl. 154 st. 1): an `Exception` of each norm.
* ZDK čl. 155 applies the framework to 'pitanja koja nisu bliže uređena ovim zakonom'; the ZDK law regulates this one, so
  čl. 155 is no clause by which it yields.
* Binding force: framework čl. 63 st. 1 ('kantonalni zakoni iz oblasti visokog obrazovanja uskladit će se s odredbama
  ovog zakona'). Whether the State could bind the cantons in higher education is a constitutional question this module
  does not decide (as in the certified BIH-0280, BIH-0325, BIH-0326 and BIH-0327). Two legal orders and no clause of
  either act by which one norm yields to the other: `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih0705

/-- An assistant or senior assistant at a university in the canton whose election period ends. -/
structure Staff where
  /-- In the title of senior assistant ('viši asistent'); otherwise assistant. -/
  senior : Bool
  /-- Months from the end of the period during which a state of natural disaster, epidemic, pandemic or war stays
  declared; 0 when none is declared. -/
  declaredMonths : Nat
  /-- The senate has granted the extension ('konačnu odluku donosi senat'). -/
  senateGranted : Bool
  /-- Has attained the third-cycle degree. -/
  thirdCycleDegree : Bool
  /-- The institution is a theological faculty, school or academy. -/
  theological : Bool
  deriving Repr

/-- Four years in months (framework čl. 33 st. 1, ZDK čl. 78 st. 1 tač. a). -/
def assistantPeriod : Nat := 48

/-- Five years in months (framework čl. 33 st. 1, ZDK čl. 78 st. 1 tač. b). -/
def seniorPeriod : Nat := 60

/-- The longest extension in months: while the state is declared, 'a najduže 36 mjeseci'. -/
def maxExtension (s : Staff) : Nat := min 36 s.declaredMonths

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09",
    article := article }

def zdkSource (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law,
    act := "Zakon o visokom obrazovanju",
    gazette := "Službene novine Zeničko-dobojskog kantona 12/22, 15/24 – autentično tumačenje, 5/25, 12/26, 19/26",
    article := article }

/-- Framework čl. 65 st. 1: 'Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije.' -/
def frameworkTheological : Exception Staff :=
  { source := frameworkSource "čl. 65 st. 1", holds := fun s => s.theological = true }

/-- ZDK čl. 154 st. 1: 'Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije.' -/
def zdkTheological : Exception Staff :=
  { source := zdkSource "čl. 154 st. 1", holds := fun s => s.theological = true }

/-- Outside theological institutions the framework's exception does not hold. -/
theorem not_frameworkTheological {s : Staff} (h : s.theological = false) :
    ∀ e ∈ [frameworkTheological], ¬ e.holds s := by
  intro e he
  cases List.mem_singleton.mp he
  intro (ht : s.theological = true)
  exact Bool.noConfusion (h.symm.trans ht)

/-- Outside theological institutions the cantonal law's exception does not hold. -/
theorem not_zdkTheological {s : Staff} (h : s.theological = false) :
    ∀ e ∈ [zdkTheological], ¬ e.holds s := by
  intro e he
  cases List.mem_singleton.mp he
  intro (ht : s.theological = true)
  exact Bool.noConfusion (h.symm.trans ht)

/-- Framework čl. 33 st. 1, indent 1, with st. 4: 'asistent na period od četiri godine bez mogućnosti reizbora'.

Conditions encoded: an assistant at a university (the situation type). Exception: čl. 65. Compliant: a period of at most
four years. -/
def frameworkAssistant : Norm Staff Nat :=
  { source := frameworkSource "čl. 33 st. 1, st. 4"
    scope := fun s => s.senior = false
    exceptions := [frameworkTheological]
    deontic := .duty fun _ months => months ≤ assistantPeriod }

/-- ZDK čl. 92 st. 2, for an assistant.

Conditions encoded: an assistant whose period ends while one of the named states is declared, the senate granting the
extension. Exception: čl. 154 st. 1. Allowed: the four-year period and the extension. -/
def zdkAssistant : Norm Staff Nat :=
  { source := zdkSource "čl. 92 st. 2"
    scope := fun s => s.senior = false ∧ 1 ≤ s.declaredMonths ∧ s.senateGranted = true
    exceptions := [zdkTheological]
    deontic := .permission fun s months => months ≤ assistantPeriod + maxExtension s }

/-- Witness: an assistant at a university in the canton (a hypothetical case) whose four years end during an epidemic that
stays declared for twelve more months; the senate grants an extension of twelve months. -/
def witness : Staff :=
  { senior := false, declaredMonths := 12, senateGranted := true, thirdCycleDegree := false, theological := false }

/-- In the witness the ZDK law allows an election period of 60 months; the framework fixes it at 48, without re-election.
Different legal orders and no deferring clause: genuine. -/
theorem conflict : GenuineConflict frameworkAssistant zdkAssistant :=
  ⟨witness, ⟨⟨rfl, not_frameworkTheological rfl⟩, ⟨⟨rfl, by decide, rfl⟩, not_zdkTheological rfl⟩,
    ⟨60, show 60 ≤ 48 + min 36 12 by decide, show ¬ 60 ≤ 48 by decide⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Framework čl. 33 st. 1, indent 2, with st. 4: 'viši asistent na period od pet godina s mogućnošću ponovnog izbora
isključivo ako postigne stepen trećeg ciklusa'.

Conditions encoded: a senior assistant at a university without the third-cycle degree (with it a second period is open by
re-election). Exception: čl. 65. Compliant: a period of at most five years. -/
def frameworkSenior : Norm Staff Nat :=
  { source := frameworkSource "čl. 33 st. 1, st. 4"
    scope := fun s => s.senior = true ∧ s.thirdCycleDegree = false
    exceptions := [frameworkTheological]
    deontic := .duty fun _ months => months ≤ seniorPeriod }

/-- ZDK čl. 92 st. 2, for a senior assistant.

Conditions encoded: as `zdkAssistant`. Exception: čl. 154 st. 1. Allowed: the five-year period and the extension. -/
def zdkSenior : Norm Staff Nat :=
  { source := zdkSource "čl. 92 st. 2"
    scope := fun s => s.senior = true ∧ 1 ≤ s.declaredMonths ∧ s.senateGranted = true
    exceptions := [zdkTheological]
    deontic := .permission fun s months => months ≤ seniorPeriod + maxExtension s }

/-- The same for a senior assistant without a doctorate: 72 months allowed by the ZDK law, at most 60 by the framework. -/
theorem conflict_senior : GenuineConflict frameworkSenior zdkSenior :=
  ⟨{ witness with senior := true },
    ⟨⟨⟨rfl, rfl⟩, not_frameworkTheological rfl⟩, ⟨⟨rfl, by decide, rfl⟩, not_zdkTheological rfl⟩,
    ⟨72, show 72 ≤ 60 + min 36 12 by decide, show ¬ 72 ≤ 60 by decide⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: with no such state declared there is no extension and nothing collides. -/
theorem no_collision_no_declared_state :
    ¬ Collide frameworkAssistant zdkAssistant { witness with declaredMonths := 0 } := by
  intro ⟨_, ⟨⟨_, h, _⟩, _⟩, _⟩
  exact absurd h (show ¬ 1 ≤ 0 by decide)

/-- Control: without the senate's decision there is no extension. -/
theorem no_collision_not_granted :
    ¬ Collide frameworkAssistant zdkAssistant { witness with senateGranted := false } := by
  intro ⟨_, ⟨⟨_, _, h⟩, _⟩, _⟩
  exact Bool.noConfusion h

end BihLaw.Findings.Bih0705
