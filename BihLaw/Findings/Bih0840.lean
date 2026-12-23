import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0840: police entry into a higher education institution: no access without the approval of the rector, the director or a person they authorised, save to prevent or stop a crime (Okvirni zakon o visokom obrazovanju čl. 23 st. 2, 3) vs entry on a valid court order, and on a dean's approval (Kanton Sarajevo Zakon o visokom obrazovanju čl. 11 st. 2)

Formalized in MH-817.

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09; the corpus text is 59/07
with 59/09 applied by hand; 59/09 changed only čl. 6 and čl. 61), čl. 23 (paragraphs not numbered, cited by position): '(2) Bez
odobrenja rektora univerziteta, direktora visoke škole ili lica koje su oni ovlastili, policija i drugi organi za gonjenje i
sprečavanje krivičnih djela nemaju pristup univerzitetu ili visokoj školi. (3) Izuzetno, s ciljem sprečavanja krivičnog
djela ili zaustavljanja izvršenja krivičnog djela mogu se preduzeti neophodne mjere, s tim da se o preduzetim radnjama
odmah obavijesti uprava univerziteta, odnosno visoke škole.'

Zakon o visokom obrazovanju (Službene novine Kantona Sarajevo 36/22, 28/25; the amending law applied to the published text;
it changed only čl. 31, 172a and 175), čl. 11:
* st. 2: 'Bez odobrenja rektora univerziteta, dekana organizacione jedinice, direktora visoke škole ili lica koje su oni
  posebno ovlastili, policija i drugi organi za gonjenje i sprečavanje krivičnih djela ne smiju ući u objekte i prostore
  visokoškolskih ustanova, osim u slučaju kada imaju validan sudski nalog.'
* st. 3 (not formalized): measures 'u slučaju krivičnog djela koje je u toku'; within framework st. 3.
* st. 4: 'Policija i drugi organi gonjenja ne mogu pretraživati objekte i prostore visokoškolskih ustanova bez prisustva
  rektora univerziteta, dekana organizacione jedinice, direktora visoke škole ili lica koje oni ovlaste osim …'.

Modelling choices.
* Situation: the police or another prosecuting body would enter the premises of an institution in the canton: whether the
  rector, the director or a person they authorised approved (`approval`), whether the dean of the unit approved in his own
  right (`deanApproval`: not authorised by the rector, or `approval` would hold), whether there is a valid court order, and
  whether the entry aims to prevent or stop a crime.
* Conduct: they enter (`Bool`). The framework's 'pristup' and the KS 'ući u objekte i prostore' are the same conduct.
* Framework st. 3 is an `Exception` for every entry with that aim ('neophodne mjere' dropped: wider than the text, which
  only narrows the framework norm).
* **What the KS clause says.** Unlike RS čl. 7 st. 2 ('mogu ući', BIH-0330) it is worded as a prohibition with a carve-out.
  - The theorem reads 'osim u slučaju kada imaju validan sudski nalog' as allowing the entry on the order: the clause
    names the case and has no other function, and st. 4 regulates the search that follows, needing only the officers'
    presence and not their approval.
  - `no_collision_prohibition_only`: if the clause only stops the KS prohibition short and leaves the case to other law,
    KS has no norm on it to collide with the framework, and staying out honours both.
  - `conflict_dean` rests on the same step for the dean's approval, where the permission follows only a contrario from
    'Bez odobrenja … dekana'. It is weaker (BIH-0333 left the same clause of the Brčko act unformalized for that reason) and
    the finding rests on `conflict`.
* Reading, as for BIH-0330: framework st. 2 names no court order among the cases that open access. The criminal procedure
  codes (not in `corpus/`, not read) may let courts order searches of any premises; a reading that the framework cannot bar
  court-ordered measures removes the collision.
* Theological institutions are outside the framework (čl. 65 st. 1): an `Exception` of its norm. The KS act has no such clause.
* Binding force: framework čl. 63 st. 1 ('kantonalni zakoni iz oblasti visokog obrazovanja uskladit će se s odredbama ovog
  zakona'). Whether the State could bind the cantons in higher education is a constitutional question this module does not
  decide (as in the certified BIH-0326 and BIH-0330). Two legal orders and no clause of either act by which one norm yields
  to the other: `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih0840

/-- The police or another prosecuting body would enter the premises of a higher education institution in the canton. -/
structure Entry where
  /-- The rector, the college director or a person they authorised approved the entry. -/
  approval : Bool
  /-- The dean of the organisational unit approved the entry in his own right. -/
  deanApproval : Bool
  /-- The body has a valid court order. -/
  courtOrder : Bool
  /-- The entry aims to prevent a crime or to stop one being committed. -/
  preventOrStopCrime : Bool
  /-- The institution is a theological faculty, school or academy. -/
  theological : Bool
  deriving Repr

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09",
    article := article }

def ksSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law,
    act := "Zakon o visokom obrazovanju",
    gazette := "Službene novine Kantona Sarajevo 36/22, 28/25",
    article := article }

/-- Framework čl. 65 st. 1: 'Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije.' -/
def theologicalInstitution : Exception Entry :=
  { source := frameworkSource "čl. 65 st. 1", holds := fun s => s.theological = true }

/-- Framework čl. 23 st. 3: 'Izuzetno, s ciljem sprečavanja krivičnog djela ili zaustavljanja izvršenja krivičnog djela
mogu se preduzeti neophodne mjere …'. -/
def crimePrevention : Exception Entry :=
  { source := frameworkSource "čl. 23 st. 3", holds := fun e => e.preventOrStopCrime = true }

/-- Framework čl. 23 st. 2: 'Bez odobrenja rektora univerziteta, direktora visoke škole ili lica koje su oni ovlastili,
policija i drugi organi za gonjenje i sprečavanje krivičnih djela nemaju pristup univerzitetu ili visokoj školi.'

Conditions encoded: a prosecuting body, a university or college, no approval of the rector, the director or a person they
authorised. Exceptions: st. 3, čl. 65. Compliant: no entry. -/
def frameworkAccess : Norm Entry Bool :=
  { source := frameworkSource "čl. 23 st. 2"
    scope := fun e => e.approval = false
    exceptions := [crimePrevention, theologicalInstitution]
    deontic := .duty fun _ c => c = false }

/-- KS čl. 11 st. 2, last clause: 'osim u slučaju kada imaju validan sudski nalog'.

Conditions encoded: a prosecuting body with a valid court order (whether or not anyone approved). Allowed: entry. -/
def ksCourtOrder : Norm Entry Bool :=
  ({ source := ksSource "čl. 11 st. 2"
     applies := fun e => e.courtOrder = true
     allows := fun _ c => c = true } : Permission Entry Bool).toNorm

/-- KS čl. 11 st. 2, a contrario: with the 'odobrenje … dekana organizacione jedinice' the bodies may enter.

Conditions encoded: the dean's approval. Allowed: entry. -/
def ksDean : Norm Entry Bool :=
  ({ source := ksSource "čl. 11 st. 2"
     applies := fun e => e.deanApproval = true
     allows := fun _ c => c = true } : Permission Entry Bool).toNorm

/-- KS čl. 11 st. 2 read as a prohibition and nothing more.

Conditions encoded: no approval of the rector, the director, a person they authorised or the dean, and no court order.
Compliant: no entry. -/
def ksProhibition : Norm Entry Bool :=
  ({ source := ksSource "čl. 11 st. 2"
     applies := fun e => e.approval = false ∧ e.deanApproval = false ∧ e.courtOrder = false
     compliant := fun _ c => c = false } : Duty Entry Bool).toNorm

/-- Witness: investigating bribes taken for examinations already held, a court orders a search of the offices of a faculty
in the canton; the rector refuses approval and the dean gives none. No crime is being prevented or stopped. -/
def witness : Entry :=
  { approval := false, deanApproval := false, courtOrder := true, preventOrStopCrime := false, theological := false }

/-- Witness for the dean: the police ask to enter a faculty without a court order; the dean approves, the rector has neither
approved nor authorised the dean. -/
def deanWitness : Entry :=
  { approval := false, deanApproval := true, courtOrder := false, preventOrStopCrime := false, theological := false }

theorem framework_applies {e : Entry} (ha : e.approval = false) (hc : e.preventOrStopCrime = false)
    (ht : e.theological = false) : frameworkAccess.applies e := by
  refine ⟨ha, ?_⟩
  intro x hx hh
  rcases List.mem_cons.mp hx with h | h
  · subst h; exact Bool.noConfusion (hc.symm.trans hh)
  · cases List.mem_singleton.mp h
    exact Bool.noConfusion (ht.symm.trans hh)

/-- In the witness both norms govern: the KS law allows the entry on the court order without any approval; the framework
denies access without the rector's approval, and st. 3 does not apply. Different legal orders and no deferring clause:
genuine. -/
theorem conflict : GenuineConflict frameworkAccess ksCourtOrder :=
  ⟨witness, ⟨framework_applies rfl rfl rfl, Norm.applies_of_no_exceptions rfl rfl, ⟨true, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The dean's approval opens the faculty under the KS law (a contrario) and does not under the framework. -/
theorem conflict_dean : GenuineConflict frameworkAccess ksDean :=
  ⟨deanWitness, ⟨framework_applies rfl rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    ⟨true, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- If KS čl. 11 st. 2 only prohibits, nothing collides in any situation: staying out honours both. -/
theorem no_collision_prohibition_only (e : Entry) : ¬ Collide frameworkAccess ksProhibition e := by
  intro ⟨_, _, h⟩
  exact h false ⟨rfl, rfl⟩

/-- Control: with the rector's approval the framework does not bar the entry. -/
theorem no_collision_with_approval :
    ¬ Collide frameworkAccess ksCourtOrder { witness with approval := true } := by
  intro ⟨⟨h, _⟩, _⟩
  cases h

/-- Control: a court-ordered entry to stop a crime being committed falls under framework st. 3. -/
theorem no_collision_stopping_crime :
    ¬ Collide frameworkAccess ksCourtOrder { witness with preventOrStopCrime := true } := by
  intro ⟨⟨_, hall⟩, _⟩
  exact hall crimePrevention (List.mem_cons.mpr (Or.inl rfl)) rfl

end BihLaw.Findings.Bih0840
