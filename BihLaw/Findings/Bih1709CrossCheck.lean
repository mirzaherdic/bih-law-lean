import BihLaw.Defeasible

/-!
# BIH-1709, cross-check (MH-1522)

Made from the claim and the articles in `corpus/`, before the first formalization was opened.

The Ministry of Foreign Affairs (MVP) issues the bylaw on the long-stay visa (Visa D). The state Zakon o strancima lets it
do so 'nakon pribavljene saglasnosti Ministarstva i Službe' (čl. 40 st. 4) and, in its final provisions, 'nakon
pribavljenog mišljenja Ministarstva i Službe' (čl. 143 st. 2). The ministry is the Ministry of Security and the service the
Service for Foreigners' Affairs (čl. 3 st. 1 tač. b and e).

**Readings**

* A consent binds and may be withheld; an opinion only has to be obtained, whatever it says. The act keeps the words
  apart: čl. 40 st. 1, 2, 3, 5 and 6 ask for a 'mišljenje', only st. 4 for a 'saglasnost'.
* Čl. 143 st. 2 names the bylaw 'po članu 40. … stav (4) ovog zakona' and describes the same content. It is among the final
  provisions, under the heading 'Rokovi za donošenje podzakonskih propisa MVP-a', but sets no time limit and does not say
  it is only about the first bylaw. So it has the same conditions as čl. 40 st. 4. A reading as a special rule for the
  first bylaw would need words the paragraph lacks.
* Čl. 143 st. 2 is read as leave to issue the bylaw once the opinions are in. MVP can meet both paragraphs by waiting for the
  consents; the collision is the case where it issues the bylaw with the opinions only.
-/

namespace BihLaw.Findings.Bih1709CrossCheck

/-- What a bylaw of MVP under čl. 40 regulates. -/
inductive Subject where
  /-- 'postupak izdavanja vize za dugoročni boravak (Viza D) i druga pitanja o uslovima za izdavanje ove vize' (st. 4) -/
  | longStayVisa
  /-- the forms, the airport transit visa and the short-stay visa (st. 3) -/
  | formsAndShortVisas
  deriving DecidableEq

/-- A bylaw of MVP to be issued. -/
structure Bylaw where
  subject : Subject
  /-- the first one after the act entered into force; neither paragraph makes this a condition -/
  first : Bool

/-- What one of the two bodies gave before the bylaw was issued. -/
inductive Answer where
  | nothing
  /-- an opinion against the draft: consent withheld -/
  | opinionAgainst
  | consent
  deriving DecidableEq

/-- An opinion was obtained; one who consents has given one too. -/
def Answer.isOpinion (a : Answer) : Prop := a ≠ .nothing

/-- Issuing the bylaw after these answers. -/
structure Issuing where
  ministryOfSecurity : Answer
  service : Answer

def src (article : String) : Source where
  jurisdiction := .state
  rank := .law
  act := "Zakon o strancima"
  gazette := "Službeni glasnik BiH 88/15, 34/21, 63/23"
  article := article

/-- Čl. 143 st. 2: 'MVP, nakon pribavljenog mišljenja Ministarstva i Službe, donosi podzakonski propis po članu 40. … stav (4)
ovog zakona, kojim se uređuje postupanje prilikom izdavanja vize za dugoročni boravak (Viza D), te uređuju i druga pitanja o
uslovima za izdavanje ove vize.' -/
def afterOpinion : Norm Bylaw Issuing where
  source := src "čl. 143 st. 2"
  enacted := 20151125
  scope b := b.subject = .longStayVisa
  deontic := .permission fun _ i => i.ministryOfSecurity.isOpinion ∧ i.service.isOpinion

/-- Čl. 40 st. 4: 'Nakon pribavljene saglasnosti Ministarstva i Službe, MVP donosi podzakonski propis kojim se uređuje
postupak izdavanja vize za dugoročni boravak (Viza D) i druga pitanja o uslovima za izdavanje ove vize.' -/
def afterConsent : Norm Bylaw Issuing where
  source := src "čl. 40 st. 4"
  enacted := 20151125
  scope b := b.subject = .longStayVisa
  deontic := .duty fun _ i => i.ministryOfSecurity = .consent ∧ i.service = .consent

/-- For any bylaw on the long-stay visa, the first or a later one: both opinions are in, the Service's is against. Čl. 143
st. 2 lets MVP issue the bylaw, čl. 40 st. 4 does not. One act, the same conditions, no clause of priority. -/
theorem collision (b : Bylaw) (h : b.subject = .longStayVisa) : GenuineConflictAt afterOpinion afterConsent b :=
  ⟨⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl h,
    ⟨.consent, .opinionAgainst⟩, ⟨Answer.noConfusion, Answer.noConfusion⟩, fun hc => Answer.noConfusion hc.2⟩,
   unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ => id) (fun _ => id) (fun _ => id) (fun _ => id)⟩

/-- Witness: MVP amends its bylaw on the long-stay visa. The Ministry of Security agrees; the Service gives its opinion on
the draft and refuses consent. -/
theorem conflict : GenuineConflict afterOpinion afterConsent :=
  ⟨⟨.longStayVisa, false⟩, collision _ rfl⟩

end BihLaw.Findings.Bih1709CrossCheck
