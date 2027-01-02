import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3973, cross-check (MH-3716)

Second formalization, written without reading `BihLaw.Findings.Bih3973` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the texts in
`corpus/canton-unsko-sanski/zakon-o-predskolskom-odgoju-i-obrazovanju/articles.jsonl` (the law) and
`corpus/canton-unsko-sanski/pedagoski-standardi-i-normativi-za-predskolski-odgoj-i-obrazovanje/articles.jsonl`
(the standards; the original with its three amending acts applied by hand, as its `meta.json` says).

**The law, čl. 13 st. 2.** "Javne i privatne predškolske ustanove osnivaju se i rade pod jednakim pedagoškim, kadrovskim,
prostornim i programskim standardima, u skladu s pedagoškim standardima i normativima te razlike među njima mogu
postojati isključivo u pogledu osnivača i izvora finansiranja."

**The standards, čl. XIII st. 13** ("Uslovi angažmana prema kapacitetu ustanove"): "5. Spremačica 1 Na 300m² unutrašnjeg
prostora ili po potrebi privatnih predškolskih ustanova*"; the same words for the ekonom, the domar and the vešerica.
St. 14: where up to 60 children are enrolled, "ostalo tehničko osoblje angažira po potrebi ustanove", public or private.

**Modelled.** The cleaners. The number a public institution must have is the staffing standard; the law puts a private one
under the same. The duty is written in its weaker form (at least that number), so that more cleaners than the table asks
never collide. 'Po potrebi' is the private institution's own need, which it decides as employer; the situation gives it as a
number. An institution with up to 60 children has no fixed number (st. 14), and nothing collides there.

**The open point.** The law's equal standards are "u skladu s pedagoškim standardima i normativima". Read so that the
standards themselves say what each kind of institution needs, the private one's 'po potrebi' would be part of them
(`no_collision_if_standards_define`). The closing words "razlike … isključivo u pogledu osnivača i izvora finansiranja"
speak against it: they would forbid nothing.

**Čl. 96 st. 2 of the law.** "Do donošenja Pedagoških standarda i normativa iz člana 35. ovog Zakona
primjenjivat će se postojeći Pedagoški standardi i normativi za predškolski odgoj i obrazovanje („Službeni
glasnik Unsko-sanskog kantona“, broj: 27/18, 31/21, 26/22 i 25/25)." It keeps the standards applicable after the
law under which they were adopted ended, so both norms are in force together. It does not say that they
prevail over the law's own articles, so the law's norm has no `yields`. That is a reading: if the law stepped back
behind the standards until new ones are made, the pair would be settled (`settled_if_law_steps_back`).
No dates are given: *posterior* does not reach across ranks.
-/

namespace BihLaw.Findings.Bih3973CrossCheck

open BihLaw

def lawAct : String := "Zakon o predškolskom odgoju i obrazovanju"

def standardsAct : String := "Pedagoški standardi i normativi za predškolski odgoj i obrazovanje"

def lawSource : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := lawAct,
    gazette := "Službeni glasnik Unsko-sanskog kantona 5/26", article := "čl. 13 st. 2" }

def standardsSource : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .bylaw, act := standardsAct,
    gazette := "Službeni glasnik Unsko-sanskog kantona 27/18, 31/21, 26/22, 25/25", article := "čl. XIII st. 13" }

/-- A preschool institution.

* `isPrivate`: private, not public;
* `children`: children enrolled;
* `area`: indoor space in m²;
* `need`: how many cleaners the institution itself finds it needs. -/
structure Situation where
  isPrivate : Bool
  children : Nat
  area : Nat
  need : Nat

/-- How many cleaners it engages. -/
structure Conduct where
  cleaners : Nat

/-- The staffing standard of a public institution of this size: one cleaner on 300 m² (čl. XIII st. 13 no. 5), and none
fixed with up to 60 children (st. 14). -/
def publicStandard (s : Situation) : Nat := if s.children ≤ 60 then 0 else s.area / 300

/-- Law čl. 13 st. 2: public and private institutions work "pod jednakim … kadrovskim … standardima", and may differ
"isključivo u pogledu osnivača i izvora finansiranja". -/
def lawNorm : Norm Situation Conduct :=
  { source := lawSource,
    scope := fun _ => True,
    deontic := .duty fun s c => publicStandard s ≤ c.cleaners }

/-- Standards čl. XIII st. 13 no. 5: a private institution may engage cleaners "po potrebi". -/
def standardsNorm : Norm Situation Conduct :=
  { source := standardsSource,
    scope := fun s => s.isPrivate = true,
    deontic := .permission fun s c => c.cleaners = s.need }

/-- A private institution with 120 children and 900 m² of indoor space finds that one cleaner is enough; a public one of
the same size must have three. -/
def witness : Situation := { isPrivate := true, children := 120, area := 900, need := 1 }

theorem collide : Collide standardsNorm lawNorm witness :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial,
    ⟨1⟩, rfl, fun h => absurd (show 3 ≤ 1 from h) (by decide)⟩

/-- The standards let the private institution work with one cleaner; the law puts it under the public one's three. -/

theorem conflict : GenuineConflict standardsNorm lawNorm :=
  ⟨witness, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- *Lex superior* says which norm to apply: the law. It does not settle the pair. -/
theorem law_prevails : Prevails lawNorm standardsNorm witness :=
  (superior_beats_posterior (a := lawNorm) (b := standardsNorm) rfl (by decide)
    (fun h => h) (fun h => h) collide.2.1 collide.1).2

/-- Control: the law's norm read as stepping back behind the standards čl. 96 st. 2 keeps applicable. -/
def lawNormSteppingBack : Norm Situation Conduct :=
  { lawNorm with yields := fun src => src.act = standardsAct }

/-- Control: on that reading the standards prevail by an express clause and nothing is left to certify. -/
theorem settled_if_law_steps_back : Settled standardsNorm lawNormSteppingBack := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd (show Rank.law = Rank.bylaw from hp.2.1) (by decide)
  | posterior => exact absurd (show Rank.law = Rank.bylaw from hp.2.1) (by decide)
  | superior => exact hp.2 rfl
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1

/-- Control: the law read as leaving to the standards what each kind of institution needs. -/
def lawNormByStandards : Norm Situation Conduct :=
  { lawNorm with deontic := .duty fun s c =>
      publicStandard s ≤ c.cleaners ∨ (s.isPrivate = true ∧ c.cleaners = s.need) }

/-- Control: on that reading nothing collides. -/
theorem no_collision_if_standards_define : ¬ GenuineConflict standardsNorm lawNormByStandards := by
  intro ⟨s, ⟨hp, _, c, hc, hn⟩, _⟩
  exact hn (Or.inr ⟨hp.1, hc⟩)

/-- Control: with up to 60 children nothing collides (st. 14). -/
theorem no_collision_small (s : Situation) (h : s.children ≤ 60) : ¬ Collide standardsNorm lawNorm s := by
  intro ⟨_, _, c, _, hn⟩
  apply hn
  show publicStandard s ≤ c.cleaners
  simp [publicStandard, h]

end BihLaw.Findings.Bih3973CrossCheck
