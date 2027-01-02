import BihLaw.Defeasible

/-!
# BIH-3997: placing a child without the consent of able parents, Kanton Sarajevo

* Kanton Sarajevo, Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom (KS; 38/14 to 13/25), čl. 97 st. 6: 'Centar kao organ starateljstva, radi zaštite
  najboljeg interesa djeteta, a na prijedlog Stručnog tima, rješenjem može odlučiti o njegovom smještaju u organizacionu jedinicu iz stava 5. ovog člana i bez pristanka roditelja, koje
  može trajati najduže dva mjeseca.' St. 5: the unit cares for children 'do 18 godina starosti koja se nalaze u riziku'.
* FBiH, Porodični zakon (PZ; 35/05 to 32/19), čl. 147 st. 1: on a parent's request 'ili po službenoj dužnosti organ starateljstva može odlučiti o smještaju djeteta … ako je to potrebno
  radi zaštite najboljeg interesa djeteta'. St. 2: 'Odluku iz stava 1. ovog člana organ starateljstva donijet će bez pristanka roditelja ako su oni odsutni, spriječeni ili nesposobni
  starati se o djetetu, a nisu povjerili čuvanje i odgoj osobi koja ispunjava uvjete za staratelja.' Čl. 131 st. 1: 'Ograničenje i oduzimanje roditeljskog staranja moguće je odlukom
  nadležnog organa iz razloga i na način propisan ovim Zakonom.' Čl. 153 st. 1: the court takes from a parent who endangers the child the right to live with the child.

**Reading taken: PZ čl. 147 st. 2 limits st. 1.** It says when the body decides without consent. If the body could do so whenever the child's interest asks for it, the conditions of st. 2, and with
them the two months of st. 3 and the appeal of st. 4, which apply to decisions under st. 2 only, could be passed by. Čl. 131 st. 1 closes the list: parental care is limited only for reasons and in a
manner that *this* law lays down, so a cantonal law cannot add one. That a placement against the parents' will limits their care follows from their right to live with the child (čl. 140
st. 1); it is an inference.

**The other reading** is open: st. 1 names neither consent nor its absence, and čl. 150 st. 1 has the body take ex officio 'potrebne mjere radi zaštite prava i najboljeg interesa djeteta', among them,
by st. 5, measures 'kojim se dijete odvaja od roditelja'. If either is a power of its own to place the child, the family law itself allows what the canton allows (`no_collision_if_own_power`).

**Open terms.** Whether the placement protects the child's best interest, and whether the parents are 'nesposobni' to care for the child, is for the guardianship body, under review.
-/

namespace BihLaw.Findings.Bih3997

open BihLaw

/-- A child in Kanton Sarajevo and the parents. -/
structure Case where
  /-- under 18 and at risk (KS čl. 97 st. 5) -/
  childAtRisk : Bool
  /-- the expert team proposes the placement (KS čl. 97 st. 6) -/
  teamProposes : Bool
  parentsConsent : Bool
  /-- 'odsutni' or 'spriječeni' (PZ čl. 147 st. 2) -/
  parentsAbsentOrPrevented : Bool
  /-- the parents have entrusted the child to a person who meets the conditions for a guardian (PZ čl. 147 st. 2) -/
  entrusted : Bool
  /-- a minor in the parents' care, which no court has taken or limited (PZ čl. 153, 154); added after the cross-check (MH-3938) -/
  inParentalCare : Bool

/-- What the guardianship body does. -/
inductive Act where
  /-- decides itself on the placement, without the parents' consent -/
  | place
  /-- leaves the child with the parents; helps, warns, supervises (PZ čl. 151, 152) or turns to the court (čl. 153) -/
  | dontPlace
  deriving DecidableEq, Repr

def familyLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Porodični zakon Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 35/05, 41/05 (ispravka), 31/14, 32/19 (presuda Ustavnog suda FBiH)", article }

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom"
    gazette := "Službene novine Kantona Sarajevo 38/14 (prečišćeni tekst), 38/16, 44/17, 28/18, 52/21, 40/22, 13/25", article }

/-- `Holds`: the placement serves to protect the child's best interest. -/
def bestInterest : OpenTerm Case :=
  { term := "radi zaštite najboljeg interesa djeteta", source := cantonal "čl. 97 st. 6"
    decidedBy := "the Centre as guardianship body, on appeal the cantonal Ministry, then the court"
    why := "neither law says what the best interest of a child is; it is weighed in each case" }

/-- `Holds`: the parents are incapable of caring for the child. -/
def incapable : OpenTerm Case :=
  { term := "nesposobni starati se o djetetu", source := familyLaw "čl. 147 st. 2"
    decidedBy := "the guardianship body, on appeal the second-instance body, then the court"
    why := "the family law gives no criteria for when a parent is incapable of caring for the child" }

/-- KS čl. 97 st. 6: the Centre may place a child at risk without consent, on the team's proposal, where the best interest asks for it. -/
def placement : Norm Case Act :=
  { source := cantonal "čl. 97 st. 6"
    scope := fun s => s.childAtRisk = true ∧ s.teamProposes = true ∧ bestInterest.Holds s
    deontic := .permission fun _ a => a = .place }

/-- The case in which PZ čl. 147 st. 2 has the body decide without consent. -/
def WithoutConsentCase (s : Case) : Prop :=
  (s.parentsAbsentOrPrevented = true ∨ incapable.Holds s) ∧ s.entrusted = false

/-- PZ čl. 147 st. 2 with čl. 131 st. 1, as a limit: without consent the body may not place the child. Exception: the case of st. 2. -/
def consentNeeded : Norm Case Act :=
  { source := familyLaw "čl. 147 st. 1, 2, čl. 131 st. 1"
    scope := fun s => s.inParentalCare = true ∧ s.parentsConsent = false
    exceptions := [{ source := familyLaw "čl. 147 st. 2", holds := WithoutConsentCase }]
    deontic := .duty fun _ a => a = .dontPlace }

/-- A child of fourteen who keeps running away from school with an older group. The parents live with the child, can care for the child and refuse the placement the expert team
proposes. -/
def witness : Case :=
  { childAtRisk := true, teamProposes := true, parentsConsent := false, parentsAbsentOrPrevented := false, entrusted := false,
    inParentalCare := true }

/-- If the body finds that the best interest asks for the placement and the parents are not incapable, the cantonal law lets it place the child against their will; the family law
leaves that to the court. -/
theorem conflict (hb : bestInterest.Holds witness) (hi : ¬ incapable.Holds witness) : GenuineConflict placement consentNeeded := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, hb⟩, ⟨⟨rfl, rfl⟩, ?_⟩, .place, rfl, fun h => Act.noConfusion h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  intro e he h
  cases List.mem_singleton.1 he
  rcases h.1 with h | h
  · exact Bool.noConfusion h
  · exact hi h

/-! ## Controls -/

/-- The family law read so that čl. 147 st. 1 (or čl. 150 st. 1 and 5) is a power of its own: consent is not needed where the best interest asks for the placement. -/
def consentNeededUnlessBestInterest : Norm Case Act :=
  { consentNeeded with
    exceptions := [{ source := familyLaw "čl. 147 st. 2", holds := WithoutConsentCase },
      { source := familyLaw "čl. 147 st. 1, čl. 150 st. 1, 5", holds := fun s => bestInterest.Holds s }] }

theorem no_collision_if_own_power (s : Case) : ¬ Collide placement consentNeededUnlessBestInterest s :=
  fun h => h.2.1.2 _ (List.mem_cons_of_mem _ (List.mem_cons_self _ _)) h.1.1.2.2

/-- In the case of PZ čl. 147 st. 2 both laws allow the placement. -/
theorem no_collision_in_case_of_st_2 (s : Case) (h : WithoutConsentCase s) : ¬ Collide placement consentNeeded s :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.mpr rfl, h⟩

end BihLaw.Findings.Bih3997
