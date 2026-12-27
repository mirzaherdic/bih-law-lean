import BihLaw.Defeasible

/-!
# BIH-3391: a savings book to bearer: allowed (FBiH Zakon o obligacionim odnosima čl. 1043 st. 2) vs forbidden (BiH law on money laundering čl. 40 st. 1)

Formalized in MH-2382 from the corpus text of the Zakon o obligacionim odnosima (ekavian, from a Serbian Government body, not a gazette page) and
Službeni glasnik BiH 13/24.

Modelling choices.
* **The second limb carries the finding.** Čl. 40 st. 1 bans 'anonimne štedne knjižice' and also 'druge proizvode i usluge koji omogućavaju, direktno
  ili indirektno, skrivanje klijentovog identiteta'. The witness is a depositor the bank has identified, so whether the book is 'anonymous' at its issue
  is left aside: a book to bearer names nobody, and its holder is entitled by holding it (čl. 239 st. 2, 241 for bearer papers), so it can pass on
  without the bank's knowledge. The state law itself describes bearer instruments so: the holder asks for payment 'a da pritom ne mora dokazivati svoj
  identitet ni svoje pravo na taj iznos' (čl. 4 tač. h, on cash carried over the border). The bank identifies the client when a relation begins, at
  transactions from 30.000 KM, at occasional transfers from 2.000 KM, and in case of doubt or suspicion (čl. 12 st. 1), so a later holder who withdraws
  less in cash need not be known to it.
* **The reading not taken**: if the ban reached only books whose depositor the bank does not identify, an identified depositor could have a bearer book
  (`no_collision_if_depositor_known`), and nothing would collide.
* **Priority**: two legal orders, no clause by which either law gives way. Čl. 102 st. 2 orders other rules to be aligned within a year; it is addressed
  to those who make them and repeals nothing.
-/

namespace BihLaw.Findings.Bih3391

open BihLaw

/-- Who receives the savings deposit. -/
inductive Institution where
  | bank
  /-- 'štedno-kreditna organizacija' (čl. 1043 st. 1); not named in čl. 5 of the state law. -/
  | savingsAndCredit
  /-- Another obliged entity of čl. 5 of the state law. -/
  | otherObliged
  deriving DecidableEq, Repr

/-- A client asks an institution for a book. -/
structure Case where
  institution : Institution
  /-- 'novčani depozit primljen kao ulog na štednju' (čl. 1043 st. 1). -/
  savingsDeposit : Bool
  /-- The institution has established the depositor's identity (state law čl. 11, 12 st. 1 tač. a). -/
  depositorIdentified : Bool
  deriving Repr

/-- What the institution issues. -/
inductive Issue where
  | nothing
  /-- 'na ime određenog lica'. -/
  | named
  /-- 'na donosioca'. -/
  | bearer
  deriving DecidableEq, Repr

/-- The product shows who is entitled. -/
def Issue.namesHolder : Issue → Prop
  | .bearer => False
  | _ => True

/-- The product passes to another person by handing it over, without the institution. -/
def Issue.passesByHandover : Issue → Prop
  | .bearer => True
  | _ => False

/-- 'proizvode … koji omogućavaju, direktno ili indirektno, skrivanje klijentovog identiteta': whoever holds it is entitled, is not named in it and can have
it without the institution's knowledge. -/
def Issue.allowsHiding (i : Issue) : Prop := ¬ i.namesHolder ∧ i.passesByHandover

/-- Čl. 1043 st. 1: 'Ako je novčani depozit primljen kao ulog na štednju, banka, odnosno štedno-kreditna organizacija izdaje deponentu štednu knjižicu.'
St. 2: 'Štedna knjižica može biti izdata samo na ime određenog lica ili na donosioca.' -/
def bookForms : Norm Case Issue :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o obligacionim odnosima"
                gazette := "Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11"
                article := "čl. 1043 st. 2" }
    enacted := 19781001
    scope := fun s => s.savingsDeposit = true ∧ (s.institution = .bank ∨ s.institution = .savingsAndCredit)
    deontic := .permission fun _ i => i = .named ∨ i = .bearer }

def amlSrc : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o sprečavanju pranja novca i finansiranja terorističkih aktivnosti"
    gazette := "Službeni glasnik BiH 13/24", article := "čl. 40 st. 1" }

/-- Čl. 40 st. 1: 'Obveznik iz člana 5. ovog zakona ne smije klijentu otvoriti, izdavati ili za njih voditi anonimne račune, … anonimne štedne knjižice
… ili druge proizvode i usluge koji omogućavaju, direktno ili indirektno, skrivanje klijentovog identiteta.' Čl. 5 st. 1 tač. a: 'banka'. The law
makes no exception for this ban. Published 19. 2. 2024, in force on the eighth day (čl. 105). -/
def noHiding : Norm Case Issue :=
  { source := amlSrc
    enacted := 20240227
    scope := fun s => s.institution ≠ .savingsAndCredit
    deontic := .duty fun _ i => ¬ i.allowsHiding }

/-- A bank, a savings deposit, a depositor it has identified. -/
def witness : Case := { institution := .bank, savingsDeposit := true, depositorIdentified := true }

/-- **BIH-3391.** Witness: a person known to the bank pays in a savings deposit and asks for a book to bearer. The law on obligations lets the bank issue
it (čl. 1043 st. 2: it is a savings deposit received by a bank). The bank is an obliged entity (čl. 5 st. 1 tač. a), and the state law forbids it to
issue a product that lets the client's identity be hidden, as a book does that names nobody and passes from hand to hand. -/
theorem conflict : GenuineConflict bookForms noHiding :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl⟩, Norm.applies_of_no_exceptions rfl (fun h => Institution.noConfusion h),
      .bearer, Or.inr rfl, fun h => h ⟨fun h => h, trivial⟩⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- A bank that issues only named books obeys both laws. -/
theorem named_obeys_both : (Issue.named = .named ∨ Issue.named = .bearer) ∧ ¬ Issue.named.allowsHiding :=
  ⟨Or.inl rfl, fun h => h.2⟩

/-! ## The reading not taken -/

/-- The ban if it reached only a bearer book whose depositor the institution has not identified. -/
def noUnknownDepositor : Norm Case Issue :=
  { noHiding with deontic := .duty fun s i => i = .bearer → s.depositorIdentified = true }

/-- Control: on that reading nothing collides for an identified depositor. -/
theorem no_collision_if_depositor_known (s : Case) (h : s.depositorIdentified = true) : ¬ Collide bookForms noUnknownDepositor s :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => h

/-- Added in the comparison (MH-2501): on that reading too the two laws collide, for a depositor the bank has not identified. Čl. 1043 st. 2 does not make
the book to bearer depend on identification. -/
theorem conflict_unknown_depositor : GenuineConflict bookForms noUnknownDepositor :=
  ⟨{ witness with depositorIdentified := false },
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl⟩, Norm.applies_of_no_exceptions rfl (fun h => Institution.noConfusion h),
      .bearer, Or.inr rfl, fun h => Bool.noConfusion (h rfl)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih3391
