import BihLaw.Defeasible

/-!
# BIH-3640, blind cross-check (MH-2529)

Independent second formalization, from the claim and the corpus text only. Čl. 202 st. 2 and čl. 207e st. 1 both punish the teacher who has
intercourse with an entrusted pupil. The ranges (six months to five years, one to ten years) overlap, so the collision is that one range
allows a sentence the other forbids.

'Maloljetnik' (čl. 202 st. 2) is no longer defined: 14/24 made everyone under 18 a 'dijete' (čl. 2 st. 13) and left this word standing.
It is read as a person under 18. The result rests on the pupils under 15, whom čl. 202 st. 2 covers by its words and čl. 207e does not:
see `settled_from_fifteen`.

Čl. 49 st. 1 binds the court to 'granicama koje su zakonom propisane za to krivično djelo'; prison lasts from 30 days to 20 years
(čl. 43 st. 1). With 'naročito olakšavajuće okolnosti' the court may go below a minimum (čl. 50, 51), never above a maximum. Sentences
are counted in full months; 30 days are written as one month.
-/

namespace BihLaw.Findings.Bih3640CrossCheck

/-- Krivični zakon Brčko distrikta BiH, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law
    act := "Krivični zakon Brčko distrikta Bosne i Hercegovine"
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24"
    article }

/-- The least sentence once čl. 51 st. 1 is applied to a minimum of `m` months: from ten years down to five years (a), from three years to
one (b), from two years to six months (c), from one year to three months (d), below one year to 30 days (e). A minimum between
these steps goes with the step below it. -/
def mitigatedFloor (m : Nat) : Nat :=
  if 120 ≤ m then 60 else if 36 ≤ m then 12 else if 24 ≤ m then 6 else if 12 ≤ m then 3 else 1

/-- A sentence of `p` months lies in the range `lo` to `hi`, with the minimum lowered where čl. 50 is met. -/
def InRange (mitigating : Bool) (lo hi p : Nat) : Prop :=
  (if mitigating then mitigatedFloor lo else lo) ≤ p ∧ p ≤ hi

/-- One person and one young person. -/
structure Situation where
  /-- the young person's age in full years -/
  age : Nat
  /-- entrusted to the person 'radi učenja, odgoja, čuvanja ili njege' (čl. 207e adds 'staranje') -/
  entrusted : Bool
  /-- 'iskorištavajući svoj položaj ili odnos prema maloljetniku' -/
  usesPosition : Bool
  /-- 'spolni odnos' ('obljuba') or an equated act with the young person -/
  intercourse : Bool
  /-- leads the young person to intercourse with a third person (čl. 207e only) -/
  leadsToThird : Bool
  /-- 'naročito olakšavajuće okolnosti' (čl. 50) -/
  mitigating : Bool

/-- Čl. 202 st. 2: 'Nastavnik, odgojitelj, roditelj, … ili drugo lice koje iskorištavajući svoj položaj ili odnos prema maloljetniku koji joj je
povjeren radi učenja, odgoja, čuvanja ili njege izvrši s njim spolni odnos ili s njim izjednačenu spolnu radnju, kaznit će se kaznom
zatvora od šest mjeseci do pet godina.' The list of persons ends in 'drugo lice', so it is no condition of its own. -/
def abuseOfPosition : Norm Situation Nat where
  source := kz "čl. 202 st. 2, čl. 49 st. 1"
  scope s := s.age < 18 ∧ s.entrusted = true ∧ s.usesPosition = true ∧ s.intercourse = true
  exceptions := [{ source := kz "čl. 207d st. 2", holds := fun s => s.age < 15 }]
  deontic := .permission fun s p => InRange s.mitigating 6 60 p

/-- Čl. 207e st. 1: 'Srodnik …, nastavnik, vaspitač, … ili drugo lice koja učini obljubu ili s njom izjednačenu spolnu radnju s djetetom koje je
navršilo 15 godina koje mu je povjereno na čuvanje, učenje, vaspitanje, staranje ili njegu ili ga navede da učini spolni odnos … s
trećim licem, kaznit će se kaznom zatvora od jedne do deset godina.' -/
def abuseOfChild : Norm Situation Nat where
  source := kz "čl. 207e st. 1, čl. 2 st. 13, čl. 49 st. 1"
  scope s := 15 ≤ s.age ∧ s.age < 18 ∧ s.entrusted = true ∧ (s.intercourse = true ∨ s.leadsToThird = true)
  deontic := .duty fun s p => InRange s.mitigating 12 120 p

/-- A teacher uses his position to have intercourse with a pupil of 16. -/
def witness : Situation :=
  { age := 16, entrusted := true, usesPosition := true, intercourse := true, leadsToThird := false, mitigating := false }

/-- Only the words of čl. 202 st. 2: the pupil is 14. -/
def fourteen : Situation := { witness with age := 14 }

/-- Only čl. 207e: the teacher did not use his position. -/
def withoutPosition : Situation := { witness with usesPosition := false }

/-- As the two articles are worded the conditions cross, with no clause on priority. -/
theorem unsettled : ¬ Settled abuseOfPosition abuseOfChild ∧ ¬ Settled abuseOfChild abuseOfPosition :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := fourteen) (by simp [abuseOfPosition, fourteen, witness]) (by simp [abuseOfChild, fourteen, witness]))
    (not_moreSpecific_of (t := withoutPosition) (by simp [abuseOfChild, withoutPosition, witness]) (by simp [abuseOfPosition, withoutPosition, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The teacher and the pupil of 16. Čl. 202 st. 2 allows a sentence of eight months, which is below the minimum of one year of čl. 207e
st. 1. -/
theorem conflict : GenuineConflict abuseOfPosition abuseOfChild := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, 8, ?_, ?_⟩, unsettled⟩
  · simp [abuseOfPosition, witness]
  · simp [abuseOfPosition, witness]
  · simp [abuseOfChild, witness]
  · simp [abuseOfChild]
  · simp [InRange, witness]
  · simp [InRange, witness]

/-- Čl. 202 st. 2 without the pupils under 15, whom čl. 207d st. 2 (three to twelve years) takes. -/
def fromFifteen : Norm Situation Nat :=
  { abuseOfPosition with scope := fun s => abuseOfPosition.scope s ∧ 15 ≤ s.age }

/-- Control, and the main doubt: once pupils under 15 are left to čl. 207d, every case of čl. 202 st. 2 is a case of čl. 207e st. 1, which asks
for no use of the position. Čl. 202 st. 2 would be the special rule and prevail, though it punishes the worse conduct more mildly. -/
theorem settled_from_fifteen : Settled fromFifteen abuseOfChild :=
  settled_specialis_within_act rfl rfl rfl
    ⟨by
      intro t h
      obtain ⟨⟨ha, he, _, hi⟩, h15⟩ := h
      exact ⟨h15, ha, he, Or.inl hi⟩,
     withoutPosition, by simp [abuseOfChild, withoutPosition, witness],
     by simp [fromFifteen, abuseOfPosition, withoutPosition, witness]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: a sentence from one to five years honours both ranges; the articles are no two duties that nobody can meet together. -/
theorem common_sentence : InRange false 6 60 24 ∧ InRange false 12 120 24 := by simp [InRange]

end BihLaw.Findings.Bih3640CrossCheck
