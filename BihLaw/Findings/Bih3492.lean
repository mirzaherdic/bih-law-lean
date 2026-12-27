import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3492: publishing on a network a personal photograph of a child of one's own family to harm the child's reputation: six months to three years (RS čl. 156a st. 2) vs a fine or up to two years (čl. 189 st. 2)

Krivični zakonik Republike Srpske (64/17 to 78/26, composed from the gazettes in corpus/; no official consolidated text). Formalized in MH-2464.

Modelling choices.
* Bands: a range is read as in BIH-0096, a permission to impose any sentence within it and a duty to stay within it. Čl. 52 st. 1: 'Sud će učiniocu
  krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'. Prison is three months at the least (čl. 46 st. 1).
* Which is special: neither. Čl. 156a covers persons of any age and does not ask that anyone be distressed or that many people see it; čl. 189 covers any fact of a
  child's life and asks for a breach of regulations, not for a personal photograph or a want of consent.
* Main doubt: čl. 189 may be the special offence for children. It would be if every photograph published 'suprotno propisima' were personal and without consent
  (`settled_if_child_photograph_always_personal`). Not taken: a rule may forbid the publication although parent and child agree, for instance to protect a victim.
* Sexually explicit photographs have their own offences (čl. 170a, 175); the witness photograph is not one.
* The definition of family in čl. 190 st. 6 holds 'u smislu ovog krivičnog djela'; čl. 156a uses the ordinary word. The witness is a child of the offender's own family.
* Mitigation (čl. 53, 54) lowers floors only, and one posting is no continued offence (čl. 57). The witness sentence is above a ceiling.
* One offence described twice, or two (čl. 56)? Read as one: one publication, one victim, and one harm, that to the child's private life. The two articles stand in different chapters; the
  other reading: `no_collision_if_two`.
-/

namespace BihLaw.Findings.Bih3492

def kzSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Krivični zakonik Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23",
    article }

/-- One publication about one person. -/
structure Case where
  /-- The person shown is under eighteen (čl. 123 st. 1 tač. 7). -/
  child : Bool
  /-- The person shown is a member of the offender's family or family community. -/
  family : Bool
  /-- Done to harm the person's reputation (čl. 156a st. 2). -/
  toHarmReputation : Bool
  /-- A photograph of the person is published. -/
  photograph : Bool
  /-- It is of a personal character (čl. 156a st. 1). -/
  personal : Bool
  /-- Without the consent of the person shown, or of another whose consent the law asks for (čl. 156a st. 1). -/
  withoutConsent : Bool
  /-- It had or could have harmful consequences for the person's private life (čl. 156a st. 1). -/
  harmful : Bool
  /-- The photograph is published contrary to regulations (čl. 189 st. 1). -/
  contraryToRules : Bool
  /-- Something else from the child's personal or family life is told, or its identity revealed (čl. 189 st. 1). -/
  otherFact : Bool
  /-- The child is distressed by it, exposed to mockery, or its safety is endangered (čl. 189 st. 1). -/
  exposes : Bool
  /-- By mass media or a computer network, so that many people could see it (čl. 189 st. 2). -/
  toMany : Bool
  /-- As an official or in a professional activity (čl. 189 st. 3). -/
  professional : Bool
  /-- The person's health was gravely harmed, or the person died (čl. 156a st. 3). -/
  healthHarmed : Bool

/-- Conduct: the sentence fixed for the act. -/
inductive Sentence where
  | fine
  /-- Prison, in months. -/
  | prison (months : Nat)

/-- Čl. 156a st. 1: 'Ko objavi ili prikaže spis, portret, fotografiju, … ličnog karaktera, bez pristanka lica … koje je prikazano na … fotografiji … ili bez
pristanka drugog lica čiji se pristanak po zakonu traži, a takvo objavljivanje ili prikazivanje je imalo ili moglo da ima štetne posljedice po lični život tog
lica …'; st. 2: 'Ako je djelo iz stava 1. ovog člana učinjeno prema članu porodice ili porodične zajednice ili prema nekom drugom licu u namjeri nanošenja
štete ugledu tog lica, učinilac će se kazniti kaznom zatvora od šest mjeseci do tri godine.' Papers and recordings are left out. The aim to harm is read
with both groups or only with the second: the witness has it, and `conflict_if_intent_needed` takes the other reading. Exception: st. 3. -/
def publication : Norm Case Sentence :=
  { source := kzSource "čl. 156a st. 1, st. 2"
    scope := fun s => s.photograph = true ∧ s.personal = true ∧ s.withoutConsent = true ∧ s.harmful = true ∧
      (s.family = true ∨ s.toHarmReputation = true)
    exceptions := [{ source := kzSource "čl. 156a st. 3", holds := fun s => s.healthHarmed = true }]
    deontic := .permission fun _ c => match c with
      | .fine => False
      | .prison m => 6 ≤ m ∧ m ≤ 36 }

/-- Čl. 189 st. 1: 'Ko iznese ili pronese nešto iz ličnog ili porodičnog života djeteta ili suprotno propisima objavi djetetovu fotografiju ili otkrije
identitet djeteta i time kod djeteta stvori stanje uznemirenosti ili ga izloži poruzi vršnjaka ili drugih lica ili na neki drugi način ugrozi sigurnost
djeteta …'; st. 2: 'Ko djelo iz stava 1. ovoga člana izvrši putem sredstava masovne komunikacije, kompjuterskog sistema ili mreže, … zbog čega je ono postalo
pristupačno većem broju lica, kazniće se novčanom kaznom ili kaznom zatvora do dvije godine.' Exception: st. 3 (up to three years). -/
def childPrivacy : Norm Case Sentence :=
  { source := kzSource "čl. 189 st. 1, st. 2"
    scope := fun s => s.child = true ∧ ((s.photograph = true ∧ s.contraryToRules = true) ∨ s.otherFact = true) ∧
      s.exposes = true ∧ s.toMany = true
    exceptions := [{ source := kzSource "čl. 189 st. 3", holds := fun s => s.professional = true }]
    deontic := .duty fun _ c => match c with
      | .fine => True
      | .prison m => 3 ≤ m ∧ m ≤ 24 }

/-- Witness: a person once posts on a social network, without the consent the law asks for, a private photograph of a child of their family (crying at
home; nothing sexual), to harm the child's reputation; classmates mock the child. -/
def witness : Case :=
  { child := true, family := true, toHarmReputation := true, photograph := true, personal := true, withoutConsent := true, harmful := true,
    contraryToRules := true, otherFact := false, exposes := true, toMany := true, professional := false, healthHarmed := false }

/-- The photograph is shown to a few people and the child does not learn of it: čl. 156a only. -/
def shownToFew : Case := { witness with exposes := false, toMany := false }

/-- A stranger, with the parents' consent but contrary to a regulation, publishes the photograph of a child: čl. 189 only. -/
def withConsent : Case := { witness with family := false, toHarmReputation := false, withoutConsent := false }

theorem publication_not_excepted : ∀ e ∈ publication.exceptions, ¬ e.holds witness := by
  intro e he
  simp only [publication, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he; simp [witness]

theorem privacy_not_excepted : ∀ e ∈ childPrivacy.exceptions, ¬ e.holds witness := by
  intro e he
  simp only [childPrivacy, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he; simp [witness]

/-- The witness in words: someone posts on a social network a private, not sexual, photograph of a child of their own family, without the consent the law asks for and to
harm the child's reputation, and classmates mock the child. For that čl. 156a st. 2 allows two and a half years; čl. 189 st. 2 allows a fine or no more than
two years. -/
theorem conflict : GenuineConflict publication childPrivacy :=
  ⟨witness,
    ⟨⟨⟨rfl, rfl, rfl, rfl, Or.inl rfl⟩, publication_not_excepted⟩, ⟨⟨rfl, Or.inl ⟨rfl, rfl⟩, rfl, rfl⟩, privacy_not_excepted⟩,
      .prison 30, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := shownToFew) ⟨rfl, rfl, rfl, rfl, Or.inl rfl⟩ (fun h => Bool.noConfusion h.2.2.1))
      (not_moreSpecific_of (t := withConsent) ⟨rfl, Or.inl ⟨rfl, rfl⟩, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.2.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The other readings -/

/-- Čl. 156a st. 2 if the aim to harm the reputation were asked for also against a family member. -/
def publicationWithIntent : Norm Case Sentence :=
  { publication with
    scope := fun s => s.photograph = true ∧ s.personal = true ∧ s.withoutConsent = true ∧ s.harmful = true ∧ s.toHarmReputation = true }

/-- Čl. 189 st. 2, only its alternative of the photograph. -/
def childPhotograph : Norm Case Sentence :=
  { childPrivacy with
    scope := fun s => s.child = true ∧ s.photograph = true ∧ s.contraryToRules = true ∧ s.exposes = true ∧ s.toMany = true }

/-- With that aim, and compared on the photograph alone, the result is the same. -/
theorem conflict_if_intent_needed : GenuineConflict publicationWithIntent childPhotograph :=
  ⟨witness,
    ⟨⟨⟨rfl, rfl, rfl, rfl, rfl⟩, publication_not_excepted⟩, ⟨⟨rfl, rfl, rfl, rfl, rfl⟩, privacy_not_excepted⟩,
      .prison 30, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := shownToFew) ⟨rfl, rfl, rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.2.2.1))
      (not_moreSpecific_of (t := withConsent) ⟨rfl, rfl, rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.2.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The offence of čl. 156a st. 1, which st. 2 grades ('djelo iz stava 1'). -/
def basicPublication : Norm Case Sentence :=
  { publication with
    source := kzSource "čl. 156a st. 1"
    scope := fun s => s.photograph = true ∧ s.personal = true ∧ s.withoutConsent = true ∧ s.harmful = true
    deontic := .permission fun _ c => match c with
      | .fine => True
      | .prison m => 3 ≤ m ∧ m ≤ 24 }

/-- Čl. 189 st. 2, the photograph, if every such publication were one of a personal photograph, without consent and harmful to private life. -/
def childPhotographAlwaysPersonal : Norm Case Sentence :=
  { childPrivacy with
    scope := fun s => s.child = true ∧ s.contraryToRules = true ∧ s.exposes = true ∧ s.toMany = true ∧
      (s.photograph = true ∧ s.personal = true ∧ s.withoutConsent = true ∧ s.harmful = true) }

/-- Not taken: then čl. 189 would be the special offence for children and displace čl. 156a st. 1, and st. 2 with it. -/
theorem settled_if_child_photograph_always_personal : Settled childPhotographAlwaysPersonal basicPublication :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2.2.2.2, { witness with child := false }, ⟨rfl, rfl, rfl, rfl⟩, fun h => Bool.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Were they two offences

Čl. 56 st. 1: 'Ako je učinilac jednom radnjom ili sa više radnji učinio više krivičnih djela za koja mu se istovremeno sudi, sud će prethodno
utvrditi kazne za svako od tih djela …'. -/

/-- A norm bounding only the sentence fixed for its own offence; `own` tells which of the two offences that is. -/
def ifTwo (own : Bool) (n : Norm Case Sentence) : Norm Case (Bool × Sentence) :=
  { source := n.source
    scope := n.scope
    exceptions := n.exceptions
    deontic := match n.deontic with
      | .duty f => .duty fun s c => c.1 = own → f s c.2
      | .permission p => .permission fun s c => c.1 = own ∧ p s c.2 }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide (ifTwo true publication) (ifTwo false childPrivacy) s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3492
