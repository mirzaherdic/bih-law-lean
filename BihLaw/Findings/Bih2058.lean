import BihLaw.Defeasible

/-!
# BIH-2058: a specialisation in medical physics recognised without training or examination (FBiH Pravilnik o specijalizacijama 75/20 čl. 45b st. 1) vs the title of specialist after training and examination (FBiH Zakon o zdravstvenoj zaštiti čl. 157 st. 1, 158)

* Rulebook (75/20, 99/21, 53/26, 84/26) čl. 45b st. 1 (inserted by 99/21; only the Serbian text was read): 'Изузетно од одредби овог правилника, специјализација из
  медицинске физике може се признати здравственом сараднику инжињеру физике … и електроинжињеру …, који испуњава сљедеће услове: a) седам година
  радног искуства у здравственој установи на пословима медицинске физике и b) да је квалифициран да обавља послове специјалисте медицинске
  физике, … у складу са Законом о радијацијској и нуклеарној сигурности у Босни и Херцеговини'.
* Law (46/10, 75/13) čl. 157 st. 1: 'Nakon uspješno završenog specijalističkog, odnosno subspecijalističkog staža kandidat polaže specijalistički odnosno
  subspecijalistički ispit pred ispitnom komisijom i stiče pravo na naziv specijaliste određene specijalnosti'.
* Law čl. 158 st. 1, 3: the minister may recognise training 'obavljen u inostranstvu' and an examination passed abroad.

Formalized in MH-1487.

**What is recognised.** Čl. 45b recognises the 'специјализација' and does not name the title. It is read as giving the standing of a specialist because:
(1) čl. 45c st. 1 keeps the older decisions on qualification valid 'у смислу права и обавеза из радног односа', yet st. 2 obliges their holders to
apply for the recognition too, so the recognition gives more than the right to do the work; (2) the rulebook uses the words so elsewhere: čl. 43 st. 2 tač. b speaks
of a 'specijalista medicinske fizike kojem je priznata specijalizacija' with experience 'u zvanju specijaliste'; (3) it is made 'изузетно од одредби
овог правилника', the provisions on training, examination and title (čl. 36). If it gave only employment rights, nothing would collide
(`no_collision_employmentOnly`).

**The law's way as the only one.** Čl. 157 st. 1 ties the title to training and examination. The law lets the minister recognise what was done abroad (čl. 158) and
postgraduate study towards a subspecialisation (čl. 156, not the case here); čl. 153 st. 2 and 155 st. 2, which empower the minister to issue the rulebook, name no recognition of work in
place of training. The exception in čl. 45b is one from the rulebook, and a rulebook cannot make one from the law.

**Text.** Čl. 1 of 99/21 and čl. 45a have not been found (MH-1186). The state regulator's rulebook under which the qualification is given (Službeni glasnik BiH 13/11) is not
in the corpus; the claim uses only that čl. 45b asks for its decision.

**Priority.** A bylaw against its law: the law prevails, which does not settle the pair.
-/

namespace BihLaw.Findings.Bih2058

open BihLaw

/-- A person for whom the standing of specialist in medical physics is asked. -/
structure Candidate where
  /-- a health associate, engineer of physics or electrical engineer, with the degree čl. 45b asks for -/
  engineer : Bool
  /-- years of work in a health institution on medical physics -/
  years : Nat
  /-- decisions of the state regulator on the qualification in the three fields (čl. 45b st. 1 tač. b) -/
  qualified : Bool
  /-- completed the specialist training: in the Federation, or abroad and recognised under law čl. 158 st. 1 (corrected in MH-1821) -/
  trained : Bool
  /-- passed the specialist examination before the commission -/
  examined : Bool
  /-- training done and examination passed abroad, recognised under law čl. 158 -/
  foreignRecognised : Bool
  deriving Repr

inductive Reading where
  /-- The recognition gives the standing of a specialist. -/
  | specialist
  /-- It gives only the right to do the work, as the older decisions of čl. 45c st. 1. -/
  | employmentOnly
  deriving DecidableEq, Repr

/-- What the minister's decision gives. -/
inductive Decision where
  | nothing
  | employmentRights
  | specialistStanding
  deriving DecidableEq, Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti", gazette := "Službene novine Federacije BiH 46/10, 75/13", article }

/-- Rulebook čl. 45b st. 1. Conditions: the profession and degree; seven years of work; the qualification. Allowed: recognition, on the reading `r`. -/
def recognition (r : Reading) : Norm Candidate Decision :=
  { source :=
      { jurisdiction := .fbih, rank := .bylaw
        act := "Pravilnik o specijalizacijama i subspecijalizacijama zdravstvenih radnika i zdravstvenih saradnika"
        gazette := "Službene novine Federacije BiH 75/20, 99/21, 53/26, 84/26", article := "čl. 45b st. 1" }
    enacted := 20211216
    scope := fun c => c.engineer = true ∧ 7 ≤ c.years ∧ c.qualified = true
    deontic := .permission fun _ d => d = match r with
      | .specialist => .specialistStanding
      | .employmentOnly => .employmentRights }

/-- Law čl. 158 st. 1 and 3: training and examination abroad, recognised by the minister. -/
def abroad : Exception Candidate :=
  { source := lawSrc "čl. 158 st. 1, 3", holds := fun c => c.foreignRecognised = true }

/-- Law čl. 157 st. 1: every candidate. Compliant: the standing of specialist only after the training and the examination. -/
def trainingAndExam : Norm Candidate Decision :=
  { source := lawSrc "čl. 157 st. 1"
    enacted := 20100810
    scope := fun _ => True
    exceptions := [abroad]
    deontic := .duty fun c d => d = .specialistStanding → c.trained = true ∧ c.examined = true }

/-- An engineer of physics with eight years in medical physics at a clinical centre and the regulator's decisions, without specialist training. -/
def witness : Candidate :=
  { engineer := true, years := 8, qualified := true, trained := false, examined := false, foreignRecognised := false }

theorem law_applies : trainingAndExam.applies witness := by
  refine ⟨trivial, ?_⟩
  intro e he h
  cases List.mem_singleton.1 he
  exact Bool.noConfusion h

theorem recognition_applies (r : Reading) : (recognition r).applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, rfl⟩

/-- **BIH-2058.** The minister may, under the rulebook, recognise the engineer's specialisation on work and qualification alone; under the law the
standing of a specialist comes only after the training and the examination, and nothing was done abroad. -/
theorem conflict : GenuineConflict (recognition .specialist) trainingAndExam :=
  ⟨witness, ⟨recognition_applies _, law_applies, .specialistStanding, rfl, fun h => Bool.noConfusion (h rfl).1⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The law is the norm to apply there. -/
theorem law_prevails : Prevails trainingAndExam (recognition .specialist) witness :=
  (superior_beats_posterior (a := trainingAndExam) (b := recognition .specialist) rfl (by decide) (fun h => h) (fun h => h)
    law_applies (recognition_applies _)).2

/-- Control: if the recognition gave only employment rights, nothing would collide. -/
theorem no_collision_employmentOnly (c : Candidate) : ¬ Collide (recognition .employmentOnly) trainingAndExam c := by
  rintro ⟨_, _, d, hp, hn⟩
  exact hn fun h => Decision.noConfusion (Eq.trans (Eq.symm hp) h)

/-- Control: training and examination abroad, recognised under čl. 158, are outside the law's rule. -/
theorem no_collision_abroad (r : Reading) (c : Candidate) (h : c.foreignRecognised = true) : ¬ Collide (recognition r) trainingAndExam c :=
  not_collide_of_defeated_right ⟨abroad, List.mem_singleton.2 rfl, h⟩

end BihLaw.Findings.Bih2058
