import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-3200, cross-check (MH-2503)

Written from the claim and the articles alone, before the first formalization was opened.

* Zakon o akcizama u Bosni i Hercegovini, čl. 41 st. 2: a legal person or entrepreneur that does not file the
  excise return in the time limit of čl. 27 is fined "u iznosu od 300 KM".
* Zakon o prekršajima (state), čl. 19 st. 2, as replaced by 36/14 čl. 5: the lowest fine that may be laid down is
  30 KM for a natural person, 50 KM for a responsible person and 500 KM for a legal person.

Both are modelled whole: čl. 41 st. 2 with both of its offenders, čl. 19 st. 2 with all three of its floors, so that
neither looks more special than it is because a limb was left out.

**Dates.** The sentence of čl. 41 st. 2 stands with the same words and amount in the first text of the excise law (49/09); the
amending laws did not change it. The floor of 500 KM was written by 36/14. So the special provision is the
earlier one and the general provision the later one.
-/

namespace BihLaw.Findings.Bih3200CrossCheck

open BihLaw BihLaw.Patterns

/-- Who committed the misdemeanour, in the classes of čl. 19 st. 2. An entrepreneur is a natural person
(excise law čl. 3 tač. b: "preduzetnik - svako fizičko lice koje je kod nadležnog organa registrirano …"). -/
inductive Offender where
  | naturalPerson
  | responsiblePerson
  | legalPerson
  deriving DecidableEq, Repr

/-- The regulation that lays the misdemeanour down (Zakon o prekršajima čl. 4). -/
inductive LaidDownBy where
  | stateLaw
  | councilOfMinistersDecision
  /-- an entity, cantonal, Brčko or municipal regulation: outside the state law (čl. 1) -/
  | otherLegalOrder
  deriving DecidableEq, Repr

/-- How the fine is laid down: čl. 19 st. 1 (a range or a fixed amount) or st. 6 (taxes and customs: a multiple of
the obligation, or a percentage or multiple of the value of the goods). -/
inductive FineForm where
  | fixedOrRange
  | multipleOrPercentage
  deriving DecidableEq, Repr

/-- A misdemeanour and its offender. -/
structure Case where
  offender : Offender
  laidDownBy : LaidDownBy
  form : FineForm
  /-- registered for production, import and/or trade in excise products (excise law čl. 3 tač. a, b) -/
  registeredForExcise : Bool
  /-- produces in BiH excise products of čl. 4 st. 2 other than coffee: the taxpayer-producer of čl. 12 st. 1
  and čl. 27 st. 2 -/
  taxpayerProducer : Bool
  /-- the day of the month after the tax period on which the return was filed; `none`: never filed -/
  returnFiledOn : Option Nat
  /-- at least negligence (Zakon o prekršajima čl. 2 st. 3) -/
  atFault : Bool
  /-- BiH, an entity, Brčko District or a canton, or a municipality exercising its public powers
  (Zakon o prekršajima čl. 15d st. 1 and 2) -/
  exemptPublicBody : Bool
  deriving DecidableEq, Repr

/-- čl. 27 st. 3: "Prijavu iz stava (2) ovog člana poreski obveznik podnosi UIO do 10. u mjesecu po isteku
poreskog perioda." The tenth itself is read as in time. -/
def FiledInTime (s : Case) : Prop :=
  ∃ d, s.returnFiledOn = some d ∧ d ≤ 10

/-- čl. 15d st. 1 and 2: "Bosna i Hercegovina, Federacija Bosne i Hercegovine, Republika Srpska, Brčko Distrikt Bosne i
Hercegovine i kanton ne mogu prekršajno odgovarati."; municipalities answer only for acts "koje ne ulaze u
izvršavanje njihovih javnih ovlaštenja". -/
def publicBodies : Exception Case where
  source := { jurisdiction := .state, rank := .law, act := "Zakon o prekršajima",
              gazette := "Službeni glasnik BiH 41/07, 18/12, 36/14, 81/15, 65/20", article := "čl. 15d st. 1 i 2" }
  holds := fun s => s.exemptPublicBody = true

/-- čl. 19 st. 6: "Za prekršaj iz oblasti poreza i carina, novčane kazne mogu se propisati u višestrukom iznosu
poreske ili carinske obaveze …, ili kao procenat ili višestruki iznos vrijednosti robe …". Such a fine has no
nominal amount to hold against the floor; read as an exception to st. 2. It does not reach a tax fine laid down as a
fixed amount. -/
def formulaFines : Exception Case where
  source := { jurisdiction := .state, rank := .law, act := "Zakon o prekršajima",
              gazette := "Službeni glasnik BiH 41/07, 18/12, 36/14, 81/15, 65/20", article := "čl. 19 st. 6" }
  holds := fun s => s.form = .multipleOrPercentage

/-- **Zakon o akcizama čl. 41 st. 2**: "Novčanom kaznom u iznosu od 300 KM kaznit će se za prekršaj pravno lice i
preduzetnik ako ne podnesu prijavu akcize u roku iz člana 27. ovog zakona."

Conditions: a legal person or an entrepreneur registered for excise products (čl. 3 tač. a, b); a taxpayer-producer, who
owes the monthly return (čl. 12 st. 1, čl. 27 st. 2), also for a month without liability (čl. 27 st. 4); no return
by the tenth (čl. 27 st. 3); fault (Zakon o prekršajima čl. 2 st. 3). The fine is laid down by a law of BiH as a fixed amount.
In force on the eighth day after 22. 6. 2009 (čl. 48). -/
def exciseFine : Norm Case (Qty .fening) where
  source := { jurisdiction := .state, rank := .law, act := "Zakon o akcizama u Bosni i Hercegovini",
              gazette := "Službeni glasnik BiH 49/09, 49/14, 60/14, 91/17, 50/22", article := "čl. 41 st. 2" }
  enacted := 20090630
  scope := fun s =>
    (s.offender = .legalPerson ∨ s.offender = .naturalPerson) ∧ s.registeredForExcise = true ∧
    s.taxpayerProducer = true ∧ ¬ FiledInTime s ∧ s.atFault = true ∧
    s.laidDownBy = .stateLaw ∧ s.form = .fixedOrRange
  exceptions := [publicBodies]
  deontic := exactly fun _ => km 300

/-- The three floors of čl. 19 st. 2. -/
def lowestFine : Offender → Qty .fening
  | .naturalPerson => km 30
  | .responsiblePerson => km 50
  | .legalPerson => km 500

/-- **Zakon o prekršajima čl. 19 st. 2** (36/14 čl. 5): "Fizičkom licu može se propisati novčana kazna u najmanjem
iznosu od 30,00 KM, odgovornom licu u pravnom licu u najmanjem iznosu od 50,00 KM, a pravnom licu u najmanjem
iznosu od 500,00 KM."

Conditions: a misdemeanour laid down by a law of BiH or a decision of the Council of Ministers (čl. 1, 4). A fixed amount is a
fine under the article (st. 1: "u određenom rasponu ili u fiksnom iznosu"). The conduct is the amount at which the
fine stands for the offender. In force on the eighth day after 12. 5. 2014 (36/14 čl. 8); that law has no clause
sparing fines already laid down, and none on which law prevails. -/
def fineFloor : Norm Case (Qty .fening) where
  source := { jurisdiction := .state, rank := .law, act := "Zakon o prekršajima",
              gazette := "Službeni glasnik BiH 41/07, 18/12, 36/14, 81/15, 65/20", article := "čl. 19 st. 2" }
  enacted := 20140520
  scope := fun s => s.laidDownBy = .stateLaw ∨ s.laidDownBy = .councilOfMinistersDecision
  exceptions := [formulaFines, publicBodies]
  deontic := atLeast fun s => lowestFine s.offender

/-- A registered company that produces an excise product in BiH and, by negligence, never files its return for a month. -/
def witness : Case where
  offender := .legalPerson
  laidDownBy := .stateLaw
  form := .fixedOrRange
  registeredForExcise := true
  taxpayerProducer := true
  returnFiledOn := none
  atFault := true
  exemptPublicBody := false

theorem witness_collides : Collide exciseFine fineFloor witness := by
  refine ⟨⟨⟨Or.inl rfl, rfl, rfl, ?_, rfl, rfl, rfl⟩, ?_⟩, ⟨Or.inl rfl, ?_⟩, ?_⟩
  · intro ⟨d, h, _⟩
    cases h
  · simp [exciseFine, publicBodies, witness]
  · simp [fineFloor, formulaFines, publicBodies, witness]
  · intro c ⟨h₁, h₂⟩
    have a : c = km 300 := h₁
    have b : (km 500).val ≤ c.val := h₂
    subst a
    exact absurd b (by decide)

/-- The excise provision is the special one: each of its cases is a misdemeanour of a law of BiH, and not the reverse. -/
theorem excise_special : PrevailsBy .specialis exciseFine fineFloor :=
  ⟨rfl, rfl, fun _ h => Or.inl h.2.2.2.2.2.1,
    { witness with atFault := false }, Or.inl rfl, fun h => by cases h.2.2.2.2.1⟩

/-- The floor is the later one (36/14 against 49/09). -/
theorem floor_later : PrevailsBy .posterior fineFloor exciseFine :=
  ⟨rfl, rfl, by decide, by decide, by decide⟩

/-- **The conflict.** A registered company that produces excise products does not file its return by the tenth. Čl. 41 st. 2
of the excise law fines it exactly 300 KM; čl. 19 st. 2 of the misdemeanour law lets no fine for a legal
person stand below 500 KM. No amount is both. Both are state laws; the special one is earlier, the general one
later, and neither says which prevails, so no rule settles it. -/
theorem conflict : GenuineConflict exciseFine fineFloor :=
  ⟨witness, witness_collides, unsettled_specialis_posterior excise_special floor_later⟩

/-- Control: for an entrepreneur, a natural person, 300 KM is above the floor of 30 KM: no collision. -/
theorem entrepreneur_no_collision (s : Case) (h : s.offender = .naturalPerson) :
    ¬ Collide exciseFine fineFloor s := by
  intro hc
  apply hc.2.2 (km 300)
  refine ⟨rfl, ?_⟩
  show (lowestFine s.offender).val ≤ (km 300).val
  rw [h]
  decide

end BihLaw.Findings.Bih3200CrossCheck
