import BihLaw.Defeasible

/-!
# BIH-3639, blind cross-check (MH-2722)

Independent second formalization, from the claim and the corpus text only. Čl. 167 st. 2 punishes inducing a 'maloljetnik' to suicide, st. 3
inducing a 'dijete'. Since 14/24 čl. 2 st. 13 defines the child as everyone under 18, and no provision of the code defines 'maloljetnik'.

Čl. 49 st. 1 binds the court to 'granicama koje su zakonom propisane za to krivično djelo': each provision allows every sentence of its
range and forbids every other. Prison lasts from 30 days to 20 years (čl. 43 st. 1); 30 days are written as one month. Čl. 50 and 51 lower
a minimum and never lift a maximum.
-/

namespace BihLaw.Findings.Bih3639CrossCheck

/-- Krivični zakon Brčko distrikta BiH, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law
    act := "Krivični zakon Brčko distrikta Bosne i Hercegovine"
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24"
    article }

/-- The least prison sentence once čl. 51 st. 1 is applied to a minimum of `m` months: from ten years down to five years (a), from three
years to one (b), from two years to six months (c), from one year to three months (d), below one year to 30 days (e). A minimum between
these steps goes with the step below it. -/
def mitigatedFloor (m : Nat) : Nat :=
  if 120 ≤ m then 60 else if 36 ≤ m then 12 else if 24 ≤ m then 6 else if 12 ≤ m then 3 else 1

/-- A sentence of `p` months lies in the range `lo` to `hi`, with the minimum lowered where čl. 50 is met. -/
def InRange (mitigating : Bool) (lo hi p : Nat) : Prop :=
  (if mitigating then mitigatedFloor lo else lo) ≤ p ∧ p ≤ hi

/-- What 'maloljetnik' means in čl. 167 st. 2. -/
inductive Reading where
  /-- everyone under 18: the code's own definition before 14/24 (19/20 čl. 2 st. 14, 'lice koje nije navršilo 18 godina života') -/
  | under18
  /-- from 14 to 17: the law on children and juveniles in criminal proceedings, čl. 2 st. 3 ('navršilo 14 godina, a nije navršilo 18'), which
  defines the offender ('u vrijeme izvršenja krivičnog djela'); its čl. 186 tells 'dijete' and 'maloljetnik' apart as victims too (added in the
  comparison) -/
  | from14
  deriving DecidableEq

/-- What the victim can understand and control. -/
inductive Capacity where
  | full
  /-- 'sposobnost da shvati značaj svog djela ili da upravlja svojim postupcima bila bitno smanjena' (st. 2) -/
  | reduced
  /-- 'nije moglo shvatiti značaj svog djela ili upravljati svojim postupcima' (st. 3) -/
  | none
  deriving DecidableEq

/-- One person's act towards one victim. -/
structure Situation where
  /-- the victim's age in full years -/
  victimAge : Nat
  capacity : Capacity
  /-- 'navede drugog na samoubistvo' -/
  induces : Bool
  /-- 'pomogne u izvršenju samoubistva' -/
  assists : Bool
  /-- 'pa ono bude učinjeno' -/
  suicideDone : Bool
  /-- 'naročito olakšavajuće okolnosti' (čl. 50) -/
  mitigating : Bool

/-- 'Djelo iz stava 1': 'Ko navede drugog na samoubistvo ili mu pomogne u izvršenju samoubistva, pa ono bude učinjeno'. -/
def Situation.basic (s : Situation) : Prop := (s.induces = true ∨ s.assists = true) ∧ s.suicideDone = true

def juvenile : Reading → Nat → Prop
  | .under18, n => n < 18
  | .from14, n => 14 ≤ n ∧ n < 18

/-- Čl. 167 st. 2: 'Ko djelo iz stava 1 ovoga člana učini prema maloljetniku ili prema licu čija je sposobnost da shvati značaj svog djela ili da
upravlja svojim postupcima bila bitno smanjena, kaznit će se kaznom zatvora od jedne do deset godina.' -/
def ofJuvenile (r : Reading) : Norm Situation Nat where
  source := kz "čl. 167 st. 2 u vezi sa st. 1, čl. 49 st. 1"
  scope s := s.basic ∧ (juvenile r s.victimAge ∨ s.capacity = .reduced)
  deontic := .duty fun s p => InRange s.mitigating 12 120 p

/-- Čl. 167 st. 3: 'Ko djelo iz stava 1 ovoga člana učini prema djetetu ili prema licu koje nije moglo shvatiti značaj svog djela ili upravljati
svojim postupcima, kaznit će se po članu 163 (Ubistvo) stavu 1 ovoga zakona' ('najmanje pet godina', and at most the twenty of čl. 43 st. 1).
Čl. 2 st. 13: 'Dijete je lice koje nije navršilo 18 godina života.' -/
def ofChild : Norm Situation Nat where
  source := kz "čl. 167 st. 3 u vezi sa st. 1, čl. 163 st. 1, čl. 2 st. 13, čl. 43 st. 1, čl. 49 st. 1"
  scope s := s.basic ∧ (s.victimAge < 18 ∨ s.capacity = .none)
  deontic := .permission fun s p => InRange s.mitigating 60 240 p

/-- A man induces a boy of 16, who understands what he does, to suicide, and it is carried out. A 'maloljetnik' on both readings, and a child. -/
def witness : Situation :=
  { victimAge := 16, capacity := .full, induces := true, assists := false, suicideDone := true, mitigating := false }

/-- Only st. 2: an adult of substantially reduced capacity. -/
def reducedAdult : Situation := { witness with victimAge := 30, capacity := .reduced }

/-- Only st. 3: an adult with no capacity. -/
def incapableAdult : Situation := { witness with victimAge := 30, capacity := .none }

/-- Compared whole, with their second groups of victims, the two paragraphs cross on both readings. -/
theorem unsettled (r : Reading) : ¬ Settled ofChild (ofJuvenile r) ∧ ¬ Settled (ofJuvenile r) ofChild :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := incapableAdult) (by simp [ofChild, Situation.basic, incapableAdult, witness])
      (by cases r <;> simp [ofJuvenile, juvenile, incapableAdult, witness]))
    (not_moreSpecific_of (t := reducedAdult) (by simp [ofJuvenile, Situation.basic, reducedAdult, witness])
      (by simp [ofChild, reducedAdult, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- With or without mitigating circumstances: st. 3 allows fifteen years, st. 2 stops at ten. -/
theorem genuine_at (r : Reading) (m : Bool) :
    GenuineConflictAt ofChild (ofJuvenile r) { witness with mitigating := m } := by
  refine ⟨⟨?_, ?_, 180, ?_, ?_⟩, unsettled r⟩
  · simp [Norm.applies, ofChild, Situation.basic, witness]
  · cases r <;> simp [Norm.applies, ofJuvenile, Situation.basic, juvenile, witness]
  · cases m <;> simp [InRange, mitigatedFloor]
  · simp [InRange]

/-- The boy of 16, with 'maloljetnik' as everyone under 18. -/
theorem conflict : GenuineConflict ofChild (ofJuvenile .under18) := ⟨_, genuine_at .under18 false⟩

/-! ## The victims under 18 compared alone

A person under 18 and a person of reduced capacity are different facts, so the alternatives may also be compared one by one. Then the meaning of
'maloljetnik' decides. -/

def ofJuvenileOnly (r : Reading) : Norm Situation Nat :=
  { ofJuvenile r with scope := fun s => s.basic ∧ juvenile r s.victimAge }

def ofChildOnly : Norm Situation Nat :=
  { ofChild with scope := fun s => s.basic ∧ s.victimAge < 18 }

/-- Everyone under 18: the two groups are the same persons and nothing orders the paragraphs. -/
theorem conflict_by_age_if_under18 : GenuineConflict ofChildOnly (ofJuvenileOnly .under18) := by
  refine ⟨witness, ⟨?_, ?_, 180, ?_, ?_⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · simp [Norm.applies, ofChildOnly, ofChild, Situation.basic, witness]
  · simp [Norm.applies, ofJuvenileOnly, ofJuvenile, Situation.basic, juvenile, witness]
  · simp [InRange, witness]
  · simp [InRange, witness]

/-- Control: from 14 to 17, st. 2 is the narrower rule and prevails. The child under 14 is left to st. 3, as before 14/24. The pair is then no
conflict. -/
theorem settled_by_age_if_from14 : Settled (ofJuvenileOnly .from14) ofChildOnly :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, h.2.2⟩, { witness with victimAge := 10 },
      by simp [ofChildOnly, Situation.basic, witness], by simp [ofJuvenileOnly, juvenile, witness]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih3639CrossCheck
