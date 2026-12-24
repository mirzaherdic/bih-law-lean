import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0703, cross-check (MH-1114)

Second formalization, written without reading `BihLaw.Findings.Bih0703` or the finding's explanation
(`docs/method/cross-check.md`). From the claim and the texts in
`corpus/state/okvirni-zakon-o-visokom-obrazovanju-u-bosni-i-hercegovini/` (Službeni glasnik BiH 59/07, 59/09) and
`corpus/canton-zenicko-dobojski/zakon-o-visokom-obrazovanju/` (12/22 with the later amendments applied, up to 19/26).

**State law.** čl. 33 st. 1: "docent na period od pet godina s mogućnošću ponovnog izbora; vanredni profesor na period
od šest godina s mogućnošću ponovnog izbora". čl. 34: always by public competition, under the criteria of law and
statute; čl. 28 the minimum conditions of each title; čl. 32 only results since the last election count. čl. 65: not for
theological institutions.

**Cantonal law.** čl. 78 st. 1 tač. d, e repeat the state periods and the possibility of re-election. čl. 79 st. 5:
"akademsko osoblje visokoškolske ustanove koje ne zadovolji uslove za napredovanje u više zvanje (docent, vanredni
profesor i redovni profesor) ima pravo na jedan reizbor u isto nastavničko odnosno saradničko zvanje". St. 6: a teacher
elected neither to the same nor to a higher title may be offered other work before dismissal. čl. 157 st. 3: procedures
begun before the law end under the earlier rules where these are more favourable. čl. 154 st. 1: not for theological
institutions.

**The collision.** The second re-election to the same title of a docent or associate professor who meets the conditions
of the title held, but not those of the next one.

**Readings.**

* 'Pravo na jedan reizbor' is read as a limit: one re-election and no more for those who do not meet the conditions of
  the next title. As a mere guarantee of one it would add nothing to the possibility of re-election in čl. 78. The
  text does not say 'samo'.
* The bracket names the higher titles (docent, vanredni profesor, redovni profesor), so those stopped below them are the
  senior assistant, the docent and the associate professor. Only the last two are re-elected in state law without a
  further condition, so the model keeps to them.
* State čl. 33 st. 1 states expressly where re-election is excluded or conditional (asistent, viši asistent, lektor).
  For the docent and the associate professor it sets no condition and no number.
* Whoever meets the conditions for promotion is outside the cantonal limit.

**Priority.** Two legal orders. State čl. 63 st. 1 has the cantonal laws brought into line with the state law; st. 2
leaves to them only "pitanja … koja nisu regulirana ovim zakonom". Cantonal čl. 155 applies the state law to "pitanja
koja nisu bliže uređena ovim zakonom", so it does not give way on a question it regulates itself. No reconciling rule
applies.
-/

namespace BihLaw.Findings.Bih0703CrossCheck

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

inductive Title where
  | docent
  | associateProfessor
  deriving Repr, DecidableEq

/-- čl. 33 st. 1, repeated by cantonal čl. 78 st. 1 tač. d, e: the election period in years. -/
def Title.years : Title → Nat
  | .docent => 5
  | .associateProfessor => 6

/-- A docent or associate professor of a university who applies, at the end of the period, for the same title. -/
structure Applicant where
  title : Title
  /-- the university is in Zeničko-dobojski kanton -/
  inCanton : Bool
  /-- a theological faculty or academy -/
  theological : Bool
  /-- applied in a public competition and meets the conditions of the title held (state čl. 28, 32, 34) -/
  eligibleForSameTitle : Bool
  /-- meets the conditions of the next higher title -/
  meetsPromotion : Bool
  /-- earlier re-elections to this same title -/
  reelections : Nat
  /-- the procedure began before the cantonal law and the earlier rules are more favourable -/
  earlierRulesApply : Bool
  deriving Repr, DecidableEq

/-- What the senate decides on the application for the same title. -/
structure Decision where
  reelected : Bool
  years : Nat
  deriving Repr, DecidableEq

/-- čl. 33 st. 1 (with čl. 28, 32, 34, 65): a docent or associate professor may be re-elected, for the period of the
title. -/
def stateReelection : Norm Applicant Decision :=
  { source := stateSrc "čl. 33 st. 1",
    scope := fun s => s.eligibleForSameTitle = true,
    exceptions := [{ source := stateSrc "čl. 65", holds := fun s => s.theological = true }],
    deontic := .permission fun s d => d.reelected = true ∧ d.years = s.title.years }

/-- čl. 79 st. 5: staff in the canton who do not meet the conditions for promotion are re-elected to the same title
once. Exceptions: čl. 154 st. 1, čl. 157 st. 3. -/
def cantonOnce : Norm Applicant Decision :=
  { source := cantonSrc "čl. 79 st. 5",
    scope := fun s => s.inCanton = true ∧ s.meetsPromotion = false,
    exceptions := [
      { source := cantonSrc "čl. 154 st. 1", holds := fun s => s.theological = true },
      { source := cantonSrc "čl. 157 st. 3", holds := fun s => s.earlierRulesApply = true }],
    deontic := .duty fun s d => d.reelected = true → s.reelections < 1 }

/-- Every docent or associate professor in the canton already re-elected once, eligible for the same title and not for
the next. -/
theorem collide_of (s : Applicant) (hc : s.inCanton = true) (ht : s.theological = false)
    (he : s.eligibleForSameTitle = true) (hp : s.meetsPromotion = false) (hr : 1 ≤ s.reelections)
    (ho : s.earlierRulesApply = false) : Collide stateReelection cantonOnce s := by
  refine ⟨⟨he, ?_⟩, ⟨⟨hc, hp⟩, ?_⟩, ⟨true, s.title.years⟩, ⟨rfl, rfl⟩, fun h => ?_⟩
  · intro e hm
    cases List.mem_singleton.1 hm
    show ¬ s.theological = true
    simp [ht]
  · intro e hm
    rcases List.mem_cons.1 hm with rfl | hm
    · show ¬ s.theological = true
      simp [ht]
    · cases List.mem_singleton.1 hm
      show ¬ s.earlierRulesApply = true
      simp [ho]
  · exact Nat.lt_irrefl _ (Nat.lt_of_lt_of_le (h rfl) hr)

theorem unsettled : ¬ Settled stateReelection cantonOnce ∧ ¬ Settled cantonOnce stateReelection :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- A docent re-elected once, who meets the conditions for docent again but not those for associate professor. -/
def witness : Applicant :=
  { title := .docent, inCanton := true, theological := false, eligibleForSameTitle := true, meetsPromotion := false,
    reelections := 1, earlierRulesApply := false }

/-- A docent in the canton applies for a second re-election without meeting the conditions for associate professor:
čl. 33 st. 1 of the state law allows it, čl. 79 st. 5 of the cantonal law gives one re-election only. -/
theorem conflict : GenuineConflict stateReelection cantonOnce :=
  ⟨witness, collide_of witness rfl rfl rfl rfl (by decide) rfl, unsettled⟩

/-- The same for an associate professor. -/
theorem associate_collides : Collide stateReelection cantonOnce { witness with title := .associateProfessor } :=
  collide_of _ rfl rfl rfl rfl (by decide) rfl

end BihLaw.Findings.Bih0703CrossCheck
