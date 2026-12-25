import BihLaw.Defeasible

/-!
# BIH-2098: property of a minor who has acquired legal capacity (FBiH Porodični zakon) — rejected

Text: Porodični zakon Federacije Bosne i Hercegovine, Službene novine Federacije BiH 35/05 with 31/14 and the judgment U-22/16 (32/19)
applied in the corpus; the correction 41/05 was not read.

* čl. 264: "Imovinom maloljetnog djeteta do njegove punoljetnosti, u njegovom interesu, upravljaju roditelji maloljetnika, osim onom koju je
  maloljetnik stekao radom."
* čl. 139: "Dužnost i pravo roditelja je da, u skladu sa odredbama ovog Zakona, upravljaju imovinom djeteta do njegovog punoljetstva."
* čl. 156 st. 1: "Roditeljsko staranje prestaje kada dijete stekne poslovnu sposobnost ili kad bude usvojeno." St. 2 keeps the care of the
  parent whose spouse adopts the child.
* čl. 157 st. 1 and 3: capacity is acquired by majority, by marriage before it, or by a court's decision for a minor over 16 who became a parent.
* čl. 129 st. 1: "Roditeljsko staranje je skup odgovornosti, dužnosti i prava roditelja koje imaju za cilj zaštitu osobnih i imovinskih prava i
  interesa."

**Why there is no conflict.** Managing the child's property is one of the duties and rights that make up parental care: čl. 129 st. 1 defines the
care by the protection of property rights too, čl. 139 lists the management among the parents' duties and rights, čl. 142 st. 3 lets the court
give it to the other parent as a part of the care. Čl. 156 st. 1 says when that whole ends. It takes the cases it names out of čl. 264, and is
written below as its exception (`not_genuine`). Čl. 139 states the same duty with the same end, majority, and says itself that it holds 'u skladu
sa odredbama ovog Zakona': it yields to čl. 156 (`settled_139`).

**The weak point.** Čl. 264 does not refer to čl. 156 and names another end, majority, which čl. 157 keeps apart from capacity acquired by
marriage. Taken alone it would collide (`conflict_if_alone`). But taken alone it would also leave the management with the parents whose
child has been adopted by others (`alone_after_adoption`), which čl. 156 st. 1 ends by the same words. 'Do punoljetnosti' is the usual end of
the care, not a rule that the management outlives it.
-/

namespace BihLaw.Findings.Bih2098

open BihLaw

def pz (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Porodični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/05, 41/05 (ispravka), 31/14, 32/19 (presuda Ustavnog suda FBiH)", article }

/-- A child, its parents, and one thing the child owns. -/
structure Situation where
  /-- completed years of age -/
  godine : Nat
  /-- čl. 157 st. 1: "sklapanjem braka prije punoljetstva" -/
  uBrak : Bool
  /-- čl. 157 st. 3 and 4: a parent over 16 to whom the court gave capacity -/
  roditeljOdlukomSuda : Bool
  /-- čl. 156 st. 1 and 2: adopted, and not by the spouse of the parent in question -/
  usvojenOdDrugih : Bool
  /-- čl. 264: property "koju je maloljetnik stekao radom" -/
  stecenoRadom : Bool

inductive Upravlja where
  /-- the parents, by their right and duty as parents -/
  | roditelji
  /-- the child itself, or whoever takes the parents' place -/
  | drugi
  deriving DecidableEq

/-- čl. 157 st. 1, 2 and 3: majority at 18, marriage before it, or the court's decision for a parent over 16. -/
def poslovnoSposoban (s : Situation) : Prop :=
  18 ≤ s.godine ∨ s.uBrak = true ∨ (16 ≤ s.godine ∧ s.roditeljOdlukomSuda = true)

/-- čl. 156 st. 1 with st. 2: the parents' care has ended. -/
def staranjePrestalo (s : Situation) : Prop :=
  poslovnoSposoban s ∨ s.usvojenOdDrugih = true

/-- čl. 264 taken alone: a minor (under 18, čl. 157 st. 2), property not earned by work; the parents manage it. -/
def cl264Alone : Norm Situation Upravlja :=
  { source := pz "čl. 264"
    scope := fun s => s.godine < 18 ∧ s.stecenoRadom = false
    deontic := .duty fun _ u => u = .roditelji }

/-- čl. 264 with the end of parental care by čl. 156 st. 1 as its exception. -/
def cl264 : Norm Situation Upravlja :=
  { cl264Alone with exceptions := [{ source := pz "čl. 156 st. 1", holds := staranjePrestalo }] }

/-- čl. 139: the same duty for the child's property, 'u skladu sa odredbama ovog Zakona', so it yields to the law's other provisions. -/
def cl139 : Norm Situation Upravlja :=
  { source := pz "čl. 139"
    scope := fun s => s.godine < 18
    yields := fun src => src.act = "Porodični zakon Federacije Bosne i Hercegovine"
    deontic := .duty fun _ u => u = .roditelji }

/-- čl. 156 st. 1 with 129 st. 1 and 157: once the care has ended, the parents no longer manage the property as parents. -/
def cl156 : Norm Situation Upravlja :=
  { source := pz "čl. 156 st. 1"
    scope := staranjePrestalo
    deontic := .duty fun _ u => u ≠ .roditelji }

/-- Wherever parental care has ended, čl. 264 no longer governs. -/
theorem no_collision (s : Situation) : ¬ Collide cl264 cl156 s :=
  fun h => not_collide_of_defeated_left ⟨_, List.mem_singleton.2 rfl, h.2.1.1⟩ h

/-- **BIH-2098 is no genuine conflict.** -/
theorem not_genuine : ¬ GenuineConflict cl264 cl156 :=
  fun ⟨s, h⟩ => no_collision s h.1

/-- The exception does not empty čl. 264: a child of ten with inherited property. -/
theorem cl264_governs : cl264.applies ⟨10, false, false, false, false⟩ := by
  refine ⟨⟨by decide, rfl⟩, ?_⟩
  intro e he
  rw [List.mem_singleton.1 he]
  rintro ((h | h | h) | h)
  · exact absurd h (by decide)
  · exact Bool.noConfusion h
  · exact Bool.noConfusion h.2
  · exact Bool.noConfusion h

/-- Čl. 139 gives way by its own words. -/
theorem settled_139 : Settled cl156 cl139 := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis =>
    have h := hp.2.2.1 ⟨10, false, false, false, false⟩ (show 10 < 18 by decide)
    rcases h with (h | h | h) | h
    · exact absurd h (by decide)
    · exact Bool.noConfusion h
    · exact Bool.noConfusion h.2
    · exact Bool.noConfusion h
  | posterior => exact hp.2.2.1 rfl
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by decide)
    · exact Jurisdiction.noConfusion h
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

theorem not_genuine_139 : ¬ GenuineConflict cl139 cl156 :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inr settled_139) h

/-! ## What the rejection rests on -/

/-- A girl of 17, married, with an inherited flat. -/
def udata17 : Situation := ⟨17, true, false, false, false⟩

/-- Were čl. 264 read alone, with čl. 156 not reaching it, the two would collide and nothing would order them. -/
theorem conflict_if_alone : GenuineConflict cl264Alone cl156 :=
  ⟨udata17,
    ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, rfl⟩, Norm.applies_of_no_exceptions rfl (Or.inl (Or.inr (Or.inl rfl))),
      fun _ h => h.2 h.1⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨10, false, false, false, false⟩) ⟨by decide, rfl⟩ (by
        rintro ((h | h | h) | h)
        · exact absurd h (by decide)
        · exact Bool.noConfusion h
        · exact Bool.noConfusion h.2
        · exact Bool.noConfusion h))
      (not_moreSpecific_of (t := ⟨18, false, false, false, false⟩) (Or.inl (Or.inl (by decide)))
        (fun h => absurd h.1 (by decide)))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Read alone it would also keep the former parents managing the property of a child others have adopted. -/
theorem alone_after_adoption : Collide cl264Alone cl156 ⟨5, false, false, true, false⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, rfl⟩, Norm.applies_of_no_exceptions rfl (Or.inr rfl), fun _ h => h.2 h.1⟩

end BihLaw.Findings.Bih2098
