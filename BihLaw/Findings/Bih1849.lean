import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-1849: fine for a craftsman who refuses documents in a labour dispute, from 50 KM (FBiH Zakon o mirnom rješavanju radnih sporova čl. 31 st. 1) vs none below 100 KM (FBiH Zakon o prekršajima čl. 22 st. 4)

Formalized in MH-1350, decided as BIH-1600 and BIH-1779 (priority) and BIH-1776 (addressee of čl. 22 st. 4). Zakon o mirnom rješavanju radnih
sporova ("ZM"): Službene novine Federacije BiH 49/21, in force 1. 7. 2021. Zakon o prekršajima ("ZP"): 63/14, 19/25, in force 14. 8. 2014; 19/25
changed none of the articles used here.

* ZM čl. 31 st. 1: 'Novčanom kaznom od 50,00 KM do 500,00 KM bit će kažnjene za prekršaj strane u individualnom, odnosno kolektivnom sporu –
  fizička lica ako: a) na traženje miritelja izričito odbiju dostaviti … podatke …; b) izričito odbiju dostaviti ili arbitražnom vijeću dostave
  netačne informacije i krivotvorenu dokumentaciju o predmetu spora …' St. 2: legal persons, 500 to 3.000 KM.
* ZP čl. 22 st. 4: 'Novčana kazna za fizičko lice ne može se propisati u iznosu nižem od 30,00 KM, … a za osobu koja obavlja samostalnu poslovnu
  djelatnost - obrt u iznosu nižem od 100,00 KM.'
* ZP čl. 22 st. 3: within a range the court fixes the amount. Čl. 12 st. 2: fines may be prescribed only 'u granicama koje određuje ovaj zakon'.
* ZP čl. 19: a mitigated fine is not 'ispod najmanje zakonske mjere te vrste kazne'.
* ZP čl. 113 st. 2: 'U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon.'
* Zakon o radu (26/16 to 39/24) čl. 5: an employer 'je fizičko ili pravno lice'.

**The craftsman.** The ZM knows two kinds of party, natural and legal persons. A craftsman is no legal person, so st. 1 applies. The ZP gives him a floor
of his own for an offence he commits as one ('Za prekršaj koji počini osoba koja obavlja samostalnu poslovnu djelatnost', čl. 22 st. 6); a dispute with
a worker of the craft business belongs to that business. If he is held an ordinary natural person here, the floor is 30 KM and nothing
collides (`no_conflict_with_general_floor`).

**The addressee of čl. 22 st. 4.** 'Ne može se propisati' is worded for the legislator but meets the power to fine: `docs/method/conflicts.md` ("Čl. 113
of the FBiH misdemeanour law"), by čl. 113 st. 2 and čl. 19. The witness is a fine without mitigation.

**Priority.** The ZM is later. ZP čl. 113 st. 2 is aimed at contrary laws of the Federation and points to the ZP. The rules point opposite ways, which
the method keeps as a finding for a federal law later than 63/14. Neither norm is narrower: st. 1 covers workers too, the floor every offence
of a craftsman (`not_narrower`). If the clause did not reach later laws, the ZM would prevail (`settled_if_clause_not_prospective`).
-/

namespace BihLaw.Findings.Bih1849

open BihLaw.Patterns

abbrev Fine := Qty .fening

/-- An offender on whom an unmitigated fine is imposed. -/
structure Case where
  /-- A natural person; otherwise a legal person. -/
  naturalPerson : Bool
  /-- 'osoba koja obavlja samostalnu poslovnu djelatnost - obrt', and the offence is committed as such. -/
  craftsman : Bool
  /-- A party to an individual or collective labour dispute commits an offence of ZM čl. 31 st. 1 tač. a or b. -/
  refusesDocuments : Bool
  deriving Repr

def disputesSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o mirnom rješavanju radnih sporova",
    gazette := "Službene novine Federacije BiH 49/21", article := "čl. 31 st. 1" }

def misdemeanourSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima",
    gazette := "Službene novine Federacije BiH 63/14, 19/25", article := "čl. 22 st. 4" }

/-- ZM čl. 31 st. 1 (quoted above). Conditions: a natural person, party to the dispute, who commits the offence. Allowed: any fine of 50 to 500 KM. -/
def range : Norm Case Fine :=
  { source := disputesSource
    enacted := 20210701
    scope := fun c => c.naturalPerson = true ∧ c.refusesDocuments = true
    deontic := .permission fun _ f => km 50 ≤ f ∧ f ≤ km 500 }

/-- ZP čl. 22 st. 4, last limb, with čl. 113 st. 2 (quoted above). Condition: a craftsman, a natural person, fined as such. Compliant: at least
100 KM. It overrides contrary laws of the Federation. -/
def craftsmanFloor : Norm Case Fine :=
  { source := misdemeanourSource
    enacted := 20140814
    scope := fun c => c.naturalPerson = true ∧ c.craftsman = true
    overrides := fun s => s.jurisdiction = .fbih ∧ s.rank = .law ∧ s.act ≠ "Zakon o prekršajima"
    deontic := .duty fun _ f => km 100 ≤ f }

/-- A baker with a craft business who refuses the arbitration council the documents on a dispute with his worker. -/
def baker : Case := { naturalPerson := true, craftsman := true, refusesDocuments := true }

/-- The clause of ZP čl. 113 st. 2 points to the ZP, *lex posterior* to the ZM. -/
theorem unsettled : ¬ Settled range craftsmanFloor ∧ ¬ Settled craftsmanFloor range :=
  ⟨fun h => h.2 .express (Or.inr ⟨⟨rfl, rfl, by decide⟩, rfl, rfl⟩),
    fun h => h.2 .posterior ⟨rfl, rfl, by decide, by decide, by decide⟩⟩

/-- The witness in words: a baker who runs a craft business expressly refuses the arbitration council the documents on a dispute with his worker. ZM
čl. 31 st. 1 lets the court fine him 60 KM; under ZP čl. 22 st. 4 no fine for a craftsman is below 100 KM. -/
theorem conflict : GenuineConflict range craftsmanFloor :=
  ⟨baker, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, km 60, by decide, by decide⟩,
    unsettled⟩

/-! ## Controls -/

/-- From 100 to 500 KM a fine honours both. -/
theorem shared_amount : (km 50 ≤ km 100 ∧ km 100 ≤ km 500) ∧ km 100 ≤ km 100 := by decide

/-- Neither norm's conditions are narrower: a worker falls only under the range, a craftsman's other offence only under the floor. -/
theorem not_narrower : ¬ MoreSpecific range craftsmanFloor ∧ ¬ MoreSpecific craftsmanFloor range :=
  ⟨not_moreSpecific_of (t := ⟨true, false, true⟩) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.2),
    not_moreSpecific_of (t := ⟨true, true, false⟩) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.2)⟩

/-- ZP čl. 22 st. 4, first limb: a natural person, at least 30 KM. -/
def generalFloor : Norm Case Fine :=
  { craftsmanFloor with
    scope := fun c => c.naturalPerson = true
    deontic := .duty fun _ f => km 30 ≤ f }

/-- Every fine of the range is above the general floor for natural persons. -/
theorem no_conflict_with_general_floor : ¬ GenuineConflict range generalFloor :=
  fun ⟨_, ⟨_, _, _, hr, hf⟩, _⟩ => hf (Nat.le_trans (by decide : (km 30).val ≤ (km 50).val) hr.1)

/-- The reading not taken: čl. 113 st. 2 does not bind a later legislator. -/
def floorNoClause : Norm Case Fine := { craftsmanFloor with overrides := fun _ => False }

/-- On that reading the later ZM prevails and the collision is no defect. -/
theorem settled_if_clause_not_prospective : Settled range floorNoClause := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact not_narrower.2 hp.2.2
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact Jurisdiction.noConfusion h.1
    · exact h

end BihLaw.Findings.Bih1849
