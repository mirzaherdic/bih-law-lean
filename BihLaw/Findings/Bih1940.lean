import BihLaw.Defects

/-!
# BIH-1940 (rejected): proof of refugee status among the papers of a stateless applicant for naturalisation (FBiH citizenship rulebook 85/16 čl. 27 st. 1 tač. e)

Formalized in MH-1401. Rulebook (85/16, 38/22, 26/25); FBiH Zakon o državljanstvu ("law", 34/16); state Zakon o strancima (88/15, 34/21, 63/23) and Zakon o azilu.

* Rulebook čl. 27 st. 1: 'Za sticanje državljanstva Federacije na osnovu člana 11. Zakona (lica bez državljanstva i lica koja imaju priznat status izbjeglice), stranka je
  dužna uz zahtjev priložiti sljedeće dokaze: … d) potvrda o identitetu podnosioca zahtjeva koju je izdalo Ministarstvo sigurnosti – Služba za poslove sa strancima;
  e) dokaz o statusu izbjeglice izdat od nadležnog organa; …'.
* Law čl. 11 st. 1 takes either group: 'u statusu lica bez državljanstva ili izbjeglice'.

**Two readings.** One list for two groups can mean that every applicant encloses everything (`cumulative`), or that a paper which attests the status of one group is
enclosed by that group (`byGroup`). The words of st. 1 do not say which. The candidate took the first.

**Why the second is the text's own.**

* Tač. d and e are the papers of the two groups. The certificate of identity goes to an alien with temporary residence on humanitarian grounds who has no travel
  document (aliens law čl. 58 st. 9, with st. 2 tač. c 'licu bez državljanstva'). A recognised refugee gets the refugee card from the Ministry (asylum law čl. 71 st. 1, 73
  st. 3) and proves the status with it (čl. 73 st. 5). The FBiH instruction on registers sorts them alike: 'izbjeglički karton … ili potvrda identiteta za lice
  bez državljanstva' (tačka 85).
* Read cumulatively, the list would shut out not only the stateless person who is no refugee but also the refugee who has only the refugee card
  (`cumulative_shuts_out_both`). A list written for two groups is not read so that the ordinary member of neither can meet it.
* St. 3 of the article ties each status to its group: 'prije priznavanja izbjegličkog statusa ili privremenog boravka iz humanitarnih razloga za lice bez državljanstva'.
* St. 5 has the Ministry check that the child 'ima status izbjeglice ili odobren boravak'. If st. 4 asked every child for proof of refugee status, the second half would be
  idle.
* The decision is taken on the conditions of the law and the proofs (čl. 59 st. 1), and names as its ground 'lica bez državljanstva i lica koja imaju status izbjeglice' (st. 3).

On that reading every applicant can comply (`not_impossible`).

**What speaks for the first reading.** The drafter wrote 'osim ako' in tač. c and not in tač. e, and elsewhere sorted the proofs by group (čl. 28 st. 1). On it the duty is
impossible (`impossible_if_cumulative`). A service that refused a stateless person for want of tač. e would break čl. 11 of the law.

**Not claimed.** Who receives a certificate of identity is taken from the aliens law; the bylaw on its issue is not in the corpus. The refusal of the first reading does not
depend on it alone.
-/

namespace BihLaw.Findings.Bih1940

open BihLaw

/-- The two groups of law čl. 11 st. 1. A person may belong to both. -/
structure Applicant where
  stateless : Bool
  refugee : Bool
  /-- holds the certificate of identity of aliens law čl. 58 st. 9 -/
  hasIdentityCertificate : Bool
  deriving DecidableEq, Repr

/-- The papers enclosed; the others of the list are open to both groups and left out. -/
structure Papers where
  identityCertificate : Bool
  refugeeProof : Bool
  deriving DecidableEq, Repr

inductive Reading where
  | cumulative
  | byGroup
  deriving DecidableEq, Repr

def rulebook : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o postupku, dokaznim sredstvima i načinu upisa državljanstva Federacije Bosne i Hercegovine u matičnu knjigu rođenih i matičnu knjigu državljana",
    gazette := "Službene novine Federacije BiH 85/16, 38/22, 26/25", article := "čl. 27 st. 1" }

/-- What can be enclosed: the certificate by its holder, proof of refugee status by a refugee (asylum law čl. 71 st. 1). -/
def Obtainable (a : Applicant) (p : Papers) : Prop :=
  (p.identityCertificate = true → a.hasIdentityCertificate = true) ∧ (p.refugeeProof = true → a.refugee = true)

/-- What the list asks for. By group: the certificate from its holders, proof of refugee status from refugees. -/
def Asked (r : Reading) (a : Applicant) (p : Papers) : Prop :=
  match r with
  | .cumulative => p.identityCertificate = true ∧ p.refugeeProof = true
  | .byGroup => (a.hasIdentityCertificate = true → p.identityCertificate = true) ∧ (a.refugee = true → p.refugeeProof = true)

/-- Rulebook čl. 27 st. 1 (quoted above). Condition: an applicant under law čl. 11 st. 1. -/
def encloseProofs (r : Reading) : Norm Applicant Papers :=
  { source := rulebook
    enacted := 20161029
    scope := fun a => a.stateless = true ∨ a.refugee = true
    deontic := .duty fun a p => Asked r a p ∧ Obtainable a p }

/-- **The rejection**: with each status paper asked of its own group, every applicant can comply. -/
theorem not_impossible : ¬ ImpossibleDuty (encloseProofs .byGroup) :=
  not_impossibleDuty_of_meetable rfl fun a _ =>
    ⟨⟨a.hasIdentityCertificate, a.refugee⟩, ⟨fun h => h, fun h => h⟩, ⟨fun h => h, fun h => h⟩⟩

/-- The candidate's person: stateless, no refugee, with the certificate. -/
def statelessOnly : Applicant := ⟨true, false, true⟩

/-- A recognised refugee with a citizenship, who has the refugee card and no certificate. -/
def refugeeOnly : Applicant := ⟨false, true, false⟩

theorem impossible_if_cumulative : ImpossibleDuty (encloseProofs .cumulative) :=
  (impossibleDuty_iff rfl).2 ⟨statelessOnly, Norm.applies_of_no_exceptions rfl (Or.inl rfl),
    fun _ h => Bool.noConfusion (h.2.2 h.1.2)⟩

/-- The cumulative reading shuts out the ordinary member of either group. -/
theorem cumulative_shuts_out_both :
    ImpossibleDutyAt (encloseProofs .cumulative) statelessOnly ∧ ImpossibleDutyAt (encloseProofs .cumulative) refugeeOnly :=
  ⟨⟨Norm.applies_of_no_exceptions rfl (Or.inl rfl), fun _ h => Bool.noConfusion (h.2.2 h.1.2)⟩,
   ⟨Norm.applies_of_no_exceptions rfl (Or.inr rfl), fun _ h => Bool.noConfusion (h.2.1 h.1.1)⟩⟩

end BihLaw.Findings.Bih1940
