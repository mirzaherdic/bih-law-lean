import BihLaw.Defeasible

/-!
# BIH-3431, second formalization (MH-2518)

Zakon o unutrašnjim poslovima Zeničko-dobojskog kantona, čl. 26 tač. g, čl. 32 st. 1 tač. a, čl. 33 tač. f,
čl. 56 st. 1 tač. g, čl. 59 st. 1 tač. a, against čl. 19 of the FBiH Zakon o krivičnom postupku. The
cantonal act keeps a person out of, or removes them from, the independent board (čl. 26, 32), the police
commissioner (čl. 33) and the public complaints office (čl. 54: 'nezavisno tijelo Skupštine Kantona'; čl.
56, 59) while criminal proceedings run against them. Čl. 19 lets a consequence of the bringing of
proceedings begin, for an offence carrying up to five years' imprisonment or a fine as the main penalty,
only on the day of a convicting judgment.

Reading: čl. 19 speaks of 'ograničenje određenih prava'. Holding a seat on such a body is read as such a
right: the FBiH Constitution, čl. II.A.2 st. 2 tač. b, gives all citizens political rights, among them 'da
učestvuju u javnim poslovima' and 'da imaju jednak pristup javnim službama'. The cantonal condition attaches
to proceedings that run ('ne vodi'), and proceedings run only once brought (čl. 17), so what it prescribes
is a consequence of bringing them.
-/

namespace BihLaw.Findings.Bih3431CrossCheck

/-- Where the person stands towards the cantonal bodies. -/
inductive Position where
  /-- Proposed for the independent board, not yet a member. -/
  | boardCandidate
  /-- A member of the independent board, against whom proceedings began after the appointment. -/
  | boardMember
  /-- A candidate for police commissioner. -/
  | commissionerCandidate
  /-- A candidate for member or chair of the complaints office. -/
  | officeCandidate
  /-- A member or the chair of the complaints office, against whom proceedings began after the appointment. -/
  | officeMember
  /-- Any other person; `restricted`: some regulation ties a restriction of a right to the proceedings. -/
  | other (restricted : Bool)
  deriving DecidableEq

/-- The law the criminal proceedings are conducted under. -/
inductive ProcedureLaw where
  | fbih
  | otherInBih
  | foreign
  deriving DecidableEq

/-- The main penalty prescribed for the offence charged. -/
inductive MainPenalty where
  | prisonUpTo (years : Nat)
  | fine

/-- 'krivičnim djelima s propisanom kaznom zatvora do pet godina ili novčanom kaznom kao glavnom kaznom'. -/
def MainPenalty.Lighter : MainPenalty → Prop
  | .prisonUpTo y => y ≤ 5
  | .fine => True

/-- One person and the only criminal proceedings against them. -/
structure Case where
  position : Position
  /-- 'vodi se krivični postupak' -/
  proceedingsRun : Bool
  procedureLaw : ProcedureLaw
  penalty : MainPenalty
  /-- the indictment is confirmed (čl. 243) -/
  indictmentConfirmed : Bool
  /-- 'donesena osuđujuća presuda', final or not -/
  convictingJudgment : Bool
  /-- the criminal procedure law itself sets another moment for this consequence -/
  otherwiseInThisLaw : Bool

/-- What the deciding body does with the pending proceedings. A refusal or dismissal on another ground is
neither required by the cantonal provision nor touched by čl. 19, so the conduct is only this. -/
inductive Treatment where
  /-- the proceedings keep the person out of the body, or are the ground for the dismissal -/
  | excludes
  /-- the proceedings have no effect on the person's eligibility or seat -/
  | disregards
  deriving DecidableEq

/-- A regulation prescribes that the proceedings restrict a right of the person. -/
def Case.consequencePrescribed (s : Case) : Prop :=
  s.position ≠ .other false

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law,
    act := "Zakon o unutrašnjim poslovima Zeničko-dobojskog kantona",
    gazette := "Službene novine Zeničko-dobojskog kantona 13/18, 6/19, 22/19, 21/20, 10/21, 8/23", article }

/-- Čl. 26: 'Član Nezavisnog odbora mora ispunjavati sljedeće uslove: … g) da se protiv njega ne vodi krivični
postupak'. While the condition is not met, the proceedings exclude the person. -/
def boardEligibility : Norm Case Treatment where
  source := cantonal "čl. 26 tač. g"
  scope s := s.position = .boardCandidate ∧ s.proceedingsRun = true
  deontic := .duty fun _ c => c = .excludes

/-- Čl. 32 st. 1: 'Skupština Kantona razrješava dužnosti člana Nezavisnog odbora u sljedećim slučajevima i to:
a) ako prestane ispunjavati bilo koji od uslova na osnovu kojih je imenovan'; the condition is čl. 26 tač.
g. While the condition is not met, the proceedings exclude the person. -/
def boardDismissal : Norm Case Treatment where
  source := cantonal "čl. 32 st. 1 tač. a"
  scope s := s.position = .boardMember ∧ s.proceedingsRun = true
  deontic := .duty fun _ c => c = .excludes

/-- Čl. 33: 'Kandidat za policijskog komesara mora ispunjavati sljedeće uslove: … f) da se protiv njega ne vodi
krivični postupak u skladu sa zakonima o krivičnom postupku u Bosni i Hercegovini'. The last words say which
proceedings count (those under a criminal procedure law in BiH); they do not make the bar give way to čl.
19, so no `yields` is set. While the condition is not met, the proceedings exclude the person. -/
def commissionerEligibility : Norm Case Treatment where
  source := cantonal "čl. 33 tač. f"
  scope s := s.position = .commissionerCandidate ∧ s.proceedingsRun = true ∧ s.procedureLaw ≠ .foreign
  deontic := .duty fun _ c => c = .excludes

/-- Čl. 56 st. 1: 'Član Ureda mora ispunjavati sljedeće uslove: … g) da se protiv njega ne vodi krivični
postupak'; st. 2 asks the same of the chair ('pored uslova iz stava (1)'). While the condition is not met,
the proceedings exclude the person. -/
def officeEligibility : Norm Case Treatment where
  source := cantonal "čl. 56 st. 1 tač. g"
  scope s := s.position = .officeCandidate ∧ s.proceedingsRun = true
  deontic := .duty fun _ c => c = .excludes

/-- Čl. 59 st. 1: 'Skupština Kantona razrješava dužnosti predsjedavajućeg ili člana Ureda u sljedećim
slučajevima i to: a) ako prestane ispunjavati bilo koji od uslova na osnovu kojih je imenovan'; the
condition is čl. 56 st. 1 tač. g. While the condition is not met, the proceedings exclude the person. -/
def officeDismissal : Norm Case Treatment where
  source := cantonal "čl. 59 st. 1 tač. a"
  scope s := s.position = .officeMember ∧ s.proceedingsRun = true
  deontic := .duty fun _ c => c = .excludes

def zkp : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20",
    article := "čl. 19" }

/-- Čl. 19: 'Kad je propisano da pokretanje krivičnog postupka ima za posljedicu ograničenje određenih prava,
ove posljedice, ako ovim zakonom nije drugačije određeno, nastupaju potvrđivanjem optužnice. Ako se radi o
krivičnim djelima s propisanom kaznom zatvora do pet godina ili novčanom kaznom kao glavnom kaznom, ove
posljedice nastupaju od dana kad je donesena osuđujuća presuda, bez obzira na to je li postala pravomoćna.'
Before that day the proceedings may not restrict the right. The reservation is for the criminal procedure
law itself ('ovim zakonom'), so it is an exception and not a `yields` clause towards cantonal law. -/
def onlyAfterJudgment : Norm Case Treatment where
  source := zkp
  scope s := s.consequencePrescribed ∧ s.proceedingsRun = true ∧ s.procedureLaw = .fbih ∧
    s.penalty.Lighter ∧ s.convictingJudgment = false
  exceptions := [{ source := zkp, holds := fun s => s.otherwiseInThisLaw = true }]
  deontic := .duty fun _ c => c ≠ .excludes

/-- A person in position `p`; proceedings under the FBiH law run on a confirmed indictment for an offence
carrying up to three years' imprisonment; there is no judgment yet. -/
def witness (p : Position) : Case :=
  { position := p, proceedingsRun := true, procedureLaw := .fbih, penalty := .prisonUpTo 3,
    indictmentConfirmed := true, convictingJudgment := false, otherwiseInThisLaw := false }

theorem zkp_applies (p : Position) (h : p ≠ .other false) : onlyAfterJudgment.applies (witness p) := by
  refine ⟨⟨h, rfl, rfl, (by decide : 3 ≤ 5), rfl⟩, ?_⟩
  intro e he
  cases he with
  | head => intro h; cases h
  | tail _ h => cases h

/-- Witness: proposed for the independent board, not yet a member, charged on a confirmed indictment with an
offence carrying up to three years, no judgment yet. Čl. 26 tač. g makes the proceedings exclude them; čl.
19 lets no such consequence begin before a convicting judgment. The norms belong to different legal orders
and neither yields, so no rule settles them. -/
theorem conflict : GenuineConflict boardEligibility onlyAfterJudgment :=
  ⟨witness .boardCandidate,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, zkp_applies _ (by decide), fun _ h => h.2 h.1⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Witness: a member of the independent board, against whom proceedings began after the appointment, charged on
a confirmed indictment with an offence carrying up to three years, no judgment yet. Čl. 32 st. 1 tač. a
makes the proceedings exclude them; čl. 19 lets no such consequence begin before a convicting judgment. The
norms belong to different legal orders and neither yields, so no rule settles them. -/
theorem conflict_boardDismissal : GenuineConflict boardDismissal onlyAfterJudgment :=
  ⟨witness .boardMember,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, zkp_applies _ (by decide), fun _ h => h.2 h.1⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Witness: a candidate for police commissioner, charged on a confirmed indictment with an offence carrying up
to three years, no judgment yet. Čl. 33 tač. f makes the proceedings exclude them; čl. 19 lets no such
consequence begin before a convicting judgment. The norms belong to different legal orders and neither
yields, so no rule settles them. -/
theorem conflict_commissionerEligibility : GenuineConflict commissionerEligibility onlyAfterJudgment :=
  ⟨witness .commissionerCandidate,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩, zkp_applies _ (by decide), fun _ h => h.2 h.1⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Witness: a candidate for member or chair of the complaints office, charged on a confirmed indictment with an
offence carrying up to three years, no judgment yet. Čl. 56 st. 1 tač. g makes the proceedings exclude them;
čl. 19 lets no such consequence begin before a convicting judgment. The norms belong to different legal
orders and neither yields, so no rule settles them. -/
theorem conflict_officeEligibility : GenuineConflict officeEligibility onlyAfterJudgment :=
  ⟨witness .officeCandidate,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, zkp_applies _ (by decide), fun _ h => h.2 h.1⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Witness: a member or the chair of the complaints office, against whom proceedings began after the
appointment, charged on a confirmed indictment with an offence carrying up to three years, no judgment yet.
Čl. 59 st. 1 tač. a makes the proceedings exclude them; čl. 19 lets no such consequence begin before a
convicting judgment. The norms belong to different legal orders and neither yields, so no rule settles them. -/
theorem conflict_officeDismissal : GenuineConflict officeDismissal onlyAfterJudgment :=
  ⟨witness .officeMember,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, zkp_applies _ (by decide), fun _ h => h.2 h.1⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: once a convicting judgment is given, čl. 19 no longer stands in the way. -/
theorem no_collision_after_judgment (a : Norm Case Treatment) (s : Case) (h : s.convictingJudgment = true) :
    ¬ Collide a onlyAfterJudgment s := by
  intro hc
  have h' : s.convictingJudgment = false := hc.2.1.1.2.2.2.2
  rw [h] at h'
  cases h'

/-! ## Added in the comparison with the first module (not part of the blind text) -/

/-- The day from which čl. 19 lets a consequence of the proceedings begin. -/
def begun (s : Case) : Prop :=
  (s.penalty.Lighter ∧ s.convictingJudgment = true) ∨ (¬ s.penalty.Lighter ∧ s.indictmentConfirmed = true)

/-- The other reading of a cantonal provision that names no day: the canton prescribes the consequence and čl. 19
says from which day it begins. -/
def fromDayOfZkp (a : Norm Case Treatment) : Norm Case Treatment :=
  { a with scope := fun s => a.scope s ∧ begun s }

/-- On that reading nothing collides, for any of the provisions above. The words of the act do not exclude it, so
the finding stays a candidate. -/
theorem no_conflict_if_zkp_sets_the_day (a : Norm Case Treatment) :
    ¬ GenuineConflict (fromDayOfZkp a) onlyAfterJudgment := by
  intro ⟨s, hc, _⟩
  have hj : s.convictingJudgment = false := hc.2.1.1.2.2.2.2
  have hl : s.penalty.Lighter := hc.2.1.1.2.2.2.1
  cases hc.1.1.2 with
  | inl h => exact Bool.false_ne_true (hj.symm.trans h.2)
  | inr h => exact h.1 hl

end BihLaw.Findings.Bih3431CrossCheck
