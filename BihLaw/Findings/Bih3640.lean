import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3640: a teacher who uses their position for intercourse with an entrusted juvenile of 16: six months to five years (Brčko Krivični zakon čl. 202 st. 2) vs one to ten years (čl. 207e st. 1)

The Krivični zakon Brčko distrikta (19/20, consolidated text, with 3/24 and 14/24 applied in corpus/). Formalized in MH-2445.

Modelling choices.
* Conduct: the sentence the court fixes for the one act. Čl. 49 st. 1 binds it to 'granicama koje su zakonom propisane za to krivično
  djelo'. Mitigation (čl. 50, 51) needs a ground; the witness has none.
* A range is read as a permission to impose any sentence within it and a duty to stay within it. Eight months is allowed by čl. 202 and
  forbidden by čl. 207e (`conflict`); eight years the reverse (`conflict_reverse`). As two duties only they meet at one to five years
  (`common_sentence`).
* One offence or two: the same person, act and juvenile, and the same trust abused. The other reading is `no_collision_if_two`.
* 'Maloljetnik' (čl. 202) is not defined in this law any more. It is read as 14 to 17, as in the law on juveniles in criminal proceedings
  (čl. 2 st. 3), the narrowest use of the word in the District's law; without a lower age čl. 202 is only wider. 16 falls under every reading.
* Specialty. As written the conditions cross (`conflict`): čl. 202 needs the use of the position and reaches a juvenile of 14; čl. 207e
  starts at 15 and asks for no use of the position. 'Maloljetnik' is a class and is compared whole. This is the weak point. If only
  juveniles of 15 and more are compared, čl. 202 is the narrower and prevails (`settled_if_only_from_fifteen`): the teacher who abuses the
  position would then get the milder range and the one who does not the heavier. If intercourse with an entrusted child always uses the
  position, čl. 207e is the narrower and prevails (`settled_if_position_always_used`). With both, the conditions are the same and the
  conflict is genuine (`conflict_if_both`).
* For a juvenile of 14 čl. 207d st. 2 (three to 12 years) punishes the same act too. No clause takes that case out of čl. 202, so it stays in
  its conditions; the witness is 16 and is not touched.
* Later rule: provisions of one act are not ordered by *posterior*; 14/24 added čl. 207e and left čl. 202 as it was.
-/

namespace BihLaw.Findings.Bih3640

/-- What the person does. -/
inductive Act where
  /-- 'izvrši s njim spolni odnos' (čl. 202), 'učini obljubu' (čl. 207e), or an act equated with it -/
  | intercourse
  /-- 'navede da učini spolni odnos … s trećim licem' (čl. 207e) -/
  | induceWithThird
  /-- None of these. -/
  | none
  deriving DecidableEq, Repr

/-- One person's intended act with a young person whose age they know. -/
structure Case where
  /-- Completed years of age. -/
  years : Nat
  /-- 'povjeren radi učenja, odgoja, čuvanja ili njege' (čl. 202), 'povjereno na čuvanje, učenje, vaspitanje, staranje ili njegu'
  (čl. 207e), to a teacher, parent, relative or any other person ('ili drugo lice' in both). -/
  entrusted : Bool
  /-- 'iskorištavajući svoj položaj ili odnos prema maloljetniku' (čl. 202 st. 2). -/
  usesPosition : Bool
  act : Act
  deriving DecidableEq, Repr

/-- Conduct: the prison sentence the court fixes for the act, in months (čl. 43 st. 2). -/
abbrev Months := Nat

def kzSource (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Krivični zakon Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24", article }

/-- Čl. 202 st. 2: "Nastavnik, odgojitelj, roditelj, usvojilac, staralac, očuh, maćeha ili drugo lice koje iskorištavajući svoj položaj ili
odnos prema maloljetniku koji joj je povjeren radi učenja, odgoja, čuvanja ili njege izvrši s njim spolni odnos ili s njim izjednačenu
spolnu radnju, kaznit će se kaznom zatvora od šest mjeseci do pet godina."

Conditions encoded: a juvenile; entrusted; use of the position; intercourse. -/
def scope202 (s : Case) : Prop :=
  14 ≤ s.years ∧ s.years < 18 ∧ s.entrusted = true ∧ s.usesPosition = true ∧ s.act = .intercourse

/-- Čl. 207e st. 1: "Srodnik po krvi … očuh, maćeha, usvojilac, staratelj, nastavnik, vaspitač, ljekar, vjerski službenik ili drugo lice koja
učini obljubu ili s njom izjednačenu spolnu radnju s djetetom koje je navršilo 15 godina koje mu je povjereno na čuvanje, učenje,
vaspitanje, staranje ili njegu ili ga navede da učini spolni odnos ili s njim izjednačenu spolnu radnju s trećim licem, kaznit će se
kaznom zatvora od jedne do deset godina." Čl. 2 st. 13: "Dijete je lice koje nije navršilo 18 godina života."

Conditions encoded: a child of 15 or more; entrusted; intercourse, or inducing it with a third person. -/
def scope207e (s : Case) : Prop :=
  15 ≤ s.years ∧ s.years < 18 ∧ s.entrusted = true ∧ s.act ≠ .none

/-- Čl. 202 st. 2 as a permission: the court may fix six months to five years. -/
def may202 : Norm Case Months :=
  { source := kzSource "čl. 202 st. 2", scope := scope202, deontic := .permission fun _ c => 6 ≤ c ∧ c ≤ 60 }

/-- Čl. 207e st. 1 as a duty: the sentence must be one to ten years. -/
def must207e : Norm Case Months :=
  { source := kzSource "čl. 207e st. 1", scope := scope207e, deontic := .duty fun _ c => 12 ≤ c ∧ c ≤ 120 }

/-- Čl. 202 st. 2 as a duty. -/
def must202 : Norm Case Months := { may202 with deontic := .duty fun _ c => 6 ≤ c ∧ c ≤ 60 }

/-- Čl. 207e st. 1 as a permission. -/
def may207e : Norm Case Months := { must207e with deontic := .permission fun _ c => 12 ≤ c ∧ c ≤ 120 }

/-- Witness: a teacher uses their position to have intercourse with a pupil of 16, who agrees. -/
def witness : Case := { years := 16, entrusted := true, usesPosition := true, act := .intercourse }

/-- Under čl. 202 only: the pupil is 14. -/
def fourteen : Case := { witness with years := 14 }

/-- Under čl. 207e only: the teacher does not use the position. -/
def noAbuse : Case := { witness with usesPosition := false }

theorem collide : Collide may202 must207e witness := by
  refine ⟨⟨by simp [may202, must207e, may207e, must202, scope202, scope207e, witness, fourteen, noAbuse], by simp [may202, must207e, may207e, must202, scope202, scope207e, witness, fourteen, noAbuse]⟩, ⟨by simp [may202, must207e, may207e, must202, scope202, scope207e, witness, fourteen, noAbuse], by simp [may202, must207e, may207e, must202, scope202, scope207e, witness, fourteen, noAbuse]⟩, ?_⟩
  exact ⟨8, by decide, by decide⟩

/-- The witness in words: a teacher uses their position to have intercourse with a pupil of 16, who agrees. The pupil is a juvenile
entrusted to them (čl. 202 st. 2: six months to five years) and a child of 15 or more entrusted to them (čl. 207e st. 1: one to ten
years). Čl. 202 allows eight months, čl. 207e forbids it. Neither article names the other and the conditions cross. -/
theorem conflict :
    GenuineConflict may202 must207e :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := fourteen) (by simp [may202, must207e, may207e, must202, scope202, scope207e, witness, fourteen, noAbuse]) (by simp [may202, must207e, may207e, must202, scope202, scope207e, witness, fourteen, noAbuse]))
      (not_moreSpecific_of (t := noAbuse) (by simp [may202, must207e, may207e, must202, scope202, scope207e, witness, fourteen, noAbuse]) (by simp [may202, must207e, may207e, must202, scope202, scope207e, witness, fourteen, noAbuse]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_reverse : Collide may207e must202 witness := by
  refine ⟨⟨by simp [may202, must207e, may207e, must202, scope202, scope207e, witness, fourteen, noAbuse], by simp [may202, must207e, may207e, must202, scope202, scope207e, witness, fourteen, noAbuse]⟩, ⟨by simp [may202, must207e, may207e, must202, scope202, scope207e, witness, fourteen, noAbuse], by simp [may202, must207e, may207e, must202, scope202, scope207e, witness, fourteen, noAbuse]⟩, ?_⟩
  exact ⟨96, by decide, by decide⟩

/-- The other direction: čl. 207e allows eight years, čl. 202 ends at five. No mitigation can touch this one. -/
theorem conflict_reverse :
    GenuineConflict may207e must202 :=
  ⟨witness, collide_reverse,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := noAbuse) (by simp [may202, must207e, may207e, must202, scope202, scope207e, witness, fourteen, noAbuse]) (by simp [may202, must207e, may207e, must202, scope202, scope207e, witness, fourteen, noAbuse]))
      (not_moreSpecific_of (t := fourteen) (by simp [may202, must207e, may207e, must202, scope202, scope207e, witness, fourteen, noAbuse]) (by simp [may202, must207e, may207e, must202, scope202, scope207e, witness, fourteen, noAbuse]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- As two duties the ranges meet at one to five years. -/
theorem common_sentence (c : Nat) : ((6 ≤ c ∧ c ≤ 60) ∧ (12 ≤ c ∧ c ≤ 120)) ↔ (12 ≤ c ∧ c ≤ 60) := by omega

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
    Collide (onPart e may202) (onPart e must207e) s := by
  have hc := collide
  rw [← h] at hc
  refine ⟨⟨hc.1.1, ?_⟩, ⟨hc.2.1.1, ?_⟩, hc.2.2⟩
  · intro x hx
    obtain ⟨y, hy, rfl⟩ := List.mem_map.1 hx
    exact hc.1.2 y hy
  · intro x hx
    obtain ⟨y, hy, rfl⟩ := List.mem_map.1 hx
    exact hc.2.1.2 y hy

/-- Intercourse of a teacher with a pupil of 14 or of 16. -/
structure Teaching where
  sixteen : Bool
  usesPosition : Bool
  deriving DecidableEq, Repr

def Teaching.case (s : Teaching) : Case :=
  { witness with years := if s.sixteen then 16 else 14, usesPosition := s.usesPosition }

/-- Compared on intercourse alone, without inducing it with a third person, the conditions still cross. -/
theorem conflict_same_alternative :
    GenuineConflict (onPart Teaching.case may202) (onPart Teaching.case must207e) :=
  ⟨⟨true, true⟩, collide_part _ _ rfl,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨false, true⟩) (by simp [onPart, may202, must207e, may207e, must202, scope202, scope207e, witness, fourteen, noAbuse, Teaching.case]) (by simp [onPart, may202, must207e, may207e, must202, scope202, scope207e, witness, fourteen, noAbuse, Teaching.case]))
      (not_moreSpecific_of (t := ⟨true, false⟩) (by simp [onPart, may202, must207e, may207e, must202, scope202, scope207e, witness, fourteen, noAbuse, Teaching.case]) (by simp [onPart, may202, must207e, may207e, must202, scope202, scope207e, witness, fourteen, noAbuse, Teaching.case]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Reading not taken: only juveniles of 15 and more are compared (`Bool`: uses the position). Čl. 202 is then the narrower and prevails. -/
theorem settled_if_only_from_fifteen :
    Settled (onPart (fun x : Bool => Teaching.case ⟨true, x⟩) may202)
      (onPart (fun x : Bool => Teaching.case ⟨true, x⟩) must207e) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨by intro x hx; revert hx; cases x <;> simp [onPart, may202, must207e, may207e, must202, scope202, scope207e, witness, fourteen, noAbuse, Teaching.case], false, by simp [onPart, may202, must207e, may207e, must202, scope202, scope207e, witness, fourteen, noAbuse, Teaching.case], by simp [onPart, may202, must207e, may207e, must202, scope202, scope207e, witness, fourteen, noAbuse, Teaching.case]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Čl. 207d st. 2 (three to 12 years): the act of st. 1 with a child under 15, by a teacher, parent or other person the child is entrusted
to 'radi učenja, vaspitanja, čuvanja, staranja ili njege'. Added in the comparison of the two formalizations (MH-2529). -/
def scope207d2 (s : Case) : Prop :=
  s.years < 15 ∧ s.entrusted = true ∧ s.act ≠ .none

/-- The main doubt in full: čl. 207d st. 2 and čl. 207e st. 1 share the juveniles out by age, and together they cover every case of čl. 202
st. 2 and more. Against the two read as one rule čl. 202 st. 2 is strictly narrower, by the use of the position. -/
theorem narrower_than_both_together :
    (∀ s, scope202 s → scope207d2 s ∨ scope207e s) ∧ ∃ s, (scope207d2 s ∨ scope207e s) ∧ ¬ scope202 s := by
  refine ⟨fun s ⟨_, h18, he, _, ha⟩ => ?_, noAbuse, Or.inr (by simp [scope207e, noAbuse, witness]),
    by simp [scope202, noAbuse, witness]⟩
  by_cases h : s.years < 15
  · exact Or.inl ⟨h, he, by simp [ha]⟩
  · exact Or.inr ⟨Nat.le_of_not_lt h, h18, he, by simp [ha]⟩

/-- Reading not taken: intercourse with an entrusted child always uses the position (`Bool`: 16, not 14). Čl. 207e is then the narrower
and prevails. -/
theorem settled_if_position_always_used :
    Settled (onPart (fun x : Bool => Teaching.case ⟨x, true⟩) must207e)
      (onPart (fun x : Bool => Teaching.case ⟨x, true⟩) may202) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨by intro x hx; revert hx; cases x <;> simp [onPart, may202, must207e, may207e, must202, scope202, scope207e, witness, fourteen, noAbuse, Teaching.case], false, by simp [onPart, may202, must207e, may207e, must202, scope202, scope207e, witness, fourteen, noAbuse, Teaching.case], by simp [onPart, may202, must207e, may207e, must202, scope202, scope207e, witness, fourteen, noAbuse, Teaching.case]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Both of those readings together: the conditions are the same and no rule decides. -/
theorem conflict_if_both :
    GenuineConflict (onPart (fun _ : Unit => witness) may202) (onPart (fun _ : Unit => witness) must207e) :=
  ⟨(), collide_part _ _ rfl,
    unsettled_within_act rfl rfl (fun _ => by simp [onPart, may202, must207e, may207e, must202, scope202, scope207e, witness, fourteen, noAbuse, Teaching.case])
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
theorem no_collision_if_two (s : Case) : ¬ Collide (ifTwo .first may202) (ifTwo .second must207e) s := by
  intro ⟨_, _, _, ⟨h₁, _⟩, h₂⟩
  exact h₂ fun h => Offence.noConfusion (h₁.symm.trans h)

end BihLaw.Findings.Bih3640
