import BihLaw.Defeasible

/-!
# BIH-3146, second formalization (MH-2395)

Written from the claim and the articles alone. Pravilnik 86/14 čl. 8 st. 1 and čl. 9 st. 3 discontinue the
procedure of a child under čl. 15 of the law who does not prove the end of the foreign citizenship; čl. 15 has no such
condition.
-/

namespace BihLaw.Findings.Bih3146CrossCheck

/-- A request for a child of a naturalised parent, after the guarantee has run out. -/
structure Situation where
  age : Nat
  /-- How many of the parents acquired RS citizenship by naturalisation. -/
  naturalisedParents : Nat
  /-- An approved temporary or permanent stay in RS (čl. 15 st. 1 tač. b). -/
  approvedStay : Bool
  /-- The other parent is stateless or of unknown citizenship (tač. v). -/
  otherParentStateless : Bool
  /-- The child lives permanently abroad (tač. v). -/
  livesAbroad : Bool
  /-- The child's consent (čl. 15 st. 2). -/
  consents : Bool
  foreignCitizen : Bool
  /-- A citizen of a country with a treaty on dual citizenship with BiH. -/
  treatyCountry : Bool
  /-- The Ministry of Civil Affairs freed the child from the guarantee (pravilnik čl. 11 st. 2 and 3). -/
  freedByRuling : Bool
  /-- A guarantee was issued and its two years are over (pravilnik čl. 10 st. 1). -/
  guaranteeRanOut : Bool
  /-- Proof that the earlier citizenship ended was handed in within that time. -/
  proofInTime : Bool
  /-- The procedure established a ground of čl. 11 st. 2 (security, public order, interests of BiH and RS). -/
  groundCl11St2 : Bool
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

/-- Zakon čl. 15: "Dijete mlađe od 18 godina stiče državljanstvo Republike Srpske: a) ako su oba roditelja stekla
državljanstvo Republike Srpske prirođenjem ili b) ako dijete ima odobren privremeni ili stalni boravak na teritoriji
Republike Srpske, a jedan je roditelj stekao državljanstvo Republike Srpske prirođenjem ili v) ako je samo jedan roditelj
stekao …, dok je drugi bez državljanstva ili nepoznatog državljanstva, a dijete je stalno nastanjeno u inostranstvu." St. 2:
from 14 years 'potreban je njegov pristanak'. -/
def Cl15 (s : Situation) : Prop :=
  s.age < 18 ∧ (14 ≤ s.age → s.consents = true) ∧
    (s.naturalisedParents = 2 ∨
      (s.approvedStay = true ∧ 1 ≤ s.naturalisedParents) ∨
      (s.naturalisedParents = 1 ∧ s.otherParentStateless = true ∧ s.livesAbroad = true))

/-- Pravilnik čl. 11 st. 1: no guarantee for citizens of countries with a treaty on dual citizenship. -/
def treaty : Exception Situation :=
  { source := rulebookSrc "čl. 11 st. 1", holds := fun s => s.treatyCountry = true }

/-- Pravilnik čl. 9 st. 3 in fine: "осим у случају из члана 11. став 2. овог правилника" (renunciation is not allowed or
cannot reasonably be asked for); the Ministry of Civil Affairs decides on it by a ruling (čl. 11 st. 3). -/
def freed : Exception Situation :=
  { source := rulebookSrc "čl. 9 st. 3 with čl. 11 st. 2 and 3", holds := fun s => s.freedByRuling = true }

/-- Pravilnik čl. 8 st. 1: "Страном држављанину … који је поднио захтјев … у смислу одредаба чл. 11, 12, 13, 15. и 28.
Закона … издаје се гаранција да ће стећи држављанство Републике Српске ако испуњава Законом прописане услове и ако му
престане раније (страно) држављанство." Čl. 9 st. 3: "Ако лице из члана 8. овог правилника не достави доказ о престанку
ранијег држављанства у року важења гаранције, поступак се обуставља, …". Here for requests under čl. 15. -/
def discontinue : Norm Situation Outcome :=
  { source := rulebookSrc "čl. 9 st. 3 with čl. 8 st. 1"
    enacted := 20141007
    scope := fun s => Cl15 s ∧ s.foreignCitizen = true ∧ s.guaranteeRanOut = true ∧ s.proofInTime = false
    exceptions := [treaty, freed]
    deontic := .duty fun _ c => c = .discontinued }

/-- Zakon čl. 43: procedures begun before the law entered into force end under whichever law favours the party. -/
def begunEarlier : Exception Situation :=
  { source := lawSrc "čl. 43", holds := fun s => s.begunBeforeLaw = true }

/-- Zakon čl. 11 st. 2: 'Sticanje državljanstva prirođenjem se neće odobriti, iako podnosilac zahtjeva ispunjava uslove …, ako
postoje osnovani razlozi za sumnju …'. Added after the comparison with the first module, which has it as an open term. -/
def againstInterests : Exception Situation :=
  { source := lawSrc "čl. 11 st. 2", holds := fun s => s.groundCl11St2 = true }

/-- Zakon čl. 15 st. 1 ('stiče državljanstvo'): a child who meets its conditions acquires the citizenship, by a ruling of
the Ministry (čl. 31 st. 1). The article does not refer to čl. 11, as čl. 13, 16 and 28 do, and asks for no end of the
earlier citizenship; čl. 26 tač. v lists the conditions of čl. 15 beside those of čl. 11. -/
def childAcquires : Norm Situation Outcome :=
  { source := lawSrc "čl. 15 st. 1"
    enacted := 20140719
    scope := Cl15
    exceptions := [begunEarlier, againstInterests]
    deontic := .duty fun _ c => c = .acquires }

/-- A child of ten with a foreign citizenship and an approved temporary stay in RS, one parent naturalised; the guarantee
ran out and no proof that the foreign citizenship ended was handed in. -/
def witness : Situation :=
  { age := 10, naturalisedParents := 1, approvedStay := true, otherParentStateless := false, livesAbroad := false
    consents := false, foreignCitizen := true, treatyCountry := false, freedByRuling := false, guaranteeRanOut := true
    proofInTime := false, groundCl11St2 := false, begunBeforeLaw := false }

theorem unsettled : ¬ Settled discontinue childAcquires ∧ ¬ Settled childAcquires discontinue :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

theorem genuineAt (s : Situation) (hc : Cl15 s) (hf : s.foreignCitizen = true) (hg : s.guaranteeRanOut = true)
    (hp : s.proofInTime = false) (ht : s.treatyCountry = false) (hr : s.freedByRuling = false)
    (hi : s.groundCl11St2 = false) (hb : s.begunBeforeLaw = false) : GenuineConflictAt discontinue childAcquires s := by
  refine ⟨⟨⟨⟨hc, hf, hg, hp⟩, ?_⟩, ⟨hc, ?_⟩, ?_⟩, unsettled⟩
  · intro e he
    simp only [discontinue, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl
    · simp [treaty, ht]
    · simp [freed, hr]
  · intro e he
    simp only [childAcquires, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl
    · simp [begunEarlier, hb]
    · simp [againstInterests, hi]
  · intro c h
    have h1 : c = .discontinued := h.1
    have h2 : c = .acquires := h.2
    rw [h1] at h2
    cases h2

/-- **BIH-3146.** The rulebook has the witness's procedure discontinued; under čl. 15 st. 1 tač. b of the law the child
acquires the citizenship. -/
theorem conflict : GenuineConflict discontinue childAcquires :=
  ⟨witness, genuineAt witness ⟨by decide, by decide, Or.inr (Or.inl ⟨rfl, by decide⟩)⟩ rfl rfl rfl rfl rfl rfl rfl⟩

/-- Control: with the proof handed in, or for a child freed from the guarantee, nothing collides. -/
theorem no_collision_with_proof_or_freed (s : Situation) (h : s.proofInTime = true ∨ s.freedByRuling = true) :
    ¬ Collide discontinue childAcquires s := by
  intro ⟨ha, _, _⟩
  rcases h with h | h
  · have := ha.1.2.2.2
    simp [h] at this
  · exact ha.2 freed (by simp [discontinue]) h

end BihLaw.Findings.Bih3146CrossCheck
