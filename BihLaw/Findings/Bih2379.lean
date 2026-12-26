import BihLaw.Defeasible

/-!
# BIH-2379 (rejected): a worker past the pension conditions whose contract goes on by agreement may not do the licensed work (FBiH rulebooks 23/21 čl. 12 st. 2, 24/21 čl. 9) vs employer and worker may agree that the contract does not end (Zakon o radu čl. 94 st. 1 tač. c, d)

Formalized in MH-1787.

**Why nothing collides.** Čl. 94 is headed 'Načini prestanka ugovora o radu' and says when 'ugovor o radu prestaje'. The words 'ako se poslodavac i radnik
drugačije ne dogovore' let the parties agree on that alone: that the contract does not end. They do not say which work the worker may then do. The rulebooks
speak of the work ('Poslove iz člana 4. … ne može obavljati lice') and leave the contract standing. The two acts are different, and a contract that goes on
with other work honours both (`honours_both`). In the same way a condition for a job does not collide with the permission to conclude several part-time contracts (Zakon o
radu čl. 36 st. 6; documentation/leads/mh-1445-authorised-organisations-conditions.md, section 3).

That a contract made only for the licensed work loses its object is an effect of the bar, not leave given by čl. 94 to do the work. Read as leave to go on
with the very same work, čl. 94 would collide (`collision_if_same_work`); its words do not carry that. Whether the bar treats older persons unlawfully is
another question: BIH-2380.
-/

namespace BihLaw.Findings.Bih2379

open BihLaw

structure Worker where
  age : Nat
  /-- Years of 'staž osiguranja'. -/
  insuranceYears : Nat
  /-- Employer and worker have agreed that the contract does not end. -/
  agreed : Bool
  deriving Repr

/-- The two acts the provisions speak of. -/
inductive Act where
  /-- The contract of employment goes on. -/
  | contractGoesOn
  /-- The worker does the work of čl. 4 of the rulebook. -/
  | licensedWork
  deriving Repr, DecidableEq

def labourSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o radu",
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24", article := "čl. 94 st. 1 tač. c, d" }

def organisationsSource : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o uvjetima koje moraju ispunjavati ovlaštene organizacije za obavljanje stručnih poslova iz oblasti zaštite na radu",
    gazette := "Službene novine Federacije BiH 23/21", article := "čl. 12 st. 2" }

def shorterHoursSource : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o postupku skraćivanja radnog vremena na poslovima sa povećanim rizikom",
    gazette := "Službene novine Federacije BiH 24/21", article := "čl. 9" }

/-- Tač. c: 65 years of age and 15 of insurance; tač. d: 40 years of insurance 'bez obzira na godine života'. Both are conditions for the old-age pension too
(pension law čl. 40). -/
def ConditionsMet (w : Worker) : Prop := (65 ≤ w.age ∧ 15 ≤ w.insuranceYears) ∨ 40 ≤ w.insuranceYears

/-- Čl. 94 st. 1 tač. c, d: 'ako se poslodavac i radnik drugačije ne dogovore'. With the agreement the contract may go on. -/
def mayGoOn : Norm Worker Act :=
  { source := labourSource
    scope := fun w => ConditionsMet w ∧ w.agreed = true
    deontic := .permission fun _ a => a = .contractGoesOn }

/-- 'Poslove iz člana 4. ovog pravilnika ne može obavljati lice koje je … ispunilo uvjete za prestanak radnog odnosa, odnosno uvjete za sticanje prava iz
penzijsko-invalidskog osiguranja'. The second alternative is met whatever the parties agree. The other cases of the sentence are left out of the situations. -/
def workBar (src : Source) : Norm Worker Act :=
  { source := src
    scope := ConditionsMet
    deontic := .duty fun _ a => a ≠ .licensedWork }

/-- No collision for any worker, under either rulebook. -/
theorem no_collision (src : Source) (w : Worker) : ¬ Collide mayGoOn (workBar src) w := by
  intro ⟨_, _, a, ha, hn⟩
  exact hn fun hl => Act.noConfusion (ha.symm.trans hl)

theorem not_genuine : ¬ GenuineConflict mayGoOn (workBar organisationsSource) :=
  fun ⟨w, h⟩ => no_collision _ w h.1

theorem not_genuine_shorter_hours : ¬ GenuineConflict mayGoOn (workBar shorterHoursSource) :=
  fun ⟨w, h⟩ => no_collision _ w h.1

/-- An engineer of 65 with 30 years of insurance who has agreed with the employer that the contract goes on. -/
def engineer : Worker := { age := 65, insuranceYears := 30, agreed := true }

/-- Both provisions govern the engineer, and the contract going on is allowed by the one and lawful under the other. -/
theorem honours_both :
    mayGoOn.applies engineer ∧ (workBar organisationsSource).applies engineer ∧ Act.contractGoesOn ≠ Act.licensedWork :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl (by decide), rfl⟩, Norm.applies_of_no_exceptions rfl (Or.inl (by decide)), by decide⟩

/-- The candidate's reading, not taken: the agreement also gives leave to go on with the very same work. -/
def mayGoOnSameWork : Norm Worker Act := { mayGoOn with deontic := .permission fun _ _ => True }

/-- Control: on that reading the two collide. -/
theorem collision_if_same_work : GenuineConflict mayGoOnSameWork (workBar organisationsSource) :=
  ⟨engineer,
    ⟨honours_both.1, honours_both.2.1, .licensedWork, trivial, fun h => h rfl⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih2379
