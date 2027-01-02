import BihLaw.Defeasible

/-!
# BIH-2563, cross-check (MH-3086)

Second formalization, written from the claim and the articles in `corpus/` without the first module.

FBiH: until when may the payer of contributions deregister a person whose pension or social benefit has ended?

**Who applies.** The pension institute (law on the unified system čl. 13 st. 5 tač. 1) and the bodies that pay for
recipients of benefits are 'obveznici uplate doprinosa' (law čl. 3 tač. 7; health insurance law čl. 86: the institute
'za korisnike penzija', the social protection body 'za lica koja primaju stalnu novčanu pomoć'). Deregistration is an
application of čl. 12 (tač. 3 'odjava osiguranja').

**When the change arises.** Pension insurance law čl. 119 st. 2: the rights end 'od dana prestanka postojanja uslova za
ostvarivanje prava'. Health insurance law čl. 54 st. 6: 'Prestankom okolnosti na osnovu kojih je stečeno svojstvo
osiguranog lica, gubi se to svojstvo.' The rulebook's general rule also counts 'od dana prestanka osnova za osiguranje
osiguranika' (čl. 19 st. 1, which names čl. 11, 13 and 13a). So the change is the end of the ground, not the decision.

Days are whole numbers: day 1 is 1 June. The day of the event is not counted (administrative procedure law čl. 98
st. 2).
-/

namespace BihLaw.Findings.Bih2563CrossCheck

/-- Who pays for the person, and so which paragraph of the rulebook applies. -/
inductive Payer where
  /-- the pension institute, for a pensioner: čl. 22 st. 3 -/
  | pensionInstitute
  /-- the cantonal social protection body or the centre for social work, for a recipient of a benefit: čl. 24 st. 1 -/
  | socialBody
  /-- the cantonal education body, for a pupil or student: čl. 24 st. 2 -/
  | educationBody
  /-- the centre for social work or the municipal service, for a parent carer: čl. 24 st. 3 -/
  | carersCentre
  /-- an employer, for an employee: law čl. 14 st. 1 -/
  | employer
  deriving DecidableEq

structure Case where
  payer : Payer
  /-- the day on which the ground for the insurance ended -/
  changeDay : Nat
  /-- the decision on the end of the right: issued, dispatched, final -/
  issued : Nat
  dispatched : Nat
  final : Nat

/-- The day on which the deregistration is filed. -/
abbrev FiledOn := Nat

def rulebook (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Pravilnik o podnošenju prijava za upis i promjene upisa u Jedinstveni sistem registracije, kontrole i naplate doprinosa"
    gazette := "Službene novine Federacije BiH 73/09, 38/10, 77/10, 9/11, 1/13, 83/14, 1/15, 48/16, 25/17, 53/19, 93/19, 105/21, 20/22, 77/23, 86/26"
    article }

def law (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o Jedinstvenom sistemu registracije, kontrole i naplate doprinosa"
    gazette := "Službene novine Federacije BiH 42/09, 109/12, 86/15, 30/16, 96/21"
    article }

/-- The day from which the rulebook counts: 'od dana otpreme rješenja o prestanku prava na mirovinu, odnosno prestanku
prava na isplatu penzije' (čl. 22 st. 3); 'od dana donošenja rješenja' (čl. 24 st. 1 and 2); 'od dana pravosnažnosti
rješenja' (čl. 24 st. 3). -/
def countedFrom (s : Case) : Nat :=
  match s.payer with
  | .pensionInstitute => s.dispatched
  | .socialBody => s.issued
  | .educationBody => s.issued
  | .carersCentre => s.final
  | .employer => 0

/-- Čl. 22 st. 3, 24: the deregistration 'dostavlja se … u roku od sedam dana' from that day. A time limit allows its
addressee every day up to its end. -/
def fromDecision : Norm Case FiledOn :=
  { source := rulebook "čl. 22 st. 3, čl. 24 st. 1, 2, 3"
    scope := fun s => s.payer ≠ .employer
    deontic := .permission fun s c => s.changeDay ≤ c ∧ c ≤ countedFrom s + 7 }

/-- Čl. 14 st. 2: 'Obveznik uplate doprinosa Poreznoj upravi podnosi prijavu iz čl. 12. i 13. ovog zakona, osim prijava
za upis iz stava 1. ovog člana u roku sedam dana od dana nastanka promjene.' St. 1 is about employees. -/
def fromChange : Norm Case FiledOn :=
  { source := law "čl. 14 st. 2"
    scope := fun s => s.payer ≠ .employer
    deontic := .duty fun s c => c ≤ s.changeDay + 7 }

/-- Every case in which the rulebook counts from a later day than that of the change, whoever pays. -/
theorem genuineAt_of_later_decision (s : Case) (hp : s.payer ≠ .employer) (h : s.changeDay < countedFrom s) :
    GenuineConflictAt fromDecision fromChange s := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl hp, Norm.applies_of_no_exceptions rfl hp,
    countedFrom s + 7, ⟨by omega, Nat.le_refl _⟩, ?_⟩, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩
  intro hc
  have hc' : countedFrom s + 7 ≤ s.changeDay + 7 := hc
  omega

/-- The conditions of a pension ended on 1 June; the decision is issued and dispatched on 20 June. -/
def witness : Case := ⟨.pensionInstitute, 1, 20, 20, 35⟩

/-- **The conflict.** The conditions of a survivor's pension cease on 1 June and the decision on the end of the right is
dispatched on 20 June. Under the rulebook the institute may deregister the person until 27 June; under the law the time
ended on 8 June. A bylaw against its law, with no clause that orders them. -/
theorem conflict : GenuineConflict fromDecision fromChange :=
  ⟨witness, genuineAt_of_later_decision witness (by decide) (by decide)⟩

/-- The same for a recipient of a benefit, a student and a parent carer (čl. 24 st. 1 to 3). -/
theorem conflict_benefits :
    GenuineConflictAt fromDecision fromChange ⟨.socialBody, 1, 20, 20, 35⟩ ∧
    GenuineConflictAt fromDecision fromChange ⟨.educationBody, 1, 20, 20, 35⟩ ∧
    GenuineConflictAt fromDecision fromChange ⟨.carersCentre, 1, 20, 20, 35⟩ :=
  ⟨genuineAt_of_later_decision _ (by decide) (by decide), genuineAt_of_later_decision _ (by decide) (by decide),
    genuineAt_of_later_decision _ (by decide) (by decide)⟩

/-! ## Controls: the other readings -/

/-- The rulebook's time limit read only as a duty not to be later still. -/
def fromDecisionAsCeiling : Norm Case FiledOn :=
  { fromDecision with deontic := .duty fun s c => c ≤ countedFrom s + 7 }

/-- Two ceilings never clash: the earlier day keeps both. The collision is between what the rulebook lets its addressee do
and what the law forbids. -/
theorem no_conflict_as_two_ceilings : ¬ GenuineConflict fromDecisionAsCeiling fromChange := by
  intro ⟨s, hg⟩
  exact hg.1.2.2 0 ⟨Nat.zero_le _, Nat.zero_le _⟩

/-- 'Dan nastanka promjene' read as the day from which the rulebook counts. -/
def changeIsDecision : Norm Case FiledOn :=
  { fromChange with deontic := .duty fun s c => c ≤ countedFrom s + 7 }

/-- Then nothing collides. Against it: pension insurance law čl. 119 st. 2, health insurance law čl. 54 st. 6. -/
theorem no_conflict_if_decision_is_the_change : ¬ GenuineConflict fromDecision changeIsDecision := by
  intro ⟨s, hg⟩
  obtain ⟨c, hc, hn⟩ := hg.1.2.2
  exact hn hc.2

/-- The law read as giving way to the minister's rulebook, from čl. 16 ('način i rokove dostavljanja ličnih podataka …
uredit će se posebnim propisom'). -/
def yieldingLaw : Norm Case FiledOn :=
  { fromChange with yields := fun src => src.rank = .bylaw }

/-- Then the pair is settled for the rulebook. Against it: čl. 16 speaks of the delivery of personal data, and čl. 14
itself fixes the time for the applications, with no words that the minister may set another; čl. 30 st. 1 tač. 3 fines who
applies 'po isteku propisanog roka (član 14.)'. -/
theorem no_conflict_if_law_yields : ¬ GenuineConflict fromDecision yieldingLaw := by
  intro ⟨s, _, h, _⟩
  refine h ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd (show Rank.law = Rank.bylaw from hp.2.1) (by decide)
  | posterior => exact absurd (show Rank.law = Rank.bylaw from hp.2.1) (by decide)
  | superior => exact hp.2 rfl
  | express =>
    rcases hp with hp | hp
    · exact hp
    · exact hp.1

end BihLaw.Findings.Bih2563CrossCheck
