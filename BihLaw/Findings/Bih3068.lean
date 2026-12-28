import BihLaw.Defeasible

/-!
# BIH-3068: several parties or several requests on the same facts and legal basis: one procedure may be conducted (state Zakon o upravnom postupku čl. 118 st. 1, 2) vs the Service always conducts separate ones (rulebook on foreigners čl. 4)

Formalized in MH-2692.

**The law** ("ZUP"), čl. 118 st. 1: 'Ako se prava ili obaveze stranaka zasnivaju na istom ili sličnom činjeničnom stanju i na istom pravnom osnovu i ako je organ koji vodi postupak u pogledu svih predmeta stvarno nadležan, može se pokrenuti i voditi jedan postupak i onda kad je riječ o pravima i obavezama
više stranaka.' St. 2: 'Pod istim uslovima, jedna ili više stranaka mogu u jednom postupku ostvarivati i više različitih zahtjeva.' St. 3: the body decides on it by a special conclusion, open to appeal.

**It applies here.** Zakon o strancima čl. 4 st. 1: the ZUP applies to procedures under that law 'osim ako ovim zakonom nije drugačije propisano'. The aliens law has such a rule for expulsion only (čl. 105 st. 12: 'Zabranjeno je kolektivno protjerivanje stranaca. Mjera protjerivanja može se izreći samo u
pojedinačnom slučaju.'), written as an exception and not the witness's case. For residence no article forbids or excludes one procedure. That each foreigner files in person (čl. 82 st. 6, 86 st. 2) and receives an own permit is
about filing and the document, not about how the procedure is conducted.

**The rulebook**, čl. 4: the Service conducts procedures begun ex officio or on request under the law and the rulebook 'bez spajanja stvari u jedan postupak i u svakom postupku donosi pojedinačnu odluku'. No exception.

**The doubt on 'može'.** St. 1 leaves the choice to the body, and the rulebook could be read as making that choice for all cases (`no_collision_if_left_to_bylaw`). Not taken: the choice belongs to 'organ koji vodi postupak', case by case, by a conclusion open to appeal (st. 3), and čl. 2 lets questions of
procedure be regulated differently only 'posebnim zakonom', not by a bylaw. The aliens law lets the Ministry prescribe the 'postupanje prilikom odobrenja boravka' (čl. 104 st. 1) and does not mention leaving čl. 118. St. 2 speaks of what the parties may do and leaves the body no such choice in its words.

**Priority.** A bylaw against a law: neither *specialis* nor *posterior* reaches across ranks; the law is the norm to apply (`law_prevails`). Dates are therefore not given.
-/

namespace BihLaw.Findings.Bih3068

open BihLaw

/-- Matters pending before a body. -/
structure Matters where
  /-- the body is the Service for Foreigners' Affairs -/
  service : Bool
  /-- the procedures are under the aliens law and the rulebook (ex officio or on request) -/
  underAliensLaw : Bool
  /-- there is more than one matter -/
  several : Bool
  /-- one or more parties pursue several different requests (st. 2) -/
  severalRequests : Bool
  /-- 'istom ili sličnom činjeničnom stanju' -/
  sameFacts : Bool
  /-- 'istom pravnom osnovu' -/
  sameBasis : Bool
  /-- the body has subject-matter competence for all of them -/
  competentForAll : Bool
  /-- the aliens law provides otherwise: expulsion, only 'u pojedinačnom slučaju' (čl. 105 st. 12) -/
  aliensLawOtherwise : Bool
  deriving Repr

/-- How the matters are conducted. -/
inductive Conduct where
  | oneProcedure
  | separate
  deriving DecidableEq, Repr

def zup (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službeni glasnik BiH 29/02, 12/04, 88/07, 93/09, 41/13, 53/16", article }

/-- The conditions of čl. 118 st. 1, which st. 2 takes over ('Pod istim uslovima'). -/
def SameConditions (s : Matters) : Prop :=
  s.sameFacts = true ∧ s.sameBasis = true ∧ s.competentForAll = true

/-- Zakon o strancima čl. 4 st. 1: in its procedures the ZUP gives way where that law provides otherwise. -/
def aliensLaw : Exception Matters :=
  { source := { jurisdiction := .state, rank := .law, act := "Zakon o strancima",
                gazette := "Službeni glasnik BiH 88/15, 34/21, 63/23", article := "čl. 4 st. 1" }
    holds := fun s => s.underAliensLaw = true ∧ s.aliensLawOtherwise = true }

/-- ZUP čl. 118 st. 1 (quoted above): one procedure may be conducted, also for several parties. -/
def mayJoin : Norm Matters Conduct :=
  { source := zup "čl. 118 st. 1"
    scope := fun s => s.several = true ∧ SameConditions s
    exceptions := [aliensLaw]
    deontic := .permission fun _ c => c = .oneProcedure }

/-- ZUP čl. 118 st. 2 (quoted above): the parties may pursue several requests in one procedure. -/
def mayPursueTogether : Norm Matters Conduct :=
  { source := zup "čl. 118 st. 2"
    scope := fun s => s.several = true ∧ s.severalRequests = true ∧ SameConditions s
    exceptions := [aliensLaw]
    deontic := .permission fun _ c => c = .oneProcedure }

/-- Rulebook čl. 4 (quoted above): the Service conducts every procedure without joining. -/
def neverJoin : Norm Matters Conduct :=
  { source := { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o ulasku i boravku stranaca",
                gazette := "Službeni glasnik BiH 25/16, 83/22, 57/24", article := "čl. 4" }
    scope := fun s => s.service = true ∧ s.underAliensLaw = true ∧ s.several = true
    deontic := .duty fun _ c => c = .separate }

/-- Witness: two children of one citizen of BiH apply to the same unit for residence on the ground of family reunification with that parent. -/
def witness : Matters :=
  { service := true, underAliensLaw := true, several := true, severalRequests := true, sameFacts := true, sameBasis := true,
    competentForAll := true, aliensLawOtherwise := false }

theorem not_excepted : ∀ e ∈ [aliensLaw], ¬ e.holds witness := by
  intro e he
  rw [List.mem_singleton.1 he]
  exact fun h => Bool.noConfusion h.2

theorem collide : Collide mayJoin neverJoin witness :=
  ⟨⟨⟨rfl, rfl, rfl, rfl⟩, not_excepted⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    .oneProcedure, rfl, fun h => Conduct.noConfusion h⟩

/-- Two brothers or sisters apply for residence to live with the same parent, a citizen of BiH: the same facts, the same legal basis (Zakon o strancima čl. 50 st. 1 tač. a), one competent body. The law allows one procedure for both; the rulebook orders the Service to conduct two. -/
theorem conflict : GenuineConflict mayJoin neverJoin :=
  ⟨witness, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same for the parties' own power to pursue their requests in one procedure (st. 2). -/
theorem conflict_requests : GenuineConflict mayPursueTogether neverJoin :=
  ⟨witness,
    ⟨⟨⟨rfl, rfl, rfl, rfl, rfl⟩, not_excepted⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
      .oneProcedure, rfl, fun h => Conduct.noConfusion h⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The law is the norm to apply. -/
theorem law_prevails : Prevails mayJoin neverJoin witness :=
  (superior_beats_posterior (a := mayJoin) (b := neverJoin) rfl (by decide) (fun h => h) (fun h => h) collide.1 collide.2.1).2

/-- The reading not taken: 'može' leaves the choice to a bylaw, so st. 1 gives nothing where the rulebook has chosen. -/
def mayJoinIfLeft : Norm Matters Conduct :=
  { mayJoin with exceptions := [aliensLaw, { source := neverJoin.source, holds := neverJoin.scope }] }

/-- Control: on that reading st. 1 and the rulebook do not collide. -/
theorem no_collision_if_left_to_bylaw : ¬ GenuineConflict mayJoinIfLeft neverJoin :=
  fun ⟨_, h⟩ => h.1.1.2 _ (List.mem_cons_of_mem _ (List.mem_singleton.2 rfl)) h.1.2.1.1

/-- Control: where the facts or the legal basis differ, čl. 118 allows nothing and the rulebook stands alone. -/
theorem no_collision_if_unlike (s : Matters) (h : s.sameFacts = false ∨ s.sameBasis = false) : ¬ Collide mayJoin neverJoin s := by
  intro hc
  obtain ⟨_, hf, hb, _⟩ := hc.1.1
  rcases h with h | h
  · exact Bool.noConfusion (h.symm.trans hf)
  · exact Bool.noConfusion (h.symm.trans hb)

end BihLaw.Findings.Bih3068
