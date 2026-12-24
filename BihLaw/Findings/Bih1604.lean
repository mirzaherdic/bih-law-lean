import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1604 (rejected): the building ban in the decision on implementing a regulation plan (decree čl. 66 st. 3) and the ban that applies only until the plan is adopted (law čl. 23 st. 4)

Formalized in MH-1170.

* Uredba o jedinstvenoj metodologiji za izradu planskih dokumenata čl. 66 st. 3: "Odluka o provođenju Regulacionog plana obavezno sadrži i
  odluku o zabrani gradnje na odnosnom području, ukoliko je to utvrđeno odlukom o pristupanju izradi Regulacionog plana."
* Zakon o prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i Hercegovine čl. 23 st. 4: "Donošenjem odluke o pristupanju
  izradi planskog dokumenta zakonodavna tijela iz stava 1. ovog člana, po potrebi, donose i odluku o zabrani građenja na prostoru ili dijelu
  prostora za koji se plan izrađuje. Odluka o zabrani građenja primjenjuje se do donošenja planskog dokumenta a najduže u trajanju od dvije
  godine."

**Not only the documentation.** Čl. 66 st. 3 says what the implementing decision contains, and that decision is a part of the plan's text (čl. 63).
The papers of the plan are listed apart, in čl. 68, which names the building ban again. So st. 3 is a rule on the content of the decision, and is
modelled as one.

**Why both can be honoured.** The decree says that the decision contains the ban the starting decision set; it says nothing of how long the ban
applies. The law says how long it applies and nothing of where it is reproduced. An implementing decision that contains the ban, whose application
ended with the adoption of the plan (or after two years), follows both. The decree itself has plans made 'u skladu sa Zakonom' (čl. 8 st. 3, applied
to regulation plans by čl. 62 st. 1).

* Conduct: whether the implementing decision contains the ban, and until when the ban is applied, in months from its adoption.
* **The reading not taken**: 'sadrži' as making the ban apply after the plan is adopted. Then the decree collides with its law
  (`conflict_if_ban_continues`). The words do not say it. What is left is a rule of little use, since the ban it has included has ended by the
  time the decision applies; that is no conflict.
-/

namespace BihLaw.Findings.Bih1604

open BihLaw

/-- An adopted planning document. -/
structure Plan where
  /-- it is a regulation plan (decree čl. 66) -/
  regulationPlan : Bool
  /-- a building ban was adopted with the decision to start the plan -/
  banSetAtStart : Bool
  /-- months from the adoption of the ban to the adoption of the plan -/
  adoptedAfter : Nat

structure Conduct where
  /-- the implementing decision contains the decision on the building ban -/
  containsBan : Bool
  /-- the ban is applied until this many months after its adoption -/
  appliedUntil : Nat

/-- Decree čl. 66 st. 3 (quoted above). Conditions: a regulation plan whose starting decision set a ban. Compliant: the implementing decision
contains it. -/
def decree : Norm Plan Conduct :=
  { source :=
      { jurisdiction := .fbih, rank := .bylaw, act := "Uredba o jedinstvenoj metodologiji za izradu planskih dokumenata",
        gazette := "Službene novine Federacije BiH 63/04, 50/07, 84/10", article := "čl. 66 st. 3" },
    scope := fun p => p.regulationPlan = true ∧ p.banSetAtStart = true,
    deontic := .duty fun _ c => c.containsBan = true }

/-- Law čl. 23 st. 4 (quoted above). Condition: a ban was adopted with the starting decision, for any planning document. Compliant: it is applied
until the plan is adopted, at most two years. -/
def law : Norm Plan Conduct :=
  { source :=
      { jurisdiction := .fbih, rank := .law,
        act := "Zakon o prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 2/06, 72/07, 32/08, 4/10, 13/10, 45/10, 85/21, 92/21, 72/24", article := "čl. 23 st. 4" },
    scope := fun p => p.banSetAtStart = true,
    deontic := .duty fun p c => c.appliedUntil = min p.adoptedAfter 24 }

/-- The two provisions collide in no case: the decision contains the ban, which has stopped applying as the law says. -/
theorem not_genuine : ¬ GenuineConflict decree law :=
  fun ⟨p, ⟨_, _, h⟩, _⟩ => h ⟨true, min p.adoptedAfter 24⟩ ⟨rfl, rfl⟩

/-- The reading not taken: the ban in the implementing decision applies after the plan is adopted. -/
def decreeContinues : Norm Plan Conduct :=
  { decree with deontic := .duty fun p c => c.containsBan = true ∧ p.adoptedAfter < c.appliedUntil }

/-- On that reading the decree would collide with its law. -/
theorem conflict_if_ban_continues : GenuineConflict decreeContinues law := by
  refine ⟨⟨true, true, 12⟩, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl, ?_⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c ⟨⟨_, h1⟩, h2⟩
  have h1' : 12 < c.appliedUntil := h1
  have h2' : c.appliedUntil = min 12 24 := h2
  omega

end BihLaw.Findings.Bih1604
