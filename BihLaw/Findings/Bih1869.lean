import BihLaw.Findings.Bih1854

/-!
# BIH-1869 (rejected): administrative dispute against the Government's ruling annulling an institution's statute or general act, Kanton 10

Zakon o ustanovama (Narodne novine Hercegbosanske županije 10/98):
* čl. 57 st. 2: the supervising body that finds a statute or general act contrary to a law or other regulation suspends it and must within a month
  'predložiti županijskoj Vladi da sporni akt poništi ili ukine'.
* čl. 57 st. 3: 'Protiv rješenja županijske Vlade kojim se poništava ili ukida statut ili opći akt, ustanova ima pravo pokrenuti upravni spor pred
  nadležnim sudom.'

The federal Zakon o upravnim sporovima (ZUS; 9/05) čl. 8 allows a dispute only against an act by which an 'organ' of čl. 4 rules on a right or duty of a
person in an administrative matter.

* **The body.** BIH-1854 decides that čl. 4 is read by function, so a cantonal government that rules in an administrative matter is an 'organ'. The
  procedure law čl. 222 st. 5 and 6 opens the same dispute against first-instance rulings of cantonal governments, which are not open to appeal.
* **The matter.** What is annulled is a general act; the ruling that annuls it is not. It is a 'rješenje' addressed to one legal person, made by applying
  regulations (the act is 'u suprotnosti sa zakonom ili drugim propisom'), and it takes from that institution an act it had the right to adopt (čl. 3
  st. 1, čl. 49). It is therefore read as a ruling on a right of a legal person in an administrative matter. This is a premise of `not_genuine`, an
  interpretation and not a proof; `genuine_if_not_administrative` shows what follows without it.
-/

namespace BihLaw.Findings.Bih1869

open BihLaw BihLaw.Findings.Bih1854

/-- Čl. 57 st. 3 (quoted above). Conditions encoded: a ruling of the cantonal Government in the first instance (the ministry only proposes, st. 2), not
open to appeal (ZUP čl. 222 st. 5), made by applying the law and not directly on constitutional powers. -/
def annulment : Norm Act Conduct :=
  cantonalLaw
    { jurisdiction := .canton "10", rank := .law, act := "Zakon o ustanovama"
      gazette := "Narodne novine Hercegbosanske županije 10/98", article := "čl. 57 st. 3" }
    (fun m => m = .cantonalGovernment)

/-- **BIH-1869 is no conflict**: for a ruling in an administrative matter the federal law opens the dispute as the cantonal law does. -/
theorem not_genuine (s : Act) (h : s.administrativeMatter = true) :
    ¬ GenuineConflictAt annulment (disputesLaw byFunction) s :=
  cantonal_not_genuine _ _ s h

/-- Reading not followed: čl. 4 leaves governments out. Witness: the Government annuls the statute. -/
theorem genuine_if_only_art11 : GenuineConflict annulment (disputesLaw withArt11) :=
  cantonal_genuine_of _ _ _ (by decide) (ruling .cantonalGovernment) ⟨rfl, rfl, rfl, rfl⟩
    (fun h => by simp [ruling, withArt11, namedInArt11] at h)

/-- Reading not followed: annulling a general act is no administrative matter. -/
theorem genuine_if_not_administrative : GenuineConflict annulment (disputesLaw byFunction) :=
  cantonal_genuine_of _ _ _ (by decide) { ruling .cantonalGovernment with administrativeMatter := false } ⟨rfl, rfl, rfl, rfl⟩
    (fun h => Bool.noConfusion h.2)

end BihLaw.Findings.Bih1869
