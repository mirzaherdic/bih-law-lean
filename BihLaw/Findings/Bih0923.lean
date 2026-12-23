import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0923 (rejected): rulebook on the premises, equipment and staff of pharmacies: made by the cantonal minister (ŽZH Zakon o ljekarničkoj djelatnosti čl. 12 st. 4) vs by the federal minister (FBiH Zakon o apotekarskoj djelatnosti čl. 12 st. 4)

Formalized in MH-884.

**Why the finding is rejected.** The candidate took the two paragraphs to speak of one rulebook that only one minister can
make. They speak of two (`Reading.perLaw`):
* Each paragraph has a rulebook detail the conditions of its own law: cantonal 'Bliže uvjete … iz stavka (1) ovog
  članka', federal 'Bliže uslove … iz stava 1. ovog člana'. Each law rests on 'propisima donesenim na temelju ovog
  Zakona' (čl. 1 st. 1 of both), and each fixes its own time limit for its own bylaws (cantonal čl. 66 st. 1, federal čl. 70
  st. 1).
* The cantonal paragraph is not a mere copy: it adds 'za područje Županije'. The federal rulebook is for the Federation.
* Health is a competence of the Federation and the cantons (FBiH Constitution čl. III.2 tač. b) that they may exercise
  'zajednički ili odvojeno, ili od strane kantona koordinirano od federalne vlasti' (čl. III.3 st. 1). Regulation at both
  levels is the ordinary case, not an exception that needs a clause.
* The federal law does not say that only the federal minister may regulate the matter. Its čl. 11 st. 2 ('Kantonalnim
  propisima može se bliže odrediti osnivanje apoteke …') opens the founding of a pharmacy to cantonal regulations, so for
  'kriterije za osnivanje' it expects both. It does not mention premises, equipment and staff, and the argument
  *a contrario* from that silence is the weak point of the rejection; it is not enough to read a prohibition into čl. 12 st. 4.
So the federal minister makes his rulebook (he did: 44/12, 23/13, 27/14, 36/19) and the cantonal minister makes his,
and both paragraphs are honoured (`no_collision`).

The certified BIH-0459 and BIH-0463 differ: there one single decision (a fee, a rješenje for one institution) had to come
from one body. If the two paragraphs did mean one rulebook, they would collide as those do (`collide_if_one_rulebook`).

What is left open: a cantonal rulebook that departs from the federal one may collide with it, provision against
provision. No cantonal rulebook made under čl. 12 st. 4 is in the corpus, so nothing is claimed about one.

Modelling choices.
* Situation: a pharmacy in the Županija and the matter to be detailed. Conduct: who makes the rulebook under each law.
-/

namespace BihLaw.Findings.Bih0923

inductive Law where
  | cantonal
  | federal
  deriving DecidableEq, Repr

inductive Minister where
  | cantonal
  | federal
  deriving DecidableEq, Repr

/-- The two kinds of pharmacy both paragraphs name. -/
inductive Kind where
  | healthInstitution
  | privatePractice
  deriving DecidableEq, Repr

/-- What both paragraphs have detailed. -/
inductive Matter where
  | premises
  | equipment
  | staff
  /-- 'kriterije za osnivanje i obavljanje' of the activity. -/
  | criteria
  deriving DecidableEq, Repr

/-- A pharmacy in the Županija Zapadnohercegovačka and a matter to be detailed for it. -/
structure Case where
  kind : Kind
  matter : Matter
  deriving DecidableEq, Repr

/-- Who makes the rulebook that details the conditions of each law's čl. 12 st. 1. -/
structure Rulemaking where
  maker : Law → Minister

/-- What 'pravilnikom utvrđuje' speaks of. -/
inductive Reading where
  /-- Each paragraph: the rulebook under its own law (taken). -/
  | perLaw
  /-- Both paragraphs: one rulebook on the conditions of pharmacies, whichever law it is made under (not taken). -/
  | oneRulebook
  deriving DecidableEq, Repr

/-- `m` makes the rulebook that the paragraph of law `l` speaks of. -/
def Makes (r : Reading) (l : Law) (m : Minister) (c : Rulemaking) : Prop :=
  match r with
  | .perLaw => c.maker l = m
  | .oneRulebook => ∀ k, c.maker k = m

def cantonSource : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o ljekarničkoj djelatnosti",
    gazette := "Narodne novine Županije Zapadnohercegovačke 6/21", article := "čl. 12 st. 4" }

def fbihSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o apotekarskoj djelatnosti",
    gazette := "Službene novine Federacije BiH 40/10", article := "čl. 12 st. 4" }

/-- Cantonal čl. 12 st. 4: 'Bliže uvjete glede prostora, opreme i kadra, kao i kriterije za osnivanje i obavljanje
ljekarničke djelatnosti u ljekarnama zdravstvenim ustanovama i ljekarnama u privatnoj praksi za područje Županije iz
stavka (1) ovog članka, pravilnikom utvrđuje ministar zdravstva, rada i socijalne skrbi Županije'. Every kind and matter of
`Case` is named, so the scope is every case. -/
def cantonalRulebook (r : Reading) : Norm Case Rulemaking :=
  { source := cantonSource
    enacted := 20210408
    scope := fun _ => True
    deontic := .duty fun _ c => Makes r .cantonal .cantonal c }

/-- Federal čl. 12 st. 4: 'Bliže uslove u pogledu prostora, opreme i kadra, kao i kriterije za osnivanje i obavljanje
apotekarske djelatnosti u apotekama zdravstvenim ustanovama i apotekama u privatnoj praksi, iz stava 1. ovog člana
pravilnikom utvrđuje federalni ministar.' -/
def federalRulebook (r : Reading) : Norm Case Rulemaking :=
  { source := fbihSource
    enacted := 20100722
    scope := fun _ => True
    deontic := .duty fun _ c => Makes r .federal .federal c }

/-- Each minister makes the rulebook under the law of his own level. -/
def both : Rulemaking :=
  { maker := fun
      | .cantonal => .cantonal
      | .federal => .federal }

theorem no_collision (s : Case) : ¬ Collide (cantonalRulebook .perLaw) (federalRulebook .perLaw) s :=
  fun ⟨_, _, h⟩ => h both ⟨rfl, rfl⟩

/-- So no situation is a genuine conflict: the rejection of BIH-0923. -/
theorem not_genuine : ∀ s, ¬ GenuineConflictAt (cantonalRulebook .perLaw) (federalRulebook .perLaw) s :=
  fun s h => no_collision s h.1

/-- Both norms govern every case (the theorem above is not vacuous). -/
theorem both_apply (r : Reading) (s : Case) : (cantonalRulebook r).applies s ∧ (federalRulebook r).applies s :=
  ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial⟩

/-- What the rejection rests on: were there only one rulebook to make, no conduct would honour both. -/
theorem collide_if_one_rulebook (s : Case) :
    Collide (cantonalRulebook .oneRulebook) (federalRulebook .oneRulebook) s := by
  refine ⟨(both_apply _ s).1, (both_apply _ s).2, ?_⟩
  intro c ⟨hc, hf⟩
  have e : Minister.cantonal = Minister.federal := (hc .cantonal).symm.trans (hf .cantonal)
  exact Minister.noConfusion e

end BihLaw.Findings.Bih0923
