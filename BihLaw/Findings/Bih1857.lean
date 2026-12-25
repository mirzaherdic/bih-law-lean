import BihLaw.Findings.Bih1854

/-!
# BIH-1857 (rejected): administrative dispute against decisions of the Government on founding an institution, Kanton 10

The cantonal provisions below open an administrative dispute against the decision; the federal Zakon o upravnim sporovima (ZUS; 9/05) čl. 8 allows one only
against an act of an 'organ' of čl. 4 in an administrative matter. BIH-1854 decides that čl. 4 is read by function, so a government that rules in an
administrative matter is such an 'organ'; ZUP čl. 222 st. 5 and 6 opens the same dispute for the first-instance rulings of cantonal governments.

The decision is made in an administrative matter: on the request of one founder, by applying the conditions the law sets, it decides whether that founder may
go on to found the institution. This is a premise of `not_genuine`; `genuine_if_not_administrative` shows what follows without it.

The cantonal law sends the claim to the court at the institution's seat, ZUS čl. 5 to the cantonal court by the seat of the first-instance body. The canton has
one cantonal court, so both name the same one for an institution in the canton.
-/

namespace BihLaw.Findings.Bih1857

open BihLaw BihLaw.Findings.Bih1854

/-- Zakon o visokom obrazovanju, čl. 20 st. 6: 'Protiv odluka Vlade iz stavaka (4) i (5) ovog članka nije dozvoljena žalba, ali se može pokrenuti upravni spor …' -/
def higherEducation : Norm Act Conduct :=
  cantonalLaw
    { jurisdiction := .canton "10", rank := .law, act := "Zakon o visokom obrazovanju"
      gazette := "Narodne novine Hercegbosanske županije 9/09", article := "čl. 20 st. 6" }
    (fun m => m = .cantonalGovernment)

/-- **BIH-1857 is no conflict**: for a decision in an administrative matter the federal law opens the dispute as the cantonal law does. -/
theorem not_genuine (s : Act) (h : s.administrativeMatter = true) :
    ¬ GenuineConflictAt higherEducation (disputesLaw byFunction) s :=
  cantonal_not_genuine _ _ s h

/-- Reading not followed: čl. 4 leaves governments out. Witness: the Government refuses the founder's request. -/
theorem genuine_if_only_art11 :
    GenuineConflict higherEducation (disputesLaw withArt11) :=
  cantonal_genuine_of _ _ _ (by decide) (ruling .cantonalGovernment) ⟨rfl, rfl, rfl, rfl⟩
    (fun h => by simp [ruling, withArt11, namedInArt11] at h)

/-- Reading not followed: the decision is not made in an administrative matter. -/
theorem genuine_if_not_administrative :
    GenuineConflict higherEducation (disputesLaw byFunction) :=
  cantonal_genuine_of _ _ _ (by decide) { ruling .cantonalGovernment with administrativeMatter := false } ⟨rfl, rfl, rfl, rfl⟩
    (fun h => Bool.noConfusion h.2)

end BihLaw.Findings.Bih1857
