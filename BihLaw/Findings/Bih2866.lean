import BihLaw.Defeasible

/-!
# BIH-2866: time limit for an appeal against a decision of the Veterinary Chamber: 15 days (FBiH Zakon o veterinarstvu čl. 117), or eight (state law čl. 89 st. 1)

Formalized in MH-2016 from Službene novine Federacije BiH 46/00 and Službeni glasnik BiH 34/02.

Modelling choices.
* **Whose conduct.** The body that decides on the appeal: it treats an appeal as in time or as late. The veterinarian can keep both limits by appealing within eight days (`no_collision_within_eight`); the body cannot, for an
  appeal of the ninth to the fifteenth day (`collide_iff`).
* **The same decisions.** Čl. 117 covers the acts under čl. 115 st. 1 tač. 8 (licences) and 14 (advertising and names); čl. 89 covers every decision of the chamber, and the state law lists licences first among the
  chamber's public powers (čl. 58 st. 3 tač. a). State čl. 58 st. 6 gives the appeal to the competent body of the entity and no time limit of its own.
* **'Od dana prijema rješenja' and 'od dana dostavljanja odluke'** are one day.
* **Priority**: two legal orders. State čl. 99 orders the entities to bring 46/00 into line within a year; it does not make 46/00 give way, and no such FBiH law was found.
-/

namespace BihLaw.Findings.Bih2866

open BihLaw

/-- What the chamber's act is about. -/
inductive Subject where
  /-- Licences: FBiH čl. 115 st. 1 tač. 8; state čl. 58 st. 3 tač. a. -/
  | licence
  /-- Advertising and names: FBiH čl. 115 st. 1 tač. 14. -/
  | advertising
  | other
  deriving DecidableEq, Repr

/-- An appeal against an act of the Veterinary Chamber of the Federation. -/
structure Appeal where
  subject : Subject
  /-- On which day after the decision was received the appeal was lodged. -/
  day : Nat
  deriving Repr

/-- How the body that decides treats the appeal. -/
inductive Treatment where
  | inTime
  | late
  deriving DecidableEq, Repr

/-- An appeal is in time exactly up to the last day of the limit. -/
def limit (n : Nat) (a : Appeal) : Treatment := if a.day ≤ n then .inTime else .late

/-- FBiH čl. 117: 'Protiv upravnih akata Veterinarske komore, koji se odnose na javna ovlašćenja iz člana 115. stav 1. tač. 8. i 14. ovog zakona, može se izjaviti žalba federalnom ministru u roku od 15 dana od dana
prijema rješenja.' -/
def fifteenDays : Norm Appeal Treatment :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o veterinarstvu"
                gazette := "Službene novine Federacije BiH 46/00", article := "čl. 117 st. 1" }
    enacted := 20001110
    scope := fun a => a.subject = .licence ∨ a.subject = .advertising
    deontic := .duty fun a t => t = limit 15 a }

/-- State čl. 89 st. 1: 'Protiv odluke službenog veterinara, veterinarskog inspektora i veterinarske komore dozvoljena je žalba nadležnom drugostepenom organu, u roku od osam dana od dana dostavljanja odluke.' -/
def eightDays : Norm Appeal Treatment :=
  { source := { jurisdiction := .state, rank := .law, act := "Zakon o veterinarstvu u Bosni i Hercegovini"
                gazette := "Službeni glasnik BiH 34/02", article := "čl. 89 st. 1" }
    enacted := 20021130
    scope := fun _ => True
    deontic := .duty fun a t => t = limit 8 a }

/-- The laws collide exactly for an appeal of the ninth to the fifteenth day against an act on licences or advertising. -/
theorem collide_iff (a : Appeal) :
    Collide fifteenDays eightDays a ↔ (a.subject = .licence ∨ a.subject = .advertising) ∧ 8 < a.day ∧ a.day ≤ 15 := by
  constructor
  · intro ⟨h, _, hc⟩
    refine ⟨h.1, ?_⟩
    have hne : limit 15 a ≠ limit 8 a := fun e => hc (limit 15 a) ⟨rfl, e⟩
    unfold limit at hne
    split at hne <;> split at hne
    · exact absurd rfl hne
    · omega
    · omega
    · exact absurd rfl hne
  · intro ⟨hs, h8, h15⟩
    refine ⟨Norm.applies_of_no_exceptions rfl hs, Norm.applies_of_no_exceptions rfl trivial, ?_⟩
    intro t ⟨(h₁ : t = limit 15 a), (h₂ : t = limit 8 a)⟩
    have e := h₁.symm.trans h₂
    unfold limit at e
    rw [if_pos h15, if_neg (by omega)] at e
    exact Treatment.noConfusion e

/-- A veterinarian's licence is taken away; the appeal is lodged on the tenth day. -/
def witness : Appeal := { subject := .licence, day := 10 }

/-- **BIH-2866.** Witness: the Chamber takes away a veterinarian's licence, and the veterinarian appeals on the tenth day after receiving the decision. It is an act under čl. 115 st. 1 tač. 8, so by the FBiH law the
appeal is in time; it is a decision of a veterinary chamber, so by the state law it is late. The body that decides cannot treat it as both. -/
theorem conflict : GenuineConflict fifteenDays eightDays :=
  ⟨witness, (collide_iff witness).mpr ⟨Or.inl rfl, by decide, by decide⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: an appeal within eight days is in time under both laws. -/
theorem no_collision_within_eight (a : Appeal) (h : a.day ≤ 8) : ¬ Collide fifteenDays eightDays a :=
  fun hc => absurd ((collide_iff a).mp hc).2.1 (by omega)

/-- Control: for other acts of the chamber čl. 117 sets no limit. -/
theorem no_collision_other_acts (a : Appeal) (h : a.subject = .other) : ¬ Collide fifteenDays eightDays a := by
  intro hc
  rcases hc.1.1 with h' | h' <;> rw [h] at h' <;> exact Subject.noConfusion h'

end BihLaw.Findings.Bih2866
