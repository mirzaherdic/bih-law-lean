import BihLaw.Defects

/-!
# BIH-3711 (rejected): certificates of settled tax in compulsory liquidation (RS Zakon o likvidacionom postupku čl. 24 st. 2 tač. 2 to 4)

Formalized in MH-2461. Liquidation law ("L"): Službeni glasnik Republike Srpske 82/19 (not amended).

* L čl. 24 st. 2: 'Uz prijedlog za pokretanje likvidacionog postupka dostavlja se i: … 2) uvjerenje Poreske uprave … o izmirenim direktnim poreskim obavezama, koje nije starije od 15 dana
  od dana podnošenja prijedloga', 3) the same of the Indirect Taxation Authority, 4) the same of the local authority. St. 1 names the bans and the penalty too, so compulsory
  liquidation is covered. L čl. 25 st. 2: without them the proposal is rejected.
* L čl. 8 st. 4: the court that banned the activity for good files the proposal.
* L čl. 2 st. 1: 'Likvidacionim postupkom obezbjeđuje se potpuno namirenje svih povjerilaca poslovnog subjekta.'
* RS Zakon o poreskom postupku (78/20, 37/22) čl. 17 st. 1: 'Poreska uprava o činjenicama o kojima vodi službenu evidenciju izdaje uvjerenje …, na osnovu podataka iz Jedinstvene
  kartice poreskog obveznika.' St. 2: on request of the taxpayer, its legal representative or attorney, within eight days. Čl. 4 st. 3 tač. 2: the Tax Administration 'dužna je dati podatke
  i informacije koje čuva kao službenu tajnu: … nadležnom sudu'.
* State Zakon o upravnom postupku čl. 162 st. 1, 3 and 5 and Zakon o Upravi za indirektno oporezivanje čl. 7 st. 1 tač. n (indirect tax), RS Zakon o opštem upravnom postupku čl. 159
  (local dues): certificates on facts of official records are issued according to the record, within five and eight days.

**The certificate shows the record; it is not issued only to those who owe nothing.** None of these laws makes that a condition. Liquidation exists to pay all creditors, so a
certificate that shows the debts serves it. This is an inference: 'o izmirenim' alone can mean that all is settled, and L čl. 51 st. 2 uses the same words where all debts must be paid;
but there a separate declaration says so (tač. 2). The same reading was taken of the Brčko law in BIH-3699.

**Who can ask.** For direct tax the court can get the data itself (čl. 4 st. 3), read here as including the certificate. For the other two certificates the laws speak of the party's
request; `debtorAsks` says whether the entity or its representative makes it. What happens when it refuses is not decided (`undecided_if_debtor_refuses`): that has nothing to do with the
debt, and is not this finding.
-/

namespace BihLaw.Findings.Bih3711

open BihLaw

/-- The three certificates of čl. 24 st. 2. -/
inductive Certificate where
  /-- tač. 2, Tax Administration -/
  | direct
  /-- tač. 3, Indirect Taxation Authority -/
  | indirect
  /-- tač. 4, local authority -/
  | local
  deriving Repr, DecidableEq

/-- The longest time for issuing each, in days. -/
def Certificate.days : Certificate → Nat
  | .direct => 8
  | .indirect => 5
  | .local => 8

/-- A business entity over which a court has to propose compulsory liquidation. Amounts in KM. -/
structure Entity where
  /-- what is owed on the certificate's record -/
  owed : Nat
  /-- the day the decision that bans the activity for good became final -/
  banFinal : Nat
  /-- the entity, its representative or attorney asks for the certificate -/
  debtorAsks : Bool
  deriving Repr

/-- What the proposer does. -/
structure Filing where
  requested : Nat
  issued : Nat
  filed : Nat
  /-- paid by anyone before the certificate is issued -/
  paid : Nat
  /-- what the certificate shows as still owed -/
  shownOwed : Nat
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o likvidacionom postupku",
    gazette := "Službeni glasnik Republike Srpske 82/19", article }

/-- Common to both readings: the certificate is asked for after the ban is final by someone who can ask, issued in time, not older than 15 days at the filing, and shows what is owed. -/
def filedWith (k : Certificate) (s : Entity) (c : Filing) : Prop :=
  (k = .direct ∨ s.debtorAsks = true) ∧ s.banFinal ≤ c.requested ∧ c.requested ≤ c.issued ∧ c.issued ≤ c.requested + k.days ∧
  c.issued ≤ c.filed ∧ c.filed ≤ c.issued + 15 ∧ c.shownOwed = s.owed - c.paid

/-- L čl. 24 st. 2 tač. 2 with čl. 8 st. 4 and 25 st. 2 (quoted above): the duty of the finding. Every entity of the situation type is one a court has to propose. -/
def encloseDirect : Norm Entity Filing :=
  { source := src "čl. 24 st. 2 tač. 2"
    scope := fun _ => True
    deontic := .duty (filedWith .direct) }

/-- The certificate can be filed on the day it is issued, whatever is owed. -/
theorem meetable (k : Certificate) (s : Entity) (h : k = .direct ∨ s.debtorAsks = true) :
    filedWith k s ⟨s.banFinal, s.banFinal + k.days, s.banFinal + k.days, 0, s.owed⟩ := by
  simp [filedWith, h]

/-- The rejection. -/
theorem not_impossible : ¬ ImpossibleDuty encloseDirect :=
  not_impossibleDuty_of_meetable rfl fun s _ => ⟨_, meetable .direct s (.inl rfl)⟩

/-- Tač. 2, 3 and 4, for an entity that asks for its certificates. -/
def enclose (k : Certificate) : Norm Entity Filing :=
  { source := src "čl. 24 st. 2 tač. 2, 3, 4"
    scope := fun s => s.debtorAsks = true
    deontic := .duty (filedWith k) }

/-- None of the three is made impossible by the debt. -/
theorem none_impossible_by_debt (k : Certificate) : ¬ ImpossibleDuty (enclose k) :=
  not_impossibleDuty_of_meetable rfl fun s h => ⟨_, meetable k s (.inr h.1)⟩

/-! ## The reading not taken, and what stays open -/

/-- The strict reading: only a certificate that shows nothing owed is one 'o izmirenim … obavezama'. `payable` is what the entity or others pay beforehand. -/
def encloseClean (payable : Entity → Nat) : Norm Entity Filing :=
  { encloseDirect with deontic := .duty fun s c => filedWith .direct s c ∧ c.paid ≤ payable s ∧ c.shownOwed = 0 }

/-- The finding's case: 20.000 KM of unpaid profit tax. -/
def witness : Entity := { owed := 20000, banFinal := 0, debtorAsks := false }

/-- On the strict reading the duty cannot be met when nobody pays the tax beforehand. -/
theorem impossible_if_only_when_settled : ImpossibleDuty (encloseClean fun _ => 0) := by
  refine ⟨witness, Norm.applies_of_no_exceptions rfl trivial, fun c hc => ?_⟩
  obtain ⟨⟨_, _, _, _, _, _, h1⟩, h2, h3⟩ := hc
  have h2 : c.paid ≤ 0 := h2
  simp only [witness] at h1
  omega

/-- Even on the strict reading it can be met when the entity pays from its property, or a third person does (RS Zakon o obligacionim odnosima čl. 296 st. 1). -/
theorem strict_met_if_paid : ¬ ImpossibleDuty (encloseClean Entity.owed) :=
  not_impossibleDuty_of_meetable rfl fun s _ =>
    ⟨⟨s.banFinal, s.banFinal, s.banFinal, s.owed, 0⟩, by simp [filedWith], Nat.le_refl _, rfl⟩

/-- Not decided: if only the entity may ask for the certificates of tač. 3 and 4 and it refuses, the court cannot file them, also when nothing is owed. The laws read do not say that the
authorities must refuse a court, so this is no finding. -/
theorem undecided_if_debtor_refuses (k : Certificate) (hk : k ≠ .direct) (s : Entity) (hs : s.debtorAsks = false) (c : Filing) :
    ¬ filedWith k s c := by
  intro h
  rcases h.1 with h | h
  · exact hk h
  · rw [hs] at h
    cases h

end BihLaw.Findings.Bih3711
