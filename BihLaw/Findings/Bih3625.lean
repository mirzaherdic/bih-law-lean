import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3625: forced intercourse with a child under 15, out of hatred: at least three years (Brčko Krivični zakon čl. 207d st. 3) vs five to 15 years (čl. 200 st. 3)

Krivični zakon Brčko distrikta (19/20, consolidated text, with 3/24 and 14/24 applied in corpus/). Formalized in MH-2649.

The law: 'Ako je djelo iz stava 1 ovoga člana učinjeno upotrebom sile ili prijetnje ili iskorištavanjem duševne poremećenosti ili nemoćnog stanja djeteta ili na naročito
svirep ili ponižavajući način ili od strane više lica ili je usljed djela nastupila teška tjelesna povreda, teško narušenje zdravlja ili trudnoća lica prema kojoj je djelo
učinjeno, učinilac će se kazniti kaznom zatvora najmanje tri godine.' (čl. 207d st. 3; st. 1: 's djetetom mlađim od 15 godina'). 'Ko krivično djelo iz stavova 1 i 2 ovoga
člana učini prema članu porodice ili prema djetetu starijem od 15 godina, na naročito svirep ili naročito ponižavajući način, ili iz mržnje, ili je silovano lice teško
tjelesno povrijeđeno, ili mu je teško narušeno zdravlje, ili je silovano žensko lice ostalo trudno, ili ako je istom prilikom prema istoj žrtvi učinjeno više spolnih
odnosa … od više učinilaca, kaznit će se kaznom zatvora od pet do 15 godina.' (čl. 200 st. 3; st. 1: 'bez njegovog pristanka'; st. 2: 'upotrebom sile ili prijetnje da će
neposredno napasti na njegov život ili tijelo').

Modelling choices; `Penalty` and its lemmas are also used by the modules of BIH-3626, 3628, 3629 and 3632.
* **Conduct**: the sentence of imprisonment the court determines, in months. 'Najmanje tri godine' ends at the general maximum: 'Kazna zatvora ne može biti kraća od 30
  dana ni duža od 20 godina.' (čl. 43 st. 1).
* **A range** lets the court impose any sentence within it and forbids any other: 'Sud će učiniocu krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to
  krivično djelo' (čl. 49 st. 1). One paragraph is taken as the permission, the other as the duty. As two duties only, overlapping ranges can both be met.
* **Mitigation** (čl. 50, 51) lowers a floor and never lifts a ceiling: the main theorems use a sentence above a ceiling. Those on a floor suppose no ground for mitigation.
* **The list of čl. 200 st. 3** is read as alternatives; its first comma has no 'ili' after it, but each later member is joined by one.
* **Hatred** (čl. 2 st. 42) is a circumstance of čl. 200 st. 3 and not of čl. 207d. By čl. 49 st. 2 it then only aggravates within the range of čl. 207d st. 3, 'osim ako Zakon
  ne propisuje teže kažnjavanje za kvalifikovani oblik krivičnog djela'. That sentence speaks of the weight of hatred, not of which article applies: no clause of priority.
* **One offence or two.** Čl. 54 st. 1: 'Ako je izvršilac jednom radnjom ili s više radnji izvršio više krivičnih djela … sud će prvo utvrditi kazne za svako od tih krivičnih
  djela'. The law has no test. Taken here: one, described twice; both paragraphs punish the same force against the same child. `no_collision_if_two` proves the other reading.
* **Chapter XIXa.** Nothing collides if čl. 200 leaves out children under 15 (`not_genuine_if_chapter_governs`). No provision says so. For it: čl. 200 st. 3 names only a child
  'starijem od 15 godina'. Against it: st. 1 and 2 say 'drugo lice', and the other circumstances of st. 3 have no age.
* **Priority**: one act, no clause, crossing conditions, also when only force and hatred are compared (`conflict_by_alternative`).
-/

namespace BihLaw.Findings.Bih3625

/-! ## Ranges of imprisonment -/

/-- Conduct: the sentence of imprisonment determined, in months. -/
abbrev Months := Nat

/-- The Krivični zakon of the Brčko District as read in corpus/. -/
def kz (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Krivični zakon Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24", article }

/-- A penal provision: whom it punishes and the range of imprisonment, in months. -/
structure Penalty (S : Type) where
  article : String
  scope : S → Prop
  /-- Cases another paragraph takes out. -/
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
  /-- The perpetrator is one of the relatives or persons in charge of the child of čl. 207d st. 2. -/
  relativeOrInCharge : Bool := false
  /-- No consent, without the force of čl. 200 st. 2 (čl. 200 st. 1, 5). -/
  noConsent : Bool := false
  /-- Forced, by force or a threat to attack the life or body of the victim or a close person (čl. 200 st. 2). -/
  force : Bool := false
  /-- Another threat (čl. 207d st. 3 says only 'prijetnje'). -/
  otherThreat : Bool := false
  /-- The child's mental disorder or helpless state is exploited (čl. 207d st. 3). -/
  exploitsHelplessness : Bool := false
  /-- A particularly cruel or degrading manner (both). -/
  cruel : Bool := false
  /-- Committed by several persons (čl. 207d st. 3). -/
  severalPersons : Bool := false
  /-- Several acts of intercourse with the same victim by several perpetrators (čl. 200 st. 3). -/
  repeatedJointly : Bool := false
  /-- Grievous bodily injury or health gravely impaired (both). -/
  grievousInjury : Bool := false
  /-- Pregnancy (both). -/
  pregnancy : Bool := false
  /-- The victim is a member of the perpetrator's family (čl. 200 st. 3; čl. 2 st. 26). -/
  family : Bool := false
  /-- Out of hatred (čl. 200 st. 3; čl. 2 st. 42). -/
  hatred : Bool := false
  /-- The victim died of the act (čl. 200 st. 4, čl. 207d st. 5). -/
  death : Bool := false

/-- The circumstances of čl. 200 st. 3, quoted above. -/
def Case.circumstance200 (s : Case) : Prop :=
  s.family ∨ (180 < s.age ∧ s.age < 216) ∨ s.cruel ∨ s.hatred ∨ s.grievousInjury ∨ s.pregnancy ∨ s.repeatedJointly

/-- Čl. 207d st. 3 (quoted above). Conditions: a child under 15 (st. 1) and one of the circumstances listed. Exceptions: the persons of st. 2 (st. 4), the child's death
(st. 5). St. 8 and 9 (mistake about age, a difference in age of three years) concern st. 1 and 6 only. Range: three to 20 years (čl. 43 st. 1). -/
def child : Penalty Case :=
  { article := "čl. 207d st. 3"
    scope := fun s => s.age < 180 ∧
      (s.force ∨ s.otherThreat ∨ s.exploitsHelplessness ∨ s.cruel ∨ s.severalPersons ∨ s.grievousInjury ∨ s.pregnancy)
    exceptions := [⟨kz "čl. 207d st. 4", fun s => s.relativeOrInCharge⟩, ⟨kz "čl. 207d st. 5", fun s => s.death⟩]
    min := 36, max := 240 }

/-- Čl. 200 st. 3 (quoted above). Conditions: no consent (st. 1) or force (st. 2), and a circumstance of st. 3. Exception: the victim's death (st. 4). Range: five to 15
years. -/
def rape : Penalty Case :=
  { article := "čl. 200 st. 3"
    scope := fun s => (s.noConsent ∨ s.force) ∧ s.circumstance200
    exceptions := [⟨kz "čl. 200 st. 4", fun s => s.death⟩]
    min := 60, max := 180 }

/-- A stranger forces a child of 14 out of hatred of the child's people. -/
def witness : Case := { age := 168, force := true, hatred := true }

/-- The same without hatred or another circumstance: čl. 207d st. 3 only. -/
def noHatred : Case := { age := 168, force := true }

/-- An adult victim, out of hatred: čl. 200 st. 3 only. -/
def adult : Case := { age := 360, force := true, hatred := true }

/-- A stranger forces a child of 14 to intercourse out of hatred of the child's people. The victim is under 15 and force was used, so čl. 207d st. 3 allows 18 years. The force of
čl. 200 st. 2 was used out of hatred, so st. 3 forbids more than 15. Neither paragraph is the special one: the first covers force without hatred, the second adult victims. -/
theorem conflict : GenuineConflict child.allows rape.binds :=
  Penalty.genuine (s := witness) (t := noHatred) (u := adult) 216
    (by simp [Norm.applies, Penalty.allows, child, witness]) (by simp [Norm.applies, Penalty.binds, rape, witness, Case.circumstance200])
    (by simp [Penalty.Within, child]) (by simp [Penalty.Within, rape])
    (by simp [child, rape, noHatred, Case.circumstance200]) (by simp [child, rape, adult, Case.circumstance200])

/-- The same below the floor: four years, allowed by čl. 207d st. 3, is less than čl. 200 st. 3 allows (no ground for mitigation supposed). -/
theorem below_floor : child.Within 48 ∧ ¬ rape.Within 48 := by
  simp [Penalty.Within, child, rape]

/-- Every sentence within čl. 200 st. 3 is also within čl. 207d st. 3: the clash is only in the freedom the latter adds. -/
theorem rape_range_inside (c : Months) (h : rape.Within c) : child.Within c :=
  ⟨Nat.le_trans (by decide) h.1, Nat.le_trans h.2 (by decide)⟩

/-- A circumstance both paragraphs name: the same act without hatred, done in a particularly cruel way. No fact of this case is left out by either paragraph but the age,
which čl. 200 does not name. -/
theorem collide_cruel : Collide child.allows rape.binds { age := 168, force := true, cruel := true } :=
  ⟨by simp [Norm.applies, Penalty.allows, child], by simp [Norm.applies, Penalty.binds, rape, Case.circumstance200],
    216, by simp [Penalty.Within, child], by simp [Penalty.Within, rape]⟩

/-- Čl. 207d st. 3, only its alternative 'upotrebom sile'. -/
def childForced : Penalty Case := { child with scope := fun s => s.age < 180 ∧ s.force }

/-- Čl. 200 st. 3, only force (st. 2) out of hatred. -/
def rapeOutOfHatred : Penalty Case := { rape with scope := fun s => s.force ∧ s.hatred }

/-- Compared alternative by alternative the conditions still cross. -/
theorem conflict_by_alternative : GenuineConflict childForced.allows rapeOutOfHatred.binds :=
  Penalty.genuine (s := witness) (t := noHatred) (u := adult) 216
    (by simp [Norm.applies, Penalty.allows, childForced, child, witness]) (by simp [Norm.applies, Penalty.binds, rapeOutOfHatred, rape, witness])
    (by simp [Penalty.Within, childForced, child]) (by simp [Penalty.Within, rapeOutOfHatred, rape])
    (by simp [childForced, rapeOutOfHatred, noHatred]) (by simp [childForced, rapeOutOfHatred, adult])

/-! ## Controls: the readings not taken -/

theorem no_collision_if_two (s : Case) : ¬ Collide child.allowsIfTwo rape.bindsIfTwo s :=
  Penalty.not_collide_if_two (by decide) s

/-- Čl. 200 st. 3 if chapter XIXa governed every offence against a child under 15. -/
def rapeOutsideXIXa : Penalty Case :=
  { rape with exceptions := ⟨kz "čl. 207d", fun s => s.age < 180⟩ :: rape.exceptions }

theorem not_genuine_if_chapter_governs : ¬ GenuineConflict child.allows rapeOutsideXIXa.binds := by
  intro ⟨_, ⟨hc, hr, _⟩, _⟩
  exact hr.2 _ (List.Mem.head _) hc.1.1

end BihLaw.Findings.Bih3625
