import BihLaw.Defeasible

/-!
# BIH-2057, cross-check (MH-1821)

Second formalization, written without reading `BihLaw.Findings.Bih2057` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1821 and the text in `corpus/`.

**The rulebook**, čl. 12 st. 2: "Specijalizacija se može odobriti zdravstvenom saradniku koji ima najmanje godinu dana radnog
iskustva u struci, u zdravstvenoj ustanovi, odnosno privatnoj praksi i položen stručni ispit, koji organizira zdravstvena
ustanova." St. 1, on health workers, says "nakon položenog stručnog ispita"; st. 2 does not. So for an associate the year and
the examination are two separate conditions in any order; čl. 14 st. 3 g) asks for proof of the year "u skladu sa st. (1) i
(2) člana 12.", keeping the difference.

**The law**, čl. 154 st. 1: "Specijalizacija se može odobriti zdravstvenom radniku i zdravstvenom saradniku koji ima izdato
odobrenje za samostalan rad, te koji je u radnom odnosu u zdravstvenoj ustanovi koja dodjeljuje specijalizaciju ili ima
privatnu praksu ili radi kod zdravstvenog radnika visoke stručne spreme privatne prakse koji dodjeljuje specijalizaciju i
koji ima najmanje godinu dana radnog iskustva u struci nakon položenog stručnog ispita." It names the associates itself and
states who may be granted a specialisation, so granting it to others is unlawful.

**Other ways the law gives**, exceptions below: st. 2 (persons not so employed, for the needs of ministries, faculties and
others), čl. 159 (foreign nationals), čl. 160 (a citizen's own request at own cost, with proof of a finished health faculty
and of "godini dana radnog staža u struci", not said to be after the examination). An associate has not completed health
education (čl. 141 st. 1), so čl. 160 does not reach them in any case.
-/

namespace BihLaw.Findings.Bih2057CrossCheck

open BihLaw

def pravilnik (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Pravilnik o specijalizacijama i subspecijalizacijama zdravstvenih radnika i zdravstvenih saradnika"
    gazette := "Službene novine Federacije BiH 75/20, 99/21, 53/26, 84/26"
    article }

def zakon (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o zdravstvenoj zaštiti"
    gazette := "Službene novine Federacije BiH 46/10, 75/13"
    article }

/-- Where the candidate works. -/
inductive Employer where
  /-- a health institution, or a private practice, that awards the specialisation -/
  | healthProvider
  /-- a ministry, administrative body, health faculty, research or medicines company, insurance institute (čl. 154 st. 2) -/
  | otherBody
  deriving DecidableEq, Repr

/-- A request to approve a specialisation. -/
structure Situation where
  /-- 'zdravstveni saradnik' of the rulebook's čl. 1 st. 3; otherwise a 'zdravstveni radnik' -/
  associate : Bool
  employer : Employer
  /-- 'izdato odobrenje za samostalan rad' -/
  licence : Bool
  /-- 'položen stručni ispit' (for an associate organised by a health institution) -/
  examPassed : Bool
  /-- months of work in the profession, in a health institution or private practice, before the examination -/
  monthsBefore : Nat
  /-- the same after the examination -/
  monthsAfter : Nat
  /-- the specialisation is within the annual plan (law čl. 154 st. 3, rulebook čl. 11 st. 1) -/
  inPlan : Bool
  /-- the documents of the rulebook's čl. 14 st. 3 (award after a public advertisement, diploma, certificates) -/
  documented : Bool
  /-- a foreign national (law čl. 159) -/
  foreigner : Bool
  /-- the citizen's own request, at own cost, with a finished health faculty (law čl. 160) -/
  ownCostHealthGraduate : Bool
  deriving DecidableEq, Repr

inductive Conduct where
  | approve
  | refuse
  deriving DecidableEq, Repr

/-- Čl. 12 st. 2 with čl. 11 st. 1 and čl. 14: an associate with a year of work in the profession, whenever it was, and the
examination passed. The specialisation may be approved. (The cases without a plan, čl. 11 st. 6, are those of čl. 154
st. 2 of the law, which st. 3 of the article covers.) -/
def associateMayBeApproved : Norm Situation Conduct where
  source := pravilnik "čl. 12 st. 2"
  enacted := 20201027
  scope s := s.associate = true ∧ 12 ≤ s.monthsBefore + s.monthsAfter ∧ s.examPassed = true ∧
    s.inPlan = true ∧ s.documented = true
  deontic := .permission fun _ c => c = .approve

def forOtherBodies : Exception Situation where
  source := zakon "čl. 154 st. 2"
  holds s := s.employer = .otherBody

def foreignNational : Exception Situation where
  source := zakon "čl. 159 st. 1"
  holds s := s.foreigner = true

def ownRequest : Exception Situation where
  source := zakon "čl. 160 st. 1"
  holds s := s.ownCostHealthGraduate = true

/-- Čl. 154 st. 1: health workers and associates alike. Approval only with a licence, employment with the provider and at least
a year of work in the profession after the examination. -/
def yearAfterExam : Norm Situation Conduct where
  source := zakon "čl. 154 st. 1"
  enacted := 20100810
  scope _ := True
  exceptions := [forOtherBodies, foreignNational, ownRequest]
  deontic := .duty fun s c => c = .approve →
    s.licence = true ∧ s.employer = .healthProvider ∧ s.examPassed = true ∧ 12 ≤ s.monthsAfter

/-- A psychologist employed in a hospital, with the licence the law asks for, worked there for 14 months and then passed the
professional examination; the request is made the next month. All else is in order. -/
def witness : Situation := ⟨true, .healthProvider, true, true, 14, 0, true, true, false, false⟩

theorem no_exception {s : Situation} (h1 : s.employer = .healthProvider) (h2 : s.foreigner = false)
    (h3 : s.ownCostHealthGraduate = false) :
    ∀ e ∈ [forOtherBodies, foreignNational, ownRequest], ¬ e.holds s := by
  intro e he hs
  simp only [List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl
  · have h : s.employer = .otherBody := hs
    rw [h1] at h; cases h
  · have h : s.foreigner = true := hs
    rw [h2] at h; cases h
  · have h : s.ownCostHealthGraduate = true := hs
    rw [h3] at h; cases h

/-- The rulebook lets the minister approve the specialisation of the psychologist of `witness`; the law does not, since no
year of work follows the examination. A bylaw against its law is not settled. -/
theorem conflict : GenuineConflict associateMayBeApproved yearAfterExam :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, rfl, rfl, rfl⟩,
      ⟨trivial, no_exception rfl rfl rfl⟩,
      .approve, rfl, fun hc => absurd (hc rfl).2.2.2 (by decide)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The order of the year and the examination is the cause: with the licence and a year after the examination nothing
collides. -/
theorem no_collision_with_year_after {s : Situation} (hl : s.licence = true) (he : s.employer = .healthProvider)
    (hy : 12 ≤ s.monthsAfter) : ¬ Collide associateMayBeApproved yearAfterExam s :=
  fun ⟨hp, _, _, _, hn⟩ => hn fun _ => ⟨hl, he, hp.1.2.2.1, hy⟩

end BihLaw.Findings.Bih2057CrossCheck
