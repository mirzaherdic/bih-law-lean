import BihLaw.Defeasible

/-!
# BIH-3562, second formalization (cross-check, MH-2533)

State Krivični zakon, fine of a legal person: čl. 144 st. 1 and 2 against čl. 132 st. 1 and 2. Written from the articles
alone. Amounts in KM.
-/

namespace BihLaw.Findings.Bih3562CrossCheck

def kz (article : String) : Source :=
  { jurisdiction := .state
    rank := .law
    act := "Krivični zakon Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23"
    article := article }

/-- The two classes of offences of čl. 144: st. 1 'novčanom kaznom ili kaznom zatvora do tri godine', st. 2 'kaznom zatvora
preko tri godine'. Together they take in every offence. -/
inductive Band where
  | upToThree
  | overThree
  deriving DecidableEq

/-- A legal person is sentenced for one offence. No confiscation of property is imposed beside the fine (čl. 135 st. 2), and
the sentence is not a conditional one (čl. 136). -/
structure Case where
  /-- Čl. 122 st. 1: not BiH, an entity, Brčko District, a canton, city, municipality or local community. -/
  coveredLegalPerson : Bool
  /-- Čl. 124, 143: responsible for an offence of the laws of BiH committed in its name, for its account or benefit. -/
  responsible : Bool
  /-- Čl. 126 st. 1: no penalty is imposed on a legal person in bankruptcy. -/
  inBankruptcy : Bool
  band : Band
  /-- Property damage the offence caused to another. -/
  damage : Nat
  /-- Unlawful property gain obtained by the offence. -/
  gain : Nat

/-- A fine is imposed on a legal person under chapter XIV. -/
def fined (s : Case) : Prop :=
  s.coveredLegalPerson = true ∧ s.responsible = true

/-- Čl. 126 st. 1: 'pravnoj osobi u stečaju ne izriče kazna'. -/
def bankruptcy : Exception Case :=
  { source := kz "čl. 126 st. 1", holds := fun s => s.inBankruptcy = true }

/-- What čl. 144 lets the court impose. St. 1: 'kazniti novčanom kaznom do 850.000 KM ili do deseterostrukog iznosa štete
prouzrokovane ili imovinske koristi pribavljene krivičnim djelom'. St. 2: 'najmanje 2.500.000 KM ili do dvadeseterostrukog
iznosa štete … ili imovinske koristi'. The first limb of st. 2 has no ceiling of its own; read here up to the 5.000.000 KM of
čl. 132 st. 1, so that it adds nothing to the collision. -/
def Allowed (s : Case) (fine : Nat) : Prop :=
  match s.band with
  | .upToThree => fine ≤ 850000 ∨ fine ≤ 10 * s.damage ∨ fine ≤ 10 * s.gain
  | .overThree => (2500000 ≤ fine ∧ fine ≤ 5000000) ∨ fine ≤ 20 * s.damage ∨ fine ≤ 20 * s.gain

/-- Čl. 144 st. 1 and 2, read together: the fines for all offences. -/
def power : Norm Case Nat :=
  { source := kz "čl. 144 st. 1, 2", scope := fined, exceptions := [bankruptcy], deontic := .permission Allowed }

/-- Čl. 132 st. 1: 'ne može biti manja od 5.000 KM niti veća od 5.000.000 KM'. St. 2: 'Ako je krivičnim djelom pravne osobe
prouzrokovana drugom imovinska šteta ili pribavljena protupravna imovinska korist, najveća mjera izrečene novčane kazne može
iznositi dvostruki iznos te štete, odnosno koristi.' Read here in the widest way: st. 2 only adds a second ceiling, and the
higher one counts. No words such as 'osim u slučajevima propisanim ovim zakonom' (čl. 46 st. 2, 3) follow. -/
def Within (s : Case) (fine : Nat) : Prop :=
  5000 ≤ fine ∧ (fine ≤ 5000000 ∨ fine ≤ 2 * s.damage ∨ fine ≤ 2 * s.gain)

/-- Čl. 132 st. 1 and 2: the limits of every fine of a legal person. -/
def limit : Norm Case Nat :=
  { source := kz "čl. 132 st. 1, 2", scope := fined, exceptions := [bankruptcy], deontic := .duty Within }

/-- A company is responsible for an offence that caused another property damage of 1.000.000 KM and brought no gain. -/
def witness (b : Band) : Case :=
  { coveredLegalPerson := true, responsible := true, inBankruptcy := false, band := b, damage := 1000000, gain := 0 }

theorem collides (b : Band) : Collide power limit (witness b) := by
  refine ⟨⟨⟨rfl, rfl⟩, by simp [power, bankruptcy, witness]⟩, ⟨⟨rfl, rfl⟩, by simp [limit, bankruptcy, witness]⟩,
    10000000, ?_, ?_⟩
  · cases b
    · exact Or.inr (Or.inl (by decide : 10000000 ≤ 10 * 1000000))
    · exact Or.inr (Or.inl (by decide : 10000000 ≤ 20 * 1000000))
  · intro h
    have h' : 10000000 ≤ 5000000 ∨ 10000000 ≤ 2 * 1000000 ∨ 10000000 ≤ 2 * 0 := h.2
    exact absurd h' (by decide)

/-- A fine of 10.000.000 KM for the witness: ten times the damage (st. 1; under st. 2 up to twenty times), but over
5.000.000 KM and over twice the damage. Čl. 144 st. 1 and 2 together and čl. 132 speak of the same cases (every fine of a legal
person), so neither is the special rule. -/
theorem conflict : GenuineConflict power limit :=
  ⟨witness .upToThree, collides _,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The same for an offence with prison over three years (čl. 144 st. 2). -/
theorem conflict_over_three : GenuineConflictAt power limit (witness .overThree) :=
  ⟨collides _,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Ground for comparing čl. 144 as a whole: if its multiples prevailed as special rules, the doubled ceiling of čl. 132 st. 2
would never matter, since every fine up to twice the damage or gain is already one čl. 144 allows. -/
theorem doubled_ceiling_idle_if_special (s : Case) (fine : Nat) (h : fine ≤ 2 * s.damage ∨ fine ≤ 2 * s.gain) :
    Allowed s fine := by
  unfold Allowed
  cases s.band <;> simp <;> omega

/-- The reading not taken: čl. 144 st. 1 compared alone. -/
def powerUpToThree : Norm Case Nat :=
  { power with source := kz "čl. 144 st. 1", scope := fun s => fined s ∧ s.band = .upToThree }

/-- Control: compared alone, st. 1 is strictly narrower than čl. 132 and would prevail as *lex specialis*. -/
theorem settled_if_paragraph_alone : Settled powerUpToThree limit := by
  refine settled_specialis_within_act rfl rfl rfl ⟨fun _ h => h.1, witness .overThree, ⟨rfl, rfl⟩, ?_⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)
  intro h
  exact absurd h.2 (by decide)

end BihLaw.Findings.Bih3562CrossCheck
