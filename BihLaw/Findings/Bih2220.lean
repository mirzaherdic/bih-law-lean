import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2220: forced intercourse with a child under 15 with a weapon: at least three years (KZ čl. 210c st. 3) vs five to 15 years (čl. 203 st. 5)

Krivični zakon Federacije Bosne i Hercegovine (KZ; 36/03 with the amending acts to 58/25 applied in corpus/). Formalized in MH-1616.

The law: 'Ako je djelo iz stava (1) ovog člana učinjeno upotrebom sile ili prijetnje ili iskorištavanjem duševne poremećenosti ili nemoćnog stanja djeteta
ili na naročito svirep ili ponižavajući način ili od strane više osoba ili je uslijed djela nastupila teška tjelesna povreda, teško narušavanje zdravlja ili
trudnoća osobe prema kojoj je djelo učinjeno, učinitelj će se kazniti kaznom zatvora najmanje tri godine.' (čl. 210c st. 3; st. 1: 's djetetom mlađim od 15
godina'). 'Ko krivično djelo iz stava (3) ovog člana učini pod okolnostima iz stava (4) ovog člana, kaznit će se kaznom zatvora od pet do 15 godina.' (čl. 203
st. 5; st. 3: 'Ko drugu osobu upotrebom sile ili prijetnje da će izravno napasti na njezin život ili tijelo … prisili na spolni odnošaj').

Modelling choices, also used by the modules of BIH-2221, BIH-2222 and BIH-2223, which take `Penalty` and its lemmas from here.
* **Conduct**: the sentence of imprisonment the court determines, in months. Where only a minimum is laid down ('najmanje tri godine') the maximum is the general
  one: 'Kazna zatvora ne može biti kraća od 30 dana ni duža od 20 godina.' (čl. 43 st. 1).
* **A range** (as in BIH-0096) lets the court impose any sentence within it and forbids any other: 'Sud će učinitelju krivičnog djela odmjeriti kaznu u granicama
  koje su zakonom propisane za to krivično djelo' (čl. 49 st. 1). One paragraph is taken as the permission, the other as the duty. Read as two duties only,
  overlapping ranges can both be met.
* **Mitigation** (čl. 50, 51) needs a ground. No situation here has one.
* **Graver forms** of an offence in the same article are exceptions to the milder paragraph.
* **One offence or two.** Čl. 54 st. 1: 'Ako je počinitelj jednom radnjom ili s više radnji počinio više krivičnih djela … sud će najprije utvrditi kazne za svako
  od tih krivičnih djela'. The law does not say when one act is several offences. Taken here: one offence described twice. One perpetrator forces one victim to one
  intercourse; both paragraphs punish that force, and differ in what else they reach. `no_collision_if_two` proves the other reading.
* **Priority**: one act, no clause on priority, crossing conditions.
* **Chapter XIXa.** `not_genuine_if_chapter_governs` proves that nothing collides if čl. 203 leaves out children under 15. No provision says so. For it: čl. 203 st. 4
  names only a child 'starijem od 15 godina'. Against it: čl. 203 st. 3 says 'drugu osobu', and the other circumstances of st. 4 have no age.
-/

namespace BihLaw.Findings.Bih2220

/-! ## Ranges of imprisonment -/

/-- Conduct: the sentence of imprisonment determined, in months. -/
abbrev Months := Nat

/-- The Krivični zakon as read in corpus/. -/
def kz (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
    article }

/-- A penal provision: whom it punishes and the range of imprisonment, in months. -/
structure Penalty (S : Type) where
  article : String
  scope : S → Prop
  /-- Graver forms, punished by another paragraph. -/
  exceptions : List (Exception S) := []
  min : Months
  max : Months

namespace Penalty

variable {S : Type}

def Within (p : Penalty S) (c : Months) : Prop := p.min ≤ c ∧ c ≤ p.max

/-- The court may impose any sentence within the range. -/
def allows (p : Penalty S) : Norm S Months :=
  { source := kz p.article, scope := p.scope, exceptions := p.exceptions, deontic := .permission fun _ c => p.Within c }

/-- The court must stay within the range (čl. 49 st. 1). -/
def binds (p : Penalty S) : Norm S Months :=
  { source := kz p.article, scope := p.scope, exceptions := p.exceptions, deontic := .duty fun _ c => p.Within c }

/-- Two paragraphs whose conditions cross collide genuinely where a sentence one allows lies outside the other. -/
theorem genuine {p q : Penalty S} {s t u : S} (c : Months) (hp : p.allows.applies s) (hq : q.binds.applies s)
    (hc : p.Within c) (hn : ¬ q.Within c) (ht : p.scope t ∧ ¬ q.scope t) (hu : q.scope u ∧ ¬ p.scope u) :
    GenuineConflict p.allows q.binds :=
  ⟨s, ⟨hp, hq, c, hc, hn⟩,
    unsettled_within_act_of_incomparable rfl (not_moreSpecific_of (t := t) ht.1 ht.2) (not_moreSpecific_of (t := u) hu.1 hu.2)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- A paragraph with strictly narrower conditions prevails as the special one. -/
theorem settled {p q : Penalty S} (h : ∀ s, p.scope s → q.scope s) {t : S} (ht : q.scope t ∧ ¬ p.scope t) :
    Settled p.binds q.allows :=
  settled_specialis_within_act rfl rfl rfl ⟨h, t, ht⟩ (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ### The reading not taken: two offences in concurrence (čl. 54 st. 1) -/

/-- A sentence determined for one of several offences. -/
structure Fixing where
  /-- The paragraph under which it is determined. -/
  offence : String
  months : Months

def allowsIfTwo (p : Penalty S) : Norm S Fixing :=
  { source := kz p.article, scope := p.scope, exceptions := p.exceptions
    deontic := .permission fun _ f => f.offence = p.article ∧ p.Within f.months }

def bindsIfTwo (p : Penalty S) : Norm S Fixing :=
  { source := kz p.article, scope := p.scope, exceptions := p.exceptions
    deontic := .duty fun _ f => f.offence = p.article → p.Within f.months }

/-- Where the act is two offences, each range bounds only its own sentence, and nothing collides. -/
theorem not_collide_if_two {p q : Penalty S} (h : p.article ≠ q.article) (s : S) : ¬ Collide p.allowsIfTwo q.bindsIfTwo s := by
  intro ⟨_, _, f, ⟨hf, _⟩, hn⟩
  exact hn fun hq => absurd (hf.symm.trans hq) h

end Penalty

/-! ## The situation -/

/-- A completed intercourse with another person by a perpetrator who knew the victim's age and the other facts. -/
structure Case where
  /-- The victim's age in months (15 years are 180, 18 years 216). -/
  age : Nat
  /-- The perpetrator is one of the relatives or persons in charge of the child of čl. 210c st. 2. -/
  relativeOrInCharge : Bool := false
  /-- Forced, by force or a threat to attack the life or body of the victim or a close person (čl. 203 st. 3). -/
  force : Bool := false
  /-- Another threat (čl. 210c st. 3 says only 'prijetnje'). -/
  otherThreat : Bool := false
  /-- The child's mental disorder or helpless state is exploited (čl. 210c st. 3). -/
  exploitsHelplessness : Bool := false
  /-- An especially cruel or degrading manner (čl. 203 st. 4, čl. 210c st. 3). -/
  cruel : Bool := false
  /-- Committed by several persons (čl. 210c st. 3). -/
  severalPersons : Bool := false
  /-- Several acts of intercourse with the same victim, with other perpetrators (čl. 203 st. 4). -/
  repeatedJointly : Bool := false
  /-- A weapon or dangerous tool is used (čl. 203 st. 4). -/
  weapon : Bool := false
  /-- Grievous bodily injury (both). -/
  grievousInjury : Bool := false
  /-- Health gravely impaired (čl. 210c st. 3). -/
  healthImpaired : Bool := false
  /-- Pregnancy (both). -/
  pregnancy : Bool := false
  /-- The victim is a member of the family or a close person (čl. 203 st. 4). -/
  familyOrClose : Bool := false
  /-- The victim is especially vulnerable because of illness, dependence, pregnancy, disability or a grave impairment (čl. 203 st. 4). -/
  vulnerable : Bool := false
  /-- Out of hatred (čl. 203 st. 4). -/
  hatred : Bool := false
  /-- The victim died of the act (čl. 203 st. 6, čl. 210c st. 5). -/
  death : Bool := false

/-- The circumstances of čl. 203 st. 4: 'prema članu porodice ili bliskoj osobi ili prema osobi posebno ranjivoj … ili prema djetetu starijem od 15 godina ili na
osobito okrutan ili osobito ponižavajući način ili iz mržnje ili zajedno s jednim ili više učinitelja pri čemu je prema istoj osobi izvršeno više spolnih odnošaja …
ili uz upotrebu oružja ili opasnog oruđa ili ako je silovana osoba teško tjelesno ozlijeđena ili je ostala trudna'. -/
def Case.circumstance203 (s : Case) : Prop :=
  s.familyOrClose ∨ s.vulnerable ∨ (180 < s.age ∧ s.age < 216) ∨ s.cruel ∨ s.hatred ∨ s.repeatedJointly ∨ s.weapon ∨ s.grievousInjury ∨ s.pregnancy

/-- Čl. 210c st. 3 (quoted above). Conditions: a child under 15 (st. 1) and one of the circumstances listed. Exceptions: the persons of st. 2 (st. 4), the child's
death (st. 5). St. 8 and 9 (mistake about age, a small difference in age) concern st. 1 and 6 only. Range: three to 20 years (čl. 43 st. 1). -/
def child : Penalty Case :=
  { article := "čl. 210c st. 3"
    scope := fun s => s.age < 180 ∧
      (s.force ∨ s.otherThreat ∨ s.exploitsHelplessness ∨ s.cruel ∨ s.severalPersons ∨ s.grievousInjury ∨ s.healthImpaired ∨ s.pregnancy)
    exceptions := [⟨kz "čl. 210c st. 4", fun s => s.relativeOrInCharge⟩, ⟨kz "čl. 210c st. 5", fun s => s.death⟩]
    min := 36, max := 240 }

/-- Čl. 203 st. 5 (quoted above). Conditions: the force of st. 3 and a circumstance of st. 4. Exception: the victim's death (st. 6). Range: five to 15 years. -/
def rape : Penalty Case :=
  { article := "čl. 203 st. 5"
    scope := fun s => s.force ∧ s.circumstance203
    exceptions := [⟨kz "čl. 203 st. 6", fun s => s.death⟩]
    min := 60, max := 180 }

/-- A stranger forces a child of 14 with a knife. -/
def witness : Case := { age := 168, force := true, weapon := true }

/-- The same without a weapon or another circumstance: čl. 210c st. 3 only. -/
def noWeapon : Case := { age := 168, force := true }

/-- An adult victim, with a weapon: čl. 203 st. 5 only. -/
def adult : Case := { age := 360, force := true, weapon := true }

theorem child_applies : child.allows.applies witness := by
  simp [Norm.applies, Penalty.allows, child, witness]

theorem rape_applies : rape.binds.applies witness := by
  simp [Norm.applies, Penalty.binds, rape, witness, Case.circumstance203]

/-- A stranger forces a child of 14 to intercourse with a knife. The victim is under 15 and force was used, so čl. 210c st. 3 allows four years. The force of čl. 203
st. 3 was used with a weapon, a circumstance of st. 4, so st. 5 forbids less than five. Neither paragraph is the special one: the first covers force without a weapon, the
second adult victims. -/
theorem conflict : GenuineConflict child.allows rape.binds :=
  Penalty.genuine (s := witness) (t := noWeapon) (u := adult) 48 child_applies rape_applies
    (by simp [Penalty.Within, child]) (by simp [Penalty.Within, rape])
    (by simp [child, rape, noWeapon, Case.circumstance203]) (by simp [child, rape, adult, Case.circumstance203])

/-- The same above the ceiling: 18 years, allowed by čl. 210c st. 3, is more than čl. 203 st. 5 allows. -/
theorem above_ceiling : child.Within 216 ∧ ¬ rape.Within 216 := by
  simp [Penalty.Within, child, rape]

/-- Every sentence within čl. 203 st. 5 is also within čl. 210c st. 3: the clash is only in the freedom the latter adds. -/
theorem rape_range_inside (c : Months) (h : rape.Within c) : child.Within c :=
  ⟨Nat.le_trans (by decide) h.1, Nat.le_trans h.2 (by decide)⟩

/-! ## Controls: the readings not taken -/

theorem no_collision_if_two (s : Case) : ¬ Collide child.allowsIfTwo rape.bindsIfTwo s :=
  Penalty.not_collide_if_two (by decide) s

/-- Čl. 203 st. 5 if chapter XIXa governed every offence against a child under 15. -/
def rapeOutsideXIXa : Penalty Case :=
  { rape with exceptions := ⟨kz "čl. 210c", fun s => s.age < 180⟩ :: rape.exceptions }

theorem not_genuine_if_chapter_governs : ¬ GenuineConflict child.allows rapeOutsideXIXa.binds := by
  intro ⟨_, ⟨hc, hr, _⟩, _⟩
  exact hr.2 _ (List.Mem.head _) hc.1.1

end BihLaw.Findings.Bih2220
