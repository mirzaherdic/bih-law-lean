import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3975: a class teacher as coordinator of a public preschool institution: allowed (Zakon o predškolskom odgoju i obrazovanju čl. 41 st. 5) vs not qualified (Pedagoški standardi i normativi čl. XII st. 2)

Formalized in MH-3212.

Zakon o predškolskom odgoju i obrazovanju (Službeni glasnik Unsko-sanskog kantona 5/26):
* čl. 41 st. 5: 'Javna predškolska ustanova može imati koordinatora u skladu sa uvjetima stručne spreme koji odgovaraju VI ili VII stepenu
  stručne spreme, odnosno I, II ili III stepenu bolonjskog visokog obrazovnog procesa predškolskog ili nastavničkog smjera uz prethodno
  pribavljenu saglasnost ministra zavisno od broja odgojnih grupa, broja objekata te područnih ili izmještenih jedinica koje djeluju u okviru
  iste javne predškolske ustanove.'
* čl. 41 st. 6 leaves to the standards the coordinator's 'Prava i obaveze, način raspoređivanja, rješenje o opisu poslova, normativi rada te
  radno vrijeme': not the qualification.
* čl. 42 st. 1: the general conditions, among them tač. c: 'odgovarajuću diplomu, odnosno stepen stručne spreme utvrđen ovim Zakonom ili
  Pedagoškim standardima i normativima'.
* čl. 45 st. 2: 'stručne spreme nastavničkog usmjerenja - razredna nastava': the law itself counts class teaching as a teaching branch.

Pedagoški standardi i normativi za predškolski odgoj i obrazovanje (27/18, 31/21, 26/22, 25/25):
* čl. XII st. 2: 'Stručna sprema koordinatora: a) Završen prvi ciklus visokog obrazovanja ili ekvivalent, usmjerenje predškolski odgoj i
  obrazovanje, pedagog, psiholog, pedagog-psiholog. b) Završeno više obrazovanje, usmjerenje predškolski odgoj i obrazovanje.'
* čl. XII st. 9: one coordinator 'na 10 odgojnih grupa ili ukoliko ustanova ima više objekata'; with the Ministry's consent from 7 groups.

Modelling choices.
* Conduct: whether the institution appoints the candidate. Čl. 41 st. 5 ('može imati') is a permission; the standards' list of the
  qualification is a requirement (a duty to appoint no one else).
* The number of groups and buildings on which the law makes the consent depend is taken from čl. XII st. 9, so that the post itself is lawful
  under both acts.
* **Čl. 42 st. 1 tač. c** lets the diploma be fixed by the law 'ili' by the standards. Read as letting the standards narrow every post, the
  law's st. 5 would only be a requirement beside theirs, and refusing the candidate would honour both (`no_collision_if_requirement`). Not
  taken: for this post the law fixes the branches itself, and st. 6 lists what is left to the standards without the qualification.
* If 'predškolskog ili nastavničkog smjera' qualifies only the Bologna degrees, the law's circle is wider and the witness still in it.

Law čl. 96 st. 2: 'Do donošenja Pedagoških standarda i normativa iz člana 35. ovog Zakona primjenjivat će se postojeći Pedagoški
standardi i normativi za predškolski odgoj i obrazovanje („Službeni glasnik Unsko-sanskog kantona“, broj: 27/18, 31/21, 26/22 i 25/25).'
The standards apply only until new ones are adopted (`newStandards`), and stay a bylaw: the clause keeps them in application and does not
raise their rank (the reading of BIH-0286).

Priority: a law against the bylaw it keeps in application. *Superior* names the law and does not settle; *specialis* and *posterior* do not
reach across ranks; neither text has a clause giving way to the other (`unsettled_of_rank_ne`).
-/

namespace BihLaw.Findings.Bih3975

/-- Level of education: VI ('viša'), or VII or a Bologna cycle ('prvi ciklus visokog obrazovanja ili ekvivalent' in the standards). -/
inductive Level where
  | below | vi | viiOrCycle
  deriving Repr, DecidableEq

inductive Branch where
  | preschool | otherTeaching | pedagogy | psychology | pedagogyPsychology | other
  deriving Repr, DecidableEq

/-- A preschool institution and a candidate for its coordinator. -/
structure Case where
  isPublic : Bool
  groups : Nat
  severalBuildings : Bool
  /-- The minister's prior consent. -/
  consent : Bool
  /-- The general conditions of law čl. 42 st. 1 other than the diploma. -/
  generalConditions : Bool
  level : Level
  branch : Branch
  /-- New standards under the law have been adopted (čl. 96 st. 2). -/
  newStandards : Bool
  deriving Repr

def lawSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o predškolskom odgoju i obrazovanju",
    gazette := "Službeni glasnik Unsko-sanskog kantona 5/26",
    article := article }

def standardsSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .bylaw,
    act := "Pedagoški standardi i normativi za predškolski odgoj i obrazovanje",
    gazette := "Službeni glasnik Unsko-sanskog kantona 27/18, 31/21, 26/22, 25/25",
    article := article }

/-- The institution is large enough for the post (standards čl. XII st. 9). -/
def postJustified (c : Case) : Prop :=
  10 ≤ c.groups ∨ c.severalBuildings = true ∨ (7 ≤ c.groups ∧ c.consent = true)

/-- Law čl. 41 st. 5.
Conditions encoded: a public institution, the minister's consent, the size, the general conditions, a VI or VII level or a cycle, of the
preschool or a teaching branch. Allowed: appointing the candidate. -/
def lawCoordinator : Norm Case Bool :=
  { source := lawSource "čl. 41 st. 5"
    scope := fun c => c.isPublic = true ∧ c.consent = true ∧ postJustified c ∧ c.generalConditions = true ∧
      (c.level = .vi ∨ c.level = .viiOrCycle) ∧ (c.branch = .preschool ∨ c.branch = .otherTeaching)
    deontic := .permission fun _ appoint => appoint = true }

/-- The qualification of standards čl. XII st. 2 tač. a or b. -/
def qualified (c : Case) : Prop :=
  (c.level = .viiOrCycle ∧ (c.branch = .preschool ∨ c.branch = .pedagogy ∨ c.branch = .psychology ∨ c.branch = .pedagogyPsychology)) ∨
    (c.level = .vi ∧ c.branch = .preschool)

/-- Standards čl. XII st. 2: 'Stručna sprema koordinatora: …'.
Conditions encoded: the post of coordinator in any preschool institution; no new standards yet. Compliant: whoever is appointed has the
qualification. -/
def standardsQualification : Norm Case Bool :=
  { source := standardsSource "čl. XII st. 2"
    scope := fun c => c.newStandards = false
    deontic := .duty fun c appoint => appoint = true → qualified c }

/-- Witness: a public kindergarten with ten groups, with the minister's consent, and a class teacher with a VII level degree. -/
def witness : Case :=
  { isPublic := true, groups := 10, severalBuildings := false, consent := true, generalConditions := true,
    level := .viiOrCycle, branch := .otherTeaching, newStandards := false }

theorem law_scope : lawCoordinator.scope witness :=
  ⟨rfl, rfl, Or.inl (by decide), rfl, Or.inr rfl, Or.inr rfl⟩

theorem not_qualified : ¬ qualified witness := by
  intro h
  rcases h with ⟨_, h | h | h | h⟩ | ⟨h, _⟩ <;> cases h

/-- In the witness the law allows the appointment (class teaching is a teaching branch) and the standards' list leaves the candidate out. -/
theorem conflict : GenuineConflict lawCoordinator standardsQualification :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl law_scope, Norm.applies_of_no_exceptions rfl rfl,
      ⟨true, rfl, fun h => not_qualified (h rfl)⟩⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: for a candidate of the preschool branch nothing collides, whatever the level. -/
theorem no_collision_preschool (c : Case) (h : c.branch = .preschool) : ¬ Collide lawCoordinator standardsQualification c := by
  intro ⟨ha, _, _, _, hn⟩
  apply hn
  intro _
  rcases ha.1.2.2.2.2.1 with hl | hl
  · exact Or.inr ⟨hl, h⟩
  · exact Or.inl ⟨hl, Or.inl h⟩

/-- The reading not taken: čl. 41 st. 5 is only a requirement, which the standards may narrow. -/
def lawRequirement : Norm Case Bool :=
  { lawCoordinator with
    scope := fun c => c.isPublic = true
    deontic := .duty fun c appoint => appoint = true → lawCoordinator.scope c }

/-- Control: on that reading refusing the candidate honours both, in every case. -/
theorem no_collision_if_requirement : ¬ GenuineConflict lawRequirement standardsQualification := by
  intro ⟨_, ⟨_, _, h⟩, _⟩
  exact h false ⟨fun e => Bool.noConfusion e, fun e => Bool.noConfusion e⟩

end BihLaw.Findings.Bih3975
