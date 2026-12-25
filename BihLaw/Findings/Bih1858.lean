import BihLaw.Findings.Bih1854

/-!
# BIH-1858 (rejected): administrative dispute against decisions of the Government on founding an institution, Srednjobosanski kanton

The cantonal provisions below open an administrative dispute against the decision; the federal Zakon o upravnim sporovima (ZUS; 9/05) čl. 8 allows one only
against an act of an 'organ' of čl. 4 in an administrative matter. BIH-1854 decides that čl. 4 is read by function, so a government that rules in an
administrative matter is such an 'organ'; ZUP čl. 222 st. 5 and 6 opens the same dispute for the first-instance rulings of cantonal governments.

The decision is made in an administrative matter: on the request of one founder, by applying the conditions the law sets, it decides whether that founder may
go on to found the institution. This is a premise of `not_genuine`; `genuine_if_not_administrative` shows what follows without it.

St. 7 names the decisions of st. 4 and 5. St. 4 speaks only of the Government's proposal to the Assembly ('prijedlog odluke'), which decides nothing about the
founder; the refusal stands in st. 6. The norm is encoded for every decision of the Government on the request, the wider reading.
-/

namespace BihLaw.Findings.Bih1858

open BihLaw BihLaw.Findings.Bih1854

/-- Zakon o visokom obrazovanju, čl. 20 st. 7: 'Na odluku Vlade Kantona iz stavova (4) i (5) ovoga člana nije dopuštena žalba, ali se može pokrenuti upravni spor …' -/
def higherEducation : Norm Act Conduct :=
  cantonalLaw
    { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o visokom obrazovanju"
      gazette := "Službene novine Srednjobosanskog kantona 4/13", article := "čl. 20 st. 7" }
    (fun m => m = .cantonalGovernment)

/-- **BIH-1858 is no conflict**: for a decision in an administrative matter the federal law opens the dispute as the cantonal law does. -/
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

end BihLaw.Findings.Bih1858
