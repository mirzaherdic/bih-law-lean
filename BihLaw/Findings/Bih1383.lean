import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1383: end of employment by age of an employee (namještenik) in Županija Posavska: at 65 whatever the service (čl. 48 tač. b, 72) vs at 65 with 15 years of insurance or 20 of pensionable service (FBiH Zakon o namještenicima čl. 70 st. 1 tač. 4)

Formalized in MH-1013.

Posavina Zakon o državnim službenicima i namještenicima:
* čl. 48: 'Državnom službeniku prestaje radni odnos u tijelu državne službe u sljedećim slučajevima: … b) kada navrši 65 godina života,
  odnosno navrši 40 godina mirovinskog staža bez obzira na godine života;'.
* čl. 72: the provisions on, among others, 'plaće i naknade …, prestanak radnog odnosa, stegovnu odgovornost, kazneni postupak'
  'primjenjuju se i na namještenike u tijelima državne službe, ako ovim Zakonom nije drugačije propisano'. Chapter III (employees)
  has no other rule on the matter.

FBiH Zakon o namještenicima (ZN):
* čl. 70 st. 1 (as worded by 103/21): 'Namješteniku prestaje radni odnos u organu državne službe u sljedećim slučajevima i to: … 4) kada
  navrši 65 godina života i najmanje 15 godina staža osiguranja, odnosno najmanje 20 godina penzijskog staža ili kada navrši 40 godina
  staža osiguranja bez obzira na godine života.' No other item speaks of age or length of service.

Does ZN bind the canton? Yes, by its own čl. 1, as long as the Constitutional Court of FBiH has not found ZN itself
unconstitutional (Ustav FBiH čl. IV.C.12 tač. b; a court that doubts a law refers it to that Court, čl. IV.C.11). U-27/09 (34/10)
struck 'kantona, grada i općine' from čl. 1 st. 1 of the Zakon o državnoj službi only. Its reasoning (employment of officials is
social policy, a joint competence; the Parliament may not regulate it alone for other levels) would fit ZN; if the Court applied it
to ZN, this pair would fall.

Modelling choices.
* Conduct: whether employment is ended on the ground of age or length of service. The other cases of both lists (agreement, notice,
  incapacity, …) are left out of the conduct, for both laws alike.
* ZN's list is closed ('u sljedećim slučajevima i to'), so an employee who does not meet tač. 4 may not be dismissed for age: the norm is a duty
  in both directions. If the list were only examples, ZN would not forbid the end and the pair would fall (`apart_if_open_list`). The
  federal Zakon o radu, which applies beside ZN (čl. 2), also ties the end at 65 to 15 years of insurance (its čl. 94 st. 1 tač. c).
* 'navrši 65 godina života i najmanje 15 godina staža osiguranja, odnosno najmanje 20 godina penzijskog staža' is read as 65 years with
  either length of service. The witness meets no part of tač. 4 on any grouping of its words (`witness_meets_nothing`).
* Priority: two legal orders, so *specialis* and *posterior* do not order the norms, and neither text gives way to the other ('ako ovim
  Zakonom nije drugačije propisano' in čl. 72 looks only to the cantonal law itself) (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1383

open BihLaw

def zpSource (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law,
    act := "Zakon o državnim službenicima i namještenicima u tijelima državne službe u Županiji Posavskoj",
    gazette := "Narodne novine Županije Posavske 9/13, 11/13, 2/14, 6/17", article }

def znSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/05, 103/21", article }

/-- An employee and the length of service, in completed years. -/
structure Employee where
  /-- A cantonal or municipal administrative body of the canton (čl. 1 st. 2, ZN čl. 1). -/
  inCanton : Bool
  /-- A 'namještenik' (čl. 1 st. 4, ZN čl. 3). -/
  employee : Bool
  /-- 'godine života' -/
  age : Nat
  /-- 'staž osiguranja' -/
  insurance : Nat
  /-- 'mirovinski staž', 'penzijski staž' -/
  pensionable : Nat
  deriving DecidableEq, Repr

/-- What the head decides. -/
inductive Decision where
  /-- employment ends because of age or length of service -/
  | ends
  /-- it does not end on that ground -/
  | continues
  deriving DecidableEq, Repr

/-- The case of čl. 48 tač. b. -/
def cantonalGround (e : Employee) : Prop := 65 ≤ e.age ∨ 40 ≤ e.pensionable

/-- The case of ZN čl. 70 st. 1 tač. 4. -/
def federalGround (e : Employee) : Prop :=
  (65 ≤ e.age ∧ (15 ≤ e.insurance ∨ 20 ≤ e.pensionable)) ∨ 40 ≤ e.insurance

/-- Čl. 48 tač. b through čl. 72 (quoted above).

Conditions encoded: a body of the canton; an employee; 65 years of age, or 40 years of pensionable service. Compliant: employment ends. -/
def cantonal : Norm Employee Decision :=
  { source := zpSource "čl. 48 tač. b, čl. 72"
    enacted := 20131128
    scope := fun e => e.inCanton = true ∧ e.employee = true ∧ cantonalGround e
    deontic := .duty fun _ d => d = .ends }

/-- ZN čl. 70 st. 1 tač. 4 with čl. 1 (quoted above).

Conditions encoded: a cantonal, city or municipal body; an employee. Compliant: employment ends on this ground exactly in the case of
tač. 4 (a closed list). -/
def federal : Norm Employee Decision :=
  { source := znSource "čl. 70 st. 1 tač. 4"
    enacted := 20050816
    scope := fun e => e.inCanton = true ∧ e.employee = true
    deontic := .duty fun e d => d = .ends ↔ federalGround e }

/-- Every employee of 65 (or 40 years of pensionable service) outside tač. 4 is a collision. -/
theorem collide (e : Employee) (h : cantonal.scope e) (hn : ¬ federalGround e) : Collide cantonal federal e :=
  ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl ⟨h.1, h.2.1⟩, fun _ ⟨h₁, h₂⟩ => hn (h₂.1 h₁)⟩

/-- Witness: an employee of a cantonal body turns 65 with ten years of insurance and pensionable service. -/
def witness : Employee :=
  { inCanton := true, employee := true, age := 65, insurance := 10, pensionable := 10 }

/-- No length of service named in tač. 4 is reached, however its words are grouped. -/
theorem witness_meets_nothing : ¬ 15 ≤ witness.insurance ∧ ¬ 20 ≤ witness.pensionable ∧ ¬ 40 ≤ witness.insurance := by decide

/-- In the witness the cantonal law ends employment at 65; ZN does not let it end for age before one of its lengths of service is
reached. Both articles reach the employee: a cantonal body, 65 years of age. -/
theorem conflict : GenuineConflict cantonal federal :=
  ⟨witness, collide witness ⟨rfl, rfl, Or.inl (by decide)⟩ (by unfold federalGround; decide),
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: at 65 with 15 years of insurance both laws end employment. -/
theorem no_collision_with_service (e : Employee) (ha : 65 ≤ e.age) (hi : 15 ≤ e.insurance) : ¬ Collide cantonal federal e :=
  fun ⟨_, _, h⟩ => h .ends ⟨rfl, ⟨fun _ => Or.inl ⟨ha, Or.inl hi⟩, fun _ => rfl⟩⟩

/-- The reading not followed: ZN's list is not closed, so it only orders the end in the case of tač. 4. -/
def federalOpen : Norm Employee Decision :=
  { federal with deontic := .duty fun e d => federalGround e → d = .ends }

/-- On that reading the head can end employment and meet both. -/
theorem apart_if_open_list (e : Employee) : ¬ Collide cantonal federalOpen e :=
  fun ⟨_, _, h⟩ => h .ends ⟨rfl, fun _ => rfl⟩

end BihLaw.Findings.Bih1383
