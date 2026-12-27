import BihLaw.Defeasible

/-!
# BIH-3492, blind cross-check (MH-2546)

Independent second formalization, from the claim and the corpus text only. Čl. 156a st. 2 and čl. 189 st. 2 both punish the person who puts a
photograph of a child of the own family on a network. The court must keep to the range of the offence (čl. 52 st. 1). The sentence used lies
above a ceiling, so mitigation (čl. 53, 54) does not matter; one publication is no continued offence (čl. 57).
-/

namespace BihLaw.Findings.Bih3492CrossCheck

/-- The Krivični zakonik Republike Srpske, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .rs, rank := .law
    act := "Krivični zakonik Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23"
    article }

/-- The main punishment for the one offence (čl. 44 st. 1, 2 and 4). -/
inductive Penalty where
  /-- 'novčana kazna' as the main punishment -/
  | fine
  /-- 'kazna zatvora', in months -/
  | prison (months : Nat)
  deriving DecidableEq

/-- Prison alone, between two limits in months. -/
def Prison (lo hi : Nat) : Penalty → Prop
  | .fine => False
  | .prison m => lo ≤ m ∧ m ≤ hi

/-- 'novčanom kaznom ili kaznom zatvora do …': prison from the general minimum of three months (čl. 46 st. 1) to `hi` months, or a fine. -/
def FineOrPrison (hi : Nat) : Penalty → Prop
  | .fine => True
  | .prison m => 3 ≤ m ∧ m ≤ hi

/-- What is made public. -/
inductive Content where
  /-- 'fotografija' that shows the person -/
  | photograph
  /-- the other items of čl. 156a st. 1: 'spis, portret, … video-zapis, film ili fonogram' -/
  | otherRecord
  /-- 'nešto iz ličnog ili porodičnog života' or the identity, told without any such record (čl. 189 st. 1) -/
  | toldFact
  deriving DecidableEq

structure Situation where
  content : Content
  /-- the content is 'ličnog karaktera', from the person's private or family life -/
  personal : Bool
  /-- a consent that čl. 156a st. 1 asks for is missing -/
  noConsent : Bool
  /-- the publication is 'suprotno propisima' -/
  againstRules : Bool
  /-- it had or could have harmful consequences for the person's private life (čl. 156a st. 1) -/
  harmToPrivateLife : Bool
  /-- the person shown is under eighteen (čl. 123 st. 1 tač. 7) -/
  child : Bool
  /-- 'član porodice ili porodične zajednice' of the one who publishes -/
  family : Bool
  /-- 'u namjeri nanošenja štete ugledu tog lica' -/
  intentToHarmReputation : Bool
  /-- the child is upset, exposed to ridicule or its safety endangered by it (čl. 189 st. 1) -/
  childHarmed : Bool
  /-- done by mass media, computer system or network, at a public gathering or otherwise, and so accessible to many (čl. 189 st. 2) -/
  accessibleToMany : Bool

/-- Čl. 156a st. 2: 'Ako je djelo iz stava 1. ovog člana učinjeno prema članu porodice ili porodične zajednice ili prema nekom drugom licu
u namjeri nanošenja štete ugledu tog lica, učinilac će se kazniti kaznom zatvora od šest mjeseci do tri godine.' St. 1: 'Ko objavi ili
prikaže spis, portret, fotografiju, … ličnog karaktera, bez pristanka lica … koje je prikazano na … fotografiji, … ili bez pristanka drugog
lica čiji se pristanak po zakonu traži, a takvo objavljivanje ili prikazivanje je imalo ili moglo da ima štetne posljedice po lični život tog
lica'. The intent is asked for in every case, also towards the family: the narrower reading, which leaves the family tie
without weight of its own. -/
def familyPhotograph : Norm Situation Penalty where
  source := kz "čl. 156a st. 2, čl. 156a st. 1, čl. 52 st. 1"
  scope s := s.content ≠ .toldFact ∧ s.personal = true ∧ s.noConsent = true ∧ s.harmToPrivateLife = true ∧
    s.intentToHarmReputation = true
  deontic := .permission fun _ p => Prison 6 36 p

/-- The other reading of čl. 156a st. 2: towards a member of the family no intent is needed. -/
def familyPhotographWide : Norm Situation Penalty :=
  { familyPhotograph with
    scope := fun s => s.content ≠ .toldFact ∧ s.personal = true ∧ s.noConsent = true ∧ s.harmToPrivateLife = true ∧
      (s.family = true ∨ s.intentToHarmReputation = true) }

/-- Čl. 189 st. 2: 'Ko djelo iz stava 1. ovoga člana izvrši putem sredstava masovne komunikacije, kompjuterskog sistema ili mreže, na javnom
skupu ili na drugi način, zbog čega je ono postalo pristupačno većem broju lica, kazniće se novčanom kaznom ili kaznom zatvora do dvije
godine.' St. 1: 'Ko iznese ili pronese nešto iz ličnog ili porodičnog života djeteta ili suprotno propisima objavi djetetovu fotografiju ili
otkrije identitet djeteta i time kod djeteta stvori stanje uznemirenosti ili ga izloži poruzi vršnjaka ili drugih lica ili na neki drugi
način ugrozi sigurnost djeteta'. The official and the professional of st. 3 are outside the case. -/
def childPrivacy : Norm Situation Penalty where
  source := kz "čl. 189 st. 2, čl. 189 st. 1, čl. 52 st. 1"
  scope s := s.child = true ∧ (s.personal = true ∨ s.againstRules = true) ∧ s.childHarmed = true ∧ s.accessibleToMany = true
  deontic := .duty fun _ p => FineOrPrison 24 p

/-- An uncle puts a private photograph of his fourteen-year-old nephew, who lives with him, on a social network, without anyone's consent and
against the rules, to harm the boy's reputation; many see it and his schoolmates mock him. -/
def witness : Situation :=
  { content := .photograph, personal := true, noConsent := true, againstRules := true, harmToPrivateLife := true, child := true
    family := true, intentToHarmReputation := true, childHarmed := true, accessibleToMany := true }

/-- Only čl. 156a: the relative shown is an adult. -/
def adultRelative : Situation := { witness with child := false }

/-- Only čl. 189: something from the child's life is told on the network, without a record. -/
def storyTold : Situation := { witness with content := .toldFact }

/-- The conditions cross, and no clause gives one article priority. -/
theorem unsettled : ¬ Settled familyPhotograph childPrivacy ∧ ¬ Settled childPrivacy familyPhotograph :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := adultRelative)
      (by simp [familyPhotograph, adultRelative, witness]) (by simp [childPrivacy, adultRelative, witness]))
    (not_moreSpecific_of (t := storyTold)
      (by simp [childPrivacy, storyTold, witness]) (by simp [familyPhotograph, storyTold, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The photograph is of the family member and published to harm the reputation (čl. 156a st. 2), and it is a child's, published on a network
where many saw it, with ridicule as the result (čl. 189 st. 2). Two and a half years of prison lie in the range of the first and above that of
the second. -/
theorem conflict : GenuineConflict familyPhotograph childPrivacy := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ?_, Norm.applies_of_no_exceptions rfl ?_, .prison 30, ?_, ?_⟩, unsettled⟩
  · simp [familyPhotograph, witness]
  · simp [childPrivacy, witness]
  · simp [Prison, FineOrPrison]
  · simp [Prison, FineOrPrison]

/-- The same if čl. 156a st. 2 asks for no intent towards the family. -/
theorem conflict_wide : GenuineConflict familyPhotographWide childPrivacy := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ?_, Norm.applies_of_no_exceptions rfl ?_, .prison 30, ?_, ?_⟩, ?_⟩
  · simp [familyPhotographWide, witness]
  · simp [childPrivacy, witness]
  · simp [Prison]
  · simp [FineOrPrison]
  · exact unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := adultRelative)
        (by simp [familyPhotographWide, adultRelative, witness]) (by simp [childPrivacy, adultRelative, witness]))
      (not_moreSpecific_of (t := storyTold)
        (by simp [childPrivacy, storyTold, witness]) (by simp [familyPhotographWide, storyTold, witness]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: were the act two offences (čl. 56 st. 1), a sentence in each range would honour both. The finding reads it as one: the same
photograph, the same child and the same harm to its private life. -/
theorem no_collision_if_two : ∃ a b : Penalty, Prison 6 36 a ∧ FineOrPrison 24 b :=
  ⟨.prison 30, .prison 24, by simp [Prison], by simp [FineOrPrison]⟩

end BihLaw.Findings.Bih3492CrossCheck
