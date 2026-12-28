import BihLaw.Defeasible

/-!
# BIH-3627: a lewd act without consent on a child: three months to three years (Brčko Krivični zakon čl. 205 st. 1) vs six months to five years (čl. 207e st. 3; under 15: čl. 207d st. 6)

Krivični zakon Brčko distrikta (19/20, consolidated text, with 3/24 and 14/24 applied in corpus/). Formalized in MH-2650.

Modelling choices.
* **Conduct**: the prison sentence determined for the act, in months. A range lets the court impose any sentence within it and forbids any other (čl. 49 st. 1: 'u granicama
  koje su zakonom propisane za to krivično djelo'). As two duties only, the ranges meet at six months to three years (`common_sentence`).
* **The witness sentence, four years, is above the ceiling of čl. 205**: mitigation (čl. 50, 51) lowers floors and never lifts a ceiling. The other direction, four months,
  is `conflict_reverse`; it needs an offender without a ground of mitigation.
* **The case of čl. 200** is that of its st. 1, no consent. The witness is a teacher who does not use the position, so čl. 202 st. 2 (the case of BIH-3640) is not relied on.
* **Čl. 205 reaches children.** Its words have no age ('drugim licem' in čl. 200 st. 1), and čl. 200 st. 3 names a child older than 15 among the victims. 14/24 deleted
  st. 2 of čl. 205 (the lewd act in the case of the repealed čl. 204, intercourse with a child) and left st. 1 as it was.
* **Specialty.** Neither paragraph is the narrower: čl. 205 covers adults, čl. 207e a child who agrees. This holds with the alternatives compared whole (`conflict`) and one
  by one (`conflict_alternatives`), and also if čl. 207e st. 3 asked for the conditions of st. 1 and 2 together (`conflict_if_cumulative`).
* **Under 15** (`conflict_under_fifteen`) the conditions cross only if such a child can agree in fact. If it never can, čl. 207d st. 6 is the narrower and prevails
  (`settled_if_no_consent_under_fifteen`). The finding rests on the child of 16.
* **One offence**: the same act on the same child, and the same harm. The other reading is `no_collision_if_two`.
* **Chapter XIXa** as the only rule for children: nothing would collide (`not_genuine_if_chapter_governs`). No provision says so.
-/

namespace BihLaw.Findings.Bih3627

/-- Conduct: the prison sentence determined for the act, in months. -/
abbrev Months := Nat

def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Krivični zakon Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24", article }

/-- A lewd act, without an attempt of intercourse, by one person who knew the victim's age and the other facts. -/
structure Case where
  /-- The victim's age in months (15 years are 180, 18 years 216). -/
  age : Nat
  /-- No consent ('bez njegovog pristanka', čl. 200 st. 1, 5). -/
  noConsent : Bool := false
  /-- Force, or a threat to attack life or body at once (čl. 200 st. 2). -/
  force : Bool := false
  /-- A mental illness or another state in which the victim cannot resist is used (čl. 201 st. 1); for a child, its helpless state (čl. 207e st. 2, 207d st. 3). -/
  helplessnessUsed : Bool := false
  /-- The victim's dependence is abused (čl. 202 st. 1). -/
  dependenceAbused : Bool := false
  /-- The perpetrator uses their position towards a juvenile entrusted to them (čl. 202 st. 2). -/
  positionUsed : Bool := false
  /-- A serious threat of čl. 203. -/
  seriousThreat : Bool := false
  /-- The child is entrusted to the perpetrator for care, teaching or upbringing (čl. 207e st. 1). -/
  entrusted : Bool := false
  /-- The child's mental immaturity or recklessness is used (čl. 207e st. 2). -/
  immaturityUsed : Bool := false
  /-- Another circumstance of čl. 207d st. 2, 3 or 4 (a blood relative, a cruel or degrading manner, several persons, a grave consequence). -/
  otherGraver : Bool := false
  /-- The two are at most three years apart in age (čl. 207d st. 9). -/
  closeInAge : Bool := false

/-- A penal provision: whom it punishes and the range of imprisonment. -/
structure Penalty where
  article : String
  scope : Case → Prop
  exceptions : List (Exception Case) := []
  min : Months
  max : Months

namespace Penalty

def Within (p : Penalty) (c : Months) : Prop := p.min ≤ c ∧ c ≤ p.max

/-- The court may impose any sentence within the range. -/
def allows (p : Penalty) : Norm Case Months :=
  { source := src p.article, scope := p.scope, exceptions := p.exceptions, deontic := .permission fun _ c => p.Within c }

/-- The court must stay within the range. -/
def binds (p : Penalty) : Norm Case Months :=
  { source := src p.article, scope := p.scope, exceptions := p.exceptions, deontic := .duty fun _ c => p.Within c }

/-- Two paragraphs of the act whose conditions cross collide genuinely where a sentence one allows lies outside the other. -/
theorem genuine {p q : Penalty} {s t u : Case} (c : Months) (hp : p.allows.applies s) (hq : q.binds.applies s)
    (hc : p.Within c) (hn : ¬ q.Within c) (ht : p.scope t ∧ ¬ q.scope t) (hu : q.scope u ∧ ¬ p.scope u) :
    GenuineConflict p.allows q.binds :=
  ⟨s, ⟨hp, hq, c, hc, hn⟩,
    unsettled_within_act_of_incomparable rfl (not_moreSpecific_of (t := t) ht.1 ht.2) (not_moreSpecific_of (t := u) hu.1 hu.2)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- A sentence determined for one of several offences in concurrence (čl. 54 st. 1). -/
structure Fixing where
  offence : String
  months : Months

def allowsIfTwo (p : Penalty) : Norm Case Fixing :=
  { source := src p.article, scope := p.scope, exceptions := p.exceptions
    deontic := .permission fun _ f => f.offence = p.article ∧ p.Within f.months }

def bindsIfTwo (p : Penalty) : Norm Case Fixing :=
  { source := src p.article, scope := p.scope, exceptions := p.exceptions
    deontic := .duty fun _ f => f.offence = p.article → p.Within f.months }

theorem not_collide_if_two {p q : Penalty} (h : p.article ≠ q.article) (s : Case) : ¬ Collide p.allowsIfTwo q.bindsIfTwo s := by
  intro ⟨_, _, f, ⟨hf, _⟩, hn⟩
  exact hn fun hq => absurd (hf.symm.trans hq) h

end Penalty

/-- Čl. 205 st. 1: 'Ko u slučajevima iz člana 200 (Silovanje), 201 (Spolni odnos s nemoćnim lice,), 202 (Spolni odnos zloupotrebom položaja) i 203 (Prinuda na spolni
odnos) ovoga zakona, kad nije učinjen ni pokušaj tog krivičnog djela, počini samo bludnu radnju, kaznit će se kaznom zatvora od tri mjeseca do tri godine.'

Conditions: one of the four cases; no attempt (in the situation type). A juvenile in the case of čl. 202 st. 2 is under 18 and entrusted. -/
def lewd : Penalty :=
  { article := "čl. 205 st. 1"
    scope := fun s => s.noConsent ∨ s.force ∨ s.helplessnessUsed ∨ s.dependenceAbused ∨ (s.age < 216 ∧ s.entrusted ∧ s.positionUsed) ∨ s.seriousThreat
    min := 3, max := 36 }

/-- Čl. 207e st. 3: 'Ko pod uslovima iz stavova 1 i 2 ovog člana učini bludnu radnju, kaznit će se kaznom zatvora od šest mjeseci do pet godina.' St. 1: 's djetetom koje je
navršilo 15 godina koje mu je povjereno na čuvanje, učenje, vaspitanje, staranje ili njegu'; st. 2: 's djetetom starijim od 15 godina, iskoristivši njegovu psihičku
nezrelost ili lakomislenost ili stanje nemoći'. Čl. 2 st. 13: 'Dijete je lice koje nije navršilo 18 godina života.'

Conditions: those of st. 1 or those of st. 2. -/
def abuse : Penalty :=
  { article := "čl. 207e st. 3"
    scope := fun s => s.age < 216 ∧ ((180 ≤ s.age ∧ s.entrusted) ∨ (180 < s.age ∧ (s.immaturityUsed ∨ s.helplessnessUsed)))
    min := 6, max := 60 }

/-- A teacher touches a pupil of 16 who refuses. -/
def pupil : Case := { age := 198, noConsent := true, entrusted := true }

/-- The pupil agrees and the teacher does not use the position: čl. 207e st. 3 only. -/
def agreeing : Case := { age := 198, entrusted := true }

/-- An adult who refuses: čl. 205 st. 1 only. -/
def adult : Case := { age := 360, noConsent := true }

/-- A teacher touches a pupil of 16 who refuses. The pupil is a child of 15 or more entrusted to the teacher, so čl. 207e st. 3 allows four years. There was no consent, the
case of čl. 200 st. 1, and only a lewd act, so čl. 205 st. 1 forbids more than three. Neither paragraph is the special one: the first covers a child who agrees, the second an
adult. -/
theorem conflict : GenuineConflict abuse.allows lewd.binds :=
  Penalty.genuine (s := pupil) (t := agreeing) (u := adult) 48
    (by simp [Norm.applies, Penalty.allows, abuse, pupil]) (by simp [Norm.applies, Penalty.binds, lewd, pupil])
    (by simp [Penalty.Within, abuse]) (by simp [Penalty.Within, lewd])
    (by simp [abuse, lewd, agreeing]) (by simp [abuse, lewd, adult])

/-- The other direction: four months, allowed by čl. 205 st. 1, is below the floor of čl. 207e st. 3. The teacher has no ground of mitigation. -/
theorem conflict_reverse : GenuineConflict lewd.allows abuse.binds :=
  Penalty.genuine (s := pupil) (t := adult) (u := agreeing) 4
    (by simp [Norm.applies, Penalty.allows, lewd, pupil]) (by simp [Norm.applies, Penalty.binds, abuse, pupil])
    (by simp [Penalty.Within, lewd]) (by simp [Penalty.Within, abuse])
    (by simp [abuse, lewd, adult]) (by simp [abuse, lewd, agreeing])

/-- As two duties only, the ranges meet at six months to three years. -/
theorem common_sentence (c : Nat) : (lewd.Within c ∧ abuse.Within c) ↔ (6 ≤ c ∧ c ≤ 36) := by
  show ((3 ≤ c ∧ c ≤ 36) ∧ (6 ≤ c ∧ c ≤ 60)) ↔ (6 ≤ c ∧ c ≤ 36)
  omega

/-! ## Other ways of comparing -/

/-- Čl. 205 st. 1 in the case of čl. 200 st. 1 alone. -/
def lewdNoConsent : Penalty := { lewd with scope := fun s => s.noConsent }

/-- Čl. 207e st. 3 under the conditions of st. 1 alone. -/
def abuseEntrusted : Penalty := { abuse with scope := fun s => s.age < 216 ∧ 180 ≤ s.age ∧ s.entrusted }

/-- Alternative against alternative the conditions still cross. -/
theorem conflict_alternatives : GenuineConflict abuseEntrusted.allows lewdNoConsent.binds :=
  Penalty.genuine (s := pupil) (t := agreeing) (u := adult) 48
    (by simp [Norm.applies, Penalty.allows, abuseEntrusted, abuse, pupil]) (by simp [Norm.applies, Penalty.binds, lewdNoConsent, lewd, pupil])
    (by simp [Penalty.Within, abuseEntrusted, abuse]) (by simp [Penalty.Within, lewdNoConsent, lewd])
    (by simp [abuseEntrusted, lewdNoConsent, agreeing]) (by simp [abuseEntrusted, lewdNoConsent, adult])

/-- Čl. 207e st. 3 if 'pod uslovima iz stavova 1 i 2' asked for both together. -/
def abuseCumulative : Penalty :=
  { abuse with scope := fun s => s.age < 216 ∧ 180 < s.age ∧ s.entrusted ∧ (s.immaturityUsed ∨ s.helplessnessUsed) }

/-- Then a teacher who uses the pupil's immaturity and touches them against their will is the witness. -/
theorem conflict_if_cumulative : GenuineConflict abuseCumulative.allows lewd.binds :=
  Penalty.genuine (s := { pupil with immaturityUsed := true }) (t := { agreeing with immaturityUsed := true }) (u := adult) 48
    (by simp [Norm.applies, Penalty.allows, abuseCumulative, abuse, pupil]) (by simp [Norm.applies, Penalty.binds, lewd, pupil])
    (by simp [Penalty.Within, abuseCumulative, abuse]) (by simp [Penalty.Within, lewd])
    (by simp [abuseCumulative, lewd, agreeing]) (by simp [abuseCumulative, lewd, adult])

/-! ## A child under 15 -/

/-- Čl. 207d st. 6: 'Ko nad djetetom mlađim od 15 godina učini bludnu radnju ili ga navede da učini bludnu radnju s drugim licem, kaznit će se kaznom zatvora od šest mjeseci
do pet godina.' Exceptions: st. 7 (the conditions of st. 2, 3 and 4: one to eight years) and st. 9 (at most three years apart). A mistake about the age (st. 8) is outside
the situation. St. 3 has 'sile ili prijetnje', so a serious threat counts too. -/
def underFifteen : Penalty :=
  { article := "čl. 207d st. 6"
    scope := fun s => s.age < 180
    exceptions := [⟨src "čl. 207d st. 7", fun s => s.entrusted ∨ s.force ∨ s.seriousThreat ∨ s.helplessnessUsed ∨ s.otherGraver⟩, ⟨src "čl. 207d st. 9", fun s => s.closeInAge⟩]
    min := 6, max := 60 }

/-- A stranger touches a child of 14 who refuses. If a child of that age can agree in fact, the conditions cross here too. -/
theorem conflict_under_fifteen : GenuineConflict underFifteen.allows lewd.binds :=
  Penalty.genuine (s := { age := 168, noConsent := true }) (t := { age := 168 }) (u := adult) 48
    (by simp [Norm.applies, Penalty.allows, underFifteen]) (by simp [Norm.applies, Penalty.binds, lewd])
    (by simp [Penalty.Within, underFifteen]) (by simp [Penalty.Within, lewd])
    (by simp [underFifteen, lewd]) (by simp [underFifteen, lewd, adult])

/-- Čl. 205 st. 1 if a child under 15 could never consent (čl. 200 st. 5: 'bilo je sposobno donijeti i izraziti takvu odluku'). -/
def lewdNoConsentUnderFifteen : Penalty := { lewd with scope := fun s => lewd.scope s ∨ s.age < 180 }

/-- On that reading čl. 207d st. 6 is the special rule and its six months to five years prevail. -/
theorem settled_if_no_consent_under_fifteen : Settled underFifteen.allows lewdNoConsentUnderFifteen.binds :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => Or.inr h, adult, by simp [Penalty.binds, lewdNoConsentUnderFifteen, lewd, adult], by simp [Penalty.allows, underFifteen, adult]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Controls: the readings not taken -/

/-- Two offences: each range bounds only its own sentence. -/
theorem no_collision_if_two (s : Case) : ¬ Collide abuse.allowsIfTwo lewd.bindsIfTwo s :=
  Penalty.not_collide_if_two (by decide) s

/-- Čl. 205 st. 1 if chapter XIXa governed every lewd act on a child it punishes. -/
def lewdOutsideXIXa : Penalty := { lewd with exceptions := [⟨src "čl. 207d, 207e", fun s => s.age < 180 ∨ abuse.scope s⟩] }

theorem not_genuine_if_chapter_governs : ¬ GenuineConflict abuse.allows lewdOutsideXIXa.binds := by
  intro ⟨_, ⟨ha, hl, _⟩, _⟩
  exact hl.2 _ (List.Mem.head _) (Or.inr ha.1)

end BihLaw.Findings.Bih3627
