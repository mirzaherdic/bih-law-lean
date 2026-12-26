import BihLaw.Defeasible

/-!
# BIH-2659, cross-check (MH-2305)

Second, independent formalization, written from the claim and the articles in `corpus/` only.

Workers and heads of secondary schools in Unsko-sanski kanton. The cantonal law ends the employment, or the mandate of the head, because of a final judgment for an offence that
**may** be punished by some months of prison, and does not ask what the court pronounced. The criminal code of the Federation
excludes legal consequences of a conviction where the court pronounced a fine, a warning or a suspended sentence.
-/

namespace BihLaw.Findings.Bih2659CrossCheck

/-- The law that makes the act a criminal offence. -/
inductive PunishedBy where
  | codeOfFederation | otherLawOfFederation | lawOfCanton | codeOfBiH | other
  deriving DecidableEq

/-- What the court pronounced. `prison` and `longTermPrison` are sentences to be served; a suspended one is `suspendedSentence`
('uvjetna osuda', KZ čl. 59 and 62: a warning measure, not a punishment). The main sanction only: a fine added to prison is `prison`. -/
inductive Verdict where
  | notGuilty | prison | longTermPrison | fine | courtWarning | suspendedSentence | releasedFromPunishment
  deriving DecidableEq

/-- The person's place in the institution. -/
inductive Post where
  | worker | head | otherOfficeHolder | none
  deriving DecidableEq

/-- A person and the criminal case against them. -/
structure Case where
  post : Post
  /-- An indictment was confirmed ('potvrđena optužnica'). -/
  indictmentConfirmed : Bool
  punishedBy : PunishedBy
  /-- The least and the greatest prison sentence the law lays down for the offence, in months. -/
  prisonFrom : Nat
  prisonTo : Nat
  verdict : Verdict
  /-- The judgment is final ('pravosnažna'). -/
  isFinal : Bool
  /-- The offender was a child over 14 or a young adult at the time, and a special law provides otherwise (KZ čl. 14 st. 2). -/
  youthLawOtherwise : Bool
  /-- The offence is one against marriage, family and youth, or a grave one (school law čl. 135 st. 5). -/
  familyOrGrave : Bool
  deriving DecidableEq

/-- What follows for the person's post **on account of the conviction**. An end on another ground (expiry, resignation, a
security measure of the court, a confirmed indictment) is not described here. -/
structure Consequence where
  /-- The institution decides that the employment ends. -/
  decisionEndsEmployment : Bool
  /-- The institution's board removes the person from the office of head. -/
  decisionEndsMandate : Bool
  /-- The employment or the office ends by itself, with no decision. -/
  endsWithoutDecision : Bool
  deriving DecidableEq

def codeSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Krivični zakon Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
    article := article }

/-- KZ čl. 117 st. 2: "Pravne posljedice osude ne mogu nastupiti kad je za krivično djelo učinitelju izrečena novčana kazna, sudska
opomena ili uvjetna osuda ili kad je učinitelj oslobođen kazne." Čl. 118 st. 1 says what they are: "a) prestanak vršenja određenih
poslova ili funkcija u organima vlasti, trgovačkim društvima ili u drugim pravnim osobama; b) prestanak zaposlenja …". The
institution is a legal person (a school becomes one on registration, the school law čl. 32 st. 2; KZ čl. 2 st. 18 names 'ustanova').
* Whom it covers: 'Odredbe Općeg dijela ovog zakona primjenjuju se prema učiniteljima svih krivičnih djela propisanih zakonima u
  Federaciji' (čl. 14 st. 1), so offences of the code, of other federal laws and of cantonal laws, not those of the state code.
* From when: 'nastupaju danom pravosnažnosti presude' (čl. 119 st. 1).
* Exception: čl. 14 st. 2, 'osim ako posebnim zakonom nije drukčije propisano', for children over 14 and young adults.
* Cantonal laws are bound too: a consequence is laid down 'samo zakonom' (čl. 117 st. 3), a cantonal law included, and the general part
  states when it cannot follow. No clause of the code yields to a cantonal law.
A decision the institution **must** take because of the conviction is read as such a consequence: čl. 118 names the end of
employment and of office, whatever the form. This is an inference; `no_conflict_if_only_automatic` gives the other reading. -/
def noConsequence : Norm Case Consequence :=
  { source := codeSource "čl. 117 st. 2; čl. 118 st. 1 tač. a, b"
    scope := fun s =>
      (s.punishedBy = .codeOfFederation ∨ s.punishedBy = .otherLawOfFederation ∨ s.punishedBy = .lawOfCanton) ∧
      s.isFinal = true ∧
      (s.verdict = .fine ∨ s.verdict = .courtWarning ∨ s.verdict = .suspendedSentence ∨ s.verdict = .releasedFromPunishment)
    exceptions := [{ source := codeSource "čl. 14 st. 2", holds := fun s => s.youthLawOtherwise = true }]
    deontic := .duty fun _ c =>
      c.decisionEndsEmployment = false ∧ c.decisionEndsMandate = false ∧ c.endsWithoutDecision = false }

/-- The reading not taken: čl. 117 st. 3 ('nastupaju po sili zakona') confines the ban to consequences that come about by themselves,
so that a decision the institution must take is outside it. -/
def noAutomaticConsequence : Norm Case Consequence :=
  { noConsequence with deontic := .duty fun _ c => c.endsWithoutDecision = false }

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law
    act := "Zakon o srednjem obrazovanju"
    gazette := "Službeni glasnik Unsko-sanskog kantona 29/25"
    article := article }

/-- Čl. 135 st. 7: "Licima iz stava (5) ovog člana kojima je izrečena osuđujuća pravosnažna presuda ili mjera zbog počinjenog jednog ili
više krivičnih djela iz stava (5) ovog člana škola je obavezna donijeti rješenje o prestanku radnog odnosa …". St. 5: a confirmed
indictment against a person of st. 1 ('Nosioci rukovodnih pozicija u tijelima srednje škole, nastavno, stručno i drugo osoblje') for
offences of the code of the Federation, 'a posebno za krivična djela protiv braka, porodice i mladeži te sve vidove teških krivičnih djela,
kao i djela za koje se može izreći kazna zatvora u trajanju od tri mjeseca i više'. The three classes are alternatives. The sentence
could also be read as reaching every offence of the code; the narrower reading is taken and the witness meets both. The greatest
sentence is compared. No word of the kind or length of the sentence pronounced. -/
def endEmployment : Norm Case Consequence :=
  { source := cantonal "čl. 135 st. 7"
    scope := fun s => s.post ≠ .none ∧ s.indictmentConfirmed = true ∧ s.punishedBy = .codeOfFederation ∧
      (s.familyOrGrave = true ∨ 3 ≤ s.prisonTo) ∧ s.isFinal = true ∧ s.verdict ≠ .notGuilty
    deontic := .duty fun _ c => c.decisionEndsEmployment = true }

/-- Čl. 151 st. 1 tač. c: "Školski odbor je obavezan razriješiti direktora prije isteka mandata ako: … je izrečena osuđujuća pravosnažna
presuda ili mjera zbog počinjenog jednog ili više krivičnih djela za koja se, prema odredbama važećeg Krivičnog zakona Bosne i
Hercegovine i Krivičnog zakona Federacije Bosne i Hercegovine, može izreći kazna zatvora u trajanju od tri mjeseca i više". 'I' joins two
lists of offences: an offence of either code is enough. No word of the sentence pronounced. -/
def removeHead : Norm Case Consequence :=
  { source := cantonal "čl. 151 st. 1 tač. c"
    scope := fun s => s.post = .head ∧ (s.punishedBy = .codeOfFederation ∨ s.punishedBy = .codeOfBiH) ∧
      3 ≤ s.prisonTo ∧ s.isFinal = true ∧ s.verdict ≠ .notGuilty
    deontic := .duty fun _ c => c.decisionEndsMandate = true }

/-- A teacher, an adult, evaded 20.000 KM of tax: prison 'od šest mjeseci do pet godina' (KZ čl. 273 st. 1). The
indictment was confirmed, and the final judgment is a suspended sentence (čl. 62 st. 3 allows it up to two years), with no security measure.
The range starts at six months, so the case also meets a reading of 'može izreći … od … mjeseca i više' as a least sentence. -/
def witness : Case :=
  { post := .worker, indictmentConfirmed := true, punishedBy := .codeOfFederation, prisonFrom := 6, prisonTo := 60
    verdict := .suspendedSentence, isFinal := true, youthLawOtherwise := false, familyOrGrave := false }

/-- **The conflict.** The cantonal law orders the end of the employment because of the final judgment, whatever the sanction; the code says that no
such consequence can follow a suspended sentence. A canton and the Federation are two legal orders and neither norm yields: nothing
settles it. -/
theorem conflict : GenuineConflict endEmployment noConsequence :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl (by simp [endEmployment, witness]),
      ⟨by simp [noConsequence, witness], by simp [noConsequence, witness]⟩,
      fun _ h => Bool.noConfusion (h.1.symm.trans h.2.1)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: if čl. 117 st. 2 reached only consequences without a decision, both could be honoured. -/
theorem no_conflict_if_only_automatic : ¬ GenuineConflict endEmployment noAutomaticConsequence := by
  rintro ⟨_, ⟨_, _, h⟩, _⟩
  exact h ⟨true, false, false⟩ ⟨rfl, rfl⟩

/-- The same case with the head of the school. -/
def headWitness : Case := { witness with post := .head }

/-- **The conflict for the head.** The cantonal law orders the removal of the head because of the final judgment, whatever the sanction; the code says that no
such consequence can follow a suspended sentence. A canton and the Federation are two legal orders and neither norm yields: nothing
settles it. -/
theorem conflict_head : GenuineConflict removeHead noConsequence :=
  ⟨headWitness,
    ⟨Norm.applies_of_no_exceptions rfl (by simp [removeHead, headWitness, witness]),
      ⟨by simp [noConsequence, headWitness, witness], by simp [noConsequence, headWitness, witness]⟩,
      fun _ h => Bool.noConfusion (h.1.symm.trans h.2.2.1)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: if čl. 117 st. 2 reached only consequences without a decision, both could be honoured. -/
theorem no_conflict_head_if_only_automatic : ¬ GenuineConflict removeHead noAutomaticConsequence := by
  rintro ⟨_, ⟨_, _, h⟩, _⟩
  exact h ⟨false, true, false⟩ ⟨rfl, rfl⟩

end BihLaw.Findings.Bih2659CrossCheck
