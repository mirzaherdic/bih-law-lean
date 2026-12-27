import BihLaw.Defeasible

/-!
# BIH-3570, blind cross-check (MH-2536)

Independent second formalization, from the claim and the corpus text only. State Krivični zakon: destroying a clearly recognisable object that is under
special protection of international law as cultural and spiritual heritage is punished with at least five years (čl. 183 st. 2); an attack on objects
specially protected by international law, with at least ten years or long-term imprisonment (čl. 173 st. 2 tač. a). An attack that destroys such an
object is both. Neither article mentions the other.
-/

namespace BihLaw.Findings.Bih3570CrossCheck

/-- The Krivični zakon BiH, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Krivični zakon Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23"
    article }

/-- When the act is done. -/
inductive Time where
  /-- 'za vrijeme rata ili oružanog sukoba' (both articles) -/
  | warOrArmedConflict
  /-- 'ili okupacije' (čl. 173 alone) -/
  | occupationOnly
  | peace
  deriving DecidableEq

/-- One act of one adult perpetrator concerning one object. -/
structure Situation where
  /-- 'kršeći pravila međunarodnog prava' (both) -/
  breaksInternationalLaw : Bool
  time : Time
  /-- the perpetrator does the act; otherwise only orders it ('naredi', čl. 173 alone) -/
  doesIt : Bool
  /-- the act is an attack ('napad', čl. 173 st. 2 tač. a) -/
  attack : Bool
  /-- the object is destroyed ('uništava', 'uništen', čl. 183) -/
  destroyed : Bool
  /-- 'kulturne, historijske ili religijske spomenike, građevine ili ustanove namijenjene nauci, umjetnosti, …' (čl. 183 st. 1) -/
  monumentOrInstitution : Bool
  /-- 'jasno prepoznatljiv' (čl. 183 st. 2) -/
  clearlyRecognisable : Bool
  /-- 'kulturno i duhovno naslijeđe naroda' (čl. 183 st. 2), the ground of its protection -/
  culturalHeritage : Bool
  /-- 'pod posebnom zaštitom međunarodnog prava' (čl. 183 st. 2), 'posebno zaštićene međunarodnim pravom' (čl. 173 st. 2 tač. a) -/
  speciallyProtected : Bool
  /-- 'općeopasne objekte i postrojenja kao što su brane, nasipi i nuklearne elektrane' (čl. 173 st. 2 tač. a) -/
  dangerousInstallation : Bool
  /-- a ground of mitigation of čl. 49 is met -/
  mitigation : Bool
  /-- age at the time of the act (čl. 42b st. 3) -/
  perpetratorAge : Nat

/-- The sentence the court fixes: prison in months (čl. 42) or long-term prison in years (čl. 42b). -/
inductive Sentence where
  | prison (months : Nat)
  | longTerm (years : Nat)
  deriving DecidableEq

/-- 'kaznom zatvora najmanje pet godina': five to twenty years (čl. 42 st. 1), no long-term prison; with mitigation down to one year (čl. 50 st. 1
tač. b). -/
def BandFiveOrMore (s : Situation) : Sentence → Prop
  | .prison m => (60 ≤ m ∨ (s.mitigation = true ∧ 12 ≤ m)) ∧ m ≤ 240
  | .longTerm _ => False

/-- 'kaznom zatvora najmanje deset godina ili kaznom dugotrajnog zatvora' (čl. 173 st. 1, to which st. 2 refers): ten to twenty years or 21 to 45 years
(čl. 42b st. 1), the latter not for a perpetrator under 21 (st. 3); with mitigation down to five years (čl. 50 st. 1 tač. a). -/
def BandTenOrMore (s : Situation) : Sentence → Prop
  | .prison m => (120 ≤ m ∨ (s.mitigation = true ∧ 60 ≤ m)) ∧ m ≤ 240
  | .longTerm y => 21 ≤ y ∧ y ≤ 45 ∧ 21 ≤ s.perpetratorAge

/-- The conditions of čl. 183 st. 2: 'Ako je krivičnim djelom iz stava 1. ovog člana uništen jasno prepoznatljiv objekt koji je kao kulturno i duhovno
naslijeđe naroda pod posebnom zaštitom međunarodnog prava', with those of st. 1: 'Ko kršeći pravila međunarodnog prava za vrijeme rata ili oružanog
sukoba uništava kulturne, historijske ili religijske spomenike, građevine ili ustanove …'. The way of destroying is no condition. -/
def DestroysProtectedHeritage (s : Situation) : Prop :=
  s.breaksInternationalLaw = true ∧ s.time = .warOrArmedConflict ∧ s.doesIt = true ∧ s.destroyed = true ∧
    s.monumentOrInstitution = true ∧ s.clearlyRecognisable = true ∧ s.culturalHeritage = true ∧ s.speciallyProtected = true

/-- The conditions of čl. 173 st. 2 tač. a: 'kršeći pravila međunarodnog prava za vrijeme rata, oružanog sukoba ili okupacije naredi ili učini … napad na
objekte posebno zaštićene međunarodnim pravom ili općeopasne objekte i postrojenja'. The attack need not destroy anything. -/
def AttacksProtectedObject (s : Situation) : Prop :=
  s.breaksInternationalLaw = true ∧ s.time ≠ .peace ∧ s.attack = true ∧
    (s.speciallyProtected = true ∨ s.dangerousInstallation = true)

/-- Čl. 183 st. 2 with čl. 48 st. 1 ('u granicama koje su zakonom propisane za to krivično djelo'): the court may fix any sentence in the range. -/
def heritage : Norm Situation Sentence where
  source := kz "čl. 183 st. 2, čl. 48 st. 1"
  scope := DestroysProtectedHeritage
  deontic := .permission BandFiveOrMore

/-- Čl. 173 st. 2 tač. a ('Kaznom iz stava 1. ovog člana kaznit će se …') with čl. 48 st. 1: the court must stay in the range. -/
def warCrime : Norm Situation Sentence where
  source := kz "čl. 173 st. 2, čl. 173 st. 1, čl. 48 st. 1"
  scope := AttacksProtectedObject
  deontic := .duty BandTenOrMore

/-- In an armed conflict a gunner of thirty shells and destroys a well-known, marked religious monument under special protection of international law.
No mitigating ground. -/
def witness : Situation :=
  { breaksInternationalLaw := true, time := .warOrArmedConflict, doesIt := true, attack := true, destroyed := true, monumentOrInstitution := true
    clearlyRecognisable := true, culturalHeritage := true, speciallyProtected := true, dangerousInstallation := false, mitigation := false
    perpetratorAge := 30 }

/-- Only čl. 183: soldiers who hold the place pull the monument down, without an attack. -/
def demolition : Situation := { witness with attack := false }

/-- Only čl. 173: the attack leaves the monument standing. -/
def missed : Situation := { witness with destroyed := false }

/-- The conditions cross, also for specially protected monuments alone. The act keeps 'napad' and 'uništavanje' apart (čl. 173 st. 1 tač. a and f, čl. 179
st. 2 tač. c and d), so destroying is not always an attack. One act holds both articles and has no clause on priority between them. -/
theorem unsettled : ¬ Settled heritage warCrime ∧ ¬ Settled warCrime heritage :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := demolition) (by simp [heritage, DestroysProtectedHeritage, demolition, witness])
      (by simp [warCrime, AttacksProtectedObject, demolition]))
    (not_moreSpecific_of (t := missed) (by simp [warCrime, AttacksProtectedObject, missed, witness])
      (by simp [heritage, DestroysProtectedHeritage, missed]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The gunner who destroys the monument by shelling falls under both articles. Čl. 183 st. 2 lets the court fix six years; čl. 173 st. 2 forbids
everything under ten. -/
theorem conflict : GenuineConflict heritage warCrime :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl (by simp [heritage, DestroysProtectedHeritage, witness]),
    Norm.applies_of_no_exceptions rfl (by simp [warCrime, AttacksProtectedObject, witness]),
    .prison 72, by simp [BandFiveOrMore], by simp [BandTenOrMore, witness]⟩, unsettled⟩

/-- The ranges as čl. 48 st. 1 binds the court under čl. 183, and as it leaves the court free under čl. 173. -/
def heritageLimit : Norm Situation Sentence := { heritage with deontic := .duty BandFiveOrMore }
def warCrimePower : Norm Situation Sentence := { warCrime with deontic := .permission BandTenOrMore }

/-- The same clash from above, whatever mitigating grounds there are: čl. 173 lets the court fix long-term prison of 25 years, čl. 183 st. 2 does not. -/
theorem collide_above (m : Bool) : Collide heritageLimit warCrimePower { witness with mitigation := m } :=
  ⟨Norm.applies_of_no_exceptions rfl (by simp [heritageLimit, heritage, DestroysProtectedHeritage, witness]),
    Norm.applies_of_no_exceptions rfl (by simp [warCrimePower, warCrime, AttacksProtectedObject, witness]),
    .longTerm 25, by simp [BandTenOrMore, witness], by simp [BandFiveOrMore]⟩

/-- Čl. 173 st. 2 tač. a with every destruction in war read as an attack. -/
def warCrimeWide : Norm Situation Sentence :=
  { warCrime with scope := fun s => AttacksProtectedObject { s with attack := s.attack || s.destroyed } }

/-- Control: if every destruction were an attack, čl. 183 st. 2 would be the strictly narrower rule and would prevail. -/
theorem settled_if_destruction_is_attack : Settled heritage warCrimeWide := by
  refine settled_specialis_within_act rfl rfl rfl ⟨?_, missed, ?_, ?_⟩ (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · intro t h
    obtain ⟨h1, h2, _, h4, _, _, _, h8⟩ := h
    exact ⟨h1, by simp [h2], by simp [h4], Or.inl h8⟩
  · simp [warCrimeWide, AttacksProtectedObject, missed, witness]
  · simp [heritage, DestroysProtectedHeritage, missed]

/-- Čl. 173 st. 2 tač. a with cultural heritage left to čl. 183. -/
def warCrimeWithoutHeritage : Norm Situation Sentence :=
  { warCrime with exceptions := [{ source := kz "čl. 183 st. 2", holds := DestroysProtectedHeritage }] }

/-- Control: if čl. 183 st. 2 took cultural heritage out of čl. 173, nothing would collide. No words of either article say so. -/
theorem no_conflict_if_exception : ¬ GenuineConflict heritage warCrimeWithoutHeritage := by
  intro ⟨s, hc, _⟩
  exact hc.2.1.2 _ (List.mem_singleton.2 rfl) hc.1.1

/-- Control: if the one act were two offences (čl. 53), the court would fix a sentence for each. The same act, object and harm (the loss of what
international law specially protects) speak for one offence described twice. -/
theorem no_collision_if_two (s : Situation) : ∃ c : Sentence × Sentence, BandFiveOrMore s c.1 ∧ BandTenOrMore s c.2 :=
  ⟨(.prison 72, .prison 120), by simp [BandFiveOrMore], by simp [BandTenOrMore]⟩

end BihLaw.Findings.Bih3570CrossCheck
