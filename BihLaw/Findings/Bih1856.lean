import BihLaw.Findings.Bih1854

/-!
# BIH-1856 (rejected): administrative dispute against decisions of the Government on founding an institution, Unsko-sanski kanton

The cantonal provisions below open an administrative dispute against the decision; the federal Zakon o upravnim sporovima (ZUS; 9/05) čl. 8 allows one only
against an act of an 'organ' of čl. 4 in an administrative matter. BIH-1854 decides that čl. 4 is read by function, so a government that rules in an
administrative matter is such an 'organ'; ZUP čl. 222 st. 5 and 6 opens the same dispute for the first-instance rulings of cantonal governments.

The decision is made in an administrative matter: on the request of one founder, by applying the conditions the law sets, it decides whether that founder may
go on to found the institution. This is a premise of `not_genuine`; `genuine_if_not_administrative` shows what follows without it.
-/

namespace BihLaw.Findings.Bih1856

open BihLaw BihLaw.Findings.Bih1854

/-- Zakon o osnovnom odgoju i obrazovanju, čl. 44 st. 8: 'Protiv odluke Vlade iz stava (7) ovog člana nije dopuštena žalba, ali se može pokrenuti upravni spor …' -/
def primarySchools : Norm Act Conduct :=
  cantonalLaw
    { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o osnovnom odgoju i obrazovanju"
      gazette := "Službeni glasnik Unsko-sanskog kantona 19/23, 20/24, 5/26", article := "čl. 44 st. 8" }
    (fun m => m = .cantonalGovernment)

/-- Zakon o srednjem obrazovanju, čl. 27 st. 8: 'Protiv odluka Vlade iz stava (6) i (7) ovog člana nije dopuštena žalba, ali se može pokrenuti upravni spor …' -/
def secondarySchools : Norm Act Conduct :=
  cantonalLaw
    { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o srednjem obrazovanju"
      gazette := "Službeni glasnik Unsko-sanskog kantona 29/25", article := "čl. 27 st. 8" }
    (fun m => m = .cantonalGovernment)

/-- Zakon o naučnoistraživačkoj djelatnosti, čl. 17 st. 8: 'Protiv odluke Vlade nije dozvoljena žalba, ali se može pokrenuti upravni spor …' -/
def research : Norm Act Conduct :=
  cantonalLaw
    { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o naučnoistraživačkoj djelatnosti"
      gazette := "Službeni glasnik Unsko-sanskog kantona 4/21", article := "čl. 17 st. 8" }
    (fun m => m = .cantonalGovernment)

/-- The provisions of the finding. -/
def provisions : List (Norm Act Conduct) := [primarySchools, secondarySchools, research]

/-- **BIH-1856 is no conflict**: for a decision in an administrative matter the federal law opens the dispute as the cantonal law does. -/
theorem not_genuine (n : Norm Act Conduct) (hn : n ∈ provisions) (s : Act) (h : s.administrativeMatter = true) :
    ¬ GenuineConflictAt n (disputesLaw byFunction) s := by
  simp only [provisions, List.mem_cons, List.mem_nil_iff, or_false] at hn
  rcases hn with rfl | rfl | rfl <;> exact cantonal_not_genuine _ _ s h

/-- Reading not followed: čl. 4 leaves governments out. Witness: the Government refuses the founder's request. -/
theorem genuine_if_only_art11 (n : Norm Act Conduct) (hn : n ∈ provisions) :
    GenuineConflict n (disputesLaw withArt11) := by
  simp only [provisions, List.mem_cons, List.mem_nil_iff, or_false] at hn
  rcases hn with rfl | rfl | rfl <;> exact cantonal_genuine_of _ _ _ (by decide) (ruling .cantonalGovernment) ⟨rfl, rfl, rfl, rfl⟩
    (fun h => by simp [ruling, withArt11, namedInArt11] at h)

/-- Reading not followed: the decision is not made in an administrative matter. -/
theorem genuine_if_not_administrative (n : Norm Act Conduct) (hn : n ∈ provisions) :
    GenuineConflict n (disputesLaw byFunction) := by
  simp only [provisions, List.mem_cons, List.mem_nil_iff, or_false] at hn
  rcases hn with rfl | rfl | rfl <;> exact cantonal_genuine_of _ _ _ (by decide) { ruling .cantonalGovernment with administrativeMatter := false } ⟨rfl, rfl, rfl, rfl⟩
    (fun h => Bool.noConfusion h.2)

end BihLaw.Findings.Bih1856
