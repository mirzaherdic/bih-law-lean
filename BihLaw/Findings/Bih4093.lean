import BihLaw.Findings.Bih4091

/-!
# BIH-4093: a person with a mental illness may not work in a preschool institution (Brčko Zakon o predškolskom vaspitanju i obrazovanju čl. 31 st. 3) vs no exclusion from work for disability or another personal circumstance (state Zakon o zabrani diskriminacije čl. 2, 6)

Formalized in MH-3554. The state side, its open terms, the situation and the answer on ZZD čl. 24 st. 1 are those of BIH-4091 (`BihLaw/Findings/Bih4091.lean`), whose controls hold for this ban too.

**Differences from BIH-4091.** The ban covers every post, not only teaching, and does not name a medical procedure.

**St. 4 and 6.** A commission that sees signs that a person's health is impaired 'u mjeri koja bitno smanjuje njegovu radnu sposobnost' sends the person to an extraordinary check, and after the finding the Department decides on the
further engagement 'u skladu sa zakonom'. St. 3 has no such condition and does not refer to them, so it is read as it stands: whoever has the illness may not work. This is an inference. If st. 3 reached only those whose ability to
work is substantially reduced, nothing would collide in the witness (`no_collision_if_only_reduced_capacity`); the words of st. 3 do not say so, and then it would add nothing to st. 4 to 6 for mental illness, a sign for either reading.
-/

namespace BihLaw.Findings.Bih4093

open BihLaw BihLaw.Findings.Bih4091

def source : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o predškolskom vaspitanju i obrazovanju u Brčko distriktu Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 13/07, 19/07, 39/08, 21/10, 48/16, 22/17, 24/20, 13/21, 13/22, 31/23, 31/25", article := "čl. 31 st. 3" }

/-- St. 3: 'U predškolskoj ustanovi ne može raditi lice koje boluje od zarazne, duševne ili socijalne bolesti'. Condition encoded: the mental illness, whatever the post. -/
def workBan : Norm Worker Bool := ban source fun s => s.mentalIllness = true

/-- The witness in words: the bookkeeper of a kindergarten has a mental illness that is treated and does not limit the work; it is found at the medical check. St. 3 forbids to keep the person at work for the illness alone. The state law forbids to exclude the
person on that ground, if a court counts the illness as a disability or another circumstance of čl. 2 and finds neither a justification nor a proportionate measure under čl. 5. `inTeaching` is true in the shared witness and plays
no part here (`conflict_outside_teaching`). -/
theorem conflict (hg : disability.Holds witness ∨ otherCircumstance.Holds witness) (h1 : ¬ justified.Holds witness) (h2 : ¬ proportionate.Holds witness) :
    GenuineConflict workBan equalTreatment :=
  genuine_of_ban _ _ rfl rfl hg h1 h2

/-- The same for a post outside teaching, where a justification by the work with children is weakest. -/
theorem conflict_outside_teaching (hg : disability.Holds { witness with inTeaching := false } ∨ otherCircumstance.Holds { witness with inTeaching := false })
    (h1 : ¬ justified.Holds { witness with inTeaching := false }) (h2 : ¬ proportionate.Holds { witness with inTeaching := false }) :
    GenuineConflict workBan equalTreatment := by
  refine ⟨{ witness with inTeaching := false }, ⟨Norm.applies_of_no_exceptions rfl rfl, ⟨⟨rfl, rfl, hg⟩, ?_⟩,
    fun _ hc => Bool.noConfusion (hc.1.symm.trans hc.2)⟩, unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  intro e he hh
  simp only [equalTreatment, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · exact h1 hh
  · exact h2 hh

/-- The reading not taken: st. 3 read with st. 4 and 6, only for those whose ability to work is substantially reduced. -/
def reducedCapacityOnly : Norm Worker Bool := ban source fun s => s.mentalIllness = true ∧ s.limitsWork = true

theorem no_collision_if_only_reduced_capacity (s : Worker) (h : s.limitsWork = false) : ¬ Collide reducedCapacityOnly equalTreatment s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.1.1.2)

end BihLaw.Findings.Bih4093
