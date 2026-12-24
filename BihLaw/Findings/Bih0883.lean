import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0883: approval of a health worker's specialisation: issued by the cantonal ministry on the plan it adopts (HBŽ Zakon o zdravstvenoj zaštiti čl. 88 st. 3) vs given by the federal minister on the annual plan he adopts (FBiH Zakon o zdravstvenoj zaštiti čl. 154 st. 3)

Kanton 10 (Hercegbosanska županija): Zakon o zdravstvenoj zaštiti (Narodne novine Hercegbosanske županije 11/05, 10/22;
11/05 with 10/22 applied in `corpus/`, not an official consolidation). Federation: Zakon o zdravstvenoj zaštiti (Službene
novine Federacije BiH 46/10, 75/13; 75/13 replaces only čl. 53). Formalized in MH-829.

Dates. Cantonal čl. 88 is the text of 11/05 (in force 28 December 2005, čl. 141), untouched by 10/22. Federal čl. 154 and
247 are the text of 46/10 (in force 10 August 2010, čl. 249).

Why both texts govern the case. Both regulate the approval of a specialisation or subspecialisation of a health worker with
higher education (cantonal čl. 87 st. 1, federal čl. 153 st. 1) who is employed in a health institution, has a private
practice or works for a private practitioner. Cantonal čl. 87 st. 3 leaves the branches, duration and programme to the
federal minister, but not the approval; federal čl. 154 st. 3 and 5 leave the cantonal ministry the proposal for the annual
plan, but not the approval.

The transitional clause, federal čl. 247 st. 4: 'Do donošenja posebnog propisa o specijalizacijama zdravstvenih radnika,
biće primjenjivane odredbe odgovarajućih propisa koji su bili u primjeni na teritoriji Federacije na dan stupanja na snagu
ovog zakona.' Two readings (`Reading`):
* `suspends`: until the special regulation is adopted, the earlier regulations govern specialisations altogether, the
  approving body included; čl. 154 st. 3 waits. Encoded as an exception to it while no regulation is adopted.
* `rulesOnly`: the clause bridges only the matters the special regulation is to settle (čl. 153 st. 2, čl. 155 st. 2:
  branches, programme, criteria, course of the training); the law's own rule on who approves applies from the start.
The regulation has been adopted: the federal minister's rulebook on specialisations, Službene novine Federacije BiH 75/20, in
force since 27 October 2020 (in `corpus/` since MH-1159, after this module was written). Its adoption
is a fact of the situation (`regulationAdopted`), true in the witness: `conflict` is proved for both readings on a case
after its adoption, and `conflict_before_regulation` shows that on `rulesOnly` it also holds before. If no regulation has
been adopted and `suspends` is right, nothing collides yet (`no_collision_suspended`). Stated in `explanation`.

Why no reconciling rule decides. Two legal orders (`unsettled_of_order_ne`); neither article defers to the other's law. No
priority clause of the Constitution is encoded, as in BIH-0458 and BIH-0460.

Modelling choices.
* Situation: a domestic health worker with higher education in Kanton 10 who seeks approval through the employer or as a
  practitioner. Left out, for both norms alike: requests at the applicant's own cost (federal čl. 160), foreign nationals
  (cantonal čl. 89, federal čl. 159) and federal čl. 154 st. 2 (persons in no such employment, approved without a plan).
* The two st. 1 differ in their conditions (two years of work in the canton and an age limit; a licence and one year after
  the professional exam). Each stands in its own norm's `scope`; the witness meets both.
* Conduct: who approves, and who adopts the plan it rests on. The clash is over the approval already; `plans_clash` shows
  the plan too is given to two bodies.
-/

namespace BihLaw.Findings.Bih0883

open BihLaw

/-- Where the health worker works. -/
inductive Work where
  /-- 'u radnom odnosu u zdravstvenoj ustanovi' -/
  | institution
  /-- 'ima privatnu praksu' -/
  | ownPractice
  /-- works for a health worker of higher education in private practice -/
  | withPractitioner
  /-- none of these -/
  | other
  deriving DecidableEq, Repr

/-- A health worker of higher education in Kanton 10 for whom a specialisation or subspecialisation is sought. -/
structure Applicant where
  work : Work
  /-- The employing institution or practitioner awards the specialisation ('koja dodjeljuje specijalizaciju', federal). -/
  employerAwards : Bool
  /-- 's. položenim stručnim ispitom' (cantonal). -/
  professionalExam : Bool
  /-- 'izdato odobrenje za samostalan rad' (federal). -/
  independentLicence : Bool
  /-- Full years worked on the canton's territory (cantonal: at least two). -/
  yearsInCanton : Nat
  /-- Full years of experience after the professional exam (federal: at least one). -/
  yearsAfterExam : Nat
  /-- Age in full years (cantonal: under 35). -/
  age : Nat
  /-- Admitted by way of exception although older (cantonal čl. 88 st. 2). -/
  admittedOlder : Bool
  /-- The special regulation on specialisations of federal čl. 247 st. 4 has been adopted. -/
  regulationAdopted : Bool
  deriving Repr

/-- The authorities. -/
inductive Body where
  /-- 'županijsko Ministarstvo' (of health). -/
  | cantonalMinistry
  | federalMinister
  deriving DecidableEq, Repr

/-- An approval: who gives it and who adopted the plan it rests on. -/
structure Approval where
  approvedBy : Body
  planBy : Body
  deriving DecidableEq, Repr

/-- Two readings of federal čl. 247 st. 4 (see the module's head). -/
inductive Reading where
  | suspends
  | rulesOnly
  deriving DecidableEq, Repr

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Narodne novine Hercegbosanske županije 11/05, 10/22", article }

def fbihSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Službene novine Federacije BiH 46/10, 75/13", article }

/-- Cantonal čl. 88 st. 3: "Odobrenje za specijalizaciju i subspecijalizaciju izdaje županijsko Ministarstvo na temelju
utvrđenog plana potrebnih kadrova, kojeg donosi županijsko Ministarstvo na prijedlog zdravstvene ustanove, …" (read with
st. 1: "… zdravstvenom djelatniku s. položenim stručnim ispitom, koji je radio najmanje dvije godine na prostoru Županije,
koji je u radnom odnosu u zdravstvenoj ustanovi ili ima privatnu praksu, ili radi kod zdravstvenog djelatnika visoke
stručne spreme u privatnoj praksi, mlađi od 35 godina", and st. 2: "Iznimno, zdravstvenom djelatniku koji ima više od 35
godina života može se odobriti specijalizacija.").

Conditions encoded: those of st. 1, the age limit lifted by st. 2. Compliant: the cantonal ministry approves, on the plan it
adopts. -/
def cantonalApproval : Norm Applicant Approval :=
  { source := cantonSrc "čl. 88 st. 3"
    enacted := 20051228
    scope := fun a => a.professionalExam = true ∧ 2 ≤ a.yearsInCanton ∧ a.work ≠ .other ∧
      (a.age < 35 ∨ a.admittedOlder = true)
    deontic := .duty fun _ x => x.approvedBy = .cantonalMinistry ∧ x.planBy = .cantonalMinistry }

/-- Federal čl. 247 st. 4 on the reading that it suspends čl. 154 st. 3 until the special regulation is adopted. -/
def transition : Exception Applicant :=
  { source := fbihSrc "čl. 247 st. 4"
    holds := fun a => a.regulationAdopted = false }

/-- The exceptions of federal čl. 154 st. 3 on a reading of čl. 247 st. 4. -/
def Reading.exceptions : Reading → List (Exception Applicant)
  | .suspends => [transition]
  | .rulesOnly => []

/-- Federal čl. 154 st. 3: "Odobrenje za specijalizaciju, odnosno subspecijalizaciju daje federalni ministar, na osnovu
godišnjeg plana potrebnih specijalizacija i subspecijalizacija koji donosi na prijedlog kantonalnih ministarstava
zdravstva." (read with st. 1: "… koji ima izdato odobrenje za samostalan rad, te koji je u radnom odnosu u zdravstvenoj
ustanovi koja dodjeljuje specijalizaciju ili ima privatnu praksu ili radi kod zdravstvenog radnika visoke stručne spreme
privatne prakse koji dodjeljuje specijalizaciju i koji ima najmanje godinu dana radnog iskustva u struci nakon položenog
stručnog ispita").

Conditions encoded: those of st. 1. Exception: čl. 247 st. 4 on `Reading.suspends`. Compliant: the federal minister approves,
on the plan he adopts. -/
def federalApproval (r : Reading) : Norm Applicant Approval :=
  { source := fbihSrc "čl. 154 st. 3"
    enacted := 20100810
    scope := fun a => a.independentLicence = true ∧ 1 ≤ a.yearsAfterExam ∧
      (a.work = .ownPractice ∨ ((a.work = .institution ∨ a.work = .withPractitioner) ∧ a.employerAwards = true))
    exceptions := r.exceptions
    deontic := .duty fun _ x => x.approvedBy = .federalMinister ∧ x.planBy = .federalMinister }

/-- Witness: a doctor of a dom zdravlja, 30 years old, with the exam, the licence and three years of work in the canton, the
special regulation having been adopted. -/
def witness : Applicant :=
  { work := .institution, employerAwards := true, professionalExam := true, independentLicence := true,
    yearsInCanton := 3, yearsAfterExam := 3, age := 30, admittedOlder := false, regulationAdopted := true }

/-- The two approvals exclude each other. -/
theorem clash (r : Reading) (a : Applicant) :
    Deontic.Clash cantonalApproval.deontic (federalApproval r).deontic a := by
  intro x ⟨⟨h1, _⟩, ⟨h2, _⟩⟩
  rw [h1] at h2
  exact Body.noConfusion h2

/-- The plan is given to two bodies too. -/
theorem plans_clash (x : Approval) : ¬ (x.planBy = .cantonalMinistry ∧ x.planBy = .federalMinister) := by
  intro ⟨h1, h2⟩
  rw [h1] at h2
  exact Body.noConfusion h2

theorem collide (r : Reading) : Collide cantonalApproval (federalApproval r) witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, by decide, Or.inl (by decide)⟩,
    ⟨⟨rfl, by decide, Or.inr ⟨Or.inl rfl, rfl⟩⟩, ?_⟩, clash r witness⟩
  cases r with
  | suspends =>
    intro e he h
    simp only [federalApproval, Reading.exceptions, List.mem_singleton] at he
    subst he
    exact Bool.noConfusion h
  | rulesOnly => intro e he; cases he

/-- The witness in words: a doctor of medicine employed at a dom zdravlja in Kanton 10, aged 30, with the professional exam,
a licence and three years of work in the canton, seeks a specialisation the dom zdravlja awards, after the special
regulation on specialisations has been adopted. Cantonal čl. 88 st. 3 has the cantonal ministry issue the approval, on the
staffing plan it adopts; federal čl. 154 st. 3 has the federal minister give it, by rješenje (st. 6), on the annual plan he
adopts. One approval is given by one authority. Two legal orders, neither yields: no reconciling rule decides. It holds on
both readings of the transitional čl. 247 st. 4. -/
theorem conflict (r : Reading) : GenuineConflict cantonalApproval (federalApproval r) :=
  ⟨witness, collide r, unsettled_of_order_ne (by simp [cantonalApproval, federalApproval, cantonSrc, fbihSrc])
    (fun h => h) (fun h => h)⟩

/-- On the reading that čl. 247 st. 4 leaves the approving body to čl. 154, the collision does not wait for the regulation. -/
theorem conflict_before_regulation :
    Collide cantonalApproval (federalApproval .rulesOnly) { witness with regulationAdopted := false } :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, by decide, Or.inl (by decide)⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, Or.inr ⟨Or.inl rfl, rfl⟩⟩, clash _ _⟩

/-- On the other reading nothing collides while no regulation has been adopted. -/
theorem no_collision_suspended (a : Applicant) (h : a.regulationAdopted = false) :
    ¬ Collide cantonalApproval (federalApproval .suspends) a :=
  not_collide_of_defeated_right ⟨transition, List.mem_singleton.mpr rfl, h⟩

/-- Control: a health worker with less than two years of work in the canton is outside the cantonal norm. -/
theorem no_collision_new_to_canton (r : Reading) (a : Applicant) (h : a.yearsInCanton < 2) :
    ¬ Collide cantonalApproval (federalApproval r) a := by
  intro ⟨⟨⟨_, hy, _⟩, _⟩, _⟩
  omega

end BihLaw.Findings.Bih0883
