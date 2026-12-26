import BihLaw.Defeasible

/-!
# BIH-2317, cross-check (MH-2152)

Second formalization, written without reading `BihLaw.Findings.Bih2317` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2152 and the text in `corpus/`.

**The law** (Zakon o državljanstvu BiH). Čl. 9 st. 1: a foreigner "može steći državljanstvo naturalizacijom ako ispunjava
slijedeće uslove: … l) da ima važeću garanciju o sticanju državljanstva BiH." Čl. 12 st. 1: a stateless person and a refugee
may acquire it "bez ispunjavanja uslova iz člana 9. stav (1) tač. b), c), f), i) i j)", with five years of residence. Čl. 13
st. 1: returned emigrants and two generations of descendants, "bez ispunjavanja uslova iz člana 9. stav (1), tač. b) i f)".
Each list names the loss of the earlier citizenship (tač. f) and leaves out the guarantee (tač. l).

**The rulebook** (7/14). Čl. 5 st. 1: "Stranac iz zemlje sa kojom BiH ima zaključen Ugovor o dvojnom državljanstvu i stranac
koji je podnio zahtjev za sticanje državljanstva BiH u smislu odredaba čl. 11a., 12. stav 1. i 13. Zakona, ne pribavlja
garanciju, a što se za lica iz čl. 11a. i 12. stav 1. konstatira u obrazloženju rješenja o sticanju državljanstva BiH." It uses
the numbers before the consolidated text: čl. 11a, 12 and 13 are now čl. 12, 13 and 15.

**Other rules looked at.** Čl. 49 of the law has the ministry specify 'izdavanje garancije' and the proofs of the conditions;
it gives no power to free anyone from a condition. Čl. 16 lets a person keep a citizenship where the law prescribes its loss,
and says nothing of the guarantee. The guarantee serves the release from a foreign citizenship (rulebook čl. 3 st. 1, čl. 4
st. 1), so one can argue that tač. l has no purpose where tač. f is waived; but the law lists the waived points one by one, and
no word of it ties tač. l to tač. f. That argument would change the law's text, not read it.
-/

namespace BihLaw.Findings.Bih2317CrossCheck

open BihLaw

/-- The article of the law (consolidated numbers) under which citizenship is sought. -/
inductive Ground where
  /-- čl. 9, ordinary naturalization -/
  | ordinary
  /-- čl. 10, the spouse of a citizen: its own list of conditions, no guarantee among them -/
  | spouse
  /-- čl. 11, the minor child of a person who acquired citizenship: its own condition -/
  | child
  /-- čl. 12 st. 1, 'lice bez državljanstva' -/
  | stateless
  /-- čl. 12 st. 1, 'lice koje ima status izbjeglice' -/
  | refugee
  /-- čl. 12 st. 2, the minor child of such a person -/
  | childOfStatelessOrRefugee
  /-- čl. 13 st. 1, a returned emigrant, or a descendant of the first or second generation who returned -/
  | emigrant
  /-- čl. 13 st. 2, the spouse of such a person -/
  | spouseOfEmigrant
  /-- čl. 14, acquiring citizenship again -/
  | again
  /-- čl. 15, special benefit for BiH -/
  | specialBenefit
  deriving DecidableEq, Repr

/-- An applicant. The other conditions of the law (age, no expulsion, no conviction, no threat to security, the signed
statement, …) are the same whichever norm is applied, and neither norm below speaks of them: the type covers the applicants
who meet those their article asks for. -/
structure Applicant where
  ground : Ground
  /-- years of uninterrupted residence in that status before the application (čl. 12 st. 1) -/
  yearsInStatus : Nat
  /-- BiH has a treaty on dual citizenship with the applicant's country -/
  dualTreaty : Bool
  deriving DecidableEq, Repr

/-- How the procedure ends. -/
inductive Outcome where
  /-- citizenship is acquired; `guarantee`: the applicant holds a valid guarantee -/
  | acquired (guarantee : Bool)
  | notAcquired
  deriving DecidableEq, Repr

/-- The article's own condition of residence, where the claim's groups have one: five years for čl. 12 st. 1. -/
def residenceMet (a : Applicant) : Prop :=
  (a.ground = .stateless ∨ a.ground = .refugee) → 5 ≤ a.yearsInStatus

/-- Rulebook čl. 5 st. 1: applicants under čl. 11a, 12 st. 1 and 13 (now čl. 12, 13 st. 1 and 15), and those from a country
with a treaty on dual citizenship. They do not obtain a guarantee; the decision granting citizenship notes it. -/
def noGuarantee : Norm Applicant Outcome where
  source :=
    { jurisdiction := .state, rank := .bylaw
      act := "Pravilnik o izdavanju garancije u postupku sticanja državljanstva Bosne i Hercegovine"
      gazette := "Službeni glasnik BiH 7/14"
      article := "čl. 5 st. 1" }
  enacted := 20140129
  scope a := residenceMet a ∧
    (a.dualTreaty = true ∨ a.ground = .stateless ∨ a.ground = .refugee ∨ a.ground = .childOfStatelessOrRefugee ∨
      a.ground = .emigrant ∨ a.ground = .specialBenefit)
  deontic := .permission fun _ c => c = .acquired false

/-- Čl. 9 st. 1 tač. l with čl. 12 to 15: the condition holds for ordinary naturalization and for every ground that waives
listed points of čl. 9 without naming tač. l. Čl. 10 and 11 have conditions of their own, so they are left out. (Corrected after
the comparison: the blind version also left out čl. 13 st. 2, which waives only tač. b and so keeps tač. l.)
Whoever acquires citizenship on such a ground must hold a valid guarantee. -/
def guaranteeRequired : Norm Applicant Outcome where
  source :=
    { jurisdiction := .state, rank := .law
      act := "Zakon o državljanstvu Bosne i Hercegovine"
      gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)"
      article := "čl. 9 st. 1 tač. l; čl. 12 st. 1; čl. 13 st. 1" }
  scope a := residenceMet a ∧ a.ground ≠ .spouse ∧ a.ground ≠ .child
  deontic := .duty fun _ c => c ≠ .acquired false

theorem unsettled : ¬ Settled noGuarantee guaranteeRequired ∧ ¬ Settled guaranteeRequired noGuarantee :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- Each group of the claim collides: whoever applies as a stateless person or a refugee with five years of residence, or as a
returned emigrant, is let through without a guarantee by the rulebook and not by the law. -/
theorem conflict_at {a : Applicant} (hr : residenceMet a)
    (hg : a.ground = .stateless ∨ a.ground = .refugee ∨ a.ground = .emigrant) :
    GenuineConflictAt noGuarantee guaranteeRequired a := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl ⟨hr, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨hr, ?_⟩,
    .acquired false, rfl, fun h => h rfl⟩, unsettled⟩
  · rcases hg with h | h | h <;> simp [h]
  · rcases hg with h | h | h <;> simp [h]

/-- A refugee who has lived in BiH in that status for six years, from a country without a treaty on dual citizenship, asks for
citizenship. Čl. 5 st. 1 of the rulebook names them (čl. 11a, now čl. 12): no guarantee. Čl. 12 st. 1 of the law frees them of
five points of čl. 9 and not of tač. l: without a valid guarantee they may not acquire it. The rulebook ranks below the law. -/
theorem conflict : GenuineConflict noGuarantee guaranteeRequired :=
  ⟨⟨.refugee, 6, false⟩, conflict_at (fun _ => by decide) (Or.inr (Or.inl rfl))⟩

/-- The same for a stateless person and for a returned emigrant. -/
theorem conflict_stateless : GenuineConflictAt noGuarantee guaranteeRequired ⟨.stateless, 5, false⟩ :=
  conflict_at (fun _ => by decide) (Or.inl rfl)

theorem conflict_emigrant : GenuineConflictAt noGuarantee guaranteeRequired ⟨.emigrant, 0, false⟩ :=
  conflict_at (fun h => by rcases h with h | h <;> cases h) (Or.inr (Or.inr rfl))

/-- The law's norm prevails (*lex superior*): the rulebook cannot free anyone from the condition. -/
theorem law_prevails : PrevailsBy .superior guaranteeRequired noGuarantee :=
  ⟨Or.inl ⟨rfl, by decide⟩, fun h => h⟩

/-- Control: if tač. l were read as falling away wherever tač. f does (čl. 12, 13 st. 1 and 15), nothing would collide for the
claim's groups. The law has no such words. -/
theorem no_collision_if_waived_with_f {a : Applicant}
    (hg : a.ground = .stateless ∨ a.ground = .refugee ∨ a.ground = .emigrant) :
    ¬ Collide noGuarantee
      { guaranteeRequired with
        scope := fun a => guaranteeRequired.scope a ∧ (a.ground = .ordinary ∨ a.ground = .again) } a := by
  intro ⟨_, hb, _⟩
  have h := hb.1.2
  rcases hg with g | g | g <;> simp [g] at h

end BihLaw.Findings.Bih2317CrossCheck
