import BihLaw.Patterns.Numeric

/-!
# BIH-1687, cross-check (MH-1509)

Second formalization, written without reading `BihLaw.Findings.Bih1687` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1509 and the text in
`corpus/state/zakon-o-osnovama-sigurnosti-saobracaja-na-putevima-u-bosni-i-hercegovini/`.

**The text.**

* Čl. 4 st. 1: "… preduzeća i javne službe koje održavaju javne puteve, ili im je povjereno održavanje javnih puteva, moraju ih
  održavati tako da se na njima u svim uvjetima može odvijati siguran i nesmetan saobraćaj." St. 2: they and other bodies that care
  for roads organize and permanently control their state and maintenance.
* Čl. 11 st. 1: "Putevi, kao osnova na kojoj se odvija saobraćaj, moraju se projektirati, izgrađivati, opremati i održavati tako da
  odgovaraju svojoj namjeni i zahtjevima sigurnosti saobraćaja."
* Čl. 232 st. 1 tač. 1: "ne održava javne puteve za siguran i nesmetan saobraćaj ili ne organizira i trajno kontrolira stanje i
  održavanje javnih puteva, objekata, saobraćajne signalizacije i opreme na putevima (član 4.);" St. 2: "Za prekršaj iz stava (1)
  kaznit će se novčanom kaznom u iznosu od 500,00 KM do 1.000,00 KM odgovorno lice u preduzeću, drugom pravnom licu ili drugom
  organu."
* Čl. 233 st. 1 tač. 1: "ne projektuje, ne izgrađuje, ne oprema i ne održava puteve tako da odgovaraju svojoj namjeni i sigurnosti
  saobraćaja (član 11. stav (1));" St. 2: the same responsible persons, "od 100,00 KM do 300,00 KM".

**Reading.**

* 'Ne projektuje, ne izgrađuje, ne oprema i ne održava' lists four breaches of čl. 11 st. 1; one is enough, since each of the four
  duties stands alone there. The other reading, all four together, is proved to conflict too (`conflict_cumulative`), so
  the result does not depend on this choice.
* 'Siguran i nesmetan' and 'svojoj namjeni i sigurnosti' each ask for both qualities; a road unsafe for traffic fails both.
  `safe` is the state of the road (an unrepaired hole, a missing guard rail), and both articles use the one standard of the
  safety of traffic, so no body could find it met for one item and not for the other.
* A public road is a road (čl. 9 st. 1 tač. 10: 'svaki javni put i nekategorirani put').
* The fine compared is that of the responsible person. For the legal person itself the ranges (2.000–10.000 and 1.000–8.000 KM)
  overlap, and there is no conflict (`legal_person_no_clash`).
* *Lex specialis*: čl. 232 also covers missing control and traffic that is only hindered, čl. 233 roads that are not public and
  faults of design, building and equipment. Neither is the narrower one.
-/

namespace BihLaw.Findings.Bih1687CrossCheck

open BihLaw BihLaw.Patterns

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o osnovama sigurnosti saobraćaja na putevima u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 6/06, 75/06, 44/07, 84/09, 48/10, 18/13, 8/17, 89/17, 9/18, 46/23, 46/23, 88/23, 35/26"
    article }

/-- Where the responsible person works: the three of čl. 232 st. 2 and čl. 233 st. 2. -/
inductive Entity where
  | preduzece | drugoPravnoLice | drugiOrgan
  /-- none of them, e.g. a natural person with an own business -/
  | drugo
  deriving DecidableEq, Repr

/-- The conduct of the entity in which the person is responsible. For design, building and equipment only the result matters here:
`true` where it was in charge and the road does not fit its purpose or safety. -/
structure Situation where
  entity : Entity
  /-- the person tried is the 'odgovorno lice' there -/
  responsible : Bool
  publicRoad : Bool
  /-- it maintains the road or is entrusted with its maintenance (čl. 4 st. 1) -/
  maintains : Bool
  /-- as maintained, the road allows safe traffic -/
  safe : Bool
  /-- as maintained, the road allows unhindered traffic -/
  unhindered : Bool
  /-- as maintained, the road fits its purpose -/
  fitsPurpose : Bool
  /-- it organizes and permanently controls the state and maintenance (čl. 4 st. 2) -/
  controls : Bool
  badDesign : Bool
  badBuilding : Bool
  badEquipment : Bool
  deriving DecidableEq, Repr

def ResponsiblePerson (s : Situation) : Prop := s.responsible = true ∧ s.entity ≠ .drugo

/-- 'Ne održava puteve tako da odgovaraju svojoj namjeni i sigurnosti saobraćaja'. -/
def BadMaintenance (s : Situation) : Prop := s.maintains = true ∧ ¬ (s.fitsPurpose = true ∧ s.safe = true)

/-- Čl. 232 st. 2 with st. 1 tač. 1 and čl. 4. Conditions: the responsible person; public roads the entity maintains; not kept safe and
unhindered, or no organization and control. Content: a fine from 500 to 1.000 KM. -/
def cl232 : Norm Situation (Qty .fening) where
  source := src "čl. 232 st. 1 tač. 1, st. 2"
  scope s := ResponsiblePerson s ∧ s.publicRoad = true ∧ s.maintains = true ∧
    (¬ (s.safe = true ∧ s.unhindered = true) ∨ s.controls = false)
  deontic := within (fun _ => km 500) (fun _ => km 1000)

/-- Čl. 233 st. 2 with st. 1 tač. 1 and čl. 11 st. 1. Conditions: the responsible person; a road not designed, built, equipped or
maintained to fit its purpose and safety. Content: a fine from 100 to 300 KM. -/
def cl233 : Norm Situation (Qty .fening) where
  source := src "čl. 233 st. 1 tač. 1, st. 2"
  scope s := ResponsiblePerson s ∧
    (s.badDesign = true ∨ s.badBuilding = true ∨ s.badEquipment = true ∨ BadMaintenance s)
  deontic := within (fun _ => km 100) (fun _ => km 300)

/-- The other reading of čl. 233 st. 1 tač. 1: all four failures together. -/
def cl233Cumulative : Norm Situation (Qty .fening) :=
  { cl233 with scope := fun s => ResponsiblePerson s ∧
      s.badDesign = true ∧ s.badBuilding = true ∧ s.badEquipment = true ∧ BadMaintenance s }

theorem clash (s : Situation) : Deontic.Clash cl232.deontic cl233.deontic s :=
  (clash_within_iff _ _ _ _ s).2 (Or.inr (Or.inl (by decide)))

/-- The fines of the legal person (čl. 232 st. 1, 233 st. 1) can both be met, e.g. by 2.000 KM. -/
theorem legal_person_no_clash (s : Situation) :
    ¬ Deontic.Clash (within (fun _ => km 2000) (fun _ => km 10000)) (within (fun _ => km 1000) (fun _ => km 8000)) s := by
  intro h
  exact h (km 2000) ⟨⟨show km 2000 ≤ km 2000 by decide, show km 2000 ≤ km 10000 by decide⟩,
    ⟨show km 1000 ≤ km 2000 by decide, show km 2000 ≤ km 8000 by decide⟩⟩

/-- A company entrusted with a public road leaves it unsafe; it designed, built and equipped nothing. -/
def witness : Situation := ⟨.preduzece, true, true, true, false, true, true, true, false, false, false⟩

/-- Neither is narrower: a safe public road without permanent control is only under čl. 232, an unsafe uncategorized road only under
čl. 233. -/
theorem unsettled : ¬ Settled cl232 cl233 ∧ ¬ Settled cl233 cl232 :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := ⟨.preduzece, true, true, true, true, true, true, false, false, false, false⟩)
      ⟨⟨rfl, nofun⟩, rfl, rfl, Or.inr rfl⟩ (by simp [cl233, BadMaintenance]))
    (not_moreSpecific_of (t := ⟨.preduzece, true, false, true, false, true, true, true, false, false, false⟩)
      ⟨⟨rfl, nofun⟩, Or.inr (Or.inr (Or.inr ⟨rfl, nofun⟩))⟩ (fun h => nomatch h.2.1))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The responsible person in a company entrusted with a public road, which is left unsafe for traffic. The company does not maintain
it for safe traffic (čl. 4, 232) and does not maintain it to meet the safety of traffic (čl. 11, 233). The person's fine is at least
500 KM by one and at most 300 KM by the other. -/
theorem conflict : GenuineConflict cl232 cl233 :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, nofun⟩, rfl, rfl, Or.inl nofun⟩,
      Norm.applies_of_no_exceptions rfl ⟨⟨rfl, nofun⟩, Or.inr (Or.inr (Or.inr ⟨rfl, nofun⟩))⟩, clash witness⟩,
    unsettled⟩

/-- The same with the four failures of čl. 233 read together: one company designed, built, equipped and maintains the unsafe road. The
item is still not narrower than čl. 232, as it reaches roads that are not public. -/
theorem conflict_cumulative : GenuineConflict cl232 cl233Cumulative :=
  ⟨⟨.preduzece, true, true, true, false, true, true, true, true, true, true⟩,
    ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, nofun⟩, rfl, rfl, Or.inl nofun⟩,
      Norm.applies_of_no_exceptions rfl ⟨⟨rfl, nofun⟩, rfl, rfl, rfl, rfl, nofun⟩, clash _⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := witness) ⟨⟨rfl, nofun⟩, rfl, rfl, Or.inl nofun⟩ (fun h => nomatch h.2.1))
      (not_moreSpecific_of (t := ⟨.preduzece, true, false, true, false, true, true, true, true, true, true⟩)
        ⟨⟨rfl, nofun⟩, rfl, rfl, rfl, rfl, nofun⟩ (fun h => nomatch h.2.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih1687CrossCheck
