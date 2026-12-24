import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0096: fine on the responsible person of a legal person that acquires bank shares without consent: 2 000–10 000 KM (ZoB čl. 243 st. 1 tač. d, st. 2) vs 1 000–5 000 KM (ZoB čl. 246 st. 1–2)

Zakon o bankama (Službene novine Federacije BiH 27/17, with 22/25 and 59/26 applied in corpus/; neither
amendment touches čl. 243 or 246). Formalized in MH-336.

The law: 'Novčanom kaznom od 10.000,00 KM do 50.000,00 KM kaznit će se za prekršaj drugo pravno lice ako:
… d) stekne dionice banke na način suprotno odredbi člana 29. st. (1), (2) i (5) ovog zakona;' (čl. 243
st. 1, headed 'Prekršaji drugih lica'); 'Za prekršaje iz stava (1) ovog člana kaznit će se odgovorno lice
iz pravnog lica novčanom kaznom od 2.000,00 KM do 10.000,00 KM.' (st. 2). 'Za prekršaj kaznit će se
dioničar banke koji je pravno lice ako stekne dionice banke ili postupi suprotno odredbi člana 29. st. (1),
(2) i (5) ovog zakona …' (čl. 246 st. 1, headed 'Prekršaji dioničara'); 'Za prekršaj kaznit će se
odgovorno lice pravnog lica koji počini prekršaj iz stava (1) ovoga člana novčanom kaznom od 1.000,00 KM
do 5.000,00 KM.' (st. 2). Čl. 29 st. 1 and 2 require the Agency's prior consent for acquiring a qualifying
holding and for crossing 20 %, 30 % and 50 %.

Modelling choices.
* Reading of 'drugo pravno lice' (čl. 243 st. 1). The chapter fines the bank in čl. 240 ('Prekršaji
  banke'), banks seated in RS and Brčko in čl. 241, members of a bank's organs in čl. 242, and 'drugih
  lica' in čl. 243. The one chapeau 'drugo pravno lice' governs all of st. 1's points, and its tač. a
  (using the word 'banka' contrary to čl. 4 st. 2) and tač. b (taking deposits from the public contrary
  to the ban of čl. 4 st. 4) can only be committed by a legal person that is not a bank; čl. 240 st. 1
  tač. a and n fine the bank for the same conduct as čl. 243 st. 1 tač. b and l. So 'drugo pravno lice'
  is read as a legal person other than a bank (a 'banka' of čl. 2 tač. a: a joint-stock company seated
  in the Federation with the Agency's licence). Čl. 240 has no point for a bank that acquires another
  bank's shares contrary to čl. 29; čl. 246 ('dioničar banke koji je pravno lice') reaches it.
  On the other reading ('drugo' = other than the bank whose shares are acquired) every shareholder of
  čl. 246 would also fall under čl. 243, čl. 246 would be strictly narrower and *lex specialis* would
  settle the collision; that reading leaves tač. a and b without sense and is not taken.
* Situation: a legal person that acquired a bank's shares contrary to čl. 29 st. 1 or 2 (the case of the
  finding; st. 5, a sale without notice, is not modelled, in neither norm). Fields: whether it is a bank,
  and whether it is a shareholder of the bank whose shares it acquired (čl. 246: 'dioničar banke'; an
  acquirer through a controlled company, 'posredno' in čl. 29 st. 1, is not).
* Conduct: the fine, in KM, the court imposes on the legal person's responsible person.
* A statutory range both bounds the court and leaves the amount within it to the court: 'kaznit će se …
  novčanom kaznom od … do …'. Čl. 243 st. 2 is modelled as the permission to impose any amount within
  2 000–10 000 KM; čl. 246 st. 2 as the duty to stay within 1 000–5 000 KM. Read as two duties only, the
  ranges overlap at 2 000–5 000 KM and nothing collides; the finding is that one article lets the court
  fine 8 000 KM for the very offence for which the other forbids more than 5 000 KM.
* Priority: one act, so posterior does not order them; neither paragraph names the other; the conditions
  cross (čl. 243 reaches a non-bank that acquired indirectly and is no shareholder, čl. 246 a bank that is
  a shareholder): `unsettled_within_act_of_incomparable`. The fines on the legal person itself agree
  (10 000–50 000 KM in both), as do those on natural persons (čl. 243 st. 3, čl. 246 st. 3).
-/

namespace BihLaw.Findings.Bih0096

/-- A legal person that acquired shares of a bank contrary to čl. 29 st. 1 or 2. -/
structure Case where
  /-- The offender is a legal person (čl. 243 st. 1, čl. 246 st. 1). -/
  legalPerson : Bool
  /-- The offender is itself a bank: a joint-stock company seated in the Federation with the Agency's
  licence (čl. 2 tač. a). Such a person is not a 'drugo pravno lice' of čl. 243 st. 1. -/
  bank : Bool
  /-- The offender is a shareholder of the bank whose shares it acquired ('dioničar banke', čl. 246 st. 1). -/
  shareholder : Bool
  /-- It acquired the shares without the Agency's prior consent, contrary to čl. 29 st. 1 or 2. -/
  acquiredContrary29 : Bool
  deriving Repr

/-- Conduct: the fine imposed on the legal person's responsible person, in KM. -/
abbrev FineKM := Nat

def zakonSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o bankama",
    gazette := "Službene novine Federacije BiH 27/17, 22/25, 59/26", article }

/-- Čl. 243 st. 2 with st. 1 tač. d: "Za prekršaje iz stava (1) ovog člana kaznit će se odgovorno lice iz
pravnog lica novčanom kaznom od 2.000,00 KM do 10.000,00 KM." St. 1: "… kaznit će se za prekršaj drugo
pravno lice ako: … d) stekne dionice banke na način suprotno odredbi člana 29. st. (1), (2) i (5) ovog
zakona;"

Conditions encoded: a legal person, not a bank ('drugo pravno lice', read as above), that acquired bank
shares contrary to čl. 29. Allowed: any fine from 2 000 to 10 000 KM. -/
def range243 : Norm Case FineKM :=
  { source := zakonSource "čl. 243 st. 1 tač. d, st. 2"
    scope := fun s => s.legalPerson = true ∧ s.bank = false ∧ s.acquiredContrary29 = true
    deontic := .permission fun _ c => 2000 ≤ c ∧ c ≤ 10000 }

/-- Čl. 246 st. 2 with st. 1: "Za prekršaj kaznit će se odgovorno lice pravnog lica koji počini prekršaj iz
stava (1) ovoga člana novčanom kaznom od 1.000,00 KM do 5.000,00 KM." St. 1: "Za prekršaj kaznit će se
dioničar banke koji je pravno lice ako stekne dionice banke ili postupi suprotno odredbi člana 29. st. (1),
(2) i (5) ovog zakona …"

Conditions encoded: a shareholder of the bank that is a legal person and acquired the bank's shares
contrary to čl. 29. Compliant: a fine from 1 000 to 5 000 KM. -/
def range246 : Norm Case FineKM :=
  { source := zakonSource "čl. 246 st. 1, st. 2"
    scope := fun s => s.legalPerson = true ∧ s.shareholder = true ∧ s.acquiredContrary29 = true
    deontic := .duty fun _ c => 1000 ≤ c ∧ c ≤ 5000 }

/-- Witness: a trading company, already holding 12 % of a bank's shares, buys up to 25 % without the
Agency's consent (čl. 29 st. 2). -/
def witness : Case := { legalPerson := true, bank := false, shareholder := true, acquiredContrary29 := true }

/-- A bank that buys a qualifying holding in another bank without consent: under čl. 246 only. -/
def bankShareholder : Case := { legalPerson := true, bank := true, shareholder := true, acquiredContrary29 := true }

/-- A company that acquires the holding indirectly, through a company it controls, and is no shareholder of
the bank: under čl. 243 only. -/
def indirectAcquirer : Case :=
  { legalPerson := true, bank := false, shareholder := false, acquiredContrary29 := true }

theorem collide : Collide range243 range246 witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    ⟨8000, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩⟩

/-- The witness in words: a trading company that holds 12 % of a bank's shares buys up to 25 % without
the Agency's prior consent, contrary to čl. 29 st. 2. It is a legal person other than a bank, so čl. 243
st. 1 tač. d describes the offence, and its director as responsible person may be fined 2 000–10 000 KM
(st. 2); it is a shareholder of the bank that is a legal person, so čl. 246 st. 1 describes the same
offence, and the director may be fined only 1 000–5 000 KM (st. 2). A fine of 8 000 KM, which the court
may set under čl. 243 st. 2, is above what čl. 246 st. 2 allows. One act; neither article names the other,
and their conditions cross (a bank shareholder falls under čl. 246 only, a non-bank acquiring through a
subsidiary under čl. 243 only): the conflict is genuine. -/
theorem conflict : GenuineConflict range243 range246 :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := indirectAcquirer) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.1))
      (not_moreSpecific_of (t := bankShareholder) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The rule on several misdemeanours (MH-1161)

FBiH Zakon o prekršajima (Službene novine Federacije BiH 63/14, 19/25) čl. 24 st. 1: 'Ukoliko okrivljeni jednom ili sa više radnji
počini više prekršaja, novčana kazna utvrdit će se za svaki pojedini prekršaj, a onda će biti izrečena jedinstvena novčana kazna …'. It
presupposes several misdemeanours; a misdemeanour is the breach of a regulation (čl. 2 st. 1).
Both articles punish the breach of one rule, čl. 29, by one acquisition; they differ only in how they name the offender, and
for the legal person itself and for natural persons they set the same fines. So there is one misdemeanour, described twice.
Čl. 24 then has nothing to join, and the one fine is bound by both ranges. The theorem below shows that the finding rests on this reading. -/

/-- Which article a fine is fixed under, were they two misdemeanours. -/
inductive Offence where
  | under243
  | under246
  deriving DecidableEq, Repr

/-- A fine fixed for one of two misdemeanours (Zakon o prekršajima čl. 24 st. 1), in KM. -/
structure Fixing where
  offence : Offence
  amount : FineKM
  deriving DecidableEq, Repr

/-- `range243`, bounding only the fine for its own misdemeanour. -/
def range243IfTwo : Norm Case Fixing :=
  { source := range243.source
    scope := range243.scope
    deontic := .permission fun _ f => f.offence = .under243 ∧ 2000 ≤ f.amount ∧ f.amount ≤ 10000 }

/-- `range246`, bounding only the fine for its own misdemeanour. -/
def range246IfTwo : Norm Case Fixing :=
  { source := range246.source
    scope := range246.scope
    deontic := .duty fun _ f => f.offence = .under246 → 1000 ≤ f.amount ∧ f.amount ≤ 5000 }

/-- On the reading not taken (čl. 243 and čl. 246 as two misdemeanours, each with its own fine) nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide range243IfTwo range246IfTwo s := by
  intro ⟨_, _, f, ⟨h, _⟩, hn⟩
  exact hn fun h' => Offence.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih0096
