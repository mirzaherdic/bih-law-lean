import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0787: board of a public secondary school without a local-community member (Zapadnohercegovački kanton Zakon o odgoju i obrazovanju u srednjoj školi čl. 102 st. 1, 3) vs four groups 'po principu ravnopravne zastupljenosti' (Okvirni zakon o osnovnom i srednjem obrazovanju čl. 51 st. 3)

Formalized in MH-799.

Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 18/03), čl. 51 st. 1:
'Svaka škola ima školski odbor.' st. 3: 'Članovi školskog odbora biraju se iz reda osoblja škole, osnivača škole,
lokalne zajednice i roditelja, u skladu sa zakonom propisanom procedurom, a po principu ravnopravne zastupljenosti
predstavnika navedenih struktura.' čl. 1 st. 16 and čl. 59 st. 3 bind the cantons.

Zakon o odgoju i obrazovanju u srednjoj školi (Narodne novine Županije Zapadnohercegovačke 20/17, 11/24), čl. 102
st. 1: 'Školski odbor srednje škole ima pet članova.' st. 3: 'Sastav školskog odbora je: a) jedan član – predstavnik
Vlade b) jedan član – predstavnik osnivača c) dva člana – predstavnici nastavničkog vijeća d) jedan član – predstavnik
roditelja učenika škole.' st. 8 has another composition for private schools. 11/24 changed st. 2, 4 and 10 only.

Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni i Hercegovini (Službeni glasnik BiH 63/08), čl. 16 st. 2:
'Članovi školskog odbora biraju se u skladu sa zakonom propisanim procedurama među uposlenima u školi, osnivačima
škole, roditeljima, predstavnicima lokalne zajednice i tržišta rada.' For vocational institutions this later and special
state law displaces čl. 51 st. 3 (BIH-0353, rejected on that ground), so vocational schools are an `Exception` of the
framework norm here and the witness is a gymnasium.

Modelling choices.
* Situation: a secondary school of the canton not founded by a municipal or city council (where one founded it, the
  founder's member may be taken to stand for the local community; the restriction is in the situation type, so it
  touches both norms alike).
* Conduct: the board's composition, the number of seats held for each structure. `other` counts any further member, so
  that the absence of a local-community member is derived from st. 1 (five members) and st. 3 (the five seats), not
  assumed.
* The members of the teachers' council are counted as 'osoblje škole'. The Government's member belongs to none of the
  four groups; counted as a second founder's member it would change nothing, as the local community still has none.
* `Reading`: the words 'ravnopravna zastupljenost' on three readings: equal numbers, the balanced one MH-489 decided
  (BIH-0259), and the weakest, that every group is represented. The conflict is proved on each.
* The procedure of the competition and the national composition (čl. 102 st. 2, 4, 13; framework čl. 51 st. 4) are not
  part of the claim.
* The canton's vocational law (2/25) has no rule on the composition of boards.
* Whether the State may bind the cantons in education is not decided; no clause of either act orders the norms.
-/

namespace BihLaw.Findings.Bih0787

/-- A secondary school of Županija Zapadnohercegovačka whose founder is not a municipal or city council. -/
structure School where
  /-- A public school; the board of a private one is composed under čl. 102 st. 8. -/
  isPublic : Bool
  /-- An institution of vocational education and training (63/08 čl. 2 tač. b). -/
  vocational : Bool
  deriving Repr

/-- The seats of the board, by the structure each member represents. -/
structure Board where
  government : Nat
  founder : Nat
  staff : Nat
  parents : Nat
  community : Nat
  other : Nat
  deriving Repr

def Board.size (b : Board) : Nat :=
  b.government + b.founder + b.staff + b.parents + b.community + b.other

/-- Readings of 'po principu ravnopravne zastupljenosti predstavnika navedenih struktura'. -/
inductive Reading where
  /-- The same number of members from each group. -/
  | equalNumbers
  /-- Every group represented, none more than one member ahead of another (MH-489). -/
  | balanced
  /-- Every group represented, in whatever numbers. -/
  | everyGroup
  deriving Repr, DecidableEq

def everyGroupRepresented (b : Board) : Prop :=
  1 ≤ b.staff ∧ 1 ≤ b.founder ∧ 1 ≤ b.community ∧ 1 ≤ b.parents

/-- What čl. 51 st. 3 asks of a composition, on each reading. -/
def Reading.satisfied : Reading → Board → Prop
  | .equalNumbers, b => everyGroupRepresented b ∧
      b.staff = b.founder ∧ b.founder = b.community ∧ b.community = b.parents
  | .balanced, b => everyGroupRepresented b ∧
      ∀ x ∈ [b.staff, b.founder, b.community, b.parents],
        ∀ y ∈ [b.staff, b.founder, b.community, b.parents], x ≤ y + 1
  | .everyGroup, b => everyGroupRepresented b

theorem Reading.represented {r : Reading} {b : Board} (h : r.satisfied b) : everyGroupRepresented b := by
  cases r with
  | equalNumbers => exact h.1
  | balanced => exact h.1
  | everyGroup => exact h

def zzhSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o odgoju i obrazovanju u srednjoj školi",
    gazette := "Narodne novine Županije Zapadnohercegovačke 20/17, 11/24",
    article := article }

/-- 63/08 čl. 16 st. 2: the boards of vocational institutions are chosen 'među uposlenima u školi, osnivačima škole,
roditeljima, predstavnicima lokalne zajednice i tržišta rada', a later special rule of the state legal order. -/
def vocationalBoards : Exception School :=
  { source :=
      { jurisdiction := .state, rank := .law,
        act := "Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni i Hercegovini",
        gazette := "Službeni glasnik BiH 63/08", article := "čl. 16 st. 2" }
    holds := fun s => s.vocational = true }

/-- Framework čl. 51 st. 3: 'Članovi školskog odbora biraju se iz reda osoblja škole, osnivača škole, lokalne
zajednice i roditelja, … po principu ravnopravne zastupljenosti predstavnika navedenih struktura.'

Conditions encoded: every school (st. 1 'Svaka škola ima školski odbor'), vocational institutions excepted.
Compliant: the composition meets the principle on reading `r`. -/
def framework (r : Reading) : Norm School Board :=
  { source :=
      { jurisdiction := .state, rank := .law,
        act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini",
        gazette := "Službeni glasnik BiH 18/03", article := "čl. 51 st. 3" }
    scope := fun _ => True
    exceptions := [vocationalBoards]
    deontic := .duty fun _ b => r.satisfied b }

/-- ŽZH čl. 102 st. 1 and 3: five members, one for the Government, one for the founder, two for the teachers' council
and one for the parents.

Conditions encoded: a public school (st. 8 composes the board of a private one). Compliant: those seats, in a board of
five. -/
def cantonalBoard : Norm School Board :=
  { source := zzhSource "čl. 102 st. 1 i 3"
    scope := fun s => s.isPublic = true
    deontic := .duty fun _ b =>
      b.size = 5 ∧ b.government = 1 ∧ b.founder = 1 ∧ b.staff = 2 ∧ b.parents = 1 }

/-- Every board čl. 102 st. 1 and 3 allow is without a local-community member. -/
theorem no_community_seat {s : School} {b : Board} {f : School → Board → Prop}
    (hf : cantonalBoard.deontic = .duty f) (h : f s b) : b.community = 0 := by
  cases hf
  obtain ⟨h1, h2, h3, h4, h5⟩ := h
  simp only [Board.size] at h1
  omega

/-- Witness: a public gymnasium founded by the Skupština Županije (čl. 16 st. 1 tač. a, čl. 21 st. 1). -/
def witness : School := { isPublic := true, vocational := false }

theorem framework_applies (r : Reading) : (framework r).applies witness := by
  refine ⟨trivial, ?_⟩
  intro e he
  simp only [framework, List.mem_singleton] at he
  subst he
  exact Bool.noConfusion

/-- The board of a public gymnasium founded by the cantonal Assembly falls under both articles: it is a school
(framework čl. 51 st. 1), not a vocational one, and a public secondary school of the canton (čl. 102). The cantonal law
gives its five seats to the Government, the founder, the teachers' council (two) and the parents; the framework law
requires the local community to be represented too. No composition honours both, on any of the three readings of
'ravnopravna zastupljenost'. Different legal orders and no deferring clause: genuine. -/
theorem conflict (r : Reading) : GenuineConflict (framework r) cantonalBoard := by
  refine ⟨witness, ⟨framework_applies r, Norm.applies_of_no_exceptions rfl rfl, ?_⟩,
    unsettled_of_order_ne (by show Jurisdiction.state ≠ .canton "Zapadnohercegovački"; decide)
      (fun h => h) (fun h => h)⟩
  intro b ⟨hf, hc⟩
  have h0 : b.community = 0 := no_community_seat (s := witness) rfl hc
  have h1 := (Reading.represented hf).2.2.1
  omega

/-- Control: in a vocational school čl. 51 st. 3 does not govern, so nothing collides. -/
theorem no_collision_vocational (r : Reading) (s : School) (h : s.vocational = true) :
    ¬ Collide (framework r) cantonalBoard s :=
  not_collide_of_defeated_left ⟨vocationalBoards, List.mem_singleton.mpr rfl, h⟩

/-- Control: čl. 102 st. 8 (private schools: two members the teachers' council elects, one the parents elect, two the
founder appoints freely) leaves room for a board that meets the framework law, the founder appointing one member for
the local community. -/
theorem private_board_possible :
    ∃ b : Board, b.size = 5 ∧ b.staff = 2 ∧ b.parents = 1 ∧ b.founder + b.community = 2 ∧
      Reading.balanced.satisfied b := by
  refine ⟨⟨0, 1, 2, 1, 1, 0⟩, rfl, rfl, rfl, rfl, ?_⟩
  show (1 ≤ 2 ∧ 1 ≤ 1 ∧ 1 ≤ 1 ∧ 1 ≤ 1) ∧ ∀ x ∈ [2, 1, 1, 1], ∀ y ∈ [2, 1, 1, 1], x ≤ y + 1
  decide

end BihLaw.Findings.Bih0787
