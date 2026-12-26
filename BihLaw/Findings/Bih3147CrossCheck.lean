import BihLaw.Defeasible

/-!
# BIH-3147, second formalization (MH-2395)

Written from the claim and the articles alone. Pravilnik 86/14 čl. 8 st. 1 and čl. 9 st. 3 let an applicant
under čl. 13 of the law acquire citizenship only once the earlier one has ended; čl. 40 of the law lifts that condition for
emigrants whose Yugoslav citizenship was unjustly taken, and for two generations of their descendants.
-/

namespace BihLaw.Findings.Bih3147CrossCheck

/-- Whom the request concerns. -/
inductive Person where
  | emigrant
  | firstGeneration
  | secondGeneration
  | other
  deriving Repr, DecidableEq

/-- A request under čl. 13, at the time of the decision. 'The emigrant' is the applicant or the forebear. -/
structure Situation where
  person : Person
  /-- The emigrant left RS or the former BiH meaning to settle abroad for good (čl. 14). -/
  emigratedCl14 : Bool
  /-- The applicant came back to RS (čl. 13 st. 1). -/
  returned : Bool
  /-- The emigrant's citizenship of the former SFRY or the Kingdom of Yugoslavia was taken before the law was in force. -/
  yugoslavCitizenshipTaken : Bool
  /-- Čl. 11 st. 1 but for tač. đ and k: a, b, v, g, d, e, ž, z, i and j. -/
  otherConditionsMet : Bool
  /-- Čl. 11 st. 1 tač. k. -/
  validGuarantee : Bool
  /-- The procedure established a ground of čl. 11 st. 2 (security, public order, interests of BiH and RS). -/
  groundCl11St2 : Bool
  foreignCitizen : Bool
  treatyCountry : Bool
  /-- The Ministry of Civil Affairs freed the applicant from the guarantee (pravilnik čl. 11 st. 2 and 3). -/
  freedByRuling : Bool
  /-- There is proof that the earlier (present foreign) citizenship ended. -/
  proofOfEnd : Bool
  begunBeforeLaw : Bool
  deriving Repr, DecidableEq

/-- How the Ministry ends the procedure (zakon čl. 31 st. 1, pravilnik čl. 9 st. 3). -/
inductive Outcome where
  | acquires
  | refused
  | discontinued
  deriving Repr, DecidableEq

/-- Službeni glasnik RS 59/14 of 11 July 2014; čl. 46: in force on the eighth day after publication. -/
def lawSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o državljanstvu Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 59/14", article := article }

/-- Službeni glasnik RS 86/14 of 29 September 2014; čl. 13: in force on the eighth day after publication. -/
def rulebookSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw
    act := "Правилник о начину прибављања доказа у поступку за стицање држављанства Републике Српске прирођењем и олакшаним прирођењем"
    gazette := "Službeni glasnik Republike Srpske 86/14", article := article }

/-- Whether the taking was unjust: the law gives no test. -/
def unjustly : OpenTerm Situation :=
  { term := "nepravično oduzeto državljanstvo"
    source := lawSrc "čl. 40"
    decidedBy := "Ministarstvo uprave i lokalne samouprave (čl. 31 st. 1), the court in an administrative dispute (čl. 32 st. 2)"
    why := "The law does not say when the citizenship was taken unjustly; it is a judgment on the old decision." }

def begunEarlier : Exception Situation :=
  { source := lawSrc "čl. 43", holds := fun s => s.begunBeforeLaw = true }

/-- Zakon čl. 40: "Zahtjev iz člana 11. stav 1. tačka đ) ovog zakona ne odnosi se na iseljenike koji ispunjavaju uslove iz
člana 14. ovog zakona i kojima je prije stupanja na snagu ovog zakona nepravično oduzeto državljanstvo bivše SFRJ, odnosno
bivše Kraljevine Jugoslavije, a takođe ni na prvu i drugu generaciju njihovih potomaka." With čl. 13 st. 1 (the returned
emigrant and descendants 'imaju pravo da dobiju državljanstvo … uz ispunjavanje uslova iz člana 11'): they may acquire it
while they keep the present citizenship. Tač. k stays, so a valid guarantee is among the conditions. -/
def keepsPresentCitizenship : Norm Situation Outcome :=
  { source := lawSrc "čl. 40"
    enacted := 20140719
    scope := fun s => s.person ≠ .other ∧ s.emigratedCl14 = true ∧ s.returned = true ∧
      s.yugoslavCitizenshipTaken = true ∧ unjustly.Holds s ∧ s.otherConditionsMet = true ∧ s.validGuarantee = true ∧
      s.groundCl11St2 = false
    exceptions := [begunEarlier]
    deontic := .permission fun _ c => c = .acquires }

/-- Pravilnik čl. 11 st. 1. -/
def treaty : Exception Situation :=
  { source := rulebookSrc "čl. 11 st. 1", holds := fun s => s.treatyCountry = true }

/-- Pravilnik čl. 9 st. 3 in fine, čl. 11 st. 2 and 3: renunciation is not allowed or cannot reasonably be asked for (war
and other extraordinary circumstances), as a ruling finds. The case of čl. 40 is not named there. -/
def freed : Exception Situation :=
  { source := rulebookSrc "čl. 9 st. 3 with čl. 11 st. 2 and 3", holds := fun s => s.freedByRuling = true }

/-- Pravilnik čl. 8 st. 1: a foreign citizen who applied under 'чл. 11, 12, 13, 15. и 28. Закона' gets a guarantee "да ће
стећи држављанство Републике Српске ако испуњава Законом прописане услове и ако му престане раније (страно) држављанство";
čl. 9 st. 3: "Ако лице из члана 8. овог правилника не достави доказ о престанку ранијег држављанства у року важења гаранције,
поступак се обуставља". So before the proof nobody acquires the citizenship, while the guarantee runs or after. -/
def onlyAfterProof : Norm Situation Outcome :=
  { source := rulebookSrc "čl. 9 st. 3 with čl. 8 st. 1"
    enacted := 20141007
    scope := fun s => s.foreignCitizen = true
    exceptions := [treaty, freed]
    deontic := .duty fun s c => c = .acquires → s.proofOfEnd = true }

/-- A returned emigrant whose SFRY citizenship was taken, with a valid guarantee and every other condition met, who keeps the
citizenship of a country without a treaty and was not freed by a ruling. -/
def witness : Situation :=
  { person := .emigrant, emigratedCl14 := true, returned := true, yugoslavCitizenshipTaken := true
    otherConditionsMet := true, validGuarantee := true, groundCl11St2 := false, foreignCitizen := true
    treatyCountry := false, freedByRuling := false, proofOfEnd := false, begunBeforeLaw := false }

theorem unsettled :
    ¬ Settled keepsPresentCitizenship onlyAfterProof ∧ ¬ Settled onlyAfterProof keepsPresentCitizenship :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

theorem genuineAt (s : Situation) (ha : keepsPresentCitizenship.scope s) (hb : s.begunBeforeLaw = false)
    (hf : s.foreignCitizen = true) (ht : s.treatyCountry = false) (hr : s.freedByRuling = false)
    (hp : s.proofOfEnd = false) : GenuineConflictAt keepsPresentCitizenship onlyAfterProof s := by
  refine ⟨⟨⟨ha, ?_⟩, ⟨hf, ?_⟩, .acquires, rfl, ?_⟩, unsettled⟩
  · intro e he
    simp only [keepsPresentCitizenship, List.mem_singleton] at he
    subst he
    simp [begunEarlier, hb]
  · intro e he
    simp only [onlyAfterProof, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl
    · simp [treaty, ht]
    · simp [freed, hr]
  · intro h
    have := h rfl
    simp [hp] at this

/-- **BIH-3147.** If the citizenship was taken unjustly, the law lets the witness acquire RS citizenship and keep the present
one; the rulebook lets nobody acquire it before the present one has ended. -/
theorem conflict (h : Determined [unjustly] witness) : GenuineConflict keepsPresentCitizenship onlyAfterProof :=
  ⟨witness, genuineAt witness ⟨by decide, rfl, rfl, rfl, h unjustly (by simp), rfl, rfl, rfl⟩ rfl rfl rfl rfl rfl⟩

/-- Control: once the guarantee has run out, tač. k is no longer met and the law gives no permission either. The collision
lies in the time the guarantee is valid. -/
theorem no_collision_after_guarantee (s : Situation) (h : s.validGuarantee = false) :
    ¬ Collide keepsPresentCitizenship onlyAfterProof s := by
  intro ⟨ha, _, _⟩
  have := ha.1.2.2.2.2.2.2.1
  simp [h] at this

end BihLaw.Findings.Bih3147CrossCheck
