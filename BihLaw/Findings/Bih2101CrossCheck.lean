import BihLaw.Definitions

/-!
# BIH-2101, cross-check (MH-1845)

Written from the claim and the text in `corpus/` alone. Porodični zakon Federacije Bosne i Hercegovine (Službene novine
Federacije BiH 35/05, 41/05 (ispravka), 31/14, 32/19), čl. 3: 'Vanbračna zajednica, u smislu ovog Zakona, jeste zajednica
života žene i muškarca koji nisu u braku ili vanbračnoj zajednici sa drugom osobom, koja traje najmanje tri godine ili
kraće ako je u njoj rođeno zajedničko dijete.'

* **The set.** Čl. 3 is the only definition of the term. Čl. 230 st. 1 and 263 st. 1 send back to it ('ispunjava uvjete
  iz člana 3.'); čl. 102 st. 2 and 104 st. 2 ask five years of an extramarital union and define none. 'Brak' (čl. 6) is a
  fact here: a marriage concluded before the registrar (čl. 7, 8).
* **The reading.** 'Vanbračna zajednica sa drugom osobom' inside čl. 3 is the term čl. 3 defines (`Inner.defined`). Taken
  for any life together with someone else (`Inner.factual`) it is no circle and the meaning is fixed
  (`factual_determined`): then neither of two parallel unions is one.
* **Time.** The definition is read at one moment. If the partners had to be free of another extramarital union during the
  whole life of theirs, the union that reached three years first would win (`throughout_earlier_determined`), but two
  begun together would still not be told apart (`throughout_same_start_indeterminate`). The witness has equal length, so
  it stands on both.
-/

namespace BihLaw.Findings.Bih2101CrossCheck

open BihLaw BihLaw.Definitions

inductive Term where
  /-- 'Vanbračna zajednica' -/
  | vanbracna
  deriving DecidableEq, Repr

/-- A woman and a man and their life together. Persons are numbered. -/
structure Community where
  woman : Nat
  man : Nat
  /-- 'zajednica života' -/
  lifeTogether : Bool
  /-- completed years it has lasted -/
  years : Nat
  /-- 'u njoj rođeno zajedničko dijete' -/
  commonChild : Bool
  deriving DecidableEq, Repr

/-- The people around: every life together of a woman and a man, and every marriage (woman, man). -/
structure World where
  communities : List Community
  marriages : List (Nat × Nat)

/-- `d` ties one partner of `c` to 'druga osoba': exactly one partner is shared. -/
def rival (d c : Community) : Bool := (d.woman == c.woman) != (d.man == c.man)

/-- 'nisu u braku … sa drugom osobom' -/
def unmarried (w : World) (c : Community) : Bool :=
  w.marriages.all fun p => !((p.1 == c.woman) != (p.2 == c.man))

/-- The conditions of čl. 3 that do not use the term: the life together, no marriage to someone else, and three years or a
common child. -/
def facts (w : World) (c : Community) : Bool :=
  c.lifeTogether && unmarried w c && (decide (3 ≤ c.years) || c.commonChild)

/-- What 'vanbračnoj zajednici sa drugom osobom' inside čl. 3 means. -/
inductive Inner where
  /-- the term as čl. 3 defines it -/
  | defined
  /-- any life together with someone else -/
  | factual
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Porodični zakon Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 35/05, 41/05 (ispravka), 31/14, 32/19 (presuda Ustavnog suda FBiH)"
    article := article }

/-- Čl. 3 (quoted above). -/
def cl3 (w : World) (r : Inner) : Definition Term Community :=
  { term := .vanbracna, source := src "čl. 3", scope := "u smislu ovog Zakona"
    quote := "Vanbračna zajednica, u smislu ovog Zakona, jeste zajednica života žene i muškarca koji nisu u braku ili vanbračnoj zajednici sa drugom osobom, koja traje najmanje tri godine ili kraće ako je u njoj rođeno zajedničko dijete."
    meaning := fun m c => facts w c && w.communities.all fun d =>
      !(rival d c && (match r with | .defined => m .vanbracna d | .factual => d.lifeTogether)) }

def definitions (w : World) (r : Inner) : DefinitionSet Term Community :=
  { defs := [cl3 w r]
    defined := fun _ => ⟨cl3 w r, by simp, rfl⟩
    readings := [{ words := "vanbračnoj zajednici sa drugom osobom", source := src "čl. 3"
                   taken := match r with
                     | .defined => "the term čl. 3 itself defines"
                     | .factual => "any life together with another person"
                   why := "the act uses the word for the whole law ('u smislu ovog Zakona') and the sentence gives it no other sense; read as a mere fact the circle disappears and neither of two parallel unions is one" }] }

theorem satisfied_iff (w : World) (r : Inner) (m : Term → Community → Bool) :
    (definitions w r).Satisfied m ↔ m .vanbracna = (cl3 w r).meaning m := by
  simp [DefinitionSet.Satisfied, definitions, cl3]

theorem rival_self (c : Community) : rival c c = false := by simp [rival]

theorem rival_comm (c d : Community) : rival c d = rival d c := by
  simp only [rival, Bool.beq_comm]

/-- The meaning that gives the term to `a`: what meets the facts and is no rival of `a`. -/
def favour (w : World) (a : Community) : Term → Community → Bool :=
  fun _ c => facts w c && !rival a c

/-- With two rival unions that both meet the facts, giving the term to either satisfies čl. 3. -/
theorem favour_first (a b : Community) (ms : List (Nat × Nat)) (ha : facts ⟨[a, b], ms⟩ a = true)
    (hr : rival a b = true) : (definitions ⟨[a, b], ms⟩ .defined).Satisfied (favour ⟨[a, b], ms⟩ a) := by
  rw [satisfied_iff]
  funext c
  simp [cl3, favour, ha, hr, rival_self]

theorem favour_second (a b : Community) (ms : List (Nat × Nat)) (hb : facts ⟨[a, b], ms⟩ b = true)
    (hr : rival a b = true) : (definitions ⟨[a, b], ms⟩ .defined).Satisfied (favour ⟨[a, b], ms⟩ b) := by
  rw [satisfied_iff]
  funext c
  have hr' : rival b a = true := by rw [rival_comm]; exact hr
  simp [cl3, favour, hb, hr', rival_self]

/-- Whatever the persons, the length and the children: two unions that share one partner and each meet every other
condition of čl. 3 leave the term open. -/
theorem indeterminate_of_rivals (a b : Community) (ms : List (Nat × Nat)) (ha : facts ⟨[a, b], ms⟩ a = true)
    (hb : facts ⟨[a, b], ms⟩ b = true) (hr : rival a b = true) :
    DefinitionIndeterminate (definitions ⟨[a, b], ms⟩ .defined) :=
  indeterminate_of (favour_first a b ms ha hr) (favour_second a b ms hb hr) .vanbracna a (by
    have hr' : rival b a = true := by rw [rival_comm]; exact hr
    simp [favour, ha, hr', rival_self])

/-- A man (1) who has lived for three years with a woman (1), with no common child. -/
def first : Community := { woman := 1, man := 1, lifeTogether := true, years := 3, commonChild := false }

/-- The same man, for the same three years, with another woman (2). -/
def second : Community := { first with woman := 2 }

/-- Nobody is married. -/
def parallel : World := { communities := [first, second], marriages := [] }

/-- **Witness**: `first` and `second`. 'The first is an extramarital union, so the second is not' and the reverse both
satisfy čl. 3, and they differ on each of the two. -/
theorem defect : DefinitionIndeterminate (definitions parallel .defined) :=
  indeterminate_of_rivals first second [] (by decide) (by decide) (by decide)

/-- Not both: a meaning that gives the term to one takes it from the other; and not neither. So exactly one is an
extramarital union, and čl. 3 does not say which. -/
theorem exactly_one (m : Term → Community → Bool) (h : (definitions parallel .defined).Satisfied m) :
    m .vanbracna first = !m .vanbracna second := by
  have e := congrFun ((satisfied_iff _ _ m).1 h) first
  have f : facts parallel first = true := by decide
  have r : rival second first = true := by decide
  simpa [cl3, f, r, rival_self, parallel] using e

/-- There is no least meaning, so the inductive reading picks none either. -/
theorem no_least : NoLeastMeaning (definitions parallel .defined) :=
  noLeastMeaning_of (favour_first first second [] (by decide) (by decide))
    (favour_second first second [] (by decide) (by decide)) (by
      intro m hm l₁ l₂
      have e := exactly_one m hm
      cases h : m .vanbracna second with
      | true => exact absurd (l₁ .vanbracna second h) (by decide)
      | false => rw [h] at e; exact absurd (l₂ .vanbracna first e) (by decide))

/-- Control: read as a mere fact, the inner words make no circle and the meaning is fixed in every world. -/
theorem factual_determined (w : World) : (definitions w .factual).Determined := by
  apply determined_of
  intro m₁ m₂ h₁ h₂ t
  cases t
  rw [satisfied_iff] at h₁ h₂
  rw [h₁, h₂]
  rfl

theorem factual_not_indeterminate (w : World) : ¬ DefinitionIndeterminate (definitions w .factual) :=
  not_indeterminate_of_determined (factual_determined w)

/-- On that reading neither of the two parallel unions is one. -/
theorem factual_neither (m : Term → Community → Bool) (h : (definitions parallel .factual).Satisfied m) :
    m .vanbracna first = false ∧ m .vanbracna second = false := by
  rw [satisfied_iff] at h
  rw [h]
  exact ⟨rfl, rfl⟩

/-! ## The condition read over the whole life of the union -/

/-- One of the two unions, in a year counted from the beginning of the first. -/
structure Moment where
  isSecond : Bool
  year : Nat
  deriving DecidableEq, Repr

/-- Čl. 3 for the two parallel unions, the second begun `gap` years after the first, no child and no marriage: three years
have passed, and in no year of its life was the other an extramarital union. -/
def throughout (gap : Nat) : DefinitionSet Term Moment :=
  let d : Definition Term Moment :=
    { term := .vanbracna, source := src "čl. 3", scope := "u smislu ovog Zakona", quote := (cl3 parallel .defined).quote
      meaning := fun m x =>
        let start := if x.isSecond then gap else 0
        decide (start + 3 ≤ x.year) && decide (∀ y, y < x.year + 1 → start ≤ y → m .vanbracna ⟨!x.isSecond, y⟩ = false) }
  { defs := [d], defined := fun _ => ⟨d, by simp, rfl⟩ }

theorem throughout_iff (gap : Nat) (m : Term → Moment → Bool) (h : (throughout gap).Satisfied m) (b : Bool) (n : Nat) :
    m .vanbracna ⟨b, n⟩ = true ↔ (if b then gap else 0) + 3 ≤ n ∧
      ∀ y, y < n + 1 → (if b then gap else 0) ≤ y → m .vanbracna ⟨!b, y⟩ = false := by
  have e := congrFun (h _ (List.mem_cons_self _ _)) ⟨b, n⟩
  rw [show m .vanbracna ⟨b, n⟩ = _ from e]
  simp

/-- Two unions begun together are still not told apart. -/
theorem throughout_same_start_indeterminate : DefinitionIndeterminate (throughout 0) := by
  have key : ∀ b : Bool, (throughout 0).Satisfied (fun _ x => x.isSecond == b && decide (3 ≤ x.year)) := by
    intro b d hd
    simp only [throughout, List.mem_singleton] at hd
    subst hd
    funext ⟨c, n⟩
    rw [Bool.eq_iff_iff]
    cases b <;> cases c <;> simp
    all_goals
      intro hn
      exact ⟨n, by omega, hn⟩
  exact indeterminate_of (key false) (key true) .vanbracna ⟨false, 3⟩ (by decide)

/-- Where one began a year or more earlier, that reading gives the term to it alone: the meaning is fixed. -/
theorem throughout_earlier_determined (gap : Nat) (hg : 0 < gap) : (throughout gap).Determined := by
  have key : ∀ m, (throughout gap).Satisfied m →
      (∀ n, m .vanbracna ⟨true, n⟩ = false) ∧ ∀ n, m .vanbracna ⟨false, n⟩ = decide (3 ≤ n) := by
    intro m hm
    have it := throughout_iff gap m hm
    have early : ∀ y, y < gap + 3 → m .vanbracna ⟨true, y⟩ = false := by
      intro y hy
      cases h : m .vanbracna ⟨true, y⟩ with
      | false => rfl
      | true => have := ((it true y).1 h).1; simp at this; omega
    have firstWins : ∀ y, 3 ≤ y → y < gap + 3 → m .vanbracna ⟨false, y⟩ = true := by
      intro y h3 hy
      exact (it false y).2 ⟨by simpa using h3, fun z hz _ => early z (by omega)⟩
    have never : ∀ n, m .vanbracna ⟨true, n⟩ = false := by
      intro n
      cases h : m .vanbracna ⟨true, n⟩ with
      | false => rfl
      | true =>
        have hh := (it true n).1 h
        have h1 : gap + 3 ≤ n := by simpa using hh.1
        have h2 := hh.2 (gap + 2) (by omega) (by simp)
        have h3 := firstWins (gap + 2) (by omega) (by omega)
        simp only [Bool.not_true] at h2
        rw [h3] at h2
        cases h2
    refine ⟨never, fun n => ?_⟩
    rw [Bool.eq_iff_iff, it false n]
    simp
    exact fun _ y _ => never y
  apply determined_of
  intro m₁ m₂ h₁ h₂ t
  cases t
  funext ⟨b, n⟩
  cases b
  · rw [(key m₁ h₁).2, (key m₂ h₂).2]
  · rw [(key m₁ h₁).1, (key m₂ h₂).1]

end BihLaw.Findings.Bih2101CrossCheck
