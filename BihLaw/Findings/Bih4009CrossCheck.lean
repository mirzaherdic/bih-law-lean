import BihLaw.Defeasible

/-!
# BIH-4009, cross-check (MH-3947)

Second formalization, written from the claim and the articles' text only.

Zakon o odgoju i obrazovanju u osnovnoj školi čl. 77 st. 9 and u srednjoj školi čl. 86 st. 9 (Županija
Zapadnohercegovačka; both paragraphs written by 11/24): "Školski odbor je dužan donijeti odluku o prestanku radnog odnosa
zaposleniku škole ako bude pravomoćno proglašen krivim za kaznena djela protiv života i tijela, kaznena djela protiv
spolne slobode i ćudoređa i kaznena djela protiv zdravlja ljudi i imovine iz Kaznenog zakona Federacije BiH." Čl. 74 st. 1
of the first law: employees are "osobe koje u školi imaju zasnovan radni odnos". Neither law excepts any sanction.

Krivični zakon FBiH:
* čl. 117 st. 2: "Pravne posljedice osude ne mogu nastupiti kad je za krivično djelo učinitelju izrečena novčana kazna,
  sudska opomena ili uvjetna osuda ili kad je učinitelj oslobođen kazne";
* čl. 118 st. 1 tač. b: such a consequence is "prestanak zaposlenja ili prestanak vršenja određenog zvanja, poziva ili
  zanimanja";
* čl. 14 st. 1: the general part applies to the perpetrators of all offences laid down by laws in the Federation;
* čl. 125 st. 7: after erasure the person counts as not convicted.

'Proglašen krivim' takes in a fine, a suspended sentence and a release from punishment: Zakon o krivičnom postupku FBiH
čl. 300 st. 1 lists the punishment, the release from it and the suspended sentence as contents of the one judgment 'kojom
se optuženi oglašava krivim'. A court admonition is given by a ruling (čl. 356 st. 2), so it is left out of the schools' norm.
-/

namespace BihLaw.Findings.Bih4009CrossCheck

/-- What the final decision of the criminal court imposed (Krivični zakon FBiH čl. 41, 59, 117 st. 2). -/
inductive Sanction where
  | prison
  | longTermPrison
  | fine
  | courtAdmonition
  | suspendedSentence
  | releasedFromPunishment
  deriving DecidableEq

/-- Čl. 117 st. 2: the sanctions after which no legal consequence can arise. -/
def Sanction.withoutConsequences : Sanction → Prop
  | .fine | .courtAdmonition | .suspendedSentence | .releasedFromPunishment => True
  | .prison | .longTermPrison => False

/-- The law that lays down the offence. -/
inductive OffenceLaw where
  | fbihCriminalCode
  /-- Another law of the Federation or of a canton (Krivični zakon čl. 2 st. 1). -/
  | otherLawInFederation
  /-- A state, RS, Brčko or foreign law. -/
  | elsewhere
  deriving DecidableEq

/-- The group of offences, by the chapters of the code the school laws name (XVI, XIX, XXI, XXV) or any other. -/
inductive OffenceGroup where
  | lifeAndLimb
  | sexualFreedom
  | health
  | property
  | other
  deriving DecidableEq

inductive School where
  | primary
  | secondary
  deriving DecidableEq

/-- A person in the service of a school and the outcome of criminal proceedings against them. -/
structure Situation where
  school : School
  /-- The person has an employment relationship with the school (čl. 74 st. 1). -/
  employee : Bool
  /-- The decision is final ('pravomoćno'). -/
  final : Bool
  law : OffenceLaw
  group : OffenceGroup
  sanction : Sanction
  /-- The conviction has been erased (Krivični zakon čl. 125 st. 7). -/
  erased : Bool

/-- What the school board does because of the conviction. Ending the employment for a reason of its own (a serious breach of
duty, Zakon o radu FBiH čl. 97) is another act and not in question. -/
inductive Act where
  | endEmploymentForConviction
  | keepEmployment
  deriving DecidableEq

/-- A judgment 'kojom se optuženi oglašava krivim' (Zakon o krivičnom postupku FBiH čl. 300). -/
def FoundGuilty (s : Situation) : Prop := s.final = true ∧ s.sanction ≠ .courtAdmonition

def schoolSource : School → Source
  | .primary =>
    { jurisdiction := .canton "Zapadnohercegovački"
      rank := .law
      act := "Zakon o odgoju i obrazovanju u osnovnoj školi"
      gazette := "Narodne novine Županije Zapadnohercegovačke 20/17, 11/24, 17/24"
      article := "čl. 77 st. 9" }
  | .secondary =>
    { jurisdiction := .canton "Zapadnohercegovački"
      rank := .law
      act := "Zakon o odgoju i obrazovanju u srednjoj školi"
      gazette := "Narodne novine Županije Zapadnohercegovačke 20/17, 11/24, 13/24 (ispravka)"
      article := "čl. 86 st. 9" }

def codeSource : Source where
  jurisdiction := .fbih
  rank := .law
  act := "Krivični zakon Federacije Bosne i Hercegovine"
  gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
  article := "čl. 117 st. 2, čl. 118 st. 1 tač. b"

/-- 'Školski odbor je dužan donijeti odluku o prestanku radnog odnosa zaposleniku škole ako bude pravomoćno proglašen
krivim': an employee of this kind of school, a final judgment of guilt, one of the named groups, an offence of the FBiH
code, and a conviction not erased. The sanction is no condition. -/
def boardMustEnd (k : School) : Norm Situation Act where
  source := schoolSource k
  enacted := 20240605
  scope := fun s => s.school = k ∧ s.employee = true ∧ FoundGuilty s ∧ s.law = .fbihCriminalCode ∧ s.group ≠ .other ∧
    s.erased = false
  deontic := .duty fun _ c => c = .endEmploymentForConviction

/-- 'Pravne posljedice osude ne mogu nastupiti kad je … izrečena novčana kazna, sudska opomena ili uvjetna osuda ili kad je
učinitelj oslobođen kazne': for every offence laid down by a law in the Federation (čl. 14 st. 1), the end of an employment
(čl. 118 st. 1 tač. b) may not be attached to the conviction. -/
def noConsequence : Norm Situation Act where
  source := codeSource
  enacted := 20030801
  scope := fun s => s.employee = true ∧ s.final = true ∧ s.law ≠ .elsewhere ∧ s.sanction.withoutConsequences
  deontic := .duty fun _ c => c ≠ .endEmploymentForConviction

/-- An employee of the school finally fined for a light bodily injury (čl. 173 st. 1: 'novčanom kaznom ili kaznom zatvora do
jedne godine', chapter XVI). -/
def witness (k : School) : Situation where
  school := k
  employee := true
  final := true
  law := .fbihCriminalCode
  group := .lifeAndLimb
  sanction := .fine
  erased := false

theorem unsettled (k : School) :
    ¬ Settled (boardMustEnd k) noConsequence ∧ ¬ Settled noConsequence (boardMustEnd k) :=
  unsettled_of_order_ne (by cases k <;> simp [boardMustEnd, noConsequence, schoolSource, codeSource])
    (fun h => h) (fun h => h)

/-- Wherever both govern, no act of the board honours both. -/
theorem collide_of {k : School} {s : Situation} (ha : (boardMustEnd k).scope s) (hb : noConsequence.scope s) :
    Collide (boardMustEnd k) noConsequence s :=
  ⟨Norm.applies_of_no_exceptions rfl ha, Norm.applies_of_no_exceptions rfl hb, fun _ h => h.2 h.1⟩

theorem witness_boardMustEnd (k : School) : (boardMustEnd k).scope (witness k) :=
  ⟨rfl, rfl, ⟨rfl, by simp [witness]⟩, rfl, by simp [witness], rfl⟩

theorem conflict_in (k : School) : GenuineConflict (boardMustEnd k) noConsequence :=
  ⟨witness k, collide_of (witness_boardMustEnd k) ⟨rfl, rfl, by simp [witness], trivial⟩, unsettled k⟩

/-- **The conflict (primary school).** An employee is finally found guilty of a light bodily injury and fined. Čl. 77 st. 9
orders the board to end the employment because of that judgment; the code says that a fine has no legal consequence, the end
of an employment included. The two are laws of two legal orders and neither has a clause that gives way. -/
theorem conflict : GenuineConflict (boardMustEnd .primary) noConsequence := conflict_in .primary

/-- The same in a secondary school (čl. 86 st. 9). -/
theorem conflict_secondary : GenuineConflict (boardMustEnd .secondary) noConsequence := conflict_in .secondary

/-- The same after a suspended sentence. -/
theorem conflict_suspended (k : School) :
    GenuineConflictAt (boardMustEnd k) noConsequence { witness k with sanction := .suspendedSentence } :=
  ⟨collide_of ⟨rfl, rfl, ⟨rfl, by simp⟩, rfl, by simp [witness], rfl⟩ ⟨rfl, rfl, by simp [witness], trivial⟩, unsettled k⟩

/-! ## Controls -/

/-- After a prison sentence that is not suspended nothing collides. -/
theorem no_collision_prison {k : School} {s : Situation} (h : s.sanction = .prison ∨ s.sanction = .longTermPrison) :
    ¬ Collide (boardMustEnd k) noConsequence s := by
  intro ⟨_, ⟨⟨_, _, _, hs⟩, _⟩, _⟩
  rcases h with h | h <;> rw [h] at hs <;> exact hs

/-- The other reading of čl. 117 st. 3 ('nastupaju po sili zakona'): only what follows by force of law is a 'pravna
posljedica', and an end of employment that a board decides, even one it must decide, is not. Čl. 118 st. 1 tač. b speaks
against it (it lists the end of employment without asking how it comes about), and so does the result: any law could then
avoid čl. 117 st. 2 by ordering a decision. An inference, no clause. -/
def noConsequenceIfOnlyByForceOfLaw : Norm Situation Act :=
  { noConsequence with deontic := .duty fun _ _ => True }

theorem no_collision_if_only_by_force_of_law (k : School) (s : Situation) :
    ¬ Collide (boardMustEnd k) noConsequenceIfOnlyByForceOfLaw s :=
  fun h => h.2.2 .endEmploymentForConviction ⟨rfl, trivial⟩

end BihLaw.Findings.Bih4009CrossCheck
