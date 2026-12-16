import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0119: client due diligence when money laundering is suspected: required whatever the exemptions (AML law čl. 12 st. 1 tač. e) vs not to be continued when the obliged entity reasonably believes it would tip off the client (Pravilnik čl. 17 st. 3)

Zakon o sprečavanju pranja novca i finansiranja terorističkih aktivnosti (Službeni glasnik BiH 13/24) and
the Council of Ministers' Pravilnik o provođenju Zakona o sprečavanju pranja novca i finansiranja
terorističkih aktivnosti (Službeni glasnik BiH 8/26, under the law's čl. 101 st. 1). Formalized in MH-328.

The law: 'Obveznik iz člana 5. ovog zakona dužan je preduzeti mjere identifikacije i praćenja klijenta
prilikom: … e) postojanja sumnje na pranje novca ili finansiranje terorističkih aktivnosti bez obzira na
iznos transakcije ili sredstava, bez obzira na sva moguća odstupanja, izuzeća ili pragove' (čl. 12 st. 1);
the measures are those of čl. 11 st. 1 (identity, beneficial owner, purpose of the relationship or
transaction, ongoing monitoring including the source of funds); 'ako postoje razlozi za sumnju … prikuplja
podatke iz stava (1) ovog člana' (čl. 15 st. 9); a bank is an obliged entity (čl. 5 st. 1 tač. a); not
taking the measures under čl. 11 and 12 is an offence (čl. 100). The Pravilnik: 'U slučajevima kada obveznik
ustanovi sumnju na pranje novca, finansiranje terorističkih aktivnosti ili finansiranje širenja oružja za
masovno uništenje i opravdano vjeruju da će provođenje postupka identifikacije i praćenja klijenta inicirati
dojavu klijentu, neće nastaviti postupak i podnijet će izvještaj o sumnjivoj transakciji' (čl. 17 st. 3).

Modelling choices.
* Situation: a bank and an existing client (a new client could be refused under the law's čl. 14 st. 4,
  which the model leaves aside for both norms alike). Fields: whether the bank suspects money laundering
  or terrorist financing.
* 'opravdano vjeruju da će provođenje postupka identifikacije i praćenja klijenta inicirati dojavu
  klijentu' is an `OpenTerm`: a justified belief about how the client will react, which the bank forms
  and its supervisor reviews; the Pravilnik gives no criteria. The theorem takes it as a hypothesis.
* Conduct: whether the bank continues the identification and monitoring measures. The report to the FIU
  that the Pravilnik also requires is compatible with the law (čl. 42) and left out.
* The law's tipping-off ban (čl. 88 st. 1) forbids telling the client that information was or will be
  sent to the FIU, that the FIU asked for data or ordered measures, or 'da je u toku ili je moguća analiza';
  it forbids disclosure, not the measures, and the bank can ask what čl. 11 requires without telling the
  client any of that. So it is not read as an exception to čl. 12 st. 1 tač. e. A reader who takes asking
  for the source of funds of a suspicious client as disclosing that an analysis 'je moguća' would see a
  collision of čl. 12 and čl. 88 inside the law, which the Pravilnik resolves; that reading is the doubt
  left to the cross-check.
* 'bez obzira na sva moguća odstupanja, izuzeća ili pragove' is the law's own words excluding exemptions;
  it is not encoded as `overrides` (that works only within one rank). Priority: the law outranks the
  Pravilnik (`superior`), which decides but does not reconcile. Bylaw against its law: genuine
  (`unsettled_of_rank_ne`).
-/

namespace BihLaw.Findings.Bih0119

/-- A bank (an obliged entity, AML law čl. 5 st. 1 tač. a) and an existing client. -/
structure Case where
  /-- The bank suspects money laundering or terrorist financing in connection with the client. -/
  suspicion : Bool
  deriving Repr

/-- Conduct: whether the bank continues the identification and monitoring measures (čl. 11 st. 1). -/
abbrev Continues := Bool

def lawSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Zakon o sprečavanju pranja novca i finansiranja terorističkih aktivnosti",
    gazette := "Službeni glasnik BiH 13/24", article }

def pravilnikSource (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravilnik o provođenju Zakona o sprečavanju pranja novca i finansiranja terorističkih aktivnosti",
    gazette := "Službeni glasnik BiH 8/26", article }

/-- Pravilnik čl. 17 st. 3: the bank's justified belief that the measures would tip off the client. -/
def tipOff : OpenTerm Case :=
  { term := "opravdano vjeruju da će provođenje postupka identifikacije i praćenja klijenta inicirati dojavu klijentu",
    source := pravilnikSource "čl. 17 st. 3",
    decidedBy := "the obliged entity, under review by its supervisory body (AML law čl. 93)",
    why := "a justified belief about how the client will react; the Pravilnik gives no criteria" }

/-- AML law čl. 12 st. 1 tač. e: "Obveznik iz člana 5. ovog zakona dužan je preduzeti mjere
identifikacije i praćenja klijenta prilikom: … e) postojanja sumnje na pranje novca ili finansiranje
terorističkih aktivnosti bez obzira na iznos transakcije ili sredstava, bez obzira na sva moguća
odstupanja, izuzeća ili pragove."

Conditions encoded: the bank suspects money laundering or terrorist financing. Compliant: it carries
out (continues) the measures. -/
def cddOnSuspicion : Norm Case Continues :=
  { source := lawSource "čl. 12 st. 1 tač. e"
    scope := fun s => s.suspicion = true
    deontic := .duty fun _ c => c = true }

/-- Pravilnik čl. 17 st. 3: "U slučajevima kada obveznik ustanovi sumnju na pranje novca, finansiranje
terorističkih aktivnosti ili finansiranje širenja oružja za masovno uništenje i opravdano vjeruju da će
provođenje postupka identifikacije i praćenja klijenta inicirati dojavu klijentu, neće nastaviti postupak
i podnijet će izvještaj o sumnjivoj transakciji."

Conditions encoded: the bank suspects money laundering or terrorist financing (the Pravilnik's wider
'ili finansiranje širenja oružja' is not needed for the witness) and the open term `tipOff` holds.
Compliant: it does not continue the measures. -/
def stopOnTipOff : Norm Case Continues :=
  { source := pravilnikSource "čl. 17 st. 3"
    scope := fun s => s.suspicion = true ∧ tipOff.Holds s
    deontic := .duty fun _ c => c = false }

/-- Witness: the bank suspects money laundering by an existing client. -/
def witness : Case := { suspicion := true }

theorem collide (h : tipOff.Holds witness) : Collide cddOnSuspicion stopOnTipOff witness :=
  ⟨Norm.applies_of_no_exceptions rfl rfl,
    Norm.applies_of_no_exceptions rfl ⟨rfl, h⟩,
    fun c hc => by
      obtain ⟨h1, h2⟩ := hc
      rw [h1] at h2
      exact Bool.noConfusion h2⟩

/-- The witness in words: an existing client's instruction makes a bank suspect money laundering, and
the bank reasonably believes that asking for the source of the funds and the purpose of the transaction
would alert the client (the open term, a determination of the bank). The law obliges the bank to carry out
the identification and monitoring measures because of the suspicion, whatever the exemptions (čl. 12
st. 1 tač. e); the Pravilnik obliges it not to continue them (čl. 17 st. 3). No conduct honours both. A
bylaw against its law, neither yielding: the conflict is genuine, if the bank determines the belief so. -/
theorem conflict (h : tipOff.Holds witness) : GenuineConflict cddOnSuspicion stopOnTipOff :=
  ⟨witness, collide h, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0119
