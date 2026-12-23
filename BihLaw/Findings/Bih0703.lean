import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0703: re-election of a docent or associate professor: 's mogućnošću ponovnog izbora', no number (Okvirni zakon o visokom obrazovanju čl. 33 st. 1) vs 'pravo na jedan reizbor' for one who does not meet the conditions for promotion (Zeničko-dobojski kanton Zakon o visokom obrazovanju čl. 79 st. 5)

Formalized in MH-748, on a stated reading of each law (below). The framework reading is the one of the certified BIH-0325
and BIH-0334; on the other reading of either law the collision is proved to disappear.

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09; the corpus text is 59/07
with 59/09 applied by hand; 59/09 changed only čl. 6 and čl. 61), čl. 33:
* st. 1: 'Period na koji se bira akademsko osoblje na univerzitetu je: - asistent na period od četiri godine bez mogućnosti
  reizbora; - viši asistent na period od pet godina s mogućnošću ponovnog izbora isključivo ako postigne stepen trećeg
  ciklusa; … - docent na period od pet godina s mogućnošću ponovnog izbora; - vanredni profesor na period od šest godina s
  mogućnošću ponovnog izbora; - redovni profesor trajno.'
* čl. 63 st. 2: matters the framework does not regulate are left to the cantons.

Zakon o visokom obrazovanju (Službene novine Zeničko-dobojskog kantona 12/22, 15/24 – autentično tumačenje, 5/25, 12/26,
19/26; the amending laws applied to 12/22 in corpus, no official consolidated text):
* čl. 78 st. 1 tač. d, e: the framework's words for docent and associate professor.
* čl. 79 st. 1–2: academic staff are elected by public competition, with equal academic competition 'bez bilo kakvih oblika
  diskriminacije u odnosu na postojeći radno-pravni status kandidata'.
* čl. 79 st. 5: 'Konkurs za napredovanje nastavnika obavezno se raspisuje u više i isto zvanje, a akademsko osoblje
  visokoškolske ustanove koje ne zadovolji uslove za napredovanje u više zvanje (docent, vanredni profesor i redovni
  profesor) ima pravo na jedan reizbor u isto nastavničko odnosno saradničko zvanje (viši asistent isključivo ako postigne
  stepen trećeg ciklusa).'
* čl. 79 st. 6: with staff not elected 'u isto ili više zvanje' the institution 'može, prije otkazivanja ugovora o radu,
  ponuditi' a contract for work that needs no academic title.

Modelling choices.
* Situation: a docent or associate professor at a university in the canton whose period ends and who stands for the same
  title: the elections to it so far, whether the conditions of the title are met, and whether those of the higher title
  are. The witness has all its elections under 12/22 (čl. 157 says nothing of counting earlier elections of staff).
* Conduct: whether the senate elects the person to the same title again (`Bool`).
* The parenthesis '(docent, vanredni profesor i redovni profesor)' is read as naming the higher titles: a docent who
  misses associate professor, an associate professor who misses full professor. Read as naming the staff it gives the
  same two cases.
* The ZDK reading, this finding's own doubt:
  - cap (`zdkCap`, the conflict rests on it): one re-election and no further one. Reasons: 'jedan' stands against the
    uncounted 's mogućnošću ponovnog izbora' of čl. 78 in the article before; the last words of the same sentence limit
    re-election too ('isključivo ako …'); st. 1–2 make every election a competition open to all on equal terms, so the
    'pravo' cannot be a guarantee of being elected, and what is left for the number to do is to say how often; st. 6 goes
    on to the staff member who is not elected again and whose contract is terminated.
  - floor (`zdkFloor`): a right to one re-election, a further one neither granted nor barred, čl. 78 staying as it is.
    The words 'ima pravo na' allow it, and unlike the Brčko law (BIH-0334) the ZDK law bars no new contract.
    `no_collision_floor` proves there is then no collision anywhere.
* The framework reading (`Reading`): `.possibility`, a re-election with no number (the same paragraph limits re-election
  where it means to); `.notExcluded`, the number left to cantonal law, where `no_collision_notExcluded` proves there is
  no collision.
* Theological institutions are outside both laws (framework čl. 65 st. 1, ZDK čl. 154 st. 1): an `Exception` of each norm.
* ZDK čl. 155 applies the framework to 'pitanja koja nisu bliže uređena ovim zakonom'; the ZDK law regulates this one, so
  čl. 155 is no clause by which it yields.
* Binding force: framework čl. 63 st. 1 ('kantonalni zakoni iz oblasti visokog obrazovanja uskladit će se s odredbama
  ovog zakona'). Whether the State could bind the cantons in higher education is a constitutional question this module
  does not decide (as in the certified BIH-0280, BIH-0325, BIH-0326 and BIH-0327). Two legal orders and no clause of
  either act by which one norm yields to the other: `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih0703

/-- The titles of framework čl. 33 st. 1, indents 4 and 5. -/
inductive Title where
  | docent
  | associateProfessor
  deriving Repr, DecidableEq

/-- A docent or associate professor at a university in the canton whose period ends and who stands for the same title. -/
structure Member where
  /-- The title held and stood for again. -/
  title : Title
  /-- Elections to that title so far (the first included). -/
  elections : Nat
  /-- Meets the conditions for election to the title held. -/
  eligible : Bool
  /-- Meets the conditions for the higher title ('uslove za napredovanje u više zvanje'). -/
  conditionsForHigher : Bool
  /-- The institution is a theological faculty, school or academy. -/
  theological : Bool
  deriving Repr

/-- How framework čl. 33 st. 1 's mogućnošću ponovnog izbora' is read. -/
inductive Reading where
  /-- A possibility of re-election with no number, which cantonal law may not cut. -/
  | possibility
  /-- Re-election is not excluded; the number is left to cantonal law (at least one re-election). -/
  | notExcluded
  deriving Repr, DecidableEq

/-- Re-elections the reading guarantees, by the number of elections so far: any, or only the first. -/
def Reading.covers : Reading → Nat → Prop
  | .possibility, n => 1 ≤ n
  | .notExcluded, n => n = 1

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
def frameworkTheological : Exception Member :=
  { source := frameworkSource "čl. 65 st. 1", holds := fun s => s.theological = true }

/-- ZDK čl. 154 st. 1: 'Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije.' -/
def zdkTheological : Exception Member :=
  { source := zdkSource "čl. 154 st. 1", holds := fun s => s.theological = true }

/-- Outside theological institutions the framework's exception does not hold. -/
theorem not_frameworkTheological {s : Member} (h : s.theological = false) :
    ∀ e ∈ [frameworkTheological], ¬ e.holds s := by
  intro e he
  cases List.mem_singleton.mp he
  intro (ht : s.theological = true)
  exact Bool.noConfusion (h.symm.trans ht)

/-- Outside theological institutions the cantonal law's exception does not hold. -/
theorem not_zdkTheological {s : Member} (h : s.theological = false) :
    ∀ e ∈ [zdkTheological], ¬ e.holds s := by
  intro e he
  cases List.mem_singleton.mp he
  intro (ht : s.theological = true)
  exact Bool.noConfusion (h.symm.trans ht)

/-- Framework čl. 33 st. 1, indents 4 and 5: 'docent na period od pet godina s mogućnošću ponovnog izbora'; 'vanredni
profesor na period od šest godina s mogućnošću ponovnog izbora'.

Conditions encoded: a docent or associate professor (the situation type) who meets the conditions of the title and has
been elected to it before (the elections the reading covers). Exception: čl. 65. Allowed: re-election. -/
def framework (r : Reading) : Norm Member Bool :=
  { source := frameworkSource "čl. 33 st. 1"
    scope := fun s => s.eligible = true ∧ r.covers s.elections
    exceptions := [frameworkTheological]
    deontic := .permission fun _ reelected => reelected = true }

/-- ZDK čl. 79 st. 5 read as a cap: 'akademsko osoblje … koje ne zadovolji uslove za napredovanje u više zvanje … ima pravo
na jedan reizbor u isto nastavničko … zvanje'.

Conditions encoded: the conditions for the higher title are not met, and the one re-election is used (two elections to the
title). Exception: čl. 154 st. 1. Compliant: no further re-election. -/
def zdkCap : Norm Member Bool :=
  { source := zdkSource "čl. 79 st. 5"
    scope := fun s => s.conditionsForHigher = false ∧ 2 ≤ s.elections
    exceptions := [zdkTheological]
    deontic := .duty fun _ reelected => reelected = false }

/-- ZDK čl. 79 st. 5 read as a floor: the right to one re-election, nothing said of a further one.

Conditions encoded: the conditions for the higher title are not met; one election so far. Exception: čl. 154 st. 1.
Allowed: re-election. -/
def zdkFloor : Norm Member Bool :=
  { source := zdkSource "čl. 79 st. 5"
    scope := fun s => s.conditionsForHigher = false ∧ s.elections = 1
    exceptions := [zdkTheological]
    deontic := .permission fun _ reelected => reelected = true }

/-- Witness: a docent at a university in the canton elected in 2023 and re-elected in 2028 (a hypothetical case; both
under 12/22), who in 2033 meets the conditions for docent but not for associate professor and stands for docent again. -/
def witness : Member :=
  { title := .docent, elections := 2, eligible := true, conditionsForHigher := false, theological := false }

/-- In the witness, with the framework read as a possibility without a number and the ZDK law as a cap, the framework
allows the senate to re-elect the docent a second time and ZDK čl. 79 st. 5 does not. Different legal orders and no
deferring clause: genuine. -/
theorem conflict : GenuineConflict (framework .possibility) zdkCap :=
  ⟨witness, ⟨⟨⟨rfl, show 1 ≤ 2 by decide⟩, not_frameworkTheological rfl⟩,
    ⟨⟨rfl, show 2 ≤ 2 by decide⟩, not_zdkTheological rfl⟩, ⟨true, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same for an associate professor who does not meet the conditions for full professor. -/
theorem conflict_associate : GenuineConflict (framework .possibility) zdkCap :=
  ⟨{ witness with title := .associateProfessor }, ⟨⟨⟨rfl, show 1 ≤ 2 by decide⟩, not_frameworkTheological rfl⟩,
    ⟨⟨rfl, show 2 ≤ 2 by decide⟩, not_zdkTheological rfl⟩, ⟨true, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- With ZDK čl. 79 st. 5 read as a floor there is no collision in any situation, on either reading of the framework: both
laws then only allow. -/
theorem no_collision_floor (r : Reading) (s : Member) : ¬ Collide (framework r) zdkFloor s :=
  fun ⟨_, _, h⟩ => h

/-- With the framework read as only not excluding re-election there is no collision in any situation. -/
theorem no_collision_notExcluded (s : Member) : ¬ Collide (framework .notExcluded) zdkCap s := by
  intro ⟨⟨⟨_, h1⟩, _⟩, ⟨⟨_, h2⟩, _⟩, _⟩
  change s.elections = 1 at h1
  omega

/-- Control: a first re-election collides with nothing. -/
theorem no_collision_first_reelection (r : Reading) :
    ¬ Collide (framework r) zdkCap { witness with elections := 1 } := by
  intro ⟨_, ⟨⟨_, h⟩, _⟩, _⟩
  exact absurd h (show ¬ 2 ≤ 1 by decide)

/-- Control: one who meets the conditions for the higher title is outside ZDK čl. 79 st. 5. -/
theorem no_collision_promotable (r : Reading) :
    ¬ Collide (framework r) zdkCap { witness with conditionsForHigher := true } := by
  intro ⟨_, ⟨⟨h, _⟩, _⟩, _⟩
  exact Bool.noConfusion h

end BihLaw.Findings.Bih0703
