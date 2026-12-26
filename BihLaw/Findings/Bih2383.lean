import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2383: works taken into account at re-election: only those since the last election (Okvirni zakon o visokom obrazovanju čl. 32) vs also the conditions fulfilled earlier for the same title (Tuzlanski kanton Zakon o visokom obrazovanju čl. 74 st. 4)

Formalized in MH-1797. The same clause as in BIH-0737 (Bosansko-podrinjski kanton Goražde čl. 75 st. 4), decided here from
the Tuzla text.

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09):
* čl. 32: 'Prilikom izbora u isto ili više zvanje uzimaju se u obzir samo objavljeni radovi, knjige i rezultati vlastitih
  istraživanja u primjeni, projekti, te mentorstva, odnosno javno predstavljeni oblici umjetničkog stvaralaštva u vremenu
  od posljednjeg izbora.'
* čl. 28, among the 'minimalni uslovi': 'docent: naučni stepen doktora u datoj oblasti, najmanje tri naučna rada objavljena
  u priznatim publikacijama, pokazane nastavničke sposobnosti;'

Zakon o visokom obrazovanju (Službene novine Tuzlanskog kantona 21/21 – prečišćeni tekst, with the later amendments applied
in the corpus; none changed čl. 74 or čl. 80 st. 3):
* čl. 74 st. 4: 'U postupku reizbora uzimaju se u obzir i ranije ispunjeni uslovi za isto naučno-nastavno zvanje.'
* čl. 80 st. 1 tač. c: docent: the doctorate, 'najmanje tri naučna rada objavljena u priznatim publikacijama', teaching ability.
* čl. 80 st. 3: 'Uslovi za izbor u akademsko zvanje koji su navedeni u stavu (2) ovog člana uzimaju se u obzir samo ukoliko
  su nastali u vremenu od posljednjeg izbora u zvanje.' (St. 2 lists published works, books, projects, mentoring.)

Modelling choices.
* Situation: a docent standing for election, to the same or a higher title, scientific-teaching or art-teaching; the papers
  from before the last election and those since. Conduct: how many papers of each time the senate takes into account
  (framework čl. 16 st. 2; Tuzla čl. 63 st. 1 tač. g, čl. 77 st. 9).
* Both provisions say in the indicative what is taken into account ('uzimaju se u obzir'): two duties.
* **'ranije ispunjeni uslovi' includes the works** (`ConditionReading.worksIncluded`, the reading the theorem rests on).
  (1) The act calls works 'uslovi': čl. 80 st. 3 speaks of the 'uslovi … navedeni u stavu (2)', which are works, books,
  projects and mentoring; čl. 80 st. 1 lists the papers among the 'minimalni uslovi'; čl. 77 st. 3 and čl. 80 st. 6 speak of
  the 'uslov' of mentoring. (2) Conditions other than works (the doctorate, teaching ability) are under no time limit in
  either act, so on the narrow reading st. 4 would add nothing. (3) 'i' adds the earlier conditions to the new ones.
  For the narrow reading (`otherConditionsOnly`) speaks that it keeps st. 4 clear of čl. 80 st. 3. On it
  `no_collision_otherConditionsOnly` proves that nothing collides, so the finding depends on this choice.
* Within the Tuzla act čl. 74 st. 4 is read as the special rule for re-election against čl. 80 st. 3, which also covers a
  higher title; no intra-act conflict is claimed. If čl. 80 st. 3 is held to limit čl. 74 st. 4, no works from before the last
  election are left in it, which is the narrow reading again.
* Exceptions: theological institutions, outside both acts (framework čl. 65 st. 1, Tuzla čl. 160 st. 1); elections begun before
  the Tuzla law of 7/16 (its čl. 154).
* Binding force: framework čl. 63 st. 1 ('kantonalni zakoni iz oblasti visokog obrazovanja uskladit će se s odredbama ovog
  zakona'). Whether the State could bind the cantons in higher education is a constitutional question this module does not
  decide (as in BIH-0737). Two legal orders and no clause by which one norm yields to the other: `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih2383

/-- The kind of title the docent holds and stands for. -/
inductive TitleKind where
  /-- 'naučno-nastavno zvanje' -/
  | scientificTeaching
  /-- 'umjetničko-nastavno zvanje', which the Tuzla act names separately (čl. 77 st. 1). -/
  | artTeaching
  deriving Repr, DecidableEq

/-- A docent standing for election at a higher education institution in Tuzlanski kanton. -/
structure Candidate where
  /-- The kind of title. -/
  kind : TitleKind
  /-- The election is to the same title ('reizbor'); otherwise to a higher one. -/
  sameTitle : Bool
  /-- Papers in recognised publications before the last election. -/
  earlierPapers : Nat
  /-- Papers in recognised publications since the last election. -/
  recentPapers : Nat
  /-- The election was begun before the Tuzla law of 7/16 came into force. -/
  begunBefore2016Law : Bool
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

/-- The least number of papers for a docent (framework čl. 28, Tuzla čl. 80 st. 1 tač. c). -/
def docentPapers : Nat := 3

/-- How 'ranije ispunjeni uslovi' (Tuzla čl. 74 st. 4) is read. -/
inductive ConditionReading where
  /-- Every condition for the title, the works included. -/
  | worksIncluded
  /-- Only conditions other than works (the doctorate, teaching ability). -/
  | otherConditionsOnly
  deriving Repr, DecidableEq

/-- What Tuzla čl. 74 st. 4 asks about the papers under each reading. -/
def ConditionReading.meets : ConditionReading → Candidate → Assessment → Prop
  | .worksIncluded, s, c => c.earlierCounted = s.earlierPapers ∧ c.recentCounted = s.recentPapers
  | .otherConditionsOnly, _, _ => True

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09",
    article := article }

def tuzlaSource (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law,
    act := "Zakon o visokom obrazovanju",
    gazette := "Službene novine Tuzlanskog kantona 21/21 – prečišćeni tekst, 22/21 – autentično tumačenje, 5/22, 11/22, 16/22, 5/25, 14/25",
    article := article }

/-- Framework čl. 65 st. 1: 'Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije.' -/
def frameworkTheological : Exception Candidate :=
  { source := frameworkSource "čl. 65 st. 1", holds := fun s => s.theological = true }

/-- Tuzla čl. 160 st. 1: 'Odredbe ovog zakona ne odnose se na teološke fakultete i visoke teološke škole.' -/
def tuzlaTheological : Exception Candidate :=
  { source := tuzlaSource "čl. 160 st. 1", holds := fun s => s.theological = true }

/-- Tuzla čl. 154: 'Postupci za izbor akademskog osoblja započeti prije stupanja na snagu Zakona o visokom obrazovanju
(„Službene novine Tuzlanskog kantona“, broj: 7/16), okončat će se pod uslovima, postupku i u rokovima utvrđenim ranijim
propisima.' -/
def begunEarlier : Exception Candidate :=
  { source := tuzlaSource "čl. 154", holds := fun s => s.begunBefore2016Law = true }

/-- Framework čl. 32: 'Prilikom izbora u isto ili više zvanje uzimaju se u obzir samo objavljeni radovi … u vremenu od
posljednjeg izbora.'

Conditions encoded: an election to the same or a higher title, of any kind (every situation of the type). Exception: čl. 65
st. 1. Compliant: no paper from before the last election is taken into account, and those since are. -/
def frameworkOnlyRecent : Norm Candidate Assessment :=
  { source := frameworkSource "čl. 32"
    scope := fun _ => True
    exceptions := [frameworkTheological]
    deontic := .duty fun s c => c.earlierCounted = 0 ∧ c.recentCounted = s.recentPapers }

/-- Tuzla čl. 74 st. 4: 'U postupku reizbora uzimaju se u obzir i ranije ispunjeni uslovi za isto naučno-nastavno zvanje.'

Conditions encoded: a re-election ('reizbor'), to a scientific-teaching title ('naučno-nastavno zvanje'), of someone who
fulfilled the paper condition for that title earlier ('ranije ispunjeni'). Exceptions: čl. 154, čl. 160 st. 1. Compliant: as
the reading says. -/
def tuzlaAlsoEarlier (r : ConditionReading) : Norm Candidate Assessment :=
  { source := tuzlaSource "čl. 74 st. 4"
    scope := fun s =>
      s.sameTitle = true ∧ s.kind = .scientificTeaching ∧ docentPapers ≤ s.earlierPapers
    exceptions := [begunEarlier, tuzlaTheological]
    deontic := .duty fun s c => r.meets s c }

/-- Witness: a docent (a hypothetical case) at a university in Tuzlanski kanton elected in 2021 on three papers, with none
published since, standing for re-election as docent in 2026. -/
def witness : Candidate :=
  { kind := .scientificTeaching, sameTitle := true, earlierPapers := 3, recentPapers := 0,
    begunBefore2016Law := false, theological := false }

/-- In the witness the Tuzla law has the senate count the three earlier papers: it is a re-election to the same
scientific-teaching title, whose paper condition was fulfilled earlier. The framework law, which covers every election to the
same title, has it count only papers since the last election. Different legal orders and no deferring clause: genuine, on the
reading that the earlier fulfilled conditions include the works. -/
theorem conflict : GenuineConflict frameworkOnlyRecent (tuzlaAlsoEarlier .worksIncluded) := by
  refine ⟨witness, ⟨⟨trivial, ?_⟩, ⟨⟨rfl, rfl, Nat.le_refl 3⟩, ?_⟩, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · intro e he
    cases List.mem_singleton.mp he
    exact Bool.noConfusion
  · intro e he
    rcases List.mem_cons.mp he with rfl | he
    · exact Bool.noConfusion
    · cases List.mem_singleton.mp he
      exact Bool.noConfusion
  · intro c ⟨hf, ht⟩
    have hf' : c.earlierCounted = 0 := hf.1
    have ht' : c.earlierCounted = 3 := ht.1
    omega

/-- The papers condition for docent, on what was taken into account. -/
def MeetsPapers (c : Assessment) : Prop := docentPapers ≤ c.earlierCounted + c.recentCounted

/-- The difference decides the election: every assessment the Tuzla rule allows finds the witness's papers sufficient, every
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

/-- On the narrow reading Tuzla čl. 74 st. 4 says nothing about papers, and nothing collides in any situation. -/
theorem no_collision_otherConditionsOnly (s : Candidate) :
    ¬ Collide frameworkOnlyRecent (tuzlaAlsoEarlier .otherConditionsOnly) s := by
  intro ⟨_, _, h⟩
  exact h { earlierCounted := 0, recentCounted := s.recentPapers } ⟨⟨rfl, rfl⟩, trivial⟩

/-- Control: an election to a higher title is outside Tuzla čl. 74 st. 4. -/
theorem no_collision_higherTitle (r : ConditionReading) (s : Candidate) (hs : s.sameTitle = false) :
    ¬ Collide frameworkOnlyRecent (tuzlaAlsoEarlier r) s := by
  intro ⟨_, ⟨⟨h, _⟩, _⟩, _⟩
  exact Bool.noConfusion (hs.symm.trans h)

/-- Control: an election begun before the law of 7/16 is outside Tuzla čl. 74 st. 4. -/
theorem no_collision_begunEarlier (r : ConditionReading) (s : Candidate) (hs : s.begunBefore2016Law = true) :
    ¬ Collide frameworkOnlyRecent (tuzlaAlsoEarlier r) s := by
  intro ⟨_, ⟨_, h⟩, _⟩
  exact h begunEarlier (List.mem_cons.mpr (Or.inl rfl)) hs

end BihLaw.Findings.Bih2383
