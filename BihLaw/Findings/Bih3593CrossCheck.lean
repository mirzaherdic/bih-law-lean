import BihLaw.Defeasible

/-!
# BIH-3593, second formalization (MH-2527)

Written from the claim and the articles alone. RS Zakon o doprinosima gives the persons of čl. 3 st. 1 tač. 12 (textile, clothing and
leather workers with a wage below the average) a base of 25% of the average gross wage (čl. 16 st. 1), and the persons of tač. 13 (workers an
employer with its seat in the Republic sent to work abroad) the lowest wage in the Republic (čl. 16a).

Readings, each with a control:

* **Item 12 names no place of work.** A worker of a textile employer who is sent abroad stays employed in that production. If item 12
  ended with the sending, nothing would collide: `no_collision_if_item12_ends_abroad`.
* **The items cross.** Item 13 also covers other trades and higher wages, item 12 also workers who stay. An amending law added item 13 and
  čl. 16a later, but provisions of one consolidated act are not ordered by date. If čl. 16a were an exception of čl. 16 st. 1, nothing
  would collide: `no_collision_if_sending_base_is_exception`.
* **Two figures.** The lowest wage is set by the Government (Zakon o radu čl. 127), the average is published by the statistical office.
  The bases agree only if the lowest wage is exactly a quarter of the average: `collide_iff`.
-/

namespace BihLaw.Findings.Bih3593CrossCheck

/-- A worker and one month's wage. Amounts are in fening. -/
structure Situation where
  /-- A resident of the Republic in the sense of čl. 9 (st. 3: also who is sent abroad to work for a resident). -/
  resident : Bool
  /-- Employed in the production of textile, clothing, leather or leather goods by the Republic's classification. -/
  textileLeather : Bool
  /-- The employer has its seat in the Republic. -/
  employerSeatInRepublic : Bool
  /-- Registered in the Jedinstveni sistem registracije, kontrole i naplate doprinosa. -/
  registered : Bool
  /-- That employer sent the worker to work abroad, and the sending lasts. -/
  sentAbroad : Bool
  /-- The income is no taxable income or is exempt from income tax (čl. 21 st. 1). -/
  exemptIncome : Bool
  /-- The worker's gross wage for the month. -/
  wage : Nat
  /-- The average gross wage in the Republic for the previous year, as published. -/
  average : Nat
  /-- The lowest wage in the Republic set for the month. -/
  lowest : Nat
  deriving Repr, DecidableEq

def art (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o doprinosima"
    gazette := "Službeni glasnik Republike Srpske 114/17, 112/19, 49/21, 119/21, 56/22, 132/22, 112/23, 110/24, 114/25"
    article }

/-- čl. 21 st. 1: "Doprinosi se ne plaćaju na prihode koji ne predstavljaju dohodak ili koji su oslobođeni plaćanja poreza na dohodak". -/
def exempt : Exception Situation := { source := art "čl. 21 st. 1", holds := fun s => s.exemptIncome = true }

/-- čl. 16 st. 1: "Osnovica doprinosa za obveznike doprinosa iz člana 3. stav 1. tačka 12) ovog zakona iznosi 25% prosječne bruto plate u
Republici za prethodnu godinu". Item 12: "lice zaposleno u oblasti proizvodnje tekstila, odjeće, kože i proizvoda od kože, u skladu sa
klasifikacijom djelatnosti Republike, a koje ostvaruje platu manju od prosječne bruto plate u Republici za prethodnu godinu". The
conduct is the base taken: four times the base is the average. -/
def textileBase : Norm Situation Nat :=
  { source := art "čl. 16 st. 1"
    scope := fun s => s.resident = true ∧ s.textileLeather = true ∧ s.wage < s.average
    exceptions := [exempt]
    deontic := .duty fun s base => 4 * base = s.average }

/-- čl. 16a: "Osnovica doprinosa za lica iz člana 3. stav 1. tačka 13) ovog zakona je najniža plata u Republici koja je utvrđena za mjesec
za koji se doprinosi obračunavaju." Item 13: "lica koja su zaposlena kod poslodavca sa sjedištem u Republici Srpskoj, prijavljena u
Jedinstveni sistem registracije, kontrole i naplate doprinosa i od strane tog poslodavca upućena na rad u inostranstvo, dok traje
upućivanje". -/
def sentBase : Norm Situation Nat :=
  { source := art "čl. 16a"
    scope := fun s => s.resident = true ∧ s.employerSeatInRepublic = true ∧ s.registered = true ∧ s.sentAbroad = true
    exceptions := [exempt]
    deontic := .duty fun s base => base = s.lowest }

/-- A shoe factory in the Republic sends a registered worker abroad for a month, for 1.500 KM gross; the average is 2.000 KM and the lowest
wage 1.000 KM (round figures, chosen for the example; `collide_iff` holds for any). -/
def witness : Situation :=
  { resident := true, textileLeather := true, employerSeatInRepublic := true, registered := true, sentAbroad := true
    exemptIncome := false, wage := 150000, average := 200000, lowest := 100000 }

/-- Where both articles apply they collide exactly when the lowest wage is not a quarter of the average. -/
theorem collide_iff (s : Situation) (ha : textileBase.applies s) (hb : sentBase.applies s) :
    Collide textileBase sentBase s ↔ 4 * s.lowest ≠ s.average := by
  constructor
  · intro h e
    exact h.2.2 s.lowest ⟨e, rfl⟩
  · intro h
    refine ⟨ha, hb, ?_⟩
    intro base ⟨h₁, h₂⟩
    have h₁' : 4 * base = s.average := h₁
    have h₂' : base = s.lowest := h₂
    omega

theorem unsettled : ¬ Settled textileBase sentBase ∧ ¬ Settled sentBase textileBase := by
  apply unsettled_within_act_of_incomparable (a := textileBase) (b := sentBase) rfl
  · exact not_moreSpecific_of (t := { witness with sentAbroad := false })
      (by simp [textileBase, witness]) (by simp [sentBase])
  · exact not_moreSpecific_of (t := { witness with textileLeather := false })
      (by simp [sentBase, witness]) (by simp [textileBase])
  all_goals exact fun _ h => h

/-- The worker is liable under item 12 (the trade, a wage below the average) and under item 13 (sent abroad by the employer in the
Republic). The base must be 500 KM and 1.000 KM. Neither item is narrower and nothing in the act orders them. -/
theorem conflict : GenuineConflict textileBase sentBase :=
  ⟨witness, (collide_iff witness
    ⟨by simp [textileBase, witness], by simp [textileBase, exempt, witness]⟩
    ⟨by simp [sentBase, witness], by simp [sentBase, exempt, witness]⟩).2 (by decide), unsettled⟩

/-- Control: if item 12 no longer covered a worker who is sent abroad, no worker would fall under both. -/
theorem no_collision_if_item12_ends_abroad (s : Situation) :
    ¬ Collide { textileBase with scope := fun s => textileBase.scope s ∧ s.sentAbroad = false } sentBase s := by
  intro ⟨ha, hb, _⟩
  have h₁ : s.sentAbroad = false := ha.1.2
  have h₂ : s.sentAbroad = true := hb.1.2.2.2
  simp [h₁] at h₂

/-- Control: if čl. 16a were an exception of čl. 16 st. 1, nothing would collide. The act does not say so. -/
theorem no_collision_if_sending_base_is_exception (s : Situation) :
    ¬ Collide { textileBase with exceptions := [exempt, { source := art "čl. 16a", holds := sentBase.scope }] } sentBase s :=
  fun h => h.1.2 _ (List.mem_cons_of_mem _ (List.mem_cons_self ..)) h.2.1.1

end BihLaw.Findings.Bih3593CrossCheck
