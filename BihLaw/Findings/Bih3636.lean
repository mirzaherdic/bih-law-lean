import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3636: paid use of the sexual services of a trafficked child of 15 or more: six months to five years (Brčko Krivični zakon čl. 207h st. 2) vs ten to 20 years (čl. 207b st. 3)

The Krivični zakon Brčko distrikta (19/20, consolidated text, with 3/24 and 14/24 applied in corpus/). Formalized in MH-2445.

Modelling choices.
* Conduct: the sentence the court fixes for the one act. Čl. 49 st. 1 binds it to 'granicama koje su zakonom propisane za to krivično
  djelo'. Mitigation (čl. 50, 51) needs a ground; the witness has none.
* One offence or two: the same person, the same use of the same child's sexual services. Čl. 207b st. 3 adds only what the user knew (a
  victim of trafficking), čl. 207h st. 2 only the payment. The trafficking itself is the act of others. If using a victim were seen as a
  second harm, nothing would collide (`no_collision_if_two`).
* Specialty. As written the conditions cross (`conflict`), also when only the use of a 16-year-old's sexual services is compared
  (`conflict_same_alternative`): čl. 207h needs payment, čl. 207b awareness of the trafficking. The readings not taken:
  `settled_if_always_paid` (čl. 207b prevails), `settled_if_only_aware_users` (čl. 207h prevails), both together `conflict_if_both`.
* Later rule: provisions of one act are not ordered by *posterior*; 14/24 left the older article in force.
-/

namespace BihLaw.Findings.Bih3636

/-- What the user does. -/
inductive Act where
  /-- 'koristi seksualne usluge' (both paragraphs) -/
  | useSexual
  /-- 'omogući drugom korištenje' (čl. 207b st. 3) -/
  | enableOther
  /-- 'koristi … druge vidove eksploatacije djeteta' (čl. 207b st. 3) -/
  | useOther
  /-- None of these. -/
  | none
  deriving DecidableEq, Repr

/-- What the perpetrator knew of the victim's age. -/
inductive Age where
  /-- 'znao je' -/
  | knew
  /-- Thought it possible that the victim is a child and accepted it (eventual intent, čl. 37 st. 3). -/
  | accepted
  /-- 'bio dužan i mogao znati' -/
  | shouldHaveKnown
  /-- None of these. -/
  | couldNotKnow
  deriving DecidableEq, Repr

/-- Intent as to the age (čl. 35 st. 1, 2: negligence only where the law says so; čl. 37). -/
def Age.intent : Age → Bool
  | .knew | .accepted => true
  | _ => false

/-- One person's act towards another. -/
structure Case where
  /-- The other is under 18 ('dijete', čl. 2 st. 13). -/
  child : Bool
  /-- 'navršilo 15 godina' (čl. 207h st. 2). -/
  turned15 : Bool
  act : Act
  /-- 'uz davanje bilo kakve naknade ili protivusluge' (čl. 207h st. 2). -/
  paid : Bool
  age : Age
  /-- The child is a victim of trafficking and the user 'bio je svjestan' of it (čl. 207b st. 3). -/
  awareOfTrafficking : Bool
  /-- Within an organised criminal group (čl. 207b st. 5). -/
  inGroup : Bool
  /-- An official in the exercise of duty (čl. 207b st. 6). -/
  officialOnDuty : Bool
  /-- Grievous injury, grave harm to health or death followed (čl. 207b st. 7). -/
  graveHarm : Bool
  deriving DecidableEq, Repr

/-- Conduct: the prison sentence the court fixes for the act, in months (čl. 43 st. 2). -/
abbrev Months := Nat

def kzSource (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Krivični zakon Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24", article }

/-- The graver forms of trafficking in children by who acts or what follows, each with its own range: st. 5 'u sastavu organizovane
kriminalne grupe' and st. 6 'službeno lice u vršenju službe' (at least 12 years), st. 7 'teška tjelesna povreda, teško narušavanje
zdravlja ili smrt' (at least 15). -/
def graver207b : List (Exception Case) :=
  [{ source := kzSource "čl. 207b st. 5", holds := fun s => s.inGroup = true },
   { source := kzSource "čl. 207b st. 6", holds := fun s => s.officialOnDuty = true },
   { source := kzSource "čl. 207b st. 7", holds := fun s => s.graveHarm = true }]

/-- Čl. 207b st. 3: "Ko koristi ili omogući drugom korištenje seksualnih usluga ili drugih vidova eksploatacije djeteta, a bio je svjestan
da je riječ o žrtvi trgovine ljudima, kaznit će se kaznom zatvora od deset do 20 godina."

Conditions encoded: one of the acts; a child; awareness that it is a victim of trafficking; intent as to the age. No payment is asked
for. The graver forms of st. 5 to 7 are exceptions. -/
def range207b3 : Norm Case Months :=
  { source := kzSource "čl. 207b st. 3"
    scope := fun s => s.child = true ∧ s.act ≠ .none ∧ s.awareOfTrafficking = true ∧ s.age.intent = true
    exceptions := graver207b
    deontic := .duty fun _ c => 120 ≤ c ∧ c ≤ 240 }

/-- Čl. 207h st. 2: "Ko koristi seksualne usluge djeteta koje je navršilo 15 godina uz davanje bilo kakve naknade ili protivusluge, a znao
je ili je bio dužan i mogao znati da se radi o djetetu, kaznit će se kaznom zatvora od šest mjeseci do pet godina."

Conditions encoded: use of sexual services; a child of 15 or more; payment; knew or should have known the age. St. 3 grades only the
offence of st. 1. -/
def range207h2 : Norm Case Months :=
  { source := kzSource "čl. 207h st. 2"
    scope := fun s => s.child = true ∧ s.turned15 = true ∧ s.act = .useSexual ∧ s.paid = true ∧ s.age ≠ .couldNotKnow
    deontic := .duty fun _ c => 6 ≤ c ∧ c ≤ 60 }

/-- Witness: a client pays for the sexual services of a 16-year-old and knows both the age and that the child was sold into prostitution. -/
def witness : Case :=
  { child := true, turned15 := true, act := .useSexual, paid := true, age := .knew, awareOfTrafficking := true,
    inGroup := false, officialOnDuty := false, graveHarm := false }

/-- Under čl. 207h only: the client knows nothing of a trafficking. -/
def unaware : Case := { witness with awareOfTrafficking := false }

/-- Under čl. 207b only: the services are used without payment. -/
def unpaid : Case := { witness with paid := false }

theorem collide : Collide range207h2 range207b3 witness := by
  refine ⟨⟨by simp [range207h2, range207b3, graver207b, witness, unaware, unpaid, Age.intent], by simp [range207h2, range207b3, graver207b, witness, unaware, unpaid, Age.intent]⟩, ⟨by simp [range207h2, range207b3, graver207b, witness, unaware, unpaid, Age.intent], by simp [range207h2, range207b3, graver207b, witness, unaware, unpaid, Age.intent]⟩, ?_⟩
  intro c ⟨h₁, h₂⟩
  exact absurd (Nat.le_trans h₂.1 h₁.2) (by decide)

/-- The witness in words: a client pays for the sexual services of a 16-year-old, knowing the age and that the child was sold into
prostitution. They use the services of a child of 15 or more for payment (čl. 207h st. 2: six months to five years) and use the sexual
services of a child, aware that it is a victim of trafficking (čl. 207b st. 3: ten to 20 years). Every sentence breaks one of the two
ranges. Neither paragraph names the other and the conditions cross. -/
theorem conflict :
    GenuineConflict range207h2 range207b3 :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := unaware) (by simp [range207h2, range207b3, graver207b, witness, unaware, unpaid, Age.intent]) (by simp [range207h2, range207b3, graver207b, witness, unaware, unpaid, Age.intent]))
      (not_moreSpecific_of (t := unpaid) (by simp [range207h2, range207b3, graver207b, witness, unaware, unpaid, Age.intent]) (by simp [range207h2, range207b3, graver207b, witness, unaware, unpaid, Age.intent]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The shared alternative alone, and the readings that settle it -/

/-- A norm read on a part of its cases only: the situations `e` embeds. Source, conditions and content are the norm's own. -/
def onPart {S : Type} (e : S → Case) (n : Norm Case Months) : Norm S Months :=
  { source := n.source
    scope := fun s => n.scope (e s)
    exceptions := n.exceptions.map fun x => { source := x.source, holds := fun s => x.holds (e s) }
    deontic := match n.deontic with
      | .duty f => .duty fun s c => f (e s) c
      | .permission p => .permission fun s c => p (e s) c }

theorem collide_part {S : Type} (e : S → Case) (s : S) (h : e s = witness) :
    Collide (onPart e range207h2) (onPart e range207b3) s := by
  have hc := collide
  rw [← h] at hc
  refine ⟨⟨hc.1.1, ?_⟩, ⟨hc.2.1.1, ?_⟩, hc.2.2⟩
  · intro x hx
    obtain ⟨y, hy, rfl⟩ := List.mem_map.1 hx
    exact hc.1.2 y hy
  · intro x hx
    obtain ⟨y, hy, rfl⟩ := List.mem_map.1 hx
    exact hc.2.1.2 y hy

/-- Use of the sexual services of a child of 16, whose age is known. -/
structure Using where
  paid : Bool
  aware : Bool
  deriving DecidableEq, Repr

def Using.case (s : Using) : Case := { witness with paid := s.paid, awareOfTrafficking := s.aware }

/-- Compared on the use of the sexual services of a child of 16 alone, the conditions still cross. -/
theorem conflict_same_alternative :
    GenuineConflict (onPart Using.case range207h2) (onPart Using.case range207b3) :=
  ⟨⟨true, true⟩, collide_part _ _ rfl,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨true, false⟩) (by simp [onPart, range207h2, range207b3, graver207b, witness, unaware, unpaid, Using.case, Age.intent]) (by simp [onPart, range207h2, range207b3, graver207b, witness, unaware, unpaid, Using.case, Age.intent]))
      (not_moreSpecific_of (t := ⟨false, true⟩) (by simp [onPart, range207h2, range207b3, graver207b, witness, unaware, unpaid, Using.case, Age.intent]) (by simp [onPart, range207h2, range207b3, graver207b, witness, unaware, unpaid, Using.case, Age.intent]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Reading not taken: 'koristi seksualne usluge' always means for payment (`Bool`: aware of the trafficking). Čl. 207b st. 3 is then the
narrower and prevails. Against it: čl. 207h st. 2 writes the payment as a condition of its own. -/
theorem settled_if_always_paid :
    Settled (onPart (fun x : Bool => Using.case ⟨true, x⟩) range207b3)
      (onPart (fun x : Bool => Using.case ⟨true, x⟩) range207h2) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨by intro x hx; revert hx; cases x <;> simp [onPart, range207h2, range207b3, graver207b, witness, unaware, unpaid, Using.case, Age.intent], false, by simp [onPart, range207h2, range207b3, graver207b, witness, unaware, unpaid, Using.case, Age.intent], by simp [onPart, range207h2, range207b3, graver207b, witness, unaware, unpaid, Using.case, Age.intent]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Reading not taken: only users aware of the trafficking are compared (`Bool`: paid). Čl. 207h st. 2 is then the narrower and prevails. -/
theorem settled_if_only_aware_users :
    Settled (onPart (fun x : Bool => Using.case ⟨x, true⟩) range207h2)
      (onPart (fun x : Bool => Using.case ⟨x, true⟩) range207b3) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨by intro x hx; revert hx; cases x <;> simp [onPart, range207h2, range207b3, graver207b, witness, unaware, unpaid, Using.case, Age.intent], false, by simp [onPart, range207h2, range207b3, graver207b, witness, unaware, unpaid, Using.case, Age.intent], by simp [onPart, range207h2, range207b3, graver207b, witness, unaware, unpaid, Using.case, Age.intent]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Both of those readings together: the conditions are the same and no rule decides. -/
theorem conflict_if_both :
    GenuineConflict (onPart (fun _ : Unit => witness) range207h2) (onPart (fun _ : Unit => witness) range207b3) :=
  ⟨(), collide_part _ _ rfl,
    unsettled_within_act rfl rfl (fun _ => by simp [onPart, range207h2, range207b3, graver207b, witness, unaware, unpaid, Using.case, Age.intent])
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Concurrence (čl. 54)

Čl. 54 st. 1: 'Ako je izvršilac jednom radnjom ili s više radnji izvršio više krivičnih djela … sud će prvo utvrditi kazne za svako od
tih krivičnih djela'. If the two provisions were two offences, each range would bound the sentence fixed for its own offence. -/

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

/-- A range that speaks only of the sentence for its own offence. -/
def ifTwo (o : Offence) (n : Norm Case Months) : Norm Case Fixing :=
  { source := n.source, scope := n.scope, exceptions := n.exceptions
    deontic := match n.deontic with
      | .duty f => .duty fun s x => x.offence = o → f s x.months
      | .permission p => .permission fun s x => x.offence = o ∧ p s x.months }

/-- On the reading not taken (two offences) nothing collides: the range of the one does not touch a sentence fixed for the other. -/
theorem no_collision_if_two (s : Case) : ¬ Collide (ifTwo .first range207h2) (ifTwo .second range207b3) s := by
  intro ⟨_, _, h⟩
  exact h ⟨.first, 6⟩ ⟨fun _ => ⟨by decide, by decide⟩, fun h' => Offence.noConfusion h'⟩

end BihLaw.Findings.Bih3636
