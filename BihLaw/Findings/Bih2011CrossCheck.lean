import BihLaw.Defeasible

/-!
# BIH-2011, cross-check (MH-1781)

Written from the claim and the articles, before the first module was opened.

* Rulebook 34/21 čl. 5 st. 2: an employer with more than 30 workers may do the safety work itself if it employs a
  worker with secondary education (IV, technical) and five years in safety work, or a degree and one year.
* Law 79/20 čl. 34 st. 4 with čl. 3 st. 1 tač. f: whoever the employer entrusts with the professional safety work is
  a "radnik za zaštitu na radu" and must have passed the professional examination.

**Reading.** Čl. 5 st. 2 does not mention the examination. That it allows the work without one, and does not merely
leave the law's condition standing beside its own, follows for the worker with secondary education: only a graduate
may take the examination (rulebook 83/21 čl. 6 st. 1), so if it were required the first alternative of čl. 5 st. 2
would allow nobody. The witness is therefore such a worker. Čl. 8 st. 2 of the rulebook asks for the examination
only at employers with jobs with increased risk. The law does not: čl. 3 st. 1 tač. f defines the worker by the
work entrusted, and čl. 34 st. 4 binds every worker so defined. The narrower reading is a control below.
-/

namespace BihLaw.Findings.Bih2011CrossCheck

open BihLaw

/-- Levels of education the articles name. -/
inductive Education where
  | secondaryIV
  | higherVI
  | degreeVII
  deriving DecidableEq

/-- An employer and the worker of its own to whom it could entrust the safety work. -/
structure Case where
  workers : Nat
  /-- Jobs with increased risk exist at the employer. -/
  increasedRisk : Bool
  education : Education
  /-- The education is technical. -/
  technical : Bool
  /-- The degree is technical or in another science that suits the employer's activity. -/
  suitsActivity : Bool
  /-- Years of work in safety at work. -/
  safetyYears : Nat
  /-- Years of work in the profession. -/
  professionYears : Nat
  examPassed : Bool
  /-- The worker has been released from the examination under rulebook 83/21 čl. 6 st. 2. -/
  released : Bool

/-- Whether the employer does the safety work itself through that worker. -/
inductive Conduct where
  | entrustsWorker
  | doesNot
  deriving DecidableEq

def rulebookSource : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Pravilnik o načinu i uvjetima obavljanja poslova zaštite na radu kod poslodavca"
    gazette := "Službene novine Federacije BiH 34/21", article := "čl. 5 st. 2" }

def lawSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti na radu"
    gazette := "Službene novine Federacije BiH 79/20", article := "čl. 34 st. 4; čl. 3 st. 1 tač. f" }

/-- The worker of čl. 5 st. 2: "ima najmanje srednju stručnu spremu - IV stepen tehničkog usmjerenja i najmanje pet
godina radnog iskustva na poslovima zaštite na radu ili … visoku stručnu spremu - VII stepen … iz grupacije
tehničkih ili drugih nauka koje odgovaraju djelatnosti poslodavca, sa najmanje jednom godinom radnog iskustva u
struci". Every level of `Education` is at least IV. -/
def Qualified (k : Case) : Prop :=
  (k.technical = true ∧ 5 ≤ k.safetyYears) ∨
    (k.education = .degreeVII ∧ k.suitsActivity = true ∧ 1 ≤ k.professionYears)

/-- Rulebook čl. 5 st. 2: "U djelatnostima iz stava (1) ovog člana poslodavac može da obavlja poslove zaštite na radu
sam ako ima više od 30 radnika, te ukoliko ima zaposlenog najmanje jednog radnika koji ima …". St. 1 covers every
activity ("kao i u drugim djelatnostima") where no jobs with increased risk exist; čl. 8 governs the others. St. 3
(one more such worker for each further 500) concerns the number only. In force 1. 5. 2021. -/
def a : Norm Case Conduct :=
  { source := rulebookSource
    enacted := 20210501
    scope := fun k => 30 < k.workers ∧ k.increasedRisk = false ∧ Qualified k
    deontic := .permission fun _ c => c = .entrustsWorker }

/-- Law čl. 34 st. 6 lets the minister lay down when "određena lica mogu biti oslobođena obaveze polaganja stručnog
ispita". Rulebook 83/21 čl. 6 st. 2 does: graduates of st. 1 and the persons of čl. 5 st. 2 (at least VI, technical,
found in the work at an employer with increased risk), with five years in safety work before that rulebook. -/
def release : Exception Case :=
  { source :=
      { jurisdiction := .fbih, rank := .bylaw
        act := "Pravilnik o uvjetima koje moraju ispunjavati radnici za zaštitu na radu, programu, sadržaju, načinu i troškovima polaganja stručnog ispita"
        gazette := "Službene novine Federacije BiH 83/21, 78/23", article := "čl. 6 st. 2" }
    holds := fun k => k.released = true ∧ k.education ≠ .secondaryIV ∧ 5 ≤ k.safetyYears }

/-- Law čl. 34 st. 4: "Radnik za zaštitu na radu mora biti odgovarajuće osposobljen i imati položen stručni ispit
koji se odnosi na sigurnost i zaštitu zdravlja na radu"; čl. 3 st. 1 tač. f: "radnik za zaštitu na radu je lice
kojem poslodavac povjeri izvršavanje stručnih poslova sigurnosti i zaštite zdravlja na radu". It binds every
employer that has workers, so entrusting the work to a worker without the examination is unlawful. The other half,
suitable training, is left out: the rulebook says nothing against it. In force 7. 11. 2020. -/
def b : Norm Case Conduct :=
  { source := lawSource
    enacted := 20201107
    scope := fun k => 1 ≤ k.workers
    exceptions := [release]
    deontic := .duty fun k c => c = .entrustsWorker → k.examPassed = true }

/-- A wholesaler with 40 workers and no jobs with increased risk, whose technician (secondary education, IV) has done
safety work for six years and has not passed the examination. -/
def witness : Case :=
  { workers := 40, increasedRisk := false, education := .secondaryIV, technical := true, suitsActivity := false,
    safetyYears := 6, professionYears := 6, examPassed := false, released := false }

theorem unsettled : ¬ Settled a b ∧ ¬ Settled b a :=
  unsettled_of_rank_ne (by simp [a, b, rulebookSource, lawSource]) (fun h => h) (fun h => h)

/-- **BIH-2011.** Čl. 5 st. 2 of the rulebook lets the wholesaler do the safety work itself through the technician.
By čl. 3 st. 1 tač. f of the law the technician is then its worker for safety at work, who by čl. 34 st. 4 must have
passed the examination. The technician has not and, being no graduate, can neither take it nor be released from it. -/
theorem conflict : GenuineConflict a b := by
  refine ⟨witness, ⟨?_, ?_, .entrustsWorker, rfl, ?_⟩, unsettled⟩
  · simp [Norm.applies, a, Qualified, witness]
  · simp [Norm.applies, b, release, witness]
  · intro h; exact absurd (h rfl) (by decide)

/-- Control: with the examination passed nothing collides. -/
theorem no_collision_if_passed (k : Case) (h : k.examPassed = true) : ¬ Collide a b k := by
  intro ⟨_, _, c, _, hn⟩
  exact hn fun _ => h

/-- Čl. 34 st. 4 read as a rule for the workers appointed under čl. 34 st. 1 only (jobs with increased risk),
against the definition in čl. 3 st. 1 tač. f. -/
def bNarrow : Norm Case Conduct :=
  { b with scope := fun k => 1 ≤ k.workers ∧ k.increasedRisk = true }

/-- Control: on that reading the two provisions govern different employers. -/
theorem no_collision_if_art34_only (k : Case) : ¬ Collide a bNarrow k := by
  intro ⟨ha, hb, _⟩
  have h1 := ha.1.2.1
  have h2 := hb.1.2
  rw [h1] at h2
  cases h2

end BihLaw.Findings.Bih2011CrossCheck
