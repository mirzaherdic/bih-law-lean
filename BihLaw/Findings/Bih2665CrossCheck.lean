import BihLaw.Defeasible

/-!
# BIH-2665: second, independent formalization (MH-2306)

A teacher in Kanton 10 convicted of a listed offence: the education inspector orders the employment ended (Zakon o prosvjetnoj
inspekciji čl. 16 tač. e, Zakon o osnovnom školstvu čl. 65) against no legal consequence of a conviction after a fine or a
suspended sentence (Krivični zakon FBiH čl. 117 st. 2).

Written from the claim and the articles in `corpus/` only, before the first module was opened.
-/

namespace BihLaw.Findings.Bih2665CrossCheck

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

/-- The groups of offences of Zakon o osnovnom školstvu čl. 65. -/
inductive Offence where
  | constitutionalOrder
  | lifeAndBody
  | sexualFreedom
  | marriageFamilyYouth
  | other
  deriving DecidableEq, Repr

/-- An employee of a primary school under the inspector's supervision. -/
structure Situation where
  /-- The school is a supervised primary school (Zakon o prosvjetnoj inspekciji čl. 4 st. 1). -/
  supervisedPrimarySchool : Bool
  /-- The employee does teaching work, "u svojstvu nastavnika ili stručnog suradnika" (čl. 65). -/
  teacherOrAssociate : Bool
  /-- The employment already exists ("ako je već u radnom odnosu"). -/
  employed : Bool
  /-- The inspector has established the fact ("ako utvrdi"). -/
  inspectorEstablished : Bool
  offence : Offence
  /-- The judgment is final ("pravomoćna", "pravosnažnost"). -/
  finalJudgment : Bool
  /-- The offence is one "propisan[o] zakonima u Federaciji" (Krivični zakon FBiH čl. 14 st. 1). -/
  offenceUnderFederationLaw : Bool
  sanction : Sanction
  /-- Another ground of čl. 16 tač. a to d, or of labour law, for ending the employment exists. -/
  otherGround : Bool
  deriving DecidableEq, Repr

/-- The last limb of čl. 65. The conflict does not need it: the witness is in a named group. -/
def unworthy : OpenTerm Situation where
  term := "neko drugo kazneno djelo koje ih čini nedostojnim za obavljanje nastavničkog poziva"
  source :=
    { jurisdiction := .canton "10"
      rank := .law
      act := "Zakon o osnovnom školstvu"
      gazette := "Narodne novine Hercegbosanske županije 12/04, 12/08"
      article := "čl. 65" }
  decidedBy := "prosvjetni inspektor"
  why := "whether an offence outside the named groups makes a person unworthy to teach is a value judgment"

/-- What is done about the employment after the judgment: it ends, or it goes on. -/
structure Conduct where
  ends : Bool
  deriving DecidableEq, Repr

/-- Zakon o prosvjetnoj inspekciji čl. 16 tač. e: "Inspektor će nadziranoj ustanovi zabraniti zasnivanje radnog odnosa ili
narediti raskid radnog odnosa: … e) ako utvrdi da u njoj radi zaposlenik koji je pravomoćno osuđen za kazneno djelo propisano
posebnim zakonom kojim je uređena djelatnost nadzirane ustanove, kao zapreka za zasnivanje radnog odnosa ili zapreka za
dalje obavljanje poslova, ako je već u radnom odnosu".

The special law is Zakon o osnovnom školstvu, čl. 65: "Osobama koje su pravomoćno osuđene za kazneno djelo protiv ustavnog
ustrojstva, kazneno djelo protiv života i tijela, kazneno djelo protiv spolne slobode i ćudoređa, kazneno djelo protiv braka,
obitelji i mladeži, ili neko drugo kazneno djelo koje ih čini nedostojnim za obavljanje nastavničkog poziva, zabranjuje se
stoga da obavljaju nastavničke poslove, bilo u svojstvu nastavnika ili stručnog suradnika." It bars the work itself, so it
is a "zapreka za dalje obavljanje poslova" for a person already employed. Neither article names a sanction. For an existing
employment only the second order, "narediti raskid", is possible. -/
def orderTermination : Norm Situation Conduct where
  source :=
    { jurisdiction := .canton "10"
      rank := .law
      act := "Zakon o prosvjetnoj inspekciji"
      gazette := "Narodne novine Hercegbosanske županije 9/14, 10/26"
      article := "čl. 16 tač. e (Zakon o osnovnom školstvu čl. 65)" }
  scope := fun s =>
    s.supervisedPrimarySchool = true ∧ s.teacherOrAssociate = true ∧ s.employed = true ∧
      s.inspectorEstablished = true ∧ s.finalJudgment = true ∧
      (s.offence = .constitutionalOrder ∨ s.offence = .lifeAndBody ∨ s.offence = .sexualFreedom ∨
        s.offence = .marriageFamilyYouth ∨ unworthy.Holds s)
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

/-- A teacher fined by a final judgment for a light bodily injury (Krivični zakon FBiH čl. 173 st. 1, in glava XVI, offences
against life and body: "novčanom kaznom ili kaznom zatvora do jedne godine"); no other ground. -/
def finedTeacher : Situation where
  supervisedPrimarySchool := true
  teacherOrAssociate := true
  employed := true
  inspectorEstablished := true
  offence := .lifeAndBody
  finalJudgment := true
  offenceUnderFederationLaw := true
  sanction := .fine
  otherGround := false

/-- The inspector must order the employment of `finedTeacher` ended because of the conviction, and čl. 117 st. 2 forbids that
consequence after a fine. No open term is needed. -/
theorem conflict : GenuineConflict orderTermination noLegalConsequence := by
  refine ⟨finedTeacher, ⟨?_, ?_, ?_⟩, ?_⟩
  · exact Norm.applies_of_no_exceptions rfl (by simp [orderTermination, finedTeacher])
  · exact Norm.applies_of_no_exceptions rfl (by simp [noLegalConsequence, finedTeacher])
  · intro c h
    have := h.2 h.1
    simp [finedTeacher] at this
  · exact unsettled_of_order_ne (by simp [orderTermination, noLegalConsequence]) (fun h => h) (fun h => h)

end BihLaw.Findings.Bih2665CrossCheck
