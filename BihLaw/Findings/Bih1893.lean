import BihLaw.Defects

/-!
# BIH-1893: certificate of identity enclosed with every application for a stateless person's travel document (state rulebook 65/16 čl. 6 st. 1 tač. a), also by a person to whom the aliens law gives none

Formalized in MH-1390.

* Rulebook (65/16) čl. 6 st. 1: 'Uz zahtjev za izdavanje putne isprave prilažu se sljedeći dokumenti: a) ovjerena fotokopija potvrde o identitetu,
  b) dokaz o plaćenoj cijeni putne isprave.' Čl. 7 st. 1 tač. a refuses the applicant who does not deliver them. Čl. 5 st. 1: the applicant is a
  person 'kojem je odobren boravak', at the 'boravištu, odnosno prebivalištu', so holders of temporary and of permanent residence.
* Zakon o strancima (88/15, 34/21, 63/23) čl. 58 st. 9: 'Strancu kojem je odobren privremeni boravak na osnovu stava (2) ovog člana, a koji ne
  posjeduje važeći putni dokument, izdaje se potvrda o identitetu.' St. 2: humanitarian grounds, tač. c 'licu bez državljanstva'.
* Čl. 94 st. 1: 'Strancu kojem je odobren stalni boravak nadležni organ … izdaje ličnu kartu za stranca.' Čl. 93 st. 2: temporary residence ends
  when permanent residence is approved.

**The readings.**
* 'Potvrda o identitetu' is the certificate of čl. 58 st. 9. The aliens law uses the words for that document only (čl. 58 st. 9, 104 st. 1, 142
  st. 1), and the application form asks for its number ('broj potvrde o identitetu', rulebook 41/16 čl. 3 st. 2 tač. i). Read as any public
  document about identity, the duty can be met (`met_on_wide_reading`): the ZUP čl. 162 st. 1 has bodies certify what is in their records, and
  the identity card would do.
* Čl. 104 st. 1 leaves to a bylaw the 'forma, izgled, sadržaj, rok važenja, postupanje prilikom izdavanja potvrde o identitetu', not who receives
  it. That bylaw, the rulebook on entry and residence (25/16, 83/22, 57/24; read in the cross-check, MH-1725), names the same persons as the
  law in čl. 34 st. 3: temporary residence under čl. 58 st. 2, no valid travel document.
* A certificate from an earlier residence is counted in favour of the duty: its copy would do. The rulebook does not say it must be valid.

**The witness exists in law.** Residence on a ground other than čl. 58 st. 2 needs a passport (čl. 49 st. 1 tač. b, 79 st. 1 tač. b). A foreigner
who received it as a citizen of another state and later lost that citizenship is a stateless person with permanent residence (čl. 6 tač. b) who
never had the certificate.
-/

namespace BihLaw.Findings.Bih1893

/-- The approved residence of the applicant. -/
inductive Residence where
  /-- humanitarian grounds of aliens law čl. 58 st. 2 -/
  | humanitarian
  /-- temporary residence on another ground (čl. 48 st. 1, 58 st. 1 and 3) -/
  | otherTemporary
  | permanent
  deriving DecidableEq, Repr

/-- An applicant with approved residence. -/
structure Applicant where
  stateless : Bool
  residence : Residence
  /-- Holds a valid travel document. -/
  validTravelDocument : Bool
  /-- Holds a certificate of identity from an earlier residence under čl. 58 st. 2. -/
  earlierCertificate : Bool
  deriving DecidableEq, Repr

/-- What the applicant encloses. -/
structure Enclosed where
  /-- a certified copy of the certificate of identity -/
  certificateCopy : Bool
  /-- proof that the price is paid -/
  pricePaid : Bool
  deriving DecidableEq, Repr

/-- There is a certificate to copy: one the law issues now (čl. 58 st. 9), or one held from before. -/
def HasCertificate (a : Applicant) : Prop :=
  (a.residence = .humanitarian ∧ a.validTravelDocument = false) ∨ a.earlierCertificate = true

/-- Rulebook čl. 6 st. 1 with čl. 5 st. 1 (quoted above). Conditions encoded: a stateless person; approved residence of any kind is the
situation type. No exception is written. Compliant: both documents are enclosed, and a copy can be enclosed only if there is a certificate. -/
def encloseCertificate : Norm Applicant Enclosed :=
  { source :=
      { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o putnoj ispravi za lice bez državljanstva",
        gazette := "Službeni glasnik BiH 65/16", article := "čl. 6 st. 1 tač. a" }
    enacted := 20160910
    scope := fun a => a.stateless = true
    deontic := .duty fun a c => c.certificateCopy = true ∧ c.pricePaid = true ∧ (c.certificateCopy = true → HasCertificate a) }

/-- The duty cannot be met exactly by the applicants for whom there is no certificate. -/
theorem impossible_iff (a : Applicant) (h : a.stateless = true) :
    ImpossibleDutyAt encloseCertificate a ↔ ¬ HasCertificate a := by
  constructor
  · intro hi hc
    exact hi.2 ⟨true, true⟩ ⟨rfl, rfl, fun _ => hc⟩
  · intro hn
    exact ⟨Norm.applies_of_no_exceptions rfl h, fun _ hc => hn (hc.2.2 hc.1)⟩

/-- Witness: a stateless person with permanent residence who never had residence under čl. 58 st. 2. -/
def witness : Applicant :=
  { stateless := true, residence := .permanent, validTravelDocument := false, earlierCertificate := false }

/-- A foreigner with permanent residence loses the citizenship of the former state, and the passport with it, and applies for the travel document
for stateless persons. The law gives such a person an identity card for foreigners; the certificate of identity goes only to holders of
temporary residence under čl. 58 st. 2. There is nothing to copy and enclose, and the rulebook refuses the application without it. -/
theorem defect : ImpossibleDuty encloseCertificate :=
  ⟨witness, (impossible_iff witness rfl).2 (by simp [HasCertificate, witness])⟩

/-- The same for a stateless person with temporary residence on another ground, such as family reunification. -/
theorem defect_other_temporary (a : Applicant) (hs : a.stateless = true) (hr : a.residence = .otherTemporary)
    (he : a.earlierCertificate = false) : ImpossibleDutyAt encloseCertificate a :=
  (impossible_iff a hs).2 (by simp [HasCertificate, hr, he])

/-- Control: a stateless person with residence under čl. 58 st. 2 and no valid travel document has the certificate and can enclose it. -/
theorem met_if_humanitarian (a : Applicant) (hr : a.residence = .humanitarian) (hv : a.validTravelDocument = false) :
    ¬ ImpossibleDutyAt encloseCertificate a :=
  fun hi => (impossible_iff a hi.1.1).1 hi (Or.inl ⟨hr, hv⟩)

/-- The reading not taken: any public document about identity will do, and every applicant can obtain one. -/
def encloseAnyProof : Norm Applicant Enclosed :=
  { encloseCertificate with deontic := .duty fun _ c => c.certificateCopy = true ∧ c.pricePaid = true }

theorem met_on_wide_reading : ¬ ImpossibleDuty encloseAnyProof :=
  not_impossibleDuty_of_meetable rfl fun _ _ => ⟨⟨true, true⟩, rfl, rfl⟩

end BihLaw.Findings.Bih1893
