import BihLaw.Defeasible

/-!
# BIH-0870, cross-check (MH-3694)

Written from the claim and the articles' text alone, before the first module was opened; what was added
after the comparison is marked.
The framework law fixes the term of the contract of academic staff by the period of election; the canton lets the contract
say otherwise. Framework čl. 63 st. 1 binds the cantonal laws to the framework law.
-/

namespace BihLaw.Findings.Bih0870CrossCheck

open BihLaw

def okvirni (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 59/07, 59/09", article }

def kanton10 (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law
    act := "Zakon o visokom obrazovanju"
    gazette := "Narodne novine Hercegbosanske županije 9/09", article }

/-- čl. 65: 'Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije.' -/
def theologicalExcluded {S : Type} (theological : S → Prop) : Exception S :=
  { source := okvirni "čl. 65 st. 1", holds := theological }

/-- Canton čl. 163: 'Odredbe ovog Zakona ne odnose se na teološke fakultete, visoke teološke škole i teološke akademije.'
Missed in the blind version and added after the comparison; the witness is no such institution. -/
def cantonTheological {S : Type} (theological : S → Prop) : Exception S :=
  { source := kanton10 "čl. 163", holds := theological }

/-- A contract of employment about to be concluded with a member of the academic staff elected under both laws. -/
structure Hiring where
  /-- a theological faculty, college or academy (framework law čl. 65) -/
  theological : Bool
  /-- the law of Kanton 10 governs the institution: čl. 1 'na području Hercegbosanske županije', čl. 2 st. 1, and no
  founders' agreement under čl. 15 st. 5 or 157 st. 6 chooses another law -/
  underCantonalLaw : Bool
  /-- elected by public competition to an academic title (framework čl. 34; canton čl. 75 st. 1, 85 st. 1, 3) -/
  electedAcademicStaff : Bool
  /-- a full professor (framework čl. 33 st. 2; canton čl. 74 st. 2) -/
  fullProfessor : Bool
  /-- years of the period of election, `none` for a permanent title ('trajno') -/
  electionYears : Option Nat

/-- The term the contract gives: years, or `none` for a contract of indefinite duration. -/
abbrev Term := Option Nat

/-- Framework čl. 33 st. 4: 'Akademsko osoblje zaključuje ugovor o radu s visokoškolskom ustanovom na određeno vrijeme, i to
na period na koji je izabran.' Exception, st. 2: 'Redovni profesor zaključuje ugovor o radu na neodređeno vrijeme.' It is
limited here to titles held for a period; the college professor ('trajno', st. 3) has none the rule could mean. -/
def forElectionPeriod : Norm Hiring Term where
  source := okvirni "čl. 33 st. 4"
  scope s := s.electedAcademicStaff = true ∧ s.electionYears ≠ none
  exceptions := [theologicalExcluded fun s => s.theological = true,
    { source := okvirni "čl. 33 st. 2", holds := fun s => s.fullProfessor = true }]
  deontic := .duty fun s c => c = s.electionYears

/-- Canton čl. 75 st. 2: 'Akademsko osoblje zaključuje ugovor o radu s visokoškolskom ustanovom na određeno vrijeme, ako
ugovorom nije drukčije određeno.' The contract may so provide another term or none. Exception, čl. 74 st. 2: 'Redoviti
profesor zaključuje ugovor o radu na neodređeno vrijeme.' -/
def asContractSays : Norm Hiring Term where
  source := kanton10 "čl. 75 st. 2"
  scope s := s.underCantonalLaw = true ∧ s.electedAcademicStaff = true
  exceptions := [{ source := kanton10 "čl. 74 st. 2", holds := fun s => s.fullProfessor = true },
    cantonTheological fun s => s.theological = true]
  deontic := .permission fun _ _ => True

/-- A docent, elected for five years (framework čl. 33 st. 1, canton čl. 74 st. 1 tač. d). -/
def witness : Hiring :=
  { theological := false, underCantonalLaw := true, electedAcademicStaff := true, fullProfessor := false
    electionYears := some 5 }

theorem left_applies : forElectionPeriod.applies witness := by
  refine ⟨by simp [forElectionPeriod, witness], ?_⟩
  simp [forElectionPeriod, theologicalExcluded, witness]

theorem right_applies : asContractSays.applies witness := by
  refine ⟨by simp [asContractSays, witness], ?_⟩
  simp [asContractSays, cantonTheological, witness]

/-- The witness: a docent elected for five years by public competition at an institution under the cantonal law agrees with
it on a contract of indefinite duration. Canton čl. 75 st. 2 lets the contract say so; framework čl. 33 st. 4 asks for five
years. Different legal orders, no clause giving way ('ako ugovorom' yields to the contract, not to a law). -/
theorem conflict : GenuineConflict asContractSays forElectionPeriod := by
  refine ⟨witness, ⟨right_applies, left_applies, none, trivial, ?_⟩, ?_⟩
  · simp [forElectionPeriod, witness]
  · exact unsettled_of_order_ne (by simp [asContractSays, forElectionPeriod, okvirni, kanton10])
      (fun h => h) (fun h => h)

/-- The narrower reading of the canton's proviso: it frees only the length of a fixed term, not the fixed term itself. -/
def onlyLengthFree : Norm Hiring Term :=
  { asContractSays with deontic := .permission fun _ c => c ≠ none }

/-- The conflict stands on that reading too: a contract for two years. -/
theorem conflict_if_only_length_free : GenuineConflict onlyLengthFree forElectionPeriod := by
  refine ⟨witness, ⟨right_applies, left_applies, some 2, by simp, ?_⟩, ?_⟩
  · simp [forElectionPeriod, witness]
  · exact unsettled_of_order_ne (by simp [onlyLengthFree, asContractSays, forElectionPeriod, okvirni, kanton10])
      (fun h => h) (fun h => h)

/-- Control: a full professor falls under neither rule. -/
theorem full_professor_no_collision (s : Hiring) (h : s.fullProfessor = true) :
    ¬ Collide asContractSays forElectionPeriod s := by
  rintro ⟨ha, _⟩
  exact ha.2 { source := kanton10 "čl. 74 st. 2", holds := fun s => s.fullProfessor = true }
    (by simp [asContractSays]) h

end BihLaw.Findings.Bih0870CrossCheck
