import BihLaw.Defeasible

/-!
# BIH-3626, blind cross-check (MH-2724)

Independent second formalization, from the claim and the corpus text only.

Čl. 200 st. 3 turns on the missing consent, čl. 207e on the care for the child or on its weakness; čl. 207e says nothing of consent, so an act
without it stays under its words. 'Dijete starije od 15 godina' and 'dijete koje je navršilo 15 godina' are read alike; the child of the witness is 16.

Prison lasts from 30 days to 20 years (čl. 43 st. 1), which fills in a missing maximum. Sentences are counted in months.
-/

namespace BihLaw.Findings.Bih3626CrossCheck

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

structure Situation where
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
  /-- 'iskoristivši njegovu psihičku nezrelost ili lakomislenost ili stanje nemoći' -/
  exploitsWeakness : Bool
  cruel : Bool
  severalPersons : Bool
  graveResult : Bool
  hatred : Bool
  family : Bool
  death : Bool
  /-- 'naročito olakšavajuće okolnosti' (čl. 50) -/
  mitigating : Bool

/-- Čl. 207e st. 1: 'Srodnik po krvi …, očuh, maćeha, usvojilac, staratelj, nastavnik, … ili drugo lice koja učini obljubu ili s njom izjednačenu
spolnu radnju s djetetom koje je navršilo 15 godina koje mu je povjereno na čuvanje, učenje, vaspitanje, staranje ili njegu ili ga navede da učini
spolni odnos … s trećim licem, kaznit će se kaznom zatvora od jedne do deset godina.' The list of persons ends in 'drugo lice' and is no condition. -/
def childInCare : Norm Situation Nat where
  source := kz "čl. 207e st. 1, čl. 2 st. 13"
  scope s := 15 ≤ s.age ∧ s.age < 18 ∧ s.entrusted = true ∧ (s.intercourse = true ∨ s.ledToThird = true)
  deontic := .permission fun s p => InRange s.mitigating 12 120 p

/-- Čl. 207e st. 2: 'Kaznom iz stava 1 ovoga člana kaznit će se i ko učini obljubu … s djetetom starijim od 15 godina, iskoristivši njegovu psihičku
nezrelost ili lakomislenost ili stanje nemoći ili ga navede da učini spolni odnos … s trećim licem.' The leading is read with the same use of the
child's weakness. -/
def weakChild : Norm Situation Nat where
  source := kz "čl. 207e st. 2, čl. 2 st. 13"
  scope s := 15 ≤ s.age ∧ s.age < 18 ∧ s.exploitsWeakness = true ∧ (s.intercourse = true ∨ s.ledToThird = true)
  deontic := .permission fun s p => InRange s.mitigating 12 120 p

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
  scope s := Rape s ∧ (s.family = true ∨ (15 ≤ s.age ∧ s.age < 18) ∨ s.cruel = true ∨ s.hatred = true ∨ s.graveResult = true ∨ s.severalPersons = true)
  exceptions := [{ source := kz "čl. 200 st. 4", holds := fun s => s.death = true }]
  deontic := .duty fun s p => InRange s.mitigating 60 180 p

/-- A teacher has intercourse with an entrusted pupil of 16, whose immaturity he uses and who does not agree. -/
def witness : Situation :=
  { age := 16, intercourse := true, ledToThird := false, consent := false, force := false, threatToLife := false, entrusted := true
    exploitsWeakness := true, cruel := false, severalPersons := false, graveResult := false, hatred := false, family := false
    death := false, mitigating := false }

/-- Only čl. 207e: the pupil agreed. -/
def agreed : Situation := { witness with consent := true }

/-- Only čl. 200 st. 3: a stranger, who uses no weakness. -/
def stranger : Situation := { witness with entrusted := false, exploitsWeakness := false }

theorem unsettled_care : ¬ Settled childInCare graveRape ∧ ¬ Settled graveRape childInCare :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := agreed) (by simp [childInCare, agreed, witness, Rape]) (by simp [graveRape, agreed, witness, Rape]))
    (not_moreSpecific_of (t := stranger) (by simp [graveRape, stranger, witness, Rape]) (by simp [childInCare, stranger, witness, Rape]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem unsettled_weakness : ¬ Settled weakChild graveRape ∧ ¬ Settled graveRape weakChild :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := agreed) (by simp [weakChild, agreed, witness, Rape]) (by simp [graveRape, agreed, witness, Rape]))
    (not_moreSpecific_of (t := stranger) (by simp [graveRape, stranger, witness, Rape]) (by simp [weakChild, stranger, witness, Rape]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The teacher and the pupil of 16 who does not agree. Čl. 207e st. 1 allows three years, below the five years of čl. 200 st. 3. -/
theorem conflict : GenuineConflict childInCare graveRape := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, 36, ?_, ?_⟩, unsettled_care⟩
  all_goals simp [childInCare, graveRape, witness, InRange, witness, Rape]

/-- The same act under čl. 207e st. 2, the use of the child's immaturity. -/
theorem conflict_weakness : GenuineConflict weakChild graveRape := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, 36, ?_, ?_⟩, unsettled_weakness⟩
  all_goals simp [weakChild, graveRape, witness, InRange, witness, Rape]

/-- The two maximums part as well: twelve years keep čl. 200 st. 3 and exceed čl. 207e. This does not depend on mitigation. -/
theorem ceiling (m : Bool) : InRange m 60 180 144 ∧ ¬ InRange m 12 120 144 := by cases m <;> simp [InRange, mitigatedFloor]

/-- Control: if čl. 207e meant only a child who agrees, nothing would collide where no force or threat is used. Its words do not say so. -/
theorem no_collision_if_consent_meant (s : Situation) (hf : s.force = false) (ht : s.threatToLife = false) :
    ¬ Collide { childInCare with scope := fun s => childInCare.scope s ∧ s.consent = true } graveRape s := by
  intro ⟨ha, hb, _⟩
  have h1 := ha.1.2
  have h2 := hb.1.1.2
  simp [hf, ht, h1] at h2

/-- Control: if the act were two offences (čl. 54 st. 1), each range would bound its own sentence and both could be kept. -/
theorem no_collision_if_two : ∃ c : Nat × Nat, InRange false 12 120 c.1 ∧ InRange false 60 180 c.2 := ⟨(36, 60), by simp [InRange]⟩

end BihLaw.Findings.Bih3626CrossCheck
