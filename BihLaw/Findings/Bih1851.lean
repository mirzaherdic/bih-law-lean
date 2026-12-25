import BihLaw.Findings.Bih1787

/-!
# BIH-1851 (rejected): court for a dispute over a decision of the Federal Commission for Concessions

* Zakon o koncesijama (ZK; Službene novine Federacije BiH 40/02, 61/06) čl. 20 st. 5: 'Protiv odluke Komisije nije dozvoljena žalba, ali se može pokrenuti upravni spor
  kod Vrhovnog suda Federacije.'
* Zakon o upravnim sporovima (ZUS; 9/05) čl. 5: 'Upravne sporove rješava kantonalni sud i to prema sjedištu prvostepenog organa …'
* Zakon o sudovima u Federaciji Bosne i Hercegovine (38/05 to 85/21) čl. 28 tač. 1 d, 29 st. 2, 80 st. 2 and 3: quoted in `BihLaw.Findings.Bih1787`.

Rejected in MH-1356 for the reason of BIH-1787, whose court type and sources are used here. The courts law is later than both provisions. It lets a
federal law give the Supreme Court original competence, and since 3. 7. 2014 (52/14) it expressly leaves the special competences of special federal laws outside
its own priority. That takes the claims of ZK čl. 20 st. 5 out of the general rule for the cantonal courts (`not_genuine_since_2014`).

ZK čl. 17 st. 1 has the Commission decide under the law on administrative procedure and čl. 20 st. 5 calls the case an 'upravni spor', so ZUS čl. 5 would otherwise
reach it. 61/06 did not change čl. 20. ZK čl. 36, which gives the Supreme Court the disputes over breaches of that law, points the same way.

From 12. 7. 2005 to 2. 7. 2014 the courts law decided the pair as well, for one court or the other (`not_genuine` with the earlier start, `not_genuine_supremacy`).
Only claims lodged from 26. 3. to 11. 7. 2005 had no such rule; those cases are closed. The reading not followed is the one named in `Bih1787`.
-/

namespace BihLaw.Findings.Bih1851

open BihLaw
open BihLaw.Findings.Bih1787 (Court federalLaw courtsLaw)

/-- A claim starting an administrative dispute, lodged on or after 26. 3. 2005, the first day of application of the ZUS (čl. 78). -/
structure Claim where
  /-- The day the claim is lodged, `YYYYMMDD`. -/
  lodged : Nat
  /-- It attacks a decision of the Commission for Concessions of the Federation. -/
  commissionDecision : Bool

/-- ZK čl. 20 st. 5 (quoted above). Condition encoded: a decision of the Commission. In force 29. 8. 2002 (čl. 41; 40/02 of 21. 8. 2002). -/
def special (es : List (Exception Claim)) : Norm Claim Court :=
  { source := federalLaw "Zakon o koncesijama" "Službene novine Federacije BiH 40/02, 61/06" "čl. 20 st. 5"
    enacted := 20020829
    scope := fun s => s.commissionDecision = true
    exceptions := es
    deontic := .duty fun _ c => c = .supreme }

/-- ZUS čl. 5 (quoted above): every administrative dispute. In force 24. 2. 2005 (čl. 78). -/
def general (es : List (Exception Claim)) : Norm Claim Court :=
  { source := federalLaw "Zakon o upravnim sporovima" "Službene novine Federacije BiH 9/05" "čl. 5"
    enacted := 20050224
    scope := fun _ => True
    exceptions := es
    deontic := .duty fun _ c => c = .cantonal }

/-- Courts law čl. 29 st. 2 with čl. 80 st. 2 and 3: from the day `start`, a claim for which a special federal law sets a competence of the Supreme Court is
outside the general competence of the cantonal courts. -/
def specialCompetence (start : Nat) : Exception Claim :=
  { source := courtsLaw "čl. 29 st. 2, čl. 80 st. 2 i 3"
    holds := fun s => start ≤ s.lodged ∧ s.commissionDecision = true }

/-- **BIH-1851 is no genuine conflict**: for a claim lodged from `start` on, the general rule does not govern where ZK čl. 20 st. 5 does. With
`start = 20140703` this rests on čl. 80 st. 3 as well as čl. 29 st. 2; with `start = 20050712` on čl. 29 st. 2 with čl. 80 st. 2 alone. -/
theorem not_genuine (start : Nat) (s : Claim) (h : start ≤ s.lodged) :
    ¬ GenuineConflictAt (special []) (general [specialCompetence start]) s :=
  fun hg => not_genuine_of_defeated (Or.inr ⟨specialCompetence start, by simp [general], h, hg.1.1.1⟩) hg

/-- Today's text: every claim lodged since 52/14 entered into force. -/
theorem not_genuine_since_2014 (s : Claim) (h : 20140703 ≤ s.lodged) :
    ¬ GenuineConflictAt (special []) (general [specialCompetence 20140703]) s :=
  not_genuine 20140703 s h

/-- Courts law čl. 28 tač. 1 d with čl. 80 st. 2, on the other reading of the text before 52/14: it sets the special rule aside. -/
def supremacy : Exception Claim :=
  { source := courtsLaw "čl. 28 tač. 1 podtač. d, čl. 80 st. 2"
    holds := fun s => 20050712 ≤ s.lodged ∧ s.lodged < 20140703 }

/-- On that reading there is no genuine conflict in the years 2005 to 2014 either. -/
theorem not_genuine_supremacy (s : Claim) (h : 20050712 ≤ s.lodged) (h' : s.lodged < 20140703) :
    ¬ GenuineConflictAt (special [supremacy]) (general []) s :=
  fun hg => not_genuine_of_defeated (Or.inl ⟨supremacy, by simp [special], h, h'⟩) hg

/-- Without the courts law the pair would be genuine: the earlier law is the special one, the later the general one. The witness lies in the weeks before
the courts law entered into force. -/
theorem genuine_without_courts_law : GenuineConflict (special []) (general []) :=
  ⟨⟨20050510, true⟩,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial, fun _ h => Court.noConfusion (h.1.symm.trans h.2)⟩,
    unsettled_specialis_posterior
      ⟨rfl, rfl, fun _ _ => trivial, ⟨20050510, false⟩, trivial, fun h => Bool.noConfusion h⟩
      ⟨rfl, rfl, by simp [special, general, federalLaw], by decide, by decide⟩⟩

end BihLaw.Findings.Bih1851
