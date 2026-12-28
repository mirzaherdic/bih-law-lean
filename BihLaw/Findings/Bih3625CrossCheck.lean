import BihLaw.Defeasible

/-!
# BIH-3625, blind cross-check (MH-2724)

Independent second formalization, from the claim and the corpus text only.

Čl. 207d st. 3 and čl. 200 st. 3 both reach whoever forces a child under 15 to intercourse out of hatred. St. 3 of čl. 200 names 'dijete starije
od 15 godina', but only as one of several alternative grounds; 'iz mržnje' is another and asks for no age. The situations are those of an adult who
knows the child's age and is more than three years older, so čl. 207d st. 8 and 9 are out of the picture.

Prison lasts from 30 days to 20 years (čl. 43 st. 1), which fills in a missing maximum. Sentences are counted in months.
-/

namespace BihLaw.Findings.Bih3625CrossCheck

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
  /-- 'spolni odnos ili s njim izjednačena spolna radnja' with the victim -/
  intercourse : Bool
  /-- the victim is led to it with a third person -/
  ledToThird : Bool
  /-- 'pristanak' in the sense of čl. 200 st. 5 -/
  consent : Bool
  /-- 'upotrebom sile' -/
  force : Bool
  /-- a threat of an immediate attack on life or body (čl. 200 st. 2) -/
  threatToLife : Bool
  /-- any other threat (čl. 207d st. 3 says only 'prijetnje') -/
  otherThreat : Bool
  /-- 'iskorištavanjem duševne poremećenosti ili nemoćnog stanja djeteta' -/
  exploitsState : Bool
  /-- 'na naročito svirep ili ponižavajući način' -/
  cruel : Bool
  /-- 'od strane više lica' -/
  severalPersons : Bool
  /-- grievous injury, grievous harm to health or pregnancy -/
  graveResult : Bool
  /-- 'iz mržnje' (čl. 2 st. 42) -/
  hatred : Bool
  /-- 'član porodice' (čl. 2 st. 26) -/
  family : Bool
  /-- a person of čl. 207d st. 2 (relative, step-parent, guardian, teacher, … or whoever the child is entrusted to) -/
  relativeOrCarer : Bool
  death : Bool
  /-- 'naročito olakšavajuće okolnosti' (čl. 50) -/
  mitigating : Bool

/-- Čl. 207d st. 3: 'Ako je djelo iz stava 1 ovoga člana učinjeno upotrebom sile ili prijetnje ili iskorištavanjem duševne poremećenosti ili nemoćnog
stanja djeteta ili na naročito svirep ili ponižavajući način ili od strane više lica ili je usljed djela nastupila teška tjelesna povreda …,
učinilac će se kazniti kaznom zatvora najmanje tri godine.' St. 1: intercourse with a child under 15, or leading it to intercourse with a third
person, whatever its consent. St. 4 takes the persons of st. 2, st. 5 the case with a death. -/
def forcedChild : Norm Situation Nat where
  source := kz "čl. 207d st. 3, čl. 207d st. 1, čl. 43 st. 1"
  scope s := s.age < 15 ∧ (s.intercourse = true ∨ s.ledToThird = true) ∧
    (s.force = true ∨ s.threatToLife = true ∨ s.otherThreat = true ∨ s.exploitsState = true ∨ s.cruel = true ∨ s.severalPersons = true ∨ s.graveResult = true)
  exceptions := [{ source := kz "čl. 207d st. 4", holds := fun s => s.relativeOrCarer = true },
    { source := kz "čl. 207d st. 5", holds := fun s => s.death = true }]
  deontic := .permission fun s p => InRange s.mitigating 36 240 p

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

/-- An adult stranger forces a child of 13 to intercourse because of the child's ethnic origin. -/
def witness : Situation :=
  { age := 13, intercourse := true, ledToThird := false, consent := false, force := true, threatToLife := false, otherThreat := false
    exploitsState := false, cruel := false, severalPersons := false, graveResult := false, hatred := true, family := false
    relativeOrCarer := false, death := false, mitigating := false }

/-- Only čl. 207d st. 3: the same without hatred. -/
def noHatred : Situation := { witness with hatred := false }

/-- Only čl. 200 st. 3: the victim is an adult. -/
def adult : Situation := { witness with age := 30 }

theorem unsettled : ¬ Settled forcedChild graveRape ∧ ¬ Settled graveRape forcedChild :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := noHatred) (by simp [forcedChild, noHatred, witness, Rape]) (by simp [graveRape, noHatred, witness, Rape]))
    (not_moreSpecific_of (t := adult) (by simp [graveRape, adult, witness, Rape]) (by simp [forcedChild, adult, witness, Rape]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The child of 13 forced out of hatred. Čl. 207d st. 3 allows four years in prison, below the five years of čl. 200 st. 3. -/
theorem conflict : GenuineConflict forcedChild graveRape := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, 48, ?_, ?_⟩, unsettled⟩
  all_goals simp [forcedChild, graveRape, witness, InRange, witness, Rape]

/-- The same act: čl. 207d st. 3 allows 17 years, above the 15 of čl. 200 st. 3. This does not depend on mitigation. -/
theorem conflict_ceiling : GenuineConflict forcedChild graveRape := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, 204, ?_, ?_⟩, unsettled⟩
  all_goals simp [forcedChild, graveRape, witness, InRange, witness, Rape]

/-- Čl. 207d st. 1, the basic offence: consent is no condition. -/
def childBasic : Norm Situation Nat where
  source := kz "čl. 207d st. 1"
  scope s := s.age < 15 ∧ (s.intercourse = true ∨ s.ledToThird = true)
  deontic := .permission fun s p => InRange s.mitigating 12 120 p

/-- Čl. 200 st. 1 and 2, the offences st. 3 grades. -/
def rapeBasic : Norm Situation Nat where
  source := kz "čl. 200 st. 1, 2"
  scope s := Rape s
  deontic := .duty fun s p => InRange s.mitigating 36 120 p

/-- A child of 14 who agreed: čl. 207d st. 1 only. That a child under 15 may be able to agree is what čl. 207d st. 9 supposes. -/
def agreed : Situation := { witness with age := 14, consent := true, force := false }

/-- The basic offences cross too, so čl. 207d is not the special offence that takes the whole of čl. 200 out. -/
theorem basic_unsettled : ¬ Settled childBasic rapeBasic ∧ ¬ Settled rapeBasic childBasic :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := agreed) (by simp [childBasic, agreed, witness]) (by simp [rapeBasic, Rape, agreed, witness]))
    (not_moreSpecific_of (t := adult) (by simp [rapeBasic, Rape, adult, witness]) (by simp [childBasic, adult, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Čl. 207d st. 3 by its form 'upotrebom sile' alone. -/
def forcedFormOnly : Norm Situation Nat :=
  { forcedChild with scope := fun s => s.age < 15 ∧ (s.intercourse = true ∨ s.ledToThird = true) ∧ s.force = true }

/-- Control, and the main doubt: if the form 'upotrebom sile' is compared alone, it is narrower than forced rape of anyone, and čl. 207d st. 3
prevails over the offences of čl. 200 st. 1 and 2, on which its st. 3 builds. -/
theorem settled_forced_form : Settled forcedFormOnly rapeBasic :=
  settled_specialis_within_act rfl rfl rfl
    ⟨by intro t h; simp [forcedFormOnly, rapeBasic, witness, Rape] at h ⊢; simp [h],
     adult, by simp [rapeBasic, adult, witness, Rape], by simp [forcedFormOnly, adult, witness, Rape]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: if čl. 200 left every child under 15 to čl. 207d, nothing would collide. No words of čl. 200 say so. -/
theorem no_collision_if_children_left_out (s : Situation) :
    ¬ Collide forcedChild
      { graveRape with exceptions := graveRape.exceptions ++ [{ source := kz "čl. 207d", holds := fun s => s.age < 15 }] } s := by
  intro ⟨ha, hb, _⟩
  exact hb.2 { source := kz "čl. 207d", holds := fun s => s.age < 15 } (by simp) ha.1.1

/-- Control: if the act were two offences (čl. 54 st. 1), each range would bound its own sentence and both could be kept. -/
theorem no_collision_if_two : ∃ c : Nat × Nat, InRange false 36 240 c.1 ∧ InRange false 60 180 c.2 := ⟨(48, 60), by simp [InRange]⟩

end BihLaw.Findings.Bih3625CrossCheck
