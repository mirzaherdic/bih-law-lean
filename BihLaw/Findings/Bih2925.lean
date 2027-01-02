import BihLaw.Defeasible

/-!
# BIH-2925 (rejected): an unregistered category B weapon held when the new law of Kanton Sarajevo entered into force: hand it over at once (čl. 85 st. 1) vs apply for its registration (čl. 86 st. 1)

Formalized in MH-2046. Zakon o nabavljanju, držanju i nošenju oružja i municije, Službene novine Kantona Sarajevo 18/26 (in force 15 May 2026).

**The text.**
* čl. 85 st. 1: 'Lice koje na dan stupanja na snagu ovog zakona posjeduje oružje kategorije A, A1 i B suprotno odredbama čl. 11. stav (1) i 21. stav (1) ovog zakona obavezno je
  da ga odmah preda nadležnoj policijskoj upravi.'
* čl. 86 st. 1: 'Lice koje posjeduje oružje kategorije A1 i B bez isprave o oružju, a koje prema ranije važećim propisima nije registrovano, dužno je nadležnoj policijskoj upravi
  podnijeti zahtjev za registraciju i izdavanje isprave o oružju.'
* čl. 86 st. 4: where the document is refused the police 'će oduzeti oružje, o čemu se donosi posebno rješenje'.

**Why the candidate is rejected** (`Delivery.any`). One article asks for the weapon at the police department, the other for an application to the same department. Whoever hands the
weapon over at once and files the application has done what each says (`both_kept`). They exclude each other only if 'preda' means giving the weapon up for good, and čl. 85 st. 1 does not say so:
* Where the law means giving up, it says so: 'na uništenje ili u korist Uprave policije', 'bez prava na naknadu' (čl. 47 st. 1; čl. 49 st. 3 tač. d, e; čl. 56 st. 1); also čl. 48 st. 2.
* It uses 'predati' without those words for a weapon whose fate is decided later. The family hands the weapon of a dead owner to the police (čl. 49 st. 1), and the heir may then apply for an
  approval for it (čl. 49 st. 3 tač. b). A person who lost the citizenship must 'predati oružje', gets a 'potvrda o privremeno oduzetom oružju', and a ruling says what follows (čl. 46 st. 3).
* The police keep a record of weapons 'privremeno dobrovoljno predatom ili oduzetom', apart from those 'dobrovoljno predatom' (čl. 72 st. 1 tač. f, h).
Čl. 86 does not say that the applicant must still have the weapon at home; 'oduzeti' in st. 4 is done by a ruling and fits a weapon the police already keep. This is an inference: this law has no
paragraph that says the police keep the weapon while the request is decided, as the laws of Tuzlanski (čl. 81 st. 1, 3, 4) and Unsko-sanski kanton (čl. 81 st. 1, 3, 4) do; those also order the handing over and
let the same person apply.

**Controls.** If 'preda' meant giving up for good, nobody could do both and the pair would be genuine (`conflict_if_for_good`), unless čl. 86 is read as the special way for weapons held on that day without an
approval (`settled_if_special_way`).
-/

namespace BihLaw.Findings.Bih2925

inductive Category where
  | a | a1 | b | c
  deriving DecidableEq, Repr

/-- A weapon and the person who holds it. -/
structure Holding where
  category : Category
  /-- held on the day the law entered into force (čl. 85 st. 1) -/
  heldOnTheDay : Bool
  /-- acquired on an approval of the police (čl. 11 st. 1, čl. 21 st. 1) -/
  approval : Bool
  /-- the holder has a weapon document for it (čl. 9) -/
  document : Bool
  /-- registered under the earlier rules (čl. 86 st. 1) -/
  registeredBefore : Bool
  /-- a person or body of čl. 3, holding it under special rules -/
  exemptBody : Bool
  deriving DecidableEq, Repr

/-- What happens to the weapon at once. -/
inductive Handing where
  | none
  | forDecision
  | forGood
  deriving DecidableEq, Repr

structure Conduct where
  handing : Handing
  /-- files the application of čl. 86 st. 1 -/
  applies : Bool
  deriving DecidableEq, Repr

/-- How 'preda' in čl. 85 st. 1 is read. -/
inductive Delivery where
  /-- the weapon goes to the police department, whatever is decided on it later -/
  | any
  /-- the holder gives it up -/
  | forGood
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o nabavljanju, držanju i nošenju oružja i municije",
    gazette := "Službene novine Kantona Sarajevo 18/26", article }

/-- čl. 3: the law does not apply to the armed forces, the police and the others named there. -/
def cl3 : Exception Holding := { source := src "čl. 3", holds := fun s => s.exemptBody = true }

/-- čl. 85 st. 1 (quoted above). Conditions encoded: held on the day the law entered into force; category A, A1 or B; without the approval of čl. 11 st. 1 or 21 st. 1. Exception: čl. 3. -/
def handOver (r : Delivery) : Norm Holding Conduct :=
  { source := src "čl. 85 st. 1"
    enacted := 20260515
    scope := fun s => s.heldOnTheDay = true ∧ s.category ≠ .c ∧ s.approval = false
    exceptions := [cl3]
    deontic := .duty fun _ c => match r with
      | .any => c.handing ≠ .none
      | .forGood => c.handing = .forGood }

/-- čl. 86 st. 1 (quoted above). Conditions encoded: category A1 or B; no weapon document; not registered under the earlier rules. Exception: čl. 3. Compliant: to apply for the registration, which
somebody who has given the weapon up no longer can. -/
def register : Norm Holding Conduct :=
  { source := src "čl. 86 st. 1"
    enacted := 20260515
    scope := fun s => (s.category = .a1 ∨ s.category = .b) ∧ s.document = false ∧ s.registeredBefore = false
    exceptions := [cl3]
    deontic := .duty fun _ c => c.applies = true ∧ c.handing ≠ .forGood }

/-- An old pistol kept at home, never registered, without any approval. -/
def witness : Holding :=
  { category := .b, heldOnTheDay := true, approval := false, document := false, registeredBefore := false, exemptBody := false }

theorem not_exempt {s : Holding} (h : s.exemptBody = false) : ∀ e ∈ [cl3], ¬ e.holds s := by
  intro e he hx
  cases he with
  | head => exact Bool.false_ne_true (h.symm.trans hx)
  | tail _ h' => cases h'

/-- Both articles govern the pistol: the claim is right that far. -/
theorem both_apply (r : Delivery) : (handOver r).applies witness ∧ register.applies witness :=
  ⟨⟨⟨rfl, by decide, rfl⟩, not_exempt rfl⟩, ⟨⟨Or.inr rfl, rfl, rfl⟩, not_exempt rfl⟩⟩

/-- Handing the weapon over at once and applying for its registration. -/
def handsOverAndApplies : Conduct := { handing := .forDecision, applies := true }

/-- Whoever does so keeps both articles, in every situation. -/
theorem both_kept (s : Holding) : ¬ Deontic.Clash (handOver .any).deontic register.deontic s :=
  fun h => h handsOverAndApplies ⟨Handing.noConfusion, rfl, Handing.noConfusion⟩

/-- **The rejection.** The two duties never collide. -/
theorem not_genuine : ¬ GenuineConflict (handOver .any) register :=
  fun ⟨s, hg⟩ => both_kept s hg.1.2.2

/-! ## Controls: 'preda' as giving up for good -/

/-- A category A weapon: čl. 85 alone. -/
def automatic : Holding := { witness with category := .a }

/-- A weapon that came to its holder after that day: čl. 86 alone. -/
def later : Holding := { witness with heldOnTheDay := false }

/-- If čl. 85 ordered the weapon given up for good, nobody could do both, and the conditions cross: the conflict would be genuine. -/
theorem conflict_if_for_good : GenuineConflict (handOver .forGood) register :=
  ⟨witness, ⟨(both_apply _).1, (both_apply .forGood).2, fun _ h => h.2.2 h.1⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := automatic) ⟨rfl, by decide, rfl⟩ (fun h => h.1.elim (fun h => by cases h) (fun h => by cases h)))
      (not_moreSpecific_of (t := later) ⟨Or.inr rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- čl. 86 read, as a transitional article, only for weapons held on that day without an approval. -/
def registerHeld : Norm Holding Conduct :=
  { register with scope := fun s => register.scope s ∧ s.heldOnTheDay = true ∧ s.approval = false }

/-- Then čl. 86 would be the special way for weapons that can be legalised, and would prevail even if 'preda' meant giving up. -/
theorem settled_if_special_way : Settled registerHeld (handOver .forGood) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.2.1, by rcases h.1.1 with h | h <;> rw [h] <;> decide, h.2.2⟩,
      automatic, ⟨rfl, by decide, rfl⟩, fun h => h.1.1.elim (fun h => by cases h) (fun h => by cases h)⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih2925
