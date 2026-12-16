import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0104: heads of a bank's control functions: persons performing control functions may not be persons in a special relationship with the bank (Odluka o sistemu internog upravljanja čl. 39 st. 2) vs the bank must appoint heads of control functions (čl. 39 st. 3), who are key function holders (čl. 2 st. 1 tač. mm) and so persons in a special relationship (ZoB čl. 2 tač. v podtač. 5)

Odluka o sistemu internog upravljanja u banci (Službene novine Federacije BiH 39/21, with 35/25 applied in
corpus/; 35/25 changes čl. 47, 49, 77 and 84 only), read with the Zakon o bankama (Službene novine
Federacije BiH 27/17, 22/25, 59/26). Formalized in MH-336.

The decision: 'Lica koja obavlјaju poslove kontrolnih funkcija ne mogu biti lica u posebnom odnosu sa
bankom, niti lica kod kojih postoji sukob interesa, kako bi se u obavlјanju njihovih poslova osigurala
nezavisnost i objektivnost.' (čl. 39 st. 2); 'Banka je obavezna imenovati lica odgovorna za rad kontrolnih
funkcija, odnosno rukovodioce.' (čl. 39 st. 3); 'Nosioci ključnih funkcija su lica koja nisu članovi
organa banke, ali imaju značajan utjecaj na poslovanje banke i uključuju rukovodioce kontrolnih funkcija,
…' (čl. 2 st. 1 tač. mm); 'Pojmovi koji se koriste u ovoj odluci, a nisu definirani u istoj, imaju značenje
kao u Zakonu o bankama …' (čl. 2 st. 2). The law: 'Lica u posebnom odnosu sa bankom su: … 5) član nadzornog
odbora, član uprave banke, nosilac klјučnih funkcija banke, prokurista banke i članovi uže porodice tih
lica,' (čl. 2 tač. v); 'Nosioci ključnih funkcija su lica koja obavljaju one funkcije u banci koje
omogućavaju značajan uticaj na poslovanje banke, a koji nisu ni članovi uprave ni nadzornog odbora.' (čl. 2
tač. aa).

Modelling choices.
* Reading. The decision does not define 'lica u posebnom odnosu sa bankom', so it has the law's meaning
  (čl. 2 st. 2), and the law's list includes every key function holder. The head of a control function is
  a key function holder by the decision's own definition, which restates the law's criterion (significant
  influence on the bank's business, not a member of its organs). The head performs control-function work:
  čl. 39 st. 5 puts 'Rukovodilac organizacione jedinice kontrolnih funkcija i zaposlenici u tim jedinicama'
  together as those who 'obavlјaju isklјučivo poslove za koje su odgovorni', and čl. 40 st. 3 and 5 make the
  heads submit and sign the functions' reports.
* A purposive reading would take st. 2 to mean special relationships other than the one the control
  function itself creates (owners, board members, their family), as the law does for control functions
  with the narrower 'lica povezana sa bankom' (ZoB čl. 85 st. 5). It reads the defined term against both
  definitions, so it corrects the text rather than reading it; it is how the slip is likely handled in
  practice, which is why the finding is of low severity.
* Situation: a bank (a joint-stock company seated in the Federation with the Agency's licence, ZoB čl. 2
  tač. a) organising one control function; the decision binds every such bank.
* Conduct: the staffing of the function: whether a head is appointed; the function's other staff are
  modelled as one employee with no special relationship (the most favourable case for the bank).
* The other grounds of a special relationship (shareholding, family, …) and conflicts of interest are left
  out: they only add cases where st. 2 bars a person.
* Priority: both paragraphs of one article, the same conditions (a bank), no clause on priority:
  `unsettled_within_act`.
-/

namespace BihLaw.Findings.Bih0104

/-- A bank organising one of its control functions. -/
structure Case where
  /-- A bank seated in the Federation with the Agency's licence (ZoB čl. 2 tač. a). -/
  licensedBank : Bool
  deriving Repr

/-- The persons who perform the control function's work. -/
inductive Role where
  /-- The head of the control function's organisational unit (čl. 39 st. 3). -/
  | head
  /-- An employee of the unit who holds no key function. -/
  | staff
  deriving Repr, DecidableEq

/-- Key function holders 'uključuju rukovodioce kontrolnih funkcija' (Odluka čl. 2 st. 1 tač. mm). -/
def Role.keyFunctionHolder : Role → Bool
  | .head => true
  | .staff => false

/-- A person in a special relationship with the bank: ZoB čl. 2 tač. v podtač. 5 ('nosilac klјučnih
funkcija banke'), through Odluka čl. 2 st. 2. Other grounds are not modelled. -/
def Role.specialRelationship (r : Role) : Bool := r.keyFunctionHolder

/-- Conduct: how the bank staffs the control function. -/
structure Staffing where
  /-- A head of the function is appointed. -/
  headAppointed : Bool
  deriving Repr

/-- Those who perform the function's work: the head, if appointed, and the staff. -/
def Staffing.performers (c : Staffing) : List Role :=
  (if c.headAppointed then [Role.head] else []) ++ [Role.staff]

def odlukaSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Odluka o sistemu internog upravljanja u banci",
    gazette := "Službene novine Federacije BiH 39/21, 35/25", article }

/-- Čl. 39 st. 2: "Lica koja obavlјaju poslove kontrolnih funkcija ne mogu biti lica u posebnom odnosu sa
bankom, niti lica kod kojih postoji sukob interesa, kako bi se u obavlјanju njihovih poslova osigurala
nezavisnost i objektivnost."

Conditions encoded: a bank. Compliant: no one who performs the function's work is in a special
relationship with the bank. -/
def noSpecialRelationship : Norm Case Staffing :=
  { source := odlukaSource "čl. 39 st. 2"
    scope := fun s => s.licensedBank = true
    deontic := .duty fun _ c => ∀ r ∈ c.performers, r.specialRelationship = false }

/-- Čl. 39 st. 3: "Banka je obavezna imenovati lica odgovorna za rad kontrolnih funkcija, odnosno
rukovodioce."

Conditions encoded: a bank. Compliant: a head of the function is appointed. -/
def appointHead : Norm Case Staffing :=
  { source := odlukaSource "čl. 39 st. 3"
    scope := fun s => s.licensedBank = true
    deontic := .duty fun _ c => c.headAppointed = true }

def witness : Case := { licensedBank := true }

/-- An appointed head performs the function's work and is in a special relationship with the bank. -/
theorem head_breaches (c : Staffing) (h : c.headAppointed = true) :
    ∃ r ∈ c.performers, r.specialRelationship = true :=
  ⟨.head, by simp [Staffing.performers, h], rfl⟩

theorem collide : Collide noSpecialRelationship appointHead witness :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    fun c ⟨h2, h3⟩ => by
      obtain ⟨r, hr, hs⟩ := head_breaches c h3
      have := h2 r hr
      rw [hs] at this
      exact Bool.noConfusion this⟩

/-- The witness in words: any bank in the Federation must appoint a head of its risk-management function
(čl. 39 st. 3). The head is a key function holder (čl. 2 st. 1 tač. mm), hence a person in a special
relationship with the bank (ZoB čl. 2 tač. v podtač. 5, the meaning the decision adopts in čl. 2 st. 2),
and performs the function's work, which čl. 39 st. 2 forbids to such persons. Appointing breaches st. 2,
not appointing breaches st. 3. Both paragraphs bind every bank, in one article, and neither says which
prevails: the conflict is genuine. -/
theorem conflict : GenuineConflict noSpecialRelationship appointHead :=
  ⟨witness, collide,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih0104
