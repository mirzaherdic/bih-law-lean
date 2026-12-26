import BihLaw.Defeasible

/-!
# BIH-2666: second, independent formalization (MH-2306)

A school employee in Zapadnohercegovački kanton convicted of a listed offence: the education inspector orders the employment
ended (Zakon o prosvjetnoj inspekciji čl. 16 st. 1 tač. f, Zakon o odgoju i obrazovanju u osnovnoj školi čl. 74 st. 2 tač. g)
against no legal consequence of a conviction after a fine or a suspended sentence (Krivični zakon FBiH čl. 117 st. 2).

Written from the claim and the articles in `corpus/` only, before the first module was opened.
-/

namespace BihLaw.Findings.Bih2666CrossCheck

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

/-- The groups of offences the school law names. -/
inductive Offence where
  /-- čl. 74 st. 2 tač. g: "protiv ustavima utvrđenog ustroja Županije, Federacije Bosne i Hercegovine i BiH". -/
  | constitutionalOrder
  /-- čl. 74 st. 2 tač. g: "zapuštanja i zlostavljanja djeteta ili maloljetne osobe". -/
  | childNeglectOrAbuse
  /-- čl. 74 st. 2 tač. g: "neko drugo kazneno djelo protiv tjelesne zlouporabe djeteta ili maloljetne osobe". -/
  | bodilyAbuseOfChild
  /-- čl. 77 st. 9: "protiv života i tijela", "protiv spolne slobode i ćudoređa", "protiv zdravlja ljudi i imovine". -/
  | lifeBodySexualHealthProperty
  | other
  deriving DecidableEq, Repr

/-- An employee of a primary school under the inspector's supervision. -/
structure Situation where
  /-- The school is a supervised primary school (Zakon o prosvjetnoj inspekciji čl. 4 st. 1). -/
  supervisedPrimarySchool : Bool
  /-- "Zaposlenici osnovnih škola su osobe koje u školi imaju zasnovan radni odnos" (čl. 74 st. 1): not teachers only. -/
  employed : Bool
  /-- The judgment was final before the person was employed (the employment was made against čl. 74 st. 2). -/
  convictedBeforeEmployment : Bool
  /-- The inspector has established the fact ("ako utvrdi"). -/
  inspectorEstablished : Bool
  offence : Offence
  /-- The judgment is final ("pravomoćna", "pravosnažnost"). -/
  finalJudgment : Bool
  /-- The offence is one "propisan[o] zakonima u Federaciji" (Krivični zakon FBiH čl. 14 st. 1). -/
  offenceUnderFederationLaw : Bool
  sanction : Sanction
  /-- Another ground of čl. 16 st. 1, or of labour law, for ending the employment exists that does not rest on the
  conviction. -/
  otherGround : Bool
  deriving DecidableEq, Repr

/-- The offence is prescribed "kao zapreka za zasnivanje radnog odnosa": čl. 74 st. 2 tač. g, "da nije pravomoćno osuđena
za …". -/
def EntryBar (o : Offence) : Prop :=
  o = .constitutionalOrder ∨ o = .childNeglectOrAbuse ∨ o = .bodilyAbuseOfChild

/-- The offence is prescribed as a "zapreka za dalje obavljanje poslova" of a person already employed: čl. 77 st. 9, "Školski
odbor je dužan donijeti odluku o prestanku radnog odnosa zaposleniku škole ako bude pravomoćno proglašen krivim za …". -/
def ContinuationBar (o : Offence) : Prop := o = .lifeBodySexualHealthProperty

/-- What is done about the employment after the judgment: it ends, or it goes on. -/
structure Conduct where
  ends : Bool
  deriving DecidableEq, Repr

/-- Zakon o prosvjetnoj inspekciji čl. 16 st. 1 tač. f: "Inspektor će nadziranoj ustanovi zabraniti zasnivanje radnog odnosa ili
narediti raskid radnog odnosa: … f) ako utvrdi da u njoj radi zaposlenik koji je pravomoćno osuđen za kazneno djelo propisano
posebnim zakonom kojim je uređena djelatnost nadzirane ustanove, kao zapreka za zasnivanje radnog odnosa ili zapreka za dalje
obavljanje poslova, ako je već u radnom odnosu."

As written: the offence must be prescribed as one bar **or** the other, whenever the conviction came. Neither law names a
sanction. -/
def orderTermination : Norm Situation Conduct where
  source :=
    { jurisdiction := .canton "Zapadnohercegovački"
      rank := .law
      act := "Zakon o prosvjetnoj inspekciji"
      gazette := "Narodne novine Županije Zapadnohercegovačke 7/14"
      article := "čl. 16 st. 1 tač. f (Zakon o odgoju i obrazovanju u osnovnoj školi čl. 74 st. 2 tač. g, čl. 77 st. 9)" }
  scope := fun s =>
    s.supervisedPrimarySchool = true ∧ s.employed = true ∧ s.inspectorEstablished = true ∧
      s.finalJudgment = true ∧ (EntryBar s.offence ∨ ContinuationBar s.offence)
  deontic := .duty fun _ c => c.ends = true

/-- The narrower reading of the same point: a bar to being employed counts only for a person employed in spite of an
earlier conviction, and one convicted while employed is caught only by a bar to further work. -/
def orderTerminationNarrow : Norm Situation Conduct where
  source :=
    { jurisdiction := .canton "Zapadnohercegovački"
      rank := .law
      act := "Zakon o prosvjetnoj inspekciji"
      gazette := "Narodne novine Županije Zapadnohercegovačke 7/14"
      article := "čl. 16 st. 1 tač. f (Zakon o odgoju i obrazovanju u osnovnoj školi čl. 74 st. 2 tač. g, čl. 77 st. 9)" }
  scope := fun s =>
    s.supervisedPrimarySchool = true ∧ s.employed = true ∧ s.inspectorEstablished = true ∧
      s.finalJudgment = true ∧ ((EntryBar s.offence ∧ s.convictedBeforeEmployment = true) ∨
        (ContinuationBar s.offence ∧ s.convictedBeforeEmployment = false))
  deontic := .duty fun _ c => c.ends = true


/-- Krivični zakon FBiH čl. 117 st. 2: "Pravne posljedice osude ne mogu nastupiti kad je za krivično djelo učinitelju
izrečena novčana kazna, sudska opomena ili uvjetna osuda ili kad je učinitelj oslobođen kazne."

* Which convictions: čl. 14 st. 1, "Odredbe Općeg dijela ovog zakona primjenjuju se prema učiniteljima svih krivičnih
  djela propisanih zakonima u Federaciji" (`offenceUnderFederationLaw`).
* When: čl. 119 st. 1, "danom pravosnažnosti presude" (`finalJudgment`).
* What may not follow: "prestanak zaposlenja ili prestanak vršenja određenog zvanja, poziva ili zanimanja" (čl. 118 st. 1 tač. b). čl. 117 st. 3 lets only a law attach it, and nothing in čl. 117 to 119 leaves room for
  a cantonal law to attach it to one of these sanctions.
* The clause forbids the end of the employment **as a consequence of the conviction**; an end for which another ground
  exists (`otherGround`) stays lawful, so it is met either by no end or by an end on that other ground.
* Reading: a law that obliges a body to end the employment because of the conviction alone attaches the consequence to
  the conviction, although a decision carries it out (čl. 117 st. 3: "nastupaju po sili zakona kojim su propisane"). -/
def noLegalConsequence : Norm Situation Conduct where
  source :=
    { jurisdiction := .fbih
      rank := .law
      act := "Krivični zakon Federacije Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
      article := "čl. 117 st. 2; čl. 118 st. 1 tač. b" }
  scope := fun s =>
    s.finalJudgment = true ∧ s.offenceUnderFederationLaw = true ∧
      (s.sanction = .fine ∨ s.sanction = .courtAdmonition ∨ s.sanction = .suspendedSentence ∨
        s.sanction = .releasedFromPunishment)
  deontic := .duty fun s c => c.ends = true → s.otherGround = true

/-- A school employee given a suspended sentence, while employed, for neglecting a child (Krivični zakon FBiH čl. 219 st. 1:
prison of three months to three years; čl. 62 st. 3 allows a suspended sentence up to two years); no other ground. -/
def suspendedEmployee : Situation where
  supervisedPrimarySchool := true
  employed := true
  convictedBeforeEmployment := false
  inspectorEstablished := true
  offence := .childNeglectOrAbuse
  finalJudgment := true
  offenceUnderFederationLaw := true
  sanction := .suspendedSentence
  otherGround := false

/-- A school employee fined, while employed, for a light bodily injury (čl. 173 st. 1); no other ground. -/
def finedEmployee : Situation where
  supervisedPrimarySchool := true
  employed := true
  convictedBeforeEmployment := false
  inspectorEstablished := true
  offence := .lifeBodySexualHealthProperty
  finalJudgment := true
  offenceUnderFederationLaw := true
  sanction := .fine
  otherGround := false

/-- The inspector must order the employment of `suspendedEmployee` ended because of the conviction, and čl. 117 st. 2 forbids
that consequence after a suspended sentence. -/
theorem conflict : GenuineConflict orderTermination noLegalConsequence := by
  refine ⟨suspendedEmployee, ⟨?_, ?_, ?_⟩, ?_⟩
  · exact Norm.applies_of_no_exceptions rfl (by simp [orderTermination, suspendedEmployee, EntryBar])
  · exact Norm.applies_of_no_exceptions rfl (by simp [noLegalConsequence, suspendedEmployee])
  · intro c h
    have := h.2 h.1
    simp [suspendedEmployee] at this
  · exact unsettled_of_order_ne (by simp [orderTermination, noLegalConsequence]) (fun h => h) (fun h => h)

/-- The conflict does not depend on the wide reading of tač. f: on the narrow one it stands through čl. 77 st. 9. -/
theorem conflict_narrow : GenuineConflict orderTerminationNarrow noLegalConsequence := by
  refine ⟨finedEmployee, ⟨?_, ?_, ?_⟩, ?_⟩
  · exact Norm.applies_of_no_exceptions rfl (by simp [orderTerminationNarrow, finedEmployee, ContinuationBar])
  · exact Norm.applies_of_no_exceptions rfl (by simp [noLegalConsequence, finedEmployee])
  · intro c h
    have := h.2 h.1
    simp [finedEmployee] at this
  · exact unsettled_of_order_ne (by simp [orderTerminationNarrow, noLegalConsequence]) (fun h => h) (fun h => h)

/-- An employee who already had the suspended sentence when taken on: the witness of the first module. -/
def hiredAfterConviction : Situation := { suspendedEmployee with convictedBeforeEmployment := true }

/-- Added after the comparison: the first module's witness is also a case of the narrow reading here, through čl. 74 st. 2
tač. g. -/
theorem conflict_narrow_entry : GenuineConflict orderTerminationNarrow noLegalConsequence := by
  refine ⟨hiredAfterConviction, ⟨?_, ?_, ?_⟩, ?_⟩
  · exact Norm.applies_of_no_exceptions rfl
      (by simp [orderTerminationNarrow, hiredAfterConviction, suspendedEmployee, EntryBar])
  · exact Norm.applies_of_no_exceptions rfl (by simp [noLegalConsequence, hiredAfterConviction, suspendedEmployee])
  · intro c h
    have := h.2 h.1
    simp [hiredAfterConviction, suspendedEmployee] at this
  · exact unsettled_of_order_ne (by simp [orderTerminationNarrow, noLegalConsequence]) (fun h => h) (fun h => h)

end BihLaw.Findings.Bih2666CrossCheck
