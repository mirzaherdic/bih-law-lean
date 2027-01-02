import BihLaw.Defeasible

/-!
# BIH-4481, cross-check (MH-3973)

Second formalization, made from the claim and the articles alone. A parent lives alone with three
children in Zapadnohercegovački kanton; the other parent lives elsewhere. Whether the supplement for
the third child is given turns on whether the two were once married.
-/

namespace BihLaw.Findings.Bih4481CrossCheck

/-- How the two parents stand to each other. -/
inductive Tie where
  | married
  | divorced
  | neverMarried
  deriving DecidableEq

/-- A request for the supplement for the third or a later child. Residence in the canton is counted
in months before the request; 0 = none. -/
structure Claim where
  citizen : Bool
  /-- the child is the third or a later one and is under seven (čl. 13 st. 1, 2) -/
  thirdChildUnder7 : Bool
  tie : Tie
  /-- the decision of a court or guardianship body entrusts the child to the applicant, with whom it
  lives -/
  entrusted : Bool
  applicantMonths : Nat
  otherMonths : Nat
  /-- a parent with less than three years proves that no such right was used elsewhere (st. 2) -/
  shorterStayProof : Bool
  /-- the three children live in one household with the applicant in the canton -/
  childrenWithApplicant : Bool
  /-- the other parent lives in that household too -/
  otherInHousehold : Bool
  /-- the first or second child left the household for a reason of st. 3 -/
  elderLeftJustified : Bool
  /-- the child is placed with a foster family or in an institution at the canton's cost -/
  placed : Bool

def cantonLaw : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law
    act := "Zakon o zaštiti obitelji s djecom"
    gazette := "Narodne novine Županije Zapadnohercegovačke 22/22, 14/23, 2/25"
    article := "čl. 15 st. 1 tač. a, b" }

def discriminationLaw : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o zabrani diskriminacije"
    gazette := "Službeni glasnik BiH 59/09, 66/16"
    article := "čl. 2 st. 1, 2, čl. 6 tač. c" }

/-- Čl. 15 st. 1 tač. a with st. 2: both parents have residence in the canton for three years before
the request; one of them may have a shorter one with the proof. -/
def residenceOfBoth (s : Claim) : Prop :=
  (36 ≤ s.applicantMonths ∧ 36 ≤ s.otherMonths) ∨
    (s.shorterStayProof = true ∧ 1 ≤ s.applicantMonths ∧ 1 ≤ s.otherMonths ∧
      (36 ≤ s.applicantMonths ∨ 36 ≤ s.otherMonths))

/-- Čl. 15 st. 1 tač. b with st. 3: the children live 'u zajedničkom kućanstvu s roditeljima'. -/
def householdOfBoth (s : Claim) : Prop :=
  s.otherInHousehold = true ∧ (s.childrenWithApplicant = true ∨ s.elderLeftJustified = true)

/-- The same two conditions asked of the applicant alone, as st. 4 has them. -/
def applicantAlone (s : Claim) : Prop :=
  36 ≤ s.applicantMonths ∧ (s.childrenWithApplicant = true ∨ s.elderLeftJustified = true)

/-- Čl. 15 st. 4: 'Iznimno od stavka (1) točke a) i b) …, u slučaju razvoda braka roditelja, uvjet
prebivališta u Županiji, odnosno zajedničkog kućanstva, traži se samo za roditelja kojem je odlukom
suda ili tijela skrbništva povjerena skrb nad djetetom i s kojim dijete živi'. -/
def divorceExc : Exception Claim :=
  { source := { cantonLaw with article := "čl. 15 st. 4" }
    holds := fun s => s.tie = .divorced ∧ s.entrusted = true ∧ applicantAlone s ∧ s.placed = false }

/-- Čl. 15 st. 1: 'da roditelji djeteta … imaju prebivalište na području Županije najmanje tri godine'
(a), 'da prvo, drugo i dijete za koje se podnosi zahtjev žive u zajedničkom kućanstvu s roditeljima na
području Županije' (b), no placement (c). Where one of them fails the centre refuses. Exceptions
st. 2 and 3 are in the two conditions they loosen, st. 4 stands apart.
Conduct: whether the supplement is given. -/
def bothParentsNeeded : Norm Claim Bool :=
  { source := cantonLaw
    scope := fun s => s.citizen = true ∧ 1 ≤ s.applicantMonths ∧ s.thirdChildUnder7 = true ∧
      ¬ (residenceOfBoth s ∧ householdOfBoth s ∧ s.placed = false)
    exceptions := [divorceExc]
    deontic := .duty fun _ given => given = false }

/-- 'objektivna i razumna opravdanost' (čl. 5). -/
def justification : OpenTerm Claim :=
  { term := "zasnovane na objektivnoj i razumnoj opravdanosti"
    source := { discriminationLaw with article := "čl. 5" }
    decidedBy := "the court in a proceeding under čl. 12 of the law, or the body that decides on the supplement"
    why := "Whether a lone parent may be treated worse than a divorced one because they were never married needs a judgment on the aim and the proportion; čl. 5 tač. g names favouring marriage under the family laws, and no text says whether that covers this supplement." }

/-- Čl. 5: 'Zakonske mjere i radnje neće se smatrati diskriminacijskim … ako su zasnovane na objektivnoj
i razumnoj opravdanosti.' -/
def justifiedExc : Exception Claim :=
  { source := justification.source, holds := justification.Holds }

/-- 'svaka druga okolnost' (čl. 2 st. 1). The blind version read never having been married as such a circumstance
without more; since the list does not name marital status, it is an open term, as in the first module. -/
def ground : OpenTerm Claim :=
  { term := "svaka druga okolnost koja ima za svrhu ili posljedicu da bilo kojem licu onemogući ili ugrožava priznavanje, uživanje ili ostvarivanje na ravnopravnoj osnovi, prava i sloboda"
    source := discriminationLaw
    decidedBy := "the court in a proceeding under čl. 12 of the law"
    why := "The list of grounds is open and does not name marital or family status." }

/-- The same claim of a parent who was divorced instead. -/
def asDivorced (s : Claim) : Claim := { s with tie := .divorced }

/-- Čl. 2 st. 1: 'svako različito postupanje uključujući svako isključivanje, ograničavanje …', on the
named grounds 'kao i svaka druga okolnost koja ima za … posljedicu da bilo kojem licu onemogući … na
ravnopravnoj osnovi' a right (`ground`). It binds 'sve javne
organe' (čl. 2 st. 2), those of the cantons, in 'socijalne naknade' (čl. 6 tač. c). It governs a
parent who was never married and who would have the supplement if divorced, everything else
unchanged; then the like treatment is to give it. -/
def equalTreatment : Norm Claim Bool :=
  { source := discriminationLaw
    scope := fun s => s.tie = .neverMarried ∧ s.citizen = true ∧ s.thirdChildUnder7 = true ∧
      divorceExc.holds (asDivorced s) ∧ ground.Holds s
    exceptions := [justifiedExc]
    deontic := .duty fun _ given => given = true }

/-- A mother from Posušje with three children, the youngest two years old; she has always lived
there, the children are entrusted to her by a court (Porodični zakon FBiH čl. 142 st. 2 has it decide
for all parents who live apart) and live with her. Their father, whom she never married,
lives in Zagreb. -/
def witness : Claim :=
  { citizen := true, thirdChildUnder7 := true, tie := .neverMarried, entrusted := true
    applicantMonths := 360, otherMonths := 0, shorterStayProof := false
    childrenWithApplicant := true, otherInHousehold := false, elderLeftJustified := false
    placed := false }

theorem refused : bothParentsNeeded.applies witness := by
  refine ⟨⟨rfl, by decide, rfl, fun h => absurd h.2.1.1 (by simp [witness])⟩, ?_⟩
  intro e he
  simp only [bothParentsNeeded, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  intro h
  exact absurd h.1 (by simp [witness])

/-- A divorced mother in the same position is not refused. -/
theorem divorced_not_refused : ¬ bothParentsNeeded.applies (asDivorced witness) :=
  Norm.not_applies_of_defeated
    ⟨divorceExc, by simp [bothParentsNeeded], rfl, rfl, ⟨by decide, Or.inl rfl⟩, rfl⟩

/-- **If** never having been married is a ground and the difference has no objective and reasonable justification, the centre must refuse her
under the canton's law and must give the supplement under the state's. -/
theorem conflict (hg : ground.Holds witness) (h : ¬ justification.Holds witness) :
    GenuineConflict bothParentsNeeded equalTreatment := by
  refine ⟨witness, ⟨refused, ⟨⟨rfl, rfl, rfl, ⟨rfl, rfl, ⟨by decide, Or.inl rfl⟩, rfl⟩, hg⟩, ?_⟩, ?_⟩, ?_⟩
  · intro e he
    simp only [equalTreatment, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    exact h
  · intro c ⟨h1, h2⟩
    have h1' : c = false := h1
    have h2' : c = true := h2
    rw [h1'] at h2'
    cases h2'
  · exact unsettled_of_order_ne
      (by simp [bothParentsNeeded, equalTreatment, cantonLaw, discriminationLaw]) id id

/-! ## Controls -/

/-- With a justification (čl. 5) nothing collides. -/
theorem no_collision_if_justified (s : Claim) (h : justification.Holds s) :
    ¬ GenuineConflictAt bothParentsNeeded equalTreatment s :=
  not_genuine_of_defeated (Or.inr ⟨justifiedExc, by simp [equalTreatment], h⟩)

/-- Čl. 15 st. 4 applied by analogy to parents who were never married. -/
def analogyExc : Exception Claim :=
  { source := divorceExc.source, holds := fun s => divorceExc.holds (asDivorced s) }

/-- Under that analogy nothing would collide. Not taken: the paragraph is an exception and names the
divorce alone. -/
theorem no_collision_by_analogy (s : Claim) :
    ¬ Collide { bothParentsNeeded with exceptions := [analogyExc] } equalTreatment s := by
  intro ⟨ha, hb, _⟩
  exact ha.2 analogyExc (List.mem_cons_self _ _) hb.1.2.2.2.1

end BihLaw.Findings.Bih4481CrossCheck
