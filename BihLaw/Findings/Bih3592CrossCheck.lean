import BihLaw.Defeasible

/-!
# BIH-3592, second formalization (MH-2527)

Written from the claim and the articles alone. RS Zakon o doprinosima lists the persons liable for contributions in čl. 3 st. 1 and
gives some items a base of their own: item 12 (textile, clothing and leather workers with a wage below the average) 25% of the average
gross wage (čl. 16 st. 1), item 4 (workers of a non-resident employer in the Republic) at least that average (čl. 13 st. 2).

Readings, each with a control:

* **Item 12 names no employer.** It covers whoever is "zaposleno u oblasti proizvodnje tekstila, odjeće, kože i proizvoda od kože", also
  at a non-resident. If it meant only workers of resident employers nothing would collide: `no_collision_if_item12_needs_resident_employer`.
* **The items cross.** Item 4 also covers other trades and higher wages, item 12 also workers of resident employers, and no words order
  them. If the base of item 12 were an exception of čl. 13 st. 2, nothing would collide: `no_collision_if_textile_base_is_exception`.
* **One average.** Both articles take the average gross wage "za prethodnu godinu" that the Republic's statistical office published;
  čl. 16 adds "posljednjem". They are one figure once the figure for the previous year is published.
* The floor of čl. 10a is for item 1 only, and čl. 16 st. 3 concerns 2018 only; neither is used.
-/

namespace BihLaw.Findings.Bih3592CrossCheck

/-- A worker and one month's wage. Amounts are in fening. -/
structure Situation where
  /-- A resident of the Republic in the sense of čl. 9 (insured there), which čl. 3 st. 1 asks of every item. -/
  resident : Bool
  /-- Employed in the production of textile, clothing, leather or leather goods by the Republic's classification. -/
  textileLeather : Bool
  /-- Employed on the territory of the Republic. -/
  worksInRepublic : Bool
  /-- The employer is a non-resident person, an international organization or a foreign diplomatic or consular mission. -/
  nonResidentEmployer : Bool
  /-- An international treaty provides otherwise (end of item 4). -/
  treatyOtherwise : Bool
  /-- The income is no taxable income or is exempt from income tax (čl. 21 st. 1). -/
  exemptIncome : Bool
  /-- The worker's gross wage for the month. -/
  wage : Nat
  /-- The average gross wage in the Republic for the previous year, as published. -/
  average : Nat
  deriving Repr, DecidableEq

def art (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o doprinosima"
    gazette := "Službeni glasnik Republike Srpske 114/17, 112/19, 49/21, 119/21, 56/22, 132/22, 112/23, 110/24, 114/25"
    article }

/-- čl. 21 st. 1: "Doprinosi se ne plaćaju na prihode koji ne predstavljaju dohodak ili koji su oslobođeni plaćanja poreza na dohodak". -/
def exempt : Exception Situation := { source := art "čl. 21 st. 1", holds := fun s => s.exemptIncome = true }

/-- čl. 3 st. 1 tač. 4, "ako međunarodnim ugovorom nije drugačije određeno". -/
def treaty : Exception Situation := { source := art "čl. 3 st. 1 tač. 4", holds := fun s => s.treatyOtherwise = true }

/-- čl. 16 st. 1: "Osnovica doprinosa za obveznike doprinosa iz člana 3. stav 1. tačka 12) ovog zakona iznosi 25% prosječne bruto plate u
Republici za prethodnu godinu". Item 12: "lice zaposleno u oblasti proizvodnje tekstila, odjeće, kože i proizvoda od kože, u skladu sa
klasifikacijom djelatnosti Republike, a koje ostvaruje platu manju od prosječne bruto plate u Republici za prethodnu godinu". The
conduct is the base taken: four times the base is the average. -/
def textileBase : Norm Situation Nat :=
  { source := art "čl. 16 st. 1", enacted := 20180101
    scope := fun s => s.resident = true ∧ s.textileLeather = true ∧ s.wage < s.average
    exceptions := [exempt]
    deontic := .duty fun s base => 4 * base = s.average }

/-- čl. 13 st. 2: "Osnovica doprinosa za obveznike doprinosa iz člana 3. stav 1. tačka 4) ovog zakona iznosi najmanje prosječnu bruto platu
u Republici za prethodnu godinu". Item 4: "koje je na teritoriji Republike zaposleno kod pravnog ili fizičkog lica – nerezidenta
Republike, međunarodne organizacije i ustanove ili stranog diplomatskog ili konzularnog predstavništva". -/
def nonResidentBase : Norm Situation Nat :=
  { source := art "čl. 13 st. 2", enacted := 20180101
    scope := fun s => s.resident = true ∧ s.worksInRepublic = true ∧ s.nonResidentEmployer = true
    exceptions := [exempt, treaty]
    deontic := .duty fun s base => s.average ≤ base }

/-- A seamstress insured in the Republic sews there for a foreign company, for 1.500 KM gross; the average is 2.000 KM (round figures,
chosen for the example; `collide_of_applies` needs none). -/
def witness : Situation :=
  { resident := true, textileLeather := true, worksInRepublic := true, nonResidentEmployer := true, treatyOtherwise := false
    exemptIncome := false, wage := 150000, average := 200000 }

/-- Wherever both articles apply they collide, whatever the average: item 12 itself makes the average more than nothing. -/
theorem collide_of_applies (s : Situation) (ha : textileBase.applies s) (hb : nonResidentBase.applies s) :
    Collide textileBase nonResidentBase s := by
  refine ⟨ha, hb, ?_⟩
  intro base ⟨h₁, h₂⟩
  have h₀ : s.wage < s.average := ha.1.2.2
  have h₁' : 4 * base = s.average := h₁
  have h₂' : s.average ≤ base := h₂
  omega

theorem unsettled : ¬ Settled textileBase nonResidentBase ∧ ¬ Settled nonResidentBase textileBase := by
  apply unsettled_within_act_of_incomparable (a := textileBase) (b := nonResidentBase) rfl
  · exact not_moreSpecific_of (t := { witness with nonResidentEmployer := false })
      (by simp [textileBase, witness]) (by simp [nonResidentBase])
  · exact not_moreSpecific_of (t := { witness with textileLeather := false })
      (by simp [nonResidentBase, witness]) (by simp [textileBase])
  all_goals exact fun _ h => h

/-- The seamstress is liable under item 12 (her trade, a wage below the average) and under item 4 (work in the Republic for a
non-resident). Her base must be 500 KM and at least 2.000 KM. Neither item is narrower and nothing in the act orders them. -/
theorem conflict : GenuineConflict textileBase nonResidentBase :=
  ⟨witness, collide_of_applies witness
    ⟨by simp [textileBase, witness], by simp [textileBase, exempt, witness]⟩
    ⟨by simp [nonResidentBase, witness], by simp [nonResidentBase, exempt, treaty, witness]⟩, unsettled⟩

/-- Control: if item 12 covered only workers of resident employers, no worker would fall under both. -/
theorem no_collision_if_item12_needs_resident_employer (s : Situation) :
    ¬ Collide { textileBase with scope := fun s => textileBase.scope s ∧ s.nonResidentEmployer = false } nonResidentBase s := by
  intro ⟨ha, hb, _⟩
  have h₁ : s.nonResidentEmployer = false := ha.1.2
  have h₂ : s.nonResidentEmployer = true := hb.1.2.2
  simp [h₁] at h₂

/-- Control: if the base for item 12 were an exception of čl. 13 st. 2, nothing would collide. The act does not say so. -/
theorem no_collision_if_textile_base_is_exception (s : Situation) :
    ¬ Collide textileBase
      { nonResidentBase with exceptions := [exempt, treaty, { source := art "čl. 16 st. 1", holds := textileBase.scope }] } s :=
  fun h => h.2.1.2 _ (List.mem_cons_of_mem _ (List.mem_cons_of_mem _ (List.mem_cons_self ..))) h.1.1

end BihLaw.Findings.Bih3592CrossCheck
