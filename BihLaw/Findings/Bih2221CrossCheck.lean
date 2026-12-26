import BihLaw.Defeasible

/-!
# BIH-2221, blind cross-check (MH-1957)

Independent second formalization, from the claim and the corpus text only. Čl. 203 st. 4 punishes intercourse without consent with a
child older than 15; čl. 210d st. 1 and 2 punish intercourse with such a child by a person it is entrusted to, or by use of its
weakness. The bands differ. Čl. 49 st. 1 binds the court to the band. The witness sentence breaks a ceiling, so mitigation
(čl. 50, 51) plays no part. The offender is an adult and acts with intent.
-/

namespace BihLaw.Findings.Bih2221CrossCheck

/-- The Krivični zakon FBiH, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Krivični zakon Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
    article }

/-- Consent in the sense of čl. 203 st. 7: 'svojom voljom odlučila stupiti u spolni odnošaj … i bila je sposobna donijeti i
izraziti takvu odluku'; it is absent 'osobito' where a position towards a dependent person is abused or a state is used in which the
person could not express refusal. -/
inductive Consent where
  | given
  /-- absent, and the offender knows it or accepts it -/
  | absent
  /-- absent, but the offender is 'u otklonjivoj zabludi u pogledu postojanja pristanka' (čl. 203 st. 2) -/
  | absentByMistake
  deriving DecidableEq

/-- One adult's 'spolni odnošaj' ('obljuba' in čl. 210d) or 's njim izjednačena spolna radnja' with one other person. The variants
with a third person or on the victim's own body stand in both articles alike and are left out. -/
structure Situation where
  /-- the victim's completed years -/
  age : Nat
  consent : Consent
  /-- force, or a threat to attack life or body (čl. 203 st. 3) -/
  forced : Bool
  /-- the offender is one of the persons of čl. 210d st. 1 and the child is entrusted to them 'na čuvanje, učenje, vaspitanje,
  staranje ili njegu' -/
  entrusted : Bool
  /-- use of the child's 'psihička nezrelost ili lakomislenost' (čl. 210d st. 2) -/
  usesImmaturity : Bool
  /-- use of the child's 'stanje nemoći' (čl. 210d st. 2) -/
  usesHelplessness : Bool
  /-- 'član porodice ili bliska osoba' (čl. 2 st. 15, 16) -/
  familyOrClose : Bool
  /-- 'posebno ranjiva zbog bolesti, zavisnosti, trudnoće, invaliditeta, teže tjelesne ili duševne smetnje' -/
  vulnerable : Bool
  /-- cruel or degrading way, hatred, several offenders with several acts, weapon, severe injury or pregnancy (čl. 203 st. 4) -/
  otherAggravation : Bool
  death : Bool

/-- 'dijete starije od 15 godina', 'dijete koje je navršilo 15 godina'; a child is under 18 (čl. 2 st. 12). -/
def OlderChild (s : Situation) : Prop := 15 ≤ s.age ∧ s.age < 18

/-- Čl. 203 st. 4: 'kaznom zatvora od tri do 12 godina', in months. -/
def RapeBand (months : Nat) : Prop := 36 ≤ months ∧ months ≤ 144

/-- Čl. 210d st. 1, and st. 2 by reference: 'kaznom zatvora od jedne do deset godina'. -/
def AbuseBand (months : Nat) : Prop := 12 ≤ months ∧ months ≤ 120

/-- Čl. 203 st. 4: 'krivično djelo iz stava (1)' (intercourse with another person 'bez njezina pristanka') towards a family member or
close person, a specially vulnerable person or 'djetetu starijem od 15 godina', or in another listed circumstance. St. 2 (avoidable
mistake about consent), st. 5 (force) and st. 6 (death) have their own bands. -/
def rape : Norm Situation Nat where
  source := kz "čl. 203 st. 4, st. 1, st. 7, čl. 49 st. 1"
  scope s := s.consent ≠ .given ∧
    (s.familyOrClose = true ∨ s.vulnerable = true ∨ OlderChild s ∨ s.otherAggravation = true)
  exceptions :=
    [{ source := kz "čl. 203 st. 2", holds := fun s => s.consent = .absentByMistake },
     { source := kz "čl. 203 st. 5", holds := fun s => s.forced = true },
     { source := kz "čl. 203 st. 6", holds := fun s => s.death = true }]
  deontic := .permission fun _ m => RapeBand m

/-- Which paragraph of čl. 210d is taken. -/
inductive Limb where
  /-- st. 1, the child is entrusted to the offender -/
  | care
  /-- st. 2, its weakness is used -/
  | weakness
  /-- st. 1 or st. 2, which share one band -/
  | either
  deriving DecidableEq

def UsesWeakness (s : Situation) : Prop := s.usesImmaturity = true ∨ s.usesHelplessness = true

def Limb.Holds (l : Limb) (s : Situation) : Prop :=
  match l with
  | .care => s.entrusted = true
  | .weakness => UsesWeakness s
  | .either => s.entrusted = true ∨ UsesWeakness s

/-- Čl. 210d st. 1: a blood relative, step-parent, adopter, guardian, teacher, doctor, cleric or other person 'koja izvrši obljubu
ili s njom izjednačenu spolnu radnju s djetetom koje je navršilo 15 godina koje mu je povjereno na čuvanje, učenje, vaspitanje,
staranje ili njegu'. St. 2: 'Kaznom iz stava (1) … i ko izvrši obljubu … s djetetom starijim od 15 godina, iskoristivši njegovu
psihičku nezrelost ili lakomislenost ili stanje nemoći'. Neither says anything of consent. -/
def abuse (l : Limb) : Norm Situation Nat where
  source := kz "čl. 210d st. 1, st. 2, čl. 49 st. 1"
  scope s := OlderChild s ∧ l.Holds s
  deontic := .duty fun _ m => AbuseBand m

/-- A teacher has intercourse with a pupil of 16 entrusted to them, who has said no. No force, no threat to life or body. -/
def teacher : Situation :=
  { age := 16, consent := .absent, forced := false, entrusted := true, usesImmaturity := false, usesHelplessness := false
    familyOrClose := false, vulnerable := false, otherAggravation := false, death := false }

/-- A stranger has intercourse with a child of 16 who lies unconscious. -/
def unconscious : Situation := { teacher with entrusted := false, usesHelplessness := true }

/-- Only čl. 203 st. 4: a stranger, no care and no weakness used. -/
def stranger : Situation := { teacher with entrusted := false }

/-- Only čl. 210d: the child decided freely, but is entrusted to the offender and its immaturity is used. -/
def consenting : Situation := { teacher with consent := .given, usesImmaturity := true }

theorem unsettled (l : Limb) : ¬ Settled rape (abuse l) ∧ ¬ Settled (abuse l) rape :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := stranger) (by simp [rape, OlderChild, stranger, teacher])
      (by cases l <;> simp [abuse, Limb.Holds, UsesWeakness, stranger, teacher]))
    (not_moreSpecific_of (t := consenting)
      (by cases l <;> simp [abuse, OlderChild, Limb.Holds, UsesWeakness, consenting, teacher])
      (by simp [rape, consenting]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- St. 1 alone: the entrusted child. -/
theorem conflict_care : GenuineConflict rape (abuse .care) :=
  ⟨teacher, ⟨⟨by simp [rape, OlderChild, teacher], by simp [rape, teacher]⟩,
    ⟨by simp [abuse, OlderChild, Limb.Holds, teacher], by simp [abuse]⟩,
    132, by simp [RapeBand], by simp [AbuseBand]⟩, unsettled _⟩

/-- St. 2 alone: the child's helpless state is used. -/
theorem conflict_weakness : GenuineConflict rape (abuse .weakness) :=
  ⟨unconscious, ⟨⟨by simp [rape, OlderChild, unconscious, teacher], by simp [rape, unconscious, teacher]⟩,
    ⟨by simp [abuse, OlderChild, Limb.Holds, UsesWeakness, unconscious, teacher], by simp [abuse]⟩,
    132, by simp [RapeBand], by simp [AbuseBand]⟩, unsettled _⟩

/-- A teacher has intercourse with a pupil of 16 entrusted to them, who has said no. There is no consent and the victim is a child
older than 15 (čl. 203 st. 4); the child is entrusted to the offender (čl. 210d st. 1). A sentence of 11 years lies in the first
band and above the ceiling of the second. -/
theorem conflict : GenuineConflict rape (abuse .either) :=
  ⟨teacher, ⟨⟨by simp [rape, OlderChild, teacher], by simp [rape, teacher]⟩,
    ⟨by simp [abuse, OlderChild, Limb.Holds, teacher], by simp [abuse]⟩,
    132, by simp [RapeBand], by simp [AbuseBand]⟩, unsettled _⟩

/-- Čl. 210d read as covering only a child who consented. -/
def abuseWithConsentOnly (l : Limb) : Norm Situation Nat :=
  { abuse l with exceptions := [{ source := kz "čl. 203", holds := fun s => s.consent ≠ .given }] }

/-- Control: if čl. 210d covered only the child who consented, nothing would collide. No words of čl. 210d say so. -/
theorem no_conflict_if_consent_required (l : Limb) : ¬ GenuineConflict rape (abuseWithConsentOnly l) := by
  intro ⟨s, h, _⟩
  exact h.2.1.2 _ (List.Mem.head _) h.1.1.1

/-- Control: were the one act two offences (čl. 54 st. 1), each would have its own sentence and both bands could be kept. -/
theorem no_collision_if_two : ∃ a b : Nat, RapeBand a ∧ AbuseBand b :=
  ⟨132, 60, by simp [RapeBand], by simp [AbuseBand]⟩

end BihLaw.Findings.Bih2221CrossCheck
