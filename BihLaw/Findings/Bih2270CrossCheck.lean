import BihLaw.Defeasible

/-!
# BIH-2270, cross-check (MH-2095)

Second formalization, made from the claim and the articles alone. On the proposal of the police
commissioner the minister sets the special supplement for the posts of two police officers of
Kanton 10, one with little risk, responsibility and complexity, the other with much.
-/

namespace BihLaw.Findings.Bih2270CrossCheck

/-- What čl. 96 st. 3 has the minister look at, graded for one post. The law gives no measure, so the grades
stand for what the minister has found; the first module makes that finding an open term, which is the more
careful form (noted after the comparison). -/
structure Post where
  /-- 'rizika' -/
  risk : Nat
  /-- 'odgovornosti' -/
  responsibility : Nat
  /-- 'složenosti' -/
  complexity : Nat
  /-- 'posebnih radnih uvjeta' -/
  conditions : Nat

/-- The setting of the supplement of st. 1 by the minister on the commissioner's proposal, for the
holders of two posts. That a proposal was made is part of the situation type: it is how st. 3 is
carried out, and would otherwise make st. 3 look like the special rule. -/
structure Setting where
  first : Post
  second : Post
  /-- both holders are employed in the Uprava policije of the ministry (čl. 2 st. 1) -/
  inPoliceBody : Bool
  /-- both are authorised to apply police powers (čl. 2 st. 2) -/
  policePowers : Bool

/-- What is set: the supplement of st. 1, in percent of each officer's net pay without the increase
for past work. The further 10 % of st. 2 and 4 come 'uz dodatak iz stavka (1)' and are not counted. -/
structure Supplement where
  first : Nat
  second : Nat

/-- `q` is the heavier post on at least one of the four grounds and the lighter on none. -/
def Heavier (q p : Post) : Prop :=
  (p.risk ≤ q.risk ∧ p.responsibility ≤ q.responsibility ∧ p.complexity ≤ q.complexity ∧
    p.conditions ≤ q.conditions) ∧
  (p.risk < q.risk ∨ p.responsibility < q.responsibility ∨ p.complexity < q.complexity ∨
    p.conditions < q.conditions)

def src (art : String) : Source :=
  { jurisdiction := .canton "Kanton 10", rank := .law
    act := "Zakon o policijskim službenicima Kantona 10"
    gazette := "Narodne novine Hercegbosanske županije 11/23, 10/26"
    article := art }

/-- Čl. 96 st. 1 (as written by 10/26 čl. 7): 'Zbog prirode poslova koje obavljaju, njihove
složenosti, rizika, odgovornosti, ovlaštenja koja primjenjuju i poslova za čije se obavljanje izdaju
posebna sigurnosna ovlaštenja policijski službenik ima pravo na poseban (trajni) dodatak na plaću
od 30% na neto plaću policijskog službenika'. The opening words give the reason of the right, for
police work as such, not a further condition: the right is every police officer's (čl. 2). -/
def fixedShare : Norm Setting Supplement :=
  { source := src "čl. 96 st. 1", enacted := 20260826
    scope := fun s => s.inPoliceBody = true ∧ s.policePowers = true
    deontic := .duty fun _ c => c.first = 30 ∧ c.second = 30 }

/-- Čl. 96 st. 3 (11/23): 'Dodatak iz stavka (1) ovog članka utvrđuje ministar na prijedlog
policijskog komesara zavisno od rizika, odgovornosti, složenosti ili posebnih radnih uvjeta na
određenim radnim mjestima.' It speaks of the supplement of st. 1, so of the same officers. Read as
ordering the amount to depend on the post: the heavier post has the higher supplement. -/
def byPost : Norm Setting Supplement :=
  { source := src "čl. 96 st. 3", enacted := 20231230
    scope := fun s => s.inPoliceBody = true ∧ s.policePowers = true
    deontic := .duty fun s c =>
      (Heavier s.second s.first → c.first < c.second) ∧
      (Heavier s.first s.second → c.second < c.first) }

/-- An officer who keeps records at a desk and one who patrols a dangerous area. -/
def witness : Setting :=
  { first := ⟨1, 1, 1, 0⟩, second := ⟨3, 2, 2, 1⟩, inPoliceBody := true, policePowers := true }

theorem witness_heavier : Heavier witness.second witness.first := by
  simp [Heavier, witness]

/-- Both officers of the witness have the right to 30 % (st. 1), and the same supplement must be
higher for the patrol than for the desk (st. 3). Both paragraphs are of one act and cover the same
officers, and neither has words on priority. -/
theorem conflict : GenuineConflict fixedShare byPost := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ?_⟩, ?_⟩
  · intro c ⟨⟨h1, h2⟩, h3, _⟩
    have := h3 witness_heavier
    omega
  · exact unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ => id) (fun _ => id)
      (fun _ => id) (fun _ => id)

/-! ## Controls: other readings -/

/-- Posts that differ on none of the grounds: 30 % for both honours both paragraphs. -/
theorem compatible_if_posts_alike (s : Setting) (h1 : ¬ Heavier s.second s.first)
    (h2 : ¬ Heavier s.first s.second) : ¬ GenuineConflictAt fixedShare byPost s :=
  fun h => h.1.2.2 ⟨30, 30⟩ ⟨⟨rfl, rfl⟩, fun h => absurd h h1, fun h => absurd h h2⟩

/-- St. 1 with a ceiling ('do 30 %'), as 11/23 had it before 10/26 (`meta.json` of the act). -/
def ceiling : Norm Setting Supplement :=
  { fixedShare with enacted := 20231230, deontic := .duty fun _ c => c.first ≤ 30 ∧ c.second ≤ 30 }

/-- With the ceiling the minister could grade the supplement in the witness: the collision came with
the amendment of st. 1, which left st. 3 alone. -/
theorem compatible_before_amendment : ¬ GenuineConflictAt ceiling byPost witness := by
  intro h
  refine h.1.2.2 ⟨10, 30⟩ ⟨⟨by decide, by decide⟩, fun _ => by decide, ?_⟩
  simp [Heavier, witness]

/-- Reading A: st. 3 only names who issues the decision on the supplement and has the minister weigh
the four grounds; it does not order different amounts.
Not taken: 'zavisno od' would then decide nothing. -/
def whoDecides : Norm Setting Supplement :=
  { byPost with deontic := .duty fun _ _ => True }

/-- On reading A nothing collides: the minister sets 30 % for every post. -/
theorem compatible_if_only_who_decides : ¬ GenuineConflict fixedShare whoDecides :=
  fun ⟨_, h⟩ => h.1.2.2 ⟨30, 30⟩ ⟨⟨rfl, rfl⟩, trivial⟩

/-- Reading B: 'na određenim radnim mjestima' limits st. 3 to some posts, those that stand out by one
of the four grounds; the other officers keep the 30 % of st. 1. Not taken: the object of st. 3 is 'Dodatak iz
stavka (1)', the whole supplement and so every officer's, and the posts are where the grounds are measured.
Where the article wants a rule for single posts beside st. 1 it says so: st. 4, 'Uz dodatak iz stavka (1) … za
pojedina radna mjesta'. An inference, no clause. -/
def particularPosts : Norm Setting Supplement :=
  { byPost with scope := fun s => (s.inPoliceBody = true ∧ s.policePowers = true) ∧
      (Heavier s.second s.first ∨ Heavier s.first s.second) }

/-- On reading B st. 3 is the narrower rule and prevails (*lex specialis*): no defect. -/
theorem settled_if_particular_posts : Settled particularPosts fixedShare := by
  refine settled_specialis_within_act rfl rfl rfl ⟨fun _ h => h.1, ?_⟩
    (fun _ => id) (fun _ => id) (fun _ => id)
  refine ⟨{ witness with second := witness.first }, ⟨rfl, rfl⟩, ?_⟩
  intro h
  exact absurd h.2 (by simp [Heavier, witness])

end BihLaw.Findings.Bih2270CrossCheck
