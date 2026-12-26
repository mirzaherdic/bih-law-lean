import BihLaw.Defeasible

/-!
# BIH-1997, cross-check (MH-1777)

Made from the claim and the articles in `corpus/`, before the first formalization was opened.

An extra-budgetary user of a city or municipality asks for the prior consent without which it may not borrow. Čl. 17
of the law on debt has the council give it; čl. 81 st. 3, and čl. 15 st. 4 tač. c with it, have the mayor give it.
-/

namespace BihLaw.Findings.Bih1997CrossCheck

/-- Who asks for consent. -/
inductive Borrower where
  /-- 'vanbudžetski korisnik' in which a city has the decisive influence (čl. 2 tač. 43) -/
  | cityExtraBudgetaryUser
  /-- the same of a municipality -/
  | municipalExtraBudgetaryUser
  /-- an extra-budgetary user of the Federation or of a canton (čl. 15, 16) -/
  | higherExtraBudgetaryUser
  /-- a public enterprise, or a legal person with a guaranteed debt (čl. 17 st. 1 tač. b, c) -/
  | other
  deriving DecidableEq

/-- A borrowing for which consent is asked. -/
structure Situation where
  borrower : Borrower
  /-- a new financial obligation under a loan, financial lease or securities ('zaduživanje', čl. 2 tač. 47) -/
  newBorrowing : Bool
  /-- the borrower is a public health institution ('javna zdravstvena ustanova', čl. 2 tač. 20) -/
  publicHealthInstitution : Bool
  /-- a negative result in each of the last two years -/
  twoLossYears : Bool

inductive Body where
  | council
  | mayor
  deriving DecidableEq

/-- How the consent to the borrowing is given. -/
structure Consent where
  givenBy : Body
  /-- the Federal Ministry of Finance consented in writing beforehand -/
  ministryConsentedFirst : Bool

def lawSource (article : String) : Source where
  jurisdiction := .fbih
  rank := .law
  act := "Zakon o dugu, zaduživanju i garancijama u Federaciji Bosne i Hercegovine"
  gazette := "Službene novine Federacije BiH 45/25"
  article := article

def OfCityOrMunicipality (s : Situation) : Prop :=
  s.borrower = .cityExtraBudgetaryUser ∨ s.borrower = .municipalExtraBudgetaryUser

/-- Čl. 14 st. 1: 'Vanbudžetskom fondu i javnoj zdravstvenoj ustanovi nije dozvoljeno zaduživanje'. St. 2 excepts the
institutions outside the general government sector, but an extra-budgetary user is always inside it (čl. 2 tač. 43).
The funds are federal and cantonal (čl. 2 tač. 42), so none is a borrower here. No consent is given for these. -/
def noBorrowingAtAll : Exception Situation where
  source := lawSource "čl. 14 st. 1"
  holds s := s.publicHealthInstitution = true

/-- Čl. 17 st. 1: 'U skladu sa odredbama ovog Zakona bez prethodne pisane saglasnosti gradskog odnosno općinskog vijeća
ne mogu se zaduživati: a) vanbudžetski korisnici grada odnosno općine'.

The consent is one, and the council's. Čl. 26 st. 5 names the consents to be obtained for foreign borrowing, 'gradskog
odnosno općinskog vijeća' among them, and none of the mayor; čl. 89 st. 1 fines a contract made without the consent of
the ministries 'i gradskog odnosno općinskog vijeća', and again names no consent of the mayor. -/
def councilConsents : Norm Situation Consent where
  source := lawSource "čl. 17 st. 1 tač. a"
  enacted := 20250626
  scope s := OfCityOrMunicipality s ∧ s.newBorrowing = true
  exceptions := [noBorrowingAtAll]
  deontic := .duty fun _ c => c.givenBy = .council

/-- Čl. 81 ('Nadležnost za upravljanje dugom') st. 3: 'Gradonačelnik daje saglasnost za nova zaduženja vanbudžetskih
korisnika grada i javnih preduzeća iz nadležnosti grada koja su posljednje dvije godine uzastopno iskazala negativan
finansijski rezultat.' St. 4: 'Odredbe stava (3) ovog člana na odgovarajući način primjenjuju općine.'
The two loss years qualify 'preduzeća' only ('koja', as in st. 1 and 2); the witness has them, so nothing turns on it.

Čl. 15 st. 4 tač. c: 'Bez prethodne pisane saglasnosti Federalnog ministarstva finansija … gradonačelnik odnosno
načelnik ne može davati prethodnu saglasnost za zaduživanje vanbudžetskim korisnicima grada, odnosno općine.' It calls
the mayor's act by the name of the section ('Prethodna saglasnost za zaduživanje') and of čl. 17: the same consent. The
Ministry's consent is a condition on how the mayor gives it, so it stands in the conduct. -/
def mayorConsents : Norm Situation Consent where
  source := lawSource "čl. 81 st. 3, čl. 15 st. 4 tač. c"
  enacted := 20250626
  scope s := OfCityOrMunicipality s ∧ s.newBorrowing = true
  exceptions := [noBorrowingAtAll]
  deontic := .duty fun _ c => c.givenBy = .mayor ∧ c.ministryConsentedFirst = true

/-- A city's extra-budgetary user, no health institution, with two loss years, wants a loan. -/
def cityUserLoan : Situation where
  borrower := .cityExtraBudgetaryUser
  newBorrowing := true
  publicHealthInstitution := false
  twoLossYears := true

theorem not_excepted {s : Situation} (h : s.publicHealthInstitution = false) :
    ∀ e ∈ [noBorrowingAtAll], ¬ e.holds s := by
  intro e he
  cases he with
  | head => intro hh; exact absurd (h.symm.trans hh) (by decide)
  | tail _ h => cases h

/-- A city's extra-budgetary user asks for consent to a new loan (`cityUserLoan`). It is a 'vanbudžetski korisnik grada'
under čl. 17 st. 1 tač. a and under čl. 81 st. 3. The first has the council give the consent, the second the mayor. Both
stand in one act, reach the same users and borrowings, and no clause says which prevails. -/
theorem conflict : GenuineConflict councilConsents mayorConsents := by
  refine ⟨cityUserLoan, ⟨⟨⟨Or.inl rfl, rfl⟩, not_excepted rfl⟩, ⟨⟨Or.inl rfl, rfl⟩, not_excepted rfl⟩, ?_⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  intro c ⟨h, h', _⟩
  rw [h] at h'
  cases h'

/-- The same for every new borrowing of such a user, of a city or a municipality, with or without loss years. -/
theorem collide_all (s : Situation) (hb : OfCityOrMunicipality s) (hn : s.newBorrowing = true)
    (hh : s.publicHealthInstitution = false) : Collide councilConsents mayorConsents s := by
  refine ⟨⟨⟨hb, hn⟩, not_excepted hh⟩, ⟨⟨hb, hn⟩, not_excepted hh⟩, ?_⟩
  intro c ⟨h, h', _⟩
  rw [h] at h'
  cases h'

/-! ## The reading not taken: two consents side by side -/

/-- The consents given, if the law asked for both. -/
structure TwoConsents where
  council : Bool
  mayor : Bool
  ministryConsentedFirst : Bool

/-- Control: if čl. 81 st. 3 added a second consent to the council's, both could be given and nothing would collide.
Čl. 26 st. 5 and čl. 89 st. 1, which list the consents and leave the mayor's out, speak against that reading. -/
theorem no_collision_if_two_consents :
    ∃ c : TwoConsents, c.council = true ∧ (c.mayor = true ∧ c.ministryConsentedFirst = true) :=
  ⟨⟨true, true, true⟩, rfl, rfl, rfl⟩

end BihLaw.Findings.Bih1997CrossCheck
