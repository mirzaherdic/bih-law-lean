import BihLaw.Defeasible

/-!
# BIH-2220, blind cross-check (MH-1957)

Independent second formalization, from the claim and the corpus text only. Both provisions punish forcing a child under 15 to
sexual intercourse, in different bands. Čl. 49 st. 1 binds the court to 'granicama koje su zakonom propisane za to krivično
djelo'. The witness sentence breaks a ceiling, so mitigation (čl. 50, 51), which lowers floors only, plays no part.
The offender is an adult (a child is not sentenced to 'kazna zatvora', čl. 43 st. 3) and acts with intent.
-/

namespace BihLaw.Findings.Bih2220CrossCheck

/-- The Krivični zakon FBiH, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Krivični zakon Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
    article }

/-- One adult's sexual intercourse, or 's njim izjednačena spolna radnja', with one other person. The variants with a third
person or on the victim's own body stand in both articles alike and are left out. -/
structure Situation where
  /-- the victim's completed years -/
  age : Nat
  /-- 'upotrebom sile': the victim is compelled by force -/
  force : Bool
  /-- compelled by a 'prijetnja da će izravno napasti na njezin život ili tijelo' or that of a person close to the victim -/
  threatToLifeOrBody : Bool
  /-- compelled by any other threat -/
  otherThreat : Bool
  /-- use of the child's 'duševna poremećenost ili nemoćno stanje' (čl. 210c st. 3) -/
  usesHelplessness : Bool
  /-- 'na naročito svirep ili ponižavajući način' (čl. 210c), 'osobito okrutan ili osobito ponižavajući' (čl. 203) -/
  cruelOrDegrading : Bool
  /-- 'od strane više osoba' (at least two, čl. 2 st. 21) -/
  severalPersons : Bool
  /-- several offenders and also several acts of intercourse with the same person (čl. 203 st. 4) -/
  severalActsTogether : Bool
  /-- 'teška tjelesna povreda' -/
  severeInjury : Bool
  /-- 'teško narušavanje zdravlja' (čl. 210c only) -/
  severeHealthDamage : Bool
  pregnancy : Bool
  /-- 'član porodice ili bliska osoba' of the offender (čl. 2 st. 15, 16) -/
  familyOrClose : Bool
  /-- one of the persons of čl. 210c st. 2: a blood relative listed there, a step-parent, a guardian, a teacher, a doctor or
  another person the child is entrusted to -/
  personOfTrust : Bool
  /-- 'posebno ranjiva zbog bolesti, zavisnosti, trudnoće, invaliditeta, teže tjelesne ili duševne smetnje' -/
  vulnerable : Bool
  /-- 'iz mržnje' -/
  hate : Bool
  /-- 'uz upotrebu oružja ili opasnog oruđa' -/
  weapon : Bool
  death : Bool
  /-- 'u otklonjivoj zabludi u odnosu na životnu dob djeteta' (čl. 210c st. 8) -/
  mistakenAboutAge : Bool

/-- Čl. 210c st. 3: 'kaznom zatvora najmanje tri godine'; čl. 43 st. 1 sets the ceiling of 'kazna zatvora' at 20 years.
Sentences are in months. -/
def ChildBand (months : Nat) : Prop := 36 ≤ months ∧ months ≤ 240

/-- Čl. 203 st. 5: 'kaznom zatvora od pet do 15 godina'. -/
def RapeBand (months : Nat) : Prop := 60 ≤ months ∧ months ≤ 180

/-- Čl. 210c st. 3: the act of st. 1 (intercourse 's djetetom mlađim od 15 godina') 'učinjeno upotrebom sile ili prijetnje ili
iskorištavanjem duševne poremećenosti ili nemoćnog stanja djeteta ili na naročito svirep ili ponižavajući način ili od strane više
osoba ili je uslijed djela nastupila teška tjelesna povreda, teško narušavanje zdravlja ili trudnoća'. St. 4 (the same by a person
of trust), st. 5 (death) and st. 8 (avoidable mistake about the age) have their own bands. St. 9 (ages at most three years apart)
speaks of st. 1 and 6 only. -/
def forcedChild : Norm Situation Nat where
  source := kz "čl. 210c st. 3, čl. 43 st. 1, čl. 49 st. 1"
  scope s := s.age < 15 ∧
    (s.force = true ∨ s.threatToLifeOrBody = true ∨ s.otherThreat = true ∨ s.usesHelplessness = true ∨
      s.cruelOrDegrading = true ∨ s.severalPersons = true ∨ s.severeInjury = true ∨ s.severeHealthDamage = true ∨
      s.pregnancy = true)
  exceptions :=
    [{ source := kz "čl. 210c st. 4", holds := fun s => s.personOfTrust = true },
     { source := kz "čl. 210c st. 5", holds := fun s => s.death = true },
     { source := kz "čl. 210c st. 8", holds := fun s => s.mistakenAboutAge = true }]
  deontic := .permission fun _ m => ChildBand m

/-- The circumstances of čl. 203 st. 4. 'Dijete starije od 15 godina' is one of them; the others name no age. -/
def Aggravated (s : Situation) : Prop :=
  s.familyOrClose = true ∨ s.vulnerable = true ∨ (15 ≤ s.age ∧ s.age < 18) ∨ s.cruelOrDegrading = true ∨ s.hate = true ∨
    s.severalActsTogether = true ∨ s.weapon = true ∨ s.severeInjury = true ∨ s.pregnancy = true

/-- Čl. 203 st. 5: 'krivično djelo iz stava (3)' ('drugu osobu upotrebom sile ili prijetnje da će izravno napasti na njezin život
ili tijelo ili na život ili tijelo njoj bliske osobe prisili na spolni odnošaj') 'pod okolnostima iz stava (4)'. 'Druga osoba' is a
person of any age. St. 6 (death) has its own band. -/
def aggravatedRape : Norm Situation Nat where
  source := kz "čl. 203 st. 5, st. 3, st. 4, čl. 49 st. 1"
  scope s := (s.force = true ∨ s.threatToLifeOrBody = true) ∧ Aggravated s
  exceptions := [{ source := kz "čl. 203 st. 6", holds := fun s => s.death = true }]
  deontic := .duty fun _ m => RapeBand m

/-- A stranger forces a child of 12 to intercourse, using a knife. -/
def witness : Situation :=
  { age := 12, force := true, threatToLifeOrBody := true, otherThreat := false, usesHelplessness := false
    cruelOrDegrading := false, severalPersons := false, severalActsTogether := false, severeInjury := false
    severeHealthDamage := false, pregnancy := false, familyOrClose := false, personOfTrust := false, vulnerable := false
    hate := false, weapon := true, death := false, mistakenAboutAge := false }

/-- Only čl. 210c st. 3: force, but none of the circumstances of čl. 203 st. 4. -/
def noWeapon : Situation := { witness with weapon := false }

/-- Only čl. 203 st. 5: the victim is an adult. -/
def adultVictim : Situation := { witness with age := 30 }

theorem unsettled : ¬ Settled forcedChild aggravatedRape ∧ ¬ Settled aggravatedRape forcedChild :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := noWeapon) (by simp [forcedChild, noWeapon, witness])
      (by simp [aggravatedRape, Aggravated, noWeapon, witness]))
    (not_moreSpecific_of (t := adultVictim) (by simp [aggravatedRape, Aggravated, adultVictim, witness])
      (by simp [forcedChild, adultVictim]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- A stranger forces a child of 12 to intercourse with a knife. The child is under 15 and the act is done by force (čl. 210c
st. 3); another person is forced, with a weapon (čl. 203 st. 5). A sentence of 17 years lies in the first band and above the
ceiling of the second. -/
theorem conflict : GenuineConflict forcedChild aggravatedRape :=
  ⟨witness, ⟨⟨by simp [forcedChild, witness], by simp [forcedChild, witness]⟩,
    ⟨by simp [aggravatedRape, Aggravated, witness], by simp [aggravatedRape, witness]⟩,
    204, by simp [ChildBand], by simp [RapeBand]⟩, unsettled⟩

/-- Čl. 203 st. 5 read as leaving every victim under 15 to čl. 210c. -/
def rapeOfOlderOnly : Norm Situation Nat :=
  { aggravatedRape with
    exceptions := { source := kz "čl. 210c", holds := fun s => s.age < 15 } :: aggravatedRape.exceptions }

/-- Control: if 'dijete starije od 15 godina' in čl. 203 st. 4 meant that the whole of čl. 203 leaves younger victims to čl. 210c,
nothing would collide. No words of čl. 203 or 210c say so. -/
theorem no_conflict_if_younger_left_out : ¬ GenuineConflict forcedChild rapeOfOlderOnly := by
  intro ⟨s, h, _⟩
  exact h.2.1.2 _ (List.Mem.head _) h.1.1.1

/-- Control: were the one act two offences (čl. 54 st. 1), each would have its own sentence and both bands could be kept. -/
theorem no_collision_if_two : ∃ a b : Nat, ChildBand a ∧ RapeBand b :=
  ⟨204, 120, by simp [ChildBand], by simp [RapeBand]⟩

end BihLaw.Findings.Bih2220CrossCheck
