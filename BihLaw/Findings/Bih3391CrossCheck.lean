import BihLaw.Defeasible

/-!
# BIH-3391, cross-check (MH-2501): a savings book to bearer

Second, independent formalization, written from the claim and the articles in `corpus/` only.

FBiH Zakon o obligacionim odnosima čl. 1043 st. 2 lets a bank issue a savings book 'samo na ime određenog lica ili na donosioca'. The state law on
money laundering čl. 40 st. 1 forbids a bank to issue to a client 'anonimne štedne knjižice … ili druge proizvode i usluge koji omogućavaju,
direktno ili indirektno, skrivanje klijentovog identiteta'.

Neither law says what an anonymous savings book is, and 'na donosioca' is not the same word as 'anonimna'. Two cases are kept apart:

* the bank has not identified the depositor: neither the book nor the bank's records name the client, so the book is anonymous on any reading;
* the bank has identified the depositor (čl. 11, 12, 14), but the book does not name them. Whether it then still is an anonymous book, or a product that
  allows the client's identity to be hidden, is a judgment: the open term `hides`. For it: whoever presents the book is paid without being named, and the
  state law itself describes instruments to bearer by that trait (čl. 4 tač. h alineja 2: 'a da pritom ne mora dokazivati svoj identitet ni svoje pravo na taj
  iznos', there for the control of cash at the border). Against it: the bank knows the client with whom it made the contract.

That both cases occur is shown by the FBiH rulebook on foreign currency accounts and savings of residents, which ended savings deposits to bearer in foreign
currency (čl. 5 st. 2) and moved them to the name 'koje je pohranjeno u arhivi banke', or, 'ako banka ne raspolaže podacima o licu', to a separate account
(čl. 14 st. 3). Only deposits in convertible marks are modelled here, which that rulebook does not reach.

The text of the law on obligations in `corpus/` is the ekavian edition; its čl. 1043 is not among the articles reworded later.
-/

namespace BihLaw.Findings.Bih3391CrossCheck

/-- Who takes the deposit. -/
inductive Taker where
  /-- 'banka' -/
  | bank
  /-- 'štedno-kreditna organizacija' (čl. 1043 st. 1); not named as such in čl. 5 of the state law -/
  | savingsCreditOrganisation
  deriving Repr, DecidableEq

structure Deposit where
  taker : Taker
  /-- 'novčani depozit primljen kao ulog na štednju' (čl. 1043 st. 1), in convertible marks -/
  savings : Bool
  /-- The depositor establishes a business relationship with the taker or carries out an occasional transaction ('klijent', state law čl. 4 tač. kk). -/
  client : Bool
  /-- The taker has established and checked the depositor's identity (state law čl. 11 st. 1 tač. a, čl. 14 st. 1). -/
  identified : Bool
  /-- The book is issued on or after the day the state law entered into force. -/
  underLaw2024 : Bool
  deriving Repr

/-- The two forms čl. 1043 st. 2 knows. -/
inductive Book where
  | named
  | bearer
  deriving Repr, DecidableEq

def obligations : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o obligacionim odnosima"
    gazette := "Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11"
    article := "čl. 1043 st. 2" }

def moneyLaundering : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o sprečavanju pranja novca i finansiranja terorističkih aktivnosti"
    gazette := "Službeni glasnik BiH 13/24", article := "čl. 40 st. 1" }

/-- `Holds`: in this deposit a book to bearer is anonymous, or lets the client's identity be hidden, directly or indirectly. -/
def hides : OpenTerm Deposit :=
  { term := "anonimne štedne knjižice … ili druge proizvode i usluge koji omogućavaju, direktno ili indirektno, skrivanje klijentovog identiteta"
    source := moneyLaundering
    decidedBy := "the banking agency that supervises the bank (čl. 93 st. 1 tač. a, čl. 97)"
    why := "the law does not define an anonymous savings book, nor say whether a book to bearer hides a client whom the bank has identified" }

/-- Čl. 1043 st. 1: 'Ako je novčani depozit primljen kao ulog na štednju, banka, odnosno štedno-kreditna organizacija izdaje deponentu štednu knjižicu.'
St. 2: 'Štedna knjižica može biti izdata samo na ime određenog lica ili na donosioca.'
Condition encoded: a savings deposit, with either taker. The choice between the two forms is open; nothing is said on identification. -/
def bearerAllowed : Norm Deposit Book :=
  { source := obligations
    enacted := 19781001
    scope := fun s => s.savings = true
    deontic := .permission fun _ c => c = .named ∨ c = .bearer }

/-- Čl. 40 st. 1: 'Obveznik iz člana 5. ovog zakona ne smije klijentu otvoriti, izdavati ili za njih voditi … anonimne štedne knjižice … ili druge
proizvode i usluge koji omogućavaju, direktno ili indirektno, skrivanje klijentovog identiteta.'
Conditions encoded: an obliged entity (čl. 5 st. 1 tač. a, 'banka'), a client, the law in force (čl. 105). A book to bearer is lawful only if the depositor
is identified and the open term does not hold. The exceptions of čl. 13 and 14 st. 2 and 3 are from identification and its time, not from this ban, and
čl. 102 st. 2 (other rules are to be aligned within a year) suspends nothing. A named book is taken to be one in the client's true name. -/
def anonymousBan : Norm Deposit Book :=
  { source := moneyLaundering
    enacted := 20240227
    scope := fun s => s.taker = .bank ∧ s.client = true ∧ s.underLaw2024 = true
    deontic := .duty fun s c => c = .bearer → s.identified = true ∧ ¬ hides.Holds s }

/-- A person opens a savings deposit with a bank after February 2024, shows an identity card, and asks for the book to be made out to bearer. -/
def witness : Deposit :=
  { taker := .bank, savings := true, client := true, identified := true, underLaw2024 := true }

theorem unsettled : ¬ Settled bearerAllowed anonymousBan ∧ ¬ Settled anonymousBan bearerAllowed :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- **The conflict**. The law on obligations lets the bank issue the book to bearer. If such a book lets the identity of the client be hidden, also of one the
bank has identified, the state law forbids it. The laws are of two legal orders and neither gives way to the other by its own words. -/
theorem conflict (h : Determined [hides] witness) : GenuineConflict bearerAllowed anonymousBan :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    .bearer, Or.inr rfl, fun hc => (hc rfl).2 (h hides (List.mem_singleton.2 rfl))⟩, unsettled⟩

/-- Without the open term: a book to bearer for a depositor the bank has not identified. The law on obligations asks for no identification, so it allows
this book too; it is anonymous on any reading. -/
theorem conflict_unidentified : GenuineConflict bearerAllowed anonymousBan :=
  ⟨{ witness with identified := false }, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    .bearer, Or.inr rfl, fun hc => Bool.noConfusion (hc rfl).1⟩, unsettled⟩

/-- Control: where the bank has identified the depositor and the book to bearer does not hide the client, nothing collides. So a bank that identifies every
depositor meets both laws, unless the open term holds. -/
theorem no_collision_if_not_hidden (s : Deposit) (hi : s.identified = true) (h : ¬ hides.Holds s) :
    ¬ Collide bearerAllowed anonymousBan s :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => ⟨hi, h⟩

/-- Control: a book in the client's name honours both. -/
theorem named_honours_both (s : Deposit) : ∀ g, anonymousBan.deontic = .duty g → g s .named := by
  intro g hg
  cases hg
  exact fun h => Book.noConfusion h

end BihLaw.Findings.Bih3391CrossCheck
