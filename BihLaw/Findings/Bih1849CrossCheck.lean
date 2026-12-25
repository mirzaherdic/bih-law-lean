import BihLaw.Defeasible

/-!
# BIH-1849, cross-check (MH-1702)

Written from the claim and the corpus text, before the first module was opened.

* Zakon o mirnom rješavanju radnih sporova (49/21) čl. 31 st. 1: 'Novčanom kaznom od 50,00 KM do 500,00 KM bit će kažnjene
  za prekršaj strane u individualnom, odnosno kolektivnom sporu – fizička lica ako: a) na traženje miritelja izričito
  odbiju dostaviti ili dostave netačne i krivotvorene informacije, dokaze i druge podatke, član 16. stav (3) ovog zakona;
  b) izričito odbiju dostaviti ili arbitražnom vijeću dostave netačne informacije i krivotvorenu dokumentaciju o predmetu
  spora, član 18. stav (5) ovog zakona.' St. 2 and 3 fine legal persons and their responsible persons; no paragraph names
  craftsmen.
* The same law čl. 2 tač. a: the parties of an individual dispute are 'radnik i poslodavac'. Zakon o radu čl. 5: an
  employer is a 'fizičko ili pravno lice'. Zakon o obrtu (75/21) čl. 2 tač. b: 'obrtnik je fizičko lice koje obavlja
  djelatnost u svoje ime i za svoj račun'; čl. 23 st. 3: the craftsman employs workers under a contract of employment. So a craftsman who
  employs is a party that is a natural person.
* Zakon o prekršajima (63/14, 19/25) čl. 22 st. 4: 'Novčana kazna za fizičko lice ne može se propisati u iznosu nižem od
  30,00 KM, za odgovornu osobu u pravnom licu u iznosu nižem od 50,00 KM, za pravno lice u iznosu nižem od 500,00 KM, a za
  osobu koja obavlja samostalnu poslovnu djelatnost - obrt u iznosu nižem od 100,00 KM.' Čl. 12 st. 2: bodies that make
  regulations on misdemeanours may prescribe fines only 'u granicama koje određuje ovaj zakon'.
* Čl. 113 st. 2: 'U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon.'
* 49/21 čl. 1 st. 1 regulates the procedure and other questions of peaceful settlement 'ako drugim zakonom nije drugačije
  određeno'.

49/21 is later (1. 7. 2021 against 14. 8. 2014); the clauses point to the earlier law.
-/

namespace BihLaw.Findings.Bih1849CrossCheck

open BihLaw

/-- Who is fined, in the four classes of čl. 22 st. 4. -/
inductive Offender where
  /-- A person performing an independent business activity (obrt), acting in it. -/
  | craftsman
  /-- Any other natural person. -/
  | otherNatural
  | responsiblePerson
  | legalPerson
  deriving DecidableEq, Repr

/-- A craftsman is a natural person (Zakon o obrtu čl. 2 tač. b). The responsible person of a legal person is fined in
that capacity (čl. 31 st. 3), not as a party. -/
def Offender.natural : Offender → Bool
  | .craftsman => true
  | .otherNatural => true
  | _ => false

/-- What the offender did. -/
inductive Breach where
  /-- Expressly refused what the conciliator asked for (čl. 31 st. 1 tač. a). -/
  | refusedConciliator
  /-- Gave the conciliator false and forged information (tač. a). -/
  | falseToConciliator
  /-- Expressly refused documents to the arbitration council (tač. b). -/
  | refusedArbitration
  /-- Gave the arbitration council false information and forged documents (tač. b). -/
  | falseToArbitration
  /-- Any other misdemeanour. -/
  | other
  deriving DecidableEq, Repr

/-- A misdemeanour for which a fine is prescribed. -/
structure Case where
  offender : Offender
  /-- The offender is a party (worker or employer, čl. 2 tač. a and b) of the labour dispute. -/
  party : Bool
  breach : Breach
  deriving DecidableEq, Repr

/-- The amount of the fine for the misdemeanour, in KM. -/
abbrev Fine := Nat

def settlementAct : String := "Zakon o mirnom rješavanju radnih sporova"
def misdemeanourAct : String := "Zakon o prekršajima"

def settlementLaw : Source :=
  { jurisdiction := .fbih, rank := .law, act := settlementAct
    gazette := "Službene novine Federacije BiH 49/21", article := "čl. 31 st. 1" }

def misdemeanourLaw : Source :=
  { jurisdiction := .fbih, rank := .law, act := misdemeanourAct
    gazette := "Službene novine Federacije BiH 63/14, 19/25", article := "čl. 22 st. 4" }

/-- 49/21 čl. 31 st. 1. Conditions: a party of the dispute, a natural person, one of the breaches of tač. a and b. It
prescribes, and so allows, a fine of any amount from 50 to 500 KM. `yields`: čl. 1 st. 1, 'ako drugim zakonom nije
drugačije određeno', read as reaching the fines too (`conflict_without_yields` drops it). -/
def fineOfParty : Norm Case Fine :=
  { source := settlementLaw
    enacted := 20210701
    scope := fun s => s.party = true ∧ s.offender.natural = true ∧ s.breach ≠ .other
    yields := fun src => src.rank = .law ∧ src.act ≠ settlementAct
    deontic := .permission fun _ x => 50 ≤ x ∧ x ≤ 500 }

/-- The least fine čl. 22 st. 4 lets a regulation prescribe for each class. -/
def floor : Offender → Nat
  | .craftsman => 100
  | .otherNatural => 30
  | .responsiblePerson => 50
  | .legalPerson => 500

/-- Zakon o prekršajima čl. 22 st. 4 with čl. 12 st. 2. Conditions: none beyond a fine for a misdemeanour; the floor
depends on the offender. No lower amount may be prescribed, so none may be the fine for the misdemeanour (čl. 4: only a
prescribed sanction applies). `overrides`: čl. 113 st. 2, 'drugi zakoni u Federaciji'. -/
def leastFine : Norm Case Fine :=
  { source := misdemeanourLaw
    enacted := 20140814
    scope := fun _ => True
    overrides := fun src => src.jurisdiction = .fbih ∧ src.rank = .law ∧ src.act ≠ misdemeanourAct
    deontic := .duty fun s x => floor s.offender ≤ x }

theorem later : PrevailsBy .posterior fineOfParty leastFine :=
  ⟨rfl, rfl, by decide, by decide, by decide⟩

theorem clause : PrevailsBy .express leastFine fineOfParty :=
  Or.inr ⟨⟨rfl, rfl, by decide⟩, rfl, rfl⟩

/-- The later law and the clause of čl. 113 st. 2 point opposite ways. -/
theorem unsettled : ¬ Settled fineOfParty leastFine ∧ ¬ Settled leastFine fineOfParty :=
  ⟨fun h => h.2 .express clause, fun h => h.2 .posterior later⟩

/-- A craftsman who is the employer in the dispute and expressly refuses the conciliator the documents. -/
def witness : Case := ⟨.craftsman, true, .refusedConciliator⟩

/-- They collide for every craftsman čl. 31 st. 1 reaches: a fine of 50 KM is within its range and below the floor. -/
theorem collide_craftsman (s : Case) (ha : fineOfParty.scope s) (hc : s.offender = .craftsman) :
    Collide fineOfParty leastFine s := by
  refine ⟨Norm.applies_of_no_exceptions rfl ha, Norm.applies_of_no_exceptions rfl trivial, 50, ⟨by decide, by decide⟩, ?_⟩
  show ¬ floor s.offender ≤ 50
  rw [hc]
  decide

/-- Witness: a craftsman who employs a worker is a party of an individual dispute and refuses the conciliator the documents.
Čl. 31 st. 1 punishes the craftsman, a natural person, from 50 KM; čl. 22 st. 4 allows no fine under 100 KM for a craftsman. -/
theorem conflict : GenuineConflict fineOfParty leastFine :=
  ⟨witness, collide_craftsman witness ⟨rfl, rfl, by decide⟩ rfl, unsettled⟩

/-- The result does not rest on reading čl. 1 st. 1 of 49/21 as reaching the fines. -/
theorem conflict_without_yields :
    GenuineConflict { fineOfParty with yields := fun _ => False } leastFine :=
  ⟨witness, collide_craftsman witness ⟨rfl, rfl, by decide⟩ rfl,
    fun h => h.2 .express (Or.inr ⟨⟨rfl, rfl, by decide⟩, rfl, rfl⟩),
    fun h => h.2 .posterior ⟨rfl, rfl, by decide, by decide, by decide⟩⟩

/-- Only craftsmen are affected: for every other natural person the range of čl. 31 st. 1 keeps to the floor of 30 KM. -/
theorem no_collision_other (s : Case) (h : s.offender = .otherNatural) : ¬ Collide fineOfParty leastFine s := by
  rintro ⟨_, _, x, ⟨hx, _⟩, hn⟩
  apply hn
  show floor s.offender ≤ x
  rw [h]
  exact Nat.le_trans (by decide) hx

/-! ## Added after the comparison with the first module -/

/-- The first module proves that the later law would prevail if čl. 113 st. 2 did not bind a later legislator. If čl. 1 st. 1
of 49/21 reaches the fines, the pair stays open on that reading too: the later law itself gives way to the earlier one. -/
theorem conflict_if_clause_not_prospective :
    GenuineConflict fineOfParty { leastFine with overrides := fun _ => False } :=
  ⟨witness, collide_craftsman witness ⟨rfl, rfl, by decide⟩ rfl,
    fun h => h.2 .express (Or.inl ⟨rfl, by decide⟩),
    fun h => h.2 .posterior ⟨rfl, rfl, by decide, by decide, by decide⟩⟩

end BihLaw.Findings.Bih1849CrossCheck
