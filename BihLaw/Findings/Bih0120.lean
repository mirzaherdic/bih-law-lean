import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0120: client due diligence when money laundering is suspected: required whatever the exemptions (AML law čl. 12 st. 1 tač. e) vs to be stopped whenever it would make the client suspect a report to the FIU (FBiH and RS banking agencies' AML decisions čl. 18 st. 5)

Zakon o sprečavanju pranja novca i finansiranja terorističkih aktivnosti (Službeni glasnik BiH 13/24), and
the two entity banking agencies' decisions: Odluka o upravljanju rizikom od pranja novca i finansiranja
terorističkih aktivnosti (Službene novine Federacije BiH 79/24) and Одлука о управљању ризиком од прања
новца и финансирања терористичких активности (Službeni glasnik Republike Srpske 22/24). Formalized in
MH-328.

The law: 'Obveznik iz člana 5. ovog zakona dužan je preduzeti mjere identifikacije i praćenja klijenta
prilikom: … e) postojanja sumnje na pranje novca ili finansiranje terorističkih aktivnosti bez obzira na
iznos transakcije ili sredstava, bez obzira na sva moguća odstupanja, izuzeća ili pragove' (čl. 12 st. 1);
banks are obliged entities in the whole country (čl. 5 st. 1 tač. a). The FBiH decision: 'Ako bi
sprovođenje mjera identifikacije i praćenja izazvalo sumnju kod klijenta da obveznik sprovodi radnje i
mjere radi dostavljanja podataka FOO-u, obveznici su dužni da obustave poduzimanje tih radnji i mjera i o
tome sastave službenu zabilješku u pismenoj formi, koju odmah i bez odlaganja treba dostaviti FOO-u'
(čl. 18 st. 5); the RS decision says the same in Cyrillic (čl. 18 st. 5). Both bind banks (čl. 3) and cite
the law's čl. 93 and 101 as their basis.

Modelling choices.
* Situation: a bank (an obliged entity under the law, and under each decision's čl. 3) and an existing
  client (a new client could be refused under the law's čl. 14 st. 4, left aside for all norms alike).
  Field: whether the bank suspects money laundering or terrorist financing. The decisions' trigger does
  not need a suspicion.
* 'Ako bi sprovođenje mjera identifikacije i praćenja izazvalo sumnju kod klijenta da obveznik sprovodi
  radnje i mjere radi dostavljanja podataka FOO-u' is an `OpenTerm` in each decision: a forecast of the
  client's reaction that the bank makes and the Agency reviews; the decisions give no criteria. The
  theorem takes both as hypotheses.
* Conduct: whether the bank continues the identification and monitoring measures. The note to the FIU
  that the decisions require is compatible with the law and left out.
* The law's tipping-off ban (čl. 88 st. 1) forbids disclosure to the client (of reports, FIU requests and
  measures, 'da je u toku ili je moguća analiza'), not the measures; it is not read as an exception to
  čl. 12 st. 1 tač. e (the doubt is the same as in BIH-0119). The law's čl. 14 st. 4–5 (refuse or end a
  relationship when the measures cannot be carried out) presuppose inability, not a duty to stop.
* Priority: the decisions are entity bylaws; the state law binds banks in both entities. Different rank
  (and legal order), neither yielding: genuine (`unsettled_of_rank_ne`). The state law is the one to
  apply where they collide, but `Basis.superior` reaches across legal orders only through a
  constitution's priority clause, so no `Prevails` theorem is given (noted in the cross-check, MH-329).
-/

namespace BihLaw.Findings.Bih0120

/-- A bank and an existing client. -/
structure Case where
  /-- The bank suspects money laundering or terrorist financing in connection with the client. -/
  suspicion : Bool
  deriving Repr

/-- Conduct: whether the bank continues the identification and monitoring measures. -/
abbrev Continues := Bool

def lawSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Zakon o sprečavanju pranja novca i finansiranja terorističkih aktivnosti",
    gazette := "Službeni glasnik BiH 13/24", article }

def fbihSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Odluka o upravljanju rizikom od pranja novca i finansiranja terorističkih aktivnosti",
    gazette := "Službene novine Federacije BiH 79/24", article }

def rsSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Одлука о управљању ризиком од прања новца и финансирања терористичких активности",
    gazette := "Službeni glasnik Republike Srpske 22/24", article }

/-- FBiH decision čl. 18 st. 5: the forecast that the measures would make the client suspect a report. -/
def alertsFbih : OpenTerm Case :=
  { term := "Ako bi sprovođenje mjera identifikacije i praćenja izazvalo sumnju kod klijenta da obveznik sprovodi radnje i mjere radi dostavljanja podataka FOO-u",
    source := fbihSource "čl. 18 st. 5",
    decidedBy := "the bank, under the supervision of the Agencija za bankarstvo FBiH",
    why := "a forecast of the client's reaction; the decision gives no criteria" }

/-- RS decision čl. 18 st. 5: the same forecast. -/
def alertsRs : OpenTerm Case :=
  { term := "Ако би спровођење мјера идентификације и праћења изазвало сумњу код клијента да обвезник спроводи радње и мјере ради достављања података ФОО-у",
    source := rsSource "čl. 18 st. 5",
    decidedBy := "the bank, under the supervision of the Agencija za bankarstvo Republike Srpske",
    why := "a forecast of the client's reaction; the decision gives no criteria" }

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

/-- FBiH decision čl. 18 st. 5: "Ako bi sprovođenje mjera identifikacije i praćenja izazvalo sumnju kod
klijenta da obveznik sprovodi radnje i mjere radi dostavljanja podataka FOO-u, obveznici su dužni da
obustave poduzimanje tih radnji i mjera …"

Conditions encoded: the open term `alertsFbih`. Compliant: the bank stops the measures. -/
def stopFbih : Norm Case Continues :=
  { source := fbihSource "čl. 18 st. 5"
    scope := fun s => alertsFbih.Holds s
    deontic := .duty fun _ c => c = false }

/-- RS decision čl. 18 st. 5: "Ако би спровођење мјера идентификације и праћења изазвало сумњу код
клијента да обвезник спроводи радње и мјере ради достављања података ФОО-у, обвезници су дужни да
обуставе предузимање тих радњи и мјера …"

Conditions encoded: the open term `alertsRs`. Compliant: the bank stops the measures. -/
def stopRs : Norm Case Continues :=
  { source := rsSource "čl. 18 st. 5"
    scope := fun s => alertsRs.Holds s
    deontic := .duty fun _ c => c = false }

/-- Witness: the bank suspects money laundering by an existing client. -/
def witness : Case := { suspicion := true }

theorem collide_of {stop : Norm Case Continues} (hs : stop.applies witness)
    (hd : stop.deontic = .duty fun _ c => c = false) : Collide cddOnSuspicion stop witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl rfl, hs, ?_⟩
  rw [hd]
  intro c ⟨h1, h2⟩
  rw [h1] at h2
  exact Bool.noConfusion h2

/-- The witness in words: a bank in either entity comes to suspect money laundering by an existing
client and judges that the remaining checks (the source of the funds, the purpose of the transaction)
would make the client realise that data are being gathered for the FIU (the open term, a determination of
the bank). The state law obliges it to carry out the measures because of the suspicion, whatever the
exemptions (čl. 12 st. 1 tač. e); the agency's decision obliges it to stop them (FBiH and RS, čl. 18
st. 5). No conduct honours both. An entity bylaw against the state law, neither yielding: each conflict
is genuine, if the bank determines the forecast so. -/
theorem conflict (hf : alertsFbih.Holds witness) (hr : alertsRs.Holds witness) :
    GenuineConflict cddOnSuspicion stopFbih ∧ GenuineConflict cddOnSuspicion stopRs :=
  ⟨⟨witness, collide_of (Norm.applies_of_no_exceptions rfl hf) rfl,
      unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩,
    ⟨witness, collide_of (Norm.applies_of_no_exceptions rfl hr) rfl,
      unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩⟩

end BihLaw.Findings.Bih0120
