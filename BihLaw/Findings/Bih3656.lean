import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3656: a creditor who takes a bribe to harm another creditor in a bankruptcy: six months to five years (čl. 237a st. 1) vs a fine or up to one year (čl. 239 st. 2); the trustee one to eight years (čl. 237a st. 2); the giver up to three years (čl. 237a st. 3) vs a fine or up to one year (čl. 239 st. 3)

Krivični zakon Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24; the consolidated text with 3/24 and 14/24 applied in corpus/). Formalized in MH-2646.

The law: 'Povjerilac ili član odbora povjerilaca koji zahtijeva ili primi mito ili koji prihvati ponudu ili obećanje mita za sebe ili drugoga da bi glasao na određeni način ili propustio glasanje ili
na drugi način postupio radi oštećenja barem jednog povjerioca u stečajnom postupku, kaznit će se kaznom zatvora od šest mjeseci do pet godina.' (čl. 237a st. 1); the trustee one to eight
years (st. 2); who offers, promises or gives the bribe up to three years (st. 3). 'Kaznom iz stava 1 [a fine or prison up to one year] kaznit će se povjerilac, član odbora povjerilaca ili
stečajni upravnik koji za sebe ili drugoga primi imovinsku korist ili obećanje imovinske koristi da bi se donijela ili da se ne bi donijela određena odluka, ili da bi se na drugi način oštetio
barem jedan povjerilac u stečajnom postupku.' (čl. 239 st. 2); who gives or promises it, the same (st. 3).

Modelling choices.
* Do the words on harm to a creditor govern the whole list, or its last limb only? 'Na drugi način oštetio' and 'na drugi način postupio radi oštećenja' may make the vote and the decision
  ways of harming; read word by word they do not. The question is the same in both articles and the text leaves it open, so both norms take the reading as a parameter (`wholeList`), and
  the witness is under both articles on each of the four combinations.
* `conflict_every_reading`: paragraph against paragraph the conditions of čl. 239 st. 2 and čl. 237a st. 1 cross on every reading. Čl. 239 also reaches the trustee, čl. 237a also a demand that
  is refused. `conflict` is the case where both lists are read word by word.
* **What orders them on one reading.** Čl. 237a st. 1 and 2 together reach the creditor, the member and the trustee. If harm is needed throughout in both articles, every case of čl. 239 st. 2
  is a case of the two paragraphs taken together, but not the other way round, and *lex specialis* gives čl. 239 st. 2, the milder rule, priority: `settled_if_paragraphs_joined`. With the lists read word by
  word the conditions cross even then (`conflict_joined`): a creditor paid to bring about a decision by other means than a vote, with harm to nobody, is under čl. 239 only. For the giver
  čl. 237a has one paragraph, so the same reading settles that pair at once: `settled_giver_if_harm_throughout`; word by word it collides: `conflict_giver`.
* 'Mito' and 'imovinska korist' for the act: a bribe of money is both. Čl. 237a may also cover a benefit that is no property; the finding does not need it.
* Čl. 237a, by its number a later insertion, may have been meant to replace čl. 239 st. 2 and 3. The consolidated text of 19/20 prints both and no provision says so:
  `not_genuine_if_replaced`.
* One offence: the same person, the same bribe, the same creditors.
* Mitigation (čl. 50, 51) never lifts a ceiling: the witness sentences are above one.
* Conduct: the punishment determined for the act. A statutory band is a permission for the court to choose within it and a duty to stay within it (čl. 49 st. 1: 'Sud će
  učiniocu krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'), as in BIH-0096. As two duties only, overlapping bands would not collide.
  Prison has the general minimum of 30 days and maximum of 20 years (čl. 43 st. 1), written as 1 and 240 months; terms counted in days are not modelled.
* One offence described twice, or two (čl. 54 st. 1)? The test is in `docs/method/conflicts--fines-and-penalties.md`, "Two penalty bands for one act". Were they two, each band
  would bound its own sentence: `no_collision_if_two`.
* Priority: one act, so posterior does not order the two; neither article names the other.
-/

namespace BihLaw.Findings.Bih3656

/-- Conduct: the punishment determined for the act. -/
inductive Punishment where
  | fine
  | prison (months : Nat)
  deriving DecidableEq, Repr

/-- 'Kaznom zatvora od … do …': prison from `lo` to `hi` months, no fine. -/
def prisonFromTo (lo hi : Nat) : Punishment → Prop
  | .fine => False
  | .prison m => lo ≤ m ∧ m ≤ hi

/-- 'Novčanom kaznom ili kaznom zatvora do …': a fine, or prison from the general minimum to `hi` months. -/
def fineOrPrisonTo (hi : Nat) : Punishment → Prop
  | .fine => True
  | .prison m => 1 ≤ m ∧ m ≤ hi

def kzSource (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Krivični zakon Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24", article }

/-- Who is bribed. -/
inductive Role where
  | creditorOrMember
  | trustee
  deriving DecidableEq, Repr

/-- What passes between the giver and the one bribed. -/
inductive Step where
  /-- The one bribed demands and is refused. -/
  | demanded
  /-- The giver offers, without a promise, and is refused. -/
  | offered
  /-- The giver promises and is refused. -/
  | promised
  /-- A promise is made and accepted. -/
  | promiseAccepted
  /-- The money is given and received. -/
  | received
  deriving DecidableEq, Repr

/-- A bribe of money in a bankruptcy, and what it is for. -/
structure Case where
  role : Role
  step : Step
  /-- For a vote in a certain way, or for staying away from the vote (čl. 237a st. 1). -/
  forVote : Bool
  /-- For a certain decision to be made or not to be made (čl. 239 st. 2). -/
  forDecision : Bool
  /-- The act bought is meant to harm at least one creditor. -/
  aimsAtHarm : Bool
  deriving DecidableEq, Repr

/-- The purpose of čl. 237a st. 1. `wholeList`: the words on harm govern the whole list. -/
def Purpose237a (wholeList : Bool) (s : Case) : Prop :=
  s.aimsAtHarm = true ∨ (wholeList = false ∧ s.forVote = true)

/-- The purpose of čl. 239 st. 2, likewise. -/
def Purpose239 (wholeList : Bool) (s : Case) : Prop :=
  s.aimsAtHarm = true ∨ (wholeList = false ∧ s.forDecision = true)

/-- 'Primi imovinsku korist ili obećanje imovinske koristi' (čl. 239 st. 2). -/
def Received (s : Case) : Prop := s.step = .promiseAccepted ∨ s.step = .received

/-- 'Zahtijeva ili primi … ili prihvati ponudu ili obećanje' (čl. 237a st. 1). -/
def DemandedOrReceived (s : Case) : Prop := s.step = .demanded ∨ Received s

/-- Čl. 237a st. 1, quoted above. The court may impose six months to five years. -/
def bribe237a (w : Bool) : Norm Case Punishment :=
  { source := kzSource "čl. 237a st. 1"
    scope := fun s => s.role = .creditorOrMember ∧ DemandedOrReceived s ∧ Purpose237a w s
    deontic := .permission fun _ p => prisonFromTo 6 60 p }

/-- Čl. 239 st. 2 with st. 1, quoted above. The court must stay within a fine or up to one year. -/
def abuse239 (w : Bool) : Norm Case Punishment :=
  { source := kzSource "čl. 239 st. 2"
    scope := fun s => Received s ∧ Purpose239 w s
    deontic := .duty fun _ p => fineOrPrisonTo 12 p }

/-- Witness: a creditor takes money from another for a vote that brings about a decision meant to harm a third creditor. -/
def witness : Case :=
  { role := .creditorOrMember, step := .received, forVote := true, forDecision := true, aimsAtHarm := true }

/-- The creditor demands the money and is refused: čl. 237a only. -/
def refusedDemand : Case := { witness with step := .demanded }

/-- The trustee takes it: not čl. 237a st. 1. -/
def trustee : Case := { witness with role := .trustee }

/-- A creditor is paid to bring about a decision by other means than a vote, with harm to nobody. -/
def harmlessDecision : Case := { witness with forVote := false, aimsAtHarm := false }

theorem demanded_not_received : ¬ Received refusedDemand :=
  fun h => h.elim (fun h => Step.noConfusion h) (fun h => Step.noConfusion h)

/-- On every reading of the two lists the creditor's bribe is under both paragraphs, and neither is the narrower one. Four years are allowed by čl. 237a st. 1 and above the ceiling of
čl. 239 st. 2. -/
theorem conflict_every_reading (w v : Bool) : GenuineConflict (bribe237a w) (abuse239 v) :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, .inr (.inr rfl), .inl rfl⟩, Norm.applies_of_no_exceptions rfl ⟨.inr rfl, .inl rfl⟩,
      .prison 48, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := refusedDemand) ⟨rfl, .inl rfl, .inl rfl⟩ (fun h => demanded_not_received h.1))
      (not_moreSpecific_of (t := trustee) ⟨.inr rfl, .inl rfl⟩ (fun h => Role.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The witness in words: in a bankruptcy a creditor takes money for voting for a decision that harms another creditor. It is a bribe under čl. 237a st. 1 (six months to five years) and a
property benefit under čl. 239 st. 2 (a fine or up to one year). Four years are allowed by the first and forbidden by the second. Both lists are read word by word here; the other readings
are in `conflict_every_reading`. -/
theorem conflict : GenuineConflict (bribe237a false) (abuse239 false) := conflict_every_reading false false

/-! ## The bankruptcy trustee (čl. 237a st. 2) -/

/-- Čl. 237a st. 2: 'Ako djelo iz stava 1 učini stečajni upravnik, … od jedne do osam godina.' -/
def trustee237a (w : Bool) : Norm Case Punishment :=
  { source := kzSource "čl. 237a st. 2"
    scope := fun s => s.role = .trustee ∧ DemandedOrReceived s ∧ Purpose237a w s
    deontic := .permission fun _ p => prisonFromTo 12 96 p }

/-- The trustee who takes the same money: four years again. -/
theorem conflict_trustee (w v : Bool) : GenuineConflict (trustee237a w) (abuse239 v) :=
  ⟨trustee,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, .inr (.inr rfl), .inl rfl⟩, Norm.applies_of_no_exceptions rfl ⟨.inr rfl, .inl rfl⟩,
      .prison 48, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { refusedDemand with role := .trustee }) ⟨rfl, .inl rfl, .inl rfl⟩
        (fun h => h.1.elim (fun h => Step.noConfusion h) (fun h => Step.noConfusion h)))
      (not_moreSpecific_of (t := witness) ⟨.inr rfl, .inl rfl⟩ (fun h => Role.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Čl. 237a st. 1 and 2 taken together -/

/-- Čl. 237a st. 1 and 2 as one rule for everyone it names, with the band of each. -/
def joined237a (w : Bool) : Norm Case Punishment :=
  { source := kzSource "čl. 237a st. 1, 2"
    scope := fun s => DemandedOrReceived s ∧ Purpose237a w s
    deontic := .permission fun s p => if s.role = .trustee then prisonFromTo 12 96 p else prisonFromTo 6 60 p }

/-- If harm to a creditor is needed throughout in both articles, čl. 239 st. 2 is strictly narrower than čl. 237a st. 1 and 2 together and prevails. -/
theorem settled_if_paragraphs_joined : Settled (abuse239 true) (joined237a true) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨.inr h.1, h.2.elim .inl (fun h => Bool.noConfusion h.1)⟩,
      refusedDemand, ⟨.inl rfl, .inl rfl⟩, fun h => demanded_not_received h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- With the lists read word by word the conditions cross also against the two paragraphs together. -/
theorem conflict_joined : GenuineConflict (joined237a false) (abuse239 false) :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨.inr (.inr rfl), .inl rfl⟩, Norm.applies_of_no_exceptions rfl ⟨.inr rfl, .inl rfl⟩,
      .prison 48, by simp [witness, prisonFromTo], fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := refusedDemand) ⟨.inl rfl, .inl rfl⟩ (fun h => demanded_not_received h.1))
      (not_moreSpecific_of (t := harmlessDecision) ⟨.inr rfl, .inr ⟨rfl, rfl⟩⟩
        (fun h => h.2.elim (fun h => Bool.noConfusion h) (fun h => Bool.noConfusion h.2)))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The giver (čl. 237a st. 3, čl. 239 st. 3) -/

/-- 'Da ili obeća imovinsku korist' (čl. 239 st. 3), whether or not the promise is accepted. -/
def GivenOrPromised (s : Case) : Prop := s.step = .promised ∨ Received s

/-- 'Ponudi, obeća ili da' (čl. 237a st. 3). -/
def OfferedOrMore (s : Case) : Prop := s.step = .offered ∨ GivenOrPromised s

/-- Čl. 237a st. 3: 'Ko … ponudi, obeća ili da mito radi učinjenja krivičnog djela iz stava 1 ili 2 …, … do tri godine.' -/
def giver237a (w : Bool) : Norm Case Punishment :=
  { source := kzSource "čl. 237a st. 3"
    scope := fun s => OfferedOrMore s ∧ Purpose237a w s
    deontic := .permission fun _ p => prisonFromTo 1 36 p }

/-- Čl. 239 st. 3 with st. 1: a fine or up to one year. The mere offer ('ponudi') is only in čl. 237a. -/
def giver239 (w : Bool) : Norm Case Punishment :=
  { source := kzSource "čl. 239 st. 3"
    scope := fun s => GivenOrPromised s ∧ Purpose239 w s
    deontic := .duty fun _ p => fineOrPrisonTo 12 p }

/-- The creditor only offers the money and is refused. -/
def refusedOffer : Case := { witness with step := .offered }

theorem offered_not_given : ¬ GivenOrPromised refusedOffer :=
  fun h => h.elim (fun h => Step.noConfusion h) (fun h => h.elim (fun h => Step.noConfusion h) (fun h => Step.noConfusion h))

/-- The giver, both lists read word by word: two years are allowed by čl. 237a st. 3 and above the ceiling of čl. 239 st. 3. -/
theorem conflict_giver : GenuineConflict (giver237a false) (giver239 false) :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨.inr (.inr (.inr rfl)), .inl rfl⟩, Norm.applies_of_no_exceptions rfl ⟨.inr (.inr rfl), .inl rfl⟩,
      .prison 24, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := refusedOffer) ⟨.inl rfl, .inl rfl⟩ (fun h => offered_not_given h.1))
      (not_moreSpecific_of (t := harmlessDecision) ⟨.inr (.inr rfl), .inr ⟨rfl, rfl⟩⟩
        (fun h => h.2.elim (fun h => Bool.noConfusion h) (fun h => Bool.noConfusion h.2)))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- With harm needed throughout in both articles, čl. 239 st. 3 is the narrower rule for the giver and prevails. -/
theorem settled_giver_if_harm_throughout : Settled (giver239 true) (giver237a true) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨.inr h.1, h.2.elim .inl (fun h => Bool.noConfusion h.1)⟩,
      refusedOffer, ⟨.inl rfl, .inl rfl⟩, fun h => offered_not_given h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Were čl. 239 st. 2 replaced -/

/-- Čl. 237a as the rule that replaced čl. 239 st. 2 for the cases it covers. -/
def replaced : Exception Case := { source := kzSource "čl. 237a", holds := (joined237a false).scope }

/-- Not taken: then nothing would collide. -/
theorem not_genuine_if_replaced : ¬ GenuineConflict (bribe237a false) { abuse239 false with exceptions := [replaced] } :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (.inr ⟨replaced, List.mem_cons_self .., h.1.1.1.2⟩) h

/-! ## Were they two offences

Čl. 54 st. 1: 'Ako je izvršilac jednom radnjom ili s više radnji izvršio više krivičnih djela za koja mu se istovremeno sudi, sud će prvo utvrditi kazne za svako od tih
krivičnih djela …'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for `(bribe237a false)`. -/
structure Fixing where
  first : Bool
  punishment : Punishment

/-- `(bribe237a false)`, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := (bribe237a false).source
    scope := (bribe237a false).scope
    exceptions := (bribe237a false).exceptions
    deontic := .permission fun _ f => f.first = true ∧ prisonFromTo 6 60 f.punishment }

/-- `(abuse239 false)`, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := (abuse239 false).source
    scope := (abuse239 false).scope
    exceptions := (abuse239 false).exceptions
    deontic := .duty fun _ f => f.first = false → fineOrPrisonTo 12 f.punishment }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3656
