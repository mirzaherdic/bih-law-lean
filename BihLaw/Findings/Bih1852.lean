import BihLaw.Findings.Bih1787

/-!
# BIH-1852 (rejected): court for a dispute over the federal minister's decision on an appeal against a federal forestry inspector (2005 to 2009)

* Zakon o šumama (ZŠ; Službene novine Federacije BiH 20/02, 29/03, 37/04) čl. 67 st. 3: the minister's ruling on the appeal 'je konačno i protiv njega nije dopuštena žalba, ali
  se može pokrenuti upravni spor kod Vrhovnog suda Federacije Bosne i Hercegovine.'
* Zakon o upravnim sporovima (ZUS; 9/05) čl. 5: 'Upravne sporove rješava kantonalni sud i to prema sjedištu prvostepenog organa …'
* Zakon o sudovima u Federaciji Bosne i Hercegovine (38/05 to 85/21) čl. 28 tač. 1 d, 29 st. 2, 80 st. 2 and 3: quoted in `BihLaw.Findings.Bih1787`.

Rejected in MH-1356 for the reason of BIH-1787, whose court type and sources are used here. The ZŠ ceased to apply in 2009, after judgment
U-26/08 of the Constitutional Court of the Federation (36/09), so only the courts law as it stood before 52/14 matters: čl. 29 st. 2 and čl. 80 st. 2, without st. 3.

From 12. 7. 2005 that law, later than both provisions, decided the pair on either reading of it. If čl. 29 st. 2 keeps the competence the ZŠ gives, the Supreme Court is
competent (`not_genuine_since_2005`). If čl. 28 tač. 1 d ('u svim upravnim sporovima') is contrary to the ZŠ, čl. 80 st. 2 applies the courts law and the
cantonal court is competent (`not_genuine_supremacy`). Which reading is right need not be decided here.

Only claims lodged from 26. 3. to 11. 7. 2005 had no such rule (`genuine_without_courts_law`). BIH-1787 has the same remainder and was rejected with it: some
fifteen weeks, all cases closed.
-/

namespace BihLaw.Findings.Bih1852

open BihLaw
open BihLaw.Findings.Bih1787 (Court federalLaw courtsLaw)

/-- A claim starting an administrative dispute, lodged on or after 26. 3. 2005, the first day of application of the ZUS (čl. 78). -/
structure Claim where
  /-- The day the claim is lodged, `YYYYMMDD`. -/
  lodged : Nat
  /-- It attacks the federal minister's ruling on an appeal against a federal forestry inspector (ZŠ čl. 67 st. 2, 3). -/
  forestryRuling : Bool

/-- ZŠ čl. 67 st. 3 with st. 2 (quoted above). Condition encoded: the minister's ruling on such an appeal. In force 30. 5. 2002 (čl. 81; 20/02 of 29. 5. 2002). -/
def special (es : List (Exception Claim)) : Norm Claim Court :=
  { source := federalLaw "Zakon o šumama" "Službene novine Federacije BiH 20/02, 29/03, 37/04" "čl. 67 st. 3"
    enacted := 20020530
    scope := fun s => s.forestryRuling = true
    exceptions := es
    deontic := .duty fun _ c => c = .supreme }

/-- ZUS čl. 5 (quoted above): every administrative dispute. In force 24. 2. 2005 (čl. 78). -/
def general (es : List (Exception Claim)) : Norm Claim Court :=
  { source := federalLaw "Zakon o upravnim sporovima" "Službene novine Federacije BiH 9/05" "čl. 5"
    enacted := 20050224
    scope := fun _ => True
    exceptions := es
    deontic := .duty fun _ c => c = .cantonal }

/-- Courts law čl. 29 st. 2 with čl. 80 st. 2: from the day `start`, a claim for which a special federal law sets a competence of the Supreme Court is
outside the general competence of the cantonal courts. -/
def specialCompetence (start : Nat) : Exception Claim :=
  { source := courtsLaw "čl. 29 st. 2, čl. 80 st. 2"
    holds := fun s => start ≤ s.lodged ∧ s.forestryRuling = true }

/-- **BIH-1852 is no genuine conflict**: for a claim lodged from `start` on, the general rule does not govern where ZŠ čl. 67 st. 3 does. -/
theorem not_genuine (start : Nat) (s : Claim) (h : start ≤ s.lodged) :
    ¬ GenuineConflictAt (special []) (general [specialCompetence start]) s :=
  fun hg => not_genuine_of_defeated (Or.inr ⟨specialCompetence start, by simp [general], h, hg.1.1.1⟩) hg

/-- Every claim lodged since the courts law entered into force, on the reading that čl. 29 st. 2 keeps the special competence. -/
theorem not_genuine_since_2005 (s : Claim) (h : 20050712 ≤ s.lodged) :
    ¬ GenuineConflictAt (special []) (general [specialCompetence 20050712]) s :=
  not_genuine 20050712 s h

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

end BihLaw.Findings.Bih1852
