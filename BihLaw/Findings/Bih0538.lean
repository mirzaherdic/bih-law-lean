import BihLaw.Defects

/-!
# BIH-0538: subsidiary liability for indirect taxes requires insolvency established "u skladu sa članom 88. stav (2) ovog Pravilnika", a provision on cost documents (state Pravilnik o provođenju postupka prinudne naplate indirektnih poreza čl. 15 st. 1 tač. a)

Pravilnik o provođenju postupka prinudne naplate indirektnih poreza (Službeni glasnik BiH 35/20, no amendments),
adopted by the Director of the Indirect Taxation Authority (UIO) under Zakon o postupku prinudne naplate indirektnih
poreza čl. 23 st. 3. Formalized in MH-563.

čl. 15 st. 1: "U slučajevima predviđenim zakonom, supsidijarno odgovorno lice iz člana 23. Zakona o postupku
indirektnog oporezivanja obavezno je da plati glavni dug nastao po osnovu indirektnih poreza ukoliko je:
a) utvrđena nesolventnost glavnog dužnika i pojedinačno i solidarno odgovornog lica u skladu sa članom 88. stav (2)
ovog Pravilnika i
b) doneseno rješenje o utvrđivanju supsidijarne odgovornosti."

čl. 88 (Poglavlje VII, "Troškovi postupka") st. 2: "Svi troškovi prinudne naplate koji su u vezi sa predmetom,
iskazani u obliku potvrde, fakture, specifikacije ili druge isprave sastavni su dio spisa predmeta." It puts cost
documents in the case file and says nothing of insolvency. The rulebook establishes insolvency in Poglavlje VI:
čl. 83 st. 1 "Nesolventnim se smatraju svi dužnici koji, prema saznanju UIO, nemaju imovinu iz koje se može namiriti
dug."; čl. 84 st. 1 "Šef grupe za prinudnu naplatu proglašava nesolventnost dužnika i nenaplativost duga."; st. 2
"… nakon utvrđivanja nesolventnosti glavnog dužnika, pojedinačno, solidarno i supsidijarno odgovornih lica, ako
postoje."; st. 4–5 the summary procedure and one decision on insolvency and uncollectability. The laws say the same
without a procedure of their own: Zakon o postupku prinudne naplate indirektnih poreza (89/05, 62/11) čl. 20 st. 1
"UIO poslije proglašenja nesolventnosti glavnog dužnika i pojedinačno i solidarno odgovornih lica, ako postoje,
izdaje rješenje o proglašenju supsidijarne odgovornosti, …"; Zakon o postupku indirektnog oporezivanja (89/05,
100/13) čl. 21 st. 6 "Da bi se proglasila supsidijarna odgovornost, potrebno je proglasiti nesolventnost (neuspjeh)
glavnog dužnika i pojedinačno i solidarno odgovornih lica."

**No route to čl. 88 st. 2.** Unlike BIH-0532 (where čl. 4.20 of the Izborni zakon sends a refused mandate to the
cited article), no provision of the rulebook, of the two laws or of the other state indirect-tax acts in `corpus/`
refers to čl. 88 of the rulebook except čl. 15 st. 1 itself (searched in MH-563), and none establishes insolvency
"in accordance with" it. Taken as the law's article by mistake, ZPIO čl. 88 st. 2 lists the acts of a limited check
("U postupku ograničene provjere, UIO vrši samo sljedeće radnje: …"), no insolvency either; the citation says "ovog
Pravilnika" in any case.

**The readings** (`Reading`). "u skladu sa članom 88. stav (2)" is read as qualifying "utvrđena nesolventnost"
(insolvency established in accordance with the provision). Attached instead to "pojedinačno i solidarno odgovornog
lica" (a jointly liable person in accordance with čl. 88 st. 2), it fails the same way: čl. 88 st. 2 makes no one
liable. Points a and b are joined ("i"), as are the conditions of the opening words.
* `literal`: insolvency established under the provision cited. The cited provision lays down no establishing of
  insolvency, so no insolvency is ever established under it, and the rule has no case (`defect`). The finding rests
  on this reading, the one on which BIH-0429, 0430 and 0529 were proved.
* `corrected`: the reference read as one to čl. 83–84 (evidently the intended target; MH-549 found the rulebook's 17
  other references to its own articles all fit). The rule lives (`live_corrected`).
* `notContrary`: "u skladu sa" read as "not contrary to" čl. 88 st. 2, which any declaration meets. The rule lives
  (`live_notContrary`).

Modelling choices. A situation is a person claimed by the UIO for a principal indirect-tax debt. Each condition of
čl. 15 st. 1 is a field. The provision under which insolvency was established is a field, constrained by what each
provision lays down (`Provision.laysDownInsolvency`, from the articles quoted above): an act of the UIO is taken under
a provision that provides for it. The rulebook's point a omits the laws' "ako postoje"; the finding does not rest on
that, so the model does not distinguish whether a jointly liable person exists.
-/

namespace BihLaw.Findings.Bih0538

open BihLaw

/-- The provisions under which the insolvency of the principal debtor and the jointly liable persons could be
established, as far as čl. 15 st. 1 needs them. -/
inductive Provision where
  /-- rulebook čl. 83–84 (who is insolvent; the head of the enforcement group declares it, also in the summary
  procedure and in one decision with the uncollectability of the debt) -/
  | cl83to84
  /-- the laws themselves: ZPNIP čl. 20 st. 1 and ZPIO čl. 21 st. 6 -/
  | laws
  /-- rulebook čl. 88 st. 2 (cost documents form part of the case file) -/
  | cl88st2
  deriving DecidableEq

/-- Whether the provision lays down the establishing of insolvency (read from the articles quoted in the module
header). -/
def Provision.laysDownInsolvency : Provision → Bool
  | .cl83to84 => true
  | .laws => true
  | .cl88st2 => false

/-- A person the UIO claims as subsidiarily liable for a principal indirect-tax debt. -/
structure Situation where
  /-- a case provided for by law ("U slučajevima predviđenim zakonom") -/
  caseProvidedByLaw : Bool
  /-- the person is a subsidiarily liable person under ZPIO čl. 23 ("supsidijarno odgovorno lice iz člana 23.") -/
  subsidiarilyLiableUnder23 : Bool
  /-- the claim is for a principal debt arising from indirect taxes ("glavni dug nastao po osnovu indirektnih
  poreza") -/
  principalIndirectTaxDebt : Bool
  /-- the provision under which the insolvency of the principal debtor and of the jointly liable person was
  established; `none` if it was not established -/
  insolvencyEstablishedUnder : Option Provision
  /-- an act of establishing insolvency is taken only under a provision that lays it down -/
  underProvidingProvision : ∀ p, insolvencyEstablishedUnder = some p → p.laysDownInsolvency = true
  /-- a decision on subsidiary liability has been issued ("doneseno rješenje o utvrđivanju supsidijarne
  odgovornosti", čl. 15 st. 2 with čl. 13 st. 5) -/
  decisionIssued : Bool

/-- What "utvrđena nesolventnost … u skladu sa članom 88. stav (2) ovog Pravilnika" asks, on each reading. -/
inductive Reading where
  /-- established under the provision cited, čl. 88 st. 2 -/
  | literal
  /-- the reference read as one to čl. 83–84 -/
  | corrected
  /-- established in a way not contrary to čl. 88 st. 2 -/
  | notContrary
  deriving DecidableEq

/-- Point a on each reading. -/
def PointA : Reading → Situation → Prop
  | .literal, s => s.insolvencyEstablishedUnder = some .cl88st2
  | .corrected, s => s.insolvencyEstablishedUnder = some .cl83to84
  | .notContrary, s => s.insolvencyEstablishedUnder ≠ none

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravilnik o provođenju postupka prinudne naplate indirektnih poreza",
    gazette := "Službeni glasnik BiH 35/20", article }

/-- čl. 15 st. 1 (quoted in the module header), on reading `r`.

Conditions encoded, all joined: a case provided for by law; the person is subsidiarily liable under ZPIO čl. 23; a
principal debt from indirect taxes; point a (insolvency of the principal debtor and the jointly liable person
established in accordance with čl. 88 st. 2, read by `r`); point b (a decision on subsidiary liability issued). No
exception is written elsewhere (st. 3 limits what is owed, not when the duty arises). Compliant: the person pays the
principal debt. -/
def payAt (r : Reading) : Norm Situation Bool :=
  { source := src "čl. 15 st. 1",
    enacted := 20200627,
    scope := fun s => s.caseProvidedByLaw = true ∧ s.subsidiarilyLiableUnder23 = true ∧
      s.principalIndirectTaxDebt = true ∧ PointA r s ∧ s.decisionIssued = true,
    deontic := .duty fun _ pays => pays = true }

/-- The rule on the reading the finding rests on. -/
def pay : Norm Situation Bool := payAt .literal

/-- On the literal reading, point a needs insolvency established under čl. 88 st. 2, a provision that lays down no
establishing of insolvency; no situation has it, so the duty of čl. 15 st. 1 never arises. The proof uses the formal
conditions alone. -/
theorem defect : DeadRule pay :=
  deadRule_of_formal (P := fun s => s.insolvencyEstablishedUnder = some .cl88st2)
    (fun _ h => h.2.2.2.1)
    (fun s h => Bool.noConfusion (s.underProvidingProvision _ h))

/-- A managing director of a company whose insolvency, and that of its jointly liable persons, the head of the
enforcement group declared under čl. 84, and against whom the decision on subsidiary liability was issued. -/
def declaredUnder84 : Situation :=
  { caseProvidedByLaw := true, subsidiarilyLiableUnder23 := true, principalIndirectTaxDebt := true,
    insolvencyEstablishedUnder := some .cl83to84,
    underProvidingProvision := fun p h => by cases h; rfl,
    decisionIssued := true }

/-- Control: with the reference read as one to čl. 83–84, the rule has a case. -/
theorem live_corrected : ¬ DeadRule (payAt .corrected) :=
  not_deadRule_of_scope (s := declaredUnder84) ⟨rfl, rfl, rfl, rfl, rfl⟩

/-- Control: with "u skladu sa" read as "not contrary to", the rule has a case. -/
theorem live_notContrary : ¬ DeadRule (payAt .notContrary) :=
  not_deadRule_of_scope (s := declaredUnder84) ⟨rfl, rfl, rfl, fun h => Option.noConfusion h, rfl⟩

end BihLaw.Findings.Bih0538
