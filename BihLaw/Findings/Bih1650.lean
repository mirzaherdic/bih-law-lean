import BihLaw.Findings.Bih1649

/-!
# BIH-1650 (rejected): an existing public or business building in Kanton 10: barriers removed within two years of the law, by 17. 5. 2018 (K10 Zakon o građenju čl. 10 st. 3) and conditions met within two years of the decree, by 8. 3. 2019 (K10 Uredba 2/17 čl. 65 st. 1)

Examined in MH-1217. The decree's norm and `no_clash`: `Bih1649`.

* Zakon o građenju (Narodne novine Hercegbosanske županije 3/16; in force 17. 5. 2016) čl. 10 st. 3: 'U građevinama iz stavka 1. ovoga članka za koje je izdana
  građevinska dozvola, odnosno koje su izgrađene prije donošenja ovoga Zakona, arhitektonske barijere koje onemogućavaju pristup i
  kretanje osobama s poteškoćama u kretanju uklonit će se u roku od dvije godine od stupanja na snagu ovoga Zakona.' St. 4: 'Nalog za
  uklanjanje arhitektonskih barijera … daje mjerodavni organ.' St. 6: the Government prescribes 'Uvjete i način' of access.
* Uredba 2/17 čl. 65 st. 1: quoted in `Bih1649`.

**Why rejected: two outer limits.** Both articles command, and neither gives leave to wait. An owner who removed a barrier by 17. 5. 2018 has met the decree's
date too. The decree could not have put the law's date off: čl. 10 st. 6 leaves the Government the conditions and the manner, not the period.
The later period has work of its own (`own_work`): the law speaks of barriers that prevent access and movement, the decree of all its
conditions, such as raised signs on the buttons of a lift (čl. 12 st. 2 tač. 5), for which the law sets no date.

Čl. 60 of the decree fines only those who miss the decree's period. An act that is not fined under one provision is not thereby allowed by it.

`conflict_if_leave` records the reading not taken: were the decree's two years leave to keep a barrier, the by-law would allow what its law forbids.
-/

namespace BihLaw.Findings.Bih1650

open BihLaw Bih1649

/-- Two years from 17. 5. 2016. -/
def lawEnd : Date := ⟨2018, 5, 17⟩

/-- Zakon o građenju čl. 10 st. 3 (quoted above). Condition encoded: a barrier that prevents access and movement; the building, public or
business and built before the law, is part of the situation type. Compliant: removed by 17. 5. 2018. -/
def law : Norm Condition Date :=
  { source := { jurisdiction := .canton "10", rank := .law, act := "Zakon o građenju",
                gazette := "Narodne novine Hercegbosanske županije 3/16", article := "čl. 10 st. 3" }
    enacted := 20160517
    scope := fun c => c.barrier = true
    deontic := .duty fun _ d => d ≤ lawEnd }

/-- The rejection. -/
theorem not_genuine : ¬ GenuineConflict law cantonal :=
  Patterns.not_genuine_of_no_clash fun s => no_clash lawEnd cantonalEnd s

/-- Both govern the step at the only entrance. -/
theorem both_govern : law.applies step ∧ cantonal.applies step :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Bih1649.both_govern.1⟩

/-- Raised signs on the buttons of a lift. -/
def liftButtons : Condition := { federal := true, cantonal := true, barrier := false }

/-- The decree's period governs them and the law's does not. -/
theorem own_work : cantonal.applies liftButtons ∧ ¬ law.applies liftButtons :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, fun h => Bool.noConfusion h.1⟩

/-! ## The reading not taken -/

/-- On the reading of the decree's period as leave, a step removed on 1. 10. 2018 is in time under the decree and late under the law. -/
theorem conflict_if_leave : GenuineConflict asLeave law :=
  ⟨step, ⟨Norm.applies_of_no_exceptions rfl rfl, both_govern.1, ⟨2018, 10, 1⟩, by decide, by decide⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih1650
