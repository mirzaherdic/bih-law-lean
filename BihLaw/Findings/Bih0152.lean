import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0152 (rejected): the Fund 'may pay' emergency care in non-contracted institutions (ZZO čl. 46 st. 3) vs the Fund fined for not paying it (ZZO čl. 112 st. 1 tač. 7)

Zakon o obaveznom zdravstvenom osiguranju (RS; Službeni glasnik Republike Srpske 93/22, 132/22, 67/26;
not an official consolidated text, the corpus's consolidation; čl. 46 as replaced by 67/26 čl. 19).
Examined in MH-128.

Čl. 46 st. 3: 'Zdravstvenim ustanovama u Republici sa kojima nije zaključen ugovor o pružanju i finansiranju
zdravstvene zaštite, Fond može platiti usluge hitnog zbrinjavanja po cjenovniku iz člana 45. ovog zakona i
troškove zdravstvene zaštite pružene u skladu sa članom 64. stav 4. ovog zakona.' Čl. 112 st. 1 tač. 7 fines
the Fund (2 000 to 10 000 KM) if it 'iz sredstava obaveznog zdravstvenog osiguranja ne plati zdravstvene usluge
pružene osiguranom licu pri ukazivanju hitnog zbrinjavanja u zdravstvenoj ustanovi sa kojom Fond nema zaključen
ugovor'.

The candidate read 'može platiti' as a discretion: the Fund may pay or decline, so declining is lawful under
čl. 46 st. 3 and an offence under čl. 112 st. 1 tač. 7 (`discretion_reading_collides`). It is not a discretion
but an empowerment, for a reason in the sentence itself. The same 'može platiti' governs a second object, 'troškove
zdravstvene zaštite pružene u skladu sa članom 64. stav 4.', inserted by the same amending law 67/26. Under
čl. 64 st. 4 the Fund's commission finds that the care proposed abroad can be given in a non-contracted
institution in the Republic, and the insured person 'ostvaruje pristup zdravstvenoj zaštiti u Republici na
osnovu rješenja Fonda'. That is care the Fund itself grants by decision as a right of the insured person;
leaving its payment to the Fund's choice would empty the decision. One 'može' cannot be an empowerment for one
object and a discretion for the other. What čl. 46 st. 3 does is lift the bar of the contract system (rights
are exercised in contracted institutions, čl. 28 st. 2; contracts set the payment, čl. 46 st. 1): the Fund
may pay an institution it has no contract with, and at the price list of čl. 45. Čl. 112 st. 1 tač. 7 then
shows that for emergency care given to an insured person the payment is due. Read so, paying honours both
provisions in every situation (`compatible`).

Modelling choices.
* Situation: a bill of an institution for care given to a person: whether the institution is in the
  Republic, whether the Fund has a contract with it, whether the care was emergency care, whether the person
  is insured, and whether it is care granted under čl. 64 st. 4.
* Conduct: whether the Fund pays the bill from compulsory insurance.
* Čl. 112 st. 1 tač. 7 is written as the duty it presupposes: to pay emergency care given to an insured
  person in a non-contracted institution (any; the paragraph does not say 'u Republici').
-/

namespace BihLaw.Findings.Bih0152

/-- A bill for care given to a person by an institution the Fund has no contract with, or has. -/
structure Bill where
  inRepublic : Bool
  /-- The Fund has a contract on providing and financing health care with the institution. -/
  contracted : Bool
  /-- The care was emergency care ('hitno zbrinjavanje'). -/
  emergency : Bool
  /-- The person is insured. -/
  insured : Bool
  /-- Care granted by the Fund's decision under čl. 64 st. 4. -/
  art64Care : Bool
  deriving Repr

/-- Conduct: the Fund pays the bill from compulsory insurance. -/
abbrev Pays := Bool

def zzoSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o obaveznom zdravstvenom osiguranju",
    gazette := "Službeni glasnik Republike Srpske 93/22, 132/22, 67/26", article }

/-- The conditions of čl. 46 st. 3: a non-contracted institution in the Republic, and emergency care or care
under čl. 64 st. 4. -/
def art46Scope (s : Bill) : Prop :=
  s.inRepublic = true ∧ s.contracted = false ∧ (s.emergency = true ∨ s.art64Care = true)

/-- Čl. 46 st. 3 as the candidate read it: a discretion to pay or not. -/
def mayPayDiscretion : Norm Bill Pays :=
  { source := zzoSource "čl. 46 st. 3"
    scope := art46Scope
    deontic := .permission fun _ _ => True }

/-- Čl. 46 st. 3 as read here: an empowerment to pay a non-contracted institution, at the price list. -/
def mayPayEmpowerment : Norm Bill Pays :=
  { source := zzoSource "čl. 46 st. 3"
    scope := art46Scope
    deontic := .permission fun _ p => p = true }

/-- Čl. 112 st. 1 tač. 7: "Novčanom kaznom od 2.000 KM do 10.000 KM kazniće se za prekršaj Fond ako: … iz
sredstava obaveznog zdravstvenog osiguranja ne plati zdravstvene usluge pružene osiguranom licu pri ukazivanju
hitnog zbrinjavanja u zdravstvenoj ustanovi sa kojom Fond nema zaključen ugovor". Compliant: payment. -/
def mustPay : Norm Bill Pays :=
  { source := zzoSource "čl. 112 st. 1 tač. 7"
    scope := fun s => s.contracted = false ∧ s.emergency = true ∧ s.insured = true
    deontic := .duty fun _ p => p = true }

/-- The candidate's witness: emergency care given to an insured person in a private institution in the
Republic with no contract. -/
def witness : Bill :=
  { inRepublic := true, contracted := false, emergency := true, insured := true, art64Care := false }

/-- On the discretion reading the two collide: declining is allowed and punished. -/
theorem discretion_reading_collides : Collide mayPayDiscretion mustPay witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    false, trivial, by decide⟩

/-- Why rejected: read as an empowerment, čl. 46 st. 3 allows paying, which čl. 112 st. 1 tač. 7 requires;
in no situation do they collide. -/
theorem compatible (s : Bill) : ¬ Collide mayPayEmpowerment mustPay s :=
  fun ⟨_, _, _, hp, hn⟩ => hn hp

end BihLaw.Findings.Bih0152
