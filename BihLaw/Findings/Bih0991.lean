import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects

/-!
# BIH-0991 (rejected): the study for founding a research institute in Zeničko-dobojski kanton must contain proof that the conditions for its work are met (čl. 21 st. 3)

Zakon o naučnoistraživačkoj djelatnosti (Službene novine Zeničko-dobojskog kantona 11/17, 16/22; the amendments applied in
`corpus/`). Formalized in MH-907.

* Čl. 20 st. 4: "Osnivač naučnoistraživačkog instituta kao ustanove Ministarstvu podnosi zahtjev za osnivanje, uz koji obavezno
  prilaže elaborat o opravdanosti osnivanja." St. 5: that study "obavezno sadrži: podatke o osnivaču, sjedište i naziv,
  strateške ciljeve, opis i preciznu razradu djelatnosti, strateški program naučnih istraživanja, plan organizacijskog razvoja,
  kadrovsku i infrastrukturnu opremljenost i izvore finansiranja i finansijski plan."
* Čl. 21 st. 3: "Elaborat sadrži dokaze o opravdanosti osnivanja naučnoistraživačkog instituta, kao i dokaze da su ispunjeni
  propisani uslovi za osnivanje i rad naučnoistraživačkog instituta." St. 4: "Elaborat se podnosi Ministarstvu sa zahtjevom za
  donošenje rješenja o ispunjenosti uslova za početak rada."
* Čl. 22 st. 3: "Nakon što Skupština Kantona ili Ministarstvo donese odluku kojom se daje saglasnost za osnivanje …, osnivač
  imenuje komisiju matičara", which "a) donosi statut; b) objavljuje konkurs i vrši izbor u naučna i istraživačka zvanja". St. 4:
  after its report the founder adopts the act on founding.
* Čl. 23 st. 1: with the request to check the conditions for starting work the founder submits, among others, "a) odluku … o davanju
  saglasnosti na elaborat", "c) usvojen statut", "d) dokaz da ima najmanje deset zaposlenika …", "e) dokaz da su izvršeni izbori u
  naučna i istraživačka zvanja u skladu s ovim zakonom i statutom". St. 6: the minister's "rješenje o ispunjenosti uslova za
  početak rada".

**Plan or met conditions.** Met conditions: "dokaze da su ispunjeni" is in the perfect, and čl. 20 st. 5 already asks for the plans
separately. The rejection does not weaken the words to a proof of a plan.

**When the proofs are due.** The candidate took them to be due with the request for founding, when the elections cannot have been
held. The act does not say so. It has the study submitted twice: with the request for founding (čl. 20 st. 4), for which čl. 20
st. 5 lists the compulsory contents, without any proof of met conditions; and with the request for the decision on "ispunjenost
uslova za početak rada" (čl. 21 st. 4), the paragraph right after the one that asks for the proofs, in the same words. That
decision is the one of čl. 23 st. 6, asked for after the consent, the statute and the elections. With that submission the
proofs exist, and the duty can be met (`meetable`). Were they due with the request for founding, it could not
(`impossible_if_due_at_founding`): that is what the rejection rests on.
-/

namespace BihLaw.Findings.Bih0991

open BihLaw

/-- An institute to be founded. Days are numbers. -/
structure Project where
  /-- founded as an institution under this act, not as a unit of a higher education institution (čl. 20 st. 1, 2) -/
  asInstitution : Bool
  /-- the day the founder submits the request for founding with the study (čl. 20 st. 4) -/
  foundingRequest : Nat

/-- The course of the founding. -/
structure Course where
  /-- the decision of the Assembly or the Ministry that consents (čl. 22 st. 1) -/
  consent : Nat
  /-- the founder appoints the founding commission (čl. 22 st. 3) -/
  commission : Nat
  /-- the commission has adopted the statute and held the elections to titles (čl. 22 st. 3 tač. a, b) -/
  elections : Nat
  /-- the request for the decision on the conditions for starting work (čl. 21 st. 4, čl. 23 st. 1) -/
  startRequest : Nat
  /-- the day on which the study submitted contains the proofs that the conditions are met -/
  proofs : Nat

/-- What the act makes possible: consent on the request, the commission after the consent, the elections by the commission, the
second request after them, and a proof of the elections only once they are held. -/
def Possible (s : Project) (c : Course) : Prop :=
  s.foundingRequest < c.consent ∧ c.consent < c.commission ∧ c.commission < c.elections ∧ c.elections < c.startRequest ∧
  c.elections ≤ c.proofs

/-- With which submission of the study the proofs of čl. 21 st. 3 are due. -/
inductive Due where
  /-- with the request for the decision on the conditions for starting work (čl. 21 st. 4) -/
  | startOfWork
  /-- with the request for founding (čl. 20 st. 4); not taken -/
  | founding

/-- The day the proofs are due. -/
def Due.day (d : Due) (s : Project) (c : Course) : Nat :=
  match d with
  | .startOfWork => c.startRequest
  | .founding => s.foundingRequest

/-- Čl. 21 st. 3 (quoted above). Condition: an institute founded as an institution under this act. Compliant: a course the act makes
possible in which the study contains the proofs by the day they are due. -/
def proofDuty (d : Due) : Norm Project Course :=
  { source :=
      { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o naučnoistraživačkoj djelatnosti",
        gazette := "Službene novine Zeničko-dobojskog kantona 11/17, 16/22", article := "čl. 21 st. 3" }
    scope := fun s => s.asInstitution = true
    deontic := .duty fun s c => Possible s c ∧ c.proofs ≤ d.day s c }

/-- The duty can be met for every institute: the consent, the commission and the elections follow the request for founding, and the
study goes in with the proofs at the request of čl. 21 st. 4. The rejection of BIH-0991. -/
theorem meetable : ¬ ImpossibleDuty (proofDuty .startOfWork) := by
  refine not_impossibleDuty_of_meetable rfl fun s _ =>
    ⟨⟨s.foundingRequest + 1, s.foundingRequest + 2, s.foundingRequest + 3, s.foundingRequest + 4, s.foundingRequest + 4⟩, ?_⟩
  simp only [Possible, Due.day]
  omega

/-- The duty governs a project (the theorem above is not vacuous). -/
theorem governs : (proofDuty .startOfWork).applies ⟨true, 1⟩ := Norm.applies_of_no_exceptions rfl rfl

/-- The candidate's reading, not taken: with the proofs due at the request for founding, the duty is impossible. -/
theorem impossible_if_due_at_founding : ImpossibleDuty (proofDuty .founding) := by
  refine (impossibleDuty_iff rfl).2 ⟨⟨true, 1⟩, Norm.applies_of_no_exceptions rfl rfl, ?_⟩
  intro c h
  simp only [Possible, Due.day] at h
  omega

end BihLaw.Findings.Bih0991
