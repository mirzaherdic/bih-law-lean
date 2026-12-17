import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0295: School board members: office held voluntarily and without compensation (Okvirni zakon o osnovnom i srednjem obrazovanju čl. 51 st. 5; Okvirni zakon o srednjem stručnom obrazovanju i obuci čl. 16 st. 4) vs Brčko pays members a fee for attending sessions (Brčko Zakon o obrazovanju u osnovnim i srednjim školama čl. 125 st. 12-13)

Formalized in MH-547.

Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 18/03), čl. 51 st. 1:
'Svaka škola ima školski odbor.' st. 5: 'Vršenje dužnosti člana školskog odbora je dobrovoljno i bez naknade.'
čl. 1 st. 16: the competent education authorities of Brčko District and the institutions registered for primary and
secondary education ('škole') 'obavezni su primjenjivati i poštivati principe i norme utvrđene ovim zakonom'; čl. 59
st. 3: District laws are to be harmonised with it.

Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni i Hercegovini (Službeni glasnik BiH 63/08), čl. 16 st. 4:
'Obavljanje dužnosti članova školskog odbora je dobrovoljno i besplatno.' čl. 2 tač. b: its schools are secondary
technical and vocational schools, art schools and schools of special purpose.

Zakon o obrazovanju u osnovnim i srednjim školama Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko distrikta
BiH 21/24 (prečišćeni tekst), 27/26, 35/26 (ispravka); 27/26 changed only čl. 55, 56 and 148b), čl. 125 st. 1:
'Školski odbor je organ upravljanja u školi.' st. 12: 'Dužnost člana školskog odbora vrši se uz naknadu putnih
troškova i prisutnosti na sjednicama školskog odbora.' st. 13: 'Način obračuna navedenih troškova, uređuje se odlukom
gradonačelnika, a na prijedlog Odjeljenja.'

Modelling choices.
* Situation: a member of the school board of a primary or secondary school in Brčko District, a session of the board
  he attended, and whether the school is a secondary vocational school within 63/08.
* Conduct: whether the member is paid a fee for attending the session (`Bool`). Reimbursement of travel costs is left
  out of both norms: it repays an expense and is arguably no 'naknada' for holding the office (MH-146 doubt 1). The
  witness rests on the attendance fee only.
* The framework norms: duties that the office is held 'bez naknade' / 'besplatno', read as: no payment is made for
  holding it. A fee for attending a session of the board is a payment for doing the board member's work.
* The Brčko norm: st. 12 gives the member compensation 'prisutnosti na sjednicama'; written as a permission to pay the
  fee (the weaker reading; a right to it would be a duty to pay). St. 13 leaves only the method of calculation to the
  Mayor, so the entitlement does not wait for the Mayor's decision (not in corpus); the amount does not matter.
* Binding force: framework čl. 1 st. 16 and čl. 59 st. 3; the Statut of Brčko District čl. 1 st. 4 has District laws
  comply with state laws, which makes the framework prevail by rank (*lex superior*) but does not settle the collision.
  No clause of either act orders the norms (`unsettled_of_order_ne`). Whether the State could bind the District in
  education is a constitutional question this module does not decide.
-/

namespace BihLaw.Findings.Bih0295

/-- A member of a school board in Brčko District and a session of the board. -/
structure Member where
  /-- He is a member of the school board of a primary or secondary school in Brčko District. -/
  boardMember : Bool
  /-- He attended the session of the board in question. -/
  attendedSession : Bool
  /-- The school is a secondary technical or vocational school, art school or school of special purpose (63/08 čl. 2
  tač. b). -/
  vocationalSecondary : Bool
  deriving Repr

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 18/03",
    article := article }

def vocationalSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 63/08",
    article := article }

def brckoSource (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law,
    act := "Zakon o obrazovanju u osnovnim i srednjim školama Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 21/24 (prečišćeni tekst), 27/26, 35/26 (ispravka)",
    article := article }

/-- Framework 18/03 čl. 51 st. 5: 'Vršenje dužnosti člana školskog odbora je dobrovoljno i bez naknade.'

Conditions encoded: a member of a school board (every school has one, st. 1; a Brčko school is a 'škola' of čl. 1
st. 16). Compliant: no fee is paid for attending a session. -/
def frameworkUnpaid : Norm Member Bool :=
  ({ source := frameworkSource "čl. 51 st. 5"
     applies := fun m => m.boardMember = true
     compliant := fun _ paid => paid = false } : Duty Member Bool).toNorm

/-- Framework 63/08 čl. 16 st. 4: 'Obavljanje dužnosti članova školskog odbora je dobrovoljno i besplatno.'

Conditions encoded: a member of the school board of a school within 63/08 (čl. 2 tač. b). Compliant: no fee is paid
for attending a session. -/
def vocationalUnpaid : Norm Member Bool :=
  ({ source := vocationalSource "čl. 16 st. 4"
     applies := fun m => m.boardMember = true ∧ m.vocationalSecondary = true
     compliant := fun _ paid => paid = false } : Duty Member Bool).toNorm

/-- Brčko čl. 125 st. 12: 'Dužnost člana školskog odbora vrši se uz naknadu putnih troškova i prisutnosti na
sjednicama školskog odbora.'

Conditions encoded: a member of a school board in the District who attended the session. Allowed: paying him the fee
for attending it. -/
def brckoFee : Norm Member Bool :=
  ({ source := brckoSource "čl. 125 st. 12"
     applies := fun m => m.boardMember = true ∧ m.attendedSession = true
     allows := fun _ paid => paid = true } : Permission Member Bool).toNorm

/-- Witness: a parent sits on the school board of a primary school in Brčko District and attends a session of the
board. -/
def witness : Member :=
  { boardMember := true, attendedSession := true, vocationalSecondary := false }

/-- In the witness both norms govern: the parent is a member of a school board of a school the framework law binds,
and attended the session. The Brčko law allows the school to pay him the attendance fee; the framework law makes the
office unpaid. Different legal orders and no deferring clause: genuine. -/
theorem conflict : GenuineConflict frameworkUnpaid brckoFee :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    ⟨true, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same collision with 63/08 čl. 16 st. 4, for a member of the board of a secondary vocational school in the
District. -/
theorem conflict_vocational : GenuineConflict vocationalUnpaid brckoFee :=
  ⟨{ witness with vocationalSecondary := true },
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      ⟨true, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: a member who attended no session is outside the Brčko norm as written. -/
theorem no_collision_without_session :
    ¬ Collide frameworkUnpaid brckoFee { witness with attendedSession := false } := by
  intro ⟨_, ⟨⟨_, h⟩, _⟩, _⟩
  exact Bool.noConfusion h

end BihLaw.Findings.Bih0295
