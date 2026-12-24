import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1263: national composition of the staff of the ŽZH Ministry of Internal Affairs: proportional by the 1991 census until Annex 7 is fully implemented (ŽZH Zakon o unutarnjim poslovima čl. 30 st. 6) vs broadly by the last census (ŽZH Zakon o državnim službenicima čl. 2 st. 1, Zakon o namještenicima čl. 4 st. 1)

Formalized in MH-968. Compare BIH-0391 (USK).

* Zakon o unutarnjim poslovima (ZUP) čl. 30 st. 6 (written by 16/08, in force on 11. 11. 2008): 'U Ministarstvu bit će proporcionalno
  zastupljeni konstitutivni narodi i pripadnici ostalih prema popisu stanovništva iz 1991.godine sve do potpune provedbe Aneksa 7.
  Općeg okvirnog sporazuma za mir kao i nakon toga sukladno Ustavu Federacije Bosne i Hercegovine.' St. 1: the Ministry's work is done
  by police officers, civil servants and employees (namještenici).
* Zakon o državnim službenicima (ZDS; 16/08, in force on 18. 11. 2008) čl. 2 st. 1: 'Struktura državnih službenika u tijelima državne
  službe Županije, gradova i općina okvirno odražava nacionalnu strukturu stanovništva, prema posljednjem popisu stanovništva.'
* Zakon o namještenicima (ZN; 16/08, in force on 18. 11. 2008; consolidated text 6/21) čl. 4 st. 1: 'Struktura namještenika u tijelima
  državne službe u Županiji okvirno odražava nacionalnu strukturu stanovništva Županije, prema posljednjem popisu stanovništva.'
* The canton's Zakon o policijskim službenicima čl. 4 measures the police officers by the 1991 census too. So the police cannot make up
  for the other staff: if they and the whole Ministry follow 1991, so must the rest.

Modelling choices.
* Situation: a body fills the posts of one category of its staff (the civil servants, for ZDS; the employees, for ZN), one people is
  looked at, and the rest of the body's staff with its members of that people is given. Conduct: how many members of the people hold the
  posts of the category.
* ZDS and ZN are read body by body: each body's staff reflects the census. If the staff of all the bodies of the canton, cities and
  municipalities were measured together, the others could make up for this Ministry and nothing would collide. The text leaves that open.
* Open terms: 'okvirno' (how far a composition may be from the census) and 'do potpune provedbe Aneksa 7.' The theorems take as
  hypotheses that Annex 7 is not fully implemented and that the composition of 1991 does *not* broadly reflect the last census. Where
  the two shares are close, it does, and there is no conflict (`no_collision_if_broad`).
* The figures of the witness are illustrative; the census results for this canton are not in corpus/ and were not checked.
* Priority: one legal order, one rank. For the posts both laws govern, the ZUP is narrower (one Ministry of all bodies) and the staff laws
  are later, by a week: the rules point in opposite directions. The situation type holds only the posts both kinds of law govern; the
  ZUP's paragraph also covers police officers, whom ZDS leaves out (its čl. 5), so on the whole field the scopes cross. The dates are close
  too: all three texts are in one gazette issue. `settled_if_same_day` shows that without the week the ZUP would prevail as the
  special law.
-/

namespace BihLaw.Findings.Bih1263

open BihLaw

/-- A body whose staff these laws govern. -/
inductive Body where
  | ministryOfInternalAffairs
  /-- Any other body of the canton, a city or a municipality. -/
  | other
  deriving DecidableEq, Repr

/-- Filling the posts of one category of a body's staff, for one people (or the Others). -/
structure Filling where
  body : Body
  /-- Posts of the category being filled. -/
  posts : Nat
  /-- The rest of the body's staff (in the Ministry: police officers and the other category). -/
  restStaff : Nat
  /-- Members of the people among the rest. -/
  restMembers : Nat
  /-- The people's share of the population in the 1991 census, per mille. -/
  share1991 : Nat
  /-- Its share in the last census, per mille. -/
  shareLast : Nat
  deriving DecidableEq, Repr

def interiorSource : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o unutarnjim poslovima",
    gazette := "Narodne novine Županije Zapadnohercegovačke 12/03, 1/04 (ispravka), 16/08, 14/16, 15/21",
    article := "čl. 30 st. 6" }

def civilServantsSource : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o državnim službenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 16/08, 7/09, 8/12, 8/13", article := "čl. 2 st. 1" }

def employeesSource : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o namještenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 6/21 – pročišćeni tekst (16/08, 14/13, 6/20)",
    article := "čl. 4 st. 1" }

/-- Annex 7 not yet fully implemented. -/
def annex7Pending : OpenTerm Filling :=
  { term := "do potpune provedbe Aneksa 7.", source := interiorSource
    decidedBy := "not named by the law; in a dispute, the court"
    why := "the law gives no criterion or body for when Annex 7 is fully implemented" }

/-- That number of members broadly reflects the last census. -/
def okvirno (src : Source) : OpenTerm (Filling × Nat) :=
  { term := "okvirno", source := src
    decidedBy := "the cantonal Government, which supervises the composition (ZDS čl. 2 st. 2, ZN čl. 4 st. 2)"
    why := "the law sets no margin for how far the staff may depart from the census" }

/-- ZUP čl. 30 st. 6 (quoted above).

Conditions encoded: the Ministry of Internal Affairs; Annex 7 not fully implemented (open term). Compliant: with the rest of the staff
counted in, the people's share of the Ministry's staff is its share in the 1991 census. -/
def census1991 : Norm Filling Nat :=
  { source := interiorSource
    enacted := 20081111
    scope := fun f => f.body = .ministryOfInternalAffairs ∧ annex7Pending.Holds f
    deontic := .duty fun f n => 1000 * (f.restMembers + n) = f.share1991 * (f.restStaff + f.posts) }

/-- A staff law's rule on composition: every body; compliant when the filling 'okvirno' reflects the last census (open term). -/
def lastCensus (src : Source) : Norm Filling Nat :=
  { source := src
    enacted := 20081118
    scope := fun _ => True
    deontic := .duty fun f n => (okvirno src).Holds (f, n) }

/-- ZDS čl. 2 st. 1 (quoted above): the posts are those of civil servants of any body of the canton, a city or a municipality. -/
def civilServants : Norm Filling Nat := lastCensus civilServantsSource

/-- ZN čl. 4 st. 1 (quoted above): the posts are those of employees (namještenici) of any such body. -/
def employees : Norm Filling Nat := lastCensus employeesSource

/-- Witness (illustrative figures): the Ministry has 60 posts of the category and 240 other staff, 72 of them of a people with 300 per
mille of the population in 1991 and 50 in the last census. The other staff follow 1991, as the police officials law asks for the police. -/
def witness : Filling :=
  { body := .ministryOfInternalAffairs, posts := 60, restStaff := 240, restMembers := 72, share1991 := 300, shareLast := 50 }

def otherBody : Filling := { witness with body := .other }

/-- By the 1991 census exactly 18 of the 60 posts go to the people (30 %). By the last census it would be 3. -/
theorem members_1991 (n : Nat) (h : 1000 * (witness.restMembers + n) = witness.share1991 * (witness.restStaff + witness.posts)) :
    n = 18 := by
  simp only [witness] at h
  omega

theorem conflict_of (src : Source) (hj : src.jurisdiction = interiorSource.jurisdiction) (hr : src.rank = interiorSource.rank)
    (hact : src.act ≠ interiorSource.act) (h7 : Determined [annex7Pending] witness)
    (hb : ¬ (okvirno src).Holds (witness, 18)) : GenuineConflict census1991 (lastCensus src) := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, h7 _ (List.Mem.head _)⟩,
    Norm.applies_of_no_exceptions rfl True.intro, ?_⟩, unsettled_specialis_posterior ?_ ?_⟩
  · intro n ⟨h, h'⟩
    have hn := members_1991 n h
    subst hn
    exact hb h'
  · exact ⟨hj.symm, hr.symm, fun _ _ => True.intro, otherBody, True.intro, fun h => Body.noConfusion h.1⟩
  · exact ⟨hj, hr, hact, by decide, (by decide : (20081111 : Nat) < 20081118)⟩

/-- The conflict, for civil servants. The Ministry fills its civil service posts while Annex 7 is not fully implemented. ZUP čl. 30 st. 6
asks for the people's share of 1991, 18 of 60 posts; ZDS čl. 2 st. 1 for a composition that broadly reflects the last census, where the
share is 5 %. If 30 % does not broadly reflect 5 %, no filling honours both. The ZUP is the special law, ZDS the later one: genuine. -/
theorem conflict (h7 : Determined [annex7Pending] witness) (hb : ¬ (okvirno civilServantsSource).Holds (witness, 18)) :
    GenuineConflict census1991 civilServants :=
  conflict_of civilServantsSource rfl rfl (by decide) h7 hb

/-- The same for the employees (namještenici) and ZN čl. 4 st. 1. -/
theorem conflict_employees (h7 : Determined [annex7Pending] witness)
    (hb : ¬ (okvirno employeesSource).Holds (witness, 18)) : GenuineConflict census1991 employees :=
  conflict_of employeesSource rfl rfl (by decide) h7 hb

/-- Control: where a filling true to 1991 also broadly reflects the last census, nothing collides. -/
theorem no_collision_if_broad (src : Source) (f : Filling) (n : Nat)
    (h : 1000 * (f.restMembers + n) = f.share1991 * (f.restStaff + f.posts)) (hb : (okvirno src).Holds (f, n)) :
    ¬ Collide census1991 (lastCensus src) f :=
  fun ⟨_, _, hc⟩ => hc n ⟨h, hb⟩

/-- The conflict rests on the week between the two dates: were ZDS in force on the same day, the ZUP would prevail as the special law. -/
theorem settled_if_same_day : Settled census1991 { civilServants with enacted := 20081111 } := by
  refine ⟨⟨.specialis, rfl, rfl, rfl, fun _ _ => True.intro, otherBody, True.intro, fun h => Body.noConfusion h.1⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Body.noConfusion (hp.2.2.1 otherBody True.intro).1
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by decide)
    · exact absurd h (by decide)
    · exact h

end BihLaw.Findings.Bih1263
