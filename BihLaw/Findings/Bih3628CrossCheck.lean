import BihLaw.Defeasible

/-!
# BIH-3628, blind cross-check (MH-2724)

Independent second formalization, from the claim and the corpus text only.

Čl. 218a punishes intercourse with a blood relative in the direct line or a sibling, whatever the age and the consent. A parent who has intercourse
with their own child is met by it and, by age and consent, by čl. 200 st. 3, čl. 207d st. 2 or čl. 207e st. 1. The pair with čl. 200 st. 3 is the main theorem:
the family there is a class (čl. 2 st. 26), so it rests on no reading of a list of persons.

Prison lasts from 30 days to 20 years (čl. 43 st. 1), which fills in a missing maximum. Sentences are counted in months.
-/

namespace BihLaw.Findings.Bih3628CrossCheck

/-- Krivični zakon Brčko distrikta BiH, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law
    act := "Krivični zakon Brčko distrikta Bosne i Hercegovine"
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24"
    article }

/-- The least sentence, in months, once čl. 51 st. 1 is applied to a minimum of `m` months: ten years go down to five years (a), three years to
one (b), two years to six months (c), one year to three months (d), less than a year to 30 days, written as one month (e). -/
def mitigatedFloor (m : Nat) : Nat :=
  if 120 ≤ m then 60 else if 36 ≤ m then 12 else if 24 ≤ m then 6 else if 12 ≤ m then 3 else 1

/-- A sentence of `p` months lies in the range `lo` to `hi` (čl. 49 st. 1), the minimum lowered where čl. 50 is met. No rule lifts a maximum. -/
def InRange (mitigating : Bool) (lo hi p : Nat) : Prop :=
  (if mitigating then mitigatedFloor lo else lo) ≤ p ∧ p ≤ hi

/-- What the other person is to the perpetrator. -/
inductive Tie where
  /-- 'krvni srodnik u pravoj liniji', so also one's own child -/
  | directLine
  | sibling
  /-- a more distant collateral relative by blood up to the fourth degree -/
  | collateral
  | stepchild
  | spouse
  | none
  deriving DecidableEq

structure Situation where
  tie : Tie
  /-- the victim's age in full years -/
  age : Nat
  intercourse : Bool
  ledToThird : Bool
  /-- 'pristanak' in the sense of čl. 200 st. 5 -/
  consent : Bool
  force : Bool
  threatToLife : Bool
  /-- entrusted 'na čuvanje, učenje, vaspitanje, staranje ili njegu' -/
  entrusted : Bool
  cruel : Bool
  severalPersons : Bool
  graveResult : Bool
  hatred : Bool
  death : Bool
  /-- 'naročito olakšavajuće okolnosti' (čl. 50) -/
  mitigating : Bool

/-- 'Član porodice' (čl. 2 st. 26), for the ties used here. More distant collateral relatives count to the third degree only, so they are left out. -/
def Family (t : Tie) : Prop := t = .directLine ∨ t = .sibling ∨ t = .stepchild ∨ t = .spouse

/-- Čl. 218a: 'Ko učini spolni odnos ili s njim izjednačenu spolnu radnju s krvnim srodnikom u pravoj liniji ili s bratom ili sestrom, kaznit će se
kaznom zatvora od šest mjeseci do pet godina.' -/
def incest : Norm Situation Nat where
  source := kz "čl. 218a"
  scope s := s.intercourse = true ∧ (s.tie = .directLine ∨ s.tie = .sibling)
  deontic := .permission fun s p => InRange s.mitigating 6 60 p

/-- Čl. 200 st. 1 ('s drugim licem bez njegovog pristanka učini spolni odnos ili s njim izjednačenu spolnu radnju ili navede drugo lice da bez svog
pristanka s trećim licem učini …') or st. 2 ('upotrebom sile ili prijetnje da će neposredno napasti na njegov život ili tijelo … prisili na spolni
odnos …'). 'Drugo lice' has no age. -/
def Rape (s : Situation) : Prop :=
  (s.intercourse = true ∨ s.ledToThird = true) ∧ (s.consent = false ∨ s.force = true ∨ s.threatToLife = true)

/-- Čl. 200 st. 3: 'Ko krivično djelo iz stavova 1 i 2 ovoga člana učini prema članu porodice ili prema djetetu starijem od 15 godina, na naročito
svirep ili naročito ponižavajući način, ili iz mržnje, ili je silovano lice teško tjelesno povrijeđeno, ili mu je teško narušeno zdravlje, ili je
silovano žensko lice ostalo trudno, ili ako je istom prilikom prema istoj žrtvi učinjeno više spolnih odnosa … od više učinilaca, kaznit će se kaznom
zatvora od pet do 15 godina.' A child is under 18 (čl. 2 st. 13). St. 4 takes the case with a death. -/
def graveRape : Norm Situation Nat where
  source := kz "čl. 200 st. 3, čl. 200 st. 1, 2, čl. 2 st. 13, 26, 42"
  scope s := Rape s ∧ (Family s.tie ∨ (15 ≤ s.age ∧ s.age < 18) ∨ s.cruel = true ∨ s.hatred = true ∨ s.graveResult = true ∨ s.severalPersons = true)
  exceptions := [{ source := kz "čl. 200 st. 4", holds := fun s => s.death = true }]
  deontic := .duty fun s p => InRange s.mitigating 60 180 p

/-- Čl. 207d st. 2: 'Ako djelo iz stava 1 ovoga člana učini srodnik po krvi u pravoj liniji do bilo kojeg stepena, u pobočnoj liniji zaključno s
četvrtim stepenom, očuh, maćeha, usvojilac, staratelj, nastavnik, … ili drugo lice kojem je dijete povjereno …, učinilac će se kazniti kaznom zatvora
od tri do 12 godina.' St. 4 takes the graver ways and results, st. 5 the death. -/
def relativeUnder15 : Norm Situation Nat where
  source := kz "čl. 207d st. 2, čl. 207d st. 1"
  scope s := s.age < 15 ∧ (s.intercourse = true ∨ s.ledToThird = true) ∧
    (s.tie = .directLine ∨ s.tie = .sibling ∨ s.tie = .collateral ∨ s.tie = .stepchild ∨ s.entrusted = true)
  exceptions := [{ source := kz "čl. 207d st. 4", holds := fun s =>
      s.force = true ∨ s.threatToLife = true ∨ s.cruel = true ∨ s.severalPersons = true ∨ s.graveResult = true },
    { source := kz "čl. 207d st. 5", holds := fun s => s.death = true }]
  deontic := .duty fun s p => InRange s.mitigating 36 144 p

/-- Čl. 207e st. 1: 'Srodnik po krvi u pravoj liniji …, očuh, … ili drugo lice koja učini obljubu … s djetetom koje je navršilo 15 godina koje mu je
povjereno na čuvanje, učenje, vaspitanje, staranje ili njegu ili ga navede da učini spolni odnos … s trećim licem, kaznit će se kaznom zatvora od jedne
do deset godina.' The list ends in 'drugo lice' and is no condition. -/
def childInCare : Norm Situation Nat where
  source := kz "čl. 207e st. 1, čl. 2 st. 13"
  scope s := 15 ≤ s.age ∧ s.age < 18 ∧ s.entrusted = true ∧ (s.intercourse = true ∨ s.ledToThird = true)
  deontic := .duty fun s p => InRange s.mitigating 12 120 p

/-- A parent has intercourse with their own child of 16, who lives in their care and does not agree. -/
def witness : Situation :=
  { tie := .directLine, age := 16, intercourse := true, ledToThird := false, consent := false, force := false, threatToLife := false
    entrusted := true, cruel := false, severalPersons := false, graveResult := false, hatred := false, death := false, mitigating := false }

/-- The same with a child of 13. -/
def younger : Situation := { witness with age := 13 }

/-- Only čl. 218a: adult siblings who agree. -/
def adults : Situation := { witness with tie := .sibling, age := 30, consent := true, entrusted := false }

/-- Only the other articles: a spouse, a teacher's pupil. -/
def spouse : Situation := { witness with tie := .spouse, age := 30, entrusted := false }
def pupil : Situation := { witness with tie := .none }
def youngPupil : Situation := { witness with tie := .none, age := 13 }

theorem unsettled : ¬ Settled incest graveRape ∧ ¬ Settled graveRape incest :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := adults) (by simp [incest, adults, witness, Rape, Family]) (by simp [graveRape, adults, witness, Rape, Family]))
    (not_moreSpecific_of (t := spouse) (by simp [graveRape, spouse, witness, Rape, Family]) (by simp [incest, spouse, witness, Rape, Family]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem unsettled_under15 : ¬ Settled incest relativeUnder15 ∧ ¬ Settled relativeUnder15 incest :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := adults) (by simp [incest, adults, witness, Rape, Family]) (by simp [relativeUnder15, adults, witness, Rape, Family]))
    (not_moreSpecific_of (t := youngPupil) (by simp [relativeUnder15, youngPupil, witness, Rape, Family]) (by simp [incest, youngPupil, witness, Rape, Family]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem unsettled_care : ¬ Settled incest childInCare ∧ ¬ Settled childInCare incest :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := adults) (by simp [incest, adults, witness, Rape, Family]) (by simp [childInCare, adults, witness, Rape, Family]))
    (not_moreSpecific_of (t := pupil) (by simp [childInCare, pupil, witness, Rape, Family]) (by simp [incest, pupil, witness, Rape, Family]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The parent and the child of 16 who does not agree. Čl. 218a allows two years, below the five years of čl. 200 st. 3. -/
theorem conflict : GenuineConflict incest graveRape := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, 24, ?_, ?_⟩, unsettled⟩
  all_goals simp [incest, graveRape, witness, InRange, witness, Rape, Family]

/-- The parent and the child of 13: čl. 218a allows two years, below the three years of čl. 207d st. 2. -/
theorem conflict_under15 : GenuineConflict incest relativeUnder15 := by
  refine ⟨younger, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, 24, ?_, ?_⟩, unsettled_under15⟩
  all_goals simp [incest, relativeUnder15, younger, InRange, witness, Rape, Family]

/-- The parent and the child of 16 in their care: čl. 218a allows eight months, below the one year of čl. 207e st. 1. -/
theorem conflict_care : GenuineConflict incest childInCare := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, 8, ?_, ?_⟩, unsettled_care⟩
  all_goals simp [incest, childInCare, witness, InRange, witness, Rape, Family]

/-- Čl. 207d st. 2 and čl. 207e st. 1 for the parent's own act alone. -/
def parentUnder15 : Norm Situation Nat :=
  { relativeUnder15 with scope := fun s => s.age < 15 ∧ s.intercourse = true ∧ s.tie = .directLine }
def parentInCare : Norm Situation Nat :=
  { childInCare with scope := fun s => (15 ≤ s.age ∧ s.age < 18) ∧ s.entrusted = true ∧ s.intercourse = true ∧ s.tie = .directLine }

/-- Control: if the relative in the direct line is taken out of the list of čl. 207d st. 2 and compared alone, that rule is the narrower one and
prevails over čl. 218a. -/
theorem settled_parent_under15 : Settled parentUnder15 incest :=
  settled_specialis_within_act rfl rfl rfl
    ⟨by intro t h; simp [parentUnder15, incest, witness] at h ⊢; simp [h],
     adults, by simp [incest, adults, witness], by simp [parentUnder15, adults, witness]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: the same for čl. 207e st. 1. The pair with čl. 200 st. 3 does not rest on this. -/
theorem settled_parent_in_care : Settled parentInCare incest :=
  settled_specialis_within_act rfl rfl rfl
    ⟨by intro t h; simp [parentInCare, incest, witness] at h ⊢; simp [h],
     adults, by simp [incest, adults, witness], by simp [parentInCare, adults, witness]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: if the act were two offences (čl. 54 st. 1), each range would bound its own sentence and both could be kept. -/
theorem no_collision_if_two : ∃ c : Nat × Nat, InRange false 6 60 c.1 ∧ InRange false 60 180 c.2 := ⟨(24, 60), by simp [InRange]⟩

end BihLaw.Findings.Bih3628CrossCheck
