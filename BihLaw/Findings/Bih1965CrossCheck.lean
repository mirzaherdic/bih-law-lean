import BihLaw.Defeasible

/-!
# BIH-1965, cross-check (MH-2150)

Second formalization, made from the claim and the articles alone. What the authorities of Unsko-sanski
kanton do with the municipalities' competence for preschool and primary education.
-/

namespace BihLaw.Findings.Bih1965CrossCheck

/-- Competences both laws list as own ones of the units of local self-government. -/
inductive Competence where
  /-- FBiH čl. 8 st. 3, 13th item; USK čl. 12 st. 3 tač. i) -/
  | preschool
  /-- FBiH čl. 8 st. 3, 14th item; USK čl. 12 st. 3 tač. j) -/
  | primarySchools
  /-- any other item of the two lists -/
  | other
  deriving DecidableEq

/-- A day on which the cantonal authorities deal with one of the competences. -/
structure Case where
  inUSK : Bool
  competence : Competence
  /-- `YYYYMMDD` -/
  day : Nat
  /-- the amendments of the law on the allocation of public revenue are in force -/
  revenueAmended : Bool
  /-- the amendments of the law on primary and general secondary education are in force -/
  primaryAmended : Bool
  /-- the amendments of the law on preschool education are in force -/
  preschoolAmended : Bool
  /-- the constitution, or a law that may set such limits, limits the competence in this case -/
  limitedByConstitutionOrLaw : Bool
  /-- the municipality's majority is not the majority in the canton (FBiH Constitution čl. V.2 st. 2);
  added after the comparison -/
  majorityDiffers : Bool

/-- What the cantonal authorities do. -/
structure Conduct where
  /-- they leave the competence to the municipality -/
  competenceTransferred : Bool
  /-- with the means for it -/
  fundsTransferred : Bool

def cantonLaw : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law
    act := "Zakon o lokalnoj samoupravi Unsko-sanskog kantona"
    gazette := "Službeni glasnik Unsko-sanskog kantona 8/11"
    article := "čl. 99 st. 2" }

def federalLaw : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o principima lokalne samouprave u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 49/06, 51/09"
    article := "čl. 8 st. 2, 3, čl. 58 st. 2, čl. 59" }

/-- FBiH čl. 8 st. 2: own competences 'ne mogu biti ograničene ili uskraćene od federalnih ili
kantonalnih vlasti, osim u slučajevima i u okvirima utvrđenim ustavom i zakonom'. -/
def limitExc : Exception Case :=
  { source := { federalLaw with article := "čl. 8 st. 2" }
    holds := fun s => s.limitedByConstitutionOrLaw = true }

/-- FBiH čl. 8 st. 3 lists the preschool and primary school competences as own ones; čl. 58 st. 2:
'Federacija BiH i kantoni dužni su uskladiti svoje zakone sa ovim zakonom, te izvršiti prijenos poslova
i nadležnosti … u roku od šest mjeseci od dana njegovog stupanja na snagu' (7. 9. 2006, so by
7. 3. 2007); čl. 59: the transfer 'počet će istovremeno s prijenosom sredstava'. From the end of the
period on, both competence and means are with the municipality. -/
def transferDuty : Norm Case Conduct :=
  { source := federalLaw
    enacted := 20060907
    scope := fun s => 20070307 ≤ s.day
    exceptions := [limitExc]
    deontic := .duty fun _ c => c.competenceTransferred = true ∧ c.fundsTransferred = true }

/-- USK čl. 99 st. 2: 'Odredbe člana 12. stav (3), tačke i) i j) ovog Zakona neće se primjenjivati do
stupanja na snagu' of the three amending laws, 'kojim će se posebno regulisati finansiranje osnovnog i
predškolskog obrazovanja'. In force since 28. 5. 2011. Until all three are in force the municipalities
are not given these two competences. -/
def suspension : Norm Case Conduct :=
  { source := cantonLaw
    enacted := 20110528
    scope := fun s => s.inUSK = true ∧ 20110528 ≤ s.day ∧ s.competence ≠ .other ∧
      ¬ (s.revenueAmended = true ∧ s.primaryAmended = true ∧ s.preschoolAmended = true)
    deontic := .duty fun _ c => c.competenceTransferred = false }

/-- 15. 6. 2011: a municipality wants to found and run a primary school. None of the three amending
laws is in force, and no other provision limits the competence. -/
def witness : Case :=
  { inUSK := true, competence := .primarySchools, day := 20110615
    revenueAmended := false, primaryAmended := false, preschoolAmended := false
    limitedByConstitutionOrLaw := false, majorityDiffers := false }

theorem transfer_applies : transferDuty.applies witness := by
  refine ⟨show 20070307 ≤ 20110615 by decide, ?_⟩
  intro e he
  simp only [transferDuty, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  intro h
  exact absurd h (by simp [limitExc, witness])

/-- The period for the transfer ended four years before; the canton's law forbids what the
Federation's orders. -/
theorem conflict : GenuineConflict transferDuty suspension := by
  refine ⟨witness, ⟨transfer_applies,
    Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, by decide, fun h => absurd h.1 (by decide)⟩,
    fun c h => absurd (h.1.1.symm.trans h.2) (by decide)⟩, ?_⟩
  exact unsettled_of_order_ne (by simp [transferDuty, suspension, federalLaw, cantonLaw]) id id

/-- Once the three laws are in force the canton's rule is spent. -/
theorem none_after_the_three_laws (s : Case) (h : s.revenueAmended = true ∧
    s.primaryAmended = true ∧ s.preschoolAmended = true) :
    ¬ GenuineConflictAt transferDuty suspension s :=
  fun hg => hg.1.2.1.1.2.2.2 h

/-! ## The Constitution's rule on powers in education (added after the comparison) -/

/-- FBiH Constitution čl. V.2 st. 2: 'Svaki kanton može na općinu i grad na svojoj teritoriji prenijeti
ovlaštenja u vezi sa obrazovanjem …, a dužan je to učiniti ako u pogledu nacionalnog sastava većinsko
stanovništvo te općine, odnosno grada nije većinsko stanovništvo u kantonu kao cjelini.' Read as a case
in which the constitution limits the municipality's competence (čl. 8 st. 2): all but that one. -/
def constitutionExc : Exception Case :=
  { source := { jurisdiction := .fbih, rank := .constitution
                act := "Ustav Federacije Bosne i Hercegovine"
                gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 18/03, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08 (amendments I–CIX; 18/03's Amendment LXXXVIII was deleted by Amendment XC, 63/03); not applied: 32/07 (correction of čl. VI.C st. 7), amendments CX–CXXX (79/22, correction 80/22) and CXXXI (31/23), ingested as their own acts", article := "čl. V.2 st. 2" }
    holds := fun s => s.majorityDiffers = false }

/-- The Federation's duty cut down to what the Constitution itself orders. -/
def transferDutyWithinConstitution : Norm Case Conduct :=
  { transferDuty with exceptions := [limitExc, constitutionExc] }

/-- Even then the laws collide: in a municipality with another majority than the canton's the
Constitution orders the transfer too, and the canton's suspension makes no exception for it. -/
theorem conflict_within_constitution :
    GenuineConflict transferDutyWithinConstitution suspension := by
  refine ⟨{ witness with majorityDiffers := true }, ⟨⟨show 20070307 ≤ 20110615 by decide, ?_⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, by decide, fun h => absurd h.1 (by decide)⟩,
    fun c h => absurd (h.1.1.symm.trans h.2) (by decide)⟩, ?_⟩
  · intro e he
    simp only [transferDutyWithinConstitution, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl
    · intro h; exact absurd h (by simp [limitExc, witness])
    · intro h; exact absurd h (by simp [constitutionExc])
  · exact unsettled_of_order_ne
      (by simp [transferDutyWithinConstitution, transferDuty, suspension, federalLaw, cantonLaw]) id id

/-! ## Controls: readings not taken -/

/-- If the canton's own law were a 'zakon' that may limit the competence (čl. 8 st. 2), or the
constitution's rules on the cantons' powers in education (FBiH čl. III.4 b), V.2) did so, the duty to
transfer would give way. Not taken: the sentence protects the units against 'kantonalnih vlasti', and
would protect nothing if each canton could lift it by its own law; čl. 58 st. 2 binds the canton's
laws to this one. -/
theorem none_if_limited (s : Case) (h : s.limitedByConstitutionOrLaw = true) :
    ¬ GenuineConflictAt transferDuty suspension s :=
  not_genuine_of_defeated (Or.inl ⟨limitExc, by simp [transferDuty], h⟩)

/-- The Federation's duty if čl. 59 made the transfer wait for the means, whenever they come. -/
def dutyIfWaitsForFunds : Norm Case Conduct :=
  { transferDuty with
    deontic := .duty fun _ c => c.competenceTransferred = true ↔ c.fundsTransferred = true }

/-- Then transferring neither would honour both. Not taken: čl. 58 st. 2 sets six months for the
transfer itself; čl. 59 only ties the means to it. -/
theorem none_if_waits_for_funds (s : Case) :
    ¬ GenuineConflictAt dutyIfWaitsForFunds suspension s :=
  fun hg => hg.1.2.2 ⟨false, false⟩ ⟨by simp, rfl⟩

/-- The canton's rule if it only kept its own two items out of use and left the Federation's list to
apply by itself. -/
def suspensionOfOwnTextOnly : Norm Case Conduct :=
  { suspension with deontic := .duty fun _ _ => True }

/-- Then a transfer honours both. Not taken: the two items repeat the Federation's, and the
suspension is there to keep the competences with the canton until their financing is settled. -/
theorem none_if_own_text_only (s : Case) :
    ¬ GenuineConflictAt transferDuty suspensionOfOwnTextOnly s :=
  fun hg => hg.1.2.2 ⟨true, true⟩ ⟨⟨rfl, rfl⟩, trivial⟩

end BihLaw.Findings.Bih1965CrossCheck
