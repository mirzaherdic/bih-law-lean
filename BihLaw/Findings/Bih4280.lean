import BihLaw.Defeasible

/-!
# BIH-4280: board of a public secondary school in Kanton 10 (Zakon o srednjem školstvu čl. 60 st. 1, 4) and the four groups of Okvirni zakon čl. 51 st. 3

Rejected in MH-3703. Text: 12/04 with 12/08 applied (corpus `meta.json`).

Okvirni zakon o osnovnom i srednjem obrazovanju (18/03) čl. 51 st. 3: 'Članovi školskog odbora biraju se iz reda osoblja škole, osnivača škole, lokalne zajednice i roditelja, u skladu sa zakonom propisanom procedurom, a po principu ravnopravne
zastupljenosti predstavnika navedenih struktura.'

Zakon o srednjem školstvu (Kanton 10) čl. 60:
* st. 1: 'Školski odbor broji 5 članova'
* st. 2: 'Članovi Školskog odbora biraju se iz reda nastavnika i stručnih suradnika, osnivača i lokalne zajednice i roditelja, sukladno propisanoj proceduri, a po načelu ravnopravne zastupljenosti predstavnika navedenih struktura.'
* st. 4: 'Dva člana školskog odbora biraju se iz reda učitelja i stručnih suradnika, dva člana bira osnivač po proceduri koja je predviđena zakonskim propisima, jednog člana biraju roditelji iz reda roditelja učenika'
* st. 5: 'Član školskog odbora iz reda osnivača bira se temeljem javnog natječaja kojeg raspisuje osnivač.'

**The reading** (`Seats.chosenByFounder`): st. 4 says who chooses two of the members, not whom they represent. Of the staff and the parents it says both ('biraju se iz reda', 'biraju roditelji iz reda roditelja'); of the founder's two it says only
'bira osnivač'. St. 2 of the same article names the founder and the local community side by side and asks for the representatives of all four groups, so one of the two seats can, and by st. 2 must, go to the community. St. 5 has 'Član … iz reda
osnivača' in the singular. It is an inference, no express clause. In 12/04 it was the same: nine members, a third of them chosen by the founder, beside the same st. 2.

In BIH-0785 and BIH-0787 (Županija Zapadnohercegovačka) each seat is tied to the structure it represents ('jedan član – predstavnik osnivača'), and no paragraph names the local community; there the conflict stays.

'Ravnopravna zastupljenost' is read as MH-489 decided: every group represented, none more than one member ahead.

**Control.** If both members represent the founder (`Seats.representFounder`), no seat is left for the community and the conflict is genuine (`conflict_if_both_represent_founder`).

Institutions of vocational education are an exception of the framework norm (63/08 čl. 16 st. 2, a later special state rule: BIH-0353, BIH-0787); the rejection does not depend on it.
-/

namespace BihLaw.Findings.Bih4280

open BihLaw

/-- A secondary school of Kanton 10. -/
structure School where
  /-- a public school (the board of another is appointed by its founder, čl. 59) -/
  isPublic : Bool
  /-- an institution of vocational education and training (63/08) -/
  vocational : Bool
  deriving DecidableEq, Repr

/-- The seats of the board, by the structure each member represents. -/
structure Board where
  staff : Nat
  founder : Nat
  community : Nat
  parents : Nat
  /-- members who represent none of the four groups -/
  other : Nat
  deriving DecidableEq, Repr

/-- Two readings of 'dva člana bira osnivač'. -/
inductive Seats where
  /-- the founder chooses them; they may represent the founder or the community (the reading taken) -/
  | chosenByFounder
  /-- both represent the founder (control) -/
  | representFounder
  deriving DecidableEq, Repr

/-- Every group is represented, none more than one member ahead of another (MH-489). -/
def Balanced (b : Board) : Prop :=
  (1 ≤ b.staff ∧ 1 ≤ b.founder ∧ 1 ≤ b.community ∧ 1 ≤ b.parents) ∧
    ∀ x ∈ [b.staff, b.founder, b.community, b.parents], ∀ y ∈ [b.staff, b.founder, b.community, b.parents], x ≤ y + 1

instance (b : Board) : Decidable (Balanced b) := by unfold Balanced; infer_instance

def FounderSeats : Seats → Board → Prop
  | .chosenByFounder, b => b.founder + b.community + b.other = 2
  | .representFounder, b => b.founder = 2 ∧ b.community = 0 ∧ b.other = 0

/-- 63/08 čl. 16 st. 2: 'Članovi školskog odbora biraju se u skladu sa zakonom propisanim procedurama među uposlenima u školi, osnivačima škole, roditeljima, predstavnicima lokalne zajednice i tržišta rada.' -/
def vocationalBoards : Exception School :=
  { source := { jurisdiction := .state, rank := .law,
                act := "Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni i Hercegovini",
                gazette := "Službeni glasnik BiH 63/08", article := "čl. 16 st. 2" }
    holds := fun s => s.vocational = true }

/-- Framework čl. 51 st. 3 (quoted above). Conditions: every school (st. 1: 'Svaka škola ima školski odbor.'), vocational institutions excepted. Compliant: the four groups are represented in a balanced way. -/
def framework : Norm School Board :=
  { source := { jurisdiction := .state, rank := .law,
                act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini",
                gazette := "Službeni glasnik BiH 18/03", article := "čl. 51 st. 3" }
    scope := fun _ => True
    exceptions := [vocationalBoards]
    deontic := .duty fun _ b => Balanced b }

/-- Zakon o srednjem školstvu čl. 60 st. 1 and 4 (quoted above). Condition: a public school (čl. 59 has the board of another appointed by its founder). Compliant: two members from the staff, two the founder chooses, one parent, five in all. -/
def cantonal (r : Seats) : Norm School Board :=
  { source := { jurisdiction := .canton "10", rank := .law, act := "Zakon o srednjem školstvu",
                gazette := "Narodne novine Hercegbosanske županije 12/04, 12/08", article := "čl. 60 st. 1, 4" }
    scope := fun s => s.isPublic = true
    deontic := .duty fun _ b => b.staff = 2 ∧ FounderSeats r b ∧ b.parents = 1 }

/-- One member for the founder and one for the local community in the founder's two seats: five members. -/
def board : Board := { staff := 2, founder := 1, community := 1, parents := 1, other := 0 }

/-- The board meets the framework law, and so also the same principle in čl. 60 st. 2, and čl. 60 st. 1 and 4. -/
theorem board_honours_both :
    Balanced board ∧ (board.staff = 2 ∧ FounderSeats .chosenByFounder board ∧ board.parents = 1) ∧
      board.staff + board.founder + board.community + board.parents + board.other = 5 := by
  refine ⟨by decide, ⟨rfl, rfl, rfl⟩, rfl⟩

/-- **The rejection.** The two laws collide in no school. -/
theorem not_genuine : ¬ GenuineConflict framework (cantonal .chosenByFounder) :=
  fun ⟨_, h, _⟩ => h.2.2 board ⟨board_honours_both.1, board_honours_both.2.1⟩

/-! ## Control -/

/-- A public gymnasium. -/
def witness : School := { isPublic := true, vocational := false }

/-- If both of the founder's choices represent the founder, no board has a member for the community. -/
theorem conflict_if_both_represent_founder : GenuineConflict framework (cantonal .representFounder) :=
  ⟨witness,
    ⟨⟨trivial, fun e he => by
      cases List.mem_singleton.mp he
      exact Bool.noConfusion⟩, Norm.applies_of_no_exceptions rfl rfl,
      fun _ ⟨hf, hc⟩ => by
        have h1 := hf.1.2.2.1
        have h2 := hc.2.1.2.1
        omega⟩,
    unsettled_of_order_ne (by show Jurisdiction.state ≠ .canton "10"; decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih4280
