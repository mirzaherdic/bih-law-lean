import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-2137: a natural person who runs a social care activity without approval, fined 2.000 to 15.000 KM as 'subjekt' (Kanton Sarajevo social protection law čl. 173 st. 1 tač. 9) vs at most 10.000 KM for a natural person (FBiH Zakon o prekršajima čl. 22 st. 5)

Formalized in MH-1576; twin of BIH-1778.

**The cantonal law** ("the Law"): Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom (38/14 consolidated, amendments to
13/25 applied in `corpus/`), čl. 173 st. 1: 'Novčanom kaznom u iznosu od 2.000,00 do 15.000,00 KM kaznit će se za prekršaj ustanova odnosno subjekt, ako: …
9) protivno zakonu otpočne sa radom i obavlja djelatnost, prije nego što kantonalni organ uprave nadležan za poslove socijalne i dječije zaštite utvrdi da su
ispunjeni uslovi za početak rada i obavljanje djelatnosti'. 28/18 čl. 27 raised the range from 1.000 to 2.000 KM. No other article fines a natural person
for this act (čl. 175 is for the persons of čl. 13a).

**The federal law** ("ZP"): Zakon o prekršajima (63/14, 19/25).
* čl. 22 st. 5: 'Za prekršaj propisan zakonom novčana kazna može se propisati za fizičko lice do 10.000,00 KM, za odgovornu osobu u pravnom licu do
  20.000,00 KM, a za pravno lice do 200.000,00 KM.' St. 6: a person who runs a trade ('obrt'), up to 20.000 KM. St. 2 (higher fines) does not name
  social protection.
* čl. 12 st. 2: penalties only 'u granicama koje određuje ovaj zakon'.
* čl. 113 st. 2: 'U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon.' Through it st. 5, worded for the
  legislator, reaches the court that fines (as in BIH-1778).

**'Subjekt'.** The Law uses the word only here and does not define it. One reading for BIH-2137 and BIH-2138 (`Reading.providers`): whoever, besides the
institutions, carries out the activity of social protection and the protection of families with children. Grounds:
* 'odnosno subjekt' has to add someone to 'ustanova'. The federal law on the basics of social protection (36/99 to 16/23), which fills the Law's gaps
  (čl. 2), says who these others are. čl. 3 st. 1: 'Djelatnost … obavljaju ustanove socijalne zaštite ili općinska služba za upravu.' čl. 4: the activity
  'mogu obavljati i humanitarne organizacije, udruženja građana, vjerske zajednice i organizacije koje oni osnivaju, građanin pojedinac i strana fizička
  ili pravna lica'.
* st. 2, since 28/18 čl. 27, fines 'za prekršaj iz stava 1.' also ('i') 'odgovorna osoba u općinskoj službi za upravu'. Then the misdemeanour of st. 1 can be
  committed on the side of the municipality, which is no institution: it can only be the 'subjekt'.
The wider reading (`anyOffender`: whoever does what a point of st. 1 describes) gives the same result. Readings not taken: `legalPersons` (only a legal person)
and only the private providers of čl. 4. For the narrower ones speaks that a penal provision is read strictly.
On `legalPersons` nothing collides (`no_conflict_if_legal_persons`). The providers of čl. 4 alone still take in the 'građanin pojedinac', so there the
conflict stands.

**Modelling.** Conduct: the amount of the fine. The cantonal range is a permission: the court fixes the amount within it (ZP čl. 22 st. 3). 2.000 to 10.000
KM honours both (`shared_amounts`).

**Priority.** Two legal orders: no rule settles the pair. ZP čl. 113 st. 2 is written as `overrides`, which has effect only within one order
(`docs/method/conflicts.md`, "Čl. 113 of the FBiH misdemeanour law").
-/

namespace BihLaw.Findings.Bih2137

open BihLaw BihLaw.Patterns

abbrev Fine := Qty .fening

/-- Whom 'subjekt' takes in, beside institutions. -/
inductive Reading where
  /-- whoever does what a point of st. 1 describes -/
  | anyOffender
  /-- legal persons only -/
  | legalPersons
  /-- those who carry out the activity under čl. 3 and 4 of the federal law 36/99, citizens included -/
  | providers
  deriving Repr, DecidableEq

/-- An offender on whom a fine is imposed for work begun without approval. -/
structure Case where
  /-- an 'ustanova' of social protection (a legal person, čl. 3 st. 2 of the federal law) -/
  institution : Bool
  /-- 'fizičko lice', not fined as the responsible person in a legal person -/
  naturalPerson : Bool
  /-- runs a trade ('obrt') and is fined as such (ZP čl. 22 st. 6) -/
  craftsman : Bool
  /-- carries out an activity of social protection -/
  carriesOut : Bool
  /-- began before the cantonal body found that the conditions are met, contrary to the law -/
  withoutApproval : Bool
  deriving Repr

/-- Whether the offender is a 'subjekt'. -/
def IsSubjekt : Reading → Case → Prop
  | .anyOffender, c => c.institution = false
  | .legalPersons, c => c.institution = false ∧ c.naturalPerson = false
  | .providers, c => c.institution = false ∧ c.carriesOut = true

def cantonalAct : String := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom"

def cantonalGazette : String := "Službene novine Kantona Sarajevo 38/14 (prečišćeni tekst), 38/16, 44/17, 28/18, 52/21, 40/22, 13/25"

/-- Čl. 173 st. 1 tač. 9 (quoted above). Conditions: an institution or a 'subjekt', the activity begun and carried out, without the finding of the cantonal
body. Allowed: 2.000 to 15.000 KM. -/
def cantonal (r : Reading) : Norm Case Fine :=
  { source := { jurisdiction := .canton "Sarajevo", rank := .law, act := cantonalAct, gazette := cantonalGazette, article := "čl. 173 st. 1 tač. 9" }
    scope := fun c => ((c.institution = true ∧ c.naturalPerson = false) ∨ IsSubjekt r c) ∧ c.carriesOut = true ∧ c.withoutApproval = true
    deontic := .permission fun _ f => km 2000 ≤ f ∧ f ≤ km 15000 }

/-- ZP čl. 22 st. 5 with čl. 12 st. 2 and 113 st. 2 (quoted above). Conditions: a natural person, not a craftsman fined as such (st. 6). Compliant: at most
10.000 KM. It overrides contrary laws in the Federation (čl. 113 st. 2). -/
def ceiling : Norm Case Fine :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima", gazette := "Službene novine Federacije BiH 63/14, 19/25",
                article := "čl. 22 st. 5" }
    enacted := 20140814
    scope := fun c => c.naturalPerson = true ∧ c.craftsman = false
    overrides := fun src => src.rank = .law ∧ (src.jurisdiction = .fbih ∨ ∃ n, src.jurisdiction = .canton n) ∧ src.act ≠ "Zakon o prekršajima"
    deontic := .duty fun _ f => f ≤ km 10000 }

/-- A person takes in and looks after old people at home for pay. No institution was founded and no approval was asked for. -/
def witness : Case := { institution := false, naturalPerson := true, craftsman := false, carriesOut := true, withoutApproval := true }

theorem conflict_of (r : Reading) (h : IsSubjekt r witness) : GenuineConflict (cantonal r) ceiling :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨.inr h, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      km 12000, ⟨by decide, by decide⟩, by show ¬ km 12000 ≤ km 10000; decide⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- The witness in words: the person above is fined 12.000 KM. Čl. 173 allows that amount for the 'subjekt'; ZP čl. 22 st. 5 allows at most 10.000 KM for a
natural person. -/
theorem conflict : GenuineConflict (cantonal .providers) ceiling := conflict_of _ ⟨rfl, rfl⟩

/-- The same on the wider reading. -/
theorem conflict_any_offender : GenuineConflict (cantonal .anyOffender) ceiling := conflict_of _ rfl

/-- On the reading of legal persons only nothing collides. -/
theorem no_conflict_if_legal_persons : ¬ GenuineConflict (cantonal .legalPersons) ceiling := by
  intro ⟨c, h, _⟩
  have hn : c.naturalPerson = true := h.2.1.1.1
  rcases h.1.1.1 with h' | h'
  · exact Bool.false_ne_true (h'.2.symm.trans hn)
  · exact Bool.false_ne_true (h'.2.symm.trans hn)

/-- The amounts both laws allow: 2.000 to 10.000 KM. -/
theorem shared_amounts (f : Fine) : (km 2000 ≤ f ∧ f ≤ km 15000) ∧ f ≤ km 10000 ↔ km 2000 ≤ f ∧ f ≤ km 10000 := by
  show (2000 * 100 + 0 ≤ f.val ∧ f.val ≤ 15000 * 100 + 0) ∧ f.val ≤ 10000 * 100 + 0 ↔ 2000 * 100 + 0 ≤ f.val ∧ f.val ≤ 10000 * 100 + 0
  omega

end BihLaw.Findings.Bih2137
