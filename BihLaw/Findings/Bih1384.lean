import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1384: end of employment by age of an employee (namještenik) in Kanton 10: at 65 whatever the service (Kanton 10 Zakon o državnim službenicima i namještenicima čl. 66 st. 1 tač. b, 98) vs at 65 with 15 years of insurance or 20 of pensionable service (FBiH Zakon o namještenicima čl. 70 st. 1 tač. 4)

Formalized in MH-1015.

Kanton 10 Zakon o državnim službenicima i namještenicima:
* čl. 66 st. 1: 'Državnom službeniku prestaje radni odnos u tijelu državne službe u sljedećim slučajevima: … b) kada navrši 65 godina
  života bez obzira na godine mirovinskog staža, odnosno kada navrši 40 godina mirovinskog staža bez obzira na godine života- na dan
  dostave pravomoćnog rješenja o prestanku radnog odnosa zbog ispunjenja navedenih uvjeta; … n) i u drugim slučajevima propisanim
  posebnim zakonom.'
* čl. 98: 'Odredbe ovog zakona koje se odnose na prava i dužnosti državnih službenika: … prestanak radnog odnosa, stegovnu
  odgovornost, kazneni postupak, … i druge odgovarajuće odredbe shodno se primjenjuju i na namještenike u tijelima državne službe, ako
  ovim zakonom nije drukčije propisano.' Dio treći (employees) has no other rule on the matter.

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
* Bodies: the bodies of the civil service of the canton itself (Kanton 10 čl. 1 st. 1), in both norms. Municipalities (čl. 1 st. 2) and the
  services of čl. 112 are left out: there a special law that provides otherwise
  goes first ('ako posebnim zakonom nije drukčije propisano', čl. 112), and ZN may be one.
* 'namještenik': under Kanton 10 čl. 1 st. 4 one who does 'dopunski poslovi temeljne djelatnosti'; ZN čl. 3 with 6 also covers
  auxiliary work. The field means a person who is a 'namještenik' under both.
* Kanton 10 čl. 66 st. 1 tač. n takes in cases of a special law. It adds grounds for ending employment and removes none, so tač. b still ends
  it where ZN does not.
* Priority: two legal orders, so *specialis* and *posterior* do not order the norms, and neither text gives way to the other in a
  cantonal body ('ako ovim zakonom nije drukčije propisano' in čl. 98 looks only to the cantonal law itself) (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1384

open BihLaw

def k10Source (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law,
    act := "Zakon o državnim službenicima i namještenicima u tijelima državne službe u Hercegbosanskoj županiji",
    gazette := "Narodne novine Hercegbosanske županije 1/14, 5/16, 1/22, 10/22", article }

def znSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/05, 103/21", article }

/-- An employee and the length of service, in completed years. -/
structure Employee where
  /-- A body of the civil service of the canton (Kanton 10 čl. 1 st. 1, ZN čl. 1). -/
  cantonalBody : Bool
  /-- A 'namještenik' (Kanton 10 čl. 1 st. 4, ZN čl. 3). -/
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

/-- The case of Kanton 10 čl. 66 st. 1 tač. b. -/
def cantonalGround (e : Employee) : Prop := 65 ≤ e.age ∨ 40 ≤ e.pensionable

/-- The case of ZN čl. 70 st. 1 tač. 4. -/
def federalGround (e : Employee) : Prop :=
  (65 ≤ e.age ∧ (15 ≤ e.insurance ∨ 20 ≤ e.pensionable)) ∨ 40 ≤ e.insurance

/-- Kanton 10 čl. 66 st. 1 tač. b through čl. 98 (quoted above).

Conditions encoded: a body of the canton; an employee; 65 years of age, or 40 years of pensionable service. Compliant: employment ends. -/
def cantonal : Norm Employee Decision :=
  { source := k10Source "čl. 66 st. 1 tač. b, čl. 98"
    enacted := 20140121
    scope := fun e => e.cantonalBody = true ∧ e.employee = true ∧ cantonalGround e
    deontic := .duty fun _ d => d = .ends }

/-- ZN čl. 70 st. 1 tač. 4 with čl. 1 (quoted above).

Conditions encoded: a body of the canton; an employee. Compliant: employment ends on this ground exactly in the case of
tač. 4 (a closed list). -/
def federal : Norm Employee Decision :=
  { source := znSource "čl. 70 st. 1 tač. 4"
    enacted := 20050816
    scope := fun e => e.cantonalBody = true ∧ e.employee = true
    deontic := .duty fun e d => d = .ends ↔ federalGround e }

/-- Every employee of 65 (or 40 years of pensionable service) outside tač. 4 is a collision. -/
theorem collide (e : Employee) (h : cantonal.scope e) (hn : ¬ federalGround e) : Collide cantonal federal e :=
  ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl ⟨h.1, h.2.1⟩, fun _ ⟨h₁, h₂⟩ => hn (h₂.1 h₁)⟩

/-- Witness: an employee of a cantonal body turns 65 with ten years of insurance and pensionable service. -/
def witness : Employee :=
  { cantonalBody := true, employee := true, age := 65, insurance := 10, pensionable := 10 }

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

end BihLaw.Findings.Bih1384
