import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0471: an impaired receivable taken into revenue in a prior period and unpaid twelve months after maturity, not sued, the debtor not confirming the balance: the expense recognised (FBiH Zakon o porezu na dobit čl. 17 st. 1 tač. a) vs not recognised without a reconciled statement, IOS (Pravilnik o primjeni Zakona o porezu na dobit čl. 38 st. 1, a contrario, with st. 2)

Zakon o porezu na dobit (FBiH; Službene novine Federacije BiH 15/16, 15/20; the Tax Administration's unofficial
consolidation; 15/20 changed čl. 16, 18, 19 and 49 only, so čl. 7, 9, 17 and 60 are the 15/16 text) and the Federal
Minister of Finance's Pravilnik o primjeni Zakona o porezu na dobit (Službene novine Federacije BiH 88/16, 11/17, 96/17,
94/19, 87/20, 33/22, 36/24, 84/24, 101/24, 43/25, 75/25, 39/26; the Tax Administration's consolidation of 3 June 2026),
adopted under čl. 60 st. 1 of the law. Formalized in MH-604.

Dates. Čl. 38 of the rulebook is among the provisions 11/17 wrote (`meta.json`: 11/17, a scan read as page images in
MH-297, writes čl. 1 st. 2, 38, 89, 92, 107, 110 and 118; which paragraphs of čl. 38 it replaced is not recorded); no
later amending rulebook names čl. 38 (the instructions of the other ten name čl. 1, 4, 12, 36, 41, 42, 47, 55, 57, 61,
62, 91, 93–95, 99, 101–119 and 121, MH-567). So čl. 38 has read as the consolidation prints it since 11/17 entered into
force in 2017. The witness's tax period, 2025, is after that, whichever paragraphs 11/17 wrote.

The texts.
* Law čl. 17 st. 1: 'Na teret rashoda priznaju se ispravke vrijednosti i/ili otpis potraživanja koja se u skladu sa
  računovodstvenim propisima iskazuju kao prihod, osim rashoda iz člana 9. stav (1) tačka k), pod uvjetima: a) da su
  potraživanja u prethodnom poreznom periodu bila uključena u prihode obveznika i da nisu naplaćena u roku 12 mjeseci od
  datuma dospijeća naplate ili b) da su potraživanja utužena ili da je pokrenut izvršni postupak ili da su potraživanja
  prijavljena u likvidacijskom ili stečajnom postupku nad dužnikom.' St. 2: receivables not shown as revenue, if st. 1's
  conditions are met. St. 3: not for financial institutions' reserves under supervisors' rules. Čl. 9 st. 1 tač. k:
  impairment of a receivable from a person the taxpayer also owes, up to that debt, is not recognised.
* Law čl. 7 st. 5: 'Porezno priznati rashodi obuhvaćaju sve dokumentirane rashode …, koje porezni obveznik snosi u svrhu
  ostvarivanja dobiti, ako su pravilno iskazani u finansijskim izvještajima.'
* Law čl. 60 st. 1: the rulebook prescribes 'utvrđivanje porezne osnovice, procedure utvrđivanja i naplate poreza, …
  i druga pitanja od značaja za primjenu ovog zakona'.
* Rulebook čl. 38 st. 1: 'Porezno priznatim rashodom smatraju se rashodi nastali na ime ispravke vrijednosti i/ili
  otpisa potraživanja, za koje porezni obveznik posjeduje, u skladu sa propisima o računovodstvu i reviziji Federacije,
  usaglašeno stanje dugovanja i potraživanja (Izvod otvorenih stavki: IOS), sa dužnikom, i ukoliko su ispunjeni uslovi
  iz člana 17. Stav (1) tačka a) Zakona.' St. 2: also those for which the taxpayer took the measures of law čl. 17 st. 1
  tač. b. St. 4: 'Kao dokaz da su potraživanja utužena … koristi se odgovarajući akt nadležnog organa …'. St. 5 tač. a:
  for receivables not shown as revenue, the IOS in every case.
* Zakon o Poreznoj upravi FBiH čl. 2 st. 1 gives that law's own provisions on filing, assessment, collection,
  inspection and the other listed matters priority over other laws (MH-595). It has no provision on write-offs, on the
  documents of an expense or on an IOS; the recognition of an expense is the tax base (profit tax law čl. 7, 17), not a
  matter on its list. It does not decide the case.

Readings the proof rests on.
* **IOS: proof or further condition (`Reading`).** Rulebook čl. 38 st. 1 joins the IOS to the law's tač. a with 'i'
  as a condition of recognition, and where the rulebook means proof it says so ('Kao dokaz', st. 4 for tač. b). So the
  IOS is a further condition: without it, and without a tač. b measure (st. 2), the expense is not recognised
  (`Reading.furtherCondition`). The law's own documentation condition (čl. 7 st. 5: documented, properly shown in the
  financial statements) is met by the impairment's accounting record; a debtor's refusal to sign the balance does not
  make the expense undocumented. The FBiH accounting law, to which both the law (čl. 2 st. 2 tač. g, čl. 17 st. 1) and
  the rulebook ('u skladu sa propisima o računovodstvu i reviziji Federacije') refer, was not in `corpus/` in MH-604.
  If it made a confirmed balance a condition of showing the impairment properly, the law itself (čl. 7 st. 5) would
  deny the expense without the IOS, and nothing would collide (`Reading.accountingRequiresIOS`,
  `no_collision_if_accounting_requires_IOS`). The module proves the conflict on `Reading.furtherCondition`.
  Checked in MH-611 against the Zakon o računovodstvu i reviziji u FBiH (Službene novine Federacije BiH 15/21, now in
  `corpus/`): čl. 23 st. 1 makes reconciling mutual receivables and liabilities a duty before the financial statements
  are drawn up ('Pravna lica su dužna da prije sastavljanja finansijskih izvještaja usaglase međusobna potraživanja i
  obaveze (konfirmacija salda)'), with the IOS form as proof of a balance, st. 2 a duty of the creditor to send the
  debtor the unpaid items and st. 3 a duty of the debtor to answer within eight days (fined under čl. 127 st. 1
  tač. f). No article makes a balance confirmed by the debtor a condition of recognising or showing an impairment:
  recognition and measurement follow MRS/MSFI (čl. 4, 25, 26, 27 st. 2), all impairments are recognised
  (čl. 24 st. 1 tač. c podtač. 2), and doubtful and disputed receivables are explained in the notes (čl. 23 st. 5).
  So `Reading.accountingRequiresIOS` is not the act's reading.
* Law čl. 17 st. 1 grants recognition ('priznaju se … pod uvjetima'): a permission to treat the impairment as a
  recognised expense where the conditions hold. Rulebook čl. 38 st. 1 read *a contrario* (with st. 2) forbids it
  without an IOS and without a tač. b measure.
* Čl. 60 st. 1 lets the rulebook set how the base is determined; a condition the law does not set is not that. Whether
  the delegation could carry it does not matter for the conflict: *lex superior* names the law.

Modelling choices.
* Situation: one receivable the taxpayer impaired or wrote off in the tax period; whether it is shown as revenue under
  the accounting rules (law čl. 17 st. 1, as against st. 2); tač. a's two conditions; tač. b; whether the debtor is
  also the taxpayer's creditor (čl. 9 st. 1 tač. k, an exception); whether the expense is a financial institution's
  reserve (čl. 17 st. 3, an exception); whether the expense is documented and properly shown (čl. 7 st. 5); whether
  the taxpayer holds an IOS. Conduct: whether it treats the expense as recognised in its tax balance.
* The rulebook's prohibition is stated only for receivables shown as revenue that meet tač. a, so the model asserts
  nothing the rulebook does not.
* Bylaw against law, neither yields: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih0471

/-- How the IOS of rulebook čl. 38 st. 1 stands to the law. -/
inductive Reading where
  /-- The IOS is a further condition of recognition the law does not set. -/
  | furtherCondition
  /-- The accounting rules already make a confirmed balance a condition of showing the impairment properly
  (law čl. 7 st. 5), so the law needs it too. -/
  | accountingRequiresIOS
  deriving Repr, DecidableEq

/-- One receivable the taxpayer impaired or wrote off in the tax period. -/
structure Receivable where
  /-- Shown as revenue under the accounting rules (law čl. 17 st. 1; otherwise st. 2). -/
  shownAsRevenue : Bool
  /-- Included in the taxpayer's revenue in a prior tax period (čl. 17 st. 1 tač. a). -/
  inRevenuePriorPeriod : Bool
  /-- Not collected within 12 months of its maturity (tač. a). -/
  unpaid12MonthsAfterMaturity : Bool
  /-- Sued, enforcement started, or claimed in liquidation or bankruptcy of the debtor (tač. b). -/
  suedOrEnforcedOrClaimed : Bool
  /-- The debtor is also the taxpayer's creditor (law čl. 9 st. 1 tač. k; the expense up to that debt). -/
  debtorAlsoCreditor : Bool
  /-- The expense is a financial institution's reserve under the supervisors' rules (law čl. 17 st. 3). -/
  financialInstitutionReserve : Bool
  /-- The expense is documented and properly shown in the financial statements (law čl. 7 st. 5). -/
  documentedAndProperlyShown : Bool
  /-- The taxpayer holds a reconciled statement of the balance with the debtor (IOS, rulebook čl. 38 st. 1). -/
  iosHeld : Bool
  deriving Repr

/-- The taxpayer's tax balance. -/
structure Balance where
  /-- It treats the impairment or write-off as a recognised expense. -/
  recognised : Bool
  deriving DecidableEq, Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o porezu na dobit",
    gazette := "Službene novine Federacije BiH 15/16, 15/20", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dobit",
    gazette := "Službene novine Federacije BiH 88/16, 11/17, 96/17, 94/19, 87/20, 33/22, 36/24, 84/24, 101/24, 43/25, 75/25, 39/26",
    article }

/-- Law čl. 9 st. 1 tač. k, named in čl. 17 st. 1 ('osim rashoda iz člana 9. stav (1) tačka k)'): "rashodi na ime
ispravke vrijednosti potraživanja od lica kojem se istovremeno duguje, do iznosa obaveze prema tom licu". -/
def mutualDebt : Exception Receivable :=
  { source := lawSrc "čl. 9 st. 1 tač. k", holds := fun s => s.debtorAlsoCreditor = true }

/-- Law čl. 17 st. 3: "Odredbe ovog člana ne odnose se na finansijske institucije kod formiranja rezervi u skladu sa
propisima nadzornih organa." -/
def reserves : Exception Receivable :=
  { source := lawSrc "čl. 17 st. 3", holds := fun s => s.financialInstitutionReserve = true }

/-- On `Reading.accountingRequiresIOS`, an impairment without an IOS is not properly shown (law čl. 7 st. 5). -/
def accountingIOS (r : Reading) : Exception Receivable :=
  { source := lawSrc "čl. 7 st. 5 (read as requiring the IOS through the accounting rules)",
    holds := fun s => r = .accountingRequiresIOS ∧ s.iosHeld = false }

/-- Law čl. 17 st. 1 tač. a, with čl. 7 st. 5: "Na teret rashoda priznaju se ispravke vrijednosti i/ili otpis
potraživanja koja se u skladu sa računovodstvenim propisima iskazuju kao prihod, osim rashoda iz člana 9. stav (1)
tačka k), pod uvjetima: a) da su potraživanja u prethodnom poreznom periodu bila uključena u prihode obveznika i da nisu
naplaćena u roku 12 mjeseci od datuma dospijeća naplate ili …"

Conditions encoded: a receivable shown as revenue, included in revenue in a prior period, unpaid 12 months after
maturity, the expense documented and properly shown. Allowed: recognition. Exceptions: čl. 9 st. 1 tač. k, čl. 17
st. 3, and on `Reading.accountingRequiresIOS` the lack of an IOS. -/
def recognitionRight (r : Reading) : Norm Receivable Balance :=
  { source := lawSrc "čl. 17 st. 1 tač. a"
    scope := fun s => s.shownAsRevenue = true ∧ s.inRevenuePriorPeriod = true ∧
      s.unpaid12MonthsAfterMaturity = true ∧ s.documentedAndProperlyShown = true
    exceptions := [mutualDebt, reserves, accountingIOS r]
    deontic := .permission fun _ b => b.recognised = true }

/-- Rulebook čl. 38 st. 1 (a contrario, with st. 2): "Porezno priznatim rashodom smatraju se rashodi nastali na ime
ispravke vrijednosti i/ili otpisa potraživanja, za koje porezni obveznik posjeduje, u skladu sa propisima o
računovodstvu i reviziji Federacije, usaglašeno stanje dugovanja i potraživanja (Izvod otvorenih stavki: IOS), sa
dužnikom, i ukoliko su ispunjeni uslovi iz člana 17. Stav (1) tačka a) Zakona."; st. 2: "… i rashodi …, za koje je
porezni obveznik poduzeo mjere iz člana 17. Stav (1) tačka b) Zakona."

Conditions encoded: a receivable shown as revenue that meets tač. a, with no IOS and no tač. b measure. Compliant: the
expense is not recognised. -/
def iosRequired : Norm Receivable Balance :=
  { source := rulebookSrc "čl. 38 st. 1 (a contrario)"
    scope := fun s => s.shownAsRevenue = true ∧ s.inRevenuePriorPeriod = true ∧
      s.unpaid12MonthsAfterMaturity = true ∧ s.suedOrEnforcedOrClaimed = false ∧ s.iosHeld = false
    deontic := .duty fun _ b => b.recognised = false }

/-- Witness: a receivable taken into revenue in 2024 and unpaid more than 12 months after maturity, not sued; the debtor
returns no signed IOS; the impairment is booked and shown in the 2025 statements; no mutual debt. -/
def witness : Receivable :=
  { shownAsRevenue := true, inRevenuePriorPeriod := true, unpaid12MonthsAfterMaturity := true,
    suedOrEnforcedOrClaimed := false, debtorAlsoCreditor := false, financialInstitutionReserve := false,
    documentedAndProperlyShown := true, iosHeld := false }

theorem recognitionRight_applies {s : Receivable} (h : (recognitionRight .furtherCondition).scope s)
    (hk : s.debtorAlsoCreditor = false) (hf : s.financialInstitutionReserve = false) :
    (recognitionRight .furtherCondition).applies s := by
  refine ⟨h, ?_⟩
  intro e he
  simp only [recognitionRight, List.mem_cons, List.mem_singleton, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl
  · show ¬ s.debtorAlsoCreditor = true
    rw [hk]
    exact Bool.noConfusion
  · show ¬ s.financialInstitutionReserve = true
    rw [hf]
    exact Bool.noConfusion
  · intro ⟨hr, _⟩
    exact Reading.noConfusion hr

theorem collide : Collide (recognitionRight .furtherCondition) iosRequired witness :=
  ⟨recognitionRight_applies ⟨rfl, rfl, rfl, rfl⟩ rfl rfl,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl⟩,
    ⟨⟨true⟩, rfl, fun h => Bool.noConfusion h⟩⟩

/-- The witness in words: a company in Zenica invoiced 50.000 KM of goods in January 2024, took the receivable into its
2024 revenue, and the invoice fell due on 1 March 2024. It is still unpaid on 31 December 2025; the company has not sued
or started enforcement, and the debtor, asked to confirm the balance, returns no signed statement of open items (IOS).
The company owes the debtor nothing. It impairs the receivable in its 2025 statements under the accounting rules. Law
čl. 17 st. 1 tač. a: the receivable was in revenue in a prior period and is unpaid twelve months after maturity, so the
impairment is a recognised expense in the 2025 tax balance. Rulebook čl. 38 st. 1 and 2: without an IOS and without a
lawsuit, enforcement or a bankruptcy claim it is not. The rulebook forbids what the law allows. It is a bylaw of the law
and neither yields, so no reconciling rule decides (*lex superior* names the law). -/
theorem conflict : GenuineConflict (recognitionRight .furtherCondition) iosRequired :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- On `Reading.accountingRequiresIOS` nothing collides: without the IOS the law denies the expense too. -/
theorem no_collision_if_accounting_requires_IOS (s : Receivable) :
    ¬ Collide (recognitionRight .accountingRequiresIOS) iosRequired s := by
  intro ⟨⟨_, hall⟩, ⟨⟨_, _, _, _, hi⟩, _⟩, _⟩
  exact hall (accountingIOS .accountingRequiresIOS) (by simp [recognitionRight]) ⟨rfl, hi⟩

/-- Control: with an IOS the rulebook recognises the expense too. -/
theorem no_collision_with_IOS (r : Reading) (s : Receivable) (h : s.iosHeld = true) :
    ¬ Collide (recognitionRight r) iosRequired s := by
  intro ⟨_, ⟨⟨_, _, _, _, hi⟩, _⟩, _⟩
  rw [h] at hi
  exact Bool.noConfusion hi

/-- Control: a sued receivable (tač. b) is recognised without an IOS under rulebook čl. 38 st. 2. -/
theorem no_collision_if_sued (r : Reading) (s : Receivable) (h : s.suedOrEnforcedOrClaimed = true) :
    ¬ Collide (recognitionRight r) iosRequired s := by
  intro ⟨_, ⟨⟨_, _, _, hb, _⟩, _⟩, _⟩
  rw [h] at hb
  exact Bool.noConfusion hb

/-- Control: a receivable still within 12 months of maturity is under neither (law tač. a not met). -/
theorem no_collision_within_12_months (r : Reading) (s : Receivable) (h : s.unpaid12MonthsAfterMaturity = false) :
    ¬ Collide (recognitionRight r) iosRequired s := by
  intro ⟨⟨⟨_, _, hu, _⟩, _⟩, _⟩
  rw [h] at hu
  exact Bool.noConfusion hu

end BihLaw.Findings.Bih0471
