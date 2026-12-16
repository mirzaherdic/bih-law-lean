import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0091, cross-check (MH-325)

Second formalization, written without reading `BihLaw.Findings.Bih0091` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the texts in
`corpus/fbih/zakon-o-agenciji-za-bankarstvo-federacije-bosne-i-hercegovine/` (75/17, no amending
act) and `corpus/fbih/zakon-o-bankama/` (27/17, 22/25, 59/26; čl. 164 and 165 are as in 27/17).

**The provisions.** Zakon o Agenciji za bankarstvo Federacije Bosne i Hercegovine (Službene novine
Federacije BiH 75/17):

* čl. 39 st. 1: "Povjerljive informacije su podaci, činjenice i okolnosti koje su ovlaštena lica
  Agencije saznala na osnovu obavljanja poslova iz svoje nadležnosti …"; "Povjerljive informacije
  smatraju se poslovnom tajnom."
* čl. 39 st. 2: "Povjerljive informacije ne smiju se otkrivati bilo kojem drugom licu ili državnom
  tijelu osim u zajedničkom ili sažetom obliku, na osnovu kojeg nije moguće utvrditi pojedine banke
  i druge finansijske subjekte koje nadzire Agencija … na koje se odnose takve povjerljive
  informacije."
* čl. 39 st. 3: the prohibition does not apply where the information is necessary for criminal
  proceedings (tač. a) or, in bankruptcy or liquidation, for creditors' claims (tač. b): exceptions.
* čl. 41 st. 1: the Agency may disclose confidential information to the listed bodies and persons
  (supervisors, courts and bodies in liquidation or bankruptcy, auditors, deposit insurance, courts
  and prosecutors, financial-stability bodies, central banks, ministries of finance, clearing houses,
  colleges of supervisors). A bank's shareholders are not among them. Taken as an exception.
* čl. 52: procedures begun before the law entered into force are finished under the old law.
* čl. 54: in force on the eighth day after publication (published 4. 10. 2017, so 12. 10. 2017).

Zakon o bankama (Službene novine Federacije BiH 27/17, 22/25, 59/26):

* čl. 164 st. 1 tač. c: the Agency may "naloži[ti] nadzornom odboru banke da sazove, ili da
  direktno sazove skupštinu dioničara banke, ako nadzorni odbor ne postupi po ovom zahtjevu …".
* čl. 165 st. 1: "Ako banka nije izvršila naloženu mjeru Agencije iz člana 164. stav (1) tačka c)
  ovog zakona na način i u rokovima utvrđenim od Agencije, skupštinu banke može sazvati Agencija i
  utvrditi dnevni red radi donošenja potrebnih odluka."
* čl. 165 st. 2: "Agencija će za potrebe skupštine, na osnovu obavljenog nadzora, sačiniti izvještaj
  o poslovanju banke i učiniti ga dostupnim dioničarima."
* čl. 254: in force on the eighth day after publication (published 12. 4. 2017, so 20. 4. 2017).

**The collision.** A bank does not carry out the Agency's order under čl. 164 st. 1 tač. c, and the
Agency convenes the shareholders' meeting itself (čl. 165 st. 1). Čl. 165 st. 2 obliges it to draw up,
from its supervision, a report on that bank's operation and make it available to the shareholders.
The report's content is facts its staff learned in supervision, which čl. 39 st. 1 makes confidential;
the shareholders are "bilo koje drugo lice"; a report on the operation of one bank, given to that
bank's shareholders, identifies the bank, so it is not in the "zajednički ili sažeti oblik" st. 2
allows; no exception of st. 3 or recipient of čl. 41 covers them. No conduct of the Agency honours
both.

**Priority.** Both are laws of the Federation, different acts. Čl. 165 st. 2 is the narrower norm
(it governs only the report for an Agency-convened meeting), so *lex specialis* points to it; the
Agency law entered into force later (12. 10. 2017 against 20. 4. 2017), so *lex posterior* points to
čl. 39. Neither text says which prevails (čl. 16 of the Agency law yields only the rules of
administrative procedure). The rules point opposite ways: genuine (`unsettled_specialis_posterior`).

**Readings.**

* "izvještaj o poslovanju banke … na osnovu obavljenog nadzora" is read as containing "podaci,
  činjenice i okolnosti" learned in supervision, i.e. confidential information in the sense of čl. 39
  st. 1; a report with no such content would not be "na osnovu obavljenog nadzora".
* A report on one named bank, given to its shareholders, cannot be in a form "na osnovu kojeg nije
  moguće utvrditi pojedine banke": modelled as the three forms the Agency can choose (`Form`).
* The situation is the shareholders' meeting the Agency convenes under čl. 165 st. 1. Other recipients
  and other ways of disclosure are left out, for both norms alike.
-/

namespace BihLaw.Findings.Bih0091CrossCheck

open BihLaw

/-- The Agency's information for a shareholders' meeting of a bank it supervises. -/
structure Situation where
  /-- the information consists of facts the Agency's staff learned in supervision (čl. 39 st. 1) -/
  fromSupervision : Bool
  /-- the bank has not carried out the order of ZoB čl. 164 st. 1 tač. c in the manner and time set -/
  orderNotCarriedOut : Bool
  /-- the Agency convenes the shareholders' meeting itself (ZoB čl. 165 st. 1) -/
  agencyConvenes : Bool
  /-- čl. 39 st. 3 tač. a: the information is necessary for criminal proceedings -/
  forCriminalProceedings : Bool
  /-- čl. 39 st. 3 tač. b: bankruptcy or liquidation, information necessary for creditors' claims -/
  forInsolvencyClaims : Bool
  /-- čl. 41 st. 1: the recipient is one of the bodies or persons listed there -/
  recipientListed : Bool
  /-- čl. 52: the procedure began before the Agency law entered into force -/
  begunUnderOldLaw : Bool
  deriving Repr, DecidableEq

/-- In which form the Agency gives the shareholders information. -/
inductive Form where
  /-- nothing -/
  | none
  /-- "u zajedničkom ili sažetom obliku, na osnovu kojeg nije moguće utvrditi pojedine banke" -/
  | aggregate
  /-- a report on the operation of this bank -/
  | bankReport
  deriving Repr, DecidableEq

/-- What the Agency does for the meeting. -/
structure Conduct where
  form : Form
  deriving Repr, DecidableEq

def agencyAct : String := "Zakon o Agenciji za bankarstvo Federacije Bosne i Hercegovine"

def agencySrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := agencyAct,
    gazette := "Službene novine Federacije BiH 75/17", article }

def zobSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o bankama",
    gazette := "Službene novine Federacije BiH 27/17, 22/25, 59/26", article }

/-- čl. 39 st. 3 tač. a. -/
def criminal : Exception Situation :=
  { source := agencySrc "čl. 39 st. 3 tač. a", holds := fun s => s.forCriminalProceedings = true }

/-- čl. 39 st. 3 tač. b. -/
def insolvency : Exception Situation :=
  { source := agencySrc "čl. 39 st. 3 tač. b", holds := fun s => s.forInsolvencyClaims = true }

/-- čl. 41 st. 1. -/
def listedRecipient : Exception Situation :=
  { source := agencySrc "čl. 41 st. 1", holds := fun s => s.recipientListed = true }

/-- čl. 52. -/
def transitional : Exception Situation :=
  { source := agencySrc "čl. 52", holds := fun s => s.begunUnderOldLaw = true }

/-- Zakon o Agenciji čl. 39 st. 1–2: "Povjerljive informacije ne smiju se otkrivati bilo kojem drugom
licu … osim u zajedničkom ili sažetom obliku, na osnovu kojeg nije moguće utvrditi pojedine banke".
Condition: the information is confidential (learned in supervision, st. 1). Duty: give no report that
identifies the bank. Exceptions: st. 3 tač. a, b; čl. 41 st. 1; čl. 52. -/
def secrecy : Norm Situation Conduct :=
  { source := agencySrc "čl. 39 st. 1, 2",
    enacted := 20171012,
    scope := fun s => s.fromSupervision = true,
    exceptions := [criminal, insolvency, listedRecipient, transitional],
    deontic := .duty fun _ c => c.form ≠ .bankReport }

/-- ZoB čl. 165 st. 1–2: where the bank has not carried out the order of čl. 164 st. 1 tač. c and the
Agency convenes the meeting, "Agencija će za potrebe skupštine, na osnovu obavljenog nadzora, sačiniti
izvještaj o poslovanju banke i učiniti ga dostupnim dioničarima." Conditions: order not carried out,
meeting convened by the Agency, report resting on supervision. Duty: make the report on the bank
available. -/
def report : Norm Situation Conduct :=
  { source := zobSrc "čl. 165 st. 1, 2",
    enacted := 20170420,
    scope := fun s => s.orderNotCarriedOut = true ∧ s.agencyConvenes = true ∧
      s.fromSupervision = true,
    deontic := .duty fun _ c => c.form = .bankReport }

/-- The witness: the bank ignored the order to convene, the Agency convenes the meeting and must
report from its supervision; no exception applies. -/
def witness : Situation :=
  { fromSupervision := true, orderNotCarriedOut := true, agencyConvenes := true,
    forCriminalProceedings := false, forInsolvencyClaims := false, recipientListed := false,
    begunUnderOldLaw := false }

theorem collide : Collide secrecy report witness := by
  refine ⟨⟨rfl, ?_⟩, ⟨⟨rfl, rfl, rfl⟩, ?_⟩, ?_⟩
  · intro e he
    simp [secrecy] at he
    rcases he with rfl | rfl | rfl | rfl <;>
      simp [criminal, insolvency, listedRecipient, transitional, witness]
  · intro e he
    simp [report] at he
  · intro c ⟨h1, h2⟩
    exact h1 h2

/-- Čl. 165 st. 2 is strictly narrower than čl. 39 st. 2 (laws of one order and rank). -/
theorem report_special : PrevailsBy .specialis report secrecy := by
  refine ⟨rfl, rfl, fun _ h => h.2.2, ?_⟩
  exact ⟨{ witness with agencyConvenes := false }, rfl, fun h => by simp [report] at h⟩

/-- The Agency law is the later act. -/
theorem secrecy_later : PrevailsBy .posterior secrecy report := by
  refine ⟨rfl, rfl, ?_, by decide, by decide⟩
  simp [secrecy, report, agencySrc, zobSrc, agencyAct]

theorem unsettled : ¬ Settled secrecy report ∧ ¬ Settled report secrecy :=
  (unsettled_specialis_posterior report_special secrecy_later).symm

/-- The Agency convenes the meeting of a bank that ignored its order under ZoB čl. 164 st. 1 tač. c.
ZoB čl. 165 st. 2 obliges it to give the shareholders a report on that bank's operation drawn from
its supervision; Zakon o Agenciji čl. 39 st. 2 forbids disclosing such information to any other
person except in a form that does not identify the bank. The earlier special law and the later
general one point opposite ways. -/
theorem conflict : GenuineConflict secrecy report :=
  ⟨witness, collide, unsettled⟩

end BihLaw.Findings.Bih0091CrossCheck
