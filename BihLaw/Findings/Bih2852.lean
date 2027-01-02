import BihLaw.Defeasible

/-!
# BIH-2852: control of the efficacy of medicines and monitoring of residues: only the Office and the competent bodies (čl. 52 st. 2) vs also the national veterinary institutes (čl. 57 st. 1)

Formalized in MH-2012; **rejected** (`not_genuine`). State Zakon o veterinarstvu u Bosni i Hercegovini (Službeni glasnik BiH 34/02):
* čl. 52 st. 2: 'Veterinarske djelatnosti, koje obavlja isključivo Ured, nadležni organi entiteta i Brčko Distrikta i za njih se koncesija prema ovom zakonu ne može dodijeliti, djelatnosti su iz člana 51. tač. 2., 4., 9. (…), 11., 15., 25., 26.,
  37., 38., 49., 51., 52. i 54.'
* čl. 57 st. 1: 'NVI može osnivati Vijeće ministara Bosne i Hercegovine i vlada entiteta, koji na osnovu ispunjenih uslova, koncesije ili datih ovlaštenja i u skladu s ovim zakonom, mogu izvoditi djelatnosti iz člana 51. tač. 1., 6., … 15., … 51., 52., …'
* čl. 77 st. 3: 'Ministarstvo, ministarstvo entiteta, odnosno Brčko Distrikt može prenijeti svoja ovlaštenja na rukovodioca NVI kojem je nadređen.'

**Why nothing collides.** Čl. 57 gives an institute three titles: conditions met, a concession, 'ili datih ovlaštenja'. For the three activities in both lists (`common_activities`: 15, 51, 52) čl. 52 st. 2 shuts out the concession, and čl. 57 itself
asks that the institute act 'u skladu s ovim zakonom'. What is left is a power given to it, and čl. 77 st. 3 says how the authority gives it: it passes its own powers to the head of the institute below it. The institute then does the authority's
work on the authority's power. So each word keeps a use: 'isključivo' bars everybody who acts in their own right, the ban on concessions stands, and points 15, 51 and 52 in čl. 57 are for delegated work. This is an inference, no clause:
čl. 52 st. 2 does not name čl. 57 or 77. It is written as an exception of the reservation.

**Controls.** Without it the two lists, compared whole, cross, and the pair would be genuine (`conflict_if_no_delegation`). Compared activity by activity, as separate numbered facts, the rule on the institutes is the narrower one and prevails even
then (`settled_activity_by_activity`). An institute without a given power may not do the three (`institute_alone_barred`).
-/

namespace BihLaw.Findings.Bih2852

open BihLaw

inductive Body where
  /-- the Ured or a competent body of an entity or of Brčko -/
  | authority
  /-- a national veterinary institute (NVI) -/
  | institute
  | other
  deriving DecidableEq, Repr

inductive Title where
  | none
  | concession
  /-- a power the superior authority has given ('datih ovlaštenja', čl. 57 st. 1; čl. 77 st. 3) -/
  | givenPower
  deriving DecidableEq, Repr

structure Case where
  body : Body
  /-- the number of the activity in čl. 51 -/
  activity : Nat
  title : Title
  /-- the prescribed conditions (čl. 57 st. 1, 3) are met -/
  conditionsMet : Bool
  deriving DecidableEq, Repr

/-- čl. 52 st. 2 (point 9 with its own exceptions, which do not matter here: čl. 57 does not list it). -/
def reservedList : List Nat := [2, 4, 9, 11, 15, 25, 26, 37, 38, 49, 51, 52, 54]

/-- čl. 57 st. 1 -/
def instituteList : List Nat :=
  [1, 6, 7, 10, 12, 13, 14, 15, 16, 17, 18, 19, 22, 23, 24, 28, 29, 30, 31, 32, 33, 34, 35, 36, 39, 41, 42, 43, 46, 47, 48, 50, 51, 52, 55, 56, 58, 59, 61, 62, 64]

theorem common_activities : instituteList.filter (fun n => decide (n ∈ reservedList)) = [15, 51, 52] := by decide

def zvs (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o veterinarstvu u Bosni i Hercegovini", gazette := "Službeni glasnik BiH 34/02", article }

/-- Conduct: the body performs the activity. -/
abbrev Performs := Bool

/-- Čl. 57 st. 1 (quoted above). Conditions: an institute, a listed activity, the conditions met, and a title: a given power, or a concession where the law admits one ('u skladu s ovim zakonom', čl. 52 st. 2). -/
def instituteMay : Norm Case Performs :=
  { source := zvs "čl. 57 st. 1"
    scope := fun s => s.body = .institute ∧ s.activity ∈ instituteList ∧ s.conditionsMet = true ∧
      (s.title = .givenPower ∨ (s.title = .concession ∧ s.activity ∉ reservedList))
    deontic := .permission fun _ c => c = true }

/-- Čl. 52 st. 2 by its words alone. Conditions: a reserved activity, anybody but the authorities. Compliant: not performing it. -/
def reservedLiteral : Norm Case Performs :=
  { source := zvs "čl. 52 st. 2"
    scope := fun s => s.activity ∈ reservedList ∧ s.body ≠ .authority
    deontic := .duty fun _ c => c = false }

/-- Čl. 52 st. 2 read with čl. 57 st. 1 and čl. 77 st. 3: it does not reach an institute that acts on a power the authority has given it. -/
def reserved : Norm Case Performs :=
  { reservedLiteral with exceptions := [{ source := zvs "čl. 57 st. 1, čl. 77 st. 3", holds := fun s => s.body = .institute ∧ s.title = .givenPower }] }

/-- Wherever čl. 57 lets an institute do a reserved activity, it does so on a given power. -/
theorem no_collision (s : Case) : ¬ Collide instituteMay reserved s := by
  intro hc
  have hp := hc.1.1
  rcases hp.2.2.2 with h | h
  · exact hc.2.1.2 _ (List.mem_cons_self _ _) ⟨hp.1, h⟩
  · exact h.2 hc.2.1.1.1

/-- **The rejection.** -/
theorem not_genuine : ¬ GenuineConflict instituteMay reserved :=
  fun ⟨s, h⟩ => no_collision s h.1

/-! ## Controls -/

/-- An institute has the residues in food monitored on a power given by the authority above it. -/
def delegated : Case := { body := .institute, activity := 51, title := .givenPower, conditionsMet := true }

/-- Without a given power the reservation binds the institute, also one that holds a concession. -/
theorem institute_alone_barred (t : Title) (h : t ≠ .givenPower) : reserved.applies { delegated with title := t } := by
  refine ⟨⟨(by decide : 51 ∈ reservedList), fun e => Body.noConfusion e⟩, ?_⟩
  intro e he
  simp only [reserved, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  exact fun hh => h hh.2

/-- The reading not taken: 'isključivo' bars an institute with a given power too. The lists compared whole cross. -/
theorem conflict_if_no_delegation : GenuineConflict instituteMay reservedLiteral :=
  ⟨delegated,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, rfl, Or.inl rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨(by decide : 51 ∈ reservedList), fun e => Body.noConfusion e⟩,
      true, rfl, fun h => Bool.noConfusion h⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { delegated with activity := 1 }) ⟨rfl, by decide, rfl, Or.inl rfl⟩
        (fun h => absurd h.1 (by decide : ¬ (1 ∈ reservedList))))
      (not_moreSpecific_of (t := { delegated with body := .other }) ⟨(by decide : 51 ∈ reservedList), fun e => Body.noConfusion e⟩
        (fun h => Body.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- One activity `n` taken by itself in both articles. -/
def instituteMayFor (n : Nat) : Norm Case Performs :=
  { instituteMay with scope := fun s => instituteMay.scope s ∧ s.activity = n }

def reservedFor (n : Nat) : Norm Case Performs :=
  { reservedLiteral with scope := fun s => reservedLiteral.scope s ∧ s.activity = n }

/-- Even without the delegation, for each common activity the rule on the institutes is strictly narrower and prevails. -/
theorem settled_activity_by_activity (n : Nat) (h : n ∈ reservedList) : Settled (instituteMayFor n) (reservedFor n) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ ht => ⟨⟨ht.2 ▸ h, fun e => Body.noConfusion (ht.1.1.symm.trans e)⟩, ht.2⟩,
      { body := .other, activity := n, title := .none, conditionsMet := false },
      ⟨⟨h, fun e => Body.noConfusion e⟩, rfl⟩, fun ht => Body.noConfusion ht.1.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih2852
