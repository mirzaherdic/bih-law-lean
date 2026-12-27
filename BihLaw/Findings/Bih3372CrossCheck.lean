import BihLaw.Defeasible

/-!
# BIH-3372, second formalization (MH-2500)

Written from the claim and the articles alone. Čl. 44 st. 1 tač. b of the state law on foreigners refuses a travel document for
foreigners to a person with an unpaid fine or an unpaid debt for damage, until it is paid. Protocol 4 to the European Convention
čl. 2 st. 2 leaves everyone free to leave any country; st. 3 admits only restrictions that are necessary in a democratic society
for the aims it lists.

A refused document is a restriction on leaving because the state border may be crossed only "s važećim putnim ispravama" (Zakon o
graničnoj kontroli čl. 9 st. 2). Protocol 4 does not itself promise foreigners a document. The duty to issue is therefore taken only
where the law itself would issue one but for tač. b, and the person has no other.

Whether the refusal is necessary for a given person is left to a court and is a hypothesis of the theorem. A court would weigh that
čl. 44 asks nothing about the person, the amount or the risk of evasion and has no time limit, while čl. 8 st. 6 and 7 of the same
law hold a debtor back only on a reasoned proposal, on a justified suspicion of evasion, and keep the documents for at most 30 days.
The Covenant čl. 12 st. 2 and 3 say the same as Protocol 4; the Protocol is used because čl. II st. 2 of the Constitution gives it
priority by name.
-/

namespace BihLaw.Findings.Bih3372CrossCheck

/-- The travel documents for foreigners (Zakon o strancima čl. 41). -/
inductive Document where
  | statelessPerson
  | putniList
  deriving Repr, DecidableEq

/-- A foreigner asks the Service for Foreigners' Affairs for a travel document. -/
structure Situation where
  document : Document
  /-- "osuđen na kaznu zatvora", not yet served. -/
  prisonUnserved : Bool
  /-- Sentenced to "novčanu kaznu", not yet paid. -/
  fineUnpaid : Bool
  /-- "mjera oduzimanja imovinske koristi", the gain not yet returned. -/
  gainUnreturned : Bool
  /-- "dužan nadoknaditi štetu", not yet compensated. -/
  damageUnpaid : Bool
  /-- "u postupku prisilnog udaljenja iz BiH radi povratka" (čl. 44 st. 4). -/
  inForcedRemoval : Bool
  /-- The person is in BiH and wants to leave it. -/
  wantsToLeave : Bool
  /-- The person has no other valid travel document and cannot get one. -/
  noOtherDocument : Bool
  /-- The conditions for issuing the document are met (čl. 42, 43), and neither tač. a (pending proceedings) nor tač. c (public
  order, security, health) of čl. 44 st. 1 stands against it. -/
  otherwiseIssued : Bool
  deriving Repr, DecidableEq

structure Decision where
  issued : Bool
  deriving Repr, DecidableEq

def lawSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o strancima"
    gazette := "Službeni glasnik BiH 88/15, 34/21, 63/23"
    article := "čl. 44 st. 1 tač. b" }

def lawExceptionSource : Source := { lawSource with article := "čl. 44 st. 4" }

def protocolSource : Source :=
  { jurisdiction := .state, rank := .law
    act := "Protokol broj 4 uz Konvenciju za zaštitu ljudskih prava i osnovnih sloboda, kojim se osiguravaju određena prava i \
slobode koje nisu uključene u Konvenciju i Prvi protokol uz nju"
    gazette := "Službeni glasnik BiH 6/99 (text read: Council of Europe / European Court of Human Rights, Bosnian translation)"
    article := "čl. 2 st. 2, 3" }

/-- Is the refusal, for this person, a restriction čl. 2 st. 3 admits? -/
def necessary : OpenTerm Situation :=
  { term := "nužna u demokratskom društvu u interesu nacionalne sigurnosti ili javne sigurnosti, radi očuvanja javnog poretka, za \
sprječavanje kriminala, za zaštitu morala ili radi zaštite prava i sloboda drugih"
    source := protocolSource
    decidedBy := "the Court of BiH reviewing the refusal, the Constitutional Court of BiH, the European Court of Human Rights"
    why := "necessity is a weighing of the aim (payment of the fine or of the creditor) against the freedom, case by case" }

/-- Čl. 44 st. 4: "Izuzetno od stava (1) tačka b) ovog člana, putni list za strance može se izdati strancu koji je u postupku
prisilnog udaljenja iz BiH radi povratka …" -/
def removal : Exception Situation :=
  { source := lawExceptionSource
    holds := fun s => s.document = .putniList ∧ s.inForcedRemoval = true }

/-- Čl. 44 st. 1 tač. b: "Putna isprava za stranca neće se izdati strancu: … koji je osuđen na kaznu zatvora ili novčanu kaznu ili mu
je izrečena mjera oduzimanja imovinske koristi ili je dužan nadoknaditi štetu, dok kaznu ne izdrži, odnosno dok novčanu kaznu ne
plati, ili dok ne vrati imovinsku korist, odnosno dok ne nadoknadi štetu". In force 25. 11. 2015 (88/15, čl. 146). -/
def noDocument : Norm Situation Decision :=
  { source := lawSource
    enacted := 20151125
    scope := fun s => s.prisonUnserved = true ∨ s.fineUnpaid = true ∨ s.gainUnreturned = true ∨ s.damageUnpaid = true
    exceptions := [removal]
    deontic := .duty fun _ d => d.issued = false }

/-- Protocol 4 čl. 2 st. 3: "Nikakva ograničenja ne mogu se postaviti … osim onih koja su u skladu sa zakonom i koja su nužna u
demokratskom društvu …" (the refusal is laid down by law, so only necessity is asked). -/
def admittedRestriction : Exception Situation :=
  { source := protocolSource
    holds := necessary.Holds }

/-- Protocol 4 čl. 2 st. 2: "Svako je slobodan da napusti bilo koju zemlju, uključujući i vlastitu." In force for BiH 12. 7. 2002
(general knowledge, not read in corpus/; any date before the law's gives the same result). BiH Constitution čl. II st. 2: "Prava i
slobode predviđeni u Evropskoj konvenciji … i u njenim protokolima se direktno primjenjuju u Bosni i Hercegovini. Ovi akti imaju
prioritet nad svim ostalim zakonima." (`outranks`). -/
def freeToLeave : Norm Situation Decision :=
  { source := protocolSource
    enacted := 20020712
    scope := fun s => s.wantsToLeave = true ∧ s.noOtherDocument = true ∧ s.otherwiseIssued = true
    exceptions := [admittedRestriction]
    outranks := fun src => src.rank ≠ .constitution
    deontic := .duty fun _ d => d.issued = true }

/-- A foreigner lawfully in BiH has lost their passport; their state has no mission in BiH and nobody represents it (čl. 43 st. 1
tač. a). They want to return to the state where they live. A fine for a traffic offence is unpaid because they have no money. -/
def witness : Situation :=
  { document := .putniList, prisonUnserved := false, fineUnpaid := true, gainUnreturned := false, damageUnpaid := false
    inForcedRemoval := false, wantsToLeave := true, noOtherDocument := true, otherwiseIssued := true }

/-- The same person without the fine: only Protocol 4 governs. -/
def withoutFine : Situation := { witness with fineUnpaid := false }

theorem clash (d : Decision) : ¬ (d.issued = false ∧ d.issued = true) := by
  intro ⟨h1, h2⟩; rw [h1] at h2; cases h2

theorem law_applies : noDocument.applies witness := by
  refine ⟨Or.inr (Or.inl rfl), ?_⟩
  intro e he
  simp only [noDocument, List.mem_singleton] at he
  subst he
  intro hr; cases hr.2

theorem protocol_applies (h : ¬ necessary.Holds witness) : freeToLeave.applies witness := by
  refine ⟨⟨rfl, rfl, rfl⟩, ?_⟩
  intro e he
  simp only [freeToLeave, List.mem_singleton] at he
  subst he
  exact h

theorem protocol_not_narrower : ¬ MoreSpecific freeToLeave noDocument :=
  not_moreSpecific_of (t := withoutFine) ⟨rfl, rfl, rfl⟩
    (show ¬ (false = true ∨ false = true ∨ false = true ∨ false = true) by decide)

/-- The law is later, Protocol 4 has the Constitution's priority: neither is settled. -/
theorem unsettled : ¬ Settled freeToLeave noDocument ∧ ¬ Settled noDocument freeToLeave :=
  unsettled_of_outranks (show Rank.law ≠ .constitution by decide) (fun h => h) (by decide) protocol_not_narrower
    (fun h => h) (fun h => h)

/-- **BIH-3372.** If refusing the document is not necessary for the person in the witness situation, čl. 44 forbids the Service to
issue it before the fine is paid, and Protocol 4 requires it to let the person leave. -/
theorem conflict (h : ¬ necessary.Holds witness) : GenuineConflict noDocument freeToLeave :=
  ⟨witness, ⟨law_applies, protocol_applies h, clash⟩, unsettled.2, unsettled.1⟩

/-- Protocol 4 is the norm to apply. -/
theorem protocol_first : PrevailsBy .superior freeToLeave noDocument :=
  ⟨Or.inr (Or.inr (show Rank.law ≠ .constitution by decide)), fun h => h⟩

/-- Control: where the refusal is necessary, there is no conflict. -/
theorem no_conflict_if_necessary (s : Situation) (h : necessary.Holds s) : ¬ GenuineConflictAt noDocument freeToLeave s :=
  not_genuine_of_defeated (Or.inr ⟨admittedRestriction, by simp [freeToLeave], h⟩)

/-- Control: nor for a putni list in a forced removal (st. 4). -/
theorem no_conflict_in_removal (s : Situation) (hd : s.document = .putniList) (h : s.inForcedRemoval = true) :
    ¬ GenuineConflictAt noDocument freeToLeave s :=
  not_genuine_of_defeated (Or.inl ⟨removal, by simp [noDocument], hd, h⟩)

end BihLaw.Findings.Bih3372CrossCheck
