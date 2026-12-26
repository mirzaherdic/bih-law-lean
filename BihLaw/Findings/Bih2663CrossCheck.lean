import BihLaw.Defeasible

/-!
# BIH-2663: second, independent formalization (MH-2306)

A member of the police board of Unsko-sanski kanton convicted, or the director of the police fined: dismissal is obligatory
(čl. 125b st. 4 tač. a with čl. 125 st. 4 tač. f; čl. 62 tač. e) against no legal consequence of a conviction after a fine
or a suspended sentence (Krivični zakon FBiH čl. 117 st. 2).

Written from the claim and the articles in `corpus/` only, before the first module was opened.
-/

namespace BihLaw.Findings.Bih2663CrossCheck

/-- What the final judgment pronounced (Krivični zakon FBiH čl. 41 st. 1: the punishments are "kazna zatvora",
"kazna dugotrajnog zatvora" and "novčana kazna"; čl. 59: the "mjere upozorenja" are "sudska opomena" and "uvjetna
osuda"; čl. 52: release from punishment). A fine beside a prison sentence (čl. 41 st. 2, "sporedna kazna") is its
own case, so that no result rests on it. -/
inductive Sanction where
  | prison
  | longTermPrison
  | prisonWithFine
  | fine
  | suspendedSentence
  | courtAdmonition
  | releasedFromPunishment
  deriving DecidableEq, Repr

/-- The office held: member of the "policijski odbor" (čl. 125) or "direktor Uprave policije" (čl. 59 to 62). -/
inductive Office where
  | boardMember
  | director
  deriving DecidableEq, Repr

/-- A convicted person and the office he or she holds. -/
structure Situation where
  office : Office
  /-- The mandate runs (čl. 62: "prije isteka mandata"; the board's is four years, čl. 125 st. 5). -/
  mandateRunning : Bool
  /-- The minister has made the proposal on which the Government decides (čl. 125b st. 4, "na prijedlog ministra"). -/
  ministerProposed : Bool
  /-- The judgment is final ("pravomoćna", "pravosnažnost"). -/
  finalJudgment : Bool
  /-- The offence is one "propisan[o] zakonima u Federaciji" (Krivični zakon FBiH čl. 14 st. 1). -/
  offenceUnderFederationLaw : Bool
  sanction : Sanction
  /-- Another ground for dismissal exists: for the director čl. 62 tač. a to d; for a board member another condition of
  čl. 125 lost, work against the law or a conflict of interest (čl. 125b st. 4 tač. a to c). -/
  otherGround : Bool
  deriving DecidableEq, Repr

/-- What is done about the office after the judgment: it ends, or it goes on. -/
structure Conduct where
  ends : Bool
  deriving DecidableEq, Repr

/-- čl. 125b st. 4 tač. a: "Vlada Kantona će na prijedlog ministra razriješiti policijski odbor ili člana policijskog odbora
ako: a) prestane ispunjavati neki od uvjeta iz člana 125. ovog Zakona", with čl. 125 st. 4 tač. f: "Član policijskog odbora
može biti svaka osoba koja: … f) nije osuđivano za krivično djelo".

"Osuđivano" names the conviction, not a punishment, so any sanction pronounced for the offence meets it: the scope has no
condition on `sanction`. The member met the condition when appointed and lost it with the final judgment ("prestane
ispunjavati"). -/
def dismissBoardMember : Norm Situation Conduct where
  source :=
    { jurisdiction := .canton "Unsko-sanski"
      rank := .law
      act := "Zakon o policijskim službenicima Unsko-sanskog kantona"
      gazette := "Službeni glasnik Unsko-sanskog kantona 27/24 – prečišćeni tekst"
      article := "čl. 125b st. 4 tač. a; čl. 125 st. 4 tač. f" }
  scope := fun s =>
    s.office = .boardMember ∧ s.mandateRunning = true ∧ s.ministerProposed = true ∧ s.finalJudgment = true
  deontic := .duty fun _ c => c.ends = true

/-- Zakon o policijskim službenicima Unsko-sanskog kantona, čl. 62 tač. e: "Nadležni organ koji imenuje direktora Uprave policije razriješit će ga sa dužnosti prije isteka mandata: …
e) ukoliko je njemu izrečena pravomoćna kazna za krivično djelo."

"Kazna" is read with Krivični zakon FBiH čl. 41 st. 1: prison, long-term prison and the fine. A suspended sentence only
"utvrđuje" a punishment and is a "mjera upozorenja" (čl. 59, 62 st. 1), so it is left out of this norm. The points a) to
e) are alternatives ("ili"): one suffices, and none leaves the appointing body a choice ("razriješit će ga"). -/
def dismissDirector : Norm Situation Conduct where
  source :=
    { jurisdiction := .canton "Unsko-sanski"
      rank := .law
      act := "Zakon o policijskim službenicima Unsko-sanskog kantona"
      gazette := "Službeni glasnik Unsko-sanskog kantona 27/24 – prečišćeni tekst"
      article := "čl. 62 tač. e" }
  scope := fun s =>
    s.office = .director ∧ s.mandateRunning = true ∧ s.finalJudgment = true ∧
      (s.sanction = .prison ∨ s.sanction = .longTermPrison ∨ s.sanction = .prisonWithFine ∨ s.sanction = .fine)
  deontic := .duty fun _ c => c.ends = true

/-- Krivični zakon FBiH čl. 117 st. 2: "Pravne posljedice osude ne mogu nastupiti kad je za krivično djelo učinitelju
izrečena novčana kazna, sudska opomena ili uvjetna osuda ili kad je učinitelj oslobođen kazne."

* Which convictions: čl. 14 st. 1, "Odredbe Općeg dijela ovog zakona primjenjuju se prema učiniteljima svih krivičnih
  djela propisanih zakonima u Federaciji" (`offenceUnderFederationLaw`).
* When: čl. 119 st. 1, "danom pravosnažnosti presude" (`finalJudgment`).
* What may not follow: "prestanak vršenja određenih poslova ili funkcija u organima vlasti, trgovačkim društvima ili u drugim
  pravnim osobama" (čl. 118 st. 1 tač. a). čl. 117 st. 3 lets only a law attach it, and nothing in čl. 117 to 119 leaves room for
  a cantonal law to attach it to one of these sanctions.
* The clause forbids the end of the office **as a consequence of the conviction**; an end for which another ground
  exists (`otherGround`) stays lawful, so it is met either by no end or by an end on that other ground.
* Reading: a law that obliges a body to end the office because of the conviction alone attaches the consequence to
  the conviction, although a decision carries it out (čl. 117 st. 3: "nastupaju po sili zakona kojim su propisane"). -/
def noLegalConsequence : Norm Situation Conduct where
  source :=
    { jurisdiction := .fbih
      rank := .law
      act := "Krivični zakon Federacije Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
      article := "čl. 117 st. 2; čl. 118 st. 1 tač. a" }
  scope := fun s =>
    s.finalJudgment = true ∧ s.offenceUnderFederationLaw = true ∧
      (s.sanction = .fine ∨ s.sanction = .courtAdmonition ∨ s.sanction = .suspendedSentence ∨
        s.sanction = .releasedFromPunishment)
  deontic := .duty fun s c => c.ends = true → s.otherGround = true

/-- A board member given a suspended sentence by a final judgment, whose dismissal the minister has proposed; no other ground. -/
def suspendedMember : Situation where
  office := .boardMember
  mandateRunning := true
  ministerProposed := true
  finalJudgment := true
  offenceUnderFederationLaw := true
  sanction := .suspendedSentence
  otherGround := false

/-- A director fined by a final judgment in the middle of the mandate; no other ground. -/
def finedDirector : Situation where
  office := .director
  mandateRunning := true
  ministerProposed := false
  finalJudgment := true
  offenceUnderFederationLaw := true
  sanction := .fine
  otherGround := false

/-- The convicted board member: čl. 125b st. 4 requires the dismissal because the condition "nije osuđivano" is lost, and
čl. 117 st. 2 forbids that consequence after a suspended sentence. -/
theorem conflict : GenuineConflict dismissBoardMember noLegalConsequence := by
  refine ⟨suspendedMember, ⟨?_, ?_, ?_⟩, ?_⟩
  · exact Norm.applies_of_no_exceptions rfl (by simp [dismissBoardMember, suspendedMember])
  · exact Norm.applies_of_no_exceptions rfl (by simp [noLegalConsequence, suspendedMember])
  · intro c h
    have := h.2 h.1
    simp [suspendedMember] at this
  · exact unsettled_of_order_ne (by simp [dismissBoardMember, noLegalConsequence]) (fun h => h) (fun h => h)

/-- The fined director: čl. 62 tač. e requires the dismissal, and čl. 117 st. 2 forbids it after a fine. -/
theorem conflict_director : GenuineConflict dismissDirector noLegalConsequence := by
  refine ⟨finedDirector, ⟨?_, ?_, ?_⟩, ?_⟩
  · exact Norm.applies_of_no_exceptions rfl (by simp [dismissDirector, finedDirector])
  · exact Norm.applies_of_no_exceptions rfl (by simp [noLegalConsequence, finedDirector])
  · intro c h
    have := h.2 h.1
    simp [finedDirector] at this
  · exact unsettled_of_order_ne (by simp [dismissDirector, noLegalConsequence]) (fun h => h) (fun h => h)

end BihLaw.Findings.Bih2663CrossCheck
