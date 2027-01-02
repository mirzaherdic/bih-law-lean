import BihLaw.Defeasible

/-!
# BIH-4319: 'veteran' and 'dragovoljac' in Posavina Canton

FBiH Zakon o pravima branilaca i članova njihovih porodica (33/04 to 6/26; čl. 2 as written by 90/17):

* čl. 2 st. 2: 'Dobrovoljcem … smatra se pripadnik vojnih jedinica koji je učestvovao u pripremi za odbranu i u odbrani Bosne i Hercegovine u periodu od
  18.09.1991. do 09.04.1992. godine, kao i drugo lice koje nije bilo vojni obveznik u vrijeme dobrovoljnog stupanja u Oružane snage i ostalo neprekidno u
  jedinicama do kraja rata ili je ranije demobilizirano od nadležnog vojnog organa.'
* čl. 2 st. 4: 'Veteranom … smatra se lice koje je stupilo u jedinice iz stava 1. ovog člana od 18.09.1991. do 31.12.1992. godine, i ostalo neprekidno do
  23.12.1995. godine, ili ranije demobilizirano od nadležnog vojnog organa.'
* čl. 2 st. 5: 'Pojmovi i definicije iz ovog člana koriste se i primjenjuju kod regulisanja prava i pogodnosti u svim oblastima i nivoima vlasti koje se tiču
  branilaca i članova njihovih porodica.'

Posavina Canton, Zakon o dopunskim pravima branitelja (7/09 to 14/23):

* čl. 2 st. 3: 'Pod pojmom "veterana" … smatra se pripadnik vojnih postrojbi koji je sudjelovao u pripremi za obranu i u obrani Bosne i Hercegovine, u vremenu do
  19. lipnja 1992. godine, te druga osoba koja nije bila vojni obveznik u vrijeme dragovoljnog stupanja u oružane postrojbe i ostala neprekidno u postrojbama do
  kraja rata, ili ju je ranije razvojačilo mjerodavno vojno tijelo.'
* čl. 2 st. 4: '"Dragovoljcem" … smatra se osoba koja je stupila u postrojbe iz stavka 1. ovog članka od 18. rujna 1991. do 31. prosinca 1992. godine i
  neprekidno ostala do 23. prosinca 1995. godine, ili ju je ranije razvojačilo mjerodavno vojno tijelo.'

**The reading.** A definition says who is and who is not called so. St. 5 is taken to bind whoever uses the terms for rights of veterans at any level, a
body that applies the cantonal law and keeps its register (čl. 27) among them. An inference: read as an order to those who make rules only, it leaves the body no
second duty (`no_collision_if_for_rulemakers`). The conflict does not need the inference: the minister who writes the rulebooks of the cantonal law on rights
(čl. 9, 13 st. 3, 18 st. 2, 23 st. 2) makes rules, and the terms of both laws bind him (`conflict_in_rulemaking`, added in MH-3952). 'Dragovoljac' and 'dobrovoljac' are taken
as one term in two standards; the clash on 'veteran' does not need that (`conflict_on_veteran`).

**Priority.** Two legal orders; neither law yields ('u smislu ovog Zakona' fixes the use of a word and is no clause on priority).
-/

namespace BihLaw.Findings.Bih4319

open BihLaw

/-- A member of the armed forces whose position is decided. Days as `YYYYMMDD`. -/
structure Member where
  /-- The day of joining the units of čl. 2 st. 1. -/
  joined : Nat
  /-- The last day of uninterrupted membership. -/
  stayedTo : Nat
  /-- Liable for military service when joining. -/
  conscript : Bool
  /-- Demobilised earlier by the competent military body. -/
  releasedEarlier : Bool
  /-- The question arises in making rules on rights of veterans, not in applying them. -/
  inRulemaking : Bool

/-- How the cantonal body names the person for the rights of the cantonal law. -/
structure Naming where
  veteran : Bool
  volunteer : Bool

/-- Stayed to 23. 12. 1995 or was released earlier by the competent body. -/
def Member.toTheEnd (s : Member) : Bool := decide (19951223 ≤ s.stayedTo) || s.releasedEarlier

/-- Joined from 18. 9. 1991 to 31. 12. 1992 and stayed: federal 'veteran' (st. 4), cantonal 'dragovoljac' (st. 4). -/
def Member.longService (s : Member) : Bool :=
  decide (19910918 ≤ s.joined) && decide (s.joined ≤ 19921231) && s.toTheEnd

/-- Federal 'dobrovoljac' (st. 2): took part in the period from 18. 9. 1991 to 9. 4. 1992, or joined without being liable for service and stayed. -/
def Member.federalVolunteer (s : Member) : Bool :=
  (decide (s.joined ≤ 19920409) && decide (19910918 ≤ s.stayedTo)) || (!s.conscript && s.toTheEnd)

/-- Cantonal 'veteran' (st. 3): took part in the time to 19. 6. 1992, or joined without being liable for service and stayed. -/
def Member.cantonalVeteran (s : Member) : Bool :=
  decide (s.joined ≤ 19920619) || (!s.conscript && s.toTheEnd)

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o pravima branilaca i članova njihovih porodica"
    gazette := "Službene novine Federacije BiH 33/04, 56/05, 70/07, 9/10, 90/17, 29/22, 60/24, 6/26", article := article }

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o dopunskim pravima branitelja u Županiji Posavskoj"
    gazette := "Narodne novine Županije Posavske 7/09, 8/14, 13/20, 11/22, 14/23", article := article }

/-- Čl. 2 st. 2, 4 and 5: the federal terms are applied where rights of veterans are regulated, at every level. Every `Member` is such a case. -/
def federalTerms : Norm Member Naming :=
  { source := federal "čl. 2 st. 2, 4 i 5"
    scope := fun _ => True
    deontic := .duty fun s n => n.veteran = s.longService ∧ n.volunteer = s.federalVolunteer }

/-- Čl. 2 st. 3 and 4: the terms of the cantonal law, for its rights, whether a body applies the law or writes a rulebook under it. (Before MH-3952 the
scope left out the writing of rules; no words of the law do.) -/
def cantonalTerms : Norm Member Naming :=
  { source := cantonal "čl. 2 st. 3 i 4"
    scope := fun _ => True
    deontic := .duty fun s n => n.veteran = s.cantonalVeteran ∧ n.volunteer = s.longService }

/-- Witness: liable for service, joined the HVO on 12. 10. 1992 and stayed to 23. 12. 1995; the canton enters the person in its register. -/
def witness : Member :=
  { joined := 19921012, stayedTo := 19951223, conscript := true, releasedEarlier := false, inRulemaking := false }

theorem unsettled : ¬ Settled cantonalTerms federalTerms ∧ ¬ Settled federalTerms cantonalTerms :=
  unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)

/-- The canton has to call the person a volunteer and no veteran, the federal law a veteran and no volunteer. -/
theorem conflict : GenuineConflict cantonalTerms federalTerms := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial, ?_⟩, unsettled⟩
  intro n ⟨hc, hf⟩
  have h := hc.1.symm.trans hf.1
  exact absurd h (by decide)

/-- The clash on the word 'veteran' alone, whatever 'dragovoljac' stands for. -/
theorem conflict_on_veteran :
    GenuineConflict { cantonalTerms with deontic := .duty fun (s : Member) (n : Naming) => n.veteran = s.cantonalVeteran }
      { federalTerms with deontic := .duty fun (s : Member) (n : Naming) => n.veteran = s.longService } := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial, ?_⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  intro n ⟨hc, hf⟩
  exact absurd (hc.symm.trans hf) (by decide)

/-- Control: who joined from 18. 9. 1991 to 9. 4. 1992 and stayed to the end has both names in both laws. -/
theorem no_collision_for_first_joiners (s : Member) (h1 : 19910918 ≤ s.joined) (h2 : s.joined ≤ 19920409)
    (h3 : 19951223 ≤ s.stayedTo) : ¬ Collide cantonalTerms federalTerms s := by
  intro hc
  have hl : s.longService = true := by
    simp only [Member.longService, Member.toTheEnd, Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq]
    exact ⟨⟨h1, by omega⟩, Or.inl h3⟩
  have hv : s.cantonalVeteran = true := by
    simp only [Member.cantonalVeteran, Bool.or_eq_true, decide_eq_true_eq]
    exact Or.inl (by omega)
  have hf : s.federalVolunteer = true := by
    simp only [Member.federalVolunteer, Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq]
    exact Or.inl ⟨h2, by omega⟩
  exact hc.2.2 ⟨true, true⟩ ⟨⟨hv.symm, hl.symm⟩, ⟨hl.symm, hf.symm⟩⟩

/-- St. 5 if it speaks only to those who make the rules ('kod regulisanja'). -/
def termsForRulemakers : Norm Member Naming := { federalTerms with scope := fun s => s.inRulemaking = true }

/-- On that reading too the terms clash for the minister who writes a rulebook on rights of the cantonal law. -/
theorem conflict_in_rulemaking : GenuineConflict cantonalTerms termsForRulemakers := by
  refine ⟨{ witness with inRulemaking := true },
    ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl rfl, ?_⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  intro n ⟨hc, hf⟩
  exact absurd (hc.1.symm.trans hf.1) (by decide)

/-- Control: on that reading a body that only applies the cantonal law has one duty. -/
theorem no_collision_if_for_rulemakers (s : Member) (h1 : s.inRulemaking = false) : ¬ Collide cantonalTerms termsForRulemakers s := by
  intro hc
  have h2 : s.inRulemaking = true := hc.2.1.1
  rw [h1] at h2
  cases h2

end BihLaw.Findings.Bih4319
