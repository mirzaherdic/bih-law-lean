import BihLaw.Defeasible

/-!
# BIH-2315, cross-check (MH-2151)

Second formalization, written without reading `BihLaw.Findings.Bih2315` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2151 and the text in `corpus/`.

**The canton's fee law** (Zakon o upravnim pristojbama ŽZH). Čl. 9 st. 2: "Kao dokaz o svom statusu koji je utvrđen kao temelj za
oslobađanje od plaćanja pristojbe, pristojbeni obveznik je dužan tijelu koje vodi postupak dati na uvid odgovarajuću
dokumentaciju ili javnu ispravu kojom dokazuje svoj status iz stavka (1) ovog članka." St. 1 tač. g: "osobe kojim je rješenjem
mjerodavnog tijela priznato svojstvo člana obitelji poginulih, umrlih ili nestalih branitelja".

**The federal law** (Zakon o upravnom postupku). Čl. 158 st. 4: "Prilikom rješavanja u upravnom postupku ne smije se od stranaka
zahtijevati da pribavljaju uvjerenja i druge javne isprave o činjenicama o kojima organi uprave i institucije iz člana (1)
stav (3) ovog zakona vode službene evidencije. Podaci o tim činjenicama pribavljaju se po službenoj dužnosti." Čl. 134 st. 3: the
same for records of another body. Čl. 164 st. 2: where rights are acquired or lost and the facts have probably changed, or
special provisions ask for separate proof, the official asks the party for special evidence or obtains it.

**The records.** Zakon o pravima branilaca i članova njihovih porodica čl. 40 st. 1: "Prvostepeni organ vodi kompletnu evidenciju
o korisnicima i izvršenim isplatama". The first-instance body is the municipal service (čl. 38), an administrative body. A
family member who receives a benefit under that law is in it. An official record is one established by a law (ZUP čl. 169 st. 4).

**Reading: whose conduct.** Čl. 9 st. 2 binds the party, čl. 158 st. 4 forbids to *require* of the party. Both decide one thing: how
the status is proved in the procedure. Čl. 9 st. 2 makes the party's document a requirement; čl. 158 st. 4 forbids that requirement
and puts the task on the body. The conduct is therefore how the procedure is run, not whether the party happens to hand over a
paper of its own accord: a volunteered paper would not take away the duty čl. 9 st. 2 imposes.

**What is left out of the conflict.** 'Pribavljaju': a party who already holds the document obtains nothing by showing it, so čl.
158 st. 4 governs only where the document has yet to be obtained. 'Odgovarajuću dokumentaciju ili': where a paper that is no public
document proves the status, čl. 9 st. 2 can be met without one, so čl. 158 st. 4 does not reach it. The status of tač. g rests on
a decision of an authority, proved by that decision or a certificate, both public documents.

**Priority clauses.** ZUP čl. 1 st. 2: a canton's supplementary rules 'moraju biti sukladna ovom zakonu'; čl. 2: only a special
*federal* law may depart. The 'special provisions' of čl. 164 st. 2 concern facts to be proved separately; encoded as an exception.
-/

namespace BihLaw.Findings.Bih2315CrossCheck

open BihLaw

/-- A party claims exemption from the fee by its status in a procedure in Zapadnohercegovački kanton. -/
structure Situation where
  /-- a cantonal administrative body, or a person given public powers by a cantonal law (fee law čl. 1; ZUP čl. 1) -/
  cantonalBody : Bool
  /-- the body decides in an administrative procedure (ZUP čl. 1, 158 st. 4) -/
  administrativeProcedure : Bool
  /-- the party claims the exemption for a status of čl. 9 st. 1 -/
  claimsStatusExemption : Bool
  /-- administrative bodies or institutions with public powers keep an official record of the status -/
  statusInOfficialRecord : Bool
  /-- only a certificate or another public document proves the status -/
  onlyPublicDocumentProves : Bool
  /-- the party has the document at hand -/
  partyHoldsDocument : Bool
  /-- the facts have probably changed since, or a special provision asks for separate proof (ZUP čl. 164 st. 2) -/
  separateProofNeeded : Bool
  deriving DecidableEq, Repr

/-- How the status is proved in the procedure. -/
structure Conduct where
  /-- the party is required to produce the document -/
  requiredOfParty : Bool
  /-- the body obtains the data from the record itself -/
  obtainedExOfficio : Bool
  deriving DecidableEq, Repr

/-- Fee law čl. 9 st. 2 with st. 1 and čl. 1: the party claiming the exemption is required to show the document. -/
def feeLaw : Duty Situation Conduct where
  source :=
    { jurisdiction := .canton "Zapadnohercegovački", rank := .law
      act := "Zakon o upravnim pristojbama s Tarifom upravnih pristojbi Županije Zapadnohercegovačke"
      gazette := "Narodne novine Županije Zapadnohercegovačke 8/14, 25/19, 29/21, 23/25"
      article := "čl. 9 st. 2" }
  applies s := s.cantonalBody = true ∧ s.claimsStatusExemption = true
  compliant _ c := c.requiredOfParty = true

def zup (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku"
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article }

/-- ZUP čl. 158 st. 4 with čl. 1 and 134 st. 3: a public document on a recorded fact, which the party would have to obtain, may not
be required of it; the body obtains the data. Exception: čl. 164 st. 2. -/
def procedureLaw : Norm Situation Conduct where
  source := zup "čl. 158 st. 4"
  scope s := s.cantonalBody = true ∧ s.administrativeProcedure = true ∧ s.statusInOfficialRecord = true ∧
    s.claimsStatusExemption = true ∧ s.onlyPublicDocumentProves = true ∧ s.partyHoldsDocument = false
  exceptions := [{ source := zup "čl. 164 st. 2", holds := fun s => s.separateProofNeeded = true }]
  deontic := .duty fun _ c => c.requiredOfParty = false ∧ c.obtainedExOfficio = true

def witness : Situation :=
  { cantonalBody := true, administrativeProcedure := true, claimsStatusExemption := true, statusInOfficialRecord := true
    onlyPublicDocumentProves := true, partyHoldsDocument := false, separateProofNeeded := false }

/-- The widow of a killed defender, recognised by a decision and receiving the family benefit, asks a ministry of the canton for a
decision and claims the exemption of čl. 9 st. 1 tač. g. She no longer has the decision. The municipal service has her in its
record of beneficiaries. The canton's law requires her to show a document she would have to obtain; the federal law forbids to
require it and has the ministry obtain the data. Two legal orders, and no clause by which either yields. -/
theorem conflict : GenuineConflict feeLaw.toNorm procedureLaw := by
  refine ⟨witness, ⟨?_, ⟨?_, ?_⟩, ?_⟩, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · exact Norm.applies_of_no_exceptions rfl (by simp [Duty.toNorm, feeLaw, witness])
  · simp [procedureLaw, witness]
  · simp [procedureLaw, witness]
  · intro c ⟨ha, hb, _⟩
    have h : c.requiredOfParty = true := ha
    rw [h] at hb
    cases hb

/-- Control: a party who already holds the document obtains nothing by showing it; nothing collides. -/
theorem no_collision_when_held (s : Situation) (h : s.partyHoldsDocument = true) :
    ¬ Collide feeLaw.toNorm procedureLaw s := by
  intro hc
  have h' : s.partyHoldsDocument = false := hc.2.1.1.2.2.2.2.2
  rw [h] at h'; cases h'

end BihLaw.Findings.Bih2315CrossCheck
