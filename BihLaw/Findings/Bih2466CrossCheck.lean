import BihLaw.Defeasible

/-!
# BIH-2466, second formalization (MH-2283)

Written from the claim and the articles alone. Where neither the damage nor its amount is disputed and the staff member of the Indirect
Taxation Authority admits liability, the director orders them to pay (rulebook čl. 91 st. 1), and the business services unit "izvršit će
naplatu … obustavom od ostvarene neto mjesečne plate" (st. 2). Zakon o radu u institucijama BiH čl. 51: the employer cannot, "bez
saglasnosti zaposlenika ili konačne odluke nadležnog suda", collect its claim by withholding pay.

What carries the result:

* **A bylaw against a law**: `unsettled_of_rank_ne`.
* **Admitting liability is not consenting to the withholding.** Čl. 91 asks for the admission only. The same rulebook knows the consent as
  a separate act: čl. 101 st. 1 tač. b, "potpiše suglasnost za dobrovoljno namirenje iznosa naknade štete putem administrativne zabrane na
  platu". An inference: if the admission were the consent, nothing would collide (`no_conflict_if_admission_is_consent`).
* **The director's decision is not a court's.**
* The person is an employee (Zakon o Upravi za indirektno oporezivanje čl. 34 st. 4). That law sets nothing else on collecting: its čl. 64
  st. 2 leaves only "postupak za utvrđivanje materijalne odgovornosti" to the rulebook.
-/

namespace BihLaw.Findings.Bih2466CrossCheck

/-- Zakon o Upravi za indirektno oporezivanje čl. 34 st. 1: "Zaposleni u UIO su državni službenici i zaposlenici". -/
inductive Staff where
  | civilServant
  | employee
  deriving Repr, DecidableEq

/-- The Authority has a claim for damage against a staff member. -/
structure Situation where
  staff : Staff
  /-- Neither the damage nor the amount is disputed (čl. 91 st. 1). -/
  undisputed : Bool
  admitsLiability : Bool
  /-- The director's decision orders the staff member to pay (čl. 91 st. 1). -/
  directorOrdered : Bool
  /-- The staff member consents to the withholding from the salary. -/
  consentsToWithholding : Bool
  /-- A final decision of the competent court. -/
  courtDecision : Bool
  deriving Repr, DecidableEq

/-- What the Authority, as the employer, does with the salary. -/
inductive Conduct where
  | withhold
  | payInFull
  deriving Repr, DecidableEq

/-- Čl. 91 st. 1: "Kada šteta i iznos naknade štete nisu sporni, a zaposleni priznaje odgovornost za štetu, direktor donosi rješenje kojim
se zaposleni obavezuje da nadoknadi nastalu štetu"; st. 2: the unit "izvršit će naplatu na ime naknade štete obustavom od ostvarene neto
mjesečne plate zaposlenog, u iznosu i na način određen u rješenju". 'Zaposleni': whatever the status (čl. 2 tač. a). -/
def mustWithhold : Norm Situation Conduct :=
  { source :=
      { jurisdiction := .state, rank := .bylaw
        act := "Pravilnik o disciplinskoj i materijalnoj odgovornosti zaposlenih u Upravi za indirektno oporezivanje"
        gazette := "Službeni glasnik BiH 6/20", article := "čl. 91 st. 1; čl. 91 st. 2" }
    enacted := 20200205
    scope := fun s => s.undisputed = true ∧ s.admitsLiability = true ∧ s.directorOrdered = true
    deontic := .duty fun _ c => c = .withhold }

/-- Čl. 51: "Poslodavac ne može, bez saglasnosti zaposlenika ili konačne odluke nadležnog suda, svoje potraživanje prema njemu naplatiti
uskraćivanjem isplate plate ili nekog njenog dijela". The law governs employees who are not civil servants (čl. 1 st. 2 tač. a). Its reach to
civil servants (čl. 1 st. 3) is left out: the result does not need them. -/
def mayNotWithhold : Norm Situation Conduct :=
  { source :=
      { jurisdiction := .state, rank := .law, act := "Zakon o radu u institucijama Bosne i Hercegovine"
        gazette := "Službeni glasnik BiH 26/04, 7/05, 48/05, 60/10, 32/13, 93/17, 59/22, 88/23", article := "čl. 51" }
    scope := fun s => s.staff = .employee ∧ s.consentsToWithholding = false ∧ s.courtDecision = false
    deontic := .duty fun _ c => c ≠ .withhold }

/-- An employee of the Authority damaged a vehicle through gross negligence, disputes neither the damage nor the amount and admits liability.
The director ordered the payment. The employee has not agreed that it be kept from the salary, and no court has decided. -/
def witness : Situation :=
  { staff := .employee, undisputed := true, admitsLiability := true, directorOrdered := true, consentsToWithholding := false
    courtDecision := false }

theorem unsettled : ¬ Settled mustWithhold mayNotWithhold ∧ ¬ Settled mayNotWithhold mustWithhold :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- **BIH-2466.** In the witness situation the rulebook orders the withholding that the labour law forbids. -/
theorem conflict : GenuineConflict mustWithhold mayNotWithhold :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    fun _ h => h.2 h.1⟩, unsettled⟩

/-- The reading not taken: whoever admits liability thereby consents to the withholding. -/
def mayNotWithholdNarrow : Norm Situation Conduct :=
  { mayNotWithhold with scope := fun s => mayNotWithhold.scope s ∧ s.admitsLiability = false }

theorem no_conflict_if_admission_is_consent : ¬ GenuineConflict mustWithhold mayNotWithholdNarrow :=
  fun ⟨_, h⟩ => absurd (h.1.1.1.2.1.symm.trans h.1.2.1.1.2) (by decide)

/-- Control: with the employee's consent, or after a court's final decision, the ban does not apply. -/
theorem no_conflict_with_consent_or_judgment {s : Situation} (h : s.consentsToWithholding = true ∨ s.courtDecision = true) :
    ¬ GenuineConflictAt mustWithhold mayNotWithhold s := by
  intro hg
  have hb := hg.1.2.1.1
  rcases h with h | h
  · exact absurd (h.symm.trans hb.2.1) (by decide)
  · exact absurd (h.symm.trans hb.2.2) (by decide)

end BihLaw.Findings.Bih2466CrossCheck
