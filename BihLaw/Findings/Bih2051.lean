import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2051: the plan a specialisation is approved on: adopted by the cantonal ministry (ZP Zakon o zdravstvenoj zaštiti čl. 84 st. 3) vs by the federal minister (FBiH Zakon o zdravstvenoj zaštiti čl. 154 st. 3)

Kanton Posavski: Zakon o zdravstvenoj zaštiti (Narodne novine Županije Posavske 6/03, 1/13, 13/19, 7/26; the amendments applied
in `corpus/`, not an official consolidation). Federation: Zakon o zdravstvenoj zaštiti (Službene novine Federacije BiH 46/10,
75/13). Formalized in MH-1486, after the plan part of BIH-0883 (Kanton 10).

**What differs.** Both laws have the federal minister give the approval. Both rest it on a plan, and each says in a relative
clause whose plan: 'kojeg donosi županijsko ministarstvo zdravstva na prijedlog nadležne komore' (cantonal), 'koji donosi na
prijedlog kantonalnih ministarstava zdravstva' (federal, the subject being the federal minister).

**One and the same plan** (doubt 1 of the candidate). Cantonal st. 3 says 'plan potrebnih kadrova', the federal text 'godišnji
plan potrebnih specijalizacija i subspecijalizacija'. The cantonal article itself equates them: its st. 2, second sentence,
frees the approvals of st. 2 from 'utvrđivanje godišnjeg plana specijalizacija i subspecijalizacija', in the words of federal
st. 4, and the only plan this law speaks of is that of st. 3. (13/19 čl. 13 copied the sentence from the federal law, so it may
also mean the federal plan; then the cantonal staffing plan is another document, but st. 3 still rests the approval on it.)

**The reading the result rests on** (doubt 2). 'na temelju … plana, kojeg donosi' is read as naming the plan the approval rests
on, not one of several. The rulebook on specialisations (75/20, čl. 11 st. 1–5) shows that the federal order has no second plan:
the cantonal ministry sends a 'prijedlog', the Federal Ministry sets the plan and sends it back 'radi realizacije'. If each
text asked only that its own plan be among the grounds, an approval of what stands in both plans would meet both
(`weak_reading_compatible`); that reading adds an 'also' neither text has.

**Why the cantonal plan is not just the canton's proposal.** That reading is open where a cantonal law only has a plan adopted
(BIH-2052, rejected). Here the approval itself rests on the cantonal plan.

**Transitional clause**, federal čl. 247 st. 4 (earlier regulations apply until a special regulation on specialisations): encoded
on the reading less favourable to the finding, as an exception to čl. 154 st. 3 until then. The regulation has been adopted
(75/20, in force since 27 October 2020), which is a fact of the witness.

**Why no reconciling rule decides.** Two legal orders (`unsettled_of_order_ne`); neither article defers to the other's law. No
priority clause of the Constitution is encoded, as in BIH-0883.

Modelling choices. Left out for both norms alike: persons in none of the three kinds of work (cantonal st. 2, federal st. 2 and
4: no plan needed), requests at the applicant's own cost (federal čl. 160), foreign nationals (cantonal čl. 85, federal čl. 159).
The conditions of each st. 1 stand in its own norm's scope; the cantonal age limit is a condition here and no part of the claim.
-/

namespace BihLaw.Findings.Bih2051

/-- Where the health worker works: the three cases both st. 1 name, and none of them (`other`). -/
inductive Work where
  /-- 'u radnom odnosu u zdravstvenoj ustanovi' -/
  | institution
  /-- 'ima privatnu praksu' -/
  | ownPractice
  /-- works for a health worker of higher education in private practice -/
  | withPractitioner
  | other
  deriving DecidableEq, Repr

/-- A health worker of higher education in Kanton Posavski whose specialisation is being approved. -/
structure Applicant where
  work : Work
  /-- The employing institution or practitioner awards the specialisation ('koja dodjeljuje specijalizaciju', federal). -/
  employerAwards : Bool
  /-- 's položenim stručnim ispitom' (cantonal). -/
  professionalExam : Bool
  /-- 'izdato odobrenje za samostalan rad' (federal). -/
  independentLicence : Bool
  /-- Full years of experience in the profession (cantonal: at least one). -/
  yearsInProfession : Nat
  /-- Full years of them after the professional exam (federal: at least one). -/
  yearsAfterExam : Nat
  /-- Age in full years (cantonal: under 40). -/
  age : Nat
  /-- The special regulation on specialisations of federal čl. 247 st. 4 has been adopted. -/
  regulationAdopted : Bool
  deriving Repr

inductive Body where
  /-- 'županijsko ministarstvo zdravstva' -/
  | cantonalMinistry
  | federalMinister
  deriving DecidableEq, Repr

/-- An approval: who gives it and who adopted the plan it rests on. -/
structure Approval where
  approvedBy : Body
  planBy : Body
  deriving DecidableEq, Repr

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Narodne novine Županije Posavske 6/03, 1/13, 13/19, 7/26", article }

def fbihSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Službene novine Federacije BiH 46/10, 75/13", article }

/-- Cantonal čl. 84 st. 3: "Odobrenje za specijalizaciju i subspecijalizaciju izdaje Federalni ministar zdravstva na temelju
utvrđenog plana potrebnih kadrova, kojeg donosi županijsko ministarstvo zdravstva na prijedlog nadležne komore."

Conditions encoded, from st. 1: "zdravstvenom djelatniku s položenim stručnim ispitom, najmanje jednom godinom radnog iskustva
u struci, koji je u radnom odnosu u zdravstvenoj ustanovi ili ima privatnu praksu ili radi kod zdravstvenog djelatnika visoke
stručne spreme privatne prakse, a mlađi je od 40 godina." -/
def cantonalPlan : Norm Applicant Approval :=
  { source := cantonSrc "čl. 84 st. 3"
    enacted := 20031211
    scope := fun a => a.professionalExam = true ∧ 1 ≤ a.yearsInProfession ∧ a.work ≠ .other ∧ a.age < 40
    deontic := .duty fun _ x => x.approvedBy = .federalMinister ∧ x.planBy = .cantonalMinistry }

/-- Federal čl. 247 st. 4: "Do donošenja posebnog propisa o specijalizacijama zdravstvenih radnika, biće primjenjivane odredbe
odgovarajućih propisa koji su bili u primjeni na teritoriji Federacije na dan stupanja na snagu ovog zakona." -/
def transition : Exception Applicant :=
  { source := fbihSrc "čl. 247 st. 4"
    holds := fun a => a.regulationAdopted = false }

/-- Federal čl. 154 st. 3: "Odobrenje za specijalizaciju, odnosno subspecijalizaciju daje federalni ministar, na osnovu
godišnjeg plana potrebnih specijalizacija i subspecijalizacija koji donosi na prijedlog kantonalnih ministarstava zdravstva."

Conditions encoded, from st. 1: "koji ima izdato odobrenje za samostalan rad, te koji je u radnom odnosu u zdravstvenoj ustanovi
koja dodjeljuje specijalizaciju ili ima privatnu praksu ili radi kod zdravstvenog radnika visoke stručne spreme privatne prakse
koji dodjeljuje specijalizaciju i koji ima najmanje godinu dana radnog iskustva u struci nakon položenog stručnog ispita". -/
def federalPlan : Norm Applicant Approval :=
  { source := fbihSrc "čl. 154 st. 3"
    enacted := 20100810
    scope := fun a => a.independentLicence = true ∧ a.professionalExam = true ∧ 1 ≤ a.yearsAfterExam ∧
      (a.work = .ownPractice ∨ ((a.work = .institution ∨ a.work = .withPractitioner) ∧ a.employerAwards = true))
    exceptions := [transition]
    deontic := .duty fun _ x => x.approvedBy = .federalMinister ∧ x.planBy = .federalMinister }

/-- Witness: a doctor of 32 employed at the Dom zdravlja Orašje, with exam, licence and four years of experience, in 2026. -/
def witness : Applicant :=
  { work := .institution, employerAwards := true, professionalExam := true, independentLicence := true,
    yearsInProfession := 4, yearsAfterExam := 4, age := 32, regulationAdopted := true }

/-- No approval rests on a plan adopted by both. -/
theorem clash (a : Applicant) : Deontic.Clash cantonalPlan.deontic federalPlan.deontic a := by
  intro x ⟨⟨_, h1⟩, ⟨_, h2⟩⟩
  rw [h1] at h2
  exact Body.noConfusion h2

theorem collide : Collide cantonalPlan federalPlan witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, by decide, by decide⟩,
    ⟨⟨rfl, rfl, by decide, Or.inr ⟨Or.inl rfl, rfl⟩⟩, ?_⟩, clash witness⟩
  intro e he h
  simp only [federalPlan, List.mem_singleton] at he
  subst he
  exact Bool.noConfusion h

/-- The witness in words: a doctor of 32, employed at a health institution in Orašje that awards them a specialisation, with the
exam, a licence and four years of experience, is given the approval by the federal minister in 2026. Under cantonal čl. 84 st. 3
it rests on the plan the cantonal ministry adopts on the chamber's proposal; under federal čl. 154 st. 3 on the plan the federal
minister adopts on the cantonal ministries' proposal. Both st. 1 are met. Two legal orders, neither yields. -/
theorem conflict : GenuineConflict cantonalPlan federalPlan :=
  ⟨witness, collide, unsettled_of_order_ne (by simp [cantonalPlan, federalPlan, cantonSrc, fbihSrc])
    (fun h => h) (fun h => h)⟩

/-- Before the special regulation nothing collides, on the reading of čl. 247 st. 4 encoded. -/
theorem no_collision_before_regulation (a : Applicant) (h : a.regulationAdopted = false) :
    ¬ Collide cantonalPlan federalPlan a :=
  not_collide_of_defeated_right ⟨transition, List.mem_singleton.mpr rfl, h⟩

/-- A worker in none of the three kinds of work (approved without a plan in both laws) is outside. -/
theorem no_collision_without_plan (a : Applicant) (h : a.work = .other) : ¬ Collide cantonalPlan federalPlan a :=
  fun hc => hc.1.1.2.2.1 h

/-- The reading not taken: each text asks only that its plan be among the grounds. `p b` says that the approval rests on the
plan adopted by `b`; then an approval of what stands in both plans meets both texts. -/
theorem weak_reading_compatible : ∃ p : Body → Prop, p .cantonalMinistry ∧ p .federalMinister :=
  ⟨fun _ => True, trivial, trivial⟩

end BihLaw.Findings.Bih2051
