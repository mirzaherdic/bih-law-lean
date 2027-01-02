import BihLaw.Defeasible

/-!
# BIH-4479, cross-check (MH-3974)

Second formalization, from the claim and the corpus text (`docs/method/cross-check.md`). Seen before it was written: the method module
`docs/method/conflicts--lists-of-documents.md`, which says that the first session proved the finding once and advises the registers of births for the
witness. Read: the cantonal law čl. 1 to 55; the whole Naputak; FBiH Zakon o upravnom postupku čl. 1 to 3, 134, 135, 158, 169, 170; Zakon o matičnim
knjigama čl. 1 to 8, 68; on the other records the state Zakon o prebivalištu i boravištu čl. 11 and the tax administration's Pravilnik on certificates čl. 1, 2, 4.

**Readings.**

* *'Prilaže se'* (Naputak čl. 5 st. 2, 13 st. 3, 16 st. 2) and 'dokumentacija koju je korisnik dužan dostaviti' (čl. 6 st. 2) put the papers on the
  applicant, in the original or a certified copy (čl. 3 st. 1). Where the centre gets a paper itself the Naputak says so: 'potvrda koju nadležni
  centar izdaje po službenoj dužnosti' (čl. 5 st. 2 tač. e), 'nadležni Centar ostalu dokumentaciju preuzima iz predmeta' (čl. 17 st. 1). An inference;
  `no_collision_if_centre_may_obtain` proves the other reading.
* *The procedure law binds the centre*: čl. 1 st. 3 (institutions with public powers) and the cantonal law čl. 38. A canton may only add rules that
  conform to it (čl. 1 st. 2); only a federal law may depart from it (čl. 2, 3). Neither the Naputak nor čl. 18 st. 1 of the cantonal law, which has the user
  deliver the proofs each September, is a federal law.
* *'Službena evidencija'* is a record established by law or another regulation (čl. 169 st. 4). The registers of births are 'osnovne službene
  evidencije' kept by the municipal administration (Zakon o matičnim knjigama čl. 2, 7). Residence and contributions are in such records too, by the two
  acts named above; that the fact in question is on record stays a condition.
-/

namespace BihLaw.Findings.Bih4479CrossCheck

inductive Request where
  /-- supplement for the third and each later child, first request (čl. 5) -/
  | supplement
  /-- its continuation, each September (čl. 6) -/
  | continuation
  /-- compensation instead of pay, private employer (čl. 13) -/
  | compensation
  /-- support of a mother who is not employed (čl. 16) -/
  | support
  deriving DecidableEq

inductive Paper where
  | birthCertificate
  | residence
  | healthInsurance
  | contributions
  /-- confirmation of a bank on an account: no public record -/
  | bank
  /-- confirmation that the child is not in care, issued by the centre itself -/
  | notInCare
  deriving DecidableEq

structure Situation where
  request : Request
  paper : Paper
  /-- an article of the Naputak frees the applicant from this paper (čl. 3 st. 2, 5 st. 5, 6 st. 3 and 4, 15 st. 3, 17 st. 1) -/
  excused : Bool
  /-- an administrative body or an institution with public powers keeps an official record of the fact -/
  onRecord : Bool
  deriving DecidableEq

/-- What the centre does about the paper. -/
structure Conduct where
  requiresFromParty : Bool
  obtainsItself : Bool
  deriving DecidableEq

/-- The papers of the lists that the applicant is to enclose. -/
def Enclosed : Request → Paper → Prop
  | .supplement, p => p = .birthCertificate ∨ p = .residence ∨ p = .bank
  | .continuation, p => p = .residence ∨ p = .healthInsurance
  | .compensation, p => p = .residence ∨ p = .contributions ∨ p = .bank
  | .support, p => p = .birthCertificate ∨ p = .residence ∨ p = .bank

/-- The paper is a certificate or another public document on a fact (not a bank's confirmation). -/
def PublicDocument (p : Paper) : Prop := p ≠ .bank

def naputak : Source where
  jurisdiction := .canton "Zapadnohercegovački"
  rank := .bylaw
  act := "Naputak o postupku ostvarivanja prava iz Zakona o zaštiti obitelji s djecom"
  gazette := "Narodne novine Županije Zapadnohercegovačke 24/22, 16/23"
  article := "čl. 5 st. 2 tač. a, c; čl. 6 st. 2 tač. a; čl. 13 st. 3 tač. d; čl. 16 st. 2 tač. c"

def zup : Source where
  jurisdiction := .fbih
  rank := .law
  act := "Zakon o upravnom postupku"
  gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22"
  article := "čl. 158 st. 4"

def registers : Source where
  jurisdiction := .fbih
  rank := .law
  act := "Zakon o matičnim knjigama"
  gazette := "Službene novine Federacije BiH 37/12, 80/14, 96/16 (presuda Ustavnog suda FBiH U-8/16)"
  article := "čl. 6 st. 3"

/-- Čl. 16 st. 2: 'Uz zahtjev iz stavka (1) ovog članka prilaže se sljedeće: … c) izvod iz matične knjige rođenih za dijete'; likewise čl. 5 st. 2
(a 'izvod iz matične knjige rođenih', c 'dokaz o prebivalištu'), čl. 6 st. 2 (a 'potvrde o prebivalištu', d 'potvrda od ZZO ŽZH') and čl. 13
st. 3 (d 'uvjerenje porezne uprave o uplaćenim doprinosima', f residence). The centre requires the paper from the applicant. -/
def enclose : Norm Situation Conduct where
  source := naputak
  scope := fun s => Enclosed s.request s.paper ∧ s.excused = false
  deontic := .duty fun _ c => c.requiresFromParty = true

/-- Čl. 158 st. 4: 'ne smije se od stranaka zahtijevati da pribavljaju uvjerenja i druge javne isprave o činjenicama o kojima organi uprave i
institucije iz člana (1) stav (3) ovog zakona vode službene evidencije. Podaci o tim činjenicama pribavljaju se po službenoj dužnosti.' Čl. 2 and 3
make it give way to a special federal law. -/
def exOfficio : Norm Situation Conduct where
  source := zup
  scope := fun s => PublicDocument s.paper ∧ s.onRecord = true
  yields := fun src => src.jurisdiction = .fbih ∧ src.rank = .law
  deontic := .duty fun _ c => c.requiresFromParty = false ∧ c.obtainsItself = true

/-- Čl. 6 st. 3: bodies deciding on rights of citizens 'dužni su dokaz o tim činjenicama i podacima pribaviti po službenoj dužnosti od organa uprave
općine i grada nadležnog za matične knjige'. -/
def fromRegisters : Norm Situation Conduct where
  source := registers
  scope := fun s => s.paper = .birthCertificate ∧ s.onRecord = true
  deontic := .duty fun _ c => c.obtainsItself = true

theorem unsettled : ¬ Settled enclose exOfficio ∧ ¬ Settled exOfficio enclose :=
  unsettled_of_order_ne (fun h => by cases h) id (fun h => by cases h.1)

/-- A mother who is not employed asks for the support; her child is entered in the register of births. -/
def witness : Situation := ⟨.support, .birthCertificate, false, true⟩

/-- The Naputak has the centre require the extract from her; the procedure law forbids that and has the centre obtain it. -/
theorem conflict : GenuineConflict enclose exOfficio := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨(fun h => by cases h), rfl⟩, ?_⟩, unsettled⟩
  intro c ⟨h1, h2⟩
  have h3 : c.requiresFromParty = true := h1
  rw [h2.1] at h3
  cases h3

/-- The same for every public document of the lists on a fact in an official record: residence, insurance, contributions. -/
theorem conflict_each {s : Situation} (hl : Enclosed s.request s.paper) (he : s.excused = false)
    (hp : PublicDocument s.paper) (hr : s.onRecord = true) : GenuineConflictAt enclose exOfficio s := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl ⟨hl, he⟩, Norm.applies_of_no_exceptions rfl ⟨hp, hr⟩, ?_⟩, unsettled⟩
  intro c ⟨h1, h2⟩
  have h3 : c.requiresFromParty = true := h1
  rw [h2.1] at h3
  cases h3

/-! ## Controls -/

/-- The law on registers alone orders the centre to obtain the extract and does not forbid asking for it, so it does not collide by itself. -/
theorem registers_alone (s : Situation) : ¬ Collide enclose fromRegisters s :=
  fun h => h.2.2 ⟨true, true⟩ ⟨rfl, rfl⟩

/-- A bank's confirmation is no public document: nothing collides. -/
theorem no_collision_bank {s : Situation} (h : s.paper = .bank) : ¬ Collide enclose exOfficio s :=
  fun hc => hc.2.1.1.1 h

/-- Nor does a paper on a fact in no official record. -/
theorem no_collision_off_record {s : Situation} (h : s.onRecord = false) : ¬ Collide enclose exOfficio s := by
  intro hc
  have h' : s.onRecord = true := hc.2.1.1.2
  rw [h] at h'
  cases h'

/-- If 'prilaže se' only meant that the paper must be in the file, whoever gets it, the centre could obtain it and honour both. -/
theorem no_collision_if_centre_may_obtain (s : Situation) :
    ¬ Collide { enclose with deontic := .duty fun _ c => c.requiresFromParty = true ∨ c.obtainsItself = true } exOfficio s :=
  fun h => h.2.2 ⟨false, true⟩ ⟨Or.inr rfl, rfl, rfl⟩

end BihLaw.Findings.Bih4479CrossCheck
