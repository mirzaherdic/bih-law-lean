import BihLaw.Defeasible

/-!
# BIH-3997, cross-check (MH-3938)

Second formalization, written without reading `BihLaw.Findings.Bih3997` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim in MH-3938 and the texts in `corpus/`.

**Kanton Sarajevo, social protection law, čl. 97.** St. 5: a unit of the correctional centre for "zbrinjavanje djece do 18
godina starosti koja se nalaze u riziku". St. 6: "Centar kao organ starateljstva, radi zaštite najboljeg interesa djeteta,
a na prijedlog Stručnog tima, rješenjem može odlučiti o njegovom smještaju u organizacionu jedinicu iz stava 5. ovog člana
i bez pristanka roditelja, koje može trajati najduže dva mjeseca." No condition on the parents.

**FBiH Porodični zakon.** Čl. 147 st. 1: "Na zahtjev jednog ili oba roditelja, ili po službenoj dužnosti organ
starateljstva može odlučiti o smještaju djeteta …, ako je to potrebno radi zaštite najboljeg interesa djeteta." St. 2:
"Odluku iz stava 1. ovog člana organ starateljstva donijet će bez pristanka roditelja ako su oni odsutni, spriječeni ili
nesposobni starati se o djetetu, a nisu povjerili čuvanje i odgoj osobi koja ispunjava uvjete za staratelja." Čl. 131
st. 1: "Ograničenje i oduzimanje roditeljskog staranja moguće je odlukom nadležnog organa iz razloga i na način propisan
ovim Zakonom." Čl. 153 st. 1: where the parents endanger the child, "Sud će u vanparničnom postupku" take the right to
live with it.

**The ban.** Čl. 147 has no sentence "ne može bez pristanka". It follows from st. 2, which names the cases of a decision
without consent, with čl. 131 st. 1, which allows a limit on parental care only for the reasons of this law, and čl. 153,
which gives the separation from present parents to the court. The reading without the ban is a control.

**Changed after the comparison.** The blind version had the child's best interest and the parents' incapacity as plain
fields. Both are for the authority to determine, so they are open terms now, as in the first module, and hypotheses of
the theorem. Nothing else in the norms changed.
-/

namespace BihLaw.Findings.Bih3997CrossCheck

open BihLaw

/-- A child in Kanton Sarajevo and its parents, before the Centre as guardianship authority. -/
structure Situation where
  childYears : Nat
  /-- "koja se nalaze u riziku" (čl. 97 st. 5) -/
  atRisk : Bool
  /-- "na prijedlog Stručnog tima" (čl. 97 st. 6) -/
  teamProposes : Bool
  /-- the parents have parental care and the right to live with the child; no court has taken it (čl. 153, 154) -/
  parentsHaveCare : Bool
  /-- "odsutni" -/
  parentsAbsent : Bool
  /-- "spriječeni" -/
  parentsPrevented : Bool
  /-- "povjerili čuvanje i odgoj osobi koja ispunjava uvjete za staratelja" -/
  entrustedToFitPerson : Bool
  /-- "pristanak roditelja" -/
  parentsConsent : Bool

/-- The Centre's decision. -/
structure Decision where
  /-- it places the child in the unit of čl. 97 st. 5, an "ustanova" in čl. 147 st. 1 -/
  places : Bool
  /-- days of the placement -/
  days : Nat

def cantonSource : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law,
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom",
    gazette := "Službene novine Kantona Sarajevo 38/14 (prečišćeni tekst), 38/16, 44/17, 28/18, 52/21, 40/22, 13/25",
    article := "čl. 97 st. 6" }

def familySource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Porodični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/05, 41/05 (ispravka), 31/14, 32/19 (presuda Ustavnog suda FBiH)",
    article := article }

/-- `Holds`: the placement protects the child's best interest (both laws). -/
def bestInterest : OpenTerm Situation :=
  { term := "radi zaštite najboljeg interesa djeteta", source := cantonSource
    decidedBy := "the Centre as guardianship authority, on appeal the cantonal Ministry, then the court"
    why := "neither law says what the best interest of a child is; it is weighed in each case" }

/-- `Holds`: the parents are incapable of caring for the child. -/
def incapable : OpenTerm Situation :=
  { term := "nesposobni starati se o djetetu", source := familySource "čl. 147 st. 2"
    decidedBy := "the guardianship authority, on appeal the second-instance body, then the court"
    why := "the family law gives no criteria for when a parent is incapable of caring for the child" }

/-- čl. 97 st. 5 and 6: a child under 18 at risk, its best interest, the team's proposal. -/
def CantonScope (s : Situation) : Prop :=
  s.childYears < 18 ∧ s.atRisk = true ∧ bestInterest.Holds s ∧ s.teamProposes = true

/-- The Centre may place the child, "i bez pristanka roditelja", for at most two months (60 days here; the result does not
depend on the length). -/
def mayPlace : Norm Situation Decision :=
  { source := cantonSource, scope := CantonScope,
    deontic := .permission fun _ d => d.places = true ∧ d.days ≤ 60 }

/-- The cases of čl. 147 st. 2. -/
def CaseOfSt2 (s : Situation) : Prop :=
  (s.parentsAbsent = true ∨ s.parentsPrevented = true ∨ incapable.Holds s) ∧ s.entrustedToFitPerson = false

/-- A minor whose parents have care of it and do not consent. -/
def FamilyScope (s : Situation) : Prop :=
  s.childYears < 18 ∧ s.parentsHaveCare = true ∧ s.parentsConsent = false

/-- čl. 131 st. 1 and 147 st. 1, 2: the guardianship authority does not place the child without the parents' consent.
St. 2 is the exception. -/
def noPlacementWithoutConsent : Norm Situation Decision :=
  { source := familySource "čl. 147 st. 1, 2 (sa čl. 131 st. 1 i čl. 153 st. 1)", scope := FamilyScope,
    exceptions := [{ source := familySource "čl. 147 st. 2", holds := CaseOfSt2 }],
    deontic := .duty fun _ d => d.places = false }

/-- A girl of fourteen at risk; both parents live with her, can care for her and refuse; the team proposes the unit. -/
def witness : Situation :=
  { childYears := 14, atRisk := true, teamProposes := true, parentsHaveCare := true,
    parentsAbsent := false, parentsPrevented := false, entrustedToFitPerson := false,
    parentsConsent := false }

theorem witness_canton (hb : bestInterest.Holds witness) : CantonScope witness :=
  ⟨by decide, rfl, hb, rfl⟩

theorem witness_family (hi : ¬ incapable.Holds witness) : noPlacementWithoutConsent.applies witness := by
  refine ⟨by unfold noPlacementWithoutConsent FamilyScope witness; decide, ?_⟩
  intro e he
  have h : e = { source := familySource "čl. 147 st. 2", holds := CaseOfSt2 } := List.mem_singleton.mp he
  subst h
  intro ⟨hc, _⟩
  rcases hc with hc | hc | hc
  · cases hc
  · cases hc
  · exact hi hc

theorem collide (hb : bestInterest.Holds witness) (hi : ¬ incapable.Holds witness) :
    Collide mayPlace noPlacementWithoutConsent witness :=
  ⟨Norm.applies_of_no_exceptions rfl (witness_canton hb), witness_family hi,
    ⟨true, 60⟩, ⟨rfl, Nat.le_refl _⟩, fun h => by cases h⟩

/-- The girl meets every condition of the canton's law, so the Centre may place her against her parents' will. None of
the cases of čl. 147 st. 2 is there, so the family law does not let the same body do so: it may seek consent, or go to
court (čl. 153). The two findings of the authority are hypotheses. Neither law has a clause on the other, and they belong
to different legal orders. -/
theorem conflict (hb : bestInterest.Holds witness) (hi : ¬ incapable.Holds witness) :
    GenuineConflict mayPlace noPlacementWithoutConsent :=
  ⟨witness, collide hb hi, unsettled_of_order_ne (by intro h; cases h) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- In the cases of čl. 147 st. 2 nothing collides. -/
theorem none_in_st2 (s : Situation) (h : CaseOfSt2 s) :
    ¬ GenuineConflictAt mayPlace noPlacementWithoutConsent s :=
  not_genuine_of_defeated (Or.inr ⟨_, List.mem_singleton.mpr rfl, h⟩)

/-- Nor where the parents consent. -/
theorem none_with_consent (s : Situation) (h : s.parentsConsent = true) :
    ¬ GenuineConflictAt mayPlace noPlacementWithoutConsent s := by
  intro hg
  have h' := hg.1.2.1.1.2.2
  rw [h] at h'
  cases h'

/-- A reading not taken: the Centre acts "kao organ starateljstva", so the canton's words "i bez pristanka roditelja"
mean the cases the family law names. Then nothing collides. The paragraph names no other law and no condition on the
parents. -/
theorem none_if_read_with_family_law :
    ¬ GenuineConflict { mayPlace with scope := fun s => CantonScope s ∧ (s.parentsConsent = true ∨ CaseOfSt2 s) }
      noPlacementWithoutConsent := by
  intro ⟨s, hg⟩
  rcases hg.1.1.1.2 with h | h
  · have h' := hg.1.2.1.1.2.2
    rw [h] at h'
    cases h'
  · exact hg.1.2.1.2 _ (List.mem_singleton.mpr rfl) h

/-- The other open reading: čl. 147 st. 1 ("po službenoj dužnosti") alone, or čl. 150 st. 1 and 5 (measures that
separate the child from the parents), lets the authority place the child against the parents' will, and st. 2 only obliges
it to in some cases. Then both laws permit and nothing collides. St. 2 would
then name conditions on which nothing turns, its decision alone would be limited to two months (st. 3), and the court
procedure of čl. 153 could be passed by. -/
theorem none_if_st1_suffices :
    ¬ GenuineConflict mayPlace
      { noPlacementWithoutConsent with deontic := .permission fun _ d => d.places = true } := by
  intro ⟨_, hc, _⟩
  exact hc.2.2

end BihLaw.Findings.Bih3997CrossCheck
