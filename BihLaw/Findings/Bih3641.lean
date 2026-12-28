import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3641: an official who uses personal data from a computer database without authority: three months to three years (Brčko Krivični zakon čl. 183 st. 4) vs a fine or up to six months (čl. 190)

The Krivični zakon Brčko distrikta (19/20, consolidated text, with 3/24 and 14/24 applied in corpus/). Formalized in MH-2645.

Modelling choices.
* Čl. 183 st. 4 refers to the act of st. 2: breaking into a computer database of personal data, using the data or making them available,
  without authority. It asks for an official in service. Without that st. 2 applies alone, with the ceiling of čl. 190.
* An aim of gain or harm moves the act to čl. 183 st. 3 (for an official six months to five years, st. 4). It is written as an exception of the
  range for st. 2; the witness acts out of curiosity.
* Čl. 190 asks that the official or responsible person acts without the person's consent and against the conditions of a law, or against the
  purpose for which a law allowed the collection. Unlike čl. 193 of the FBiH code it asks for no gross breach, so no open term is needed.
* The conditions cross. 'Neovlašteno' (čl. 183) is wider than a breach of a law on data: it also covers a use with the person's consent, or
  one the law allows, that the office forbade this official (`againstOrders`). Čl. 190 covers data on paper, a responsible person and an
  official out of service.
* The weak point. If 'neovlašteno' meant only 'without consent and against the law' and only the use of data is compared, čl. 183 st. 4 would
  be the narrower rule and prevail (`settled_if_use_alone_and_unauthorised_is_unlawful`). Compared on the use alone but with 'neovlašteno' as
  written, the conditions still cross (`conflict_use_alone`).
* One offence described twice: the same use of the same data, and one harm, the person's say over their data; both articles stand in one
  chapter. The reading of two offences is `no_collision_if_two`.
* A range is read as a permission to impose any sentence within it and a duty to stay within it (čl. 49 st. 1: 'Sud će učiniocu krivičnog
  djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'). As two duties only, overlapping ranges would not
  collide. 'Do …' starts at 30 days (čl. 43 st. 1), written as one month.
* Mitigation (čl. 50, 51) lowers a floor and never lifts a ceiling: the witness sentence of `conflict` is above a ceiling.
* Priority: one act, so *posterior* does not order the two; neither provision names the other or gives way to it.
-/

namespace BihLaw.Findings.Bih3641

def kzSource (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Krivični zakon Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24", article }

/-- Conduct: the punishment the court fixes for the one act; prison in months (čl. 43 st. 2). -/
inductive Punishment where
  | fine
  | prison (months : Nat)
  deriving DecidableEq, Repr

/-- What is done with another's personal data. -/
inductive Act where
  /-- 'prodre u kompjutersku bazu' and no more (čl. 183 st. 2) -/
  | breaksIn
  /-- 'koristi' (both articles) -/
  | uses
  /-- 'učini dostupnim drugom licu' (čl. 183 st. 2); a form of processing (čl. 190) -/
  | makesAvailable
  /-- 'prikuplja, obrađuje' (čl. 190) -/
  | collectsOrProcesses
  deriving DecidableEq, Repr

/-- One intended act with the personal data of an individual, in Brčko District. -/
structure Case where
  act : Act
  /-- The data are in a computer database (čl. 183 st. 2). -/
  computerDatabase : Bool
  /-- 'Neovlašteno' (čl. 183 st. 2). -/
  unauthorised : Bool
  /-- An official (čl. 2 st. 3). -/
  official : Bool
  /-- A responsible person who is no official (čl. 2 st. 5). -/
  responsible : Bool
  /-- 'U obavljanju službe' (čl. 183 st. 4). -/
  inService : Bool
  /-- The individual consents (čl. 190). -/
  consent : Bool
  /-- 'Protivno zakonskim uslovima' (čl. 190). -/
  againstLaw : Bool
  /-- The use is contrary to the purpose for which a law allowed the collection (čl. 190, second alternative). -/
  againstPurpose : Bool
  /-- An aim of gain for oneself or another, or of harm to another (čl. 183 st. 3). -/
  aim : Bool

/-- The acts of čl. 183 st. 2. -/
def databaseAct (s : Case) : Prop := s.act = .breaksIn ∨ s.act = .uses ∨ s.act = .makesAvailable

/-- The acts of čl. 190. -/
def handles (s : Case) : Prop := s.act ≠ .breaksIn

/-- Čl. 183 st. 4 with st. 2: "Ko neovlašteno prodre u kompjutersku bazu ličnih podataka ili te podatke neovlašteno koristi ili ih učini
dostupnim drugom licu …" and "Službeno lice koje učini krivično djelo iz stavova 1, 2 i 3 ovog člana u obavljanju službe, kaznit će se za
djelo iz stavova 1 i 2 ovog člana zatvorom od tri mjeseca do tri godine, a za djelo iz stava 3 ovog člana zatvorom od šest mjeseci do pet
godina." Conditions encoded: an act of st. 2; a computer database; no authority; an official in service. Exception: the aim of st. 3. The
court may impose any sentence of the range. -/
def databaseInService : Norm Case Punishment :=
  { source := kzSource "čl. 183 st. 2, st. 4"
    scope := fun s => databaseAct s ∧ s.computerDatabase = true ∧ s.unauthorised = true ∧ s.official = true ∧ s.inService = true
    exceptions := [{ source := kzSource "čl. 183 st. 3, st. 4", holds := fun s => s.aim = true }]
    deontic := .permission fun _ c => match c with
      | .fine => False
      | .prison m => 3 ≤ m ∧ m ≤ 36 }

/-- Čl. 190: "Službeno ili odgovorno lice u Brčko distriktu koje bez pristanka pojedinca protivno zakonskim uslovima prikuplja, obrađuje ili
koristi njegove lične podatke ili te podatke koristi suprotno zakonu dozvoljenoj svrsi njihova prikupljanja, kaznit će se novčanom kaznom ili
kaznom zatvora do šest mjeseci." Conditions encoded: an official or responsible person; collecting, processing or using without consent and
against the conditions of a law, or using against the lawful purpose. The court must stay within the range. -/
def unlawfulUse : Norm Case Punishment :=
  { source := kzSource "čl. 190"
    scope := fun s => (s.official = true ∨ s.responsible = true) ∧
      ((handles s ∧ s.consent = false ∧ s.againstLaw = true) ∨ (s.act = .uses ∧ s.againstPurpose = true))
    deontic := .duty fun _ c => match c with
      | .fine => True
      | .prison m => 1 ≤ m ∧ m ≤ 6 }

/-- Čl. 183 st. 4 as a duty. -/
def mustDatabase : Norm Case Punishment :=
  { databaseInService with deontic := .duty fun _ c => match c with
      | .fine => False
      | .prison m => 3 ≤ m ∧ m ≤ 36 }

/-- Čl. 190 as a permission. -/
def mayUnlawful : Norm Case Punishment :=
  { unlawfulUse with deontic := .permission fun _ c => match c with
      | .fine => True
      | .prison m => 1 ≤ m ∧ m ≤ 6 }

/-- Witness: on duty, an official looks up a neighbour in the office's database and uses the data out of curiosity, without the neighbour's
consent and against the law. -/
def witness : Case :=
  { act := .uses, computerDatabase := true, unauthorised := true, official := true, responsible := false, inService := true
    consent := false, againstLaw := true, againstPurpose := true, aim := false }

/-- The neighbour agrees and the law allows the use, but the office gave this official no access: čl. 183 st. 4 only. -/
def againstOrders : Case := { witness with consent := true, againstLaw := false, againstPurpose := false }

/-- The data are in a paper card file: čl. 190 only. -/
def cardFile : Case := { witness with computerDatabase := false }

/-- The norm applies at the witness: its conditions hold and the aim of st. 3 is absent. -/
theorem database_applies : databaseInService.applies witness :=
  ⟨by simp [databaseInService, unlawfulUse, mustDatabase, mayUnlawful, handles, databaseAct, witness, againstOrders, cardFile], by
    intro e he
    have h : e = _ := List.mem_singleton.1 he
    subst h
    intro h
    exact Bool.noConfusion h⟩

/-- The witness in words: on duty, an official looks up a neighbour in the office's database and uses the data without consent and against the
law, with no aim of gain or harm. Čl. 183 st. 4 lets the court impose two years; čl. 190 forbids more than six months for the same use. -/
theorem conflict : GenuineConflict databaseInService unlawfulUse :=
  ⟨witness,
    ⟨database_applies, Norm.applies_of_no_exceptions rfl (by simp [databaseInService, unlawfulUse, mustDatabase, mayUnlawful, handles, databaseAct, witness, againstOrders, cardFile]), .prison 24, by simp [databaseInService, unlawfulUse, mustDatabase, mayUnlawful, handles, databaseAct, witness, againstOrders, cardFile], by simp [databaseInService, unlawfulUse, mustDatabase, mayUnlawful, handles, databaseAct, witness, againstOrders, cardFile]⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := againstOrders) (by simp [databaseInService, unlawfulUse, mustDatabase, mayUnlawful, handles, databaseAct, witness, againstOrders, cardFile]) (by simp [databaseInService, unlawfulUse, mustDatabase, mayUnlawful, handles, databaseAct, witness, againstOrders, cardFile]))
      (not_moreSpecific_of (t := cardFile) (by simp [databaseInService, unlawfulUse, mustDatabase, mayUnlawful, handles, databaseAct, witness, againstOrders, cardFile]) (by simp [databaseInService, unlawfulUse, mustDatabase, mayUnlawful, handles, databaseAct, witness, againstOrders, cardFile]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The other direction: čl. 190 allows a fine, čl. 183 st. 4 only prison. Supposes no mitigating circumstances. -/
theorem conflict_reverse : GenuineConflict mayUnlawful mustDatabase :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl (by simp [databaseInService, unlawfulUse, mustDatabase, mayUnlawful, handles, databaseAct, witness, againstOrders, cardFile]), database_applies, .fine, by simp [databaseInService, unlawfulUse, mustDatabase, mayUnlawful, handles, databaseAct, witness, againstOrders, cardFile], by simp [databaseInService, unlawfulUse, mustDatabase, mayUnlawful, handles, databaseAct, witness, againstOrders, cardFile]⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := cardFile) (by simp [databaseInService, unlawfulUse, mustDatabase, mayUnlawful, handles, databaseAct, witness, againstOrders, cardFile]) (by simp [databaseInService, unlawfulUse, mustDatabase, mayUnlawful, handles, databaseAct, witness, againstOrders, cardFile]))
      (not_moreSpecific_of (t := againstOrders) (by simp [databaseInService, unlawfulUse, mustDatabase, mayUnlawful, handles, databaseAct, witness, againstOrders, cardFile]) (by simp [databaseInService, unlawfulUse, mustDatabase, mayUnlawful, handles, databaseAct, witness, againstOrders, cardFile]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The use of data compared alone -/

/-- Čl. 183 st. 4, only the use of the data; `extra` is a further condition put into 'neovlašteno'. -/
def databaseUse (extra : Case → Prop) : Norm Case Punishment :=
  { databaseInService with
    scope := fun s => s.act = .uses ∧ s.computerDatabase = true ∧ s.unauthorised = true ∧ s.official = true ∧ s.inService = true ∧ extra s }

/-- Čl. 190, only the use without consent and against the conditions of a law. -/
def unlawfulUseAlone : Norm Case Punishment :=
  { unlawfulUse with
    scope := fun s => (s.official = true ∨ s.responsible = true) ∧ s.act = .uses ∧ s.consent = false ∧ s.againstLaw = true }

/-- With 'neovlašteno' as written the conditions cross on the use alone. -/
theorem conflict_use_alone : GenuineConflict (databaseUse fun _ => True) unlawfulUseAlone :=
  ⟨witness,
    ⟨⟨by simp [databaseUse, witness], database_applies.2⟩,
      Norm.applies_of_no_exceptions rfl (by simp [unlawfulUseAlone, witness]),
      .prison 24, by simp [databaseInService], by simp [unlawfulUse]⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := againstOrders) (by simp [databaseUse, againstOrders, witness]) (by simp [unlawfulUseAlone, againstOrders, witness]))
      (not_moreSpecific_of (t := cardFile) (by simp [unlawfulUseAlone, cardFile, witness]) (by simp [databaseUse, cardFile, witness]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Not taken: were 'neovlašteno' only 'without consent and against the law', čl. 183 st. 4 would be the narrower rule on the use of data and
prevail. -/
theorem settled_if_use_alone_and_unauthorised_is_unlawful :
    Settled (databaseUse fun s => s.consent = false ∧ s.againstLaw = true) unlawfulUseAlone :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨Or.inl h.2.2.2.1, h.1, h.2.2.2.2.2⟩, cardFile, by simp [unlawfulUseAlone, cardFile, witness],
      by simp [databaseUse, cardFile, witness]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Were they two offences

Čl. 54 st. 1: 'Ako je izvršilac jednom radnjom ili s više radnji izvršio više krivičnih djela za koja mu se istovremeno sudi, sud će prvo
utvrditi kazne za svako od tih krivičnih djela …'. -/

/-- The norm `n`, bounding only the sentence for its own offence (`mine`: `true` for the first of the two). -/
def ifTwo (mine : Bool) (n : Norm Case Punishment) : Norm Case (Bool × Punishment) :=
  { source := n.source
    scope := n.scope
    exceptions := n.exceptions
    deontic := match n.deontic with
      | .permission p => .permission fun s f => f.1 = mine ∧ p s f.2
      | .duty d => .duty fun s f => f.1 = mine → d s f.2 }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide (ifTwo true databaseInService) (ifTwo false unlawfulUse) s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3641
