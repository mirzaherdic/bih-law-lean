import BihLaw.Defeasible

/-!
# BIH-3643, blind cross-check (MH-2722)

Independent second formalization, from the claim and the corpus text only. Čl. 174 st. 2 punishes the official or responsible person who denies or
restricts civil rights on the ground of a difference (st. 1: nationality, language and others); st. 3 punishes the one who, against the rules on
equal use of languages, denies or restricts a citizen's use of their language or script.

Čl. 49 st. 1 binds the court to 'granicama koje su zakonom propisane za to krivično djelo': each provision allows every sentence of its
range and forbids every other. Prison lasts from 30 days to 20 years (čl. 43 st. 1); 30 days are written as one month. Čl. 50 and 51 lower
a minimum and never lift a maximum.
-/

namespace BihLaw.Findings.Bih3643CrossCheck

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

/-- What the court imposes: a fine in daily amounts (čl. 47) or prison in months. -/
inductive Sentence where
  | fine (days : Nat)
  | prison (months : Nat)

/-- The sentence lies in the range of the provision: a fine of 5 to 360 daily amounts (čl. 47 st. 2) only where `fine` says that the provision
lays one down, prison from `lo` to `hi` months, with the minimum lowered where čl. 50 is met. Čl. 51 st. 1 puts a fine in the place of
prison only where no minimum is laid down (f), so never where a provision asks for prison 'od …'. -/
def InRange (mitigating fine : Bool) (lo hi : Nat) : Sentence → Prop
  | .fine d => fine = true ∧ 5 ≤ d ∧ d ≤ 360
  | .prison p => (if mitigating then mitigatedFloor lo else lo) ≤ p ∧ p ≤ hi

/-- One official's or responsible person's decision about one citizen. -/
structure Situation where
  /-- 'službeno ili odgovorno lice' (čl. 2 st. 3 and 5) -/
  officialOrResponsible : Bool
  /-- 'u institucijama Brčko distrikta' (st. 3); st. 2 has 'u Brčko distriktu' -/
  inDistrictInstitution : Bool
  /-- denies or restricts a right laid down by the Constitution, a treaty, the Statute, a law or another act (st. 1) -/
  deniesRight : Bool
  /-- 'neopravdane povlastice ili pogodnosti' on such a ground (st. 1, second act) -/
  givesPrivilege : Bool
  /-- what is denied is the use of the citizen's language or script, in exercising rights or in addressing authorities, institutions, companies and
  other legal persons (st. 3) -/
  deniesLanguage : Bool
  /-- 'suprotno propisima o ravnopravnoj upotrebi jezika i pisama' (st. 3): the use denied is a right those rules give -/
  againstLanguageRules : Bool
  /-- 'na osnovu razlike u … nacionalnoj ili etničkoj pripadnosti, … jeziku, …': the difference is why it is done (st. 1) -/
  onGroundOfDifference : Bool
  /-- 'naročito olakšavajuće okolnosti' (čl. 50) -/
  mitigating : Bool

/-- A use of language denied against the rules that give it is a right denied: a fact of the model for both norms alike (Statut and laws of the
District are among the sources st. 1 names). -/
def Situation.rightDenied (s : Situation) : Prop :=
  s.deniesRight = true ∨ (s.deniesLanguage = true ∧ s.againstLanguageRules = true)

/-- Čl. 174 st. 2: 'Službeno ili odgovorno lice u Brčko distriktu koje učini krivično djelo iz stava 1 ovoga člana, kaznit će se kaznom zatvora od
jedne do osam godina'; st. 1: 'Ko na osnovu razlike u rasi, boji kože, nacionalnoj ili etničkoj pripadnosti, vjeri, …, jeziku, …, uskrati ili
ograniči građanska prava utvrđena Ustavom BiH, …, Statutom, zakonom, drugim propisom ili općim aktom Brčko distrikta, ili ko na osnovu takve
razlike … daje građanima neopravdane povlastice ili pogodnosti'. -/
def discrimination : Norm Situation Sentence where
  source := kz "čl. 174 st. 2 u vezi sa st. 1, čl. 2 st. 3 i 5, čl. 49 st. 1"
  scope s := s.officialOrResponsible = true ∧ s.onGroundOfDifference = true ∧ (s.rightDenied ∨ s.givesPrivilege = true)
  deontic := .duty fun s => InRange s.mitigating false 12 96

/-- Čl. 174 st. 3: 'Službeno ili odgovorno lice u institucijama Brčko distrikta koje suprotno propisima o ravnopravnoj upotrijebi jezika i pisama
konstitutivnih naroda i ostalih koji žive na području Brčko distrikta, uskrati ili ograniči građaninu da pri ostvarivanju svojih prava ili pri
obraćanju tijelima vlasti i institucijama …, trgovačkim društvima i drugim pravnim licima upotrijebe svoj jezik ili pismo, kaznit će se novčanom
kaznom ili kaznom zatvora do jedne godine.' It names no ground. -/
def languageDenied : Norm Situation Sentence where
  source := kz "čl. 174 st. 3, čl. 2 st. 3 i 5, čl. 47 st. 2, čl. 49 st. 1"
  scope s := s.officialOrResponsible = true ∧ s.inDistrictInstitution = true ∧ s.deniesLanguage = true ∧ s.againstLanguageRules = true
  deontic := .permission fun s => InRange s.mitigating true 1 12

/-- A clerk of the District refuses a citizen's application written in the citizen's own language and script, because the citizen is of another
nationality. -/
def witness : Situation :=
  { officialOrResponsible := true, inDistrictInstitution := true, deniesRight := true, givesPrivilege := false, deniesLanguage := true
    againstLanguageRules := true, onGroundOfDifference := true, mitigating := false }

/-- Only st. 3: the clerk refuses because the form exists in one script only and he wants no extra work, whoever the citizen is. -/
def convenience : Situation := { witness with onGroundOfDifference := false }

/-- Only st. 2: another right is denied because of nationality. -/
def otherRight : Situation := { witness with deniesLanguage := false, againstLanguageRules := false }

/-- The conditions cross within one act, with no clause on priority. The rights of st. 1 are one class, compared whole. -/
theorem unsettled : ¬ Settled languageDenied discrimination ∧ ¬ Settled discrimination languageDenied :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := convenience) (by simp [languageDenied, convenience, witness]) (by simp [discrimination, convenience, witness]))
    (not_moreSpecific_of (t := otherRight) (by simp [discrimination, Situation.rightDenied, otherRight, witness])
      (by simp [languageDenied, otherRight, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The clerk who refuses because of nationality: st. 3 lets the court impose a fine, st. 2 asks for at least a year of prison. Mitigating
circumstances (`m`) lower that to three months and never to a fine. -/
theorem genuine_at (m : Bool) : GenuineConflictAt languageDenied discrimination { witness with mitigating := m } :=
  ⟨⟨by simp [Norm.applies, languageDenied, witness], by simp [Norm.applies, discrimination, Situation.rightDenied, witness], .fine 60,
    by simp [InRange], by simp [InRange]⟩, unsettled⟩

theorem conflict : GenuineConflict languageDenied discrimination := ⟨_, genuine_at false⟩

/-- Control: without a difference as the ground, st. 2 does not apply and nothing collides. -/
theorem no_collision_without_ground (s : Situation) (h : s.onGroundOfDifference = false) :
    ¬ Collide languageDenied discrimination s := by
  intro hc
  have h2 := hc.2.1.1.2.1
  rw [h] at h2
  cases h2

/-- St. 2 if every denied use of a language were by itself a denial on the ground of language. -/
def discriminationAlways : Norm Situation Sentence :=
  { discrimination with
    scope := fun s => s.officialOrResponsible = true ∧ (s.onGroundOfDifference = true ∨ s.deniesLanguage = true) ∧
      (s.rightDenied ∨ s.givesPrivilege = true) }

/-- Control: on that reading st. 3 is the narrower rule and prevails, and there is no conflict. -/
theorem settled_if_always_by_language : Settled languageDenied discriminationAlways :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, Or.inr h.2.2.1, Or.inl (Or.inr h.2.2)⟩, otherRight,
      by simp [discriminationAlways, Situation.rightDenied, otherRight, witness], by simp [languageDenied, otherRight, witness]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: were the one act two offences (čl. 54 st. 1), each range would bound its own sentence. -/
theorem no_collision_if_two : ∃ a b, InRange false true 1 12 a ∧ InRange false false 12 96 b :=
  ⟨.fine 60, .prison 18, by simp [InRange]⟩

end BihLaw.Findings.Bih3643CrossCheck
