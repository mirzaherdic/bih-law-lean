import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0989, cross-check (MH-1206)

Second formalization, written without reading `BihLaw.Findings.Bih0989` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1206 and the text in `corpus/` of the Zakon o naučnoistraživačkoj
djelatnosti of Zeničko-dobojski kanton (11/17, 16/22).

**One board.** Čl. 27 st. (1) and st. (2) open with the same words, "Upravni odbor naučnoistraživačkog instituta kao
javne ustanove", and each says who makes it up ("čine ga"). Čl. 26: the board is the managing organ of an institute that
is an institution (ustanova). An institute that is a unit of a higher education institution has its organs under the
higher education law (čl. 25 st. (4)); the board of a private institution is left to its statute (čl. 27 st. (3)).

**When they collide.** Whether a person is of the founder's ranks and whether the person represents staff are facts about
the person, so they are part of the situation. Where three persons are both, one board could meet both paragraphs
(`compatible_if_founders_represent_staff`). In an institute founded by the canton's Assembly alone (čl. 19 st. (3)) whose
founder's ranks hold no staff representative, none can. The words 'akademsko i neakademsko osoblje' are not defined in the
act; the witness needs no choice between staff of the institute and staff in general, as those of the founder's ranks
represent neither.

**Other provisions read.** Čl. 22 st. (3) tač. d) has the founding commission hold the competition for the first board; it
says nothing of the composition. The FBiH law on appointments (12/03, 34/03, 65/13), to which st. (2) refers, regulates the
open procedure of choosing the founder's three (čl. 1, 8, 12), not whom they represent; its čl. 9 st. 3 leaves special
procedures to the act on the body. Čl. 18 st. (2) applies the general rules on institutions only where this law has none.
-/

namespace BihLaw.Findings.Bih0989CrossCheck

open BihLaw

/-- How an institute exists: čl. 18 st. (1) tač. a), b), čl. 19 st. (3), čl. 25 st. (4), čl. 27 st. (3). -/
inductive Form where
  | publicInstitution
  | privateInstitution
  | unitOfHigherEducationInstitution
  deriving DecidableEq, Repr

/-- The staff čl. 27 st. (1) names. -/
inductive Staff where
  | academic
  | nonAcademic
  deriving DecidableEq, Repr

/-- The composition of a research institute's governing board; persons are numbered. -/
structure Situation where
  form : Form
  /-- the procedure is one begun under the earlier law (čl. 43 st. (3)) -/
  begunUnderEarlierLaw : Bool
  /-- the person is of the founder's ranks ('iz reda osnivača') -/
  ofFounder : Nat → Bool
  /-- the person is a researcher employed in the institute ('iz reda istraživača zaposlenih u institutu') -/
  employedResearcher : Nat → Bool
  /-- the staff the person represents, if any -/
  represents : Nat → Option Staff

/-- The board as appointed. -/
structure Board where
  members : List Nat
  appointedByGovernment : Bool
  proposedByScientificCouncil : Nat → Bool

def src (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law
    act := "Zakon o naučnoistraživačkoj djelatnosti"
    gazette := "Službene novine Zeničko-dobojskog kantona 11/17, 16/22", article }

/-- Čl. 43 st. (3): "Postupci osnivanja kao i druge statusne promjene započete prema odredbama propisa koji su važili prije
stupanja na snagu ovog zakona završit će se prema tim propisima." -/
def earlierProcedure : Exception Situation :=
  { source := src "čl. 43 st. (3)", holds := fun s => s.begunUnderEarlierLaw = true }

/-- Čl. 27 st. (1): "Upravni odbor naučnoistraživačkog instituta kao javne ustanove ima pet članova i čine ga predstavnici
akademskog i neakademskog osoblja." Five different persons, each representing staff, both groups present. -/
def staffBoard : Norm Situation Board :=
  { source := src "čl. 27 st. (1)"
    enacted := 20171007
    scope := fun s => s.form = .publicInstitution
    exceptions := [earlierProcedure]
    deontic := .duty fun s b =>
      b.members.Nodup ∧ b.members.length = 5 ∧
      (∀ p ∈ b.members, s.represents p ≠ none) ∧
      (∃ p ∈ b.members, s.represents p = some .academic) ∧
      (∃ p ∈ b.members, s.represents p = some .nonAcademic) }

/-- Čl. 27 st. (2): "Upravni odbor naučnoistraživačkog instituta kao javne ustanove imenuje Vlada Kantona a čine ga tri člana
iz reda osnivača koji se biraju u skladu sa Zakonom o ministarskim, vladinim i drugim imenovanjima Federacije Bosne i
Hercegovine (…) i dva člana, koje predlaže naučno vijeće, iz reda istraživača zaposlenih u institutu." -/
def founderBoard : Norm Situation Board :=
  { source := src "čl. 27 st. (2)"
    enacted := 20171007
    scope := fun s => s.form = .publicInstitution
    exceptions := [earlierProcedure]
    deontic := .duty fun s b =>
      b.appointedByGovernment = true ∧ b.members.Nodup ∧
      ∃ f r : List Nat, b.members.Perm (f ++ r) ∧ f.length = 3 ∧ r.length = 2 ∧
        (∀ p ∈ f, s.ofFounder p = true) ∧
        (∀ p ∈ r, s.employedResearcher p = true ∧ b.proposedByScientificCouncil p = true) }

/-- A public institute the Assembly founded alone, under this law. Persons 0 to 9 are of the founder's ranks and represent no
staff; 10 to 19 are its researchers and represent the academic staff; the others represent the non-academic staff. -/
def witness : Situation :=
  { form := .publicInstitution
    begunUnderEarlierLaw := false
    ofFounder := fun p => decide (p < 10)
    employedResearcher := fun p => decide (10 ≤ p ∧ p < 20)
    represents := fun p =>
      if p < 10 then none else if p < 20 then some .academic else some .nonAcademic }

/-- No board meets both paragraphs wherever nobody of the founder's ranks represents staff. Only 'every member represents
staff' is used of st. (1), not that both groups must be present. -/
theorem no_board (s : Situation) (h : ∀ p, s.ofFounder p = true → s.represents p = none) :
    Deontic.Clash staffBoard.deontic founderBoard.deontic s := by
  intro b ⟨⟨_, _, hall, _, _⟩, _, _, f, r, hperm, hf, _, hfounder, _⟩
  cases f with
  | nil => cases hf
  | cons p t =>
    have hp : p ∈ b.members := hperm.mem_iff.2 (by simp)
    exact hall p hp (h p (hfounder p (by simp)))

/-- Each paragraph alone can be met in the witness: the collision is between them, not in one of them. -/
theorem each_can_be_met :
    (∃ b : Board, match staffBoard.deontic with
      | .duty ok => ok witness b
      | .permission _ => False) ∧
    (∃ b : Board, match founderBoard.deontic with
      | .duty ok => ok witness b
      | .permission _ => False) := by
  constructor
  · exact ⟨⟨[10, 11, 12, 20, 21], true, fun _ => true⟩,
      by decide, rfl, by decide, ⟨10, by decide, by decide⟩, ⟨20, by decide, by decide⟩⟩
  · exact ⟨⟨[0, 1, 2, 10, 11], true, fun _ => true⟩,
      rfl, by decide, [0, 1, 2], [10, 11], List.Perm.refl _, rfl, rfl, by decide, by decide⟩

/-- Control: where those of the founder's ranks represent staff themselves, one board can meet both paragraphs. -/
theorem compatible_if_founders_represent_staff :
    ¬ Deontic.Clash staffBoard.deontic founderBoard.deontic
      { witness with represents := fun p => if p < 10 then some .nonAcademic else some .academic } := by
  intro h
  exact h ⟨[0, 1, 2, 10, 11], true, fun _ => true⟩
    ⟨⟨by decide, rfl, by decide, ⟨10, by decide, by decide⟩, ⟨0, by decide, by decide⟩⟩,
      rfl, by decide, [0, 1, 2], [10, 11], List.Perm.refl _, rfl, rfl, by decide, by decide⟩

/-- The witness: the Government of the canton appoints the board of a public research institute founded by the canton's
Assembly, and none of those of the founder's ranks represents staff. St. (1) and st. (2) both govern that board, as a public
institution's. St. (2) puts three members of the founder's ranks on it; st. (1) lets only representatives of staff sit.
Both stand in one article with the same conditions, and neither gives way to the other. -/
theorem conflict : GenuineConflict staffBoard founderBoard := by
  refine ⟨witness, ⟨⟨rfl, ?_⟩, ⟨rfl, ?_⟩, no_board witness ?_⟩, ?_⟩
  · intro e he
    simp only [staffBoard, List.mem_singleton] at he
    subst he
    simp [earlierProcedure, witness]
  · intro e he
    simp only [founderBoard, List.mem_singleton] at he
    subst he
    simp [earlierProcedure, witness]
  · intro p hp
    simp only [witness, decide_eq_true_eq] at hp ⊢
    simp [hp]
  · exact unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h)
      (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih0989CrossCheck
