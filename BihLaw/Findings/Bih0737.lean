import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0737: works taken into account at re-election: only those since the last election (Okvirni zakon o visokom obrazovanju čl. 32) vs also the conditions fulfilled earlier for the same title (Bosansko-podrinjski kanton Goražde Закон о високом образовању čl. 75 st. 4)

Formalized in MH-762.

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09; the corpus text is 59/07
with 59/09 applied by hand; 59/09 changed only čl. 6 and čl. 61):
* čl. 32: 'Prilikom izbora u isto ili više zvanje uzimaju se u obzir samo objavljeni radovi, knjige i rezultati vlastitih
  istraživanja u primjeni, projekti, te mentorstva, odnosno javno predstavljeni oblici umjetničkog stvaralaštva u vremenu
  od posljednjeg izbora.'
* čl. 28, among the 'minimalni uslovi': 'docent: naučni stepen doktora u datoj oblasti, najmanje tri naučna rada objavljena
  u priznatim publikacijama, pokazane nastavničke sposobnosti;'

Закон о високом образовању (Službene novine Bosansko-podrinjskog kantona Goražde 3/26; one version, no amending act found;
the gazette prints the Serbian edition, in Cyrillic):
* čl. 75 st. 4: 'У поступку реизбора узимају се у обзир и раније испуњени услови за исто научно-наставно звање.'
* čl. 81 st. 1 tač. ц: docent: the doctorate, 'најмање три научна рада објављена у признатим публикацијама', teaching ability.
* čl. 81 st. 3: 'Услови за избор у академско звање који су наведени у ставу (2) овог члана узимају се у обзир само уколико су
  настали у времену од посљедњег избора у звање.' (St. 2 lists published works, books, projects, mentoring.)
* čl. 155 st. 2: elections begun before the law came into force are finished under the earlier rules.

Modelling choices.
* Situation: a docent standing for re-election to the same title: the papers of the time before the last election, on which
  the paper condition for the title was then met, and the papers since.
* Conduct: how many papers of each time the senate takes into account.
* Both provisions use the same verb in the indicative ('uzimaju se u obzir', 'узимају се у обзир'), addressed to the body
  that elects (framework čl. 16 st. 2, BPK čl. 63 st. 1 tač. г): two duties, one to count only the papers since the last
  election, the other to count the earlier ones too. So the finding is a duty conflict, not a permission conflict.
* **'раније испуњени услови' includes the works** (`ConditionReading.worksIncluded`, the reading the theorem rests on).
  (1) The act itself calls works 'услови': čl. 81 st. 3 speaks of the 'услови … наведени у ставу (2)', which are works, books,
  projects and mentoring, and čl. 81 st. 1 lists the papers among the 'минимални услови'. (2) Conditions other than works (the
  doctorate, teaching ability) are under no time limit in either act, so on the narrow reading st. 4 would say nothing. (3)
  'и' ('also') adds the earlier fulfilled conditions to the new ones.
  The narrow reading (`otherConditionsOnly`) has an argument too: it keeps st. 4 clear of čl. 81 st. 3. On it
  `no_collision_otherConditionsOnly` proves that nothing collides, so the finding depends on this choice.
* Within the BPK act čl. 75 st. 4, on the reading taken, is the special rule for re-election against čl. 81 st. 3, which also
  covers a higher title; no intra-act conflict is claimed here.
* What follows for the election: `consequence` shows that on the earlier papers alone the witness meets the three papers of
  čl. 28 (BPK čl. 81 st. 1 tač. ц) under the BPK rule and not under the framework's.
* Theological institutions are outside the framework law (čl. 65 st. 1): an `Exception` of its norm. The BPK law has no such
  clause; its čl. 155 st. 2 is an `Exception` of the BPK norm.
* Binding force: framework čl. 63 st. 1 ('kantonalni zakoni iz oblasti visokog obrazovanja uskladit će se s odredbama
  ovog zakona'). Whether the State could bind the cantons in higher education is a constitutional question this module
  does not decide (as in the certified BIH-0278, BIH-0280, BIH-0326 and BIH-0328). Two legal orders and no clause of
  either act by which one norm yields to the other: `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih0737

/-- A docent standing for re-election as docent in Bosansko-podrinjski kanton Goražde. -/
structure Candidate where
  /-- Papers in recognised publications before the last election, on which the title was then obtained. -/
  earlierPapers : Nat
  /-- Papers in recognised publications since the last election. -/
  recentPapers : Nat
  /-- The election was begun before the BPK law came into force. -/
  begunBeforeLaw : Bool
  /-- The institution is a theological faculty or school. -/
  theological : Bool
  deriving Repr

/-- What the senate takes into account. -/
structure Assessment where
  /-- Papers from before the last election taken into account. -/
  earlierCounted : Nat
  /-- Papers since the last election taken into account. -/
  recentCounted : Nat
  deriving Repr

/-- The least number of papers for a docent (framework čl. 28, BPK čl. 81 st. 1 tač. ц). -/
def docentPapers : Nat := 3

/-- How 'раније испуњени услови' (BPK čl. 75 st. 4) is read. -/
inductive ConditionReading where
  /-- Every condition for the title, the works included. -/
  | worksIncluded
  /-- Only conditions other than works (the doctorate, teaching ability). -/
  | otherConditionsOnly
  deriving Repr, DecidableEq

/-- What BPK čl. 75 st. 4 asks about the papers under each reading. -/
def ConditionReading.meets : ConditionReading → Candidate → Assessment → Prop
  | .worksIncluded, s, c => c.earlierCounted = s.earlierPapers ∧ c.recentCounted = s.recentPapers
  | .otherConditionsOnly, _, _ => True

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09",
    article := article }

def bpkSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
    act := "Закон о високом образовању",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 3/26",
    article := article }

/-- Framework čl. 65 st. 1: 'Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije.' -/
def frameworkTheological : Exception Candidate :=
  { source := frameworkSource "čl. 65 st. 1", holds := fun s => s.theological = true }

/-- BPK čl. 155 st. 2: 'Започети избор у звање наставника … према прописима који су важили до дана ступања на снагу овог
Закона окончаће се према тим прописима'. -/
def begunEarlier : Exception Candidate :=
  { source := bpkSource "čl. 155 st. 2", holds := fun s => s.begunBeforeLaw = true }

/-- Framework čl. 32: 'Prilikom izbora u isto ili više zvanje uzimaju se u obzir samo objavljeni radovi … u vremenu od
posljednjeg izbora.'

Conditions encoded: an election to the same title (the situation type). Exception: čl. 65. Compliant: no paper from before
the last election is taken into account, and those since are. -/
def frameworkOnlyRecent : Norm Candidate Assessment :=
  { source := frameworkSource "čl. 32"
    scope := fun _ => True
    exceptions := [frameworkTheological]
    deontic := .duty fun s c => c.earlierCounted = 0 ∧ c.recentCounted = s.recentPapers }

/-- BPK čl. 75 st. 4: 'У поступку реизбора узимају се у обзир и раније испуњени услови за исто научно-наставно звање.'

Conditions encoded: a re-election (the situation type) of someone who fulfilled the paper condition for the title earlier
('раније испуњени'). Exception: čl. 155 st. 2. Compliant: as the reading says. -/
def bpkAlsoEarlier (r : ConditionReading) : Norm Candidate Assessment :=
  { source := bpkSource "čl. 75 st. 4"
    scope := fun s => docentPapers ≤ s.earlierPapers
    exceptions := [begunEarlier]
    deontic := .duty fun s c => r.meets s c }

/-- Witness: a docent (a hypothetical case) elected in 2021 on three papers, with none published since, whose re-election is
begun after the BPK law came into force in 2026. -/
def witness : Candidate :=
  { earlierPapers := 3, recentPapers := 0, begunBeforeLaw := false, theological := false }

/-- In the witness the BPK law has the senate count the three earlier papers; the framework has it count only papers since
the last election. Different legal orders and no deferring clause: genuine, on the reading that the earlier fulfilled
conditions include the works. -/
theorem conflict : GenuineConflict frameworkOnlyRecent (bpkAlsoEarlier .worksIncluded) := by
  refine ⟨witness, ⟨⟨trivial, ?_⟩, ⟨Nat.le_refl 3, ?_⟩, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · intro e he
    cases List.mem_singleton.mp he
    exact Bool.noConfusion
  · intro e he
    cases List.mem_singleton.mp he
    exact Bool.noConfusion
  · intro c ⟨hf, hb⟩
    have hf' : c.earlierCounted = 0 := hf.1
    have hb' : c.earlierCounted = 3 := hb.1
    omega

/-- The papers condition for docent, on what was taken into account. -/
def MeetsPapers (c : Assessment) : Prop := docentPapers ≤ c.earlierCounted + c.recentCounted

/-- The difference decides the election: every assessment the BPK rule allows finds the witness's papers sufficient, every
one the framework allows finds them insufficient. -/
theorem consequence (c : Assessment) :
    (ConditionReading.worksIncluded.meets witness c → MeetsPapers c) ∧
    (c.earlierCounted = 0 ∧ c.recentCounted = witness.recentPapers → ¬ MeetsPapers c) := by
  constructor
  · intro ⟨h, _⟩
    have h' : c.earlierCounted = 3 := h
    show 3 ≤ c.earlierCounted + c.recentCounted
    omega
  · intro ⟨h, h2⟩ hm
    have h2' : c.recentCounted = 0 := h2
    have hm' : 3 ≤ c.earlierCounted + c.recentCounted := hm
    omega

/-- On the narrow reading BPK čl. 75 st. 4 says nothing about papers, and nothing collides in any situation. -/
theorem no_collision_otherConditionsOnly (s : Candidate) :
    ¬ Collide frameworkOnlyRecent (bpkAlsoEarlier .otherConditionsOnly) s := by
  intro ⟨_, _, h⟩
  exact h { earlierCounted := 0, recentCounted := s.recentPapers } ⟨⟨rfl, rfl⟩, trivial⟩

/-- Control: an election begun before the BPK law came into force is outside its čl. 75 st. 4. -/
theorem no_collision_begunEarlier (r : ConditionReading) :
    ¬ Collide frameworkOnlyRecent (bpkAlsoEarlier r) { witness with begunBeforeLaw := true } := by
  intro ⟨_, ⟨_, h⟩, _⟩
  exact h begunEarlier (List.mem_singleton.mpr rfl) rfl

end BihLaw.Findings.Bih0737
