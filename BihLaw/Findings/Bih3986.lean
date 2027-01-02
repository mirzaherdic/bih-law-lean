import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3986: third-cycle mentorship as a minimum condition for a full professor (Okvirni zakon o visokom obrazovanju čl. 28) vs its replacement by two papers or two second-cycle mentorships in Unsko-sanski kanton (Zakon o visokom obrazovanju čl. 91 st. 2, 3)

Formalized in MH-3214, on the reading of 'minimalni uslovi' of the certified BIH-0278, BIH-0327 and BIH-0836.

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09; the corpus text is 59/07 with
59/09 applied by hand; 59/09 changed only čl. 6 and čl. 61), čl. 28: 'Minimalni uslovi za izbor akademskog osoblja u
naučnonastavna zvanja na visokoškolskoj ustanovi su: … redovni profesor: proveden najmanje jedan izborni period u zvanju
vanrednog profesora, najmanje dvije objavljene knjige, najmanje osam naučnih radova objavljenih u priznatim publikacijama, sve
nakon sticanja zvanja vanrednog profesora, te uspješno mentorstvo kandidata za stepen drugog i trećeg ciklusa.'

Zakon o visokom obrazovanju na području Unsko-sanskog kantona (Službeni glasnik Unsko-sanskog kantona 26/24, in force
26 September 2024; no amending law), čl. 91:
* st. 1 tač. f: for a full professor a period as associate professor, eight papers, two books, participation in a project, and
  'je uspješno realizirao mentorstvo kandidata za stepen trećeg ciklusa', all since that title.
* st. 2: 'Ukoliko kandidat za napredovanje u zvanje vanrednog ili redovnog profesora iz objektivnih razloga nije ispunio uslov
  mentorstvo na drugom ciklusu, onda je dužan objaviti još jedan rad u citatnim bazama, a ukoliko nije ispunio mentorstvo na
  trećem ciklusu, onda je kandidat dužan objaviti još dva rada u priznatim publikacijama, kao prvi autor, koje su indeksirane u
  citatnim bazama ili još dva mentorstva na drugom ciklusu, računajući od posljednjeg izbora.'
* st. 3: the objective reasons: 'a) ako na fakultetu nije organiziran studij drugog i trećeg ciklusa …; b) ako nijedan kandidat
  nije prijavio temu magistarskog ili doktorskog rada iz naučne oblasti za koju se vrši izbor; c) ako zbog broja kandidata u
  datom vremenskom periodu kandidat za izbor u određeno akademsko zvanje nije određen za mentora.'

Modelling choices.
* Situation: an associate professor at a university in the canton who stands for full professor, with the numbers since the last
  election. Conduct: whether the senate elects the candidate.
* St. 3 is a closed list, so the reason is a fact and no open term. The witness has ground c. Ground a speaks of 'drugog i trećeg
  ciklusa' together and may not reach a faculty that lacks the third cycle only; nothing rests on it.
* 'Još dva': on top of the eight papers, or of any second-cycle mentorship. The witness has one second-cycle mentorship, so it
  meets the framework in everything but the third cycle.
* 'Iz objektivnih razloga' is read as a condition of the second limb of st. 2 too; this only narrows the permission.
* The framework reading (`Reading`), on which the result rests: `.necessary`, each minimum condition is required and the framework
  names no replacement; `.replaceable`, the canton may name an equivalent for objective reasons: then nothing collides.
* Not claimed: st. 1 tač. f does not ask for second-cycle mentorship, which the framework does (st. 2 may presuppose it).
* Artistic titles (VIS čl. 92) are outside the situation type. Framework čl. 65 is an `Exception`.
* Binding force: framework čl. 63 st. 1 ('kantonalni zakoni iz oblasti visokog obrazovanja uskladit će se s odredbama ovog
  zakona'). The cantonal law says that it sets its standards 'u skladu sa relevantnim odredbama i principima Okvirnog
  zakona' (čl. 1 st. 2): a statement of aim, no clause by which a norm of it yields. Two legal orders:
  `unsettled_of_order_ne`. Whether the State could bind the cantons in higher education is a constitutional question this
  module does not decide (as in the certified BIH-0326, BIH-0663 and BIH-0836).
-/

namespace BihLaw.Findings.Bih3986

/-- The objective reasons of VIS čl. 91 st. 3. -/
inductive Reason where
  /-- Tač. a: the faculty has no second and third cycle. -/
  | noStudy
  /-- Tač. b: no candidate has registered a topic in the field. -/
  | noTopic
  /-- Tač. c: not appointed as mentor because of the number of candidates. -/
  | notAppointed
  deriving Repr, DecidableEq

/-- An associate professor at a university in Unsko-sanski kanton who stands for full professor. -/
structure Candidate where
  /-- Has served a full election period as associate professor. -/
  fullPeriod : Bool
  /-- Papers in recognised publications since the last election. -/
  papers : Nat
  /-- Those of the papers that are indexed and have the candidate as first author. -/
  firstAuthorIndexed : Nat
  /-- Books since the last election. -/
  books : Nat
  /-- Domestic or international projects since the last election. -/
  projects : Nat
  mentoredSecond : Nat
  mentoredThird : Nat
  /-- The objective reason for the missing third-cycle mentorship, if any. -/
  reason : Option Reason
  /-- Meets the closer conditions of the senate's rulebook (VIS čl. 95 st. 1). -/
  otherCriteria : Bool
  /-- The institution is a theological one (framework čl. 65). -/
  theological : Bool
  deriving Repr

/-- The minimum conditions of framework čl. 28 for a full professor other than third-cycle mentorship. -/
def Candidate.restOfMinimum (c : Candidate) : Prop :=
  c.fullPeriod = true ∧ 2 ≤ c.books ∧ 8 ≤ c.papers ∧ 1 ≤ c.mentoredSecond

/-- VIS čl. 91 st. 2, second limb: an objective reason and two further papers, or two further second-cycle mentorships. -/
def Candidate.replaced (c : Candidate) : Prop :=
  c.reason.isSome = true ∧ ((10 ≤ c.papers ∧ 2 ≤ c.firstAuthorIndexed) ∨ 3 ≤ c.mentoredSecond)

/-- How 'minimalni uslovi' of framework čl. 28 is read. -/
inductive Reading where
  | necessary
  | replaceable
  deriving Repr, DecidableEq

def Reading.thirdCycle : Reading → Candidate → Prop
  | .necessary, c => 1 ≤ c.mentoredThird
  | .replaceable, c => 1 ≤ c.mentoredThird ∨ c.replaced

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09",
    article := article }

/-- The cantonal law on higher education (in force 26 September 2024, čl. 145). -/
def uskSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o visokom obrazovanju na području Unsko-sanskog kantona",
    gazette := "Službeni glasnik Unsko-sanskog kantona 26/24",
    article := article }

/-- Framework čl. 65 st. 1: 'Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije.'
The cantonal laws have no such clause. -/
def theologicalInstitution : Exception Candidate :=
  { source := frameworkSource "čl. 65 st. 1", holds := fun s => s.theological = true }

/-- Framework čl. 28, the full professor (quoted above).

Conditions encoded: a candidate who does not meet every minimum condition. Exception: čl. 65. Compliant: not elected. -/
def framework (r : Reading) : Norm Candidate Bool :=
  { source := frameworkSource "čl. 28"
    scope := fun c => ¬ (c.restOfMinimum ∧ r.thirdCycle c)
    exceptions := [theologicalInstitution]
    deontic := .duty fun _ elected => elected = false }

/-- VIS čl. 91 st. 2 and 3 with st. 1 tač. f (quoted above).

Conditions encoded: no third-cycle mentorship, replaced as st. 2 says for a reason of st. 3; every other condition of st. 1
tač. f; a second-cycle mentorship, which st. 1 tač. f does not name (this only narrows the permission); the closer conditions.
Allowed: election. -/
def uskReplacement : Norm Candidate Bool :=
  ({ source := uskSource "čl. 91 st. 2, 3"
     applies := fun c => c.mentoredThird = 0 ∧ c.replaced ∧ c.fullPeriod = true ∧ 8 ≤ c.papers ∧ 2 ≤ c.books ∧
       1 ≤ c.projects ∧ 1 ≤ c.mentoredSecond ∧ c.otherCriteria = true
     allows := fun _ elected => elected = true } : Permission Candidate Bool).toNorm

/-- An associate professor whom the cantonal law admits without third-cycle mentorship is a genuine conflict. -/
theorem genuine_of {c : Candidate} (hk : uskReplacement.scope c) (ht : c.theological = false) :
    GenuineConflictAt uskReplacement (framework .necessary) c := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl hk, ⟨?_, ?_⟩, ⟨true, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · intro ⟨_, h⟩
    have h0 : c.mentoredThird = 0 := hk.1
    change 1 ≤ c.mentoredThird at h
    omega
  · intro e he
    cases List.mem_singleton.mp he
    intro (h' : c.theological = true)
    exact Bool.noConfusion (ht.symm.trans h')

/-- Witness: an associate professor elected in October 2024 stands in 2030 after the six years, with ten papers, two of them
indexed and as first author, two books, a project and one second-cycle mentorship; because of the number of candidates never
appointed mentor of a doctoral candidate. -/
def witness : Candidate :=
  { fullPeriod := true, papers := 10, firstAuthorIndexed := 2, books := 2, projects := 1, mentoredSecond := 1, mentoredThird := 0,
    reason := some .notAppointed, otherCriteria := true, theological := false }

/-- The two further papers replace the third-cycle mentorship in the canton, so the senate may elect the candidate; framework
čl. 28 makes that mentorship a minimum condition and forbids it. Two legal orders, no deferring clause: genuine, on the
`.necessary` reading. -/
theorem conflict : GenuineConflict uskReplacement (framework .necessary) :=
  ⟨witness, genuine_of ⟨rfl, ⟨rfl, Or.inl ⟨by decide, by decide⟩⟩, rfl, by decide, by decide, by decide, by decide, rfl⟩ rfl⟩

/-- The same with eight papers and two further second-cycle mentorships. -/
theorem conflict_mentorships : GenuineConflict uskReplacement (framework .necessary) :=
  ⟨{ witness with papers := 8, firstAuthorIndexed := 0, mentoredSecond := 3 },
    genuine_of ⟨rfl, ⟨rfl, Or.inr (by decide)⟩, rfl, by decide, by decide, by decide, by decide, rfl⟩ rfl⟩

/-- If the canton may name an equivalent, nothing collides in any situation. -/
theorem no_collision_replaceable (c : Candidate) : ¬ Collide uskReplacement (framework .replaceable) c := by
  intro ⟨⟨⟨_, hr, hp, h8, h2, _, hs, _⟩, _⟩, ⟨h, _⟩, _⟩
  exact h ⟨⟨hp, h2, h8, hs⟩, Or.inr hr⟩

/-- Control: with a successful third-cycle mentorship the candidate meets the framework and nothing collides. -/
theorem no_collision_with_mentorship :
    ¬ Collide uskReplacement (framework .necessary) { witness with mentoredThird := 1 } := by
  intro ⟨_, ⟨h, _⟩, _⟩
  exact h ⟨⟨rfl, by decide, by decide, by decide⟩, show 1 ≤ 1 by decide⟩

/-- Control: without an objective reason the cantonal law does not admit the candidate either. -/
theorem no_collision_without_reason (r : Reading) :
    ¬ Collide uskReplacement (framework r) { witness with reason := none } := by
  intro ⟨⟨⟨_, ⟨h, _⟩, _⟩, _⟩, _⟩
  exact Bool.noConfusion h

end BihLaw.Findings.Bih3986
