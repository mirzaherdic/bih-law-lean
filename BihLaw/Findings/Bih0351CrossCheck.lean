import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0351, cross-check (MH-485)

Second formalization, written without reading `BihLaw.Findings.Bih0351` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the text in
`corpus/brcko/zakon-o-obrazovanju-u-osnovnim-i-srednjim-skolama-brcko-distrikta-bosne-i-hercegovine/`
(21/24 prečišćeni tekst, with 27/26 and 35/26 applied by hand; neither touches čl. 125).

**The law.** Zakon o obrazovanju u osnovnim i srednjim školama Brčko distrikta Bosne i Hercegovine
(Službeni glasnik Brčko distrikta BiH 21/24 (prečišćeni tekst), 27/26, 35/26 (ispravka)), čl. 125:

* st. 2: "Članove školskog odbora škole koju osniva Distrikt imenuje gradonačelnik."
* st. 3: "Članove školskog odbora škole čiji je osnivač pravno ili fizičko lice imenuje osnivač."
* st. 4: "Školski odbor škole ima pet članova."
* st. 5: "Članovi školskog odbora biraju se iz reda: a) osnivača škole; b) osoblja škole; c) roditelja i
  d) lokalne zajednice."
* st. 6: "Članovi školskog odbora biraju se u skladu s propisanom procedurom, a na principu ravnopravne
  zastupljenosti predstavnika navedenih struktura."

**The collision, on the strict reading.** The Mayor appoints the board of a school the District founded
(st. 2). Every member is chosen from one of the four groups (st. 5) and represents it. If "ravnopravna
zastupljenost" means that each group has the same number of members, the board has 4·k members for some
k, never five (st. 4). No composition honours both. Same act, same situations, no priority clause:
genuine (`conflict`).

**The reading decides it.** The law does not define "ravnopravna zastupljenost", and the corpus uses the
words for bodies whose size cannot be split equally: the Izborni zakon BiH čl. 4.19 st. 3 defines
"Ravnopravna zastupljenost spolova postoji u slučaju kada je jedan od spolova zastupljen s najmanje 40%",
and čl. 2.19 st. 13 takes it as reached in a three-member polling board "kada je jedan od polova
zastupljen sa 1/3"; the RS Zakon o osnovnom vaspitanju i obrazovanju čl. 15 st. 1 asks for "ravnopravna
zastupljenost polova" in a council of 15 members, and the FBiH Zakon o zdravstvenoj zaštiti čl. 77 asks
for "ravnopravnu zastupljenost oba pola" in an ethics committee of five. The Brčko Zakon o predškolskom
vaspitanju i obrazovanju čl. 35 st. 4 to 6 repeats the same formula for a board of five chosen from three
groups, and the state Okvirni zakon o osnovnom i srednjem obrazovanju u BiH čl. 51 st. 3 (which this
article follows) gives the principle without any number of members. On the reading of balanced
representation, no group more than one member ahead of another (`balanced`), the board of five 2-1-1-1
(two from the founder, one from each other group) honours both, and there is no collision
(`balanced_compliable`). The conflict is proved only on the strict reading.
-/

namespace BihLaw.Findings.Bih0351CrossCheck

open BihLaw

/-- The board to be appointed: a school founded by the District (st. 2) or by a legal or natural person
(st. 3). -/
structure Situation where
  districtFounded : Bool
  deriving Repr, DecidableEq

/-- The board's composition: how many members represent each group of st. 5. Each member is chosen from,
and counted for, one group. -/
structure Conduct where
  founder : Nat
  staff : Nat
  parents : Nat
  community : Nat
  deriving Repr, DecidableEq

def Conduct.size (c : Conduct) : Nat := c.founder + c.staff + c.parents + c.community

def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law,
    act := "Zakon o obrazovanju u osnovnim i srednjim školama Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 21/24 (prečišćeni tekst), 27/26, 35/26 (ispravka)",
    article }

/-- čl. 125 st. 4: "Školski odbor škole ima pet članova." Every school's board. Duty: five members (all
chosen from the groups of st. 5, so the size is the sum of the four counts). -/
def fiveMembers : Norm Situation Conduct :=
  { source := src "čl. 125 st. 4",
    scope := fun _ => True,
    deontic := .duty fun _ c => c.size = 5 }

/-- čl. 125 st. 5 and 6, strict reading: members "biraju se iz reda" the four groups "na principu
ravnopravne zastupljenosti predstavnika navedenih struktura", read as the same number of members for
each group. -/
def equalRepresentation : Norm Situation Conduct :=
  { source := src "čl. 125 st. 6",
    scope := fun _ => True,
    deontic := .duty fun _ c =>
      c.founder = c.staff ∧ c.staff = c.parents ∧ c.parents = c.community }

/-- čl. 125 st. 5 and 6, balanced reading: every group represented, and no group more than one member
ahead of another. -/
def balanced : Norm Situation Conduct :=
  { source := src "čl. 125 st. 6",
    scope := fun _ => True,
    deontic := .duty fun _ c =>
      let xs := [c.founder, c.staff, c.parents, c.community]
      (∀ x ∈ xs, 1 ≤ x) ∧ ∀ x ∈ xs, ∀ y ∈ xs, x ≤ y + 1 }

/-- The witness: the board of a school the District founded. -/
def witness : Situation := { districtFounded := true }

theorem collide : Collide fiveMembers equalRepresentation witness := by
  refine ⟨⟨trivial, fun e he => by cases he⟩, ⟨trivial, fun e he => by cases he⟩, ?_⟩
  intro c ⟨h5, h1, h2, h3⟩
  have h5' : c.founder + c.staff + c.parents + c.community = 5 := h5
  omega

theorem unsettled :
    ¬ Settled fiveMembers equalRepresentation ∧ ¬ Settled equalRepresentation fiveMembers :=
  unsettled_within_act rfl rfl (fun _ => Iff.rfl)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- On the strict reading: the board of a District school must have five members (st. 4) chosen from
four groups in equal numbers (st. 5, 6); four equal counts never add up to five. -/
theorem conflict : GenuineConflict fiveMembers equalRepresentation :=
  ⟨witness, collide, unsettled⟩

/-- On the balanced reading the two are honoured together in every situation: two members from the
founder and one from each other group. -/
theorem balanced_compliable (s : Situation) : ¬ Collide fiveMembers balanced s := by
  intro ⟨_, _, h⟩
  apply h { founder := 2, staff := 1, parents := 1, community := 1 }
  refine ⟨rfl, ?_, ?_⟩
  · intro x hx
    simp at hx
    omega
  · intro x hx y hy
    simp at hx hy
    omega

end BihLaw.Findings.Bih0351CrossCheck
