import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-4250: an official in Kanton Sarajevo who did not declare property, fined 10.000 to 20.000 KM (law 18/19 čl. 21 st. 1 tač. b, c, d) vs at most 10.000 KM for a natural person (FBiH Zakon o prekršajima čl. 22 st. 5)

Formalized in MH-3687, after BIH-1778.

**The cantonal law**, in the wording of 18/19, in force from 11. 5. 2019 until 12/22 replaced čl. 21 on 1. 4. 2022 (since then 1.000 to 3.000 KM).
* čl. 21 st. 1: 'Nosilac javne funkcije koji ne prijavi imovinu ili poklon Uredu ili daje lažne podatke o imovini ili poklonu, u namjeri da prikrije podatke o imovini i poklonu, ima rok od 15 dana da koriguje svoju prijavu ukoliko je došlo
  do greške slučajno, u suprotnom krši obaveze utvrđene ovim zakonom, a koja kršenja ne predstavljaju obilježja krivičnog djela, kaznit će se:' tač. b, c, d: 'novčanom kaznom od 10.000 do 20.000 KM' for not declaring on taking office
  (čl. 9), at the Office's request (čl. 12), after leaving office (čl. 11). Tač. a (a late yearly declaration): 1.000 to 2.500 KM, within the federal limit.
* The intent to conceal may belong to the false data only or to every breach; it is written as a condition, which narrows the norm, and the witness has it.

**The federal law**: Zakon o prekršajima 63/14, in force 14. 8. 2014 (19/25 did not touch čl. 12, 22 or 113).
* čl. 22 st. 5: 'Za prekršaj propisan zakonom novčana kazna može se propisati za fizičko lice do 10.000,00 KM, za odgovornu osobu u pravnom licu do 20.000,00 KM, a za pravno lice do 200.000,00 KM.'
* čl. 12 st. 2: bodies may prescribe penalties only 'u granicama koje određuje ovaj zakon'. Čl. 113 st. 2: 'U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon.' Through st. 2 the limit meets
  the court's power to fine (as in BIH-1776, 1778); the other reading is `no_conflict_if_legislator_only`.
* čl. 22 st. 2 allows more in some fields only for fines set as a multiple or a percentage.

**A natural person.** The law fines the 'nosilac javne funkcije', a person, and no institution. For a director one might speak of a responsible person in a legal person, with the limit of 20.000 KM, and then nothing collides
(`no_collision_if_responsible_person`). The witness is a councillor, who answers for no legal person.

**Time.** The breach and the ruling of the witness both lie before 1. 4. 2022, so the milder range of 12/22 plays no part (`conflict_before_milder_law`). For an old breach decided later a court may take the milder range, and then nothing
collides (`no_collision_if_milder_applied`).

Conduct: the amount of the fine. The cantonal norm is a permission, since the court fixes the amount within the range (ZP čl. 22 st. 3). Exactly 10.000 KM honours both (`shared_amount`).
Two legal orders: neither the later nor the special rule decides; čl. 113 st. 2 names the norm to apply, which leaves a finding of subordinate illegality.
-/

namespace BihLaw.Findings.Bih4250

open BihLaw BihLaw.Patterns

abbrev Fine := Qty .fening

/-- Which declaration was not made. -/
inductive Breach where
  /-- tač. a: late with the yearly declaration (čl. 10) -/
  | yearlyLate
  /-- tač. b: on taking office (čl. 9) -/
  | takingOffice
  /-- tač. c: at the Office's request (čl. 12) -/
  | onRequest
  /-- tač. d: after leaving office (čl. 11) -/
  | afterOffice
  deriving Repr, DecidableEq

/-- An offender on whom a fine is imposed for a misdemeanour laid down by a law. Dates are `YYYYMMDD`. -/
structure Case where
  /-- 'nosilac javne funkcije' (law čl. 4) -/
  publicOffice : Bool
  /-- 'fizičko lice', not fined as the responsible person in a legal person -/
  naturalPerson : Bool
  /-- runs a trade and is fined as such (ZP čl. 22 st. 6) -/
  craftsman : Bool
  breach : Breach
  /-- 'u namjeri da prikrije podatke' -/
  intentToConceal : Bool
  /-- corrected within the 15 days of st. 1 -/
  correctedInTime : Bool
  /-- the breach has the marks of a criminal offence -/
  crime : Bool
  /-- day of the breach -/
  breachDay : Nat
  /-- day of the ruling -/
  rulingDay : Nat
  deriving Repr

def federalSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima",
    gazette := "Službene novine Federacije BiH 63/14, 19/25", article := "čl. 22 st. 5" }

/-- ZP čl. 22 st. 5 with čl. 12 st. 2 and 113 st. 2, quoted above. Conditions: a natural person, not a craftsman fined as such (st. 6), a misdemeanour and no crime, a ruling since the law is in force. Compliant: at most 10.000 KM. -/
def ceiling : Norm Case Fine :=
  { source := federalSource
    enacted := 20140814
    scope := fun c => c.naturalPerson = true ∧ c.craftsman = false ∧ c.crime = false ∧ 20140814 ≤ c.rulingDay
    overrides := fun src => src.rank = .law ∧ (src.jurisdiction = .fbih ∨ ∃ n, src.jurisdiction = .canton n) ∧
      src.act ≠ "Zakon o prekršajima"
    deontic := .duty fun _ f => f ≤ km 10000 }

def cantonalSource : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law,
    act := "Zakon o prijavljivanju i postupku provjere podataka o imovini nosioca javnih funkcija u Kantonu Sarajevo (18/19)",
    gazette := "Službene novine Kantona Sarajevo 18/19", article := "čl. 21 st. 1 tač. b, c, d" }

/-- Law 18/19 čl. 21 st. 1 tač. b, c, d, quoted above. Conditions: a holder of public office; no declaration on taking office, on request or after office; with intent to conceal, not corrected in 15 days, no crime; a breach while this wording was
in force (11. 5. 2019 to 31. 3. 2022). Allowed: 10.000 to 20.000 KM. -/
def cantonal : Norm Case Fine :=
  { source := cantonalSource
    enacted := 20190511
    scope := fun c => c.publicOffice = true ∧ (c.breach = .takingOffice ∨ c.breach = .onRequest ∨ c.breach = .afterOffice) ∧
      c.intentToConceal = true ∧ c.correctedInTime = false ∧ c.crime = false ∧ 20190511 ≤ c.breachDay ∧ c.breachDay < 20220401
    deontic := .permission fun _ f => km 10000 ≤ f ∧ f ≤ km 20000 }

/-- A municipal councillor did not declare property within 30 days of taking office in December 2020; the court rules in June 2021. -/
def witness : Case :=
  { publicOffice := true, naturalPerson := true, craftsman := false, breach := .takingOffice, intentToConceal := true,
    correctedInTime := false, crime := false, breachDay := 20210115, rulingDay := 20210615 }

/-- No rule reconciles norms of the two legal orders. -/
theorem unsettled (a b : Norm Case Fine) (h : a.source.jurisdiction ≠ b.source.jurisdiction) (ha : ¬ a.yields b.source) (hb : ¬ b.yields a.source) :
    ¬ Settled a b ∧ ¬ Settled b a :=
  unsettled_of_order_ne h ha hb

/-- A municipal councillor who took office in December 2020, hid property and declared none in time or within 15 days more is fined 15.000 KM in June 2021. The cantonal law allows that amount; the federal law allows at most 10.000 KM for a
natural person. -/
theorem conflict : GenuineConflict cantonal ceiling :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl, rfl, rfl, rfl, by decide, by decide⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, by decide⟩,
      km 15000, ⟨by decide, by decide⟩, by show ¬ km 15000 ≤ km 10000; decide⟩,
    unsettled _ _ (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The one amount both laws allow is 10.000 KM. -/
theorem shared_amount (f : Fine) : (km 10000 ≤ f ∧ f ≤ km 20000) ∧ f ≤ km 10000 ↔ f = km 10000 := by
  rw [Qty.ext_iff']
  show (10000 * 100 + 0 ≤ f.val ∧ f.val ≤ 20000 * 100 + 0) ∧ f.val ≤ 10000 * 100 + 0 ↔ f.val = 10000 * 100 + 0
  omega

/-! ## Controls -/

/-- The old range if 12/22, the milder law, is applied to every ruling since 1. 4. 2022. -/
def cantonalUnlessMilder : Norm Case Fine :=
  { cantonal with scope := fun c => cantonal.scope c ∧ c.rulingDay < 20220401 }

/-- The conflict does not depend on the question of the milder law: the witness was decided before it. -/
theorem conflict_before_milder_law : GenuineConflict cantonalUnlessMilder ceiling :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, Or.inl rfl, rfl, rfl, rfl, by decide, by decide⟩, by decide⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, by decide⟩,
      km 15000, ⟨by decide, by decide⟩, by show ¬ km 15000 ≤ km 10000; decide⟩,
    unsettled _ _ (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- If the milder law is applied, no ruling since 1. 4. 2022 collides any more. -/
theorem no_collision_if_milder_applied (c : Case) (h : 20220401 ≤ c.rulingDay) : ¬ Collide cantonalUnlessMilder ceiling c :=
  fun hc => absurd hc.1.1.2 (Nat.not_lt.2 h)

/-- Who is fined as the responsible person in a legal person has the limit of 20.000 KM, and čl. 22 st. 5, first limb, does not apply. -/
theorem no_collision_if_responsible_person (c : Case) (h : c.naturalPerson = false) : ¬ Collide cantonal ceiling c :=
  fun hc => Bool.false_ne_true (h.symm.trans hc.2.1.1.1)

/-- A late yearly declaration (tač. a) is outside the finding. -/
theorem no_collision_yearly (c : Case) (h : c.breach = .yearlyLate) : ¬ Collide cantonal ceiling c := by
  intro hc
  have hb := hc.1.1.2.1
  rw [h] at hb
  rcases hb with e | e | e <;> exact Breach.noConfusion e

/-- Čl. 22 st. 5 if it bound the legislator only and asked nothing of the court. -/
def ceilingForLegislator : Norm Case Fine :=
  { ceiling with scope := fun _ => False }

theorem no_conflict_if_legislator_only : ¬ GenuineConflict cantonal ceilingForLegislator :=
  fun ⟨_, h, _⟩ => h.2.1.1

end BihLaw.Findings.Bih4250
