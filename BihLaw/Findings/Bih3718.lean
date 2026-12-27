import BihLaw.Defeasible

/-!
# BIH-3718: a six-month trainee contract for less complex work: three months (Zakon o radu u Kantonu Sarajevo čl. 2) vs any term up to a year (FBiH Zakon o radu čl. 32 st. 3)

Formalized in MH-2460.

* KS čl. 2: 'Ugovor o radu sa pripravnikom poslodavac zaključuje, ako Zakonom nije drugačije određeno, na vrijeme od: - tri mjeseca za pripravnike sa SSS, odnosno III i
  IV stepenom stručne spreme, a radi se o manje složenim poslovima za koje se praktična znanja mogu steći u kraćem roku, - šest mjeseci do godinu dana za pripravnike
  sa SSS, … a radi se o složenim poslovima … što u svakom konkretnom slučaju … procjenjuje poslodavac.' Čl. 15 tač. 1 fines a contract 'duže od zakonom predviđenog'.
* FBiH čl. 32 st. 3: 'Ugovor o radu sa pripravnikom zaključuje se na određeno vrijeme, a najduže godinu dana, ako zakonom nije drugačije određeno.' St. 2 says who a
  trainee is: a person with finished secondary or higher school 'koje prvi put zasniva radni odnos u tom zanimanju, a koje je prema zakonu, obavezno položiti stručni
  ispit ili mu je za rad u zanimanju potrebno prethodno radno iskustvo.'

**Two clauses that give way.** Neither is written as `yields`; each is proved as a control.
* The federal 'zakonom' is read as another law of the Federation. Where the same law lets a canton provide otherwise it says 'propis kantona', beside 'zakon' (čl. 33, 40,
  81) or alone (čl. 53 st. 6, 63); čl. 32 does not. An inference: a cantonal law is a law too, and if the clause takes it in, the three months
  prevail (`settled_if_clause_reaches_canton`).
* The cantonal 'Zakonom' (capital letter: perhaps the federal law) asks for a law that provides otherwise. The federal article lays down no term for this case, only a
  ceiling, and three months lie under it. If the ceiling were enough, the canton would give way (`settled_if_canton_yields`).

**Open term.** Whether the work is 'manje složeni' and can be learned 'u kraćem roku' is for the employer to assess; the theorem takes it as a hypothesis.

**Does the cantonal law still govern?** Open, and no theorem decides it. It carries out the FBiH law 43/99, which 26/16 čl. 183 ended. For its survival: 26/16
čl. 181 has the cantons adopt 'odnosno uskladiti' their regulations and ends none; no act list that was read shows a repeal (some issues were not checked), and the
canton's labour ministry lists the law. Against: its basis is gone. Every norm of it here takes `governs`; with `false` nothing collides (`no_conflict_if_ended`).

**Priority.** Two legal orders: neither *posterior* nor *specialis* orders them.
-/

namespace BihLaw.Findings.Bih3718

open BihLaw

/-- A person about to sign a trainee contract. -/
structure Case where
  /-- Finished secondary school, III or IV degree. -/
  secondarySchool : Bool
  /-- Finished higher school or faculty, VI or VII degree. -/
  higherSchool : Bool
  /-- Enters employment in this occupation for the first time. -/
  firstInOccupation : Bool
  /-- Must by law pass a professional exam. -/
  examByLaw : Bool
  /-- Needs previous work experience for the occupation. -/
  experienceNeeded : Bool

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o radu u Kantonu Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 19/00", article := article }

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o radu",
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24", article := article }

/-- FBiH čl. 32 st. 2: who is a trainee. -/
def Trainee (s : Case) : Prop :=
  (s.secondarySchool = true ∨ s.higherSchool = true) ∧ s.firstInOccupation = true ∧ (s.examByLaw = true ∨ s.experienceNeeded = true)

/-- The kind of work of KS čl. 2, first dash. -/
def simpleWork : OpenTerm Case :=
  { term := "manje složenim poslovima za koje se praktična znanja mogu steći u kraćem roku"
    source := cantonal "čl. 2 st. 1"
    decidedBy := "the employer, under control of the labour inspector and the court"
    why := "the law gives no measure of complexity and leaves the assessment to the employer in each case" }

/-- KS čl. 2, first dash. Conditions: a trainee, secondary education, less complex work. Compliant: a term of three months. In force 22. 9. 2000. -/
def threeMonths (governs : Bool) : Norm Case Nat :=
  { source := cantonal "čl. 2 st. 1"
    enacted := 20000922
    scope := fun s => governs = true ∧ Trainee s ∧ s.secondarySchool = true ∧ simpleWork.Holds s
    deontic := .duty fun _ months => months = 3 }

/-- FBiH čl. 32 st. 3. Condition: a trainee. Allowed: any fixed term up to twelve months. -/
def upToAYear : Norm Case Nat :=
  { source := federal "čl. 32 st. 3"
    enacted := 20160414
    scope := Trainee
    deontic := .permission fun _ months => 0 < months ∧ months ≤ 12 }

/-- Secondary school, first job in the occupation, experience needed. -/
def graduate : Case :=
  { secondarySchool := true, higherSchool := false, firstInOccupation := true, examByLaw := false, experienceNeeded := true }

theorem graduate_trainee : Trainee graduate := ⟨Or.inl rfl, rfl, Or.inr rfl⟩

theorem collide (h : simpleWork.Holds graduate) : Collide upToAYear (threeMonths true) graduate :=
  ⟨Norm.applies_of_no_exceptions rfl graduate_trainee, Norm.applies_of_no_exceptions rfl ⟨rfl, graduate_trainee, rfl, h⟩,
    6, ⟨by decide, by decide⟩, fun h => absurd (show (6 : Nat) = 3 from h) (by decide)⟩

/-- The witness in words: an employer in Sarajevo and a person with a secondary school diploma, in the first job in the occupation, agree on a trainee contract of six
months for work of low complexity. The federal law allows six months; the cantonal law lays down three. -/
theorem conflict (h : simpleWork.Holds graduate) : GenuineConflict upToAYear (threeMonths true) :=
  ⟨graduate, collide h, unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- KS čl. 2 read as a ceiling (čl. 15 fines only a longer term). -/
def atMostThree : Norm Case Nat :=
  { threeMonths true with deontic := .duty fun _ months => 0 < months ∧ months ≤ 3 }

theorem conflict_if_ceiling (h : simpleWork.Holds graduate) : GenuineConflict upToAYear atMostThree :=
  ⟨graduate, ⟨Norm.applies_of_no_exceptions rfl graduate_trainee, Norm.applies_of_no_exceptions rfl ⟨rfl, graduate_trainee, rfl, h⟩,
      6, ⟨by decide, by decide⟩, fun h => absurd (show 0 < (6 : Nat) ∧ 6 ≤ 3 from h).2 (by decide)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- The federal article if 'ako zakonom nije drugačije određeno' took in a cantonal law. -/
def yieldingToCanton : Norm Case Nat :=
  { upToAYear with yields := fun src => src.jurisdiction = .canton "Sarajevo" ∧ src.rank = .law }

/-- The cantonal article if the federal ceiling counted as providing otherwise. -/
def yieldingToFederation : Norm Case Nat :=
  { threeMonths true with yields := fun src => src.jurisdiction = .fbih ∧ src.rank = .law }

/-- Reading not taken: the federal clause reaches cantonal laws, and the three months prevail. -/
theorem settled_if_clause_reaches_canton : Settled (threeMonths true) yieldingToCanton := by
  refine ⟨⟨.express, rfl, Or.inl ⟨rfl, rfl⟩⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Jurisdiction.noConfusion hp.1
  | posterior => exact Jurisdiction.noConfusion hp.1
  | superior =>
    rcases hp.1 with h | h | h
    · exact Jurisdiction.noConfusion h.1
    · exact Jurisdiction.noConfusion h.1
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

/-- Reading not taken: the cantonal clause gives way to the federal ceiling, and the year prevails. -/
theorem settled_if_canton_yields : Settled upToAYear yieldingToFederation := by
  refine ⟨⟨.express, rfl, Or.inl ⟨rfl, rfl⟩⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Jurisdiction.noConfusion hp.1
  | posterior => exact Jurisdiction.noConfusion hp.1
  | superior =>
    rcases hp.1 with h | h | h
    · exact Jurisdiction.noConfusion h.1
    · exact Jurisdiction.noConfusion h.1
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

/-- If the cantonal law ended with the federal law 43/99, nothing collides. -/
theorem no_conflict_if_ended : ¬ GenuineConflict upToAYear (threeMonths false) :=
  fun ⟨_, h, _⟩ => Bool.false_ne_true h.2.1.1.1

end BihLaw.Findings.Bih3718
