import BihLaw.Defeasible

/-!
# BIH-3633, blind cross-check (MH-2723)

Independent second formalization, from the claim and the corpus text only. Čl. 216 st. 3 punishes the carer whose ill-treatment gravely injures
the child; čl. 169 st. 1 and 3 punish whoever gravely injures another.

Guilt for čl. 169 st. 1 and 3 needs intent as to the injury (čl. 35; negligence has st. 6). Čl. 216 st. 3 says only 'Ako je krivičnim djelom …
dijete teško tjelesno ozlijeđen'. Whether that reaches an injury the carer intended is not said: čl. 282 st. 2 and 283 st. 2 add
's namjerom' where they mean one. The norm is therefore written for each reading (`Reach`), and the result depends on it.

Čl. 49 st. 1 binds the court to 'granicama koje su zakonom propisane za to krivično djelo'; prison lasts from 30 days to 20 years
(čl. 43 st. 1). With 'naročito olakšavajuće okolnosti' the court may go below a minimum (čl. 50, 51), never above a maximum. Sentences
are counted in full months; 30 days are written as one month. The code has no clause that orders these articles.
-/

namespace BihLaw.Findings.Bih3633CrossCheck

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

/-- Which grave injuries čl. 216 st. 3 reaches. -/
inductive Reach where
  /-- every one, as the words stand -/
  | all
  /-- only one the carer did not intend -/
  | unintendedOnly
  /-- only an intended one -/
  | intendedOnly
  deriving DecidableEq

inductive Injury where
  | none
  /-- čl. 169 st. 1: 'teško tjelesno povrijedi ili mu zdravlje teško naruši' -/
  | grave
  /-- čl. 169 st. 3: life in danger, an important organ destroyed, permanent disability, disfigurement -/
  | especiallyGrave
  deriving DecidableEq

/-- One person's act against one victim. -/
structure Situation where
  /-- the victim's age in full years; 'dijete' is a person under 18 (čl. 2 st. 13) -/
  age : Nat
  /-- 'roditelj, usvojilac, staralac ili drugo lice' with duties of care for the child -/
  carer : Bool
  /-- 'grubo zanemaruje svoje dužnosti' (st. 1) or 'zlostavi dijete …' (st. 2) -/
  neglectsOrIllTreats : Bool
  injury : Injury
  /-- intent, direct or eventual (čl. 37), as to the injury -/
  intended : Bool
  /-- 'dijete odao prosjačenju, prostituciji ili drugim oblicima asocijalnog ponašanja ili delinkvenciji' -/
  wentAstray : Bool
  /-- the injured person dies (čl. 169 st. 5) -/
  dies : Bool
  /-- 'iz mržnje' (čl. 169 st. 4) -/
  fromHatred : Bool
  /-- 'na mah', provoked without fault (čl. 169 st. 7) -/
  provoked : Bool
  /-- against the spouse, partner or other parent (čl. 169 st. 2) -/
  partner : Bool
  /-- 'naročito olakšavajuće okolnosti' (čl. 50) -/
  mitigating : Bool

def Reach.covers : Reach → Bool → Prop
  | .all, _ => True
  | .unintendedOnly, i => i = false
  | .intendedOnly, i => i = true

/-- Čl. 216 st. 3: 'Ako je krivičnim djelom iz stavova 1 i 2 ovoga člana dijete teško tjelesno ozlijeđen, ili mu je teško narušeno zdravlje, ili
se … dijete odao prosjačenju, prostituciji ili drugim oblicima asocijalnog ponašanja ili delinkvenciji, učinilac će se kazniti kaznom zatvora
od tri mjeseca do pet godina.' -/
def carer (r : Reach) : Norm Situation Nat where
  source := kz "čl. 216 st. 3, čl. 216 st. 1, 2, čl. 2 st. 13, čl. 49 st. 1"
  scope s := s.age < 18 ∧ s.carer = true ∧ s.neglectsOrIllTreats = true ∧
    ((s.injury ≠ .none ∧ r.covers s.intended) ∨ s.wentAstray = true)
  deontic := .permission fun s p => InRange s.mitigating 3 60 p

/-- What takes a case out of čl. 169 st. 1 and 3 within that article. -/
def otherForms : List (Exception Situation) :=
  [{ source := kz "čl. 169 st. 5", holds := fun s => s.dies = true },
   { source := kz "čl. 169 st. 7", holds := fun s => s.provoked = true }]

/-- Čl. 169 st. 1: 'Ko drugog teško tjelesno povrijedi ili mu zdravlje teško naruši, kaznit će se kaznom zatvora od šest mjeseci do pet
godina.' -/
def graveInjury : Norm Situation Nat where
  source := kz "čl. 169 st. 1, čl. 35, čl. 49 st. 1"
  scope s := s.injury ≠ .none ∧ s.intended = true
  exceptions := otherForms ++
    [{ source := kz "čl. 169 st. 2", holds := fun s => s.partner = true },
     { source := kz "čl. 169 st. 3", holds := fun s => s.injury = .especiallyGrave },
     { source := kz "čl. 169 st. 4", holds := fun s => s.fromHatred = true }]
  deontic := .duty fun s p => InRange s.mitigating 6 60 p

/-- Čl. 169 st. 3: 'Ko drugog tjelesno povrijedi ili mu zdravlje naruši tako teško da je zbog toga doveden u opasnost život povrijeđenog …
kaznit će se kaznom zatvora od jedne do deset godina.' -/
def especiallyGraveInjury : Norm Situation Nat where
  source := kz "čl. 169 st. 3, čl. 35, čl. 49 st. 1"
  scope s := s.injury = .especiallyGrave ∧ s.intended = true
  exceptions := otherForms
  deontic := .duty fun s p => InRange s.mitigating 12 120 p

/-- A father beats his son of ten and, meaning to, breaks his arm. -/
def witness : Situation :=
  { age := 10, carer := true, neglectsOrIllTreats := true, injury := .grave, intended := true, wentAstray := false, dies := false
    fromHatred := false, provoked := false, partner := false, mitigating := false }

/-- The same, with an injury that puts the boy's life in danger. -/
def severeWitness : Situation := { witness with injury := .especiallyGrave }

/-- Only čl. 169: the injured person is an adult. -/
def adult : Situation := { witness with age := 30 }
def severeAdult : Situation := { severeWitness with age := 30 }

/-- Only čl. 216 st. 3: an injury the carer did not intend. -/
def unintended : Situation := { witness with intended := false }

theorem unsettled : ¬ Settled (carer .all) graveInjury ∧ ¬ Settled graveInjury (carer .all) :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := unintended) (by simp [carer, Reach.covers, unintended, witness]) (by simp [graveInjury, unintended, witness]))
    (not_moreSpecific_of (t := adult) (by simp [graveInjury, adult, witness]) (by simp [carer, adult, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- If čl. 216 st. 3 reaches every grave injury: the father who means to break his son's arm. Čl. 216 st. 3 allows three months in prison,
čl. 169 st. 1 forbids less than six. -/
theorem conflict : GenuineConflict (carer .all) graveInjury := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, 3, ?_, ?_⟩, unsettled⟩
  · simp [carer, Reach.covers, witness]
  · simp [carer]
  · simp [graveInjury, witness]
  · simp [graveInjury, otherForms, witness]
  · simp [InRange, witness]
  · simp [InRange, witness]

/-- The same reading against čl. 169 st. 3: six months are allowed by one and forbidden by the other. -/
theorem conflict_severe : GenuineConflict (carer .all) especiallyGraveInjury := by
  refine ⟨severeWitness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, 6, ?_, ?_⟩, unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := unintended) (by simp [carer, Reach.covers, unintended, witness])
      (by simp [especiallyGraveInjury, unintended, witness]))
    (not_moreSpecific_of (t := severeAdult) (by simp [especiallyGraveInjury, severeAdult, severeWitness, witness])
      (by simp [carer, severeAdult, severeWitness, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · simp [carer, Reach.covers, severeWitness, witness]
  · simp [carer]
  · simp [especiallyGraveInjury, severeWitness, witness]
  · simp [especiallyGraveInjury, otherForms, severeWitness, witness]
  · simp [InRange, severeWitness, witness]
  · simp [InRange, severeWitness, witness]

/-- Control: if čl. 216 st. 3 reaches only an injury the carer did not intend, no injury case falls under both; the intended injury is a
harm that čl. 216 leaves to čl. 169. (A child who also went astray is set aside: that is another ground.) -/
theorem no_common_case_if_unintended_only (s : Situation) (h : s.wentAstray = false) :
    ¬ ((carer .unintendedOnly).applies s ∧ graveInjury.applies s) ∧
      ¬ ((carer .unintendedOnly).applies s ∧ especiallyGraveInjury.applies s) := by
  constructor <;>
  · rintro ⟨⟨⟨_, _, _, hc⟩, _⟩, ⟨⟨_, hi⟩, _⟩⟩
    rcases hc with ⟨_, hc⟩ | hc
    · simp only [Reach.covers] at hc; rw [hi] at hc; cases hc
    · rw [h] at hc; cases hc

/-- Čl. 216 st. 3 for the intended grave injury alone, the other grounds of the paragraph left aside. -/
def carerInjuryOnly : Norm Situation Nat :=
  { carer .intendedOnly with scope := fun s => (carer .intendedOnly).scope s ∧ s.injury ≠ .none ∧ s.intended = true }

/-- Control: if only its ground of an intended grave injury is compared, čl. 216 st. 3 is the narrower rule and prevails over čl. 169
st. 1. -/
theorem settled_if_intended_only : Settled carerInjuryOnly graveInjury :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2, adult, by simp [graveInjury, adult, witness], by simp [carerInjuryOnly, carer, adult, witness]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih3633CrossCheck
