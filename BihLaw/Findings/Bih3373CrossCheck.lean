import BihLaw.Defeasible

/-!
# BIH-3373, second formalization (MH-2500)

Written from the claim and the articles alone. The state law on foreigners grants residence for family reunion to close family (čl. 50
st. 1). A partner is close family only if the marriage or the extramarital union is one of čl. 6 tač. l or m, each "jednog muškarca i
jedne žene" (čl. 50 st. 4 tač. a). A request that does not meet this is refused (čl. 84 st. 1 tač. a). The European Convention čl. 14
with čl. 8 secures respect for family life without discrimination on any ground.

Two terms are left to a court and are hypotheses of the theorem: that the couple's life together is 'porodični život', and that
treating it unlike the same life of a man and a woman is 'diskriminacija'. A court would weigh čl. 12 of the Convention (marriage of
a man and a woman under national law) and čl. 5 tač. g of the Zakon o zabrani diskriminacije (favouring marriage under the family
laws); the law here refuses also the unmarried couple, whom it accepts when they are a man and a woman.

The law's other ways to residence (čl. 48 st. 1 tač. b to f, čl. 58) are not residence for family reunion and ask for grounds of
their own.
-/

namespace BihLaw.Findings.Bih3373CrossCheck

inductive Sex where
  | male
  | female
  deriving Repr, DecidableEq

inductive Bond where
  /-- A marriage concluded under the law of some state. -/
  | marriage
  /-- Life together without marriage. -/
  | union
  deriving Repr, DecidableEq

/-- A foreigner asks for temporary residence for family reunion with a partner who is a citizen of BiH with 'prebivalište' in BiH
(čl. 50 st. 1 tač. a). -/
structure Situation where
  applicant : Sex
  citizen : Sex
  bond : Bond
  /-- Full years the union has lasted. -/
  years : Nat
  commonChild : Bool
  /-- Neither is in a marriage or union with a third person. -/
  noThirdPerson : Bool
  /-- The bond meets every other condition of being 'pravovaljana u BiH' (form, recognition), the sexes aside. -/
  otherwiseValid : Bool
  /-- The applicant is close family on another ground: a child or a dependent parent (čl. 50 st. 4 tač. b, c). -/
  otherCloseFamily : Bool
  /-- The Council of Ministers grants residence 'ako je to u interesu BiH' (čl. 84 st. 9). -/
  councilGrants : Bool
  /-- All other conditions are met (čl. 49, čl. 50 st. 3), no other ground of refusal stands (čl. 84), and there is no reason for
  which the request of a man and a woman in the same position would be refused. -/
  nothingElseAgainst : Bool
  deriving Repr, DecidableEq

structure Decision where
  /-- Residence for family reunion is granted. -/
  granted : Bool
  deriving Repr, DecidableEq

/-- "jednog muškarca i jedne žene". -/
def ManAndWoman (s : Situation) : Prop := s.applicant ≠ s.citizen

/-- A bond the law accepts, the sexes aside: a marriage (tač. l: "zakonom uređena zajednica života"), or a union with no third
person that "traje najmanje tri godine, ili kraće ako je u njoj rođeno zajedničko dijete" (tač. m); valid in BiH. -/
def BondOtherwiseMet (s : Situation) : Prop :=
  s.otherwiseValid = true ∧
    (s.bond = .marriage ∨ (s.bond = .union ∧ s.noThirdPerson = true ∧ (3 ≤ s.years ∨ s.commonChild = true)))

/-- Close family of the citizen: čl. 50 st. 4, with čl. 6 tač. l and m. -/
def CloseFamily (s : Situation) : Prop :=
  (ManAndWoman s ∧ BondOtherwiseMet s) ∨ s.otherCloseFamily = true

def lawSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o strancima"
    gazette := "Službeni glasnik BiH 88/15, 34/21, 63/23"
    article := "čl. 50 st. 1, st. 4 tač. a; čl. 6 tač. l, m; čl. 84 st. 1 tač. a" }

def lawExceptionSource : Source := { lawSource with article := "čl. 84 st. 9" }

def conventionSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Konvencija za zaštitu ljudskih prava i osnovnih sloboda"
    gazette := "Službeni glasnik BiH 6/99 (text read: Council of Europe / European Court of Human Rights, Bosnian translation)"
    article := "čl. 14, čl. 8 st. 1" }

/-- Is the couple's life together family life? -/
def familyLife : OpenTerm Situation :=
  { term := "porodičnog života"
    source := conventionSource
    decidedBy := "the Court of BiH reviewing the refusal, the Constitutional Court of BiH, the European Court of Human Rights"
    why := "the Convention does not define it; it depends on the ties between the two persons" }

/-- Is the couple treated worse than a man and a woman in the same position, without a sufficient reason? -/
def discrimination : OpenTerm Situation :=
  { term := "diskriminacije po bilo kojoj osnovi, kao što su spol, … ili drugi status"
    source := conventionSource
    decidedBy := "the Court of BiH reviewing the refusal, the Constitutional Court of BiH, the European Court of Human Rights"
    why := "a difference is discrimination only without an objective and reasonable justification, which is a weighing" }

/-- Čl. 84 st. 9: "Izuzetno od stava (1) ovog člana, Vijeće ministara može, na prijedlog Ministarstva, ako je to u interesu BiH,
odobriti strancu privremeni boravak u BiH." -/
def council : Exception Situation :=
  { source := lawExceptionSource
    holds := fun s => s.councilGrants = true }

/-- Čl. 84 st. 1 tač. a: "Zahtjev stranca za odobrenje … privremenog boravka odbija se ako: … ne ispunjava … posebne uslove propisane
ovim zakonom za svaki osnov privremenog boravka"; the special condition is čl. 50 st. 1, "članovima uže porodice", with st. 4 tač. a:
"bračni odnosno vanbračni partner državljanina BiH, … pod uslovom da je brak, odnosno vanbračna zajednica pravovaljana u BiH, u
skladu s članom 6. (Definicije) tač. l) i m) ovog zakona". In force 25. 11. 2015 (88/15, čl. 146). -/
def refuse : Norm Situation Decision :=
  { source := lawSource
    enacted := 20151125
    scope := fun s => ¬ CloseFamily s
    exceptions := [council]
    deontic := .duty fun _ d => d.granted = false }

/-- Convention čl. 14: "Uživanje prava i sloboda predviđenih ovom konvencijom osigurava se bez diskriminacije po bilo kojoj osnovi";
čl. 8 st. 1: "Svako ima pravo na poštivanje svog privatnog i porodičnog života". It binds the authority towards every applicant. What
it asks: where the couple lives a family life, only the sexes stand between them and the residence the law gives a man and a woman,
and that difference is discrimination, the residence is granted. The Convention gives no general right to residence, and none is
read into it here. In force for BiH 12. 7. 2002 (general knowledge, not read in corpus/; any date before the law's gives the same
result). BiH Constitution čl. II st. 2: "Ovi akti imaju prioritet nad svim ostalim zakonima" (`outranks`). -/
def withoutDiscrimination : Norm Situation Decision :=
  { source := conventionSource
    enacted := 20020712
    scope := fun _ => True
    outranks := fun src => src.rank ≠ .constitution
    deontic := .duty fun s d =>
      BondOtherwiseMet s → s.nothingElseAgainst = true → Determined [familyLife, discrimination] s → d.granted = true }

/-- Two women have lived together for five years, neither with anyone else. One is a citizen living in BiH. The other, a foreigner,
asks for residence to join her; she has a passport, means, a home, insurance and a clean record. -/
def witness : Situation :=
  { applicant := .female, citizen := .female, bond := .union, years := 5, commonChild := false, noThirdPerson := true
    otherwiseValid := true, otherCloseFamily := false, councilGrants := false, nothingElseAgainst := true }

/-- The same couple, a man and a woman. -/
def manAndWoman : Situation := { witness with applicant := .male }

theorem witness_bond : BondOtherwiseMet witness := ⟨rfl, Or.inr ⟨rfl, rfl, Or.inl (by decide)⟩⟩

theorem witness_not_close : ¬ CloseFamily witness := by
  intro h
  rcases h with ⟨h, _⟩ | h
  · exact h rfl
  · cases h

theorem manAndWoman_close : CloseFamily manAndWoman :=
  Or.inl ⟨(by intro h; cases h), rfl, Or.inr ⟨rfl, rfl, Or.inl (by decide)⟩⟩

theorem law_applies : refuse.applies witness := by
  refine ⟨witness_not_close, ?_⟩
  intro e he
  simp only [refuse, List.mem_singleton] at he
  subst he
  intro hc; cases hc

/-- The law is later and narrower, the Convention has the Constitution's priority: neither is settled. -/
theorem unsettled : ¬ Settled withoutDiscrimination refuse ∧ ¬ Settled refuse withoutDiscrimination :=
  unsettled_of_outranks (show Rank.law ≠ .constitution by decide) (fun h => h) (by decide)
    (not_moreSpecific_of (t := manAndWoman) trivial (fun h => h manAndWoman_close))
    (fun h => h) (fun h => h)

/-- **BIH-3373.** If the two women's life together is family life and the difference from a man and a woman is discrimination, the law
requires the refusal and the Convention forbids it. -/
theorem conflict (h : Determined [familyLife, discrimination] witness) : GenuineConflict refuse withoutDiscrimination :=
  ⟨witness, ⟨law_applies, Norm.applies_of_no_exceptions rfl trivial, fun d ⟨h1, h2⟩ => by
      have h3 : d.granted = true := h2 witness_bond rfl h
      have h4 : d.granted = false := h1
      rw [h4] at h3; cases h3⟩,
    unsettled.2, unsettled.1⟩

/-- The Convention is the norm to apply. -/
theorem convention_first : PrevailsBy .superior withoutDiscrimination refuse :=
  ⟨Or.inr (Or.inr (show Rank.law ≠ .constitution by decide)), fun h => h⟩

/-- Control: the same couple as a man and a woman is close family, and the law does not refuse it. -/
theorem no_conflict_for_man_and_woman : ¬ GenuineConflictAt refuse withoutDiscrimination manAndWoman :=
  fun hg => hg.1.1.1 manAndWoman_close

/-- Control: where the difference is no discrimination, a refusal honours both. -/
theorem no_conflict_if_justified (s : Situation) (h : ¬ discrimination.Holds s) :
    ¬ GenuineConflictAt refuse withoutDiscrimination s := by
  intro hg
  exact hg.1.2.2 ⟨false⟩ ⟨rfl, fun _ _ hd => absurd (hd discrimination (by simp)) h⟩

end BihLaw.Findings.Bih3373CrossCheck
