import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0672: governing board of a public preschool institution in Tuzlanski kanton: three to five members (Zakon o predškolskom odgoju i obrazovanju čl. 64 st. 1) vs parity of the founder, the parents' council and the professional staff (čl. 64 st. 2)

Formalized in MH-736.

Закон о предшколском одгоју и образовању (Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 5/22, 5/25,
18/25), čl. 64:
* st. 1: 'Управни одбор јавне предшколске установе броји три до пет чланова, које именује оснивач.'
* st. 2: 'Чланови управног одбора бирају се на основу јавног конкурса по принципу паритетне заступљености оснивача,
  вијећа родитеља и стручног особља предшколске установе.'

Modelling choices.
* Situation: a preschool institution of the canton whose founder appoints a regular governing board. The provisional
  board of st. 6–8 is outside, for both norms alike.
* Conduct: the board appointed, as the number of members from each of the three groups of st. 2 and from outside them.
* St. 1 is read as a choice left to the founder: a board of three, four or five. This is how a range was read in BIH-0565
  (certified): its upper part would have no use if one size were fixed.
* 'паритетна заступљеност' is read as the same number of members from each group, the reading BIH-0261 (certified) gives
  the identical words of the framework law (Okvirni zakon o predškolskom odgoju i obrazovanju čl. 36 st. 2), with its
  sources there. St. 2 speaks of 'чланови', all of them, so no member comes from outside the three groups.
* A board of three honours both paragraphs (`jointly_met`), so this is a permission conflict, not a duty conflict: st. 2
  empties the choice of four or five that st. 1 gives. If st. 1 is read as an outer limit only, a second duty beside
  st. 2, nothing collides (`limit_no_collision`); the finding rests on the reading as a choice.
* Not modelled: the national structure (st. 9, 'у принципу') and the balance of the sexes (st. 10, 'у правилу').
-/

namespace BihLaw.Findings.Bih0672

/-- A preschool institution of the canton whose founder appoints the governing board. -/
structure Institution where
  /-- 'јавна предшколска установа' -/
  isPublic : Bool
  deriving Repr

/-- The board: members from each group of st. 2, and from outside them. -/
structure Board where
  founder : Nat
  parents : Nat
  staff : Nat
  others : Nat
  deriving Repr

def Board.size (b : Board) : Nat := b.founder + b.parents + b.staff + b.others

def tkSource (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law,
    act := "Zakon o predškolskom odgoju i obrazovanju",
    gazette := "Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 5/22, 5/25, 18/25",
    article := article }

/-- čl. 64 st. 1: 'Управни одбор јавне предшколске установе броји три до пет чланова, које именује оснивач.'

Conditions encoded: a public preschool institution. Allowed: a board of three, four or five members. -/
def size : Norm Institution Board :=
  { source := tkSource "čl. 64 st. 1"
    scope := fun i => i.isPublic = true
    deontic := .permission fun _ b => 3 ≤ b.size ∧ b.size ≤ 5 }

/-- čl. 64 st. 2: 'Чланови управног одбора бирају се … по принципу паритетне заступљености оснивача, вијећа родитеља и
стручног особља предшколске установе.'

Conditions encoded: a public preschool institution (the board of st. 1; čl. 63 st. 1). Compliant: the same number of
members from each of the three groups, and none from outside them. -/
def parity : Norm Institution Board :=
  { source := tkSource "čl. 64 st. 2"
    scope := fun i => i.isPublic = true
    deontic := .duty fun _ b => b.founder = b.parents ∧ b.parents = b.staff ∧ b.others = 0 }

/-- Witness: in 2026 a municipality of the canton appoints the board of its public kindergarten. -/
def witness : Institution := { isPublic := true }

/-- The founder appoints five members, two of its own, two for the staff and one for the parents. St. 1 allows a board of
five; st. 2 forbids every board of five. -/
theorem collide : Collide size parity witness :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    { founder := 2, parents := 1, staff := 2, others := 0 }, ⟨by decide, by decide⟩, fun h => absurd h.1 (by decide)⟩

/-- One article, the same conditions, no clause on priority: neither paragraph is settled over the other. -/
theorem conflict : GenuineConflict size parity :=
  ⟨witness, collide,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The collision is not one of the split chosen: of the sizes st. 1 allows, parity admits only three. -/
theorem only_three (b : Board) (h3 : 3 ≤ b.size) (h5 : b.size ≤ 5)
    (hp : b.founder = b.parents ∧ b.parents = b.staff ∧ b.others = 0) : b.size = 3 := by
  obtain ⟨h1, h2, h4⟩ := hp
  unfold Board.size at *
  omega

/-- A board of one member from each group honours both paragraphs. -/
theorem jointly_met : ∃ b : Board, (3 ≤ b.size ∧ b.size ≤ 5) ∧
    b.founder = b.parents ∧ b.parents = b.staff ∧ b.others = 0 :=
  ⟨{ founder := 1, parents := 1, staff := 1, others := 0 }, by decide⟩

/-- The other reading of st. 1, not taken: an outer limit the founder must keep to, no choice. -/
def sizeLimit : Norm Institution Board :=
  { size with deontic := .duty fun _ b => 3 ≤ b.size ∧ b.size ≤ 5 }

/-- On that reading nothing collides: the founder appoints three. -/
theorem limit_no_collision (i : Institution) : ¬ Collide sizeLimit parity i := by
  intro ⟨_, _, h⟩
  obtain ⟨b, hb⟩ := jointly_met
  exact h b hb

/-- Control: a private institution falls under neither paragraph. -/
theorem no_collision_private : ¬ Collide size parity { isPublic := false } :=
  fun h => Bool.noConfusion h.1.1

end BihLaw.Findings.Bih0672
