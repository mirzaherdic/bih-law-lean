import BihLaw.Defeasible

/-!
# BIH-3978, blind cross-check (MH-3717)

Who pays the transport of a pupil with developmental difficulties who is enrolled outside the school area: Zakon o
osnovnom odgoju i obrazovanju (Službeni glasnik Unsko-sanskog kantona 19/23, 20/24, 5/26) čl. 107 against Pedagoški
standardi i normativi za osnovno obrazovanje (20/24) čl. 50 st. 2.
-/

namespace BihLaw.Findings.Bih3978CrossCheck

structure Pupil where
  /-- A pupil of a primary school in the canton. -/
  primaryPupil : Bool
  /-- Metres between home and the school attended. -/
  distance : Nat
  /-- Enrolled in a school outside the school area ('izvan školskog područja'; čl. 18). -/
  outsideArea : Bool
  /-- A pupil 'sa teškoćama u razvoju'. -/
  developmentalDifficulties : Bool
  /-- 'veće probleme sa kretanjem ili … veće onesposobljenje' (čl. 107 st. 3). -/
  graverImpairment : Bool

/-- What the founder does about this pupil's transport. -/
structure Founder where
  organises : Bool
  pays : Bool

def lawSrc (article : String) : Source where
  jurisdiction := .canton "Unsko-sanski"
  rank := .law
  act := "Zakon o osnovnom odgoju i obrazovanju"
  gazette := "Službeni glasnik Unsko-sanskog kantona 19/23, 20/24, 5/26"
  article := article

def standardsSrc : Source where
  jurisdiction := .canton "Unsko-sanski"
  rank := .bylaw
  act := "Pedagoški standardi i normativi za osnovno obrazovanje"
  gazette := "Službeni glasnik Unsko-sanskog kantona 20/24"
  article := "čl. 50 st. 2"

/-- čl. 107 st. 3: 'Ako učenik ima veće probleme sa kretanjem ili ima veće onesposobljenje, škola će osigurati sredstva za
prijevoz neovisno o udaljenosti između kuće i škole.' It names the distance, not the school area; it is granted here in
full, as an exception that gives such a pupil paid transport in every school. -/
def graver : Exception Pupil where
  source := lawSrc "čl. 107 st. 3"
  holds p := p.graverImpairment = true

/-- čl. 107 st. 2: 'Ako se učenik iz stava (1) ovog člana upiše u školu izvan školskog područja, osnivač nije dužan snositi
troškove prijevoza učenika.' The pupil of st. 1: 'Učenici osnovne škole koji stanuju na udaljenosti više od tri
kilometra od škole koju pohađaju'. The founder may leave the costs unpaid. In force 26. 9. 2023 (19/23, čl. 170); the
three kilometres are of 5/26. -/
def needNotPay : Norm Pupil Founder where
  source := lawSrc "čl. 107 st. 2"
  enacted := 20230926
  scope p := p.primaryPupil = true ∧ 3000 < p.distance ∧ p.outsideArea = true
  exceptions := [graver]
  deontic := .permission fun _ c => c.pays = false

/-- čl. 50 st. 2: 'Za učenike sa teškoćama u razvoju besplatan prijevoz organizira i potrebna sredstva osigurava osnivač,
neovisno od njihovog mjesta stanovanja i škole koju pohađaju.' In force 19. 6. 2024 (čl. 83). The words 'u skladu sa
Zakonom o osnovnom odgoju i obrazovanju' stand in st. 1, on the other pupils, so no `yields` is set. -/
def mustPay : Norm Pupil Founder where
  source := standardsSrc
  enacted := 20240619
  scope p := p.primaryPupil = true ∧ p.developmentalDifficulties = true
  deontic := .duty fun _ c => c.organises = true ∧ c.pays = true

/-- A pupil with developmental difficulties but no graver trouble in moving, five kilometres from a school outside the
school area (the minister let the child attend it, čl. 18 st. 5). -/
def witness : Pupil := ⟨true, 5000, true, true, false⟩

theorem collide : Collide needNotPay mustPay witness := by
  refine ⟨⟨⟨rfl, by decide, rfl⟩, ?_⟩, ⟨⟨rfl, rfl⟩, ?_⟩, ⟨false, false⟩, rfl, ?_⟩
  · simp [needNotPay, graver, witness]
  · simp [mustPay]
  · intro h; cases h.2

/-- The law lets the founder leave the costs of the witness pupil unpaid; the Government's standards order the founder
to pay them whatever the school. -/
theorem conflict : GenuineConflict needNotPay mustPay :=
  ⟨witness, collide, unsettled_of_rank_ne (by simp [needNotPay, mustPay, lawSrc, standardsSrc])
    (fun h => h) (fun h => h)⟩

/-- The law is the rule to apply. -/
theorem law_prevails : Prevails needNotPay mustPay witness :=
  (superior_beats_posterior (a := needNotPay) (b := mustPay) rfl
    (show Rank.Above .law .bylaw by decide)
    (fun h => h) (fun h => h) collide.1 collide.2.1).2

/-- Control: a pupil with the graver impairment of čl. 107 st. 3 is outside the collision. -/
theorem no_collision_if_graver (p : Pupil) (h : p.graverImpairment = true) : ¬ Collide needNotPay mustPay p :=
  not_collide_of_defeated_left ⟨graver, by simp [needNotPay], h⟩

/-- The reading not taken: st. 2 only lifts the duty that st. 1 would give and leaves other acts free to order the
payment. Then it asks nothing of the founder and permits nothing against the standards. -/
def onlyLiftsSt1 : Norm Pupil Founder := { needNotPay with deontic := .duty fun _ _ => True }

/-- Control: on that reading nothing collides. It is not taken because st. 2 speaks of the costs of the pupil's transport
as such, not of the right in st. 1, and the standards are a bylaw that carries out this law (čl. 38). -/
theorem no_conflict_if_only_lifts_st1 : ¬ GenuineConflict onlyLiftsSt1 mustPay := by
  intro ⟨_, ⟨_, _, h⟩, _⟩
  exact h ⟨true, true⟩ ⟨trivial, rfl, rfl⟩

/-- Added after the comparison. The law's čl. 37 st. 1: 'Osnivač škole osigurava sredstva potrebna za osnivanje i rad škole u
skladu sa Pedagoškim standardima i normativima.' Read as reaching pupils' transport too, the law itself would let the
standards say what the founder pays. -/
def fundsByStandards : Exception Pupil where
  source := lawSrc "čl. 37 st. 1"
  holds p := p.developmentalDifficulties = true

/-- Control: on that reading nothing collides. It is not taken: čl. 37 st. 1 is on the founding and work of the school, and
čl. 107 st. 2 is the law's own rule on the costs of this transport. -/
theorem no_conflict_if_standards_set_the_funds :
    ¬ GenuineConflict { needNotPay with exceptions := [graver, fundsByStandards] } mustPay := by
  intro ⟨_, h, _⟩
  exact not_collide_of_defeated_left ⟨fundsByStandards, by simp, h.2.1.1.2⟩ h

end BihLaw.Findings.Bih3978CrossCheck
