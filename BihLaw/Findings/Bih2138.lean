import BihLaw.Defeasible

/-!
# BIH-2138: a municipality that denies a family the child allowance, fined 2.000 to 15.000 KM as 'subjekt' (Kanton Sarajevo social protection law čl. 173 st. 1 tač. 1, st. 2) vs a municipality cannot be liable for a misdemeanour (FBiH Zakon o prekršajima čl. 10)

Formalized in MH-1576; twin of BIH-1512.

**The cantonal law** ("the Law"): Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom (38/14 consolidated, amendments to
13/25 applied in `corpus/`):
* čl. 173 st. 1: 'Novčanom kaznom u iznosu od 2.000,00 do 15.000,00 KM kaznit će se za prekršaj ustanova odnosno subjekt, ako: 1) korisniku, protivno
  odredbama ovog zakona, uskrati ili ograniči prava koja mu pripadaju'.
* st. 2: 'Za prekršaj iz stava 1. ovog člana kaznit će se i odgovorna osoba u ustanovi i odgovorna osoba u općinskoj službi za upravu'.
* čl. 4 st. 2: for the protection of families with children the mayor organises the municipal service. čl. 131: 'O pravima u oblasti zaštite porodice sa
  djecom u prvom stepenu rješava općinski načelnik.'

**The federal law** ("ZP"): Zakon o prekršajima (63/14, 19/25).
* čl. 10: 'Za prekršaj ne mogu biti odgovorni Federacija, kanton, grad, općina i mjesne zajednice.' No exception.
* čl. 2 st. 6: 'Prekršaj mogu počiniti fizička i pravna lica.' čl. 12 st. 1 and 15 st. 1: it covers the misdemeanours of cantonal laws.
* čl. 113 st. 2: 'U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon.'

**The offender is the municipality.** The mayor and the service are organs of the municipality, and the legal person is the municipality (FBiH Zakon o
principima lokalne samouprave, 49/06, 51/09, čl. 6: 'Jedinica lokalne samouprave ima svojstvo pravnog lica.').

**'Subjekt'.** The Law uses the word only here and does not define it. One reading for BIH-2137 and BIH-2138 (`Reading.providers`): whoever, besides the
institutions, carries out the activity of social protection and the protection of families with children. Grounds:
* 'odnosno subjekt' has to add someone to 'ustanova'. The federal law on the basics of social protection (36/99 to 16/23), which fills the Law's gaps
  (čl. 2), says who these others are. čl. 3 st. 1: 'Djelatnost … obavljaju ustanove socijalne zaštite ili općinska služba za upravu.' čl. 4: the activity
  'mogu obavljati i humanitarne organizacije, udruženja građana, vjerske zajednice i organizacije koje oni osnivaju, građanin pojedinac i strana fizička
  ili pravna lica'.
* st. 2, since 28/18 čl. 27, fines 'za prekršaj iz stava 1.' also ('i') 'odgovorna osoba u općinskoj službi za upravu'. Then the misdemeanour of st. 1 can be
  committed on the side of the municipality, which is no institution: it can only be the 'subjekt'.
The wider reading (`anyOffender`: whoever does what a point of st. 1 describes) gives the same result. Readings not taken: `legalPersons` (only a legal person)
and `cl4Only` (the providers of čl. 4 only). For the narrower ones speaks that a penal provision is read strictly.
On `legalPersons` the conflict stands too (`conflict_legal_persons`); on `cl4Only` the municipality is no 'subjekt' and nothing collides
(`no_collision_if_private`). Then st. 2 fines the municipal official alone, though its words tie him to a misdemeanour of st. 1.

**Kind.** Two duties on the decision about the misdemeanour, as in BIH-1512. The fine of the responsible person (st. 2) is not affected.

**Priority.** Two legal orders: ZP čl. 113 st. 2 names the norm to apply and does not settle the pair (`docs/method/conflicts.md`).
-/

namespace BihLaw.Findings.Bih2138

/-- Whom 'subjekt' takes in, beside institutions. -/
inductive Reading where
  /-- whoever does what a point of st. 1 describes -/
  | anyOffender
  /-- legal persons only -/
  | legalPersons
  /-- those who carry out the activity under čl. 3 and 4 of the federal law 36/99, the municipal service included -/
  | providers
  /-- those of čl. 4 only -/
  | cl4Only
  deriving Repr, DecidableEq

/-- Who denied the right. -/
inductive Offender where
  /-- an institution of social protection, such as the cantonal centre for social work -/
  | institution
  /-- a municipality, through its mayor and service (čl. 4 st. 2, 131) -/
  | municipality
  /-- another legal person that carries out the activity (čl. 4 of the federal law 36/99) -/
  | otherLegal
  /-- a natural person who carries out the activity -/
  | citizen
  deriving Repr, DecidableEq

/-- Whether the offender is a 'subjekt'. -/
def IsSubjekt : Reading → Offender → Prop
  | .anyOffender, o => o ≠ .institution
  | .legalPersons, o => o = .municipality ∨ o = .otherLegal
  | .providers, o => o = .municipality ∨ o = .otherLegal ∨ o = .citizen
  | .cl4Only, o => o = .otherLegal ∨ o = .citizen

structure Case where
  offender : Offender
  /-- the beneficiary has the right under the Law -/
  rightExists : Bool
  /-- it was denied or limited, contrary to the Law and culpably (ZP čl. 2 st. 2) -/
  denied : Bool
  deriving Repr

/-- The decision on the misdemeanour. -/
inductive Decision where
  /-- held liable and fined this amount, in KM -/
  | fined (amount : Nat)
  | notLiable
  deriving DecidableEq, Repr

def cantonalAct : String := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom"

def cantonalGazette : String := "Službene novine Kantona Sarajevo 38/14 (prečišćeni tekst), 38/16, 44/17, 28/18, 52/21, 40/22, 13/25"

/-- Čl. 173 st. 1 tač. 1 with st. 2 (quoted above). Conditions: an institution or a 'subjekt', a right that belongs to the beneficiary, denied or limited
contrary to the Law. Compliant: a fine of 2.000 to 15.000 KM. -/
def fineOwed (r : Reading) : Norm Case Decision :=
  { source := { jurisdiction := .canton "Sarajevo", rank := .law, act := cantonalAct, gazette := cantonalGazette,
                article := "čl. 173 st. 1 tač. 1, čl. 173 st. 2, čl. 131" }
    scope := fun c => (c.offender = .institution ∨ IsSubjekt r c.offender) ∧ c.rightExists = true ∧ c.denied = true
    deontic := .duty fun _ d => ∃ x, d = .fined x ∧ 2000 ≤ x ∧ x ≤ 15000 }

/-- ZP čl. 10 (quoted above). Condition: the offender is a municipality. Compliant: it is not held liable. -/
def notLiable : Norm Case Decision :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima", gazette := "Službene novine Federacije BiH 63/14, 19/25",
                article := "čl. 10" }
    scope := fun c => c.offender = .municipality
    deontic := .duty fun _ d => d = .notLiable }

/-- A municipal service refuses the child allowance to a family of čl. 136. -/
def witness : Case := ⟨.municipality, true, true⟩

theorem conflict_of (r : Reading) (h : IsSubjekt r .municipality) : GenuineConflict (fineOwed r) notLiable :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨.inr h, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
      fun _ ⟨⟨_, h1, _⟩, h2⟩ => Decision.noConfusion (h1.symm.trans h2)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The witness in words: the municipality above denied a right contrary to the Law, so čl. 173 st. 1 has it fined as the 'subjekt'. ZP čl. 10 says it cannot
be liable. -/
theorem conflict : GenuineConflict (fineOwed .providers) notLiable := conflict_of _ (.inl rfl)

/-- The same on the wider reading. -/
theorem conflict_any_offender : GenuineConflict (fineOwed .anyOffender) notLiable := conflict_of _ (fun h => Offender.noConfusion h)

/-- The same where 'subjekt' means legal persons only. -/
theorem conflict_legal_persons : GenuineConflict (fineOwed .legalPersons) notLiable := conflict_of _ (.inl rfl)

/-- Where 'subjekt' means only the providers of čl. 4, nothing collides. -/
theorem no_collision_if_private (c : Case) : ¬ Collide (fineOwed .cl4Only) notLiable c := by
  intro ⟨h1, h2, _⟩
  have hm : c.offender = .municipality := h2.1
  have h := h1.1.1
  rw [hm] at h
  rcases h with h | h | h <;> exact Offender.noConfusion h

/-- Control: an institution is not named in ZP čl. 10. -/
theorem no_collision_institution (r : Reading) (a b : Bool) : ¬ Collide (fineOwed r) notLiable ⟨.institution, a, b⟩ :=
  fun ⟨_, h, _⟩ => Offender.noConfusion h.1

end BihLaw.Findings.Bih2138
