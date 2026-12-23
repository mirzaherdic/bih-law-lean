import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0704: full professor: 'uspješno mentorstvo' of second- and third-cycle candidates as a minimum condition (Okvirni zakon o visokom obrazovanju čl. 28) vs 'uspješno mentorstvo ili komentorstvo' (Zeničko-dobojski kanton Zakon o visokom obrazovanju čl. 83 tač. a)

Formalized in MH-748. The conflict rests on an open term: whether a co-mentorship is a 'mentorstvo' of framework čl. 28. If
it is, the collision is proved to disappear.

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09; the corpus text is 59/07
with 59/09 applied by hand; 59/09 changed only čl. 6 and čl. 61), čl. 28: 'Minimalni uslovi za izbor akademskog osoblja u naučnonastavna zvanja na visokoškolskoj ustanovi su: …
redovni profesor: proveden najmanje jedan izborni period u zvanju vanrednog profesora, najmanje dvije objavljene knjige,
najmanje osam naučnih radova objavljenih u priznatim publikacijama, sve nakon sticanja zvanja vanrednog profesora, te
uspješno mentorstvo kandidata za stepen drugog i trećeg ciklusa.'

Zakon o visokom obrazovanju (Službene novine Zeničko-dobojskog kantona 12/22, 15/24 – autentično tumačenje, 5/25, 12/26,
19/26; the amending laws applied to 12/22 in corpus, no official consolidated text), čl. 83:
* tač. a: the same words, but 'te uspješno mentorstvo ili komentorstvo kandidata za stepen drugog i trećeg ciklusa'.
* tač. b (associate professor): 'te mentorstvo kandidata za stepen drugog ciklusa', without 'ili komentorstvo'.

Modelling choices.
* Situation: an associate professor standing for full professor in a scientific-teaching title; the conditions both
  articles name. Papers, books and mentoring are those since the election as associate professor, so framework čl. 32
  (only results since the last election count) is met.
* Conduct: whether the senate elects the candidate (`Bool`).
* 'minimalni uslovi' makes each condition necessary (as in the certified BIH-0327), so the framework forbids electing a
  candidate without the mentoring. Only the mentoring condition is encoded; the witness meets the others.
* 'drugog i trećeg ciklusa' is read in both laws as both cycles (as in BIH-0327); a successful (co-)mentorship is one whose
  candidate obtained the degree, a fact in both laws.
* **The open term.** The framework does not define 'mentorstvo', and no act in corpus says for it whether one who shares the
  mentoring as co-mentor has the condition. For 'no': the framework names mentoring alone; the ZDK law sets 'komentorstvo'
  beside 'mentorstvo' as another thing and leaves it out in tač. b (its usage, not the framework's). For 'yes': a
  co-mentor guides the candidate too, and no text excludes shared mentoring. The senate electing decides, under court
  review; the term is an `OpenTerm` of the co-mentored case only: one who was the mentor meets the condition in any case.
* Theological institutions are outside both laws (framework čl. 65 st. 1, ZDK čl. 154 st. 1): an `Exception` of each norm.
* ZDK čl. 155 applies the framework to 'pitanja koja nisu bliže uređena ovim zakonom'; the ZDK law regulates this one, so
  čl. 155 is no clause by which it yields.
* Binding force: framework čl. 63 st. 1 ('kantonalni zakoni iz oblasti visokog obrazovanja uskladit će se s odredbama
  ovog zakona'). Whether the State could bind the cantons in higher education is a constitutional question this module
  does not decide (as in the certified BIH-0280, BIH-0325, BIH-0326 and BIH-0327). Two legal orders and no clause of
  either act by which one norm yields to the other: `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih0704

/-- An associate professor standing for full professor (a scientific-teaching title) at an institution in the canton. -/
structure Candidate where
  /-- Full election periods spent as associate professor. -/
  periodsAsAssociate : Nat
  /-- Books published since the election as associate professor. -/
  books : Nat
  /-- Scientific papers in recognised publications since that election. -/
  papers : Nat
  /-- Successful mentor of a second-cycle candidate. -/
  mentorSecond : Bool
  /-- Successful mentor of a third-cycle candidate. -/
  mentorThird : Bool
  /-- Successful co-mentor of a second-cycle candidate ('komentorstvo'). -/
  coMentorSecond : Bool
  /-- Successful co-mentor of a third-cycle candidate ('komentorstvo'). -/
  coMentorThird : Bool
  /-- The institution is a theological faculty, school or academy. -/
  theological : Bool
  deriving Repr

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
def frameworkTheological : Exception Candidate :=
  { source := frameworkSource "čl. 65 st. 1", holds := fun s => s.theological = true }

/-- ZDK čl. 154 st. 1: 'Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije.' -/
def zdkTheological : Exception Candidate :=
  { source := zdkSource "čl. 154 st. 1", holds := fun s => s.theological = true }

/-- Outside theological institutions the framework's exception does not hold. -/
theorem not_frameworkTheological {s : Candidate} (h : s.theological = false) :
    ∀ e ∈ [frameworkTheological], ¬ e.holds s := by
  intro e he
  cases List.mem_singleton.mp he
  intro (ht : s.theological = true)
  exact Bool.noConfusion (h.symm.trans ht)

/-- Outside theological institutions the cantonal law's exception does not hold. -/
theorem not_zdkTheological {s : Candidate} (h : s.theological = false) :
    ∀ e ∈ [zdkTheological], ¬ e.holds s := by
  intro e he
  cases List.mem_singleton.mp he
  intro (ht : s.theological = true)
  exact Bool.noConfusion (h.symm.trans ht)

/-- 'mentorstvo' (framework čl. 28), of a candidate's co-mentorships: `Holds s` says that they are a mentorship in the
framework's sense. -/
def coMentorshipCounts : OpenTerm Candidate :=
  { term := "mentorstvo"
    source := frameworkSource "čl. 28"
    decidedBy := "the senate of the higher education institution deciding on the election, under court review"
    why := "the framework law does not define mentorship or say whether a co-mentorship is one" }

/-- The mentoring condition of framework čl. 28 for full professor: a second- and a third-cycle candidate, mentored, or
co-mentored if a co-mentorship counts. -/
def frameworkMentored (s : Candidate) : Prop :=
  (s.mentorSecond = true ∨ (s.coMentorSecond = true ∧ coMentorshipCounts.Holds s)) ∧
    (s.mentorThird = true ∨ (s.coMentorThird = true ∧ coMentorshipCounts.Holds s))

/-- Framework čl. 28, indent 6: 'redovni profesor: … te uspješno mentorstvo kandidata za stepen drugog i trećeg ciklusa'
among the 'minimalni uslovi'.

Conditions encoded: a candidate for full professor without that mentoring. Exception: čl. 65. Compliant: the candidate is
not elected. -/
def frameworkFull : Norm Candidate Bool :=
  { source := frameworkSource "čl. 28"
    scope := fun s => ¬ frameworkMentored s
    exceptions := [frameworkTheological]
    deontic := .duty fun _ elected => elected = false }

/-- ZDK čl. 83 tač. a.

Conditions encoded: one election period as associate professor; two books and eight papers since; successful mentorship or
co-mentorship of a second-cycle and of a third-cycle candidate. Exception: čl. 154 st. 1. Allowed: election. -/
def zdkFull : Norm Candidate Bool :=
  { source := zdkSource "čl. 83 tač. a"
    scope := fun s => 1 ≤ s.periodsAsAssociate ∧ 2 ≤ s.books ∧ 8 ≤ s.papers ∧
      (s.mentorSecond = true ∨ s.coMentorSecond = true) ∧ (s.mentorThird = true ∨ s.coMentorThird = true)
    exceptions := [zdkTheological]
    deontic := .permission fun _ elected => elected = true }

/-- Witness: an associate professor at a university in the canton (a hypothetical case) after one full period, with two
books and eight papers since the election, co-mentor and never mentor of a master's and of a doctoral candidate who both
obtained the degree. -/
def witness : Candidate :=
  { periodsAsAssociate := 1, books := 2, papers := 8, mentorSecond := false, mentorThird := false,
    coMentorSecond := true, coMentorThird := true, theological := false }

/-- In the witness, if the co-mentorships are no 'mentorstvo' of framework čl. 28, the ZDK law lets the senate elect the
candidate full professor and the framework forbids it. Different legal orders and no deferring clause: genuine. -/
theorem conflict (h : ¬ coMentorshipCounts.Holds witness) : GenuineConflict frameworkFull zdkFull := by
  refine ⟨witness, ⟨⟨?_, not_frameworkTheological rfl⟩,
    ⟨⟨by decide, by decide, by decide, Or.inr rfl, Or.inr rfl⟩, not_zdkTheological rfl⟩,
    ⟨true, rfl, Bool.noConfusion⟩⟩, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro ⟨h2, _⟩
  rcases h2 with h2 | h2
  · exact Bool.noConfusion h2
  · exact h h2.2

/-- If a co-mentorship counts as a mentorship under the framework, there is no collision: every candidate the ZDK law lets
the senate elect then meets the framework's mentoring condition. -/
theorem no_collision_if_counts (s : Candidate) (h : coMentorshipCounts.Holds s) :
    ¬ Collide frameworkFull zdkFull s := by
  intro ⟨⟨hf, _⟩, ⟨⟨_, _, _, h2, h3⟩, _⟩, _⟩
  exact hf ⟨h2.imp id fun c => ⟨c, h⟩, h3.imp id fun c => ⟨c, h⟩⟩

/-- Control: a candidate who was the mentor in both cycles is outside the framework's prohibition, however the term is
determined. -/
theorem no_collision_mentor :
    ¬ Collide frameworkFull zdkFull { witness with mentorSecond := true, mentorThird := true } := by
  intro ⟨⟨hf, _⟩, _⟩
  exact hf ⟨Or.inl rfl, Or.inl rfl⟩

end BihLaw.Findings.Bih0704
