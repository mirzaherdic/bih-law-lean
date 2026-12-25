import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects

/-!
# BIH-1893, cross-check (MH-1725)

Second formalization, written without reading `BihLaw.Findings.Bih1893` or the finding's
explanation (docs/method/cross-check.md). Written from the claim in MH-1725 and the texts in `corpus/state/`.

**The duty** (Pravilnik o putnoj ispravi za lice bez državljanstva, Službeni glasnik BiH 65/16):

* čl. 6 st. 1: "Uz zahtjev za izdavanje putne isprave prilažu se sljedeći dokumenti: a) ovjerena
  fotokopija potvrde o identitetu, b) dokaz o plaćenoj cijeni putne isprave." No exception is written, and
  čl. 7 st. 1 tač. a refuses the application "ako podnosilac zahtjeva ne dostavi potrebne dokumente".
* čl. 5 st. 1 (who applies): "Zahtjev za izdavanje putne isprave, kojem je odobren boravak u Bosni i
  Hercegovini podnosi lično Službi … prema boravištu, odnosno prebivalištu stranca." The sentence has no
  subject; čl. 1 and the title give it: a stateless person. The words cover any approved residence, and
  'prebivalište' is, by čl. 100 st. 2 of the law, the place of a foreigner with *permanent* residence; čl. 42
  st. 2 of the law names it too. So the duty reaches permanent residence by its own words.

**The certificate** (Zakon o strancima, Službeni glasnik BiH 88/15, 34/21, 63/23):

* čl. 58 st. 9: "Strancu kojem je odobren privremeni boravak na osnovu stava (2) ovog člana, a koji ne
  posjeduje važeći putni dokument, izdaje se potvrda o identitetu."
* The bylaw under čl. 104 st. 1, Pravilnik o ulasku i boravku stranaca (Službeni glasnik BiH 25/16, 83/22,
  57/24) čl. 34 st. 3, says the same ("Strancu koji ne posjeduje važeću putnu ispravu, a kojem je odobren
  privremeni boravak iz humanitarnih razloga iz člana 58. stava (2) Zakona izdaje se potvrda o identitetu")
  and makes it a document of its own, with a form. No other article of either act issues one.
* čl. 94 st. 1: "Strancu kojem je odobren stalni boravak nadležni organ … izdaje ličnu kartu za stranca."
* čl. 93 st. 2: approval of permanent residence ends the temporary one.

**The situation exists.** čl. 6 tač. b defines a stateless person by the present: a foreigner no state
regards as its national. One who got permanent residence after five years on, say, family reunification,
with a valid passport (čl. 79 st. 1 tač. a and b), and then lost the nationality, is stateless with permanent
residence and never fell under čl. 58 st. 2. (čl. 96 st. 3 does not let the residence be revoked for want of a passport.)

**Earlier certificates.** A person who once had residence under čl. 58 st. 2 without a travel document may
still have the certificate, or a copy: nothing read says that it must be returned. The model counts that as
possible, so for such a person the duty can be met; the witness is a person who never had one.

**Reading.** 'Potvrda o identitetu' is taken as the document of that name in čl. 58 st. 9, the law under which
the rulebook was made (its čl. 46 st. 2); the form of the application also asks for "broj potvrde o identitetu"
(the rulebook on the forms, čl. 3 st. 2 tač. i). If the words meant any document proving identity, the
identity card would do and nothing would be impossible (`any_identity_document_meetable`).
-/

namespace BihLaw.Findings.Bih1893CrossCheck

open BihLaw

/-- The kinds of approved residence that matter here (Zakon o strancima čl. 47, 48, 58). -/
inductive Ground where
  /-- temporary residence on humanitarian grounds under čl. 58 st. 2 -/
  | humanitarian58_2
  /-- temporary residence on any other ground (čl. 48, čl. 58 st. 1 and 3, …) -/
  | otherTemporary
  /-- permanent residence (čl. 79, 81) -/
  | permanent
  deriving DecidableEq

/-- One approved residence. -/
structure Residence where
  ground : Ground
  /-- the foreigner has a valid travel document during it ('posjeduje važeći putni dokument') -/
  travelDocument : Bool

/-- An application for the travel document of čl. 5 of the rulebook. -/
structure Application where
  /-- no state regards the applicant as its national (Zakon o strancima čl. 6 tač. b) -/
  stateless : Bool
  /-- the approved residence at the time of the application, if any -/
  current : Option Residence
  /-- approved residences before it -/
  earlier : List Residence

/-- What is enclosed with the application. -/
structure Enclosures where
  /-- a certified photocopy of the certificate of identity -/
  certificateCopy : Bool
  /-- a certified photocopy of the identity card for foreigners -/
  identityCardCopy : Bool

/-- čl. 58 st. 9: temporary residence under st. 2 **and** no valid travel document. -/
def IssuesCertificate (r : Residence) : Prop :=
  r.ground = .humanitarian58_2 ∧ r.travelDocument = false

/-- The applicant has, or once had, a certificate that can be copied. -/
def CertificateExists (s : Application) : Prop :=
  ∃ r, (s.current = some r ∨ r ∈ s.earlier) ∧ IssuesCertificate r

/-- čl. 94 st. 1: the identity card is issued to a foreigner with permanent residence. -/
def IdentityCardExists (s : Application) : Prop :=
  ∃ r, s.current = some r ∧ r.ground = .permanent

def rulebook : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o putnoj ispravi za lice bez državljanstva",
    gazette := "Službeni glasnik BiH 65/16", article := "čl. 6 st. 1 tač. a" }

/-- čl. 6 st. 1 tač. a with čl. 1 and čl. 5 st. 1: a stateless person with approved residence, temporary
('boravište') or permanent ('prebivalište'), applies. Complying is enclosing the copy, which needs a
certificate to copy (čl. 58 st. 9 of the law). -/
def enclose : Norm Application Enclosures :=
  { source := rulebook
    enacted := 20160910
    scope := fun s => s.stateless = true ∧ s.current.isSome = true
    deontic := .duty fun s c => c.certificateCopy = true ∧ CertificateExists s }

/-- Every stateless person with permanent residence who never had temporary residence under čl. 58 st. 2
without a travel document is a case. -/
theorem impossibleAt_permanent (s : Application) (hs : s.stateless = true) {r : Residence}
    (hc : s.current = some r) (hp : r.ground = .permanent)
    (he : ∀ q ∈ s.earlier, ¬ IssuesCertificate q) : ImpossibleDutyAt enclose s := by
  refine ⟨⟨⟨hs, by rw [hc]; rfl⟩, fun _ h => by cases h⟩, ?_⟩
  rintro c ⟨_, q, hq | hq, hi⟩
  · rw [hc] at hq
    cases hq
    rw [IssuesCertificate, hp] at hi
    exact absurd hi.1 (by decide)
  · exact he q hq hi

/-- The witness: permanent residence after temporary residence on another ground with a passport; the
nationality, and with it the passport, lost since. -/
def witness : Application :=
  { stateless := true
    current := some ⟨.permanent, false⟩
    earlier := [⟨.otherTemporary, true⟩] }

/-- The witness holds an identity card for foreigners, as the claim's situation says. -/
theorem witness_identityCard : IdentityCardExists witness := ⟨_, rfl, rfl⟩

/-- A stateless person with permanent residence, never under čl. 58 st. 2, applies for the travel document.
čl. 6 st. 1 tač. a governs the application (approved residence, 'prebivalište'), and there is no certificate of
identity to copy: the law issues it only under čl. 58 st. 9. No application complies. -/
theorem defect : ImpossibleDuty enclose :=
  ⟨witness, impossibleAt_permanent witness rfl rfl rfl fun q hq h => by
    simp only [witness, List.mem_singleton] at hq
    subst hq
    exact absurd h.1 (by decide)⟩

/-- Control: for an applicant with residence under čl. 58 st. 2 and no travel document the duty can be met. -/
theorem possible_under_58_2 (s : Application) (h : s.current = some ⟨.humanitarian58_2, false⟩) :
    ¬ ImpossibleDutyAt enclose s :=
  fun hi => hi.2 ⟨true, false⟩ ⟨rfl, _, Or.inl h, rfl, rfl⟩

/-- The reading not taken: 'potvrda o identitetu' as any document proving identity, the identity card
included. A person with permanent residence could then comply. -/
def encloseAnyDocument : Norm Application Enclosures :=
  { enclose with
    deontic := .duty fun s c => (c.certificateCopy = true ∧ CertificateExists s) ∨
      (c.identityCardCopy = true ∧ IdentityCardExists s) }

theorem any_identity_document_meetable (s : Application) (h : IdentityCardExists s) :
    ¬ ImpossibleDutyAt encloseAnyDocument s :=
  fun hi => hi.2 ⟨false, true⟩ (Or.inr ⟨rfl, h⟩)

end BihLaw.Findings.Bih1893CrossCheck
