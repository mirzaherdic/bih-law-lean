import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3545: forced intercourse with a child over 15 in the perpetrator's care: five to 15 years (RS Krivični zakonik čl. 165 st. 2) vs two to eight years (čl. 173 st. 1)

Krivični zakonik Republike Srpske (64/17 with the amending acts to 78/26 applied in corpus/, no official consolidated text). Formalized in MH-2463.

The law: 'Ko drugog prinudi na obljubu ili s njom izjednačenu polnu radnju upotrebom sile ili prijetnje da će neposredno napasti na život ili tijelo tog ili
njemu bliskog lica' (čl. 165 st. 1). 'Ako je djelo iz stava 1. ovog člana izvršeno prema djetetu starijem od petnaest godina, ili na naročito svirep … učinilac će se
kazniti kaznom zatvora od pet do petnaest godina.' (st. 2). 'Srodnik po krvi … očuh, maćeha, usvojilac, staralac, nastavnik, … ili drugo lice koje izvrši obljubu ili sa
njom izjednačenu polnu radnju sa djetetom koje je navršilo petnaest godina koje mu je povjereno radi učenja, vaspitanja, čuvanja, staranja ili njege, kazniće se
kaznom zatvora od dvije do osam godina.' (čl. 173 st. 1). St. 3 of čl. 173 has two to ten years where the position is abused towards a dependent child or a helpless state
is used.

Modelling choices, also used by the modules of BIH-3546, 3527, 3528 and 3529, which take `Penalty` and its lemmas from here.
* **Conduct**: the sentence the court determines, a fine or prison in months. Prison lasts from three months to thirty years (čl. 46 st. 1); that fills in a missing limit.
* **A range** lets the court impose any sentence within it and forbids any other: 'Sud će učiniocu krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane
  za to krivično djelo' (čl. 52 st. 1). One paragraph is taken as the permission, the other as the duty. As two duties only, overlapping ranges can both be met.
* **Mitigation** (čl. 53, 54) lowers a minimum and never lifts a maximum. The main theorem has a sentence above a maximum. For čl. 165 a minimum is never lowered at all
  (čl. 54 st. 3 names it), so `conflict_below_floor` holds with mitigating circumstances too.
* **Graver forms** in the same article are exceptions to the milder paragraph.
* **One offence or two.** Čl. 56 st. 1: 'Ako je učinilac jednom radnjom ili sa više radnji učinio više krivičnih djela … sud će prethodno utvrditi kazne za svako od tih
  djela'. The code does not say when one act is several offences. Taken here: one, described twice. Both paragraphs punish the same intercourse with the same child, and
  both grade it by the child's age. `no_collision_if_two` proves the other reading.
* **Is čl. 173 only for intercourse without force?** Its words do not say so, and it has no graver form for force, while čl. 172 st. 3 has one for a child under 15 and
  čl. 165 st. 2 names the child over 15. That speaks for leaving force to čl. 165: `not_genuine_if_only_without_force`. It stays an inference; no clause makes either give way.
* **Specialty**: the conditions cross, also with the child alternative of čl. 165 st. 2 alone (`conflict_child_alternative`). One act, so *posterior* does not order them.
-/

namespace BihLaw.Findings.Bih3545

/-! ## Ranges of punishment in the RS code -/

/-- Conduct: the sentence determined for the act. -/
inductive Sentence where
  /-- A fine ('novčana kazna'). -/
  | fine
  /-- Imprisonment, in months. -/
  | prison (months : Nat)
  deriving DecidableEq, Repr

/-- The Krivični zakonik as read in corpus/. -/
def kzrs (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Krivični zakonik Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23"
    article }

/-- A penal provision: whom it punishes, whether a fine will do, and the range of imprisonment in months. -/
structure Penalty (S : Type) where
  article : String
  scope : S → Prop
  /-- Graver forms, punished by another paragraph. -/
  exceptions : List (Exception S) := []
  fine : Bool := false
  min : Nat
  max : Nat

namespace Penalty

variable {S : Type}

def Within (p : Penalty S) : Sentence → Prop
  | .fine => p.fine = true
  | .prison m => p.min ≤ m ∧ m ≤ p.max

/-- The court may impose any sentence within the range. -/
def allows (p : Penalty S) : Norm S Sentence :=
  { source := kzrs p.article, scope := p.scope, exceptions := p.exceptions, deontic := .permission fun _ c => p.Within c }

/-- The court must stay within the range (čl. 52 st. 1). -/
def binds (p : Penalty S) : Norm S Sentence :=
  { source := kzrs p.article, scope := p.scope, exceptions := p.exceptions, deontic := .duty fun _ c => p.Within c }

/-- Paragraphs of the code whose conditions cross are not ordered by any rule. -/
theorem unsettled {p q : Penalty S} {t u : S} (ht : p.scope t ∧ ¬ q.scope t) (hu : q.scope u ∧ ¬ p.scope u) :
    ¬ Settled p.allows q.binds ∧ ¬ Settled q.binds p.allows :=
  unsettled_within_act_of_incomparable rfl (not_moreSpecific_of (t := t) ht.1 ht.2) (not_moreSpecific_of (t := u) hu.1 hu.2)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Two paragraphs whose conditions cross collide genuinely where a sentence one allows lies outside the other. -/
theorem genuineAt {p q : Penalty S} {s t u : S} (c : Sentence) (hp : p.allows.applies s) (hq : q.binds.applies s)
    (hc : p.Within c) (hn : ¬ q.Within c) (ht : p.scope t ∧ ¬ q.scope t) (hu : q.scope u ∧ ¬ p.scope u) :
    GenuineConflictAt p.allows q.binds s :=
  ⟨⟨hp, hq, c, hc, hn⟩, unsettled ht hu⟩

/-- Two paragraphs whose conditions cross and whose ranges have no sentence in common collide genuinely as duties. -/
theorem genuineApart {p q : Penalty S} {s t u : S} (hp : p.binds.applies s) (hq : q.binds.applies s)
    (hn : ∀ c, ¬ (p.Within c ∧ q.Within c)) (ht : p.scope t ∧ ¬ q.scope t) (hu : q.scope u ∧ ¬ p.scope u) :
    GenuineConflict p.binds q.binds :=
  ⟨s, ⟨hp, hq, hn⟩,
    unsettled_within_act_of_incomparable rfl (not_moreSpecific_of (t := t) ht.1 ht.2) (not_moreSpecific_of (t := u) hu.1 hu.2)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- A paragraph with strictly narrower conditions prevails as the special one. -/
theorem settled {p q : Penalty S} (h : ∀ s, p.scope s → q.scope s) {t : S} (ht : q.scope t ∧ ¬ p.scope t) :
    Settled p.binds q.allows :=
  settled_specialis_within_act rfl rfl rfl ⟨h, t, ht⟩ (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ### The reading not taken: two offences in concurrence (čl. 56 st. 1) -/

/-- A sentence determined for one of several offences. -/
structure Fixing where
  /-- The paragraph under which it is determined. -/
  offence : String
  sentence : Sentence

def allowsIfTwo (p : Penalty S) : Norm S Fixing :=
  { source := kzrs p.article, scope := p.scope, exceptions := p.exceptions
    deontic := .permission fun _ f => f.offence = p.article ∧ p.Within f.sentence }

def bindsIfTwo (p : Penalty S) : Norm S Fixing :=
  { source := kzrs p.article, scope := p.scope, exceptions := p.exceptions
    deontic := .duty fun _ f => f.offence = p.article → p.Within f.sentence }

/-- Where the act is two offences, each range bounds only its own sentence, and nothing collides. -/
theorem not_collide_if_two {p q : Penalty S} (h : p.article ≠ q.article) (s : S) : ¬ Collide p.allowsIfTwo q.bindsIfTwo s := by
  intro ⟨_, _, f, ⟨hf, _⟩, hn⟩
  exact hn fun hq => absurd (hf.symm.trans hq) h

end Penalty

/-! ## The situation -/

/-- A completed intercourse (or an equated act) with another person, by a perpetrator who knew the victim's age and the other facts. -/
structure Case where
  /-- The victim's age in months (15 years are 180, 18 years 216: čl. 123 st. 1 tač. 7). -/
  age : Nat
  /-- Forced, by force or a threat to attack directly the life or body of the victim or a close person (čl. 165 st. 1). -/
  force : Bool := false
  /-- The child is entrusted to the perpetrator for teaching, upbringing, keeping, custody or care (čl. 173 st. 1). -/
  entrusted : Bool := false
  /-- The position is abused towards a child subordinate to or dependent on the perpetrator, or a mental disorder or helpless state is used (čl. 173 st. 3). -/
  abuse : Bool := false
  /-- Another circumstance of čl. 165 st. 2 than the victim's age (cruelty, several persons, hatred, grievous injury, pregnancy, …). -/
  otherCircumstance : Bool := false
  /-- The victim died of the act (čl. 165 st. 3). -/
  death : Bool := false

/-- Čl. 165 st. 2 (quoted above). Conditions: the force of st. 1, and a child older than 15 or another circumstance of st. 2. Exception: death (st. 3).
Range: five to 15 years. -/
def rape : Penalty Case :=
  { article := "čl. 165 st. 2"
    scope := fun s => s.force ∧ ((180 < s.age ∧ s.age < 216) ∨ s.otherCircumstance)
    exceptions := [⟨kzrs "čl. 165 st. 3", fun s => s.death⟩]
    min := 60, max := 180 }

/-- Čl. 173 st. 1 (quoted above). Conditions: a child who has turned 15, entrusted to the perpetrator. The list of persons ends with 'ili drugo lice', so it adds nothing to
the entrusting. Exception: st. 3. Range: two to eight years. -/
def care : Penalty Case :=
  { article := "čl. 173 st. 1"
    scope := fun s => 180 ≤ s.age ∧ s.age < 216 ∧ s.entrusted
    exceptions := [⟨kzrs "čl. 173 st. 3", fun s => s.abuse⟩]
    min := 24, max := 96 }

/-- Čl. 173 st. 3, for the acts of st. 1. Range: two to ten years. -/
def careAbused : Penalty Case :=
  { article := "čl. 173 st. 3"
    scope := fun s => 180 ≤ s.age ∧ s.age < 216 ∧ s.entrusted ∧ s.abuse
    min := 24, max := 120 }

/-- A stepfather forces his stepdaughter of 16, who is in his care. -/
def stepdaughter : Case := { age := 198, force := true, entrusted := true }

/-- The same where the court also finds that he abused his position. -/
def dependent : Case := { stepdaughter with abuse := true }

/-- A teacher and a pupil of 16, without force: čl. 173 only. -/
def withoutForce : Case := { age := 198, entrusted := true }

/-- The same with abuse of the position. -/
def abusedWithoutForce : Case := { withoutForce with abuse := true }

/-- A stranger forces a child of 16: čl. 165 st. 2 only. -/
def stranger : Case := { age := 198, force := true }

/-- A stepfather forces his stepdaughter of 16 to intercourse. She is a child older than 15 and force is used, so čl. 165 st. 2 allows 12 years. She has turned 15 and is in
his care, so čl. 173 st. 1 forbids more than eight. Neither paragraph is the special one: the first covers a stranger, the second a teacher who uses no force. -/
theorem conflict : GenuineConflict rape.allows care.binds :=
  ⟨stepdaughter, Penalty.genuineAt (t := stranger) (u := withoutForce) (.prison 144)
    (by simp [Norm.applies, Penalty.allows, rape, stepdaughter]) (by simp [Norm.applies, Penalty.binds, care, stepdaughter])
    (by simp [Penalty.Within, rape]) (by simp [Penalty.Within, care])
    (by simp [rape, care, stranger]) (by simp [rape, care, withoutForce])⟩

/-- The other way round: čl. 173 st. 1 allows three years, čl. 165 st. 2 at least five, which nothing lowers (čl. 54 st. 3). -/
theorem conflict_below_floor : GenuineConflict care.allows rape.binds :=
  ⟨stepdaughter, Penalty.genuineAt (t := withoutForce) (u := stranger) (.prison 36)
    (by simp [Norm.applies, Penalty.allows, care, stepdaughter]) (by simp [Norm.applies, Penalty.binds, rape, stepdaughter])
    (by simp [Penalty.Within, care]) (by simp [Penalty.Within, rape])
    (by simp [rape, care, withoutForce]) (by simp [rape, care, stranger])⟩

/-- If the forcing is also an abuse of the position, čl. 173 st. 3 takes the place of st. 1, and 12 years is above its ten as well. -/
theorem conflict_if_position_abused : GenuineConflict rape.allows careAbused.binds :=
  ⟨dependent, Penalty.genuineAt (t := stranger) (u := abusedWithoutForce) (.prison 144)
    (by simp [Norm.applies, Penalty.allows, rape, dependent, stepdaughter])
    (by simp [Norm.applies, Penalty.binds, careAbused, dependent, stepdaughter])
    (by simp [Penalty.Within, rape]) (by simp [Penalty.Within, careAbused])
    (by simp [rape, careAbused, stranger]) (by simp [rape, careAbused, abusedWithoutForce, withoutForce])⟩

/-- Čl. 165 st. 2, only its alternative of a child older than 15. -/
def rapeOfChild : Penalty Case := { rape with scope := fun s => s.force ∧ 180 < s.age ∧ s.age < 216 }

/-- Compared with that alternative alone the conditions still cross. -/
theorem conflict_child_alternative : GenuineConflict rapeOfChild.allows care.binds :=
  ⟨stepdaughter, Penalty.genuineAt (t := stranger) (u := withoutForce) (.prison 144)
    (by simp [Norm.applies, Penalty.allows, rapeOfChild, rape, stepdaughter]) (by simp [Norm.applies, Penalty.binds, care, stepdaughter])
    (by simp [Penalty.Within, rapeOfChild, rape]) (by simp [Penalty.Within, care])
    (by simp [rapeOfChild, care, stranger]) (by simp [rapeOfChild, care, withoutForce])⟩

/-! ## Controls: the readings not taken -/

theorem no_collision_if_two (s : Case) : ¬ Collide rape.allowsIfTwo care.bindsIfTwo s :=
  Penalty.not_collide_if_two (by decide) s

/-- Čl. 173 st. 1 read as covering only intercourse without force, which čl. 165 punishes. -/
def careWithoutForce : Penalty Case := { care with exceptions := ⟨kzrs "čl. 165 st. 1", fun s => s.force⟩ :: care.exceptions }

theorem not_genuine_if_only_without_force : ¬ GenuineConflict rape.allows careWithoutForce.binds := by
  intro ⟨_, ⟨hr, hc, _⟩, _⟩
  exact hc.2 _ (List.Mem.head _) hr.1.1

end BihLaw.Findings.Bih3545
