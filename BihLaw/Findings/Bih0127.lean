import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0127: reports by notaries and lawyers: every document made to transfer the right to manage or dispose of property (AML law čl. 44 tač. c) vs only gifts of money of 30 000 KM or more, transfers of company shares and transfers of a company's property (Pravilnik čl. 34 st. 1)

Zakon o sprečavanju pranja novca i finansiranja terorističkih aktivnosti (Službeni glasnik BiH 13/24) and the
Council of Ministers' Pravilnik o provođenju Zakona o sprečavanju pranja novca i finansiranja terorističkih
aktivnosti (Službeni glasnik BiH 8/26). Formalized in MH-332.

The law: 'Notari, advokati i advokatska društva dužni su FOO-u u roku od osam dana od dana ovjere ili obrade,
u skladu s članom 46. ovog zakona, dostaviti informacije i podatke: a) za svaki sačinjeni kupoprodajni ugovor o
prometu nekretnina u vrijednosti od 30.000 KM ili više; b) za svaki sačinjeni ugovor o pozajmici u vrijednosti
od 30.000 KM ili više; c) za svaku ispravu sačinjenu s ciljem prijenosa prava upravljanja i raspolaganja
imovinom' (čl. 44). Čl. 46 governs only the channel (the FIU's software, or post, courier, e-mail in
exceptional cases); no provision of the law delegates the content of čl. 44 to a bylaw (the Pravilnik is
made under čl. 101 st. 1, 'Podzakonske akte utvrđene ovim zakonom').

The Pravilnik: 'Pored isprava iz člana 44. tač. a) i b) Zakona, notari, advokati i advokatska društva su
dužni, u smislu člana 44. tačka c), dostaviti FOO sve isprave sačinjene s ciljem prenosa prava upravljanja i
raspolaganja imovinom i to: a) isprave kojima je cilj poklon novca u iznosu ili protivvrijednosti od 30.000 KM
ili više; b) isprave kojima je cilj prenos članskog udjela u privrednim društvima bez obzira na visinu
kapitala društva; c) isprave kojima je cilj prenos prava upravljanja ili raspolaganja imovinom privrednog
društva' (čl. 34 st. 1); on suspicion, a notary reports 'u svim drugim situacijama' too (st. 2).

Reading. 'u smislu člana 44. tačka c) … sve isprave … i to:' states which documents tač. c covers: 'sve'
('all') followed by 'i to' ('namely') closes the list, and a 30 000 KM threshold for gifts of money makes sense
only as a limit of the duty. So under the Pravilnik a notary need not report a tač. c document outside the
list, unless there is suspicion (st. 2, an `Exception`). The law has no such limit for tač. c (it sets
thresholds for tač. a and b only), and failing to send what čl. 44 requires is an offence: 'ne izvijesti FOO
ili mu ne dostavi informacije, podatke ili dokumentaciju propisanu čl. 42, 43. i 44. ovog zakona' (čl. 100
st. 3 tač. i; st. 8 for a natural person who carries on the activity independently, as a notary does).
A notary who reports everything honours both; the conflict is the release the Pravilnik gives against the
law's duty.

Modelling choices.
* Situation: a document a notary certifies or draws up; whether it is made to transfer the right to manage and
  dispose of property (law tač. c); whether it is a gift of money and its amount, a transfer of a share in a
  company, or a transfer of a company's right to manage or dispose of its property (Pravilnik tač. a–c);
  whether it is a document of law čl. 44 tač. a or b, which the Pravilnik keeps ('Pored isprava iz člana 44.
  tač. a) i b)'). Suspicion of money laundering or terrorist financing (Pravilnik st. 2) is an `OpenTerm`
  the notary determines, and the theorem assumes it is not met.
* Cross-check (MH-333): `BihLaw.Findings.Bih0127CrossCheck` proves the conflict with a lawyer's 9 000 KM gift
  of money. Two corrections came from the comparison: the Pravilnik's carve-out of tač. a and b documents
  (`pointAOrB`) was missing from `listOnly`, and suspicion was a plain `Bool` the witness set to false.
* Witness: a general power of attorney by which a natural person transfers the right to manage and dispose of
  her flat to another person. It is squarely a document 'sačinjena s ciljem prijenosa prava upravljanja i
  raspolaganja imovinom' and none of the Pravilnik's three kinds, so the witness does not depend on whether a
  gift deed falls under tač. c.
* Conduct: whether the notary sends the information to the FIU within eight days.
* Priority: a state bylaw against the state law, neither yielding: genuine (`unsettled_of_rank_ne`).
-/

namespace BihLaw.Findings.Bih0127

/-- A document certified or drawn up ('ovjera ili obrada') by a notary. -/
structure Case where
  /-- Made to transfer the right to manage and dispose of property (law čl. 44 tač. c). -/
  transfersManagementAndDisposal : Bool
  /-- A gift of money (Pravilnik čl. 34 st. 1 tač. a). -/
  moneyGift : Bool
  /-- The amount or counter-value of the gift, in KM. -/
  amountKM : Nat
  /-- A transfer of a share in a company (tač. b). -/
  shareTransfer : Bool
  /-- A transfer of the right to manage or dispose of a company's property (tač. c). -/
  companyProperty : Bool
  /-- A sale contract of real property or a loan contract of 30 000 KM or more (law čl. 44 tač. a, b;
  added in the cross-check, MH-333). -/
  pointAOrB : Bool
  deriving Repr

/-- Conduct: whether the notary sends the information to the FIU within eight days. -/
abbrev Reports := Bool

def lawSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Zakon o sprečavanju pranja novca i finansiranja terorističkih aktivnosti",
    gazette := "Službeni glasnik BiH 13/24", article }

def pravilnikSource (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravilnik o provođenju Zakona o sprečavanju pranja novca i finansiranja terorističkih aktivnosti",
    gazette := "Službeni glasnik BiH 8/26", article }

/-- The Pravilnik's list, čl. 34 st. 1 tač. a–c. -/
def listed (s : Case) : Prop :=
  (s.moneyGift = true ∧ 30000 ≤ s.amountKM) ∨ s.shareTransfer = true ∨ s.companyProperty = true

/-- AML law čl. 44 tač. c: "Notari, advokati i advokatska društva dužni su FOO-u u roku od osam dana od dana
ovjere ili obrade … dostaviti informacije i podatke: … c) za svaku ispravu sačinjenu s ciljem prijenosa prava
upravljanja i raspolaganja imovinom."

Conditions encoded: a notary (the type), a document made to transfer the right to manage and dispose of
property. Compliant: reporting within eight days. -/
def reportEvery : Norm Case Reports :=
  { source := lawSource "čl. 44 tač. c"
    scope := fun s => s.transfersManagementAndDisposal = true
    deontic := .duty fun _ c => c = true }

/-- Pravilnik čl. 34 st. 2 (an open term since the cross-check, MH-333; it was a plain `Bool`). -/
def suspicion : OpenTerm Case :=
  { term := "Ako postoji sumnja da se radi o pranju novca ili finansiranju terorističkih aktivnosti ili finansiranju širenja oružja za masovno uništenje"
    source := pravilnikSource "čl. 34 st. 2"
    decidedBy := "the notary, under the FIU's and the supervisors' review"
    why := "suspicion is the notary's own assessment; no formal test" }

/-- Pravilnik čl. 34 st. 2: "Ako postoji sumnja da se radi o pranju novca ili finansiranju terorističkih
aktivnosti …, notar je dužan FOO dostaviti informacije i podatke … i u svim drugim situacijama." -/
def onSuspicion : Exception Case :=
  { source := pravilnikSource "čl. 34 st. 2", holds := fun s => suspicion.Holds s }

/-- Pravilnik čl. 34 st. 1: "… notari, advokati i advokatska društva su dužni, u smislu člana 44. tačka c),
dostaviti FOO sve isprave sačinjene s ciljem prenosa prava upravljanja i raspolaganja imovinom i to: a) isprave
kojima je cilj poklon novca u iznosu ili protivvrijednosti od 30.000 KM ili više; b) isprave kojima je cilj
prenos članskog udjela u privrednim društvima bez obzira na visinu kapitala društva; c) isprave kojima je cilj
prenos prava upravljanja ili raspolaganja imovinom privrednog društva."

Read as the closed list of the documents tač. c covers (module comment). Conditions encoded: a document made
to transfer the right to manage and dispose of property, not one of law čl. 44 tač. a or b ("Pored isprava iz
člana 44. tač. a) i b) Zakona", added in the cross-check), not of the three listed kinds; exception: suspicion
(st. 2). Allows: not reporting it. -/
def listOnly : Norm Case Reports :=
  { source := pravilnikSource "čl. 34 st. 1"
    scope := fun s => s.transfersManagementAndDisposal = true ∧ s.pointAOrB = false ∧ ¬ listed s
    exceptions := [onSuspicion]
    deontic := .permission fun _ c => c = false }

/-- A general power of attorney over a natural person's flat, no suspicion. -/
def witness : Case :=
  { transfersManagementAndDisposal := true, moneyGift := false, amountKM := 0, shareTransfer := false,
    companyProperty := false, pointAOrB := false }

theorem listOnly_applies (hs : ¬ suspicion.Holds witness) : listOnly.applies witness := by
  refine ⟨⟨rfl, rfl, ?_⟩, ?_⟩
  · intro h
    rcases h with ⟨h, _⟩ | h | h <;> exact Bool.false_ne_true h
  · intro e he he'
    simp only [listOnly, List.mem_singleton] at he
    subst he
    exact hs he'

/-- The witness in words: a notary certifies a power of attorney by which a natural person gives another the
right to manage and dispose of her flat, with no suspicion of money laundering. The law obliges the notary to
send the FIU the information within eight days, as for every document made to transfer the right to manage and
dispose of property (čl. 44 tač. c). The Pravilnik, stating what tač. c covers, lists only gifts of money of
30 000 KM or more, transfers of company shares and of a company's property (čl. 34 st. 1), so the notary need
not report this document. A bylaw against its law, neither yielding: the conflict is genuine, given the
notary's finding of no suspicion (st. 2). -/
theorem conflict (hs : ¬ suspicion.Holds witness) : GenuineConflict listOnly reportEvery :=
  ⟨witness, ⟨listOnly_applies hs, Norm.applies_of_no_exceptions rfl rfl, ⟨false, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0127
