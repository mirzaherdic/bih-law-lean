import BihLaw.Defects

/-!
# BIH-3917, blind cross-check (MH-2608)

Independent second formalization, from the claim and the corpus text only
(`corpus/rs/zakon-o-privrednim-drustvima/`): to whom does the internal auditor of an open joint-stock company without an
audit committee report?

**The texts** (Закон о привредним друштвима):

* čl. 320 st. 1, in the words of 100/11 čl. 37: "Оснивачким актом или статутом отвореног акционарског друштва може се
  одредити, а код отвореног акционарског друштва чије су акције уврштене на службено берзанско тржиште мора се одредити да
  друштво има интерну ревизију, а може се одредити да друштво има одбор за ревизију."; st. 2: a closed one may have
  "интерног ревизора или одбор за ревизију".
* čl. 322 st. 1: "Чланове одбора за ревизију бира скупштина акционарског друштва …"
* čl. 323 st. 2: "У извршењу својих дужности интерни ревизор акционарског друштва: а) контролише и извјештава одбор за
  ревизију о вјеродостојности и комплетности финансијских извјештаја друштва, б) контролише и извјештава одбор за ревизију
  о …, в) контролише и извјештава одбор за ревизију о уговорима …"
* čl. 323 st. 9: "Ако затворено акционарско друштво има интерну ревизију, а нема одбор за ревизију, интерни ревизор
  извјештаје из става 2. овог члана доставља скупштини акционара друштва."; st. 8 likewise gives the committee's tasks to
  the internal auditor in a closed company only.

No provision of the act names another addressee for an open company. Banks have their own law and are not meant here. The
law on accounting and auditing is not in the corpus: whether it makes an audit committee compulsory for some listed
companies could not be read, so `unlisted_too` shows the same for an open company that is not listed.
-/

namespace BihLaw.Findings.Bih3917CrossCheck

/-- A joint-stock company, čl. 2 st. 2: "акционарско друштво (отворено и затворено)". -/
structure Company where
  isOpen : Bool
  /-- shares on the official stock exchange market -/
  listed : Bool
  /-- the founding act or the statute provides for internal audit -/
  internalAudit : Bool
  /-- the founding act or the statute provides for an audit committee -/
  committeeProvided : Bool
  /-- its members are elected or named (čl. 322 st. 1, 2) -/
  committeeElected : Bool
  deriving DecidableEq

/-- The founding act or statute is as čl. 320 st. 1 allows. -/
def Lawful (s : Company) : Prop :=
  s.listed = true → s.isOpen = true ∧ s.internalAudit = true

/-- An audit committee exists once the founding act or the statute provides for it and its members are chosen. -/
def CommitteeExists (s : Company) : Prop :=
  s.committeeProvided = true ∧ s.committeeElected = true

inductive Addressee where
  | auditCommittee
  | shareholdersMeeting
  | managingBoard
  deriving DecidableEq

/-- Where the auditor's reports under čl. 323 st. 2 а) to в) go; `none`: nowhere. -/
abbrev Conduct := Option Addressee

/-- What st. 2 asks: a report to the audit committee, which must exist to receive it. -/
def Reports (s : Company) (c : Conduct) : Prop :=
  c = some .auditCommittee ∧ CommitteeExists s

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Закон о привредним друштвима"
    gazette := "Službeni glasnik Republike Srpske 127/08, 58/09, 100/11, 67/13, 100/17, 82/19, 17/23, 45/25", article }

/-- čl. 323 st. 9: in a closed company without a committee the reports go to the shareholders' meeting instead. -/
def closedCompany : Exception Company :=
  { source := src "čl. 323 st. 9"
    holds := fun s => s.isOpen = false ∧ s.internalAudit = true ∧ s.committeeProvided = false }

/-- čl. 323 st. 2 а) to в): the internal auditor of a joint-stock company, wherever there is one, reports to the committee. -/
def reportToCommittee : Norm Company Conduct where
  source := src "čl. 323 st. 2"
  enacted := 20090108
  scope s := Lawful s ∧ s.internalAudit = true
  exceptions := [closedCompany]
  deontic := .duty Reports

/-- In every open company with internal audit and no provision for a committee the duty cannot be met. -/
theorem impossible_without_committee {s : Company} (hl : Lawful s) (ho : s.isOpen = true) (ha : s.internalAudit = true)
    (hc : s.committeeProvided = false) : ImpossibleDutyAt reportToCommittee s := by
  refine ⟨⟨⟨hl, ha⟩, ?_⟩, ?_⟩
  · intro e he h
    simp only [reportToCommittee, List.mem_singleton] at he
    subst he
    have := h.1
    rw [ho] at this
    cases this
  · intro c h
    have := h.2.1
    rw [hc] at this
    cases this

/-- An open company listed on the official market: its statute provides for internal audit, as it must, and for no audit
committee, as it may. -/
def witness : Company := ⟨true, true, true, false, false⟩

/-- The auditor of the witness company owes the reports to a committee that does not exist, and st. 9 helps closed companies
only. -/
theorem defect : ImpossibleDuty reportToCommittee :=
  ⟨witness, impossible_without_committee (fun _ => ⟨rfl, rfl⟩) rfl rfl rfl⟩

/-- The same in an open company that is not listed and has chosen internal audit. -/
theorem unlisted_too : ImpossibleDutyAt reportToCommittee ⟨true, false, true, false, false⟩ :=
  impossible_without_committee (fun h => by cases h) rfl rfl rfl

/-- Control: with a committee the duty can be met. -/
theorem possible_with_committee {s : Company} (h : CommitteeExists s) : ∃ c, Reports s c :=
  ⟨some .auditCommittee, rfl, h⟩

/-- Control: st. 9 takes the closed company without a committee out of the duty. -/
theorem closed_not_impossible {s : Company} (h : closedCompany.holds s) : ¬ ImpossibleDutyAt reportToCommittee s :=
  not_impossibleDutyAt_of_defeated ⟨closedCompany, by simp [reportToCommittee], h⟩

end BihLaw.Findings.Bih3917CrossCheck
