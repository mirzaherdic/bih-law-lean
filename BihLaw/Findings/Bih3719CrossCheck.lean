import BihLaw.Defeasible

/-!
# BIH-3719, second formalization (MH-2542)

Written from the claim and the articles alone. Zakon o radu u Kantonu Sarajevo čl. 4 st. 3 lets a trainee who failed the exam again conclude a
new fixed-term contract "u svojstvu pripravnika", with the same or another employer. The federal Zakon o radu čl. 32 st. 2 counts as a trainee
only a person who enters employment in that occupation for the first time.

Readings, each with a control:

* **Čl. 32 limits who may be taken on as a trainee.** St. 1 allows a contract "sa pripravnikom", st. 2 says who that is, and čl. 171 st. 1
  tač. 11 fines the employer who "zaključi ugovor o radu s pripravnikom … suprotno članu 32." An inference from the three together; if st. 2
  only defined a word and forbade nothing, nothing would collide: `no_collision_if_only_a_definition`.
* **The new contract is in the same occupation.** The exam that was failed is the one for it. In another occupation the person is a trainee
  again and nothing collides: `no_collision_in_new_occupation`.
* **The first traineeship was employment** (cantonal čl. 4 st. 2: "zaključio ugovor o radu"), so the new one is not the first.
* **The clause of čl. 32 st. 3** ("ako zakonom nije drugačije određeno") is about the term of the contract, not about who is a trainee. The
  clause of čl. 1 ("ako drugim zakonom … nije drugačije određeno") does not reach a cantonal law, which the federal law calls "propis kantona"
  (čl. 33, 40 st. 1, 53 st. 6, 63 st. 1, 81) and orders to be aligned with it (čl. 181). An inference; the other reading is
  `settled_if_cantonal_law_is_another_law`.
* **Čl. 33** leaves to a cantonal regulation whether a professional exam is taken, not who may be a trainee.
* The cantonal law carries out the federal law 43/99, which 26/16 čl. 183 ended. No text ends the cantonal law; it is read as in force.
-/

namespace BihLaw.Findings.Bih3719CrossCheck

/-- A person whom an employer may take on. -/
structure Situation where
  /-- The employment is in Kanton Sarajevo. -/
  inKantonSarajevo : Bool
  /-- Has completed secondary, post-secondary or university education. -/
  educated : Bool
  /-- The occupation needs a professional exam by law, or earlier work experience. -/
  examOrExperienceNeeded : Bool
  /-- The person has been employed in this occupation before. -/
  employedInOccupationBefore : Bool
  /-- The person was a trainee, failed the exam, and did not pass the repeated exam within three months (cantonal čl. 4 st. 2). -/
  failedRepeatedExam : Bool
  deriving Repr, DecidableEq

/-- What the employer and the person conclude. -/
inductive Conduct where
  /-- A fixed-term contract of employment as a trainee. -/
  | traineeContract
  /-- A contract of employment not as a trainee. -/
  | ordinaryContract
  /-- No contract. -/
  | nothing
  deriving Repr, DecidableEq

def cantonArt (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o radu u Kantonu Sarajevo"
    gazette := "Službene novine Kantona Sarajevo 19/00", article }

def fedArt (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o radu"
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24", article }

/-- Cantonal law čl. 4 st. 3: "Pripravnik koji ne položi pripravnički ispit u smislu prethodnog stava, može u svojstvu pripravnika sa istim ili
drugim poslodavcem zaključiti novi ugovor o radu na određeno vrijeme." -/
def newTraineeContract : Norm Situation Conduct :=
  { source := cantonArt "čl. 4 st. 3"
    scope := fun s => s.inKantonSarajevo = true ∧ s.failedRepeatedExam = true
    deontic := .permission fun _ c => c = .traineeContract }

/-- Federal law čl. 32 st. 2: "Pripravnikom se smatra lice sa završenom srednjom ili višom školom, odnosno fakultetom koje prvi put zasniva radni
odnos u tom zanimanju, a koje je prema zakonu, obavezno položiti stručni ispit ili mu je za rad u zanimanju potrebno prethodno radno iskustvo." -/
def IsTrainee (s : Situation) : Prop :=
  s.educated = true ∧ s.employedInOccupationBefore = false ∧ s.examOrExperienceNeeded = true

/-- Federal law čl. 32 st. 1 to 3 with čl. 171 st. 1 tač. 11 ("zaključi ugovor o radu s pripravnikom … suprotno članu 32. ovog zakona"): a contract
as a trainee is concluded only with a trainee. It governs every contract of employment. -/
def onlyFirstEmployment : Norm Situation Conduct :=
  { source := fedArt "čl. 32 st. 2"
    scope := fun _ => True
    deontic := .duty fun s c => c = .traineeContract → IsTrainee s }

/-- A person with secondary education was employed in Sarajevo as a trainee, failed the exam and the repeated exam, and is offered a new trainee
contract in the same occupation by another employer. -/
def witness : Situation :=
  { inKantonSarajevo := true, educated := true, examOrExperienceNeeded := true, employedInOccupationBefore := true
    failedRepeatedExam := true }

theorem collide : Collide newTraineeContract onlyFirstEmployment witness :=
  ⟨⟨by simp [newTraineeContract, witness], by simp [newTraineeContract]⟩,
    ⟨trivial, by simp [onlyFirstEmployment]⟩, .traineeContract, rfl, fun h => by
      have h' : IsTrainee witness := h rfl
      simp [IsTrainee, witness] at h'⟩

/-- The person of `witness` failed twice, so the canton allows a new contract as a trainee. The person has already been employed in the occupation,
so under the federal definition is no trainee, and the employer who takes them on as one acts contrary to čl. 32. The laws are of two legal
orders and no clause orders them. -/
theorem conflict : GenuineConflict newTraineeContract onlyFirstEmployment :=
  ⟨witness, collide,
    unsettled_of_order_ne (by simp [newTraineeContract, onlyFirstEmployment, cantonArt, fedArt]) (fun h => h) (fun h => h)⟩

/-- Control: in an occupation the person has not worked in, the federal conditions can be met and nothing collides. -/
theorem no_collision_in_new_occupation (s : Situation) (h₁ : s.employedInOccupationBefore = false) (h₂ : s.educated = true)
    (h₃ : s.examOrExperienceNeeded = true) : ¬ Collide newTraineeContract onlyFirstEmployment s :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => ⟨h₂, h₁, h₃⟩

/-- Control: if čl. 32 st. 2 only defined a word and forbade no contract, nothing would collide. -/
theorem no_collision_if_only_a_definition (s : Situation) :
    ¬ Collide newTraineeContract { onlyFirstEmployment with deontic := .duty fun _ _ => True } s :=
  fun ⟨_, _, _, _, hn⟩ => hn trivial

/-- Control: if a cantonal law were "drugi zakon" in čl. 1 of the federal law, the federal norm would give way. -/
theorem settled_if_cantonal_law_is_another_law :
    Settled newTraineeContract { onlyFirstEmployment with yields := fun src => src.jurisdiction = .canton "Sarajevo" } := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β <;> simp [PrevailsBy, SameOrder, StateConstitutionOver, newTraineeContract, onlyFirstEmployment, cantonArt, fedArt] at hp

end BihLaw.Findings.Bih3719CrossCheck
