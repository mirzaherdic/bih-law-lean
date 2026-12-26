import BihLaw.Defeasible

/-!
# BIH-3361: lessor not liable for a defect the lessee knew of (ZOO čl. 574 st. 1) vs liable for all defects it denied (čl. 575): rejected

Formalized in MH-2370. Act: Zakon o obligacionim odnosima (Službeni list SFRJ 29/78 with later changes, taken over in the Federation; "ZOO"). The corpus has the
ekavian edition of a Serbian Government body, not a gazette page; the quotes are from it.

* Čl. 573: 'Zakupodavac odgovara zakupcu za sve nedostatke zakupljene stvari koji smetaju njenoj ugovorenoj ili redovnoj upotrebi …' (st. 1); 'Ne
  uzimaju se u obzir nedostaci koji su manjeg značaja.' (st. 2)
* Čl. 574 st. 1: 'Zakupodavac ne odgovara za nedostatke zakupljene stvari koji su u času zaključenja ugovora bili poznati zakupcu ili nisu mogli ostati
  nepoznati.' St. 2 ('Ali, …') brings the liability back for a defect the lessor hid.
* Čl. 575, under the heading 'Proširenje odgovornosti za materijalne nedostatke': 'Zakupodavac odgovara za sve nedostatke zakupljene stvari, ako je
  tvrdio da ona nema nikakvih nedostataka.'

**Čl. 575 is an exception to čl. 574 st. 1.** Its heading says what it does: it extends the liability the two articles before it draw. Liability can be
extended only to cases in which there is none, and these are the minor defects (čl. 573 st. 2) and the known or obvious ones (čl. 574 st. 1); its text
takes in 'sve'. If it gave way to čl. 574, it would add nothing for a defect that disturbs the use and is not minor (`nothing_added_if_575_gives_way`). This is an
inference from the heading, the order and the words, not a clause.

The reading not taken: the two articles stand side by side and their conditions cross (`conflict_literal`). For sale, čl. 480 st. 3 extends the liability
only to defects the buyer 'mogao lako opaziti'; the lease has 'sve' instead, so the narrower words of another contract do not cut it down.
-/

namespace BihLaw.Findings.Bih3361

open BihLaw

/-- A defect of a leased thing, of a lease not regulated by special provisions (čl. 568), without a clause on liability (čl. 576). -/
structure LeaseDefect where
  /-- It disturbs the agreed or regular use, or an agreed quality is missing (čl. 573 st. 1). -/
  disturbsUse : Bool
  /-- Of minor importance (čl. 573 st. 2). -/
  minor : Bool
  /-- Known to the lessee at the conclusion of the contract, or it could not have remained unknown (čl. 574 st. 1). -/
  knownOrObvious : Bool
  /-- The case of čl. 574 st. 2: unknown through gross negligence; the lessor knew and deliberately said nothing. -/
  hiddenByLessor : Bool
  /-- The lessor claimed that the thing has no defects (čl. 575). -/
  claimedNone : Bool
  deriving DecidableEq, Repr

inductive Outcome where
  | liable
  | free
  deriving DecidableEq, Repr

def zoo (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o obligacionim odnosima",
    gazette := "Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11", article }

/-- Čl. 574 st. 2. -/
def hidden : Exception LeaseDefect := { source := zoo "čl. 574 st. 2", holds := fun s => s.hiddenByLessor = true }

/-- Čl. 575, as the extension of the liability. -/
def extension : Exception LeaseDefect := { source := zoo "čl. 575", holds := fun s => s.claimedNone = true }

/-- Čl. 574 st. 1 read alone, with its st. 2. -/
def releasedLiteral : Norm LeaseDefect Outcome :=
  { source := zoo "čl. 574 st. 1"
    scope := fun s => s.knownOrObvious = true
    exceptions := [hidden]
    deontic := .duty fun _ o => o = .free }

/-- Čl. 574 st. 1 with its st. 2 and with čl. 575. -/
def released : Norm LeaseDefect Outcome := { releasedLiteral with exceptions := [hidden, extension] }

/-- Čl. 575 (quoted above). Condition: the lessor claimed that there are no defects. -/
def liableForAll : Norm LeaseDefect Outcome :=
  { source := zoo "čl. 575"
    scope := fun s => s.claimedNone = true
    deontic := .duty fun _ o => o = .liable }

/-- Čl. 573, cut back by čl. 574 st. 1 (with its st. 2) alone. -/
def general : Norm LeaseDefect Outcome :=
  { source := zoo "čl. 573"
    scope := fun s => s.disturbsUse = true ∧ s.minor = false
    exceptions := [{ source := zoo "čl. 574 st. 1", holds := releasedLiteral.applies }]
    deontic := .duty fun _ o => o = .liable }

/-- Where the lessor denied every defect, čl. 575 takes the case out of čl. 574 st. 1: nothing collides. -/
theorem not_genuine : ¬ GenuineConflict released liableForAll := by
  rintro ⟨s, hg⟩
  have hd : released.Defeated s := ⟨extension, List.Mem.tail _ (List.Mem.head _), hg.1.2.1.1⟩
  exact not_genuine_of_defeated (Or.inl hd) hg

/-- Why čl. 575 does not give way: if it did, then for every defect that disturbs the use and is not minor it would order only what čl. 573 orders. -/
theorem nothing_added_if_575_gives_way (s : LeaseDefect) (hu : s.disturbsUse = true) (hm : s.minor = false)
    (h : ¬ releasedLiteral.applies s) : general.applies s := by
  refine ⟨⟨hu, hm⟩, ?_⟩
  intro e he
  cases he with
  | head => exact h
  | tail _ h' => cases h'

/-- The reading not taken. A defect that disturbs the use and that the lessee knew, denied by the lessor: read side by side, the articles collide. -/
theorem conflict_literal : GenuineConflict releasedLiteral liableForAll := by
  refine ⟨⟨true, false, true, false, true⟩, ⟨⟨rfl, ?_⟩, Norm.applies_of_no_exceptions rfl rfl, ?_⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨true, false, true, false, false⟩) rfl (fun e => Bool.noConfusion e))
      (not_moreSpecific_of (t := ⟨true, false, false, false, true⟩) rfl (fun e => Bool.noConfusion e))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · simp [releasedLiteral, hidden]
  · intro o ⟨h₁, h₂⟩
    exact Outcome.noConfusion (h₁.symm.trans h₂)

end BihLaw.Findings.Bih3361
