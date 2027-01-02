import BihLaw.Defects

/-!
# BIH-2718: a guardian who applies for the governing board must prove the resident's placement by one of two documents, and has neither (FBiH decree 95/22 čl. 18 st. 4, 5)

Formalized in MH-3079. Decree: 95/22. Laws: ZUSZ (64/22); law on the basics of social protection ("ZOSZ", 36/99 to 16/23).

* Decree čl. 18 st. 4: who applies 'iz reda zakonskih zastupnika korisnika koji se nalaze na smještaju' must enclose 'i dokaz da se to lice nalazi na smještaju, te da je on njegov zakonski zastupnik'.
* Decree čl. 18 st. 5: 'Kao dokument kojim se dokazuje da se lice nalazi na smještaju prilaže se rješenje nadležnog centra za socijalni rad, odnosno opštinske službe socijalne zaštite kojim je to lice upućeno na
  smještaj … ili ugovor o smještaju koji je zakonski zastupnik sklopio s federalnom ustanovom'. No third document is named.
* ZUSZ čl. 46 st. 2: one member of the board comes from the legal representatives of the residents. Čl. 3 tač. g: a child's parent or the guardian.
* ZUSZ čl. 67 st. 1: the cost is borne by 'fizička ili pravna lica koja su … pristala snositi troškove smještaja što se reguliše pojedinačnim ugovorom između tog lica i federalne ustanove'.
* ZUSZ čl. 38 st. 1: a resident sent by the guardianship authority has priority over 'druge podnosioce zahtjeva za smještaj'. Čl. 67 st. 2 has its own contract for a placement 'na zahtjev organa starateljstva'.
* ZOSZ čl. 42 st. 1: 'O smještaju u ustanove odlučuje centar za socijalni rad na čijem području lice ima prebivalište'. ZUSZ čl. 86 st. 1: what ZUSZ does not regulate follows ZOSZ.

**The reading it rests on** (`centreAlways`). ZUSZ does not say who decides on a placement asked for by somebody other than the guardianship authority. If ZOSZ čl. 42 fills that place, the centre decides in every case, its
decision exists, and the duty can be met (`no_defect_if_centre_always`). ZOSZ čl. 45 st. 2 and 3 point that way: also where somebody takes over the cost by contract, the contract regulates the relation of the centre and
the institution. ZUSZ čl. 38 st. 1 and 67 st. 1, 2 point the other way: they set residents the authority sent apart from others. No words decide.

The guardian's consent to the placement (ZUSZ čl. 27 st. 3) is no contract. That a payer's contract would also do is not what st. 5 says; if it did, the duty could be met (`no_defect_if_payers_contract_counts`).
-/

namespace BihLaw.Findings.Bih2718

/-- Who concluded the contract on the placement with the institution. -/
inductive Party where
  | legalRepresentative
  | otherPayer
  | nobody
  deriving DecidableEq, Repr

/-- An applicant for a governing board and the person they represent. -/
structure Applicant where
  /-- applies from the ranks of the legal representatives of the residents -/
  asRepresentative : Bool
  /-- the person represented is placed in the institution -/
  resident : Bool
  /-- the guardianship authority (the centre, the municipal service) sent the person -/
  sent : Bool
  contract : Party

/-- What the applicant encloses as proof of the placement. -/
inductive Enclosed where
  | centresDecision
  | contract
  | otherDocument
  | nothing
  deriving DecidableEq, Repr

def decreeSource : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Uredba o postupku dokazivanja ispunjenosti opštih i posebnih uslova za imenovanje u tijela uprave, nadzora i rukovodstva u federalnim ustanovama socijalne zaštite",
    gazette := "Službene novine Federacije BiH 95/22", article := "čl. 18 st. 4, 5" }

/-- Decree čl. 18 st. 4, 5 (quoted above). Conditions: an applicant as legal representative of a resident. Complying: the centre's decision, which exists if the authority sent the person or (`centreAlways`) the centre
decides on every placement, or the contract the legal representative concluded (`payersToo`: or the payer). -/
def prove (centreAlways payersToo : Prop) : Norm Applicant Enclosed :=
  { source := decreeSource
    scope := fun s => s.asRepresentative = true ∧ s.resident = true
    deontic := .duty fun s c =>
      (c = .centresDecision ∧ (s.sent = true ∨ centreAlways)) ∨
      (c = .contract ∧ (s.contract = .legalRepresentative ∨ (payersToo ∧ s.contract = .otherPayer))) }

def witness : Applicant := { asRepresentative := true, resident := true, sent := false, contract := .otherPayer }

/-- The witness in words: an adult resident was not sent by a centre; the resident's brother pays and concluded the contract. The guardian, another relative, applies for the board. There is no decision that sent the
resident and no contract the guardian concluded, and the decree accepts nothing else. -/
theorem defect : ImpossibleDuty (prove False False) := by
  refine ⟨witness, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ?_⟩
  intro c h
  rcases h with ⟨_, h | h⟩ | ⟨_, h | h⟩
  · exact Bool.noConfusion h
  · exact h
  · exact Party.noConfusion h
  · exact h.1

/-! ## Controls -/

/-- The other reading: the centre decides on every placement (ZOSZ čl. 42 st. 1), so its decision can be enclosed. -/
theorem no_defect_if_centre_always : ¬ ImpossibleDuty (prove True False) :=
  not_impossibleDuty_of_meetable (n := prove True False) rfl fun _ _ => ⟨.centresDecision, Or.inl ⟨rfl, Or.inr trivial⟩⟩

/-- If the contract of whoever pays counted, every resident with a decision or a contract could be proved. -/
theorem no_defect_if_payers_contract_counts (s : Applicant) (h : s.sent = true ∨ s.contract ≠ .nobody) :
    ¬ ImpossibleDutyAt (prove False True) s := by
  intro ⟨_, hu⟩
  cases h with
  | inl h => exact hu .centresDecision (Or.inl ⟨rfl, Or.inl h⟩)
  | inr h =>
    cases hc : s.contract with
    | legalRepresentative => exact hu .contract (Or.inr ⟨rfl, Or.inl hc⟩)
    | otherPayer => exact hu .contract (Or.inr ⟨rfl, Or.inr ⟨trivial, hc⟩⟩)
    | nobody => exact h hc

end BihLaw.Findings.Bih2718
