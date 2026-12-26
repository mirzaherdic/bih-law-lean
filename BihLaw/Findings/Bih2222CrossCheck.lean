import BihLaw.Defeasible

/-!
# BIH-2222, blind cross-check (MH-1957)

Independent second formalization, from the claim and the corpus text only. Čl. 208 st. 2 and čl. 210d st. 3 punish a lewd act on a
child older than 15 with the same ceiling and different floors. The collision is therefore at the floor, and mitigation (čl. 50, 51)
is part of both bands: the witness has no ground for it.
The offender is an adult and acts with intent.
-/

namespace BihLaw.Findings.Bih2222CrossCheck

/-- The Krivični zakon FBiH, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Krivični zakon Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
    article }

/-- One adult's 'bludna radnja' (no intercourse and no equal act) with one other person. -/
structure Situation where
  /-- the victim's completed years -/
  age : Nat
  /-- the victim consented (čl. 203 st. 7) -/
  consent : Bool
  /-- force, or a threat to attack life or body (čl. 203 st. 3) -/
  forced : Bool
  /-- an offence of čl. 203 was at least attempted -/
  rapeAttempted : Bool
  /-- the offender is a blood relative listed in čl. 208 st. 2 and 210d st. 1, a step-parent or an adopter -/
  relative : Bool
  /-- the child is entrusted to the offender 'radi učenja, vaspitanja, čuvanja, staranja ili njege' -/
  entrusted : Bool
  /-- use of the child's 'psihička nezrelost ili lakomislenost' (čl. 210d st. 2) -/
  usesImmaturity : Bool
  /-- use of the child's 'stanje nemoći' (čl. 210d st. 2) -/
  usesHelplessness : Bool
  /-- a ground of čl. 50: the law lets the offender be punished more mildly, or 'naročito olakšavajuće okolnosti' exist -/
  mitigable : Bool

/-- 'dijete starije od 15 godina'; a child is under 18 (čl. 2 st. 12). -/
def OlderChild (s : Situation) : Prop := 15 ≤ s.age ∧ s.age < 18

/-- Čl. 208 st. 2: 'kaznom zatvora od jedne godine do pet godina', in months; with a ground of čl. 50 down to three months
(čl. 51 st. 1 d). -/
def LewdBand (s : Situation) (months : Nat) : Prop :=
  months ≤ 60 ∧ (12 ≤ months ∨ (s.mitigable = true ∧ 3 ≤ months))

/-- Čl. 210d st. 3: 'kaznom zatvora od šest mjeseci do pet godina'; with a ground of čl. 50 down to 30 days (čl. 51 st. 1 e). -/
def AbuseBand (s : Situation) (months : Nat) : Prop :=
  months ≤ 60 ∧ (6 ≤ months ∨ (s.mitigable = true ∧ 1 ≤ months))

/-- Čl. 208 st. 2 with st. 1: 'u slučajevima iz člana 203.' (without consent, or by force), 'kada nije učinjen ni pokušaj tog
krivičnog djela, učini samo bludnu radnju', 'prema djetetu starijem od 15 godina' or by a relative or a person the child is
entrusted to. -/
def lewd : Norm Situation Nat where
  source := kz "čl. 208 st. 2, st. 1, čl. 203 st. 1, st. 3, st. 7, čl. 49 st. 1, čl. 51 st. 1 d"
  scope s := (s.consent = false ∨ s.forced = true) ∧ s.rapeAttempted = false ∧
    (OlderChild s ∨ s.relative = true ∨ s.entrusted = true)
  deontic := .duty LewdBand

/-- Čl. 210d st. 3: 'Ko pod uvjetima iz st. (1) i (2) ovog člana izvrši bludnu radnju'. 'I' joins the two paragraphs, each with its
own offender, as alternatives: st. 1, the child of 15 or more is entrusted to the offender (a relative included); st. 2, its
immaturity, thoughtlessness or helpless state is used. Nothing is said of consent. -/
def abuse : Norm Situation Nat where
  source := kz "čl. 210d st. 3, st. 1, st. 2, čl. 49 st. 1, čl. 51 st. 1 e"
  scope s := OlderChild s ∧ (s.entrusted = true ∨ s.usesImmaturity = true ∨ s.usesHelplessness = true)
  deontic := .permission AbuseBand

/-- A stranger touches a child of 16 who lies unconscious; no intercourse is attempted; no ground for mitigation. -/
def unconscious : Situation :=
  { age := 16, consent := false, forced := false, rapeAttempted := false, relative := false, entrusted := false
    usesImmaturity := false, usesHelplessness := true, mitigable := false }

/-- A teacher touches a pupil of 16 entrusted to them, who has said no. -/
def teacher : Situation := { unconscious with entrusted := true, usesHelplessness := false }

/-- Both at once: 'pod uvjetima iz st. (1) i (2)' read cumulatively. -/
def teacherOfUnconscious : Situation := { unconscious with entrusted := true }

/-- Only čl. 208 st. 2: a stranger, no care and no weakness used. -/
def stranger : Situation := { unconscious with usesHelplessness := false }

/-- Only čl. 210d st. 3: the child decided freely, its immaturity and the care are used. -/
def consenting : Situation :=
  { unconscious with consent := true, entrusted := true, usesImmaturity := true, usesHelplessness := false }

theorem unsettled : ¬ Settled abuse lewd ∧ ¬ Settled lewd abuse :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := consenting) (by simp [abuse, OlderChild, consenting, unconscious])
      (by simp [lewd, consenting, unconscious]))
    (not_moreSpecific_of (t := stranger) (by simp [lewd, OlderChild, stranger, unconscious])
      (by simp [abuse, stranger, unconscious]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The collision holds in every situation both govern without a ground for mitigation. -/
theorem conflict_at (s : Situation) (ha : abuse.scope s) (hl : lewd.scope s) (hm : s.mitigable = false) :
    GenuineConflictAt abuse lewd s :=
  ⟨⟨Norm.applies_of_no_exceptions rfl ha, Norm.applies_of_no_exceptions rfl hl,
    8, by simp [AbuseBand], by simp [LewdBand, hm]⟩, unsettled⟩

/-- A stranger touches a child of 16 who lies unconscious. There is no consent, and the victim is a child older than 15 (čl. 208
st. 2); its helpless state is used (čl. 210d st. 3 with st. 2). A sentence of eight months lies in the band of čl. 210d st. 3 and
below the floor of čl. 208 st. 2; there is no ground for mitigation. -/
theorem conflict : GenuineConflict abuse lewd :=
  ⟨unconscious, conflict_at _ (by simp [abuse, OlderChild, unconscious]) (by simp [lewd, OlderChild, unconscious]) rfl⟩

/-- The same for the entrusted child (st. 1). -/
theorem conflict_care : GenuineConflictAt abuse lewd teacher :=
  conflict_at _ (by simp [abuse, OlderChild, teacher, unconscious]) (by simp [lewd, OlderChild, teacher, unconscious]) rfl

/-- Čl. 210d st. 3 with 'i' read cumulatively: both st. 1 and st. 2 are met. -/
def abuseBoth : Norm Situation Nat :=
  { abuse with scope := fun s =>
      OlderChild s ∧ s.entrusted = true ∧ (s.usesImmaturity = true ∨ s.usesHelplessness = true) }

/-- Control: the reading of 'i' decides nothing. -/
theorem conflict_if_cumulative : GenuineConflict abuseBoth lewd :=
  ⟨teacherOfUnconscious, ⟨⟨by simp [abuseBoth, OlderChild, teacherOfUnconscious, unconscious], by simp [abuseBoth, abuse]⟩,
    ⟨by simp [lewd, OlderChild, teacherOfUnconscious, unconscious], by simp [lewd]⟩,
    8, by simp [AbuseBand], by simp [LewdBand, teacherOfUnconscious, unconscious]⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := consenting) (by simp [abuseBoth, OlderChild, consenting, unconscious])
        (by simp [lewd, consenting, unconscious]))
      (not_moreSpecific_of (t := stranger) (by simp [lewd, OlderChild, stranger, unconscious])
        (by simp [abuseBoth, stranger, unconscious]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Čl. 210d st. 3 read as covering only a child who consented. -/
def abuseWithConsentOnly : Norm Situation Nat :=
  { abuse with exceptions := [{ source := kz "čl. 208", holds := fun s => s.consent = false ∨ s.forced = true }] }

/-- Control: if čl. 210d covered only the child who consented, nothing would collide. No words of čl. 210d say so. -/
theorem no_conflict_if_consent_required : ¬ GenuineConflict abuseWithConsentOnly lewd := by
  intro ⟨s, h, _⟩
  exact h.1.2 _ (List.Mem.head _) h.2.1.1.1

/-- Control: were the one act two offences (čl. 54 st. 1), each would have its own sentence and both bands could be kept. -/
theorem no_collision_if_two (s : Situation) : ∃ a b : Nat, AbuseBand s a ∧ LewdBand s b :=
  ⟨8, 24, by simp [AbuseBand], by simp [LewdBand]⟩

/-! ## Added after the comparison with the first module

The two witnesses above are open only while both paragraphs are compared whole. If their alternatives are compared one by one, the
helpless child who could not consent would leave čl. 210d the special rule, and the teacher čl. 208 st. 2 (the first module). The
case of used immaturity is open either way. -/

/-- A stranger uses the immaturity of a child of 16 and deceives them (čl. 203 st. 7: 'prijevare') into a lewd act. -/
def deceived : Situation := { unconscious with usesImmaturity := true, usesHelplessness := false }

/-- Čl. 210d st. 3 with the used immaturity alone. -/
def abuseOfImmaturity : Norm Situation Nat :=
  { abuse with scope := fun s => OlderChild s ∧ s.usesImmaturity = true }

/-- Čl. 208 st. 2 with the child older than 15 alone. -/
def lewdOnChild : Norm Situation Nat :=
  { lewd with scope := fun s =>
      (s.consent = false ∨ s.forced = true) ∧ s.rapeAttempted = false ∧ OlderChild s }

theorem conflict_deceived : GenuineConflictAt abuse lewd deceived :=
  conflict_at _ (by simp [abuse, OlderChild, deceived, unconscious]) (by simp [lewd, OlderChild, deceived, unconscious]) rfl

theorem conflict_alternatives : GenuineConflict abuseOfImmaturity lewdOnChild :=
  ⟨deceived, ⟨⟨by simp [abuseOfImmaturity, OlderChild, deceived, unconscious], by simp [abuseOfImmaturity, abuse]⟩,
    ⟨by simp [lewdOnChild, OlderChild, deceived, unconscious], by simp [lewdOnChild, lewd]⟩,
    8, by simp [AbuseBand], by simp [LewdBand, deceived, unconscious]⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := consenting) (by simp [abuseOfImmaturity, OlderChild, consenting, unconscious])
        (by simp [lewdOnChild, consenting, unconscious]))
      (not_moreSpecific_of (t := stranger) (by simp [lewdOnChild, OlderChild, stranger, unconscious])
        (by simp [abuseOfImmaturity, stranger, unconscious]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih2222CrossCheck
