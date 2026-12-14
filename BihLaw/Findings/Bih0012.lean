import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0012: Brčko temporary conclusion 'prije donošenja rješenja' vs 'priloži rješenje uz zaključak'

Zakon o upravnom postupku Brčko distrikta BiH, čl. 272 st. 1: the first sentence lets the body
competent to decide on a party's obligation issue a temporary conclusion securing its enforcement
**before** it issues the decision on that obligation; the second sentence obliges it, when issuing
the temporary conclusion, to **attach the decision** to the conclusion. The state (čl. 280 st. 1)
and FBiH (čl. 289 st. 1) laws have, in the second sentence, a duty to give reasons for the
conclusion ('obrazložiti zaključak') instead.
-/

namespace BihLaw.Findings.Bih0012

/-- A case in which a temporary conclusion under čl. 272 st. 1 may be issued. -/
structure Case where
  /-- The party's obligation exists or has at least been made probable ('Ako postoji ili je bar
  učinjena vjerovatnom obaveza stranke'). -/
  obligationProbable : Bool
  /-- There is a danger that the party will frustrate or seriously hinder enforcement of the
  obligation by disposing of property, arrangements with third persons or otherwise. -/
  dangerOfFrustration : Bool
  /-- The body acting is the one competent to issue the decision on the party's obligation
  ('organ nadležan za donošenje rješenja o obavezi stranke'). -/
  competentBody : Bool
  /-- The decision on that obligation ('rješenje o toj obavezi') has already been issued. -/
  decisionIssued : Bool
  deriving Repr

/-- The conduct: whether the body issues a temporary conclusion, and whether it attaches the
decision on the obligation to it. -/
structure Conduct where
  issuesConclusion : Bool
  attachesDecision : Bool
  deriving Repr

def source : Source :=
  { jurisdiction := .brcko, rank := .law,
    act := "Zakon o upravnom postupku Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 3/00, 5/00, 9/02, 8/04, 25/05, 8/07, 10/07, 19/07, 2/08, 36/09, 48/11 (prečišćeni tekst), 21/18, 23/19",
    article := "čl. 272 st. 1" }

/-- čl. 272 st. 1, first sentence: "Ako postoji ili je bar učinjena vjerovatnom obaveza stranke,
a postoji opasnost da će obavezana stranka raspolaganjem imovine, dogovorom s trećim licima ili na
drugi način, osujetiti ili znatno otežati izvršenje te obaveze, organ nadležan za donošenje
rješenja o obavezi stranke može, prije donošenja rješenja o toj obavezi, donijeti privremeni
zaključak radi osiguranja izvršenja obaveze."

Conditions encoded: the obligation exists or is probable, the danger of frustration, the body is
the one competent for the decision on the obligation, and that decision has not yet been issued
('prije donošenja rješenja o toj obavezi'). Allowed: issuing the temporary conclusion. (St. 2 lets
the body make it conditional on security; that does not change what is allowed.) -/
def conclusionBeforeDecision : Permission Case Conduct :=
  { source := { source with article := "čl. 272 st. 1 rečenica 1" }
    applies := fun s => s.obligationProbable = true ∧ s.dangerOfFrustration = true ∧
      s.competentBody = true ∧ s.decisionIssued = false
    allows := fun _ c => c.issuesConclusion = true }

/-- čl. 272 st. 1, second sentence: "Pri donošenju privremenog zaključka nadležni organ je dužan da
vodi računa o odredbi člana 237 ovog zakona i priloži rješenje uz zaključak."

Conditions encoded: every temporary conclusion under st. 1 (the obligation probable, the danger,
the competent body, and, since a conclusion under st. 1 is issued only 'prije donošenja rješenja o
toj obavezi', the decision not yet issued); the sentence has no condition of its own. (MH-267: the
last condition was added after the cross-check. Without it the duty's conditions were strictly
broader than the permission's, which made the permission look like the special rule.) Compliant: if a temporary conclusion
is issued, the decision is attached to it; a decision can be attached only if it has been issued.
The reference to čl. 237 (admissibility of a proposal to reopen proceedings) is not encoded: it
fits nothing here (the state and FBiH laws refer to their rule on the least onerous means) and
adds a duty, so leaving it out can only remove conflicts, not invent them. -/
def attachDecision : Duty Case Conduct :=
  { source := { source with article := "čl. 272 st. 1 rečenica 2" }
    applies := fun s => s.obligationProbable = true ∧ s.dangerOfFrustration = true ∧
      s.competentBody = true ∧ s.decisionIssued = false
    compliant := fun s c => c.issuesConclusion = true →
      c.attachesDecision = true ∧ s.decisionIssued = true }

/-- Witness: a party's obligation has been made probable and there is a danger that the party will
sell off property to frustrate enforcement; the body competent to decide on the obligation has not
yet decided and issues a temporary conclusion to secure it. The first sentence allows exactly this;
the second requires the decision on the obligation to be attached, and no such decision exists. -/
theorem conflict : PermissionConflict conclusionBeforeDecision attachDecision :=
  ⟨⟨true, true, true, false⟩, ⟨true, false⟩, ⟨rfl, rfl, rfl, rfl⟩, ⟨rfl, rfl, rfl, rfl⟩, rfl,
    by simp [attachDecision]⟩

/-- Every use of the first sentence breaches the second: wherever the permission applies, every
conduct it allows (attaching something or not) leaves the duty unmet, because the decision to be
attached has not been issued. -/
theorem conflict_everywhere (s : Case) (hs : conclusionBeforeDecision.applies s) (c : Conduct)
    (hc : conclusionBeforeDecision.allows s c) : ¬ attachDecision.compliant s c := by
  intro h
  have hno : s.decisionIssued = false := hs.2.2.2
  have hyes : s.decisionIssued = true := (h hc).2
  rw [hno] at hyes
  exact Bool.false_ne_true hyes

/-! ## As a genuine conflict (MH-267)

The permission and the duty as `Norm`s, unchanged (`.toNorm`), added after the cross-check
(`BihLaw.Findings.Bih0012CrossCheck`, which encodes the danger as an `OpenTerm`; here it is the field
`dangerOfFrustration`). Both sentences are in one paragraph, with the same conditions and no clause on
priority, so no rule settles the collision. -/

theorem genuine : GenuineConflict conclusionBeforeDecision.toNorm attachDecision.toNorm := by
  obtain ⟨s, hc⟩ := (permissionConflict_iff _ _).1 conflict
  exact ⟨s, hc, unsettled_within_act rfl rfl (fun _ => Iff.rfl)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih0012
