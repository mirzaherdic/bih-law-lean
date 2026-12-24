import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0704, cross-check (MH-1114)

Second formalization, written without reading `BihLaw.Findings.Bih0704` or the finding's explanation
(`docs/method/cross-check.md`). From the claim and the texts in
`corpus/state/okvirni-zakon-o-visokom-obrazovanju-u-bosni-i-hercegovini/` (Službeni glasnik BiH 59/07, 59/09) and
`corpus/canton-zenicko-dobojski/zakon-o-visokom-obrazovanju/` (12/22 with the later amendments applied, up to 19/26).

**State law.** čl. 28: "Minimalni uslovi za izbor akademskog osoblja u naučnonastavna zvanja na visokoškolskoj ustanovi
su: … redovni profesor: proveden najmanje jedan izborni period u zvanju vanrednog profesora, najmanje dvije objavljene
knjige, najmanje osam naučnih radova objavljenih u priznatim publikacijama, sve nakon sticanja zvanja vanrednog
profesora, te uspješno mentorstvo kandidata za stepen drugog i trećeg ciklusa." čl. 29: artistic-teaching titles have
conditions of their own. čl. 65: not for theological institutions.

**Cantonal law.** čl. 83 tač. a: the same conditions in the same words, except "te uspješno mentorstvo ili komentorstvo
kandidata za stepen drugog i trećeg ciklusa". Tač. b (associate professor) asks for "mentorstvo" alone. čl. 157 st. 3:
procedures begun before the law end under the earlier rules where these are more favourable. čl. 154 st. 1: not for
theological institutions.

**The collision.** The election of a candidate who meets every other condition and was co-mentor, but not mentor, of the
candidates for one of the two degrees, if a co-mentorship is no 'mentorstvo' of the state law.

**Readings.**

* Whether a co-mentorship is a 'mentorstvo' of state čl. 28 is an open term (`coMentorshipCounts`), and the theorem
  takes as a hypothesis that it is not. The blind version (first commit of MH-1114) wrote this as settled, because the
  cantonal law puts the two side by side with 'ili' and in tač. b asks for a mentor alone, and the state law names the
  mentor only. After the comparison it was made the open term of the first module: that usage is the canton's, and the
  state law does not define the word. `no_collision_if_counts` proves that the other determination removes the collision.
* 'Drugog i trećeg ciklusa': a mentored candidate for each of the two degrees, alike in both laws.
* 'Uspješno' is read alike in both laws as a fact: the candidate obtained the degree. It decides nothing in the
  collision, since the witness's candidates obtained their degrees.
* 'Minimalni' in čl. 28 allows stricter cantonal conditions, not lighter ones; čl. 34 (criteria set by law and
  statute) does not lower the minimum either.

**Priority.** Two legal orders. State čl. 63 st. 1 has the cantonal laws brought into line with the state law; st. 2
leaves to them only "pitanja … koja nisu regulirana ovim zakonom". Cantonal čl. 155 applies the state law to "pitanja
koja nisu bliže uređena ovim zakonom", so it does not give way on a question it regulates itself. No reconciling rule
applies.
-/

namespace BihLaw.Findings.Bih0704CrossCheck

open BihLaw

def stateSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09", article }

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law,
    act := "Zakon o visokom obrazovanju",
    gazette := "Službene novine Zeničko-dobojskog kantona 12/22, 15/24 – autentično tumačenje, 5/25, 12/26, 19/26",
    article }

/-- The part a candidate had in the work of those who obtained a degree of one cycle. -/
structure Guidance where
  /-- was mentor of a candidate who obtained the degree -/
  mentor : Bool
  /-- was co-mentor of a candidate who obtained the degree -/
  coMentor : Bool
  deriving Repr, DecidableEq

/-- A candidate for full professor, in a scientific-teaching title (not an artistic one, čl. 29, cantonal čl. 84). -/
structure Candidate where
  /-- the university is in Zeničko-dobojski kanton -/
  inCanton : Bool
  /-- a theological faculty or academy -/
  theological : Bool
  /-- election periods spent as associate professor -/
  periodsAsAssociate : Nat
  /-- books published since becoming associate professor -/
  books : Nat
  /-- papers in recognised publications since becoming associate professor -/
  papers : Nat
  secondCycle : Guidance
  thirdCycle : Guidance
  /-- the procedure began before the cantonal law and the earlier rules are more favourable -/
  earlierRulesApply : Bool
  deriving Repr, DecidableEq

/-- Whether the senate elects the candidate full professor. -/
inductive Decision where
  | elect
  | refuse
  deriving Repr, DecidableEq

/-- The conditions both laws write in the same words. -/
def Candidate.common (s : Candidate) : Prop := 1 ≤ s.periodsAsAssociate ∧ 2 ≤ s.books ∧ 8 ≤ s.papers

/-- 'mentorstvo' in state čl. 28: `Holds s` says that the candidate's co-mentorships are mentorships in its sense. -/
def coMentorshipCounts : OpenTerm Candidate :=
  { term := "mentorstvo",
    source := stateSrc "čl. 28",
    decidedBy := "the senate of the higher education institution deciding on the election, under court review",
    why := "the framework law does not define mentorship or say whether a co-mentorship is one" }

/-- The state condition for the candidates of one cycle: mentored, or co-mentored if that counts. -/
def stateMentored (s : Candidate) (g : Guidance) : Prop :=
  g.mentor = true ∨ (g.coMentor = true ∧ coMentorshipCounts.Holds s)

/-- čl. 28, redovni profesor (with čl. 65): only a candidate who meets the minimum, mentorship in both cycles included,
is elected. -/
def stateMinimum : Norm Candidate Decision :=
  { source := stateSrc "čl. 28",
    scope := fun _ => True,
    exceptions := [{ source := stateSrc "čl. 65", holds := fun s => s.theological = true }],
    deontic := .duty fun s d =>
      d = .elect → s.common ∧ stateMentored s s.secondCycle ∧ stateMentored s s.thirdCycle }

/-- čl. 83 tač. a: a candidate in the canton who meets the conditions, mentorship or co-mentorship in both cycles, may
be elected. Exceptions: čl. 154 st. 1, čl. 157 st. 3. -/
def cantonConditions : Norm Candidate Decision :=
  { source := cantonSrc "čl. 83 tač. a",
    scope := fun s => s.inCanton = true ∧ s.common ∧
      (s.secondCycle.mentor = true ∨ s.secondCycle.coMentor = true) ∧
      (s.thirdCycle.mentor = true ∨ s.thirdCycle.coMentor = true),
    exceptions := [
      { source := cantonSrc "čl. 154 st. 1", holds := fun s => s.theological = true },
      { source := cantonSrc "čl. 157 st. 3", holds := fun s => s.earlierRulesApply = true }],
    deontic := .permission fun _ d => d = .elect }

/-- Every candidate the cantonal conditions admit who was not mentor in one of the two cycles, if co-mentorship does not
count. -/
theorem collide_of (s : Candidate) (hs : cantonConditions.scope s) (ht : s.theological = false)
    (ho : s.earlierRulesApply = false) (hn : ¬ coMentorshipCounts.Holds s)
    (hm : ¬ (s.secondCycle.mentor = true ∧ s.thirdCycle.mentor = true)) :
    Collide stateMinimum cantonConditions s := by
  refine ⟨⟨trivial, ?_⟩, ⟨hs, ?_⟩, .elect, rfl, fun h => hm ?_⟩
  · intro e he
    cases List.mem_singleton.1 he
    show ¬ s.theological = true
    simp [ht]
  · intro e he
    rcases List.mem_cons.1 he with rfl | he
    · show ¬ s.theological = true
      simp [ht]
    · cases List.mem_singleton.1 he
      show ¬ s.earlierRulesApply = true
      simp [ho]
  · have h' := (h rfl).2
    exact ⟨h'.1.elim id fun c => absurd c.2 hn, h'.2.elim id fun c => absurd c.2 hn⟩

/-- If a co-mentorship counts as a mentorship under the state law, nothing collides. -/
theorem no_collision_if_counts (s : Candidate) (h : coMentorshipCounts.Holds s) :
    ¬ Collide stateMinimum cantonConditions s := by
  intro ⟨_, ⟨⟨_, hc, h2, h3⟩, _⟩, d, _, hd⟩
  exact hd fun _ => ⟨hc, h2.imp id fun c => ⟨c, h⟩, h3.imp id fun c => ⟨c, h⟩⟩

theorem unsettled : ¬ Settled stateMinimum cantonConditions ∧ ¬ Settled cantonConditions stateMinimum :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- One period as associate professor, two books, eight papers, mentor of a master's candidate, only co-mentor of a
doctoral one. -/
def witness : Candidate :=
  { inCanton := true, theological := false, periodsAsAssociate := 1, books := 2, papers := 8,
    secondCycle := ⟨true, false⟩, thirdCycle := ⟨false, true⟩, earlierRulesApply := false }

/-- An associate professor in the canton with every other condition met has only co-mentored a doctorate: čl. 83 tač. a of
the cantonal law allows the election as full professor; čl. 28 of the state law does not, if that co-mentorship is no
'mentorstvo' in its sense. -/
theorem conflict (h : ¬ coMentorshipCounts.Holds witness) : GenuineConflict stateMinimum cantonConditions :=
  ⟨witness, collide_of witness (by simp [cantonConditions, Candidate.common, witness]) rfl rfl h (by decide), unsettled⟩

end BihLaw.Findings.Bih0704CrossCheck
