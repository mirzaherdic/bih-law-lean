import BihLaw.Defeasible

/-!
# BIH-2680 (cross-check, MH-2337)

Second formalization, written from the claim and the articles in `corpus/` without the first module or the
finding's explanation.

Zakon o visokom obrazovanju of Tuzlanski kanton čl. 59 st. 3, 7 and 10 (st. 3 in the text of 16/22) against the FBiH
criminal procedure law. Čl. 1 and 2 (subject, terms) add no condition.

FBiH Zakon o krivičnom postupku (ZKP) čl. 19, whole: "Kad je propisano da pokretanje krivičnog postupka ima za
posljedicu ograničenje određenih prava, ove posljedice, ako ovim zakonom nije drugačije određeno, nastupaju
potvrđivanjem optužnice. Ako se radi o krivičnim djelima s propisanom kaznom zatvora do pet godina ili novčanom
kaznom kao glavnom kaznom, ove posljedice nastupaju od dana kad je donesena osuđujuća presuda, bez obzira na to je
li postala pravomoćna."

Reading. ZKP čl. 19 does not itself restrict anybody: it fixes the day from which a restriction prescribed
elsewhere may take effect. A cantonal rule that suspends or removes a person because
an indictment was confirmed is such a restriction: confirmation is the very act to which čl. 19, first sentence, ties
the consequences of the opening of proceedings, and the measure falls away with the proceedings.
That is a reading, not a word of the text, so it is a field of the situation (`tiedToOpening`), and
`no_collision_if_not_tied` proves the result without it.
-/

namespace BihLaw.Findings.Bih2680CrossCheck

open BihLaw

/-- The penalty the criminal law prescribes for the offence charged: the highest prison term in months (0 = no
prison) and whether a fine is a principal penalty. -/
structure Penalty where
  maxPrisonMonths : Nat
  finePrincipal : Bool
  deriving Repr, DecidableEq

/-- ZKP čl. 19, second sentence: "s propisanom kaznom zatvora do pet godina ili novčanom kaznom kao glavnom kaznom".
A fine beside a prison term of more than five years is not counted here (the narrower reading). -/
def Penalty.lesser (p : Penalty) : Prop :=
  (0 < p.maxPrisonMonths ∧ p.maxPrisonMonths ≤ 60) ∨ (p.maxPrisonMonths = 0 ∧ p.finePrincipal = true)

/-- The offence groups čl. 59 st. 3 names, and any other offence. -/
inductive Offence where
  | briberyOrOfficialDuty | sexualFreedomAndMorals | incitementOfHatred | infanticide | grievousBodilyHarm
  | cohabitationWithYoungerMinor | abductionOfChild | neglectOrAbuseOfChild | abandonmentOfChild
  | domesticViolence | narcoticsPossessionOrEnabling | forgeryOfDocuments | specialForgery
  | other
  deriving Repr, DecidableEq

/-- A person at a higher education institution of the canton against whom criminal proceedings run. -/
structure Case where
  /-- 'zaposlenik visokoškolske ustanove' (st. 3) -/
  employee : Bool
  /-- 'nosilac funkcije u visokoškolskoj ustanovi' (st. 7) -/
  officeHolder : Bool
  /-- the office holder's term still runs: the suspension lasts 'najduže do isteka mandata' (st. 7) -/
  termRunning : Bool
  /-- not employed but 'angažovan po osnovu nekog drugog ugovora' (st. 10) -/
  contractor : Bool
  /-- the institution has learned of the case ('po saznanju postojanja takvog slučaja', st. 10) -/
  institutionKnows : Bool
  offence : Offence
  penalty : Penalty
  /-- 'potvrđena optužnica' -/
  confirmed : Bool
  /-- 'donesena osuđujuća presuda', final or not (ZKP čl. 19) -/
  convicted : Bool
  /-- the criminal proceedings have ended ('do okončanja krivičnog postupka', st. 3) -/
  ended : Bool
  /-- the restriction of st. 3, 7 and 10 is one prescribed as a consequence of the opening of the proceedings -/
  tiedToOpening : Bool
  /-- a court's ban on duties or business under ZKP čl. 140a -/
  courtBan : Bool
  /-- a ground other than the opening of the proceedings: detention (st. 2, 10), a disciplinary measure, … -/
  otherGround : Bool
  deriving Repr, DecidableEq

/-- What is in effect for the person. -/
structure Conduct where
  suspendedAsEmployee : Bool
  suspendedFromOffice : Bool
  contractTerminated : Bool
  deriving Repr, DecidableEq

/-- The case of st. 3: "potvrđena optužnica za" the listed offences "ili za druga krivična djela za koja se može
izreći kazna zatvora veća od pet godina", until the proceedings end. -/
def Case.st3 (s : Case) : Prop :=
  s.confirmed = true ∧ s.ended = false ∧ (s.offence ≠ .other ∨ 60 < s.penalty.maxPrisonMonths)

/-- **Čl. 59 st. 3, 7, 10.** St. 3: the rector or director "obavezan je donijeti odluku o suspenziji tog zaposlenika
do okončanja krivičnog postupka". St. 7: st. 3 "shodno se primjenjuje i na nosioce funkcija", whose appointing body
"donosi odluku o suspenziji (najduže do isteka mandata)". St. 10: "U slučaju iz stavova (2), (3) i (4)" the contract of
a person not employed there but engaged under another contract is to be ended "po saznanju … bez odlaganja". The entry into force is
left out (`enacted` 0): lex posterior does not reach across legal orders. -/
def cl59 : Norm Case Conduct where
  source := {
    jurisdiction := .canton "Tuzlanski"
    rank := .law
    act := "Zakon o visokom obrazovanju"
    gazette := "Službene novine Tuzlanskog kantona 21/21 – prečišćeni tekst, 22/21 – autentično tumačenje, 5/22, 11/22, 16/22, 5/25, 14/25"
    article := "čl. 59 st. 3, 7, 10"
  }
  enacted := 0
  scope := fun s => s.st3 ∧ (s.employee = true ∨ (s.officeHolder = true ∧ s.termRunning = true) ∨
    (s.contractor = true ∧ s.employee = false ∧ s.institutionKnows = true))
  deontic := .duty fun s c =>
    (s.employee = true → c.suspendedAsEmployee = true) ∧
    (s.officeHolder = true ∧ s.termRunning = true → c.suspendedFromOffice = true) ∧
    (s.contractor = true ∧ s.employee = false ∧ s.institutionKnows = true → c.contractTerminated = true)

/-- From when a restriction tied to the opening of proceedings may take effect, by ZKP čl. 19: the first conviction,
final or not, for the lesser offences; the confirmation of the indictment for the others. -/
def Case.onset (s : Case) : Prop :=
  (s.penalty.lesser ∧ s.convicted = true) ∨ (¬ s.penalty.lesser ∧ s.confirmed = true)

/-- **ZKP čl. 19.** Conditions: a restriction of rights is prescribed as a consequence of the opening of criminal
proceedings ("Kad je propisano da pokretanje krivičnog postupka ima za posljedicu ograničenje određenih prava").
Duty: before the day of `onset` it is not put into effect, unless it rests on another ground (`otherGround`), which
čl. 19 does not touch. The proviso "ako ovim zakonom nije drugačije određeno" is the exception: čl. 140a st. 1
tač. a lets the court forbid the accused "preduzimanja određenih poslovnih aktivnosti ili službenih dužnosti" at any
stage. No clause gives way to cantonal laws. In force 1. 8. 2003. -/
def zkp19 : Norm Case Conduct where
  source := {
    jurisdiction := .fbih
    rank := .law
    act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20"
    article := "čl. 19"
  }
  enacted := 20030801
  scope := fun s => s.tiedToOpening = true
  exceptions := [{
    source := {
      jurisdiction := .fbih
      rank := .law
      act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20"
      article := "čl. 140a st. 1 tač. a"
    }
    holds := fun s => s.courtBan = true }]
  deontic := .duty fun s c => (c.suspendedAsEmployee = true ∨ c.suspendedFromOffice = true ∨ c.contractTerminated = true) → s.onset ∨ s.otherGround = true

/-- The clash is not one of the witness only: every employee, office holder and contractor in the case of st. 3, for a
lesser offence, before any conviction and without another ground, is caught. -/
theorem collide_of (s : Case) (ha : cl59.scope s) (ht : s.tiedToOpening = true) (hl : s.penalty.lesser)
    (hc : s.convicted = false) (hb : s.courtBan = false) (ho : s.otherGround = false) :
    Collide cl59 zkp19 s := by
  refine ⟨Norm.applies_of_no_exceptions rfl ha, ⟨ht, ?_⟩, ?_⟩
  · intro e he
    simp only [zkp19, List.mem_singleton] at he
    subst he
    simp [hb]
  · intro c ⟨h1, h2⟩
    have h2' := h2 (by
      rcases ha.2 with h | h | h
      · exact Or.inl (h1.1 h)
      · exact Or.inr (Or.inl (h1.2.1 h))
      · exact Or.inr (Or.inr (h1.2.2 h)))
    simp [Case.onset, hl, hc, ho] at h2'

/-- An assistant, employed at the institution, not an office holder, indicted for using a forged private document
(krivotvorenje isprave, KZ FBiH čl. 373 st. 1: a fine or prison of up to three years). The indictment is confirmed,
no judgment has been given, there is no detention, court ban or other ground. -/
def employeeCase : Case where
  employee := true
  officeHolder := false
  termRunning := false
  contractor := false
  institutionKnows := true
  offence := .forgeryOfDocuments
  penalty := ⟨36, true⟩
  confirmed := true
  convicted := false
  ended := false
  tiedToOpening := true
  courtBan := false
  otherGround := false

/-- The same charge against an office holder who is not employed there, in his term (st. 7). -/
def officeCase : Case := { employeeCase with employee := false, officeHolder := true, termRunning := true }

/-- The same charge against a lecturer engaged under another contract (st. 10). -/
def contractorCase : Case := { employeeCase with employee := false, contractor := true }

theorem collide_employee : Collide cl59 zkp19 employeeCase :=
  collide_of _ ⟨⟨rfl, rfl, Or.inl (by decide)⟩, Or.inl rfl⟩ rfl (Or.inl (by decide)) rfl rfl rfl

theorem collide_office : Collide cl59 zkp19 officeCase :=
  collide_of _ ⟨⟨rfl, rfl, Or.inl (by decide)⟩, Or.inr (Or.inl ⟨rfl, rfl⟩)⟩ rfl (Or.inl (by decide)) rfl rfl rfl

theorem collide_contractor : Collide cl59 zkp19 contractorCase :=
  collide_of _ ⟨⟨rfl, rfl, Or.inl (by decide)⟩, Or.inr (Or.inr ⟨rfl, rfl, rfl⟩)⟩ rfl (Or.inl (by decide)) rfl rfl rfl

/-- The assistant of `employeeCase` must be suspended (st. 3: forgery is listed, the indictment is confirmed), but čl. 19
lets such a consequence begin only with a conviction (up to three years). The canton's law and the Federation's law are of
different legal orders and neither gives way by its text, so no reconciling rule decides. -/
theorem conflict : GenuineConflict cl59 zkp19 :=
  ⟨employeeCase, collide_employee, unsettled_of_order_ne (by simp [cl59, zkp19]) (fun h => h) (fun h => h)⟩

/-- The same for the office holder (st. 7). -/
theorem conflict_office : GenuineConflict cl59 zkp19 :=
  ⟨officeCase, collide_office, unsettled_of_order_ne (by simp [cl59, zkp19]) (fun h => h) (fun h => h)⟩

/-- The same for the person engaged under another contract (st. 10). -/
theorem conflict_contractor : GenuineConflict cl59 zkp19 :=
  ⟨contractorCase, collide_contractor, unsettled_of_order_ne (by simp [cl59, zkp19]) (fun h => h) (fun h => h)⟩

/-- Control: if the cantonal rule is not one on the consequences of the opening of proceedings, čl. 19 does not
govern the case and nothing collides. -/
theorem no_collision_if_not_tied (s : Case) (h : s.tiedToOpening = false) : ¬ Collide cl59 zkp19 s := by
  intro hc
  have := hc.2.1.1
  simp [zkp19, h] at this

/-- Control: for an offence punishable by more than five years, once the indictment is confirmed, both are met. -/
theorem no_collision_graver (s : Case) (hp : 60 < s.penalty.maxPrisonMonths) (hc : s.confirmed = true) :
    ¬ Collide cl59 zkp19 s := by
  intro h
  refine h.2.2 ⟨true, true, true⟩ ⟨⟨fun _ => rfl, fun _ => rfl, fun _ => rfl⟩, fun _ => Or.inl (Or.inr ⟨?_, hc⟩)⟩
  intro hl
  rcases hl with hl | hl <;> omega

/-- Control: with another ground for the measure (detention, …) both are met. -/
theorem no_collision_other_ground (s : Case) (ho : s.otherGround = true) : ¬ Collide cl59 zkp19 s :=
  fun h => h.2.2 ⟨true, true, true⟩ ⟨⟨fun _ => rfl, fun _ => rfl, fun _ => rfl⟩, fun _ => Or.inr ho⟩

end BihLaw.Findings.Bih2680CrossCheck
