import BihLaw.Core
import BihLaw.Defects

/-!
# BIH-3114: a child born abroad of one RS and one FBiH parent, the 'child of čl. 6' (Zakon o državljanstvu RS čl. 8 st. 1 tač. b)

Formalized in MH-2162; rejected: as printed the rule has cases (`live`). Zakon o državljanstvu Republike Srpske (59/14).

* Čl. 8 st. 1: 'Ako jedan od roditelja djeteta iz člana 6. ovog zakona ima državljanstvo Republike Srpske, a drugi ima državljanstvo Federacije Bosne i
  Hercegovine, dijete stiče državljanstvo Republike Srpske: … b) ako je rođeno u inostranstvu: 1) ukoliko su roditelji saglasni ili 2) ukoliko roditelji
  nisu saglasni, ako roditelj koji je podnio prijavu … ima državljanstvo Republike Srpske.'
* Čl. 6: a child a) 'čija oba roditelja u trenutku rođenja djeteta imaju državljanstvo Republike Srpske, bez obzira na njegovo mjesto rođenja'; b) one of whose
  parents 'bio državljanin Republike Srpske u trenutku rođenja djeteta i dijete je rođeno na teritoriji Republike Srpske'; v) the same, 'a dijete je
  rođeno u inostranstvu, ako bi ono inače bilo bez državljanstva'.
* State law (22/16) čl. 6 tač. a: a child 'čija su oba roditelja bili državljani Bosne i Hercegovine u vrijeme rođenja djeteta, bez obzira na mjesto njegovog
  rođenja' is a citizen of BiH. RS law čl. 2 st. 1: every citizen of Republika Srpska is one of BiH (state law čl. 2 st. 1: of either entity).

**The claim** was that the 'child of čl. 6' with one RS and one FBiH parent, born abroad, does not exist. It holds only if čl. 8 st. 1 also speaks of the
parents' citizenship **at birth** (`dead_if_at_birth`). It does not say so: it has 'ima', while čl. 6, 7, 8 st. 2 and 3 and 9 all write 'u trenutku' or
'u vrijeme rođenja djeteta'. As printed, a child born in Vienna to two citizens of Republika Srpska, one of whom moved to the Federation and changed
the entity citizenship (čl. 29 st. 3) before the child was reported, is a child of čl. 6 tač. a, born abroad, with one RS and one FBiH parent.

**What is left.** That child is already a citizen under čl. 6, so the literal rule adds nothing for it, and the reference to čl. 6 is probably a slip for
descent in general (`live_as_meant`). A rule that repeats a result is not a dead rule. The claim takes the reference at its word, so 'ima' has to be
taken at its word too.

**'Inače bez državljanstva'** (čl. 6 tač. v) read of the entity citizenship alone would give the rule cases even at birth (`live_if_entity_citizenship`).

Modelling choices.
* A person has the citizenship of one entity or none (čl. 29 st. 3: acquiring the other ends the first).
-/

namespace BihLaw.Findings.Bih3114

open BihLaw

/-- A parent's citizenship. -/
inductive Citizenship where
  | rs
  | fbih
  /-- none of either entity: a foreigner or a stateless person -/
  | neither
  deriving DecidableEq, Repr

structure Child where
  /-- the parents' citizenship when the child was born -/
  atBirth : Citizenship × Citizenship
  /-- their citizenship when čl. 8 is applied -/
  now : Citizenship × Citizenship
  /-- where the child was born -/
  bornInRS : Bool
  bornAbroad : Bool
  /-- has a citizenship of a foreign state -/
  foreign : Bool
  parentsAgree : Bool
  /-- the parent who reported the child is a citizen of Republika Srpska -/
  reportedByRS : Bool
  deriving Repr

def Citizenship.OfBiH (c : Citizenship) : Prop := c = .rs ∨ c = .fbih

/-- One of the two is a citizen of Republika Srpska. -/
def OneRS (p : Citizenship × Citizenship) : Prop := p.1 = .rs ∨ p.2 = .rs

/-- One is a citizen of Republika Srpska, the other of the Federation. -/
def Mixed (p : Citizenship × Citizenship) : Prop := (p.1 = .rs ∧ p.2 = .fbih) ∨ (p.1 = .fbih ∧ p.2 = .rs)

/-- Without citizenship but for čl. 6 tač. v: no foreign one, and none of BiH under the state law čl. 6 tač. a. -/
def OtherwiseStateless (s : Child) : Prop := s.foreign = false ∧ ¬ (s.atBirth.1.OfBiH ∧ s.atBirth.2.OfBiH)

/-- 'Dijete iz člana 6', `without` saying what tač. v means by being without citizenship. -/
def OfArticle6 (without : Child → Prop) (s : Child) : Prop :=
  (s.atBirth.1 = .rs ∧ s.atBirth.2 = .rs) ∨ (OneRS s.atBirth ∧ s.bornInRS = true) ∨
    (OneRS s.atBirth ∧ s.bornAbroad = true ∧ without s)

/-- Čl. 8 st. 1 tač. b (quoted above). `who`: the child the lead-in means; `parents`: the parents' citizenship it looks at. Conditions encoded: such
a child; one RS and one FBiH parent; born abroad (so not in Republika Srpska); the parents agree, or the one who reported is of Republika Srpska.
Conduct: whether the child acquires citizenship. -/
def ruleWith (who : Child → Prop) (parents : Child → Citizenship × Citizenship) : Norm Child Bool :=
  { source :=
      { jurisdiction := .rs, rank := .law, act := "Zakon o državljanstvu Republike Srpske",
        gazette := "Službeni glasnik Republike Srpske 59/14", article := "čl. 8 st. 1 tač. b" }
    scope := fun s => who s ∧ Mixed (parents s) ∧ (s.bornAbroad = true ∧ s.bornInRS = false) ∧
      (s.parentsAgree = true ∨ s.reportedByRS = true)
    deontic := .duty fun _ acquires => acquires = true }

/-- Čl. 8 st. 1 tač. b as printed: the child of čl. 6, and parents who now have ('ima') the two citizenships. -/
def rule : Norm Child Bool := ruleWith (OfArticle6 OtherwiseStateless) Child.now

/-- Born in Vienna to two citizens of Republika Srpska; one has since become a citizen of the Federation; the parents agree. -/
def vienna : Child := ⟨(.rs, .rs), (.rs, .fbih), false, true, false, true, true⟩

/-- As printed the rule has a case: `vienna` is a child of čl. 6 tač. a and now has one RS and one FBiH parent. -/
theorem live : ¬ DeadRule rule :=
  not_deadRule_of_scope (s := vienna) ⟨Or.inl ⟨rfl, rfl⟩, Or.inl ⟨rfl, rfl⟩, ⟨rfl, rfl⟩, Or.inl rfl⟩

/-- The candidate's reading: with the parents' citizenship in čl. 8 taken at birth, as in čl. 6, nobody meets the conditions. -/
theorem dead_if_at_birth : DeadRule (ruleWith (OfArticle6 OtherwiseStateless) Child.atBirth) := by
  intro s ⟨h6, hm, ⟨_, hrs⟩, _⟩
  rcases h6 with ⟨h₁, h₂⟩ | ⟨_, h⟩ | ⟨_, _, _, h⟩
  · rcases hm with ⟨_, m⟩ | ⟨m, _⟩
    · exact Citizenship.noConfusion (h₂.symm.trans m)
    · exact Citizenship.noConfusion (h₁.symm.trans m)
  · exact Bool.noConfusion (hrs.symm.trans h)
  · rcases hm with ⟨m₁, m₂⟩ | ⟨m₁, m₂⟩
    · exact h ⟨Or.inl m₁, Or.inr m₂⟩
    · exact h ⟨Or.inr m₁, Or.inl m₂⟩

/-- Born in Vienna to one citizen of each entity. -/
def mixedAtBirth : Child := { vienna with atBirth := (.rs, .fbih) }

/-- With 'bez državljanstva' in čl. 6 tač. v read of an entity citizenship not yet settled, the rule has cases at birth too. -/
theorem live_if_entity_citizenship : ¬ DeadRule (ruleWith (OfArticle6 fun s => Mixed s.atBirth) Child.atBirth) :=
  not_deadRule_of_scope (s := mixedAtBirth)
    ⟨Or.inr (Or.inr ⟨Or.inl rfl, rfl, Or.inl ⟨rfl, rfl⟩⟩), Or.inl ⟨rfl, rfl⟩, ⟨rfl, rfl⟩, Or.inl rfl⟩

/-- As it was probably meant, for any child with a parent of Republika Srpska at birth, it has cases. -/
theorem live_as_meant : ¬ DeadRule (ruleWith (fun s => OneRS s.atBirth) Child.atBirth) :=
  not_deadRule_of_scope (s := mixedAtBirth) ⟨Or.inl rfl, Or.inl ⟨rfl, rfl⟩, ⟨rfl, rfl⟩, Or.inl rfl⟩

end BihLaw.Findings.Bih3114
