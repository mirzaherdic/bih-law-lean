import BihLaw.Defeasible

/-!
# BIH-2093 (rejected): full adoption by a stepparent: rights between the child and its blood relatives continue (FBiH Porodični zakon čl. 114) vs mutual inheritance rights end (FBiH Zakon o nasljeđivanju čl. 4 st. 2)

Formalized in MH-1518.

Porodični zakon Federacije Bosne i Hercegovine, PZ (Službene novine Federacije BiH 35/05, 41/05 (ispravka), 31/14, 32/19 (presuda Ustavnog suda FBiH); the
correction 41/05 was not read), in force 28 June 2005 (čl. 388).
* Čl. 114: 'Potpunim usvojenjem prestaju međusobna prava i dužnosti usvojenika i njegovih krvnih srodnika, osim ako dijete usvoji maćeha ili očuh.'

Zakon o nasljeđivanju u Federaciji Bosne i Hercegovine, ZN (Službene novine Federacije BiH 80/14, 32/19 (presuda Ustavnog suda FBiH)), in force 9 October 2014 (čl. 277).
* Čl. 4 st. 2: 'U slučaju potpunog usvojenja prestaju međusobna nasljedna prava usvojenika i njegovih potomaka sa njegovim srodnicima po krvi.'
* Čl. 1 st. 1: 'Nasljedno pravo u Federaciji Bosne i Hercegovine … ostvaruje se po odredbama ovog zakona.'
* Čl. 275 st. 2: 'Posebni propisi o nasljeđivanju ostaju na snazi ukoliko nisu u suprotnosti s odredbama ovog zakona.'
* Čl. 269 st. 1: the parties' rights are judged by the law applied when the succession opened.

**Whether they collide at all is open.** Čl. 4 st. 2 may speak only of the full adoption that breaks the tie of blood; then the child inherits from the mother and nothing
collides (`no_collision_if_read_together`). If it covers every full adoption, as it is worded, they collide (`collide`).

**If they collide, the inheritance law prevails.**
* Čl. 114 is a rule on 'međusobna prava i dužnosti' as one class: maintenance, contact, inheritance. A class is compared whole (MH-1247). So it is wider than čl. 4 st. 2 on the right
  and narrower on the adopter; the conditions cross, and *lex posterior* points to the law of 2014 alone (`settled`), as in BIH-1703.
* **Effect of čl. 275 st. 2.** Cut down to inheritance, čl. 114 would be the special and earlier rule, and without more the two rules of priority would point apart
  (`unsettled_if_cut_down`). But then it is a special rule on inheritance, and čl. 275 st. 2 says what becomes of those: they stay in force only if not contrary to the later law. Where čl. 4 st. 2 ends the
  right, čl. 114 no longer applies to it (`not_genuine_if_cut_down`). To read 'propisi' as whole acts on inheritance only, and so not the family law, does not help čl. 114: a law that ends contrary
  rules made specially for inheritance does not leave standing one that only touches it.

So each reading gives an answer: nothing collides, or the later law governs. Which of the two is right decides whether the child inherits; that is a question of interpretation, not a genuine conflict.

**Modelling choices.** Situation: a right between a fully adopted child and a blood relative: which right, who adopted, whether it is judged under the law of 2014. The witness is the parent
married to the adopter (čl. 156 st. 2); čl. 114 does not say whether the other parent's relatives are meant too, and nothing here depends on it. Conduct: whether the body deciding on the right treats it as continuing.
-/

namespace BihLaw.Findings.Bih2093

/-- A right between a fully adopted child and a blood relative. -/
structure Relation where
  /-- a right of inheritance; otherwise another right or duty (maintenance, contact) -/
  inheritance : Bool
  /-- the adopter is the child's stepmother or stepfather -/
  stepparent : Bool
  /-- it is judged under the inheritance law of 2014 (ZN čl. 269 st. 1, 277) -/
  underLaw2014 : Bool
  deriving DecidableEq, Repr

/-- Conduct: the right is treated as continuing. -/
abbrev Continues := Bool

def pzSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Porodični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/05, 41/05 (ispravka), 31/14, 32/19 (presuda Ustavnog suda FBiH)", article }

def znSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o nasljeđivanju u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 80/14, 32/19 (presuda Ustavnog suda FBiH)", article }

/-- PZ čl. 114, the case of its exception (quoted above). Condition encoded: a stepparent adopted. Every right and duty. Compliant: the right continues. -/
def continues : Norm Relation Continues :=
  { source := pzSrc "čl. 114"
    enacted := 20050628
    scope := fun r => r.stepparent = true
    deontic := .duty fun _ c => c = true }

/-- ZN čl. 4 st. 2 as worded (quoted above). Conditions encoded: a right of inheritance, judged under the law of 2014. Every full adoption. Compliant: the right does not continue. -/
def ends : Norm Relation Continues :=
  { source := znSrc "čl. 4 st. 2"
    enacted := 20141009
    scope := fun r => r.inheritance = true ∧ r.underLaw2014 = true
    deontic := .duty fun _ c => c = false }

/-- The mother dies after her husband fully adopted her child: the child's right to inherit from her. -/
def witness : Relation := ⟨true, true, true⟩

/-- As worded, the two collide there. -/
theorem collide : Collide continues ends witness :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, fun _ h => Bool.noConfusion (h.1.symm.trans h.2)⟩

/-- The later law prevails: čl. 114 covers every right and is not the narrower rule. -/
theorem settled : Settled ends continues := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Bool.noConfusion (hp.2.2.1 ⟨false, true, true⟩ rfl).1
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | express => exact hp.elim id And.left
  | superior =>
    obtain ⟨h, _⟩ := hp
    rcases h with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by unfold Rank.Above; decide)
    · cases h
    · exact h

theorem not_genuine : ¬ GenuineConflict continues ends :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inr settled) h

/-! ## The other readings -/

/-- ZN čl. 4 st. 2 read together with PZ čl. 114: only the full adoption that breaks the tie of blood. -/
def endsReadTogether : Norm Relation Continues :=
  { ends with scope := fun r => ends.scope r ∧ r.stepparent = false }

theorem no_collision_if_read_together (r : Relation) : ¬ Collide continues endsReadTogether r :=
  fun ⟨ha, hb, _⟩ => Bool.noConfusion (hb.1.2.symm.trans ha.1)

/-- PZ čl. 114 cut down to rights of inheritance under the law of 2014. -/
def continuesCutDown : Norm Relation Continues :=
  { continues with scope := fun r => r.stepparent = true ∧ ends.scope r }

/-- Without ZN čl. 275 st. 2 the special rule would be the earlier one and nothing would order the two. -/
theorem unsettled_if_cut_down : ¬ Settled continuesCutDown ends ∧ ¬ Settled ends continuesCutDown :=
  unsettled_specialis_posterior
    ⟨rfl, rfl, fun _ h => h.2, ⟨true, false, true⟩, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h.1⟩
    ⟨rfl, rfl, by decide, by decide, by decide⟩

/-- ZN čl. 275 st. 2 (quoted above): a special rule on inheritance does not stay in force where it is contrary to the law, here where čl. 4 st. 2 ends the right. -/
def contraryRulesEnd : Exception Relation :=
  { source := znSrc "čl. 275 st. 2", holds := ends.scope }

/-- With ZN čl. 275 st. 2 the cut-down rule gives way wherever the two meet. -/
theorem not_genuine_if_cut_down : ¬ GenuineConflict { continuesCutDown with exceptions := [contraryRulesEnd] } ends :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inl ⟨contraryRulesEnd, List.mem_singleton.2 rfl, h.1.2.1.1⟩) h

end BihLaw.Findings.Bih2093
