import BihLaw.Defects

/-!
# BIH-3917: the internal auditor of an open joint-stock company must report to an audit committee the company need not have

Republika Srpska, Закон о привредним друштвима, Službeni glasnik Republike Srpske 127/08 to 45/25. Formalized in MH-2602.

* čl. 323 st. 2: 'У извршењу својих дужности интерни ревизор акционарског друштва: а) контролише и извјештава одбор за ревизију о вјеродостојности и комплетности финансијских
  извјештаја друштва'; points b and v also name the audit committee.
* čl. 320 st. 1 (100/11 čl. 37): the founding act or statute of an open company may, and of one listed on the official stock exchange market must, provide for internal audit, 'а може
  се одредити да друштво има одбор за ревизију'. So the committee is optional.
* čl. 322 st. 1, 2: the committee's members are elected by the general meeting or named by the founders. The auditor cannot create it.
* čl. 323 st. 9: 'Ако затворено акционарско друштво има интерну ревизију, а нема одбор за ревизију, интерни ревизор извјештаје из става 2. овог члана доставља скупштини акционара
  друштва.' St. 8 gives the committee's tasks to the auditor, again only in a closed company.

**Reading.** St. 2 binds the internal auditor of every joint-stock company, with or without a committee. St. 9 says so itself: it speaks of 'извјештаје из става 2.' in a company without a
committee and gives them another addressee, which would have no sense if st. 2 asked for no reports there. It does this for closed companies only. The readings that save the duty
are controls: st. 2 only where a committee exists (`meetable_if_only_with_committee`), and st. 9 by analogy in an open company (`meetable_by_analogy`). Neither is in the text.
-/

namespace BihLaw.Findings.Bih3917

open BihLaw

/-- A joint-stock company and what its founding act or statute provides. -/
structure Company where
  /-- 'затворено' (otherwise 'отворено') -/
  closed : Bool
  /-- shares 'уврштене на службено берзанско тржиште' -/
  listed : Bool
  internalAudit : Bool
  auditCommittee : Bool
  deriving Repr

/-- What čl. 320 st. 1 asks of an open company: internal audit when it is listed. It asks for no committee. -/
def LawfulOpen (s : Company) : Prop := s.closed = false ∧ (s.listed = true → s.internalAudit = true)

/-- To whom the internal auditor delivers the reports of st. 2 a, b and v. -/
inductive Addressee where
  | auditCommittee
  | generalMeeting
  | boardOfDirectors
  | nobody
  deriving DecidableEq, Repr

def lawSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Закон о привредним друштвима",
    gazette := "Službeni glasnik Republike Srpske 127/08, 58/09, 100/11, 67/13, 100/17, 82/19, 17/23, 45/25", article }

/-- čl. 323 st. 9 (quoted above): in a closed company without a committee the reports go to the general meeting. -/
def closedWithoutCommittee : Exception Company :=
  { source := lawSource "čl. 323 st. 9", holds := fun s => s.closed = true ∧ s.internalAudit = true ∧ s.auditCommittee = false }

/-- čl. 323 st. 2 a, b, v (quoted above). Scope: a joint-stock company with internal audit, since only there is an internal auditor. Complying: the reports go to the audit committee, which
is possible only if the company has one (čl. 320 st. 1, 322). -/
def reportToCommittee : Norm Company Addressee :=
  { source := lawSource "čl. 323 st. 2"
    enacted := 20090108
    scope := fun s => s.internalAudit = true
    exceptions := [closedWithoutCommittee]
    deontic := .duty fun s c => c = .auditCommittee ∧ s.auditCommittee = true }

/-- A listed company whose statute provides for internal audit, as it must, and for no audit committee, as it may. -/
def witness : Company := { closed := false, listed := true, internalAudit := true, auditCommittee := false }

theorem witness_lawful : LawfulOpen witness := ⟨rfl, fun _ => rfl⟩

theorem witness_governed : reportToCommittee.applies witness := by
  refine ⟨rfl, fun e he => ?_⟩
  cases he with
  | head => exact fun h => Bool.false_ne_true h.1
  | tail _ h => cases h

/-- **The defect.** The auditor of this company must report to the audit committee. There is none, the company is not obliged to have one, and the substitute addressee of st. 9 is for closed
companies. -/
theorem defect : ImpossibleDuty reportToCommittee :=
  (impossibleDuty_iff (n := reportToCommittee) rfl).2 ⟨witness, witness_governed, fun _ h => Bool.false_ne_true h.2⟩

/-- The same in every open company, listed or not, with internal audit and no committee. -/
theorem every_open_company (s : Company) (ho : s.closed = false) (hi : s.internalAudit = true) (hc : s.auditCommittee = false) :
    ImpossibleDutyAt reportToCommittee s := by
  refine ⟨⟨hi, fun e he => ?_⟩, fun _ h => Bool.false_ne_true (hc.symm.trans h.2)⟩
  cases he with
  | head => exact fun h => Bool.false_ne_true (ho.symm.trans h.1)
  | tail _ h => cases h

/-! ## The readings not taken -/

/-- St. 2 read as a duty only where a committee exists. -/
def onlyWithCommittee : Norm Company Addressee :=
  { reportToCommittee with scope := fun s => s.internalAudit = true ∧ s.auditCommittee = true }

theorem meetable_if_only_with_committee : ¬ ImpossibleDuty onlyWithCommittee :=
  not_impossibleDuty_of_meetable (n := onlyWithCommittee) rfl fun _ h => ⟨.auditCommittee, rfl, h.1.2⟩

/-- St. 9 applied by analogy to open companies. -/
def anyWithoutCommittee : Exception Company :=
  { source := lawSource "čl. 323 st. 9", holds := fun s => s.internalAudit = true ∧ s.auditCommittee = false }

theorem meetable_by_analogy : ¬ ImpossibleDuty { reportToCommittee with exceptions := [anyWithoutCommittee] } := by
  refine not_impossibleDuty_of_meetable (n := { reportToCommittee with exceptions := [anyWithoutCommittee] }) rfl fun s h => ⟨.auditCommittee, rfl, ?_⟩
  cases hc : s.auditCommittee with
  | true => rfl
  | false => exact absurd ⟨h.1, hc⟩ (h.2 anyWithoutCommittee (List.Mem.head _))

end BihLaw.Findings.Bih3917
