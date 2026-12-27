import BihLaw.Defeasible

/-!
# BIH-3955, cross-check (MH-2643): no remedy against the refusal of another object of enforcement

Written from the articles, before the first module was opened.

* RS Закон о извршном поступку čl. 71 st. 1: 'Извршеник може у року од три дана од дана достављања рјешења о извршењу предложити да се извршење одреди на другом
  предмету извршења.' St. 3 to 6: the court decides by a ruling, on conditions the paragraphs name. St. 9: 'Против рјешења којим се одбија приједлог извршеника
  за промјену предмета извршења правни лијек није дозвољен.'
* Ustav Republike Srpske čl. 16 st. 2: 'Svakome je zajamčeno pravo na žalbu ili drugo pravno sredstvo protiv odluke kojom se rješava o njegovom pravu ili na zakonom
  zasnovanom interesu.' Čl. 113 st. 1: 'Protiv pojedinačnih akata sudova … donesenih u prvom stepenu, može se izjaviti žalba nadležnom organu.' St. 2: 'Zakonom se,
  izuzetno, može isključiti žalba, ako je na drugi način obezbijeđena zaštita prava i zakonitosti.'

**An interest based on the law.** St. 1 lets the debtor propose, and st. 4 to 7 say when the proposal may, must not or can only on terms be accepted. Whether the
debtor's home or a claim is sold is no mere conduct of the case. An inference; the other reading is `no_collision_if_procedural`.

**Is the protection secured in another way (čl. 113 st. 2)?** The remedies one by one (`Remedy`):

* the objection to the enforcement order (čl. 12, 46, 47) is against another ruling. It runs eight days from its service, while the ruling on the proposal comes
  after the creditor's three days and up to eight more (čl. 71 st. 2, 3), so mostly later;
* the appeal against the award (čl. 93 st. 3) or the settlement (čl. 109 st. 5): the civil procedure law (čl. 233 st. 2, with čl. 21 st. 1) opens an earlier ruling there
  only where a *separate* appeal is excluded. St. 9 excludes every remedy, and by then the property is sold;
* irregularities (čl. 45) are acts of the bailiff; extraordinary remedies are excluded (čl. 14 st. 1);
* the appeal to the Constitutional Court of BiH (Ustav BiH čl. VI st. 3 tač. b) covers issues of that Constitution, not whether čl. 71 was applied rightly
  ('i zakonitosti').
-/

namespace BihLaw.Findings.Bih3955CrossCheck

inductive Remedy where
  | objectionToOrder | appealAgainstAward | appealAgainstSettlement | irregularities | extraordinary | constitutionalCourt
  deriving DecidableEq

/-- What a remedy lets a court examine in the refusal of čl. 71. -/
structure Reach where
  rights : Bool
  legality : Bool

/-- The reach of each remedy, as read above. -/
def reach : Remedy → Reach
  | .constitutionalCourt => ⟨true, false⟩
  | _ => ⟨false, false⟩

/-- 'na drugi način obezbijeđena zaštita prava i zakonitosti': some remedy covers both. -/
def Secured (f : Remedy → Reach) : Prop := ∃ r, (f r).rights = true ∧ (f r).legality = true

theorem not_secured : ¬ Secured reach := by
  intro ⟨r, h1, h2⟩
  cases r <;> simp [reach] at h1 h2

inductive Ruling where
  /-- The proposal for another object is refused (čl. 71 st. 9). -/
  | proposalRefused
  /-- It is accepted (čl. 71 st. 8). -/
  | proposalAccepted
  /-- Another ruling. -/
  | otherRuling
  deriving DecidableEq

/-- A ruling of a court in an enforcement on real property, and the person it concerns. -/
structure Case where
  ruling : Ruling
  firstInstance : Bool
  /-- It decides on that person's right or interest based on the law. -/
  onRightOrInterest : Bool

def lawSource : Source :=
  { jurisdiction := .rs, rank := .law, act := "Закон о извршном поступку"
    gazette := "Službeni glasnik Republike Srpske 59/03, 85/03, 64/05, 118/07, 29/10, 57/12, 67/13, 98/14, 5/17 (odluka Ustavnog suda), 66/18, 119/26"
    article := "čl. 71 st. 9" }

def constitutionSource : Source :=
  { jurisdiction := .rs, rank := .constitution, act := "Ustav Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 21/92 – prečišćeni tekst, 28/94, 8/96, 13/96, 15/96, 16/96, 21/96, 21/02, 26/02, 30/02, 31/02, 69/02, 31/03, 98/03, 115/05, 117/05"
    article := "čl. 16 st. 2, čl. 113 st. 1, 2" }

/-- Čl. 16 st. 2 and 113 st. 1. Conditions: a first-instance ruling on the person's right or interest based on the law. Exception: čl. 113 st. 2, where a law excludes
the appeal and rights and legality are protected in another way. Content: the person may lodge a remedy (the conduct: is one lodged and heard). -/
def remedyRight (f : Remedy → Reach) : Norm Case Bool :=
  { source := constitutionSource
    scope := fun s => s.firstInstance = true ∧ s.onRightOrInterest = true
    exceptions := [{ source := { constitutionSource with article := "čl. 113 st. 2" }
                     holds := fun s => s.ruling = .proposalRefused ∧ Secured f }]
    deontic := .permission fun _ _ => True }

/-- Čl. 71 st. 9. Condition: a ruling that refuses the debtor's proposal. Content: no remedy. -/
def noRemedy : Norm Case Bool :=
  { source := lawSource
    enacted := 20030801
    scope := fun s => s.ruling = .proposalRefused
    deontic := .duty fun _ lodged => lodged = false }

/-- The debtor proposed in time to enforce on a claim that covers the whole debt instead of the family's house, with proof. The court of first instance refused. -/
def witness : Case := ⟨.proposalRefused, true, true⟩

/-- **BIH-3955.** The Constitution gives the debtor an appeal or another remedy against this ruling, čl. 71 st. 9 none. A law does not displace the Constitution, so
nothing settles the pair. -/
theorem conflict : GenuineConflict (remedyRight reach) noRemedy := by
  refine ⟨witness, ⟨⟨⟨rfl, rfl⟩, ?_⟩, Norm.applies_of_no_exceptions rfl rfl, true, trivial, by decide⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩
  intro e hm
  cases hm with
  | head => exact fun h => not_secured h.2
  | tail _ h => cases h

/-- The Constitution is the norm to apply (čl. 108 st. 1). -/
theorem constitution_first : PrevailsBy .superior (remedyRight reach) noRemedy :=
  ⟨Or.inl ⟨rfl, by decide⟩, fun h => h⟩

/-- Control: if some remedy secured rights and legality, čl. 113 st. 2 would allow the exclusion. -/
theorem no_collision_if_secured (f : Remedy → Reach) (h : Secured f) (s : Case) : ¬ Collide (remedyRight f) noRemedy s :=
  fun hc => hc.1.2 _ (List.Mem.head _) ⟨hc.2.1.1, h⟩

/-- Reading not taken: the appeal to the Constitutional Court of BiH is enough. -/
theorem no_collision_if_constitutional_court_enough (s : Case) :
    ¬ Collide (remedyRight fun r => ⟨r == .constitutionalCourt, r == .constitutionalCourt⟩) noRemedy s :=
  no_collision_if_secured _ ⟨.constitutionalCourt, rfl, rfl⟩ s

/-- Reading not taken: the later appeal opens the refusal too (čl. 233 st. 2 of the civil procedure law read widely). -/
theorem no_collision_if_later_appeal_reaches (s : Case) :
    ¬ Collide (remedyRight fun r => ⟨r == .appealAgainstAward, r == .appealAgainstAward⟩) noRemedy s :=
  no_collision_if_secured _ ⟨.appealAgainstAward, rfl, rfl⟩ s

/-- Control: if the refusal decided on no right or interest, the Constitution's right would not arise. -/
theorem no_collision_if_procedural (f : Remedy → Reach) (s : Case) (h : s.onRightOrInterest = false) :
    ¬ Collide (remedyRight f) noRemedy s :=
  fun hc => absurd (hc.1.1.2.symm.trans h) (by decide)

/-- Control: an accepted proposal is outside čl. 71 st. 9. -/
theorem no_collision_if_accepted (f : Remedy → Reach) (s : Case) (h : s.ruling = .proposalAccepted) :
    ¬ Collide (remedyRight f) noRemedy s :=
  fun hc => absurd (hc.2.1.1.symm.trans h) (by decide)

end BihLaw.Findings.Bih3955CrossCheck
