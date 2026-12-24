import BihLaw.Defeasible

/-!
# BIH-1787 (rejected): court for a dispute over the Federal Ministry of Justice's ruling on an association or foundation

* Zakon o udruženjima i fondacijama (ZUF; Službene novine Federacije BiH 45/02) čl. 32: the rulings it lists are final, 'ali se može pokrenuti
  upravni spor tužbom kod Vrhovnog suda Federacije odnosno kantonalnog suda protiv rješenja kantonalnog organa'.
* Zakon o upravnim sporovima (ZUS; 9/05) čl. 5: 'Upravne sporove rješava kantonalni sud i to prema sjedištu prvostepenog organa …'
* Zakon o sudovima u Federaciji Bosne i Hercegovine (ZS; 38/05 to 85/21) čl. 28 tač. 1 d: the cantonal court decides 'u svim upravnim sporovima';
  čl. 29 st. 2: 'Vrhovni sud Federacije može imati i izvorne nadležnosti, ako su utvrđene federalnim zakonima.'; čl. 80 st. 2: 'U slučaju da je ovaj
  Zakon u suprotnosti sa drugim zakonima u Federaciji primjenjivat će se ovaj Zakon.'; st. 3 (52/14, in force 3. 7. 2014): 'Izuzetno, odredba stava
  2. ovog člana neće se primjenjivati u slučaju propisivanja posebnih nadležnosti Vrhovnog suda ako je to predviđeno posebnim federalnim zakonom.'

Rejected in MH-1291. ZUF čl. 32 and ZUS čl. 5 alone would be a genuine conflict, an earlier special rule against a later general one
(`genuine_without_courts_law`). The courts law, which was not in the corpus when the candidate was found, is later than both and settles the
matter: it lets a federal law give the Supreme Court original competence, prevails over a law that says otherwise, and since 2014 expressly leaves
the special competences of special federal laws standing beside the general competence of the cantonal courts. That carves the claims of ZUF čl. 32
out of the general rule, whether written in ZS čl. 28 or in ZUS čl. 5 (`not_genuine`).

**Before 3. 7. 2014** the courts law decided the pair too, though the text left open for whom: čl. 29 st. 2 for the Supreme Court
(`not_genuine` with the earlier start), or čl. 28 with čl. 80 st. 2 for the cantonal court (`not_genuine_supremacy`). Only claims lodged between
26. 3. 2005, the first day of application of the ZUS, and 12. 7. 2005, when the courts law entered into force, had no such rule; those cases are closed.

**The reading not followed:** čl. 80 st. 3 only switches off the priority of the courts law itself and leaves ZUS čl. 5 to compete with ZUF čl. 32. A
ZUS čl. 5 that excludes every competence of the Supreme Court would contradict čl. 29 st. 2 of the courts law, and would give way to it by čl. 80 st. 2.
-/

namespace BihLaw.Findings.Bih1787

open BihLaw

/-- A claim starting an administrative dispute, lodged on or after 26. 3. 2005, the first day of application of the ZUS (čl. 78). -/
structure Claim where
  /-- The day the claim is lodged, `YYYYMMDD`. -/
  lodged : Nat
  /-- It attacks one of the rulings ZUF čl. 32 lists (čl. 29 st. 1, 31 st. 2 and 3, 33 st. 2, 42). -/
  associationRuling : Bool
  /-- The ruling is the Federal Ministry's, not a cantonal body's. -/
  federalMinistry : Bool

inductive Court where
  | supreme
  | cantonal
  deriving DecidableEq, Repr

def federalLaw (act gazette article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act, gazette, article }

def courtsLaw (article : String) : Source :=
  federalLaw "Zakon o sudovima u Federaciji Bosne i Hercegovine"
    "Službene novine Federacije BiH 38/05, 22/06, 63/10, 72/10 (ispravka), 7/13, 52/14, 85/21" article

/-- ZUF čl. 32 (quoted above). Conditions encoded: a ruling the article lists, made by the Federal Ministry. In force 28. 9. 2002 (čl. 57). -/
def special (es : List (Exception Claim)) : Norm Claim Court :=
  { source := federalLaw "Zakon o udruženjima i fondacijama" "Službene novine Federacije BiH 45/02" "čl. 32"
    enacted := 20020928
    scope := fun s => s.associationRuling = true ∧ s.federalMinistry = true
    exceptions := es
    deontic := .duty fun _ c => c = .supreme }

/-- ZUS čl. 5 (quoted above): every administrative dispute. In force 24. 2. 2005 (čl. 78). -/
def general (es : List (Exception Claim)) : Norm Claim Court :=
  { source := federalLaw "Zakon o upravnim sporovima" "Službene novine Federacije BiH 9/05" "čl. 5"
    enacted := 20050224
    scope := fun _ => True
    exceptions := es
    deontic := .duty fun _ c => c = .cantonal }

/-- ZS čl. 29 st. 2 with čl. 80 st. 2 and 3 (quoted above): from the day `start`, a claim for which a special federal law sets a competence of the
Supreme Court is outside the general competence of the cantonal courts. In this situation type that law is the ZUF. -/
def specialCompetence (start : Nat) : Exception Claim :=
  { source := courtsLaw "čl. 29 st. 2, čl. 80 st. 2 i 3"
    holds := fun s => start ≤ s.lodged ∧ s.associationRuling = true ∧ s.federalMinistry = true }

/-- **BIH-1787 is no genuine conflict**: for a claim lodged from `start` on, the general rule does not govern where ZUF čl. 32 does. With
`start = 20140703` this rests on čl. 80 st. 3 as well as čl. 29 st. 2; with `start = 20050712` on čl. 29 st. 2 with čl. 80 st. 2 alone. -/
theorem not_genuine (start : Nat) (s : Claim) (h : start ≤ s.lodged) :
    ¬ GenuineConflictAt (special []) (general [specialCompetence start]) s :=
  fun hg => not_genuine_of_defeated
    (Or.inr ⟨specialCompetence start, by simp [general], h, hg.1.1.1.1, hg.1.1.1.2⟩) hg

/-- Today's text: every claim lodged since 52/14 entered into force. -/
theorem not_genuine_since_2014 (s : Claim) (h : 20140703 ≤ s.lodged) :
    ¬ GenuineConflictAt (special []) (general [specialCompetence 20140703]) s :=
  not_genuine 20140703 s h

/-- ZS čl. 28 tač. 1 d with čl. 80 st. 2, on the other reading of the text before 52/14: the courts law sets ZUF čl. 32 aside. -/
def supremacy : Exception Claim :=
  { source := courtsLaw "čl. 28 tač. 1 podtač. d, čl. 80 st. 2"
    holds := fun s => 20050712 ≤ s.lodged ∧ s.lodged < 20140703 }

/-- On that reading there is no genuine conflict in the years 2005 to 2014 either. -/
theorem not_genuine_supremacy (s : Claim) (h : 20050712 ≤ s.lodged) (h' : s.lodged < 20140703) :
    ¬ GenuineConflictAt (special [supremacy]) (general []) s :=
  fun hg => not_genuine_of_defeated (Or.inl ⟨supremacy, by simp [special], h, h'⟩) hg

/-- Without the courts law the pair would be genuine: the earlier law is the special one, the later the general one. -/
theorem genuine_without_courts_law : GenuineConflict (special []) (general []) :=
  ⟨⟨20260310, true, true⟩,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl trivial,
      fun _ h => Court.noConfusion (h.1.symm.trans h.2)⟩,
    unsettled_specialis_posterior
      ⟨rfl, rfl, fun _ _ => trivial, ⟨20260310, false, false⟩, trivial, fun h => Bool.noConfusion h.1⟩
      ⟨rfl, rfl, by simp [special, general, federalLaw], by decide, by decide⟩⟩

end BihLaw.Findings.Bih1787
