import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0883, cross-check (MH-1158)

Second formalization, written without reading `BihLaw.Findings.Bih0883` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1158 and the texts in
`corpus/canton-10/zakon-o-zdravstvenoj-zastiti/` (Narodne novine Hercegbosanske županije 11/05, 10/22),
`corpus/fbih/zakon-o-zdravstvenoj-zastiti/` (Službene novine Federacije BiH 46/10, 75/13) and
`corpus/fbih/pravilnik-o-specijalizacijama-i-subspecijalizacijama-zdravstvenih-radnika-i-zdravstvenih-saradnika/`
(Službene novine Federacije BiH 75/20, 99/21, 53/26, 84/26).

**The texts.**

* Cantonal čl. 88 st. 3: "Odobrenje za specijalizaciju i subspecijalizaciju izdaje županijsko Ministarstvo na temelju utvrđenog
  plana potrebnih kadrova, kojeg donosi županijsko Ministarstvo na prijedlog zdravstvene ustanove, mišljenja Zavoda za
  zdravstveno osiguranje županije i mišljenje nadležne komore."
* Cantonal čl. 88 st. 1: the worker has passed the professional examination, has worked at least two years in the canton, is
  employed in a health institution or has a private practice or works for a private practitioner, and is under 35; st. 2:
  exceptionally also one over 35, so age does not limit st. 3. Čl. 87 st. 1: workers "s visokim obrazovanjem".
* Federal čl. 154 st. 3: "Odobrenje za specijalizaciju, odnosno subspecijalizaciju daje federalni ministar, na osnovu godišnjeg
  plana potrebnih specijalizacija i subspecijalizacija koji donosi na prijedlog kantonalnih ministarstava zdravstva."; st. 6:
  "Odobrenje iz st. 3. i 4. ovog člana izdaje se rješenjem protiv kojeg nije dopuštena žalba …".
* Federal čl. 154 st. 1: the worker is licensed for independent work, is employed in the institution that awards the
  specialisation or has a private practice or works for a private practitioner, and has a year's experience after the
  professional examination; čl. 153 st. 1: 'sa visokom stručnom spremom'.
* Federal čl. 154 st. 2 and 4: workers not so employed need no annual plan (the federal minister approves them too);
  čl. 159 and 160: foreigners, and citizens who apply personally and pay, have their own procedure. All are outside st. 3.
* Federal čl. 247 st. 4: "Do donošenja posebnog propisa o specijalizacijama zdravstvenih radnika, biće primjenjivane odredbe
  odgovarajućih propisa koji su bili u primjeni na teritoriji Federacije na dan stupanja na snagu ovog zakona."

**The transitional clause.** The cantonal law was in application on 10 August 2010, so čl. 247 st. 4 may have kept čl. 88
alive for a time. It is encoded as an exception to the federal norm. The clause has run out: the federal minister issued the
rulebook on specialisations (75/20, in force 27. 10. 2020; its čl. 48 repeals an earlier one, 62/15 with 26/19). Its čl. 11
st. 1 and čl. 14 st. 4 repeat the federal rule: the plan is the Federal Ministry's and the minister approves by rješenje.

**Reading.** Each article speaks of the approval ('odobrenje') and names one issuer: one approval, not one from each body.
The federal law gives the cantonal ministries a part, the proposal for the annual plan (čl. 154 st. 3 and 5), not the approval.

**The witness.** In 2026 a licensed doctor employed for three years in a hospital in Kanton 10, which awards the
specialisation, applies for it.
-/

namespace BihLaw.Findings.Bih0883CrossCheck

open BihLaw

/-- A health worker's application for the approval of a specialisation or subspecialisation. -/
structure Situation where
  /-- works in Kanton 10 -/
  inCanton10 : Bool
  /-- 'zdravstveni djelatnik' / 'zdravstveni radnik' -/
  healthWorker : Bool
  /-- 'visoko obrazovanje', 'visoka stručna sprema' -/
  higherEducation : Bool
  examPassed : Bool
  /-- 'odobrenje za samostalan rad' (the licence, federal čl. 148) -/
  licensed : Bool
  /-- employed in a health institution, in private practice, or working for a private practitioner -/
  employed : Bool
  /-- where employed by another, the employer is the one awarding the specialisation (federal čl. 154 st. 1) -/
  employerAwards : Bool
  /-- years worked in the canton -/
  yearsInCanton : Nat
  /-- years of professional experience after the examination -/
  yearsAfterExam : Nat
  /-- the special rules on specialisations of federal čl. 247 st. 4 have been issued -/
  specialRulesIssued : Bool
  deriving DecidableEq, Repr

inductive Issuer where
  /-- 'županijsko Ministarstvo' -/
  | cantonalMinistry
  | federalMinister
  deriving DecidableEq, Repr

inductive Plan where
  /-- 'plan potrebnih kadrova', adopted by the cantonal ministry -/
  | cantonalStaffing
  /-- 'godišnji plan potrebnih specijalizacija i subspecijalizacija', adopted by the federal minister -/
  | federalAnnual
  deriving DecidableEq, Repr

/-- The approval: who issues it and on which plan. -/
structure Approval where
  issuer : Issuer
  basis : Plan
  deriving DecidableEq, Repr

def cantonSrc : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o zdravstvenoj zaštiti"
    gazette := "Narodne novine Hercegbosanske županije 11/05, 10/22", article := "čl. 88 st. 3" }

def fbihSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti"
    gazette := "Službene novine Federacije BiH 46/10, 75/13", article }

/-- Cantonal čl. 88 st. 3, for the workers of čl. 87 st. 1 and čl. 88 st. 1 and 2. -/
def cantonApproval : Norm Situation Approval where
  source := cantonSrc
  enacted := 20051228
  scope s := s.inCanton10 = true ∧ s.healthWorker = true ∧ s.higherEducation = true ∧ s.examPassed = true ∧
    s.employed = true ∧ 2 ≤ s.yearsInCanton
  deontic := .duty fun _ c => c.issuer = .cantonalMinistry ∧ c.basis = .cantonalStaffing

/-- Federal čl. 154 st. 3, for the workers of čl. 153 st. 1 and čl. 154 st. 1. Exception: čl. 247 st. 4, the earlier rules
until the special ones are issued. (The federal norm also covers health associates, whom the cantonal one leaves out.) -/
def fbihApproval : Norm Situation Approval where
  source := fbihSrc "čl. 154 st. 3"
  enacted := 20100810
  scope s := s.higherEducation = true ∧ s.examPassed = true ∧ s.licensed = true ∧ s.employed = true ∧
    s.employerAwards = true ∧ 1 ≤ s.yearsAfterExam
  exceptions := [{ source := fbihSrc "čl. 247 st. 4",
                   holds := fun s => s.healthWorker = true ∧ s.specialRulesIssued = false }]
  deontic := .duty fun _ c => c.issuer = .federalMinister ∧ c.basis = .federalAnnual

def hospitalDoctor : Situation :=
  { inCanton10 := true, healthWorker := true, higherEducation := true, examPassed := true, licensed := true, employed := true
    employerAwards := true, yearsInCanton := 3, yearsAfterExam := 3, specialRulesIssued := true }

/-- A hospital doctor in Kanton 10, after the federal rulebook on specialisations: the cantonal law has the cantonal ministry
issue the approval on its own staffing plan, the federal law the federal minister on the federal annual plan. The laws are
of two legal orders and neither yields. -/
theorem conflict : GenuineConflict cantonApproval fbihApproval := by
  refine ⟨hospitalDoctor, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl, by decide⟩,
    ⟨⟨rfl, rfl, rfl, rfl, rfl, by decide⟩, ?_⟩, ?_⟩,
    unsettled_of_order_ne (by simp [cantonApproval, fbihApproval, cantonSrc, fbihSrc]) (fun h => h) (fun h => h)⟩
  · simp [fbihApproval, hospitalDoctor]
  · intro c ⟨⟨h1, _⟩, ⟨h2, _⟩⟩
    have h : Issuer.cantonalMinistry = Issuer.federalMinister := h1.symm.trans h2
    cases h

/-- While čl. 247 st. 4 kept the earlier rules in application there was no collision: the conflict dates from the federal
rules on specialisations. -/
theorem no_clash_before_special_rules (s : Situation) (h : s.specialRulesIssued = false) :
    ¬ Collide cantonApproval fbihApproval s := by
  intro ⟨ha, hb, _⟩
  exact hb.2 _ (List.Mem.head _) ⟨ha.1.2.1, h⟩

end BihLaw.Findings.Bih0883CrossCheck
