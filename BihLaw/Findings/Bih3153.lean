import BihLaw.Defeasible

/-!
# BIH-3153: foreigner employed for a fixed time: the certificate of employment and pay proves a source of income (RS evidence rulebook 86/14 čl. 6) vs only employment for an indefinite time does (state evidence rulebook 7/14 čl. 6)

Formalized in MH-2175. Правилник о начину прибављања доказа … (Službeni glasnik Republike Srpske 86/14); Pravilnik o preciziranju dokaza … (Službeni glasnik
BiH 7/14).

* RS čl. 6: 'Доказ да има обезбијеђен стални извор прихода у износу који омогућава егзистенцију или да је у стању да обезбиједи поуздан доказ о финансијским
  изворима за сопствено издржавање, странац обезбјеђује потврдом о радном односу и висини плате или доказом о другим сталним изворима прихода.'
* State čl. 6, the same sentence but for the list: 'potvrdom o radnom odnosu **na neodređeno vrijeme** i visini plaće, ili dokazom o visini penzije, ili
  dokazom o drugim stalnim izvorima prihoda.'

**One procedure, both rulebooks.** The RS ministry decides on the citizenship of BiH by the state conditions (state law čl. 31 st. 2, čl. 9; čl. 49 has the
Ministry of Civil Affairs specify the proofs) and with it on that of Republika Srpska: the application and the guarantee are for both (RS law čl. 11 st. 1
tač. k; RS rulebook Prilog 1), and one citizenship is not had without the other (RS law čl. 2). The condition is the same in both laws (state čl. 9 st. 1
tač. i, RS čl. 11 st. 1 tač. z).

**They collide.** For employment the state list asks for an indefinite time; a certificate of a fixed-term job is not on it. The RS list has the certificate of
employment without that condition: 'другим' counts employment as such among the constant sources.

**The readings not taken.**
* 'Стални извор прихода' in the RS rulebook means a permanent job (`no_collision_if_rs_means_permanent`). But the certificate is what proves the constant
  source, and the RS rulebook, later than the state one and otherwise worded after it, leaves the three words out.
* A fixed-term job is an 'other constant source' in the state rulebook (`no_collision_if_fixed_term_is_other_source`). But that rulebook names employment
  apart and says which employment counts; 'other' sources are those that are not employment.

**Priority.** Bylaws of two legal orders, neither giving way in its text: nothing settles the pair. State law čl. 1 st. 2 asks entity laws to agree with it; it
does not name bylaws and orders nothing here.

Modelling choices. An application is seen by the one means of support it relies on; the ground asks for the condition (not refugees or spouses). Savings are
another finding (BIH-3149, BIH-2351). Conduct: whether the ministry accepts the condition as proved.
-/

namespace BihLaw.Findings.Bih3153

open BihLaw

/-- What the applicant lives on and has a paper for. -/
inductive Support where
  | permanentJob
  | fixedTermJob
  | pension
  | otherConstantIncome
  deriving DecidableEq, Repr

structure Application where
  support : Support
  /-- the income is 'u iznosu koji omogućava egzistenciju' -/
  enoughToLiveOn : Bool
  deriving DecidableEq, Repr

def rsRulebook : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о начину прибављања доказа у поступку за стицање држављанства Републике Српске прирођењем и олакшаним прирођењем",
    gazette := "Službeni glasnik Republike Srpske 86/14", article := "čl. 6" }

def stateRulebook : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravilnik o preciziranju dokaza o ispunjavanju uvjeta za sticanje državljanstva Bosne i Hercegovine naturalizacijom i olakšanom naturalizacijom",
    gazette := "Službeni glasnik BiH 7/14", article := "čl. 6" }

/-- The state list: employment for an indefinite time, a pension, other constant sources. -/
def OnStateList (p : Support) : Prop := p = .permanentJob ∨ p = .pension ∨ p = .otherConstantIncome

/-- The RS list: employment, other constant sources (a pension among them). -/
def OnRsList (p : Support) : Prop := (p = .permanentJob ∨ p = .fixedTermJob) ∨ p = .pension ∨ p = .otherConstantIncome

/-- RS čl. 6 (quoted above), with its list. Conditions encoded: a proof on the list; an amount enough to live on. Allowed: the ministry accepts the condition
as proved. -/
def rsWith (list : Support → Prop) : Norm Application Bool :=
  { source := rsRulebook
    enacted := 20141007
    scope := fun s => list s.support ∧ s.enoughToLiveOn = true
    deontic := .permission fun _ accepts => accepts = true }

def rsProof : Norm Application Bool := rsWith OnRsList

/-- State čl. 6 (quoted above), with its list. Condition encoded: the source of income is to be proved (every situation). Compliant: the condition is accepted
only on a proof of the list. -/
def stateWith (list : Support → Prop) : Norm Application Bool :=
  { source := stateRulebook
    enacted := 20140129
    scope := fun _ => True
    deontic := .duty fun s accepts => accepts = true → list s.support }

def stateProof : Norm Application Bool := stateWith OnStateList

/-- An engineer with permanent residence in Prijedor, on a contract for one year with a good salary, without other income. -/
def witness : Application := ⟨.fixedTermJob, true⟩

/-- `witness`: by the RS rulebook the ministry may accept the certificate; by the state rulebook it may not. -/
theorem conflict : GenuineConflict rsProof stateProof :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl (Or.inr rfl), rfl⟩, Norm.applies_of_no_exceptions rfl trivial, true, rfl,
      fun h => by rcases h rfl with h | h | h <;> cases h⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: with a permanent job in the RS rulebook too, the lists agree. -/
theorem no_collision_if_rs_means_permanent (s : Application) : ¬ Collide (rsWith OnStateList) stateProof s :=
  fun ⟨hr, _, _, _, hn⟩ => hn fun _ => hr.1.1

/-- Control: nor if the state rulebook's 'other constant sources' take in a fixed-term job. -/
theorem no_collision_if_fixed_term_is_other_source (s : Application) :
    ¬ Collide rsProof (stateWith fun p => OnStateList p ∨ p = .fixedTermJob) s := by
  intro ⟨hr, _, _, _, hn⟩
  apply hn
  intro _
  rcases hr.1.1 with (h | h) | h
  · exact Or.inl (Or.inl h)
  · exact Or.inr h
  · exact Or.inl (Or.inr h)

/-- Control: only the fixed-term job is in dispute. -/
theorem apart_unless_fixed_term (s : Application) (h : s.support ≠ .fixedTermJob) : ¬ Collide rsProof stateProof s := by
  intro ⟨hr, _, _, _, hn⟩
  apply hn
  intro _
  rcases hr.1.1 with (h' | h') | h'
  · exact Or.inl h'
  · exact absurd h' h
  · exact Or.inr h'

end BihLaw.Findings.Bih3153
