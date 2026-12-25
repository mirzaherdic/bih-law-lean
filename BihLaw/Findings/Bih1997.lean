import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1997: consent to borrowing by an extra-budgetary user of a city or municipality: the council's (FBiH Zakon o dugu čl. 17 st. 1 tač. a) vs the mayor's (čl. 81 st. 3, čl. 15 st. 4 tač. c)

Formalized in MH-1440.

Zakon o dugu, zaduživanju i garancijama u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 45/25):
* čl. 17 st. 1: 'U skladu sa odredbama ovog Zakona bez prethodne pisane saglasnosti gradskog odnosno općinskog vijeća ne mogu se
  zaduživati: a) vanbudžetski korisnici grada odnosno općine, b) javna preduzeća grada ili općine, c) pravna lica koja imaju neotplaćen dug
  za koji je izdata garancija grada ili općine.'
* čl. 81 ('Nadležnost za upravljanje dugom') st. 3: '… Gradonačelnik daje saglasnost za nova zaduženja vanbudžetskih korisnika grada i javnih
  preduzeća iz nadležnosti grada koja su posljednje dvije godine uzastopno iskazala negativan finansijski rezultat.' St. 4 applies st. 3 to
  municipalities.
* čl. 15 st. 4: 'Bez prethodne pisane saglasnosti Federalnog ministarstva finansija … c) gradonačelnik odnosno načelnik ne može davati
  prethodnu saglasnost za zaduživanje vanbudžetskim korisnicima grada, odnosno općine.'

**The reading** (`Reading`). `.oneConsent`: the act knows one consent of the city to a given borrowing, and čl. 17 and 81 each name the body
that gives it. `.twoConsents`: čl. 81 adds the mayor's consent to the council's. The conflict rests on the first and does not exist on the
second (`no_conflict_twoConsents`): the user then obtains both. For the first:
* čl. 81 is the article on competence, and its st. 1 and 2 repeat the consents of čl. 15 st. 1 and čl. 16 st. 1 with the same body each time
  (the federal and the cantonal ministry). They create no second consent, so st. 3 is not expected to create one either.
* čl. 15 st. 4 c calls the mayor's consent the 'prethodna saglasnost za zaduživanje', the consent čl. 17 gives to the council.
* čl. 89 st. 1 fines borrowing without the consents 'iz člana 15., 16. i 17.', and čl. 26 st. 5 lists the same three. Neither knows a further
  consent of the mayor.
Against it: no provision says that only one of the two bodies may consent.

**Priority.** One act and one date. The provisions are compared for the borrower both name, the extra-budgetary user (čl. 17 st. 1 tač. a and
the first limb of čl. 81 st. 3); their conditions are then equal. Taken with all their borrowers, čl. 81 st. 3 is narrower than čl. 17 st. 1
(`whole_settled`), but only by enterprises without losses and guaranteed debtors, which have nothing to do with extra-budgetary users.
-/

namespace BihLaw.Findings.Bih1997

/-- Who wants to borrow. -/
inductive Borrower where
  /-- 'vanbudžetski korisnik grada odnosno općine' (čl. 2 tač. 43) -/
  | extraBudgetaryUser
  /-- a public enterprise of the city with a negative result in the last two years -/
  | enterpriseWithLosses
  | otherEnterprise
  /-- a legal person with unpaid debt guaranteed by the city or municipality -/
  | guaranteedDebtor
  deriving Repr, DecidableEq

/-- A new borrowing. -/
structure Borrowing where
  borrower : Borrower
  /-- A municipality rather than a city (čl. 81 st. 4: the same rule). -/
  municipality : Bool
  deriving Repr

/-- The written consents given before the borrowing. -/
structure Consents where
  council : Bool
  mayor : Bool
  /-- The Federal Ministry's consent to the mayor's consent (čl. 15 st. 4 c). -/
  ministry : Bool
  deriving Repr

/-- How čl. 17 and čl. 81 relate. -/
inductive Reading where
  /-- One consent of the city, given by the body the article names. -/
  | oneConsent
  /-- The mayor's consent is a further one. -/
  | twoConsents
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o dugu, zaduživanju i garancijama u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 45/25", article := article }

/-- Čl. 17 st. 1 tač. a (quoted above). Conditions encoded: the borrower is an extra-budgetary user of the city or municipality. Compliant: the
council has consented; on `.oneConsent` it is the body that gives the city's consent. -/
def councilConsents (r : Reading) : Norm Borrowing Consents :=
  { source := src "čl. 17 st. 1 tač. a"
    enacted := 20250626
    scope := fun b => b.borrower = .extraBudgetaryUser
    deontic := .duty fun _ c => c.council = true ∧ (r = .oneConsent → c.mayor = false) }

/-- Čl. 81 st. 3 with st. 4, first limb, and čl. 15 st. 4 c (quoted above). Conditions encoded: the same borrower. Compliant: the mayor has
consented, with the Ministry's prior consent; on `.oneConsent` the mayor is the body that gives the city's consent. -/
def mayorConsents (r : Reading) : Norm Borrowing Consents :=
  { source := src "čl. 81 st. 3, čl. 15 st. 4 tač. c"
    enacted := 20250626
    scope := fun b => b.borrower = .extraBudgetaryUser
    deontic := .duty fun _ c => c.mayor = true ∧ c.ministry = true ∧ (r = .oneConsent → c.council = false) }

/-- An extra-budgetary user of a city wants a bank loan. -/
def witness : Borrowing := { borrower := .extraBudgetaryUser, municipality := false }

/-- An extra-budgetary user of a city wants a loan. Čl. 17 has the council give the city's consent, čl. 81 the mayor. One act, the same
conditions and no clause on priority: genuine. -/
theorem conflict : GenuineConflict (councilConsents .oneConsent) (mayorConsents .oneConsent) :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    fun _ h => Bool.noConfusion ((h.1.2 rfl).symm.trans h.2.1)⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- On the other reading nothing collides: the user obtains both consents. -/
theorem no_conflict_twoConsents : ¬ GenuineConflict (councilConsents .twoConsents) (mayorConsents .twoConsents) :=
  fun ⟨_, ⟨_, _, h⟩, _⟩ =>
    h { council := true, mayor := true, ministry := true }
      ⟨⟨rfl, fun e => Reading.noConfusion e⟩, rfl, rfl, fun e => Reading.noConfusion e⟩

/-- Čl. 17 st. 1 with all its borrowers (tač. a, b and c). -/
def councilWhole : Norm Borrowing Consents :=
  { councilConsents .oneConsent with scope := fun _ => True }

/-- Čl. 81 st. 3 with both its borrowers. -/
def mayorWhole : Norm Borrowing Consents :=
  { mayorConsents .oneConsent with scope := fun b => b.borrower = .extraBudgetaryUser ∨ b.borrower = .enterpriseWithLosses }

/-- Control: compared with all their borrowers, čl. 81 st. 3 is the narrower provision and *lex specialis* would settle the pair for the mayor.
The finding does not take the provisions so (see "Priority" above). -/
theorem whole_settled : Settled mayorWhole councilWhole :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, ⟨⟨.otherEnterprise, false⟩, trivial, fun h => by
      rcases h with h | h <;> cases h⟩⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih1997
