import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2229: bringing a child to prostitution by force or deceit, for gain: at least ten years (FBiH Krivični zakon čl. 210a st. 2) vs three to 15 years (čl. 210g st. 4)

The Krivični zakon Federacije Bosne i Hercegovine (36/03 with the amending acts to 58/25 applied in corpus/; no official consolidated
text). Čl. 210a is from 46/16, čl. 210g from 58/25, which left čl. 210a as it was. Formalized in MH-1617.

Modelling choices.
* Conduct: the sentence the court fixes for the one act. A range both bounds the court (čl. 49 st. 1: 'u granicama koje su zakonom
  propisane za to krivično djelo') and leaves it the choice within them (as in BIH-0096). Čl. 210g st. 4 is the permission to impose
  three to 15 years, čl. 210a st. 2 the duty to stay within ten to 20. Read as two duties only, they meet at ten to 15 years
  (`common_sentence`); the finding is that five years is allowed by one and forbidden by the other. The reverse holds too
  (`conflict_reverse`: 18 years). Mitigation (čl. 50, 51) needs a ground; the witness has none.
* One offence or two: one act against one child, and one good. Čl. 210a st. 2 names 'navodi' and 'prostitucija' itself. The other
  reading is `no_collision_if_two`.
* Specialty. As written the conditions cross (`conflict`). They cross also on the shared alternative alone, inducing to prostitution
  (`conflict_same_alternative`): čl. 210g st. 4 asks for earnings and for force, deceit or abuse; it reaches who only should have
  known the age, čl. 210a does not. If 'znao ili bio dužan i mogao znati' is split and only who knew is compared, čl. 210g st. 4 is the
  narrower and prevails (`settled_if_age_split`). Not taken: the clause is one condition on fault, not a list of different facts;
  and the result would be that deceit, which makes the trafficking of an adult punishable with at least five years (čl. 210a st. 1),
  lowers the least sentence for a child from ten years to three.
* Later rule: provisions of one act are not ordered by *posterior*; 58/25 left čl. 210a in force.
-/

namespace BihLaw.Findings.Bih2229

/-- What is done to the child. -/
inductive Act where
  /-- 'vrbuje', 'preveze', 'preda', 'sakrije' or 'primi' (čl. 210a) -/
  | recruitMoveHide
  /-- 'navodi' (čl. 210a), 'navede' (čl. 210g st. 4) -/
  | induce
  /-- 'prisili' (čl. 210g st. 4), without any act of čl. 210a -/
  | compel
  /-- 'koristi seksualne usluge tog djeteta uz naplatu' (čl. 210g st. 4) -/
  | useServices
  deriving DecidableEq, Repr

/-- The acts of čl. 210a st. 2. -/
def Act.trafficking : Act → Bool
  | .recruitMoveHide | .induce => true
  | _ => false

/-- What the act is done for. -/
inductive Purpose where
  /-- Prostitution, the giving of sexual services (čl. 210a st. 2, 3; čl. 210g, headed 'Navođenje djeteta na prostituciju'). -/
  | prostitution
  /-- Another exploitation of čl. 210a st. 2: forced labour, begging, slavery, … -/
  | otherExploitation
  /-- No exploitation. -/
  | none
  deriving DecidableEq, Repr

/-- 'u svrhu iskorištavanja' (čl. 210a st. 2, 3). -/
def Purpose.exploitation : Purpose → Bool
  | .none => false
  | _ => true

/-- What the perpetrator knew of the victim's age. -/
inductive Age where
  /-- 'znao je' -/
  | knew
  /-- 'bio dužan i mogao znati' -/
  | shouldHaveKnown
  /-- Neither. -/
  | couldNotKnow
  deriving DecidableEq, Repr

/-- One person's act against another. -/
structure Case where
  /-- The victim is under 18 ('dijete', čl. 2 st. 12). -/
  child : Bool
  act : Act
  purpose : Purpose
  /-- 'radi zarade' (čl. 210g st. 4). -/
  earnings : Bool
  /-- 'silom ili prijetnjom, obmanom, prijevarom, zloupotrebom ovlašćenja ili teškog položaja ili odnosa zavisnosti'. For who uses
  the services: these circumstances of the child ('znao je ili je morao i mogao znati za navedene okolnosti'). -/
  byForceOrDeceit : Bool
  age : Age
  /-- An official in the exercise of duty (čl. 210a st. 4). -/
  officialOnDuty : Bool
  /-- Grave harm to health, grievous injury or death was caused (čl. 210a st. 7). -/
  graveHarm : Bool
  /-- Done within a group (čl. 210b). -/
  inGroup : Bool
  deriving DecidableEq, Repr

/-- Conduct: the prison sentence the court fixes for the act, in months (čl. 43 st. 2: full years and months). -/
abbrev Months := Nat

def kzSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25",
    article }

/-- The graver forms of trafficking, each with its own range: st. 4 'učinila službena osoba prilikom obavljanja službene dužnosti'
(at least ten years), st. 7 'prouzrokovano teže narušenje zdravlja, teška tjelesna povreda ili smrt' (at least ten years or
long-term prison), čl. 210b st. 2 'u okviru grupe' (at least ten years). -/
def graver210a : List (Exception Case) :=
  [{ source := kzSource "čl. 210a st. 4", holds := fun s => s.officialOnDuty = true },
   { source := kzSource "čl. 210a st. 7", holds := fun s => s.graveHarm = true },
   { source := kzSource "čl. 210b st. 1, 2", holds := fun s => s.inGroup = true }]

/-- Čl. 210a st. 2: "Ko vrbuje, navodi, preveze, preda, sakrije ili primi osobu koja nije navršila 18 godina života u svrhu
iskorištavanja prostitucijom ili drugim oblikom seksualnog iskorištavanja, prisilnim radom ili uslugama, … ili kakvim drugim
iskorištavanjem, bit će kažnjen kaznom zatvora najmanje 10 godina."

Conditions encoded: one of the six acts; a person under 18; the purpose of exploitation, of any kind; intent, so also knowledge of
the age (čl. 35 st. 1, 2: negligence only where the law says so, and st. 2 does not). No gain and no force or deceit are asked for
(st. 1 names those means for adults), and consent does not matter (st. 9). Compliant: 10 to 20 years (čl. 43 st. 1). -/
def range210a : Norm Case Months :=
  { source := kzSource "čl. 210a st. 2"
    scope := fun s => s.child = true ∧ s.act.trafficking = true ∧ s.purpose.exploitation = true ∧ s.age = .knew
    exceptions := graver210a
    deontic := .duty fun _ c => 120 ≤ c ∧ c ≤ 240 }

/-- Čl. 210g st. 4: "Ko osobu za koju je znao ili bio dužan i mogao znati da je dijete, radi zarade silom ili prijetnjom, obmanom,
prijevarom, zloupotrebom ovlašćenja ili teškog položaja ili odnosa zavisnosti, prisili ili navede na pružanje seksualnih usluga ili ko
koristi seksualne usluge tog djeteta uz naplatu, a znao je ili je morao i mogao znati za navedene okolnosti, kaznit će se kaznom
zatvora od tri do 15 godina."

Conditions encoded: a child; knew or should have known the age; one of the means; compelling or inducing to sexual services
for earnings, or using the services of such a child for payment (that limb asks for no earnings of the user: corrected in MH-1958). Allowed: any sentence from three to 15 years. -/
def range210g : Norm Case Months :=
  { source := kzSource "čl. 210g st. 4"
    scope := fun s => s.child = true ∧ s.age ≠ .couldNotKnow ∧ s.purpose = .prostitution ∧
      (s.earnings = true ∨ s.act = .useServices) ∧ s.byForceOrDeceit = true ∧ s.act ≠ .recruitMoveHide
    deontic := .permission fun _ c => 36 ≤ c ∧ c ≤ 180 }

/-- Witness: a private person, alone, by a false promise of a job brings one 16-year-old, whose age they know, to give sexual services,
and lives off it. -/
def witness : Case :=
  { child := true, act := .induce, purpose := .prostitution, earnings := true, byForceOrDeceit := true, age := .knew,
    officialOnDuty := false, graveHarm := false, inGroup := false }

/-- Under čl. 210a only: persuasion, with no deceit and not for earnings. -/
def persuaded : Case := { witness with earnings := false, byForceOrDeceit := false }

/-- Under čl. 210g st. 4 only: the perpetrator did not know the age but should have. -/
def carelessOfAge : Case := { witness with age := .shouldHaveKnown }

theorem applies210a : range210a.applies witness := by
  refine ⟨⟨rfl, rfl, rfl, rfl⟩, ?_⟩
  intro e he
  simp only [range210a, graver210a, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl <;> simp [witness]

theorem collide : Collide range210g range210a witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, rfl, .inl rfl, rfl, by decide⟩, applies210a,
    60, ⟨by decide, by decide⟩, fun h => absurd h.1 (by decide)⟩

/-- The witness in words: someone promises a 16-year-old, whose age they know, a job as a waitress, brings them by that deceit to give
sexual services and lives off it. They 'navodi' a person under 18 for exploitation by prostitution (čl. 210a st. 2: at least ten
years) and 'radi zarade … obmanom … navede' a child to sexual services (čl. 210g st. 4: three to 15 years). None of the graver forms
of trafficking is met, and no ground for mitigation. Five years is allowed by čl. 210g st. 4 and forbidden by čl. 210a st. 2. Neither
article names the other and the conditions cross. -/
theorem conflict : GenuineConflict range210g range210a :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := carelessOfAge) ⟨rfl, by decide, rfl, .inl rfl, rfl, by decide⟩ (fun h => Age.noConfusion h.2.2.2))
      (not_moreSpecific_of (t := persuaded) ⟨rfl, rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.2.2.2.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Čl. 210a st. 2 as the permission to impose any sentence within its range. -/
def range210aPermission : Norm Case Months :=
  { range210a with deontic := .permission fun _ c => 120 ≤ c ∧ c ≤ 240 }

/-- Čl. 210g st. 4 as the duty to stay within its range. -/
def range210gDuty : Norm Case Months :=
  { range210g with deontic := .duty fun _ c => 36 ≤ c ∧ c ≤ 180 }

/-- The reverse: 18 years is allowed by čl. 210a st. 2 and forbidden by čl. 210g st. 4. -/
theorem conflict_reverse : GenuineConflict range210aPermission range210gDuty :=
  ⟨witness,
    ⟨applies210a, Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, rfl, .inl rfl, rfl, by decide⟩,
      216, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := persuaded) ⟨rfl, rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.2.2.2.1))
      (not_moreSpecific_of (t := carelessOfAge) ⟨rfl, by decide, rfl, .inl rfl, rfl, by decide⟩ (fun h => Age.noConfusion h.2.2.2))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Read as two duties only, the ranges have common sentences (12 years is one), and nothing collides. -/
theorem common_sentence (s : Case) : ¬ Collide range210gDuty range210a s :=
  fun h => h.2.2 144 ⟨⟨by decide, by decide⟩, ⟨by decide, by decide⟩⟩

/-! ## The shared alternative alone, and the reading that settles it -/

/-- A norm read on a part of its cases only: the situations `e` embeds. Source, conditions and content are the norm's own. -/
def onPart {S : Type} (e : S → Case) (n : Norm Case Months) : Norm S Months :=
  { source := n.source
    scope := fun s => n.scope (e s)
    exceptions := n.exceptions.map fun x => { source := x.source, holds := fun s => x.holds (e s) }
    deontic := match n.deontic with
      | .duty f => .duty fun s c => f (e s) c
      | .permission p => .permission fun s c => p (e s) c }

/-- Inducing one child to prostitution, by earnings, means and knowledge of the age. -/
structure Inducing where
  earnings : Bool
  byForceOrDeceit : Bool
  age : Age
  deriving DecidableEq, Repr

def Inducing.case (s : Inducing) : Case :=
  { witness with earnings := s.earnings, byForceOrDeceit := s.byForceOrDeceit, age := s.age }

/-- Compared on inducing to prostitution alone, the conditions still cross. -/
theorem conflict_same_alternative :
    GenuineConflict (onPart Inducing.case range210g) (onPart Inducing.case range210a) := by
  refine ⟨⟨true, true, .knew⟩, ⟨⟨collide.1.1, ?_⟩, ⟨collide.2.1.1, ?_⟩, collide.2.2⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨true, true, .shouldHaveKnown⟩) ⟨rfl, by decide, rfl, .inl rfl, rfl, by decide⟩
        (fun h => Age.noConfusion h.2.2.2))
      (not_moreSpecific_of (t := ⟨false, false, .knew⟩) ⟨rfl, rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.2.2.2.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · intro x hx
    obtain ⟨y, hy, rfl⟩ := List.mem_map.1 hx
    exact collide.1.2 y hy
  · intro x hx
    obtain ⟨y, hy, rfl⟩ := List.mem_map.1 hx
    exact collide.2.1.2 y hy

/-- The same with a known age: earnings and means only. -/
structure KnownAge where
  earnings : Bool
  byForceOrDeceit : Bool
  deriving DecidableEq, Repr

def KnownAge.case (s : KnownAge) : Case := Inducing.case ⟨s.earnings, s.byForceOrDeceit, .knew⟩

/-- Reading not taken: only who knew the age is compared. Čl. 210g st. 4 is then narrower by the earnings and the means and prevails. -/
theorem settled_if_age_split :
    Settled (onPart KnownAge.case range210g) (onPart KnownAge.case range210a) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => ⟨rfl, rfl, rfl, rfl⟩, ⟨false, false⟩, ⟨rfl, rfl, rfl, rfl⟩, fun h => Bool.noConfusion h.2.2.2.2.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Concurrence (čl. 54)

Čl. 54 st. 1: 'Ako je počinitelj jednom radnjom ili s više radnji počinio više krivičnih djela … sud će najprije utvrditi kazne za
svako od tih krivičnih djela'. If the two provisions were two offences, each range would bound the sentence fixed for its own offence. -/

/-- The offence a sentence is fixed for, were they two. -/
inductive Offence where
  | first
  | second
  deriving DecidableEq, Repr

/-- A sentence fixed for one of two offences in concurrence. -/
structure Fixing where
  offence : Offence
  months : Months
  deriving DecidableEq, Repr

/-- `range210g`, allowing sentences for its own offence only. -/
def range210gIfTwo : Norm Case Fixing :=
  { source := range210g.source, scope := range210g.scope
    deontic := .permission fun _ f => f.offence = .first ∧ 36 ≤ f.months ∧ f.months ≤ 180 }

/-- `range210a`, bounding only the sentence for its own offence. -/
def range210aIfTwo : Norm Case Fixing :=
  { source := range210a.source, scope := range210a.scope
    deontic := .duty fun _ f => f.offence = .second → 120 ≤ f.months ∧ f.months ≤ 240 }

/-- On the reading not taken (two offences, each with its own sentence) nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide range210gIfTwo range210aIfTwo s := by
  intro ⟨_, _, f, ⟨h, _⟩, hn⟩
  exact hn fun h' => Offence.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih2229
