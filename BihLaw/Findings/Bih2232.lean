import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2232: grievous injury of a family member in a provoked rage: three months to three years (čl. 172 st. 6) vs one to eight or two to ten years (čl. 172 st. 4)

Krivični zakon Federacije Bosne i Hercegovine (Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25;
36/03 with every amending act applied in corpus/, no official consolidated text). Formalized in MH-1618.

The law: 'Ko drugoga teško tjelesno ozlijedi ili mu zdravlje teško naruši …' (čl. 172 st. 1); st. 2 has the graver injuries, st. 3 the death of the injured. 'Ako je krivično djelo iz
st. (1) do (3) ovog člana učinjeno prema djetetu ili trudnoj ženi ili članu porodice ili bliskoj osobi ili prema osobi posebno ranjivoj zbog teže tjelesne ili duševne smetnje ili iz
mržnje, kaznit će se za krivično djelo iz stava (1) ovog člana kaznom zatvora od jedne do osam godina, za krivično djelo iz stava (2) ovog člana kaznom zatvora od dvije do deset godina,
a za krivično djelo iz stava (3) ovog člana kaznom zatvora od tri do 15 godina.' (st. 4). 'Ko krivično djelo iz st. (1) do (3) ovog člana učini na mah, doveden bez svoje krivnje u
jaku razdraženost ili prepast napadom, zlostavljanjem ili teškim vrijeđanjem od ozlijeđenog, kaznit će se za krivično djelo iz st. (1) i (2) kaznom zatvora od tri mjeseca do tri
godine, a za krivično djelo iz stava (3) kaznom zatvora od šest mjeseci do pet godina.' (st. 6).

Modelling choices.
* Common question of BIH-2232 and BIH-2233 (MH-1618): does the privileged form (provoked rage) prevail over the aggravated one (a family member)? The act does not say. The privilege
  turns on the offender's state of mind and the victim's own attack, the aggravation on the tie between them; the conditions cross, so *lex specialis* does not order them.
* St. 4 and st. 6 both start from 'krivično djelo iz st. (1) do (3)' and each sets a new range for it. St. 6 stands after st. 4 and does not name it. That can be read as leaving st. 4
  untouched or as covering every offence of st. 1 to 3, also against a relative; the text decides neither.
* Not taken: st. 6 as an unwritten exception to st. 4. A court may well read it so, as the milder form made for the very state the offender was in; then nothing collides
  (`no_collision_if_privileged_prevails`). The reverse, st. 4 as an exception to st. 6, would leave the privilege to injuries among strangers (`no_collision_if_aggravated_prevails`).
* Both are forms of one offence in one article, one injury of one person: čl. 54 has nothing to join. Were they two, nothing would collide: `no_collision_if_two`.
* An injury by negligence (st. 5) is left out for both.
* A range is read as in BIH-0096: a permission to impose any sentence within it and a duty to stay within it (čl. 49 st. 1: 'Sud će učinitelju krivičnog
  djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'). As two duties only, overlapping ranges would not collide.
* Mitigation (čl. 50, 51) lowers a floor and never lifts a ceiling: the witness sentence is above a ceiling.
* Priority: one act, so posterior does not order the two; neither provision names the other or gives way to it.
-/

namespace BihLaw.Findings.Bih2232

def kzSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25", article }

/-- Conduct: the prison sentence determined for the act, in months. -/
abbrev Months := Nat

/-- Which paragraph has the basic offence. -/
inductive Injury where
  /-- Grievous injury (st. 1). -/
  | grievous
  /-- Danger to life, loss of an organ, lasting incapacity (st. 2). -/
  | gravest
  /-- The injured dies of it (st. 3). -/
  | fatal
  deriving DecidableEq, Repr

/-- An offence of čl. 172 st. 1 to 3: an intended grievous injury. -/
structure Case where
  injury : Injury
  /-- The victim is a family member or close person (čl. 2 st. 15, 16). -/
  close : Bool
  /-- The victim is a child, pregnant or especially vulnerable, or the act is done out of hatred (st. 4). -/
  otherGround : Bool
  /-- Done on the spur of the moment ('na mah'). -/
  onTheSpot : Bool
  /-- In strong irritation or fright, brought about without the offender's fault by the injured person's attack, ill-treatment or grave insult (st. 6). -/
  provoked : Bool

/-- The range of st. 4, in months. -/
def range4 : Injury → Months → Prop
  | .grievous, m => 12 ≤ m ∧ m ≤ 96
  | .gravest, m => 24 ≤ m ∧ m ≤ 120
  | .fatal, m => 36 ≤ m ∧ m ≤ 180

/-- The range of st. 6, in months. -/
def range6 : Injury → Months → Prop
  | .grievous, m => 3 ≤ m ∧ m ≤ 36
  | .gravest, m => 3 ≤ m ∧ m ≤ 36
  | .fatal, m => 6 ≤ m ∧ m ≤ 60

/-- čl. 172 st. 4, quoted above. Conditions encoded: an offence of st. 1 to 3 against a victim on the list, or out of hatred. The court may impose any sentence of the range. -/
def aggravated : Norm Case Months :=
  { source := kzSource "čl. 172 st. 4"
    scope := fun s => s.close = true ∨ s.otherGround = true
    deontic := .permission fun s m => range4 s.injury m }

/-- čl. 172 st. 6, quoted above. Conditions encoded: an offence of st. 1 to 3 done on the spur of the moment in a provoked rage or fright. The court must stay within the range. -/
def provokedInjury : Norm Case Months :=
  { source := kzSource "čl. 172 st. 6"
    scope := fun s => s.onTheSpot = true ∧ s.provoked = true
    deontic := .duty fun s m => range6 s.injury m }

/-- Witness: a woman whom her husband has just beaten grievously injures him in a sudden rage. -/
def witness (i : Injury) : Case :=
  { injury := i, close := true, otherGround := false, onTheSpot := true, provoked := true }

/-- She does so months later, by plan: st. 4 only. -/
def planned : Case := { witness .grievous with onTheSpot := false, provoked := false }

/-- The attacker was a stranger: st. 6 only. -/
def strangerAttacker : Case := { witness .grievous with close := false }

theorem unsettled : ¬ Settled aggravated provokedInjury ∧ ¬ Settled provokedInjury aggravated :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := planned) (Or.inl rfl) (fun h => Bool.noConfusion h.1))
    (not_moreSpecific_of (t := strangerAttacker) ⟨rfl, rfl⟩ (fun h => h.elim Bool.noConfusion Bool.noConfusion))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The witness in words: the husband has beaten his wife; in a sudden rage she injures him grievously. The victim is a family member, so st. 4 lets the court impose five years; the act
was done in a provoked rage, so st. 6 forbids more than three. -/
theorem conflict : GenuineConflict aggravated provokedInjury :=
  ⟨witness .grievous,
    ⟨Norm.applies_of_no_exceptions rfl (Or.inl rfl),
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      60, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩, unsettled⟩

/-- The same for an injury of st. 2. -/
theorem conflict_gravest : GenuineConflict aggravated provokedInjury :=
  ⟨witness .gravest,
    ⟨Norm.applies_of_no_exceptions rfl (Or.inl rfl),
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      60, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩, unsettled⟩

/-- And when the injured dies: ten years against a ceiling of five. -/
theorem conflict_fatal : GenuineConflict aggravated provokedInjury :=
  ⟨witness .fatal,
    ⟨Norm.applies_of_no_exceptions rfl (Or.inl rfl),
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      120, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩, unsettled⟩

/-! ## The two ways to order them that the text does not state -/

/-- st. 4 with an unwritten exception for provoked acts. -/
def aggravatedUnlessProvoked : Norm Case Months :=
  { aggravated with
    exceptions := [{ source := kzSource "čl. 172 st. 6", holds := fun s => s.onTheSpot = true ∧ s.provoked = true }] }

theorem no_collision_if_privileged_prevails (s : Case) : ¬ GenuineConflictAt aggravatedUnlessProvoked provokedInjury s := by
  intro hg
  exact not_genuine_of_defeated (Or.inl ⟨_, List.Mem.head _, hg.1.2.1.1⟩) hg

/-- st. 6 with an unwritten exception for the victims of st. 4. -/
def provokedUnlessListed : Norm Case Months :=
  { provokedInjury with
    exceptions := [{ source := kzSource "čl. 172 st. 4", holds := fun s => s.close = true ∨ s.otherGround = true }] }

theorem no_collision_if_aggravated_prevails (s : Case) : ¬ GenuineConflictAt aggravated provokedUnlessListed s := by
  intro hg
  exact not_genuine_of_defeated (Or.inr ⟨_, List.Mem.head _, hg.1.1.1⟩) hg

/-! ## Were they two offences

Čl. 54 st. 1: 'Ako je počinitelj jednom radnjom ili s više radnji počinio više krivičnih djela za koja mu se istovremeno sudi, sud će najprije
utvrditi kazne za svako od tih krivičnih djela …'. -/

/-- The norm `n`, bounding only the sentence for its own offence (`mine`: `true` for the first of the two). -/
def ifTwo (mine : Bool) (n : Norm Case Months) : Norm Case (Bool × Months) :=
  { source := n.source
    scope := n.scope
    deontic := match n.deontic with
      | .permission p => .permission fun s f => f.1 = mine ∧ p s f.2
      | .duty d => .duty fun s f => f.1 = mine → d s f.2 }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide (ifTwo true aggravated) (ifTwo false provokedInjury) s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih2232
