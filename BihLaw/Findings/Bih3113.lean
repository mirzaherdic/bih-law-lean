import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3113: a child adopted by a citizen of Republika Srpska: a ruling of the ministry on acquisition (Zakon o državljanstvu RS čl. 31 st. 1) vs entry in the register without a separate decision (čl. 36 st. 2)

Formalized in MH-2162; rejected. Zakon o državljanstvu Republike Srpske (59/14).

* Čl. 31 st. 1: 'Rješenje o sticanju i prestanku državljanstva Republike Srpske donosi Ministarstvo uprave i lokalne samouprave, s tim što se o sticanju
  državljanstva porijeklom i rođenjem na teritoriji Republike Srpske ne donosi posebno rješenje.'
* Čl. 36 st. 2: 'Državljanstvo se upisuje u matičnu knjigu bez posebne odluke kada se utvrdi da lice ispunjava uslove za sticanje državljanstva prema
  čl. 6, 7, 8, 9. i 10. ovog zakona, kao i na osnovu odredbe člana 32. stav 5. ovog zakona.' Čl. 10 is full adoption.

**They collide**: read alone, čl. 31 asks for a ruling on adoption, which it does not exempt, and čl. 36 for none (`collide`).

**Čl. 36 is the special rule** (`settled`). Čl. 31 speaks of acquisition in general and does not mention adoption; čl. 36 names it by its article. Its
grounds are different facts, compared one by one (docs/method/conflicts.md, "Two fine ranges for one act"), and adoption is one of the many
acquisitions of čl. 31. If čl. 31 prevailed, the reference to čl. 10 in čl. 36 would never apply; if čl. 36 prevails, čl. 31 keeps every other case. The
same sentence takes in čl. 32 st. 5, where the ministry's silence replaces its ruling, against the same čl. 31. Čl. 33 st. 1 leaves čl. 10 out of the
decisions sent to the Ministry of Civil Affairs, and the state law has adoption entered without a separate decision too (22/16, čl. 39 st. 2 with čl. 8).

**The other ways of comparing.** With the whole list of čl. 36 and the proviso of čl. 31 written as an exception, čl. 36 is narrower again
(`settled_whole_list`). Only the whole list against čl. 31 without its two exempted grounds crosses (`conflict_if_whole_list`): that compares
descent and birth, on which the articles agree, to decide on adoption.

Modelling choices.
* A situation is an acquisition whose conditions are met, given by its ground. Conduct: whether a separate ruling is made.
-/

namespace BihLaw.Findings.Bih3113

open BihLaw

/-- The ground on which someone acquires citizenship of Republika Srpska. -/
inductive Ground where
  /-- čl. 6 to 8 -/
  | descent
  /-- čl. 9 -/
  | birthInTerritory
  /-- čl. 10 -/
  | adoption
  /-- čl. 11 to 17, 28 -/
  | naturalisation
  /-- čl. 29, 30, by a ruling -/
  | changeOfEntity
  /-- čl. 32 st. 5: change of entity from Brčko on which the ministry was silent for 60 days -/
  | silence
  /-- čl. 5 tač. đ -/
  | agreement
  deriving DecidableEq, Repr

def law (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o državljanstvu Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 59/14", article }

/-- The grounds the proviso of čl. 31 st. 1 frees from a ruling. -/
def Freed (g : Ground) : Prop := g = .descent ∨ g = .birthInTerritory

/-- Čl. 31 st. 1 (quoted above). Condition encoded: an acquisition other than by descent or birth. Compliant: a ruling is made. -/
def ruling : Norm Ground Bool :=
  { source := law "čl. 31 st. 1"
    scope := fun g => ¬ Freed g
    deontic := .duty fun _ made => made = true }

/-- Čl. 36 st. 2 (quoted above) for the grounds in `covered`. Compliant: no separate ruling. -/
def entry (covered : Ground → Prop) : Norm Ground Bool :=
  { source := law "čl. 36 st. 2"
    scope := covered
    deontic := .duty fun _ made => made = false }

/-- Čl. 36 st. 2 for adoption (čl. 10). -/
def adoptionEntry : Norm Ground Bool := entry fun g => g = .adoption

/-- The whole list of čl. 36 st. 2: čl. 6 to 10 and čl. 32 st. 5. -/
def Listed (g : Ground) : Prop := g = .descent ∨ g = .birthInTerritory ∨ g = .adoption ∨ g = .silence

theorem collide {covered : Ground → Prop} (h : covered .adoption) : Collide ruling (entry covered) .adoption :=
  ⟨Norm.applies_of_no_exceptions rfl (by intro h; cases h <;> contradiction), Norm.applies_of_no_exceptions rfl h,
    fun _ ⟨h₁, h₂⟩ => Bool.noConfusion (h₁.symm.trans h₂)⟩

/-- Adoption is a special case of the acquisitions of čl. 31, and čl. 36, which names it, prevails. -/
theorem settled : Settled adoptionEntry ruling :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun g h => by cases h; intro h; cases h <;> contradiction,
      .naturalisation, (by intro h; cases h <;> contradiction), fun h => Ground.noConfusion h⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine : ¬ GenuineConflict ruling adoptionEntry :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inr settled) h

/-- Čl. 31 st. 1 with its proviso as an exception: every acquisition, but for descent and birth. -/
def rulingWithException : Norm Ground Bool :=
  { source := law "čl. 31 st. 1"
    scope := fun _ => True
    exceptions := [{ source := law "čl. 31 st. 1", holds := Freed }]
    deontic := .duty fun _ made => made = true }

/-- So written, čl. 36 with its whole list is the narrower rule too. -/
theorem settled_whole_list : Settled (entry Listed) rulingWithException :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, .naturalisation, trivial, by intro h; rcases h with h | h | h | h <;> cases h⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The comparison not taken: the whole list against čl. 31 without the exempted grounds. The conditions cross. -/
theorem conflict_if_whole_list : GenuineConflict ruling (entry Listed) :=
  ⟨.adoption, collide (Or.inr (Or.inr (Or.inl rfl))),
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := .naturalisation) (by intro h; cases h <;> contradiction)
        (by intro h; rcases h with h | h | h | h <;> cases h))
      (not_moreSpecific_of (t := .descent) (Or.inl rfl) (fun h => h (Or.inl rfl)))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih3113
