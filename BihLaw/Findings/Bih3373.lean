import BihLaw.Defeasible

/-!
# BIH-3373: a same-sex partner is outside the close family for residence (state Zakon o strancima čl. 50 st. 1 and 4 tač. a, čl. 6 tač. l and m, čl. 84 st. 1 tač. a) vs family life without discrimination (European Convention čl. 14 with čl. 8)

Formalized in MH-2375. The result rests on one open term. Both norms speak to the Service for Foreigners' Affairs, which decides on the request.

**The law on foreigners** (Službeni glasnik BiH 88/15, 34/21, 63/23):
* čl. 50 st. 1: 'Privremeni boravak po osnovu spajanja porodice može se odobriti članovima uže porodice' of a citizen with residence in BiH, or of certain foreigners.
* čl. 50 st. 4: members of the close family are a) 'bračni odnosno vanbračni partner …, pod uslovom da je brak, odnosno vanbračna zajednica pravovaljana u BiH, u skladu s članom 6. (Definicije) tač. l) i m) ovog zakona'; b) children;
  c) dependent parents.
* čl. 6 tač. l: 'brak je zakonom uređena zajednica života jednog muškarca i jedne žene'; tač. m: 'vanbračna zajednica je zajednica života jednog muškarca i jedne žene koji nisu u braku ili vanbračnoj zajednici s trećim licem, a koja
  traje najmanje tri godine, ili kraće ako je u njoj rođeno zajedničko dijete'.
* čl. 84 st. 1: the request 'odbija se ako: a) ne ispunjava … posebne uslove propisane ovim zakonom za svaki osnov privremenog boravka'. So 'može se odobriti' leaves no choice outside the close family.
* čl. 84 st. 9 lets the Council of Ministers grant residence in the interest of BiH: another body and an exceptional grace, no family residence.

**The Convention** (Bosnian translation of the Council of Europe), čl. 14: 'Uživanje prava i sloboda predviđenih ovom konvencijom osigurava se bez diskriminacije po bilo kojoj osnovi, kao što su spol, … ili drugi status.' Čl. 8 st. 1: 'Svako ima
pravo na poštivanje svog privatnog i porodičnog života'. English text compared: 'without discrimination on any ground such as sex, … or other status'; 'Everyone has the right to respect for his private and family life'. The two agree.
Constitution of BiH čl. II st. 2: these rights apply directly and have priority over all other laws; st. 6 binds every authority.

**What the Convention asks.** No right to reside, and no duty to grant this request: only that it is not refused because the partners are of one sex. The Service must examine it as that of a couple of two sexes (Pajić v. Croatia, 68453/13,
23 February 2016, §§ 79, 80, 85). So the conduct is whether the request is refused on this ground or examined.

**The open term** 'diskriminacija': the text does not say when a difference has a sufficient reason. The Court has decided it for residence to join a partner of the same sex: sexual orientation is covered by čl. 14, and a rule that shuts same-sex
couples out of family residence was discrimination (Pajić, §§ 68, 69, 74, 84 to 86, on a law with the same definition of the extramarital union; Taddeucci and McCall v. Italy, 51362/09, 30 June 2016, §§ 89, 93, 98, 99, where protection of the
traditional family was no sufficient reason). In Croatia the law also recognised same-sex unions (Pajić, § 73); in Italy it did not. No judgment about BiH was read, so the term stays a hypothesis.

**The Covenant** čl. 26 asks for the same, but is no higher than the law on foreigners, which is later (as in `Bih3371.covenant_alone_settled`): the finding rests on the Convention.
Čl. 9 of the law on foreigners itself forbids discrimination of foreigners on any ground, sex and other status among them. It is not used here.
-/

namespace BihLaw.Findings.Bih3373

open BihLaw

/-- A foreigner's request for residence to join a person in BiH. -/
structure Request where
  /-- the two are partners of the same sex -/
  sameSex : Bool
  /-- they are married, by a marriage otherwise valid in BiH -/
  married : Bool
  /-- they live in a union, neither bound to a third person -/
  union : Bool
  /-- how many full years the union has lasted -/
  years : Nat
  /-- a common child was born in it -/
  commonChild : Bool
  /-- the applicant is a child or a dependent parent (čl. 50 st. 4 tač. b, c) -/
  childOrParent : Bool
  /-- every condition of čl. 49, 50 and 84 is met, other than being of the close family -/
  otherConditions : Bool
  deriving Repr

/-- What the Service does with the request. -/
inductive Decision where
  /-- refuses it because the applicant is not of the close family -/
  | refusedAsNoFamily
  /-- examines it as that of a family member, and grants or refuses it on other grounds -/
  | examined
  deriving Repr, DecidableEq

/-- Čl. 6 tač. l and m without the words on sex. -/
def Couple (s : Request) : Prop :=
  s.married = true ∨ (s.union = true ∧ (3 ≤ s.years ∨ s.commonChild = true))

/-- Čl. 50 st. 4 with čl. 6 tač. l and m. -/
def CloseFamily (s : Request) : Prop :=
  (Couple s ∧ s.sameSex = false) ∨ s.childOrParent = true

def lawSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o strancima", gazette := "Službeni glasnik BiH 88/15, 34/21, 63/23"
    article := "čl. 6 tač. l, m; čl. 50 st. 1, 4; čl. 84 st. 1 tač. a" }

def conventionSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Konvencija za zaštitu ljudskih prava i osnovnih sloboda",
    gazette := "Službeni glasnik BiH 6/99 (text read: Council of Europe, Bosnian translation)", article }

/-- `Holds`: refusing this request because the partners are of one sex is discrimination, a difference without a sufficient reason. -/
def discrimination : OpenTerm Request :=
  { term := "bez diskriminacije", source := conventionSource "čl. 14"
    decidedBy := "the court, in the end the Constitutional Court of BiH and the European Court of Human Rights"
    why := "the text names grounds and does not say when a difference has a sufficient reason" }

/-- Čl. 50 with čl. 6 and 84 (quoted above). Condition: the applicant is not of the close family. Compliant: refusing the request. In force on 25 November 2015 (88/15, čl. 146), with later amendments. -/
def refuseOthers : Norm Request Decision :=
  { source := lawSource
    enacted := 20151125
    scope := fun s => ¬ CloseFamily s
    deontic := .duty fun _ c => c = .refusedAsNoFamily }

/-- Convention čl. 14 with čl. 8 (quoted above). Conditions: a couple as the law itself describes it but for the sex (so within family life), every other condition met, and the refusal would be discrimination. Compliant: examining the
request. Priority over the laws: Constitution čl. II st. 2. `inForce` is the day the Convention entered into force for BiH, before 2015; the corpus does not print it, and the result holds for each such day. -/
def noDiscrimination (inForce : Nat) : Norm Request Decision :=
  { source := conventionSource "čl. 14 with čl. 8"
    enacted := inForce
    scope := fun s => Couple s ∧ s.otherConditions = true ∧ discrimination.Holds s
    outranks := fun src => src.rank ≠ .constitution
    deontic := .duty fun _ c => c = .examined }

/-- Partners of the same sex, five years together, not married; every other condition met. -/
def witness : Request := { sameSex := true, married := false, union := true, years := 5, commonChild := false, childOrParent := false, otherConditions := true }

theorem witness_not_close_family : ¬ CloseFamily witness :=
  fun h => h.elim (fun h => Bool.noConfusion h.2) (fun h => Bool.noConfusion h)

/-- The rules point opposite ways: *superior* to the Convention, *posterior* to the later law. Neither is settled. -/
theorem unsettled (d : Nat) (h0 : 0 < d) (hd : d < 20151125) : ¬ Settled refuseOthers (noDiscrimination d) ∧ ¬ Settled (noDiscrimination d) refuseOthers :=
  ⟨fun h => h.2 .superior ⟨Or.inr (Or.inr fun h => Rank.noConfusion h), fun h => h⟩,
    fun h => h.2 .posterior ⟨rfl, rfl, by simp [refuseOthers, noDiscrimination, lawSource, conventionSource], h0, hd⟩⟩

/-- The witness in words: a foreigner has lived for five years in a union with a citizen of BiH of the same sex. They have a home, means and insurance, and ask for residence to join their partner. With a partner of the other sex they would be of
the close family and the request would be examined. Čl. 6 tač. m takes them out of it, so the Service has to refuse. If that is discrimination, the Convention forbids refusing on this ground. -/
theorem conflict (d : Nat) (h0 : 0 < d) (hd : d < 20151125) (h : Determined [discrimination] witness) : GenuineConflict refuseOthers (noDiscrimination d) :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl witness_not_close_family,
    Norm.applies_of_no_exceptions rfl ⟨Or.inr ⟨rfl, Or.inl (by decide)⟩, rfl, h _ (List.mem_singleton.2 rfl)⟩,
    fun _ hc => Decision.noConfusion (hc.1.symm.trans hc.2)⟩, unsettled d h0 hd⟩

/-- The Convention is the higher norm (Constitution čl. II st. 2). That says which norm to apply and does not cure the law. -/
theorem convention_superior (d : Nat) : PrevailsBy .superior (noDiscrimination d) refuseOthers :=
  ⟨Or.inr (Or.inr fun h => Rank.noConfusion h), fun h => h⟩

/-! ## Controls -/

/-- Only the sex of the partners decides: the same request with a partner of the other sex is one of the close family. -/
theorem other_sex_is_close_family (s : Request) (h : Couple s) : CloseFamily { s with sameSex := false } :=
  Or.inl ⟨h, rfl⟩

/-- For a couple of two sexes nothing collides. -/
theorem no_collision_if_other_sex (d : Nat) (s : Request) (h : s.sameSex = false) : ¬ Collide refuseOthers (noDiscrimination d) s :=
  fun hc => hc.1.1 (Or.inl ⟨hc.2.1.1.1, h⟩)

/-- If the difference has a sufficient reason, nothing collides. -/
theorem no_collision_if_justified (d : Nat) (s : Request) (h : ¬ discrimination.Holds s) : ¬ Collide refuseOthers (noDiscrimination d) s :=
  fun hc => h hc.2.1.1.2.2

/-- A shorter union without a child is outside the close family whatever the sex: refusing it does not collide. -/
theorem no_collision_if_too_short (d : Nat) (s : Request) (hm : s.married = false) (hy : s.years < 3) (hc : s.commonChild = false) :
    ¬ Collide refuseOthers (noDiscrimination d) s := by
  intro h
  rcases h.2.1.1.1 with h | ⟨_, h | h⟩
  · exact Bool.noConfusion (hm.symm.trans h)
  · exact absurd hy (Nat.not_lt.2 h)
  · exact Bool.noConfusion (hc.symm.trans h)

end BihLaw.Findings.Bih3373
